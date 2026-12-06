extends Control
## B2: sol altta Bilge ve onun üstünde (ya da yanında) durgun, kodla çizilmiş bir düşünce balonu. Balonun içinde
## isteğin hedefinin görseli durur (bölge simgesi, Ağaç Evi simgesi ya da kurulmuş yapının
## dokusu; görsel yoksa düz renkli yer tutucu). Balonda yazı yoktur.
## Bilge yalnızca çocuk balona ya da kendisine dokununca isteğini söyler; kendiliğinden konuşmaz,
## beklemez, tekrarlamaz. Bölge ve Ağaç Evi isteğinde balon yalnızca kalkar; patikadaki yapı isteği
## yapılınca Bilge bir kez sevinip teşekkür eder, satır bitince Bilge de sessizce çekilir.

const BILGE_CORNER: GDScript = preload("res://scenes/components/bilge_corner.gd")
const NarrationWait: GDScript = preload("res://scripts/ui/narration_wait.gd")

const BILGE_SIZE: Vector2 = Vector2(140, 170)
const BALLOON_SIZE: Vector2 = Vector2(184, 156)
## Balonla Bilge'nin başı arasındaki düşünce kabarcıklarının payı (üstte ya da yanda).
const TRAIL_GAP: float = 30.0
const PICTURE_SIZE: float = 100.0
const EDGE_WIDTH: float = 5.0
const FILL: Color = ClayStyle.IVORY
const EDGE: Color = ClayStyle.CLAY_EDGE
const SHADOW_OFFSET: Vector2 = Vector2(0, 6)
## Bulut gövdesi: (merkez x, merkez y, yarıçap) balon alanında.
const PUFFS: Array[Vector3] = [
	Vector3(52, 82, 44), Vector3(92, 58, 50), Vector3(134, 80, 44),
	Vector3(92, 104, 46), Vector3(56, 112, 34), Vector3(128, 112, 34),
]
## Bilge'nin başına inen küçük kabarcıklar: balon üstteyse altında, yandaysa solunda.
const TRAIL_ABOVE: Array[Vector3] = [Vector3(84, 167, 11), Vector3(78, 181, 7)]
const TRAIL_BESIDE: Array[Vector3] = [Vector3(-10, 70, 10), Vector3(-24, 58, 6)]
## Teşekkürden sonra çekilme süresi (anim_scale ile çarpılır).
const FADE_S: float = 0.4
const PLACEHOLDER_RADIUS: float = 40.0

var app: Node = AppState

var _wish: Dictionary = {}
var _image_key: String = ""
var _bilge: Control = null
var _bilge_tap: Control = null
var _balloon: Control = null
var _texture: Texture2D = null
var _fulfilled: bool = false
var _talk_gen: int = 0
var _trail: Array[Vector3] = TRAIL_ABOVE

func _init() -> void:
	name = "WishBalloon"
	mouse_filter = Control.MOUSE_FILTER_IGNORE

## İsteği ve balonda gösterilecek görselin anahtarını verir; sol alta yerleşir.
## left: sol kenar boşluğu, bottom: alt kenar boşluğu (ekran pikseli). beside: balon Bilge'nin
## üstünde değil sağında durur (alçak yerleşim: patikada durak bandının altında kalır).
func setup(wish: Dictionary, image_key: String, left: float, bottom: float, beside: bool = false) -> void:
	_wish = wish.duplicate()
	_image_key = image_key
	_trail = TRAIL_BESIDE if beside else TRAIL_ABOVE
	var total: Vector2 = Vector2(maxf(BILGE_SIZE.x, BALLOON_SIZE.x), BALLOON_SIZE.y + TRAIL_GAP + BILGE_SIZE.y)
	if beside:
		total = Vector2(BILGE_SIZE.x + TRAIL_GAP + BALLOON_SIZE.x, maxf(BILGE_SIZE.y, BALLOON_SIZE.y))
	set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	offset_left = left
	offset_right = left + total.x
	offset_bottom = -bottom
	offset_top = -bottom - total.y
	_build(total, beside)

func wish() -> Dictionary:
	return _wish

func image_key() -> String:
	return _image_key

## Balon (istek yapıldıysa null).
func balloon() -> Control:
	return _balloon if _balloon != null and is_instance_valid(_balloon) else null

## Bilge figürü (BilgeCorner).
func bilge() -> Control:
	return _bilge

## Bilge'nin dokunma alanı.
func bilge_tap_area() -> Control:
	return _bilge_tap

## Çocuk balona ya da Bilge'ye dokundu: istek satırı okunur (her dokunuşta yeniden).
## İstek yapıldıysa sessiz kalır.
func tap() -> void:
	if balloon() == null:
		return
	var line: String = BilgeWish.voice_for(str(_wish.get("kind", "")))
	if line == "":
		return
	_talk(line)

