extends Control
## Bölge patikası: dersin bütün durakları yatay kaydırılabilir kıvrımlı, kalın kil bir yolda
## dizilir. Her durağın üstünde numaralı kil rozet vardır; açık durak hafifçe nabız atar.
## Ekrana sığmayan duraklar için kenarlarda kaydırma okları görünür. Dersin vadesi gelen
## çıktıları varsa sağ üstte Tekrar Bulutu durağı belirir (spec §3.4).
## Eşlenmiş derslerde o anki bölümün aralığında yapım alanı durur; yeni biten bölüm varsa
## girişte kamera oraya kayar ve çocuk yapıyı dokunarak kurar (BuildPlot).

const NarrationWait: GDScript = preload("res://scripts/ui/narration_wait.gd")
const LANDMARK_TOY: PackedScene = preload("res://scenes/components/landmark_toy.tscn")
const BUILD_PLOT: PackedScene = preload("res://scenes/components/build_plot.tscn")
const WISH_BALLOON: GDScript = preload("res://scenes/components/wish_balloon.gd")

## Bu sahnenin tekrar dinle için ayarladığı satır (çıkışta yalnızca bu temizlenir).
var _replay_id: String = ""

const MARGIN: float = PathLayout.MARGIN
const SPACING: float = PathLayout.SPACING
const STOP_SIZE: float = 200.0
const BASE_Y: float = 520.0
const AMPLITUDE: float = 200.0
const WAVE: float = 1.1
const CANVAS: Vector2 = Vector2(1920, 1080)
const STAR_SIZE: float = 68.0
## Yıldızlar durağın altında küçük bir yay çizer; durağın kendi genişliğinde kalır,
## komşu durağa ve halesine hiç taşmaz.
const STAR_STEP: float = 72.0
const STAR_ARC: float = 14.0
## Hale dahil bir durağın kapladığı kare.
const FOOTPRINT: float = STOP_SIZE + 60.0
## Kil patika katmanları (alttan üste): gölge, koyu kenar, gövde, üst parlaklık.
const PATH_SHADOW: Color = ClayStyle.SHADOW
const PATH_EDGE: Color = ClayStyle.CLAY_EDGE
const PATH_BODY: Color = ClayStyle.SAND
const PATH_SHINE: Color = Color(ClayStyle.IVORY, 0.85)
const PATH_WIDTH: float = 70.0
const PATH_EDGE_WIDTH: float = 10.0
const PATH_SHADOW_OFFSET: Vector2 = Vector2(0, 14)
const PATH_SHINE_OFFSET: Vector2 = Vector2(0, -14)
const PATH_SHINE_WIDTH: float = 14.0
## Numara rozeti.
const NUMBER_SIZE: float = 84.0
const NUMBER_FONT_SIZE: int = 52
const NUMBER_FILL: Color = ClayStyle.IVORY
const NUMBER_EDGE: Color = ClayStyle.CLAY_EDGE
const NUMBER_TEXT: Color = ClayStyle.INK
## Açık durağın nabzı.
const PULSE_SCALE: float = 1.07
const PULSE_SECONDS: float = 0.9
## Hareket azaltılmışken açık durağın halka kalınlığı.
const STATIC_RING_WIDTH: float = 10.0
## Kaydırma okları.
const ARROW_SIZE: float = 136.0
const ARROW_MARGIN: float = 24.0
const ARROW_FILL: Color = ClayStyle.APRICOT
const ARROW_INK: Color = ClayStyle.TITLE_INK
const ARROW_STEP: float = 760.0
const ARROW_SCROLL_SECONDS: float = 0.45
const GLOW_COLOR: Color = ClayStyle.GLOW
const SHAKE_PIXELS: float = 14.0
## Tekrar Bulutu durağı: ev düğmesinin solunda, durakların üstündeki şeritte.
const CLOUD_SIZE: Vector2 = Vector2(224, 176)
const CLOUD_RIGHT: float = 176.0
const CLOUD_TOP: float = 16.0
## Bölüm yapısı, tabela ve avatar boyutları (patika içeriği px).
const LANDMARK_SIZE: float = 240.0
const SIGNPOST_SIZE: float = 120.0
const AVATAR_SIZE: float = 120.0
## Yapım alanı yapının yerini ve boyunu alır (BuildPlot 240×240).
const PLOT_SIZE: float = LANDMARK_SIZE
## Tabela durağın solunda (durak kenarına bitişik); avatar solunda ve üstünde.
const SIGNPOST_OFFSET: Vector2 = Vector2(-STOP_SIZE / 2.0 - SIGNPOST_SIZE, -SIGNPOST_SIZE / 2.0)
const AVATAR_OFFSET: Vector2 = Vector2(-STOP_SIZE / 2.0 - AVATAR_SIZE, -STOP_SIZE / 2.0 - AVATAR_SIZE - 10.0)
const AVATAR_HOP_HEIGHT: float = 120.0
const TOUCH_LINE: String = "vo.yapi.dokun"
const BUILD_LINE: String = "vo.yapi.insa"
## Ön uyarı denetiminin aralığı (sn): süre azalınca yapım alanı kaldırılır.
const PLOT_CHECK_S: float = 1.0

var app: Node = AppState
var args: Dictionary = {}
var subject: String = ""

