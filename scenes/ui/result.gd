extends Control
## Ders sonucu: yıldızlar tek tek gelir, yeni çıkartma ve ağaç evi süsü varsa görünür;
## "Devam" ve "Tekrar oyna". Tekrar Bulutu sonucunda "Tekrar oyna" yoktur.
## Süre son turda dolduysa (time_up, partial değil) sıra oynar, sonra oturum sonuna geçilir;
## süre durak ortasında dolduysa (partial) doğrudan oturum sonuna gidilir; en az bir tur
## oynandıysa (saved) oturum sonu "Yaptıkların saklandı" der.
## Süre uyarısıyla başlayan durakta (last_stop, R6/S12-A) "Tekrar oyna" yoktur; "Devam"
## "Bugünlük burada duralım." der ve yumuşak oturum sonuna ({"soft": true}) gider.

const NarrationWait: GDScript = preload("res://scripts/ui/narration_wait.gd")

const IslandBackdrop: GDScript = preload("res://scripts/ui/island_backdrop.gd")
const STICKER_SIZE: Vector2 = Vector2(256, 256)
const STEP_SECONDS: float = 0.5

## Sıra bittiğinde (yıldızlar, ses, çıkartma) yayılır.
signal sequence_finished

var app: Node = AppState
var args: Dictionary = {}

var _continue: Button = null
var _replay: Button = null
var _burst: Control = null
var _sticker: Control = null
var _decor: Control = null
var _done: bool = false
var _limit_hit: bool = false
var _skipped: bool = false
var _tweens: Array[Tween] = []
## Yumuşak kapanış satırı okunurken "Devam" ikinci kez işlenmez.
var _leaving: bool = false

func _ready() -> void:
	app.session_timer.limit_reached.connect(_on_limit_reached)

func _exit_tree() -> void:
	if app != null and app.session_timer.limit_reached.is_connected(_on_limit_reached):
		app.session_timer.limit_reached.disconnect(_on_limit_reached)

## Süre dolunca: animasyon sürüyorsa bitmesi beklenir, sonra session_end.
func _on_limit_reached() -> void:
	_limit_hit = true
	if _done:
		app.goto("session_end")

func enter(a: Dictionary) -> void:
	args = a
	# partial bilinmiyorsa (eski çağrı) güvenli yol: doğrudan oturum sonu.
	if _time_up() and bool(a.get("partial", true)):
		app.goto("session_end", {"saved": bool(a.get("saved", false))})
		return
	_build()
	_run()

func _time_up() -> bool:
	return bool(args.get("time_up", false))

## Süre uyarısıyla başlayan ve süre dolmadan biten durak (S12-A).
func _last_stop() -> bool:
	return bool(args.get("last_stop", false)) and not _time_up()

## Altyazı balonu üstte: alttaki düğmelerle çakışmaz.
func subtitle_placement() -> String:
	return "top"

func continue_button() -> Button:
	return _continue

func replay_button() -> Button:
	return _replay

func is_sequence_done() -> bool:
	return _done

## Gösterilen yeni ağaç evi süsü ("" = yok).
func shown_decor() -> String:
	return str(_decor.get("key")) if _decor != null and _decor.visible else ""

## Son gösterilen çıkartma satırı (1–5); art arda aynı satır seçilmez.
static var _last_sticker_line: int = 0
const STICKER_LINES: int = 5

## Önceki satırdan farklı rastgele bir çıkartma satırı numarası seçer.
static func pick_sticker_line() -> int:
	var n: int = randi_range(1, STICKER_LINES - 1)
	if n >= _last_sticker_line and _last_sticker_line > 0:
		n += 1
	_last_sticker_line = n
	return n

func _run() -> void:
	var stars: int = clampi(int(args.get("stars", 0)), 0, 3)
	var sticker: String = str(args.get("new_sticker", ""))
	# Çıkartma yıldızlarla birlikte gelir.
	if sticker != "":
		_sticker.set("key", sticker)
		_sticker.visible = true
		app.audio.play_sfx("sfx.sticker")
		_pop_in(_sticker)
	await _burst.play(stars)
	if not is_inside_tree():
		return
	if stars > 0:
		await _say("vo.genel.yildizlar_%d" % stars)
		if not is_inside_tree():
			return
	if sticker != "":
		await _say("vo.genel.cikartma_%d" % pick_sticker_line())
		if not is_inside_tree():
			return
	var decor: String = str(args.get("new_decor", ""))
	if decor != "":
		_decor.set("key", decor)
		_decor.visible = true
		app.audio.play_sfx("sfx.sticker")
		_pop_in(_decor)
		await _say("vo.genel.hediye")
		if not is_inside_tree():
			return
	_done = true
	_replay.disabled = false
	_continue.disabled = false
	sequence_finished.emit()
	if _time_up() or _limit_hit:
		app.goto("session_end")