## İstek patikada yapıldı: Bilge bir kez sevinir ve teşekkür eder, balon kalkar; Bilge'ye artık
## dokunulmaz. Teşekkür satırı bitince Bilge de sessizce çekilir.
func fulfill() -> void:
	if _fulfilled:
		return
	_fulfilled = true
	remove_balloon()
	if _bilge_tap != null:
		_bilge_tap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _bilge != null:
		_bilge.call("cheer")
	await _talk(BilgeWish.THANKS_LINE)
	if is_inside_tree():
		_fade_out()

func _fade_out() -> void:
	var secs: float = FADE_S * float(app.anim_scale)
	if app.reduce_motion() or secs <= 0.0:
		visible = false
		return
	var tw: Tween = create_tween()
	tw.tween_property(self, "modulate:a", 0.0, secs)
	tw.tween_callback(func() -> void: visible = false)

## Balonu teşekkürsüz kaldırır (bölge ve Ağaç Evi istekleri).
func remove_balloon() -> void:
	if balloon() != null:
		_balloon.queue_free()
	_balloon = null

func _talk(line: String) -> void:
	_talk_gen += 1
	var gen: int = _talk_gen
	if _bilge != null:
		_bilge.call("set_talking", true)
	await NarrationWait.say(self, app.narrator, line)
	if gen == _talk_gen and is_instance_valid(_bilge):
		_bilge.call("set_talking", false)

func _build(total: Vector2, beside: bool) -> void:
	_balloon = Control.new()
	_balloon.name = "Balloon"
	_balloon.mouse_filter = Control.MOUSE_FILTER_STOP
	_balloon.position = Vector2((total.x - BALLOON_SIZE.x) / 2.0, 0.0)
	if beside:
		_balloon.position = Vector2(BILGE_SIZE.x + TRAIL_GAP, total.y - BALLOON_SIZE.y)
	_balloon.size = BALLOON_SIZE
	_balloon.custom_minimum_size = BALLOON_SIZE
	_balloon.draw.connect(_draw_balloon)
	_balloon.gui_input.connect(_on_press)
	add_child(_balloon)
	_texture = AssetRegistry.texture(_image_key) if _image_key != "" else null
	if _texture != null:
		var pic: TextureRect = TextureRect.new()
		pic.name = "Picture"
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.texture = _texture
		pic.size = Vector2(PICTURE_SIZE, PICTURE_SIZE)
		pic.position = _picture_center() - pic.size / 2.0
		_balloon.add_child(pic)

	var bilge_pos: Vector2 = Vector2((total.x - BILGE_SIZE.x) / 2.0, BALLOON_SIZE.y + TRAIL_GAP)
	if beside:
		bilge_pos = Vector2(0.0, total.y - BILGE_SIZE.y)
	_bilge = BILGE_CORNER.new() as Control
	_bilge.name = "Bilge"
	_bilge.position = bilge_pos
	_bilge.size = BILGE_SIZE
	add_child(_bilge)
	_bilge_tap = Control.new()
	_bilge_tap.name = "BilgeTap"
	_bilge_tap.mouse_filter = Control.MOUSE_FILTER_STOP
	_bilge_tap.position = bilge_pos
	_bilge_tap.size = BILGE_SIZE
	_bilge_tap.gui_input.connect(_on_press)
	add_child(_bilge_tap)

func _on_press(event: InputEvent) -> void:
	if MiniGame.is_press(event):
		accept_event()
		tap()

func _picture_center() -> Vector2:
	return Vector2(92, 84)

## Kil düşünce balonu: gölge, kenar ve dolgu katmanları; Bilge'nin başına inen iki kabarcık.
## Görsel yoksa ortada düz renkli yer tutucu daire (yazı yok).
func _draw_balloon() -> void:
	var shapes: Array[Vector3] = []
	shapes.append_array(PUFFS)
	shapes.append_array(_trail)
	for p: Vector3 in shapes:
		_balloon.draw_circle(Vector2(p.x, p.y) + SHADOW_OFFSET, p.z + EDGE_WIDTH, Color(ClayStyle.SHADOW, 0.25))
	for p: Vector3 in shapes:
		_balloon.draw_circle(Vector2(p.x, p.y), p.z + EDGE_WIDTH, EDGE)
	for p: Vector3 in shapes:
		_balloon.draw_circle(Vector2(p.x, p.y), p.z, FILL)
	if _texture == null:
		_balloon.draw_circle(_picture_center(), PLACEHOLDER_RADIUS, AssetPaths.placeholder_color(_image_key))