var _region: String = ""
var _ids: Array[String] = []
var _states: Dictionary = {}
var _buttons: Dictionary = {}
var _highlight: String = ""
var _scroll: ScrollContainer = null
var _pulsing: Dictionary = {}
var _static_ring: Dictionary = {}
var _stars: Dictionary = {}
var _centers: Dictionary = {}
var _arrow_left: Button = null
var _arrow_right: Button = null
var _navigating: bool = false
var _review_button: Button = null
## Eşlenmiş bölümler, her durağın önündeki boşluk sayısı ve patikadaki yapı/avatar düğümleri.
var _segments: Array[Dictionary] = []
var _segment_ends: PackedStringArray = PackedStringArray()
var _gaps: PackedInt32Array = PackedInt32Array()
var _landmarks: Dictionary = {}
var _signposts: int = 0
var _avatar: Control = null
var _avatar_target: Vector2 = Vector2.ZERO
## Patika içeriği (kaydırılan katman) ve ilk odak x'i.
var _content: Control = null
var _focus_x: float = -1.0
## Bu girişte oynatılacak ilk bekleyen inşa ("" yoksa), alan ve inşa düğümleri.
var _pending: PackedStringArray = PackedStringArray()
var _plot: Control = null
var _build_node: Control = null
var _build_seg: String = ""
var _building: bool = false
var _build_slide_animated: bool = false
var _plot_check_s: float = 0.0
## Vurgulu durağın halesi (tek); ilk yerleşim bitene dek tutulan kaydırma değeri (-1 yok).
var _glow_node: Control = null
var _held_scroll: int = -1
var _slide_tween: Tween = null
var _wish_view: Control = null

func _ready() -> void:
	app.session_timer.limit_reached.connect(_on_limit_reached)

func _exit_tree() -> void:
	if app != null and app.narrator != null:
		app.narrator.clear_replay_line(_replay_id)
	if app != null and app.session_timer.limit_reached.is_connected(_on_limit_reached):
		app.session_timer.limit_reached.disconnect(_on_limit_reached)

func enter(a: Dictionary) -> void:
	args = a
	subject = str(a.get("subject", ""))
	_region = str(app.content.SUBJECT_REGION.get(subject, ""))
	for u: Dictionary in app.content.units(app.current_grade(), subject):
		for n: Dictionary in u["nodes"]:
			if n.has("id"):
				_ids.append(str(n["id"]))
	if _ids.is_empty():
		_coming_soon()
		return
	var highlight: String = str(a.get("highlight", ""))
	_highlight = highlight if _ids.has(highlight) else ""
	_prepare_segments()
	_build()
	app.audio.play_music("music." + _region)
	# Yalnızca ilk (geçerli) bekleyen inşa oynar; diğerleri sonraki girişlere kalır.
	var seg: String = _first_playable_build()
	if seg != "":
		_play_build(seg)
		return
	if _focus_x >= 0.0:
		_jump_to(_focus_x)
	_add_plot()
	_start_entry_line()

## İlk oynatılabilir bekleyen inşa. Yapı verisi ya da yeri olmayan bölüm gösterilmiş sayılır
## (uyarıyla), yoksa sonraki bütün inşaları sonsuza dek bekletirdi.
func _first_playable_build() -> String:
	for seg: String in _pending:
		if not _landmark_info(seg).is_empty() and _gap_center(seg) != null:
			return seg
		push_warning("region_path: %s bölümünün yapı verisi ya da yeri yok; inşa atlandı" % seg)
		app.progress.mark_build_shown(app.profile_id, seg)
	return ""

## Giriş yönergesi; inşa varsa inşadan sonra söylenir.
func _start_entry_line() -> void:
	var full_id: String = "vo.genel.tekrar_bulutu" if _review_button != null else "vo.genel.durak_sec"
	# Kısa hâl söylense de tekrar dinleme düğmesi tam satırı çalar.
	_set_replay(full_id)
	_say_entry_line(app.progress.general_line(app.profile_id, full_id))

func _set_replay(id: String) -> void:
	app.narrator.clear_replay_line(_replay_id)
	_replay_id = id
	app.narrator.set_replay_line(id)

## İçeriği olmayan ders: Bilge "yakında" der, harita açılır.
func _coming_soon() -> void:
	await NarrationWait.say(self, app.narrator, "vo.genel.yakinda")
	if is_inside_tree():
		app.goto("world_map")

func stop_ids() -> Array[String]:
	return _ids

func stop_state(node_id: String) -> String:
	return str(_states.get(node_id, ""))

## Parlayan (yeni açılan) durak; yoksa "".
func highlighted() -> String:
	return _highlight

func stop_button(node_id: String) -> Button:
	return _buttons[node_id] as Button

## Durağın rozetindeki numara (1'den başlar).
func stop_number(node_id: String) -> int:
	return _ids.find(node_id) + 1

## Durak nabız atıyor mu (yalnızca açık durak, hareket azaltılmamışsa).
func stop_pulsing(node_id: String) -> bool:
	return bool(_pulsing.get(node_id, false))

## Açık durak işaretli mi: nabız atıyor ya da (hareket azaltılmışsa) hareketsiz kalın halka var.
func stop_marked(node_id: String) -> bool:
	return stop_pulsing(node_id) or bool(_static_ring.get(node_id, false))

