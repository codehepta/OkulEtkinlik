extends Control
## Dünya haritası: ada görseli ekrana sığdırılır (hiçbir yeri kırpılmaz); her bölgenin
## üstüne küçük kil rozet (ikon + ad) oturur, ortada ağaç ev rozeti. Bölgenin kendisi de
## dokunulabilir alandır. Keşif Laboratuvarı (Fen) yalnız 3. sınıfta görünür; 1–2. sınıfta
## rozeti ve dokunma alanı hiç yoktur (kilit ya da sis de yok: merak ve hayal kırıklığı yaratmasın).

const BreakNotice: GDScript = preload("res://scripts/ui/break_notice.gd")
const NarrationWait: GDScript = preload("res://scripts/ui/narration_wait.gd")
const WISH_BALLOON: GDScript = preload("res://scenes/components/wish_balloon.gd")
const INTRO_LINE: String = "vo.genel.harita_giris"
## Balon giriş satırı bitince belirir; satır bitişi gelmezse en çok bu kadar beklenir.
const WISH_INTRO_TIMEOUT_S: float = 15.0
const WISH_MARGIN: float = 24.0
const TREE_ICON: String = "region.agac_ev.icon"

const SUBJECTS: Array[String] = ["matematik", "turkce", "hayat_bilgisi", "fen"]
## map.island görselinin piksel boyutu; rozet konumları bu orana göre hesaplanır.
const ISLAND_SIZE: Vector2 = Vector2(2000, 1116)
## Rozet merkezleri (görsel içinde 0–1 oranı): her bölgenin açık kum alanı.
const BADGE_ANCHOR: Dictionary = {
	"matematik": Vector2(0.30, 0.345),
	"turkce": Vector2(0.70, 0.335),
	"hayat_bilgisi": Vector2(0.26, 0.72),
	"fen": Vector2(0.66, 0.735),
}
const TREE_ANCHOR: Vector2 = Vector2(0.505, 0.575)
## Ada görselinin kenarlarındaki deniz rengi: 16:9 olmayan ekranda adanın çevresini doldurur.
const SEA_COLOR: Color = Color8(95, 201, 197)
const EDGE_FADE: Shader = preload("res://scenes/ui/edge_fade.gdshader")
## Bölgelerin dokunma alanları (görsel içinde 0–1 oranı: x, y, genişlik, yükseklik).
const ZONE_RECT: Dictionary = {
	"matematik": Rect2(0.12, 0.06, 0.36, 0.42),
	"turkce": Rect2(0.52, 0.06, 0.36, 0.42),
	"hayat_bilgisi": Rect2(0.11, 0.48, 0.38, 0.40),
	"fen": Rect2(0.51, 0.48, 0.39, 0.40),
}
## Adanın yürünebilir üst yüzeyi (kum diski): görsel içinde 0–1 oranıyla elips merkezi ve yarıçapları.
## Rozet ve ağaç evi bu yüzeyde durur; süsler yalnız bu elipsin içine konur (kıyı, kenar ve deniz dışarıda).
const SURFACE_CENTER: Vector2 = Vector2(0.50, 0.50)
const SURFACE_RADII: Vector2 = Vector2(0.40, 0.43)
const TREE_ZONE: Rect2 = Rect2(0.41, 0.18, 0.18, 0.40)
const TEXT_COLOR: Color = ClayStyle.INK
const BADGE_FONT_SIZE: int = 36
const BADGE_ICON: float = 88.0
const BADGE_MIN_HEIGHT: float = 128.0
## Kilitli lab'ın üstündeki sisin alanı (adanın içinde kalır).
const FEN_MIN_GRADE: int = 3

var app: Node = AppState

var _grade: int = 1
var _buttons: Dictionary = {}
var _zones: Dictionary = {}
var _tree_button: Button = null
var _tree_zone: Button = null
var _album_button: Button = null
var _avatar_button: Button = null
var _island: Control = null
var _busy: bool = false
var _wish_view: Control = null
## Tamamlanan yapıların küçük, dokunulamaz süsleri (ders -> yapı anahtarları, landmarks.json sırasıyla).
var _decor_host: Control = null
var _decor_keys: Dictionary = {}
var _decor_nodes: Dictionary = {}

