extends MiniGame
## Sürükle ve eşleştir: sol raftaki kabarık kartlar sağdaki doğru yuvaya sürüklenir.
## Sağdaki her yuva: kesik kenarlı boş bırakma çukuru + yanında düz hedef kartı.
## Okuma kipi (`read`): "listen" (varsayılan) sesi olan sol kartı tutunca sesini okur;
## "silent" (sessiz okuma, T.O.* durakları) kart seslerini ilk cevaba kadar tutar, ipucu 1
## sıradaki çiftin sesini okur. Yönerge (tur sesi) her iki kipte de seslendirilir.

const TOKEN_VIEW: PackedScene = preload("res://scenes/games/token_view.tscn")
const TOKEN_VIEW_SCRIPT: GDScript = preload("res://scenes/games/token_view.gd")
## Çift sayısına göre kart boyu (2–3 çift büyük, 4 çift sığacak kadar).
const VIEW_SIDE_BY_COUNT: Dictionary = {2: 210.0, 3: 196.0, 4: 160.0}
## Sol kartların hepsi yazıysa (çetele dışı) kartlar ve bırakma çukurları bu oranda geniştir:
## uzun adlar ("19 Mayıs Gençlik ve Spor Bayramı") küçülmeden okunur.
const TEXT_CARD_WIDTH_RATIO: float = 1.75
const ROW_GAP: float = 28.0
## Satırların dikey olarak ortalandığı alan (üst çubuk ve alttaki altyazı payı dışında).
const AREA_TOP: float = 180.0
const AREA_BOTTOM: float = 900.0
const LEFT_X: float = 530.0
## Bırakma çukuru ile hedef kartın sol kenarları.
const WELL_X: float = 1010.0
const TARGET_GAP: float = 30.0
const TRAY_MARGIN: float = 34.0
const DRAG_COLOR: Color = ClayStyle.PEACH
const TARGET_COLOR: Color = ClayStyle.IVORY
const WELL_LINE: Color = Color(ClayStyle.CLAY_EDGE, 0.9)
const WELL_FILL: Color = Color(ClayStyle.COCOA, 0.12)
const AUTO_STEP_SECONDS: float = 0.35
const READ_MODES: PackedStringArray = ["listen", "silent"]

var _pairs: Array = []
var _left_views: Array[Control] = []
var _right_views: Array[Control] = []
## Sağ yuva -> çift indeksi (karıştırılmış sıra).
var _slot_pair: Array[int] = []
var _left_home: Array[Vector2] = []
var _matched: Array[bool] = []
## Son yanlış bırakılan sol kart (-1: yok). İpucu 1 bu kartı esas alır.
var _last_wrong: int = -1
var _drag_index: int = -1
var _drag_offset: Vector2 = Vector2.ZERO
var _view_size: Vector2 = Vector2(200, 200)
## Sol kartların (ve bırakma çukurlarının) boyu; yazı kartlarında _view_size'dan geniştir.
var _left_size: Vector2 = Vector2(200, 200)
## Sessiz okumada kart sesleri ilk cevaba (ya da ipucuna) kadar kapalıdır.
var _voice_unlocked: bool = true