## Kilitliyse hafifçe sallanır; açık ya da tamamsa dersi başlatır.
func tap_stop(node_id: String) -> void:
	if _navigating or _building or not _states.has(node_id):
		return
	if _states[node_id] == "locked":
		_shake(_buttons[node_id] as Button)
		return
	_navigating = true
	app.goto("lesson", {"node_id": node_id})

## Tekrar Bulutu durağı (vadesi gelen çıktı yoksa null).
func review_button() -> Button:
	return _review_button

## Tekrar Bulutu oturumunu başlatır.
func tap_review() -> void:
	if _navigating or _building or _review_button == null:
		return
	_navigating = true
	app.goto("lesson", {"review": subject})

func _on_limit_reached() -> void:
	app.goto("session_end")

func _stop_center(i: int) -> Vector2:
	return Vector2(PathLayout.stop_x(i, _gaps[i]), BASE_Y + sin(i * WAVE) * AMPLITUDE)

func _build() -> void:
	var bg: Control = _image("region.%s.bg" % _region)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.set("stretch_mode", TextureRect.STRETCH_KEEP_ASPECT_COVERED)

	_scroll = ScrollContainer.new()
	_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	# İnce varsayılan kaydırma çubuğu gizli; sürükleyerek ya da oklarla kaydırılır.
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	var content: Control = Control.new()
	content.custom_minimum_size = Vector2(_content_width(), CANVAS.y)
	_scroll.add_child(content)
	_content = content

	var points: PackedVector2Array = _path_points()
	content.add_child(_path_line(points, PATH_SHADOW, PATH_WIDTH + PATH_EDGE_WIDTH * 2.0, PATH_SHADOW_OFFSET))
	content.add_child(_path_line(points, PATH_EDGE, PATH_WIDTH + PATH_EDGE_WIDTH * 2.0, Vector2.ZERO))
	content.add_child(_path_line(points, PATH_BODY, PATH_WIDTH, Vector2.ZERO))
	content.add_child(_path_line(points, PATH_SHINE, PATH_SHINE_WIDTH, PATH_SHINE_OFFSET))

	_add_signposts(content)
	_focus_x = -1.0
	for i: int in _ids.size():
		var id: String = _ids[i]
		var state: String = app.progress.node_state(app.profile_id, id)
		_states[id] = state
		var c: Vector2 = _stop_center(i)
		if id == _highlight:
			_glow_node = _glow(c)
			content.add_child(_glow_node)
		if _focus_x < 0.0 and (id == _highlight or (_highlight == "" and state == "open")):
			_focus_x = c.x
		var b: Button = _stop_button(state)
		b.position = c - b.size / 2.0
		b.pressed.connect(tap_stop.bind(id))
		content.add_child(b)
		_buttons[id] = b
		b.add_child(_number_badge(i + 1))
		if state == "open":
			_pulsing[id] = _pulse(b)
			if not bool(_pulsing[id]):
				_add_static_ring(b)
				_static_ring[id] = true
		if state != "locked":
			var row: Control = _star_row(c, int(app.progress.best_stars(app.profile_id, id)))
			content.add_child(row)
			_stars[id] = row
		_centers[id] = c
	# Vurgulu ya da açık durak yoksa (ders bitti) odak son duraktır; yoksa inşa kayması
	# patikanın başından bütün yolu süpürürdü.
	if _focus_x < 0.0 and not _ids.is_empty():
		_focus_x = _stop_center(_ids.size() - 1).x
	_add_landmarks(content)
	_add_avatar(content)

	_scroll.get_h_scroll_bar().value_changed.connect(func(_v: float) -> void: _update_arrows())
	_scroll.get_h_scroll_bar().changed.connect(_on_scroll_bar_changed)
	_arrow_left = _arrow_button(-1)
	_arrow_right = _arrow_button(1)
	add_child(_arrow_left)
	add_child(_arrow_right)
	_update_arrows.call_deferred()

	var replay: Button = (load("res://scenes/components/replay_voice_button.tscn") as PackedScene).instantiate() as Button
	replay.position = Vector2(24, 24)
	add_child(replay)
	var home: Button = (load("res://scenes/components/big_button.tscn") as PackedScene).instantiate() as Button
	home.set("icon_key", "ui.home")
	home.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	home.offset_left = -152.0
	home.offset_top = 24.0
	home.offset_right = -24.0
	home.offset_bottom = 152.0
	home.name = "HomeButton"
	# İnşa sırasında da çalışır; yarım kalan inşa bekleyen kalır.
	home.pressed.connect(func() -> void: app.goto("world_map"))
	add_child(home)
	if not app.progress.review_codes(app.profile_id, subject).is_empty():
		_review_button = _cloud_button()
		add_child(_review_button)