func _ready() -> void:
	_grade = app.current_grade()
	# Arka katman düz deniz rengidir; ada kırpılmadan sığar ve kenarları denize erir
	# (ekran 16:9 değilse arkada ikinci, büyütülmüş bir ada görünmesin).
	var sea: ColorRect = ColorRect.new()
	sea.name = "Sea"
	sea.color = SEA_COLOR
	sea.set_anchors_preset(Control.PRESET_FULL_RECT)
	sea.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sea)
	_island = _image("map.island")
	_island.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fade: ShaderMaterial = ShaderMaterial.new()
	fade.shader = EDGE_FADE
	_island.material = fade
	add_child(_island)
	_island.set("stretch_mode", TextureRect.STRETCH_SCALE)

	for subject: String in visible_subjects():
		var zone: Button = _zone_button()
		zone.pressed.connect(func() -> void: tap_region(subject))
		add_child(zone)
		_zones[subject] = zone
	_tree_zone = _zone_button()
	_tree_zone.pressed.connect(tap_tree_house)
	add_child(_tree_zone)

	for subject: String in visible_subjects():
		var region: String = app.content.SUBJECT_REGION[subject]
		var b: Button = _badge(region)
		b.pressed.connect(func() -> void: tap_region(subject))
		add_child(b)
		_buttons[subject] = b

	_tree_button = _badge("agac_ev")
	_tree_button.pressed.connect(tap_tree_house)
	add_child(_tree_button)

	# Süsler bölge alanlarının üstünde, rozetlerin altında; girdiyi hiç yakalamaz.
	_decor_host = Control.new()
	_decor_host.name = "Decor"
	_decor_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_decor_host.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_decor_host)
	move_child(_decor_host, _tree_zone.get_index() + 1)
	rebuild_decor()

	var replay: Button = (load("res://scenes/components/replay_voice_button.tscn") as PackedScene).instantiate() as Button
	replay.position = Vector2(24, 24)
	add_child(replay)

	_album_button = _corner_button()
	_album_button.set("icon_key", "ui.album")
	_album_button.offset_left = -304.0
	_album_button.offset_right = -176.0
	_album_button.pressed.connect(open_album)
	add_child(_album_button)

	_avatar_button = _corner_button()
	_avatar_button.set("icon_key", _avatar_key())
	_avatar_button.pressed.connect(func() -> void: app.goto("profile_select"))
	add_child(_avatar_button)

	resized.connect(_layout)
	_layout()
	_layout.call_deferred()

	app.session_timer.limit_reached.connect(_on_limit_reached)
	app.audio.play_music("music.menu")
	_intro_then_wish()

func _exit_tree() -> void:
	if app != null and app.session_timer.limit_reached.is_connected(_on_limit_reached):
		app.session_timer.limit_reached.disconnect(_on_limit_reached)

# --- B2: Bilge'nin küçük isteği ---

## Giriş satırı (ve gerekirse ön uyarı); balon bu oturumda gösterilebilecekse satır bitince belirir.
func _intro_then_wish() -> void:
	if not _wish_allowed():
		BreakNotice.intro(self, app, INTRO_LINE)
		return
	await BreakNotice.intro(self, app, INTRO_LINE, true, WISH_INTRO_TIMEOUT_S)
	if is_inside_tree() and not _busy and _wish_allowed():
		_show_wish(BilgeWish.pick_map(app.session_timer.effective_day(), _wish_regions()))

func _wish_allowed() -> bool:
	var timer: Node = app.session_timer
	return BilgeWish.can_show(app.wish_shown, BreakAdvisor.near_end(timer.remaining_seconds()), timer.is_locked())

## Profilin sınıfında içeriği olan, haritada görünen ders bölgeleri.
func _wish_regions() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for subject: String in visible_subjects():
		if not app.content.units(_grade, subject).is_empty():
			out.append(subject)
	return out