## Satırı okutur; hızlandırma açıksa beklemeden geçer.
func _say(id: String) -> void:
	if _skipped:
		return
	await NarrationWait.say(self, app.narrator, id)

## Düğmelerin dışına dokunmak sırayı hızlandırır.
func _input(event: InputEvent) -> void:
	if _done or _skipped or _burst == null:
		return
	var pos: Vector2 = Vector2.ZERO
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		pos = (event as InputEventMouseButton).position
	elif event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		pos = (event as InputEventScreenTouch).position
	else:
		return
	for b: Node in find_children("*", "BaseButton", true, false):
		var c: Control = b as Control
		# Etkin düğmeler ve tekrar dinle düğmesi hariç; devre dışı düğmeye dokunmak da hızlandırır.
		var btn: BaseButton = b as BaseButton
		if c != null and not btn.disabled and c.is_visible_in_tree() and c.get_global_rect().has_point(pos):
			return
	speed_up()

## Sırayı sona atlar: satır kesilir, bütün yıldızlar/çıkartma/süs görünür.
func speed_up() -> void:
	if _skipped or _done:
		return
	_skipped = true
	_burst.call("skip")
	app.narrator.interrupt()
	for tw: Tween in _tweens:
		tw.kill()
	_tweens.clear()
	for c: Control in [_sticker, _decor]:
		if c != null:
			c.scale = Vector2.ONE

## Ödül görseli küçükten büyüyerek gelir; hareket azaltılmışsa doğrudan görünür.
func _pop_in(c: Control) -> void:
	if app.reduce_motion() or _skipped:
		return
	c.pivot_offset = STICKER_SIZE / 2.0
	c.scale = Vector2(0.1, 0.1)
	var tw: Tween = create_tween()
	_tweens.append(tw)
	tw.tween_property(c, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _build() -> void:
	# Profil ekranlarıyla aynı zemin: bulanık ada + açık perde.
	IslandBackdrop.add_to(self)

	var col: VBoxContainer = VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_FULL_RECT)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 40)
	add_child(col)

	_burst = (load("res://scenes/components/star_burst.tscn") as PackedScene).instantiate() as Control
	_burst.set("audio", app.audio)
	_burst.set("reduce_motion", app.reduce_motion())
	_burst.set("step_seconds", STEP_SECONDS * float(app.anim_scale))
	col.add_child(_burst)

	var reward_row: HBoxContainer = HBoxContainer.new()
	reward_row.alignment = BoxContainer.ALIGNMENT_CENTER
	reward_row.add_theme_constant_override("separation", 64)
	reward_row.custom_minimum_size = Vector2(0, STICKER_SIZE.y)
	col.add_child(reward_row)
	_sticker = _reward_image(reward_row)
	_decor = _reward_image(reward_row)

	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 48)
	col.add_child(row)
	_replay = _button("result.replay", "ui.back", ClayStyle.APRICOT)
	_replay.disabled = true
	_replay.pressed.connect(_on_replay)
	row.add_child(_replay)
	# Tekrar Bulutu turları her seferinde vadeye göre seçilir; aynı oturum yeniden oynanmaz.
	# Son durakta da yoktur: çocuk dinlenmeye geçer.
	_replay.visible = not bool(args.get("review", false)) and not _last_stop()
	_continue = _button("result.continue", "ui.check", ClayStyle.MINT)
	_continue.disabled = true
	_continue.pressed.connect(_on_continue)
	row.add_child(_continue)

	var voice: Button = (load("res://scenes/components/replay_voice_button.tscn") as PackedScene).instantiate() as Button
	voice.position = Vector2(24, 24)
	add_child(voice)

func _reward_image(parent: Control) -> Control:
	var img: Control = (load("res://scenes/components/asset_image.tscn") as PackedScene).instantiate() as Control
	parent.add_child(img)
	img.custom_minimum_size = STICKER_SIZE
	img.visible = false
	return img

func _button(text_key: String, icon_key: String, color: Color) -> Button:
	var b: Button = (load("res://scenes/components/big_button.tscn") as PackedScene).instantiate() as Button
	b.set("text_key", text_key)
	b.set("icon_key", icon_key)
	b.set("clay_color", color)
	b.custom_minimum_size = Vector2(520, 160)
	return b

func _on_continue() -> void:
	if _last_stop():
		_soft_close()
		return
	app.goto("region_path", {"subject": str(args.get("subject", "")), "highlight": str(args.get("unlocked", ""))})

## S12-A: süre bitmeden yumuşak kapanış. Sayaç durmaz, süre kilitlenmez ve değişmez.
func _soft_close() -> void:
	if _leaving:
		return
	_leaving = true
	_continue.disabled = true
	_replay.disabled = true
	await NarrationWait.say(self, app.narrator, "vo.mola.burada_duralim")
	if not is_inside_tree():
		return
	app.goto("session_end", {"soft": true})

func _on_replay() -> void:
	app.goto("lesson", {"node_id": str(args.get("node_id", ""))})