## Tekrar Bulutu: hafifçe süzülen kil bulut; hareket azaltılmışsa sabit durur.
func _cloud_button() -> Button:
	var b: Button = Button.new()
	b.name = "ReviewCloud"
	b.focus_mode = Control.FOCUS_NONE
	for st: String in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	b.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	b.offset_left = -CLOUD_RIGHT - CLOUD_SIZE.x
	b.offset_right = -CLOUD_RIGHT
	b.offset_top = CLOUD_TOP
	b.offset_bottom = CLOUD_TOP + CLOUD_SIZE.y
	var img: Control = _image("map.stop_review")
	img.set_anchors_preset(Control.PRESET_FULL_RECT)
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(img)
	img.set("stretch_mode", TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	b.pressed.connect(tap_review)
	_pulse(b)
	return b

## Patika eğrisi: ilk duraktan son durağa yumuşak sinüs; bölüm aralıklarında x doğrusal ilerler.
func _path_points() -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	if _ids.size() == 1:
		var c: Vector2 = _stop_center(0)
		return PackedVector2Array([c, c])
	const PER_STOP: int = 12
	for i: int in _ids.size() - 1:
		var x0: float = _stop_center(i).x
		var x1: float = _stop_center(i + 1).x
		for k: int in PER_STOP:
			var f: float = float(k) / float(PER_STOP)
			pts.append(Vector2(lerpf(x0, x1, f), BASE_Y + sin((i + f) * WAVE) * AMPLITUDE))
	pts.append(_stop_center(_ids.size() - 1))
	return pts

## Patika içeriğinin genişliği; son durak bir bölüm sonuysa yapı için ek boşluk bırakılır.
func _content_width() -> float:
	var last: int = _ids.size() - 1
	var w: float = PathLayout.stop_x(last, _gaps[last]) + MARGIN
	if _segment_ends.has(_ids[last]):
		w += float(MotivationConfig.LANDMARK_GAP_PX)
	return w

func _path_line(points: PackedVector2Array, color: Color, width: float, offset: Vector2) -> Line2D:
	var line: Line2D = Line2D.new()
	line.points = points
	line.position = offset
	line.width = width
	line.default_color = color
	line.joint_mode = Line2D.LINE_JOINT_ROUND
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	line.antialiased = true
	return line

## Durağın üst ortasına taşan kil numara rozeti (rakam).
func _number_badge(n: int) -> Control:
	var badge: Panel = Panel.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.size = Vector2(NUMBER_SIZE, NUMBER_SIZE)
	badge.position = Vector2((STOP_SIZE - NUMBER_SIZE) / 2.0, -NUMBER_SIZE * 0.55)
	badge.add_theme_stylebox_override("panel", ClayStyle.plaque_box(NUMBER_FILL, NUMBER_EDGE, int(NUMBER_SIZE / 2.0), 5, 4, 6, 0.0, 0.0))
	var label: Label = Label.new()
	label.text = str(n)
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", NUMBER_FONT_SIZE)
	label.add_theme_color_override("font_color", NUMBER_TEXT)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(label)
	return badge

## Açık durak yavaşça büyüyüp küçülür; hareket azaltılmışsa sabit durur.
func _pulse(b: Button) -> bool:
	if app.reduce_motion():
		return false
	b.pivot_offset = b.size / 2.0
	var tw: Tween = b.create_tween().set_loops()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(b, "scale", Vector2(PULSE_SCALE, PULSE_SCALE), PULSE_SECONDS)
	tw.tween_property(b, "scale", Vector2.ONE, PULSE_SECONDS)
	return true

## Hareket azaltılmışken açık durağı gösteren kalın, hareketsiz halka (kodla çizilir).
func _add_static_ring(b: Button) -> void:
	var ring: Control = Control.new()
	ring.set_anchors_preset(Control.PRESET_FULL_RECT)
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.draw.connect(func() -> void:
		var c: Vector2 = ring.size / 2.0
		var r: float = minf(ring.size.x, ring.size.y) / 2.0 - STATIC_RING_WIDTH / 2.0
		ring.draw_arc(c, r, 0.0, TAU, 64, ClayStyle.CLAY_EDGE, STATIC_RING_WIDTH + 6.0, true)
		ring.draw_arc(c, r, 0.0, TAU, 64, ClayStyle.HONEY, STATIC_RING_WIDTH, true))
	b.add_child(ring)

## Kenardaki kaydırma oku (yön: -1 sol, 1 sağ); ok şekli çizilir, metin yoktur.
func _arrow_button(dir: int) -> Button:
	var b: Button = Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(ARROW_SIZE, ARROW_SIZE)
	# Alt köşelerde: durakların ve yıldız sıralarının altında kalır.
	var preset: Control.LayoutPreset = Control.PRESET_BOTTOM_RIGHT if dir > 0 else Control.PRESET_BOTTOM_LEFT
	b.set_anchors_preset(preset)
	b.offset_top = -ARROW_SIZE - ARROW_MARGIN
	b.offset_bottom = -ARROW_MARGIN
	if dir > 0:
		b.offset_left = -ARROW_SIZE - ARROW_MARGIN
		b.offset_right = -ARROW_MARGIN
	else:
		b.offset_left = ARROW_MARGIN
		b.offset_right = ARROW_SIZE + ARROW_MARGIN
	ClayStyle.style_button(b, ARROW_FILL, int(ARROW_SIZE / 2.0))
	b.draw.connect(func() -> void:
		var c: Vector2 = b.size / 2.0 + Vector2(6.0 * dir, -2.0)
		var w: float = ARROW_SIZE * 0.22
		var tri: PackedVector2Array = PackedVector2Array([
			c + Vector2(w * dir, 0), c + Vector2(-w * 0.8 * dir, -w), c + Vector2(-w * 0.8 * dir, w)])
		b.draw_colored_polygon(tri, ARROW_INK))
	b.pressed.connect(func() -> void: _scroll_by(ARROW_STEP * dir))
	return b

func _scroll_by(dx: float) -> void:
	var bar: HScrollBar = _scroll.get_h_scroll_bar()
	var target: float = clampf(bar.value + dx, 0.0, maxf(bar.max_value - bar.page, 0.0))
	if app.reduce_motion():
		_scroll.scroll_horizontal = int(target)
		return
	var tw: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_scroll, "scroll_horizontal", int(target), ARROW_SCROLL_SECONDS)