func setup(params: Dictionary, difficulty_value: int, context: RoundContext) -> void:
	_init_round(difficulty_value, context)
	_pairs = params["pairs"] as Array
	_voice_unlocked = str(params.get("read", "listen")) != "silent"
	var n: int = _pairs.size()
	_slot_pair.clear()
	for i: int in n:
		_slot_pair.append(i)
	for i: int in range(n - 1, 0, -1):
		var j: int = ctx.rng.randi_range(0, i)
		var t: int = _slot_pair[i]
		_slot_pair[i] = _slot_pair[j]
		_slot_pair[j] = t
	var side: float = float(VIEW_SIDE_BY_COUNT.get(clampi(n, 2, 4), 200.0))
	_view_size = Vector2(side, side)
	_left_size = Vector2(side * TEXT_CARD_WIDTH_RATIO, side) if _all_left_text() else _view_size
	var block_h: float = n * side + (n - 1) * ROW_GAP
	var top: float = AREA_TOP + (AREA_BOTTOM - AREA_TOP - block_h) / 2.0
	var shelf: Rect2 = Rect2(LEFT_X - TRAY_MARGIN, top - TRAY_MARGIN, _left_size.x + TRAY_MARGIN * 2.0, block_h + TRAY_MARGIN * 2.0)
	add_child(ClayStyle.make_panel(ClayStyle.tray_box(0.6), shelf))
	var board_w: float = _left_size.x + side + TARGET_GAP + TRAY_MARGIN * 2.0
	var board: Rect2 = Rect2(WELL_X - TRAY_MARGIN, top - TRAY_MARGIN, board_w, block_h + TRAY_MARGIN * 2.0)
	add_child(ClayStyle.make_panel(ClayStyle.tray_box(0.72), board))
	for i: int in n:
		_matched.append(false)
		var y: float = top + i * (side + ROW_GAP)
		var home: Vector2 = Vector2(LEFT_X, y)
		_left_home.append(home)
		var rv: Control = _make_slot((_pairs[_slot_pair[i]] as Dictionary)["right"] as Dictionary, Vector2(WELL_X, y))
		_right_views.append(rv)
	for i: int in n:
		var lv: Control = _make_view((_pairs[i] as Dictionary)["left"] as Dictionary, _left_home[i], DRAG_COLOR)
		lv.gui_input.connect(_on_left_input.bind(i))
		_left_views.append(lv)
	if _left_size != _view_size:
		_share_font_size()
	# Sol öğeler hedeflerin üstünde çizilsin.
	for lv: Control in _left_views:
		move_child(lv, -1)

func _all_left_text() -> bool:
	for pr: Variant in _pairs:
		var left: Dictionary = (pr as Dictionary)["left"] as Dictionary
		if str(left.get("type", "")) != "text" or TOKEN_VIEW_SCRIPT.tally_count(Strings.t(str(left["value"]))) > 0:
			return false
	return true

## Yazı kartları ortak boyda: en sığmayan kartın sığdığı boy hepsine üst sınır olur.
func _share_font_size() -> void:
	var fs: int = 0
	for v: Control in _left_views:
		var label: String = TOKEN_VIEW_SCRIPT.layout_label(str(v.get("_label_text")), _left_size)
		var f: int = TOKEN_VIEW_SCRIPT.fit_font_size(label, _left_size)
		fs = f if fs == 0 else mini(fs, f)
	for v: Control in _left_views:
		v.set("max_font_size", fs)

func _make_view(token: Dictionary, pos: Vector2, color: Color) -> Control:
	var v: Control = TOKEN_VIEW.instantiate() as Control
	v.set("framed", true)
	v.set("card_color", color)
	add_child(v)
	v.call("set_token", token)
	v.custom_minimum_size = _left_size
	v.size = _left_size
	v.position = pos
	v.pivot_offset = _left_size / 2.0
	return v

## Sağ yuva: [kesik kenarlı boş çukur][hedef kartı]; bırakma alanı ikisini birden kapsar.
func _make_slot(token: Dictionary, pos: Vector2) -> Control:
	var slot: Control = Control.new()
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(slot)
	slot.position = pos
	slot.size = Vector2(_left_size.x + _view_size.x + TARGET_GAP, _view_size.y)
	slot.pivot_offset = slot.size / 2.0
	var well: Control = Control.new()
	well.mouse_filter = Control.MOUSE_FILTER_IGNORE
	well.size = _left_size
	well.draw.connect(func() -> void:
		var r: Rect2 = Rect2(Vector2(6, 6), _left_size - Vector2(12, 12))
		well.draw_style_box(ClayStyle.soft_box(WELL_FILL, 26), r)
		ClayStyle.draw_dashed_round_rect(well, r, 26.0, WELL_LINE, 7.0, 14.0))
	slot.add_child(well)
	var target: Control = TOKEN_VIEW.instantiate() as Control
	target.set("framed", true)
	target.set("card_color", TARGET_COLOR)
	target.mouse_filter = Control.MOUSE_FILTER_IGNORE
	slot.add_child(target)
	target.call("set_token", token)
	# Sesli hedef kart dokununca kendi sesini okur (cevap sayılmaz); bırakma alanı slotun tamamıdır.
	if Token.voice_of(token) != "":
		target.mouse_filter = Control.MOUSE_FILTER_STOP
		target.gui_input.connect(func(event: InputEvent) -> void:
			if is_press(event):
				_say_target(token))
	target.custom_minimum_size = _view_size
	target.size = _view_size
	target.position = Vector2(_left_size.x + TARGET_GAP, 0)
	return slot