func _show_wish(wish: Dictionary) -> void:
	if wish.is_empty():
		return
	var key: String = TREE_ICON
	if str(wish["kind"]) == "region":
		key = "region.%s.icon" % str(app.content.SUBJECT_REGION[str(wish["target"])])
	app.wish_shown = true
	_wish_view = WISH_BALLOON.new() as Control
	_wish_view.set("app", app)
	add_child(_wish_view)
	_wish_view.call("setup", wish, key, WISH_MARGIN, WISH_MARGIN)

## Balon ve Bilge (bu girişte istek yoksa null).
func wish_view() -> Control:
	return _wish_view

## Çocuk istenen yere gitti: balon teşekkürsüz kalkar.
func _wish_done(kind: String, target: String) -> void:
	if _wish_view == null:
		return
	var w: Dictionary = _wish_view.call("wish")
	if str(w.get("kind", "")) == kind and str(w.get("target", "")) == target:
		_wish_view.call("remove_balloon")

## Altyazı balonu üstte, kartların arasındaki şeritte.
func subtitle_placement() -> String:
	return "top"

## Bu sınıfta haritada hiç gösterilmeyen bölge (Fen, 3. sınıftan önce).
func region_hidden(subject: String) -> bool:
	return subject == "fen" and _grade < FEN_MIN_GRADE

## Bu sınıfta haritada görünen dersler (sırayla).
func visible_subjects() -> Array[String]:
	var out: Array[String] = []
	for subject: String in SUBJECTS:
		if not region_hidden(subject):
			out.append(subject)
	return out

## Bölge rozeti; bölge bu sınıfta gizliyse null.
func region_button(subject: String) -> Button:
	return _buttons.get(subject) as Button

## Bölgenin dokunma alanı; bölge bu sınıfta gizliyse null.
func region_zone(subject: String) -> Button:
	return _zones.get(subject) as Button

func tree_button() -> Button:
	return _tree_button

## Ada görselinin ekrandaki dikdörtgeni (sığdırılmış, ortalanmış).
func island_rect() -> Rect2:
	var view: Vector2 = size if size.x > 0.0 and size.y > 0.0 else get_viewport_rect().size
	var s: float = minf(view.x / ISLAND_SIZE.x, view.y / ISLAND_SIZE.y)
	var shown: Vector2 = ISLAND_SIZE * s
	return Rect2((view - shown) / 2.0, shown)

## Bölge adını okutur ve patikaya geçer. Bu sınıfta gizli bölgeye dokunma yok sayılır.
func tap_region(subject: String) -> void:
	if _busy or region_hidden(subject):
		return
	_busy = true
	_wish_done("region", subject)
	var region: String = app.content.SUBJECT_REGION[subject]
	await NarrationWait.say(self, app.narrator, "vo.bolge.%s" % region)
	if is_inside_tree():
		app.goto("region_path", {"subject": subject})

## Ağaç evinin adını okutur, sonra Bilge'nin Ağaç Evi açılır.
func tap_tree_house() -> void:
	if _busy:
		return
	_busy = true
	_wish_done("tree_house", "")
	await NarrationWait.say(self, app.narrator, "vo.bolge.agac_ev")
	if is_inside_tree():
		app.goto("tree_house")

func open_album() -> void:
	app.goto("album")

func _on_limit_reached() -> void:
	app.goto("session_end")

func _avatar_key() -> String:
	for p: Dictionary in app.progress.profiles():
		if str(p["id"]) == app.profile_id:
			return str(p["avatar"])
	return ""

## Ada ve rozetleri ekran boyutuna göre yerleştirir.
func _layout() -> void:
	var r: Rect2 = island_rect()
	_island.position = r.position
	_island.size = r.size
	for subject: String in visible_subjects():
		_place_zone(_zones[subject] as Button, ZONE_RECT[subject], r)
		_place_badge(_buttons[subject] as Button, BADGE_ANCHOR[subject], r)
	_place_zone(_tree_zone, TREE_ZONE, r)
	_place_badge(_tree_button, TREE_ANCHOR, r)
	_place_decor()