## Okları yalnızca o yönde görünmeyen durak kaldıysa gösterir.
func _update_arrows() -> void:
	if _scroll == null or _arrow_left == null:
		return
	var bar: HScrollBar = _scroll.get_h_scroll_bar()
	var max_scroll: float = maxf(bar.max_value - bar.page, 0.0)
	_arrow_left.visible = bar.value > 1.0
	_arrow_right.visible = bar.value < max_scroll - 1.0

## Kamerayı x'i ortalayacak yere hemen koyar. ScrollContainer yerleşimi (kaydırma sınırı)
## ilk çizimden önce kurulur; o ana kadar değer `changed` ile yeniden uygulanır, böylece ilk
## karede kamera 0'da görünmez.
func _jump_to(x: float) -> void:
	var to: int = int(x - CANVAS.x / 2.0)
	_held_scroll = to
	_scroll.scroll_horizontal = to
	await get_tree().process_frame
	if is_inside_tree() and _held_scroll == to:
		_held_scroll = -1

func _on_scroll_bar_changed() -> void:
	if _held_scroll >= 0:
		_scroll.scroll_horizontal = _held_scroll
	_update_arrows()

func _stop_button(state: String) -> Button:
	var b: Button = Button.new()
	b.custom_minimum_size = Vector2(STOP_SIZE, STOP_SIZE)
	b.size = Vector2(STOP_SIZE, STOP_SIZE)
	b.focus_mode = Control.FOCUS_NONE
	for st: String in ["normal", "hover", "pressed", "focus"]:
		b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	var img: Control = _image("map.stop_" + state)
	img.set_anchors_preset(Control.PRESET_FULL_RECT)
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(img)
	img.set("stretch_mode", TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	return b

## Üç yıldız durağın alt kenarında yay biçiminde (ortadaki biraz aşağıda).
func _star_row(center: Vector2, stars: int) -> Control:
	var row: Control = Control.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.position = Vector2(center.x, center.y + STOP_SIZE / 2.0 - STAR_SIZE * 0.35)
	var count: int = clampi(stars, 0, 3)
	for n: int in count:
		var s: Control = _image("ui.star")
		s.set("min_side", 0.0)
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(s)
		s.custom_minimum_size = Vector2(STAR_SIZE, STAR_SIZE)
		s.size = Vector2(STAR_SIZE, STAR_SIZE)
		# Yalnızca kazanılanlar çizilir, satırın ortasına dizilir.
		var dx: float = (float(n) - float(count - 1) / 2.0) * STAR_STEP
		var dy: float = STAR_ARC if (count == 3 and n == 1) else 0.0
		s.position = Vector2(dx - STAR_SIZE / 2.0, dy)
	return row

## Durağın yıldızlarının patika içeriğindeki dikdörtgenleri (kilitli durakta boş).
func star_rects(node_id: String) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var row: Control = _stars.get(node_id, null) as Control
	if row == null:
		return out
	for c: Node in row.get_children():
		var s: Control = c as Control
		out.append(Rect2(row.position + s.position, s.size))
	return out

## Durağın hale dahil kapladığı alan (patika içeriğinde); numara rozeti de bunun içindedir.
func stop_footprint(node_id: String) -> Rect2:
	var c: Vector2 = _centers.get(node_id, Vector2.ZERO)
	return Rect2(c - Vector2(FOOTPRINT, FOOTPRINT) / 2.0, Vector2(FOOTPRINT, FOOTPRINT))

## Yeni açılan durağın halesi; hareket azaltılmışsa sabit durur.
func _glow(center: Vector2) -> Control:
	var ring: Panel = Panel.new()
	var size_px: float = STOP_SIZE + 60.0
	ring.size = Vector2(size_px, size_px)
	ring.position = center - ring.size / 2.0
	ring.pivot_offset = ring.size / 2.0
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.set_meta("stop_glow", true)
	ring.add_theme_stylebox_override("panel", ClayStyle.soft_box(GLOW_COLOR, int(size_px / 2.0)))
	if not app.reduce_motion():
		var tw: Tween = ring.create_tween().set_loops()
		tw.tween_property(ring, "scale", Vector2(1.12, 1.12), 0.6)
		tw.tween_property(ring, "scale", Vector2.ONE, 0.6)
	return ring

func _shake(b: Button) -> void:
	if app.reduce_motion():
		return
	var x: float = b.position.x
	var tw: Tween = b.create_tween()
	tw.tween_property(b, "position:x", x - SHAKE_PIXELS, 0.05)
	tw.tween_property(b, "position:x", x + SHAKE_PIXELS, 0.1)
	tw.tween_property(b, "position:x", x, 0.05)

func _image(key: String) -> Control:
	var img: Control = (load("res://scenes/components/asset_image.tscn") as PackedScene).instantiate() as Control
	img.set("key", key)
	return img

# --- Bölüm yapıları, tabela ve avatar ---

## Eşlenmiş bölümleri okur, durak önü boşluklarını hesaplar. pending_builds çağrısı
## landmarks_shown alanını ilk girişte tohumlar (sonradan biten bölümler yapı seli yapmaz).
func _prepare_segments() -> void:
	_pending = app.progress.pending_builds(app.profile_id, app.current_grade(), subject)
	_segments = app.progress.landmark_segments(app.current_grade(), subject)
	_segment_ends = PackedStringArray()
	for s: Dictionary in _segments:
		var nodes: PackedStringArray = s["nodes"]
		if not nodes.is_empty():
			_segment_ends.append(nodes[nodes.size() - 1])
	_gaps = PathLayout.gaps_before(PackedStringArray(_ids), _segment_ends)

## Eşlenmiş her ünitenin ilk durağının önüne dokunulmaz tabela koyar.
func _add_signposts(content: Control) -> void:
	var prev_unit: String = ""
	for s: Dictionary in _segments:
		var unit: String = str(s["id"]).get_slice("#", 0)
		var nodes: PackedStringArray = s["nodes"]
		if unit == prev_unit or nodes.is_empty() or not _ids.has(nodes[0]):
			continue
		prev_unit = unit
		var sign_node: Control = _image("map.tabela")
		sign_node.set("min_side", 0.0)
		sign_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sign_node.custom_minimum_size = Vector2(SIGNPOST_SIZE, SIGNPOST_SIZE)
		sign_node.size = Vector2(SIGNPOST_SIZE, SIGNPOST_SIZE)
		sign_node.position = _stop_center(_ids.find(nodes[0])) + SIGNPOST_OFFSET
		content.add_child(sign_node)
		_signposts += 1

## İnşası gösterilmiş bölümlerin yapılarını aralığa koyar (landmarks_shown yalnızca bitmiş
## bölümlerle dolar). Yapılar durgundur; inşası gösterilmemiş bölüm için hiçbir şey (silüet
## bile) çizilmez.
func _add_landmarks(content: Control) -> void:
	var shown: PackedStringArray = app.progress.landmarks_shown(app.profile_id)
	for s: Dictionary in _segments:
		var seg_id: String = str(s["id"])
		# Kurulmuş yapı kaybolmaz: içerik güncellemesi bölüme bitmemiş durak eklese de çizilir.
		if not shown.has(seg_id):
			continue
		_place_landmark(content, seg_id)

## Bölümün yapısını aralığına LandmarkToy olarak koyar (veri ya da yer yoksa null).
func _place_landmark(content: Control, seg_id: String) -> Control:
	var d: Dictionary = _landmark_info(seg_id)
	var center: Variant = _gap_center(seg_id)
	if d.is_empty() or center == null:
		return null
	var toy: Control = LANDMARK_TOY.instantiate() as Control
	toy.set("app", app)
	toy.set("audio", app.audio)
	toy.custom_minimum_size = Vector2(LANDMARK_SIZE, LANDMARK_SIZE)
	toy.size = Vector2(LANDMARK_SIZE, LANDMARK_SIZE)
	toy.position = (center as Vector2) - toy.size / 2.0
	content.add_child(toy)
	var steps: Array = d.get("toy", []) if d.get("toy") is Array else []
	toy.call("setup", str(d.get("image", "")), steps, str(d.get("spin", "")), PackedStringArray(Avatars.KEYS))
	_landmarks[seg_id] = toy
	return toy

func _segment(seg_id: String) -> Dictionary:
	for s: Dictionary in _segments:
		if str(s["id"]) == seg_id:
			return s
	return {}

## Bölümün yapı verisi (landmarks.json); yoksa {}.
func _landmark_info(seg_id: String) -> Dictionary:
	var s: Dictionary = _segment(seg_id)
	if s.is_empty():
		return {}
	var data: Dictionary = (app.content.landmarks().get("landmarks", {}) as Dictionary)
	var info: Variant = data.get(str(s["landmark"]))
	return info if info is Dictionary else {}

## Bölümün son durağından sonraki aralığın ortası (patika içeriğinde); bulunamazsa null.
func _gap_center(seg_id: String) -> Variant:
	var nodes: PackedStringArray = _segment(seg_id).get("nodes", PackedStringArray())
	if nodes.is_empty():
		return null
	var end: int = _ids.find(nodes[nodes.size() - 1])
	if end < 0:
		return null
	return Vector2(PathLayout.landmark_x(end, _gaps[end]), BASE_Y + sin((end + 0.5) * WAVE) * AMPLITUDE)

## Çocuğun avatarı açık durağın sol üstünde durur; yeni açılan durağa zıplar.
func _add_avatar(content: Control) -> void:
	var open_i: int = _open_index()
	_avatar_target = _avatar_pos(open_i)
	_avatar = Control.new()
	_avatar.name = "Avatar"
	_avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_avatar.size = Vector2(AVATAR_SIZE, AVATAR_SIZE)
	var img: Control = _image(_avatar_key())
	img.set("min_side", 0.0)
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	img.set_anchors_preset(Control.PRESET_FULL_RECT)
	_avatar.add_child(img)
	content.add_child(_avatar)
	var from_i: int = open_i - 1
	var hops: bool = from_i >= 0 and _ids[open_i] == _highlight and not app.reduce_motion() and app.anim_scale > 0.0
	if not hops:
		_avatar.position = _avatar_target
		return
	_avatar.position = _avatar_pos(from_i)
	var start: Vector2 = _avatar.position
	var hop: Tween = _avatar.create_tween()
	hop.tween_method(func(t: float) -> void:
		_avatar.position = start.lerp(_avatar_target, t) + Vector2(0.0, -sin(t * PI) * AVATAR_HOP_HEIGHT),
		0.0, 1.0, MotivationConfig.AVATAR_HOP_S * app.anim_scale)
	hop.tween_callback(func() -> void: _avatar.position = _avatar_target)

## İlk açık durağın sırası; hepsi bitmişse son durak.
func _open_index() -> int:
	for i: int in _ids.size():
		if str(_states.get(_ids[i], "")) == "open":
			return i
	return _ids.size() - 1

func _avatar_pos(i: int) -> Vector2:
	return _stop_center(i) + AVATAR_OFFSET

func _avatar_key() -> String:
	for p: Dictionary in app.progress.profiles():
		if str(p["id"]) == app.profile_id:
			return str(p["avatar"])
	return ""

## Ana satırı söyler; patikada yapı varsa bitince "dokun" satırı profile bir kez söylenir,
## ardından Bilge'nin istek balonu belirebilir (B2).
func _say_entry_line(line: String) -> void:
	if _landmarks.is_empty():
		app.narrator.say(line)
		return
	await NarrationWait.say(self, app.narrator, line)
	if not is_inside_tree():
		return
	if app.progress.say_once(app.profile_id, TOUCH_LINE):
		await NarrationWait.say(self, app.narrator, TOUCH_LINE)
		if not is_inside_tree():
			return
	_offer_wish()

# --- B2: Bilge'nin küçük isteği ---

## Kurulmuş ve dokunulabilen bir yapıya dokunmayı ister: oturumda bir kez, inşa sürmüyorken,
## ön uyarı penceresinde ve süre dolmuşken değil.
func _offer_wish() -> void:
	if _wish_view != null or _building or _navigating:
		return
	var timer: Node = app.session_timer
	if not BilgeWish.can_show(app.wish_shown, BreakAdvisor.near_end(timer.remaining_seconds()), timer.is_locked()):
		return
	var wish: Dictionary = BilgeWish.pick_path(timer.effective_day(), _wish_toys())
	if wish.is_empty():
		return
	var seg: String = str(wish["target"])
	app.wish_shown = true
	_wish_view = WISH_BALLOON.new() as Control
	_wish_view.set("app", app)
	add_child(_wish_view)
	# Sol alt kaydırma okunun sağında, balon Bilge'nin yanında: ikisi de durak, hale ve yapı
	# bandının (en çok BASE_Y + AMPLITUDE + FOOTPRINT / 2) altında kalır, kaydırınca üstlerine binmez.
	_wish_view.call("setup", wish, str(_landmark_info(seg).get("image", "")), ARROW_SIZE + ARROW_MARGIN * 2.0, ARROW_MARGIN, true)
	(_landmarks[seg] as Control).connect("tapped", _on_wish_toy_tapped, CONNECT_ONE_SHOT)

## Patikada kurulmuş, dokunma tepkisi olan yapılar (bölüm sırasıyla); saygılı yapılar istenmez.
func _wish_toys() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for s: Dictionary in _segments:
		var seg: String = str(s["id"])
		var info: Dictionary = _landmark_info(seg)
		var steps: Variant = info.get("toy", [])
		if _landmarks.has(seg) and not bool(info.get("respectful", false)) and steps is Array and not (steps as Array).is_empty():
			out.append(seg)
	return out

func _on_wish_toy_tapped() -> void:
	if _wish_view != null:
		_wish_view.call("fulfill")

## Balon ve Bilge (bu girişte istek yoksa null).
func wish_view() -> Control:
	return _wish_view

## Patikada görünen yapıların bölüm kimlikleri.
func landmark_ids() -> PackedStringArray:
	return PackedStringArray(_landmarks.keys())

func landmark_toy(id: String) -> Control:
	return _landmarks.get(id, null) as Control

func signpost_count() -> int:
	return _signposts

func avatar_view() -> Control:
	return _avatar

## Avatarın durması gereken sol üst köşe (patika içeriğinde).
func avatar_target() -> Vector2:
	return _avatar_target

## Görünür yapım alanı ya da sürmekte olan inşa; yoksa null.
func build_plot() -> Control:
	if _building:
		return _build_node
	return _plot if _plot != null and is_instance_valid(_plot) else null

## İnşa sürüyor mu (durak ve Tekrar Bulutu kilitli).
func building() -> bool:
	return _building

## Bu girişte oynayan inşanın bölüm kimliği ("" yoksa).
func building_segment() -> String:
	return _build_seg

## İnşaya kamera yumuşak kaydı mı (hareket azaltılınca ya da anim_scale 0 iken false).
func build_slide_animated() -> bool:
	return _build_slide_animated

func home_button() -> Button:
	return get_node_or_null("HomeButton") as Button

# --- Yapım alanı ve inşa ---

## O anki bölümün aralığına yapım alanı koyar: bölümün yapısı yoksa, ön uyarı verilmemişse
## ve süre kilitli değilse. Gelecekteki bölümlerde alan yoktur.
func _add_plot() -> void:
	if _content == null or _segments.is_empty():
		return
	var seg: String = UnitRules.current_segment(_segments, app.progress.done_checker(app.profile_id))
	if seg == "" or _landmarks.has(seg) or not _plot_allowed():
		return
	var center: Variant = _gap_center(seg)
	if center == null:
		return
	_plot = _new_plot("plot", center as Vector2)
	_plot.call("setup", "", false, app.reduce_motion())

func _plot_allowed() -> bool:
	return not app.session_timer.is_locked() and not BreakAdvisor.near_end(app.session_timer.remaining_seconds())

func _new_plot(plot_mode: String, center: Vector2) -> Control:
	var p: Control = BUILD_PLOT.instantiate() as Control
	p.set("app", app)
	p.set("mode", plot_mode)
	p.position = center - Vector2(PLOT_SIZE, PLOT_SIZE) / 2.0
	_content.add_child(p)
	return p

## Süre ön uyarı eşiğine inince alan kaldırılır (anılmaz).
func _process(delta: float) -> void:
	if _plot == null:
		return
	_plot_check_s += delta
	if _plot_check_s < PLOT_CHECK_S:
		return
	_plot_check_s = 0.0
	if not _plot_allowed():
		_plot.queue_free()
		_plot = null

## Bekleyen inşayı oynatır: kamera aralığa kayar, "kuralım" satırı, dokunarak inşa.
## respectful yapıda satır ve dokunuş yoktur: yapı kayma sürerken belirmeye başlar (~1 sn).
func _play_build(seg: String) -> void:
	var info: Dictionary = _landmark_info(seg)
	var center: Vector2 = _gap_center(seg) as Vector2
	_building = true
	_build_seg = seg
	var respectful: bool = bool(info.get("respectful", false))
	_build_node = _new_plot("build", center)
	_build_node.connect("completed", _on_build_completed.bind(seg), CONNECT_ONE_SHOT)
	_build_slide_animated = not app.reduce_motion() and app.anim_scale > 0.0
	# Odak yoksa kayma 0'dan başlamaz: kamera doğrudan aralığa konur.
	if _focus_x < 0.0:
		_jump_to(center.x)
		_build_slide_animated = false
	if respectful:
		_build_node.call("setup", str(info.get("image", "")), true, app.reduce_motion())
		_slide_to(center.x, _focus_x)
		return
	await _slide_to(center.x, _focus_x)
	if not is_inside_tree():
		return
	_set_replay(BUILD_LINE)
	await NarrationWait.say(self, app.narrator, BUILD_LINE)
	if not is_inside_tree():
		return
	_build_node.call("setup", str(info.get("image", "")), false, app.reduce_motion())

## İnşa bitti: kaydedilir, yapı oyuncak olarak kalır, Bilge adını söyler; sonra kamera
## sıradaki açık durağa döner, durak vurgulanır ve giriş yönergesi söylenir.
func _on_build_completed(seg: String) -> void:
	app.progress.mark_build_shown(app.profile_id, seg)
	if _build_node != null:
		_build_node.queue_free()
	_build_node = null
	_place_landmark(_content, seg)
	var voice: String = str(_landmark_info(seg).get("voice", ""))
	if voice != "":
		await NarrationWait.say(self, app.narrator, voice)
		if not is_inside_tree():
			return
	_building = false
	var open_i: int = _open_index()
	var open_id: String = _ids[open_i]
	if str(_states.get(open_id, "")) == "open":
		_highlight_stop(open_id)
	_add_plot()
	_start_entry_line()
	await _slide_to(_stop_center(open_i).x, -1.0)

## Durağın arkasına durak halesi koyar; önceki vurgunun halesi kalkar (ekranda tek hale).
func _highlight_stop(id: String) -> void:
	if _highlight == id and _glow_node != null:
		return
	_highlight = id
	if _glow_node != null and is_instance_valid(_glow_node):
		_glow_node.queue_free()
	var b: Button = _buttons[id] as Button
	_glow_node = _glow(_centers[id] as Vector2)
	_content.add_child(_glow_node)
	_content.move_child(_glow_node, b.get_index())

## Kamerayı x'i ortalayacak şekilde kaydırır; hareket azaltılınca ya da anim_scale 0 iken doğrudan.
## from_x >= 0 ise kayma oradan başlar.
## Yeni kayma öncekini keser.
func _slide_to(x: float, from_x: float) -> void:
	if _slide_tween != null and _slide_tween.is_valid():
		_slide_tween.kill()
	var secs: float = MotivationConfig.CAMERA_SLIDE_S * app.anim_scale
	if app.reduce_motion() or secs <= 0.0:
		_jump_to(x)
		return
	if from_x >= 0.0:
		_jump_to(from_x)
	# Kaydırma sınırı ilk yerleşimden sonra hazır olur.
	await get_tree().process_frame
	if not is_inside_tree():
		return
	_held_scroll = -1
	var tw: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_slide_tween = tw
	tw.tween_property(_scroll, "scroll_horizontal", int(x - CANVAS.x / 2.0), secs)
	await tw.finished