func _on_left_input(event: InputEvent, index: int) -> void:
	var view: Control = _left_views[index]
	if is_press(event):
		if _matched[index] or not _can_input():
			return
		_drag_index = index
		_drag_offset = view.get_global_mouse_position() - view.global_position
		_notify_input_started()
		view.move_to_front()
		_tap_feedback(view)
		_say_pair(index, false)
	elif event is InputEventMouseMotion and _drag_index == index:
		view.global_position = view.get_global_mouse_position() - _drag_offset
	elif event is InputEventMouseButton and _drag_index == index and not (event as InputEventMouseButton).pressed:
		_drag_index = -1
		var mouse: Vector2 = view.get_global_mouse_position()
		var hit: int = -1
		for s: int in _right_views.size():
			if _right_views[s].get_global_rect().has_point(mouse):
				hit = s
		_drop(index, hit)

## Test için: gerçek bırakmayla aynı kod yolu.
func _debug_drop(left_index: int, right_index: int) -> void:
	_drop(left_index, right_index)

## Test için: sağ yuva i'de duran çiftin indeksi (sol indeksiyle aynı numara).
func _debug_right_slots() -> Array[int]:
	return _slot_pair.duplicate()

## Test için: ilk eşleşmemiş kartı doğru yuvaya ya da (yanlışta) başka bir yuvaya bırakır.
func _debug_answer(correct: bool) -> void:
	var i: int = _first_unmatched()
	if i < 0:
		return
	var slot: int = _slot_of(i)
	if not correct:
		slot = (slot + 1) % _right_views.size()
	_drop(i, slot)

## right_slot: bırakılan sağ yuva (-1: hedef dışı, öğe yalnızca geri döner).
func _drop(left_index: int, right_slot: int) -> void:
	if not _can_input() or left_index < 0 or left_index >= _pairs.size() or _matched[left_index]:
		return
	if right_slot < 0 or right_slot >= _right_views.size():
		_move_to(_left_views[left_index], _left_home[left_index])
		return
	_voice_unlocked = true
	if _slot_pair[right_slot] == left_index:
		_place(left_index, right_slot)
		_submit_answer(true, _all_matched())
	else:
		_last_wrong = left_index
		_move_to(_left_views[left_index], _left_home[left_index])
		_submit_answer(false, false)

func _place(left_index: int, right_slot: int) -> void:
	_matched[left_index] = true
	var view: Control = _left_views[left_index]
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Kart, yuvanın boş çukuruna (sol yarısına) oturur.
	_move_to(view, _right_views[right_slot].position, 0.15)

func _all_matched() -> bool:
	return not _matched.has(false)

func _slot_of(pair_index: int) -> int:
	return _slot_pair.find(pair_index)

## Öğeyi (global konum) hedefe taşır; yanlış bırakmada geri sekme de budur.
func _move_to(view: Control, pos: Vector2, seconds: float = 0.25) -> void:
	if _reduce_motion() or not is_inside_tree():
		view.position = pos
		return
	var tw: Tween = view.create_tween()
	tw.tween_property(view, "position", pos, seconds).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _first_unmatched() -> int:
	return _matched.find(false)

## İpucunun çifti: çocuğun son yanlış denediği kart hâlâ açıksa o, yoksa ilk açık çift.
func _hint_pair() -> int:
	if _last_wrong >= 0 and not _matched[_last_wrong]:
		return _last_wrong
	return _first_unmatched()