## Profilin kurulmuş bölümlerinden ders başına yapı anahtarlarını çıkarır ve süsleri yeniden kurar.
func rebuild_decor() -> void:
	_decor_keys = _built_landmarks()
	_place_decor()

## ders -> yapı anahtarları (tekrarsız, landmarks.json sırasıyla). Yapı anahtarı tek derse aittir.
func _built_landmarks() -> Dictionary:
	var res: Dictionary = {}
	var data: Dictionary = app.content.landmarks()
	var seg_landmark: Dictionary = UnitRules.segment_landmarks(data)
	var built_by: Dictionary = {}
	for seg: String in app.progress.landmarks_shown(app.profile_id):
		var parts: PackedStringArray = seg.split(".")
		if parts.size() < 2 or not seg_landmark.has(seg):
			continue
		var subject: String = parts[1]
		if not visible_subjects().has(subject):
			continue
		var set: Dictionary = built_by.get(subject, {})
		set[str(seg_landmark[seg])] = true
		built_by[subject] = set
	var order: Array = (data.get("landmarks", {}) as Dictionary).keys()
	for subject: String in built_by:
		var keys: Array[String] = []
		for k: Variant in order:
			if (built_by[subject] as Dictionary).has(k):
				keys.append(str(k))
		res[subject] = keys
	return res

## Süsleri bölge alanlarına dizer; rozet, ağaç ev, köşe düğmeleri ve istek balonu alanı boş kalır.
func _place_decor() -> void:
	if _decor_host == null:
		return
	for c: Node in _decor_host.get_children():
		_decor_host.remove_child(c)
		c.free()
	_decor_nodes.clear()
	var view: Vector2 = size if size.x > 0.0 and size.y > 0.0 else get_viewport_rect().size
	var avoid: Array[Rect2] = [
		_tree_button.get_rect().grow(8.0),
		_tree_zone.get_rect(),
		# Tekrar dinle (sol üst), albüm ve avatar (sağ üst), istek balonu ve Bilge (sol alt).
		Rect2(0.0, 0.0, 176.0, 176.0),
		Rect2(view.x - 320.0, 0.0, 320.0, 176.0),
		Rect2(0.0, view.y - 390.0, 240.0, 390.0),
	]
	# Bütün rozetler her dersin süsü için kaçınılan alandır (komşu bölgenin rozetinin üstüne de binmez).
	for subject: String in visible_subjects():
		avoid.append((_buttons[subject] as Button).get_rect().grow(8.0))
	for subject: String in visible_subjects():
		var keys: Array = _decor_keys.get(subject, [])
		if keys.is_empty():
			continue
		var local: Array[Rect2] = avoid
		var zone: Control = _zones[subject] as Control
		var slots: Array[Rect2] = MapDecor.slots(keys.size(), decor_area(subject), local, island_rect().size.x / ISLAND_SIZE.x, surface_rect())
		var made: Array[Control] = []
		for i: int in slots.size():
			var d: Control = _decor_piece(str(keys[i]))
			d.position = slots[i].position
			d.size = slots[i].size
			_decor_host.add_child(d)
			made.append(d)
		_decor_nodes[subject] = made

## Tek süs: yapı görseli, yoksa yazısız renkli kil yer tutucu. Girdiyi yakalamaz, oynamaz.
func _decor_piece(key: String) -> Control:
	var tex: Texture2D = AssetRegistry.texture("landmark.%s" % key)
	var d: Control
	if tex != null:
		var tr: TextureRect = TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		d = tr
	else:
		var p: Panel = Panel.new()
		p.add_theme_stylebox_override("panel", ClayStyle.panel_box(AssetPaths.placeholder_color("landmark.%s" % key), 20))
		d = p
	d.name = "Decor_%s" % key
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return d

## Dersin süs alanı: adanın kendi çeyreği (Matematik sol üst, Türkçe sağ üst, Hayat Bilgisi sol alt,
## Fen sağ alt). Yüzey elipsi ve kaçınılan alanlar bunu ayrıca daraltır.
func decor_area(subject: String) -> Rect2:
	var r: Rect2 = island_rect()
	var right: bool = subject == "turkce" or subject == "fen"
	var bottom: bool = subject == "hayat_bilgisi" or subject == "fen"
	return Rect2(r.position + Vector2(0.5 if right else 0.0, 0.5 if bottom else 0.0) * r.size, r.size * 0.5)

