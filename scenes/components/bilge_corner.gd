extends Control
## Ders ekranının köşesindeki Bilge: konuşurken hafifçe sallanır, doğru cevapta küçük zıplar.
## Görsel: char.bilge.<poz> varsa o; yoksa karakter sayfasındaki (char.bilge.sheet) önden
## duruşun arka planı kenardan doldurma ile saydamlaştırılmış kesiti (bir kez hazırlanır).

## Sırayla denenen poz anahtarları (asset-requests/001).
const POSE_KEYS: PackedStringArray = ["char.bilge.idle", "char.bilge.happy", "char.bilge.encourage"]
const SHEET_KEY: String = "char.bilge.sheet"
## Karakter sayfasında önden duruşun bölgesi (2048×1143 piksel).
const SHEET_FRONT_REGION: Rect2i = Rect2i(100, 120, 360, 492)
const BG_TOLERANCE: float = 0.10
const SWAY_DEGREES: float = 4.0
const SWAY_SECONDS: float = 0.45

## Deneme görünümü (1920×1080 tabanı): figür oyun alanının sol kenar boşluğunda, dikey ortada.
const TRIAL_LEFT: float = 24.0
const TRIAL_CENTER_Y: float = 540.0
const TRIAL_MOVE_S: float = 0.5
const TRIAL_POSE: String = "thinking"
const BOARD_GAP: float = 8.0
const BOARD_SCRIPT: GDScript = preload("res://scenes/components/bilge_board.gd")

static var _cutout: Texture2D = null

var _figure: TextureRect
var _shadow: Control
var _talk_tween: Tween = null
var _talking: bool = false
var _pose: String = ""
var _pose_gen: int = 0
var _default_texture: Texture2D = null
var _trial: bool = false
var _saved_offsets: Array[float] = []
var _move_tween: Tween = null
var _board: Control = null

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shadow = Control.new()
	_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shadow.draw.connect(_draw_shadow)
	add_child(_shadow)
	_figure = TextureRect.new()
	_figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_figure.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_figure.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_figure.texture = _pick_texture()
	_default_texture = _figure.texture
	add_child(_figure)
	resized.connect(_on_resized)
	_on_resized()

func _on_resized() -> void:
	if _figure != null:
		_figure.pivot_offset = Vector2(_figure.size.x / 2.0, _figure.size.y)

func _draw_shadow() -> void:
	var c: Vector2 = Vector2(size.x / 2.0, size.y - 6.0)
	var r: Vector2 = Vector2(size.x * 0.32, 14.0)
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 32:
		var a: float = TAU * i / 32.0
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	_shadow.draw_colored_polygon(pts, Color(ClayStyle.SHADOW, 0.22))

func has_figure() -> bool:
	return _figure != null and _figure.texture != null

func _pick_texture() -> Texture2D:
	for key: String in POSE_KEYS:
		var path: String = AssetPaths.image_path(key)
		if ResourceLoader.exists(path):
			return AssetRegistry.texture(key)
	if _cutout == null:
		_cutout = _make_cutout()
	return _cutout

## Sayfadan önden duruşu keser; kenara bağlı açık gri arka planı saydam yapar.
static func _make_cutout() -> Texture2D:
	var sheet: Texture2D = AssetRegistry.texture(SHEET_KEY)
	if sheet == null:
		return null
	var src: Image = sheet.get_image()
	if src == null or src.is_empty():
		return null
	if src.is_compressed():
		src.decompress()
	var img: Image = src.get_region(SHEET_FRONT_REGION)
	img.convert(Image.FORMAT_RGBA8)
	var w: int = img.get_width()
	var h: int = img.get_height()
	var bg: Color = img.get_pixel(2, 2)
	var seen: PackedByteArray = PackedByteArray()
	seen.resize(w * h)
	var stack: PackedInt32Array = PackedInt32Array()
	for x: int in w:
		stack.append(x)
		stack.append((h - 1) * w + x)
	for y: int in h:
		stack.append(y * w)
		stack.append(y * w + w - 1)
	while not stack.is_empty():
		var idx: int = stack[stack.size() - 1]
		stack.remove_at(stack.size() - 1)
		if seen[idx] == 1:
			continue
		seen[idx] = 1
		var px: int = idx % w
		var py: int = idx / w
		var c: Color = img.get_pixel(px, py)
		var diff: float = maxf(absf(c.r - bg.r), maxf(absf(c.g - bg.g), absf(c.b - bg.b)))
		# Gölge gibi düşük doygunluklu koyulaşmalar da arka plandır.
		var shade: bool = c.s < 0.12 and c.v > 0.45
		if diff > BG_TOLERANCE and not shade:
			continue
		var alpha: float = clampf((diff - BG_TOLERANCE * 0.5) / (BG_TOLERANCE * 0.5), 0.0, 1.0) if not shade else 0.0
		img.set_pixel(px, py, Color(c.r, c.g, c.b, alpha))
		if px > 0:
			stack.append(idx - 1)
		if px < w - 1:
			stack.append(idx + 1)
		if py > 0:
			stack.append(idx - w)
		if py < h - 1:
			stack.append(idx + w)
	return ImageTexture.create_from_image(img)