func _is_multi_step() -> bool:
	return true

func show_hint(level: int) -> void:
	if _done or _busy:
		return
	var i: int = _hint_pair()
	if i < 0:
		return
	if level == 1:
		# Hem kart hem gideceği hedef parlar: yalnız hedef parlarsa çocuk elindeki (başka) kartı
		# oraya götürüp yine yanılıyordu.
		_voice_unlocked = true
		_glow(_left_views[i])
		_glow(_right_views[_slot_of(i)])
		_say_pair(i, true)
	elif level >= 2:
		_auto_complete()

## Çiftin sesi: sol kartın sesi; `any_side` ise sol kartta ses yoksa sağ kartınki.
## Sessiz okumada ses açılmadıysa okunmaz.
func _say_pair(pair_index: int, any_side: bool) -> void:
	if not _voice_unlocked:
		return
	var pr: Dictionary = _pairs[pair_index] as Dictionary
	var voice: String = Token.voice_of(pr["left"] as Dictionary)
	if voice == "" and any_side:
		voice = Token.voice_of(pr["right"] as Dictionary)
	if voice != "":
		narrator.say(voice)

## Hedef kartın sesi (sessiz okumada ses açılmadıysa okunmaz).
func _say_target(token: Dictionary) -> void:
	var voice: String = Token.voice_of(token)
	if voice == "" or not _voice_unlocked or not _can_input():
		return
	narrator.say(voice)

## Test için: sağdaki s. hedef karta dokunma.
func _debug_tap_target(slot_index: int) -> void:
	_say_target((_pairs[_slot_pair[slot_index]] as Dictionary)["right"] as Dictionary)

func voice_unlocked() -> bool:
	return _voice_unlocked

## İpucu 2: eşleşmemiş çiftler sırayla otomatik eşleşir, yardım bitene kadar girdi kapalıdır.
func _auto_complete() -> void:
	_busy = true
	helped = true
	while not _done:
		var i: int = _first_unmatched()
		if i < 0:
			break
		_glow(_right_views[_slot_of(i)])
		await _wait(AUTO_STEP_SECONDS)
		if _done:
			return
		_place(i, _slot_of(i))
		_submit_answer(true, _all_matched())
		await _wait(AUTO_STEP_SECONDS)
	_busy = false

static func validate_params(p: Dictionary) -> Array[String]:
	var errs: Array[String] = []
	var pairs: Variant = p.get("pairs")
	if not (pairs is Array) or (pairs as Array).size() < 2 or (pairs as Array).size() > 4:
		errs.append(ContentValidator.msg("err.params.pairs"))
		return errs
	var lefts: Array = []
	var rights: Array = []
	for pr: Variant in pairs as Array:
		var ok: bool = pr is Dictionary and Token.is_valid((pr as Dictionary).get("left")) and Token.is_valid((pr as Dictionary).get("right"))
		if not ok:
			errs.append(ContentValidator.msg("err.params.pairs"))
			return errs
		lefts.append((pr as Dictionary)["left"])
		rights.append((pr as Dictionary)["right"])
	if _has_dup(lefts) or _has_dup(rights):
		errs.append(ContentValidator.msg("err.params.pairs_dup"))
	var read: Variant = p.get("read", "listen")
	if not (read is String) or not READ_MODES.has(read as String):
		errs.append(ContentValidator.msg("err.params.read_mode"))
	elif read == "silent":
		var voiced: bool = false
		for t: Variant in lefts + rights:
			voiced = voiced or Token.voice_of(t as Dictionary) != ""
		if not voiced:
			errs.append(ContentValidator.msg("err.params.silent_voice"))
	return errs

static func _has_dup(tokens: Array) -> bool:
	for i: int in tokens.size():
		for j: int in range(i + 1, tokens.size()):
			if Token.same(tokens[i] as Dictionary, tokens[j] as Dictionary):
				return true
	return false