## Yürünebilir yüzey elipsinin ekrandaki sınır dikdörtgeni.
func surface_rect() -> Rect2:
	var r: Rect2 = island_rect()
	var c: Vector2 = r.position + SURFACE_CENTER * r.size
	var rad: Vector2 = SURFACE_RADII * r.size
	return Rect2(c - rad, rad * 2.0)

## Haritadaki süsler (ders sırasıyla).
func decor_nodes() -> Array[Control]:
	var out: Array[Control] = []
	for subject: String in visible_subjects():
		out.append_array(decor_nodes_of(subject))
	return out

func decor_nodes_of(subject: String) -> Array[Control]:
	var out: Array[Control] = []
	out.assign(_decor_nodes.get(subject, []))
	return out

## Dersin kurulmuş yapı anahtarları (yerleşemeyenler dahil).
func decor_keys(subject: String) -> Array:
	return _decor_keys.get(subject, [])

func _place_zone(c: Control, z: Rect2, r: Rect2) -> void:
	c.position = r.position + z.position * r.size
	c.size = z.size * r.size

func _place_badge(b: Button, anchor: Vector2, r: Rect2) -> void:
	var plaque: Control = b.get_child(0) as Control
	var s: Vector2 = plaque.get_combined_minimum_size()
	s.y = maxf(s.y, BADGE_MIN_HEIGHT)
	b.custom_minimum_size = s
	b.size = s
	plaque.position = Vector2.ZERO
	plaque.size = s
	b.position = r.position + anchor * r.size - s / 2.0

func _image(key: String) -> Control:
	var img: Control = (load("res://scenes/components/asset_image.tscn") as PackedScene).instantiate() as Control
	img.set("key", key)
	return img

func _corner_button() -> Button:
	var b: Button = (load("res://scenes/components/big_button.tscn") as PackedScene).instantiate() as Button
	b.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	b.offset_left = -152.0
	b.offset_top = 24.0
	b.offset_right = -24.0
	b.offset_bottom = 152.0
	return b

## Görselin bölge parçası üstündeki görünmez dokunma alanı.
func _zone_button() -> Button:
	var b: Button = Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.flat = true
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	return b

## Rozet plaketi: ikon sola yaslı, yazının sağında biraz daha boşluk.
func _clay_box(fill: Color, edge: Color) -> StyleBoxFlat:
	var box: StyleBoxFlat = ClayStyle.plaque_box(fill, edge, 48, 6, 6, 10, 12.0, 10.0)
	box.content_margin_right = 26.0
	box.content_margin_bottom = 14.0
	return box

## Kil plaket rozet: bölge ikonu + bölge adı. Çocuk 0 her zaman plakettir.
func _badge(region: String) -> Button:
	var colors: Array = ClayStyle.REGION_BADGE[region]
	var fill: Color = colors[0]
	var edge: Color = colors[1]
	var b: Button = Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.flat = true
	for state: String in ["normal", "hover", "pressed", "focus", "disabled"]:
		b.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var plaque: PanelContainer = PanelContainer.new()
	plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plaque.add_theme_stylebox_override("panel", _clay_box(fill, edge))
	b.add_child(plaque)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plaque.add_child(row)
	var icon: Control = _image("region.%s.icon" % region)
	row.add_child(icon)
	icon.custom_minimum_size = Vector2(BADGE_ICON, BADGE_ICON)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label: Label = Label.new()
	label.text = Strings.t("region.%s" % region)
	label.add_theme_font_size_override("font_size", BADGE_FONT_SIZE)
	label.add_theme_color_override("font_color", TEXT_COLOR)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)
	b.button_down.connect(func() -> void: plaque.scale = Vector2(0.96, 0.96))
	b.button_up.connect(func() -> void: plaque.scale = Vector2.ONE)
	plaque.resized.connect(func() -> void: plaque.pivot_offset = plaque.size / 2.0)
	return b