## Konuşma sırasında yumuşak sallanma (yanıp sönme yok; reduce_motion'da durur).
func set_talking(on: bool) -> void:
	if on == _talking or _figure == null:
		return
	_talking = on
	if _talk_tween != null and _talk_tween.is_valid():
		_talk_tween.kill()
	_talk_tween = null
	if not on or _reduce_motion():
		var back: Tween = create_tween()
		back.tween_property(_figure, "rotation_degrees", 0.0, 0.2)
		return
	_talk_tween = create_tween().set_loops()
	_talk_tween.tween_property(_figure, "rotation_degrees", SWAY_DEGREES, SWAY_SECONDS).set_trans(Tween.TRANS_SINE)
	_talk_tween.tween_property(_figure, "rotation_degrees", -SWAY_DEGREES, SWAY_SECONDS * 2.0).set_trans(Tween.TRANS_SINE)
	_talk_tween.tween_property(_figure, "rotation_degrees", 0.0, SWAY_SECONDS).set_trans(Tween.TRANS_SINE)

func is_talking() -> bool:
	return _talking

## Doğru cevapta küçük sevinç zıplaması.
func cheer() -> void:
	if _figure == null or _reduce_motion():
		return
	var tw: Tween = create_tween()
	tw.tween_property(_figure, "position:y", -36.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_figure, "position:y", 0.0, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

## Geçici poz: char.bilge.<poz> dokusuna geçer, süre dolunca varsayılana döner.
## Hareket azaltılmışken de çalışır (doku değişimi hareket sayılmaz). Poz dokusu yoksa mevcut kalır.
func set_pose(pose: String, seconds: float) -> void:
	if _figure == null:
		return
	var key: String = "char.bilge.%s" % pose
	if not ResourceLoader.exists(AssetPaths.image_path(key)):
		return
	var tex: Texture2D = AssetRegistry.texture(key)
	if tex == null:
		return
	_pose_gen += 1
	var gen: int = _pose_gen
	_pose = pose
	_figure.texture = tex
	if not is_inside_tree():
		return
	await get_tree().create_timer(maxf(seconds, 0.0)).timeout
	if gen != _pose_gen or _figure == null or not is_instance_valid(_figure):
		return
	_pose = ""
	_figure.texture = _default_texture

## Şu anki geçici poz; varsayılan görünümde boş metin.
func current_pose() -> String:
	return _pose

func _reduce_motion() -> bool:
	return ClayStyle.reduce_motion()

func is_trial() -> bool:
	return _trial

## Deneme görünümü: açılınca figür köşeden sol orta bölgeye kayar, yanında tahta belirir ve poz
## tüm deneme boyunca `thinking` kalır; kapanınca köşeye döner, tahta kalkar, varsayılan doku gelir.
## Hareket azaltılmışsa anında.
func set_trial(on: bool) -> void:
	if on == _trial or _figure == null:
		return
	_trial = on
	if _move_tween != null and _move_tween.is_valid():
		_move_tween.kill()
	_move_tween = null
	if on:
		_saved_offsets = [offset_left, offset_top, offset_right, offset_bottom]
		_hold_pose(TRIAL_POSE)
		_add_board()
		_move_to(_trial_offsets())
	else:
		_remove_board()
		_pose_gen += 1
		_pose = ""
		_figure.texture = _default_texture
		_move_to(_saved_offsets)

func _trial_offsets() -> Array[float]:
	var w: float = _saved_offsets[2] - _saved_offsets[0]
	var h: float = _saved_offsets[3] - _saved_offsets[1]
	var parent_h: float = 1080.0
	var parent: Control = get_parent() as Control
	if parent != null and parent.size.y > 0.0:
		parent_h = parent.size.y
	# Üst çıpa 1.0 (alt): ofset = mutlak y - üst boyutu; dikey orta TRIAL_CENTER_Y.
	var top: float = TRIAL_CENTER_Y - h / 2.0 - parent_h * anchor_top
	return [TRIAL_LEFT, top, TRIAL_LEFT + w, top + h]

func _move_to(target: Array[float]) -> void:
	if _reduce_motion() or not is_inside_tree():
		offset_left = target[0]
		offset_top = target[1]
		offset_right = target[2]
		offset_bottom = target[3]
		return
	_move_tween = create_tween().set_parallel(true)
	var names: PackedStringArray = ["offset_left", "offset_top", "offset_right", "offset_bottom"]
	for i: int in 4:
		_move_tween.tween_property(self, names[i], target[i], TRIAL_MOVE_S) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

## Pozu süresiz tutar (geçici 1.2 sn pozu değil); doku yoksa mevcut kalır.
func _hold_pose(pose: String) -> void:
	var key: String = "char.bilge.%s" % pose
	if not ResourceLoader.exists(AssetPaths.image_path(key)):
		return
	var tex: Texture2D = AssetRegistry.texture(key)
	if tex == null:
		return
	_pose_gen += 1
	_pose = pose
	_figure.texture = tex

func _add_board() -> void:
	if _board != null:
		return
	_board = BOARD_SCRIPT.new()
	_board.name = "BilgeBoard"
	# Tahta figürün ÜSTÜNDE durur: x 24–244, kenar boşluğu bandının (x ≤ 300) içinde kalır.
	_board.position = Vector2(0.0, -(BOARD_SCRIPT.BOARD_SIZE.y + BOARD_GAP))
	add_child(_board)

func _remove_board() -> void:
	if _board != null and is_instance_valid(_board):
		remove_child(_board)
		_board.free()
	_board = null
