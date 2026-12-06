extends Node
## Patikadaki bölüm yapıları ve inşa: region_path'in sahnesiz yardımcısı (onun çocuğu).
## Eşlenmiş bölümleri ve durak önü boşluklarını hazırlar; ünite tabelalarını, kurulmuş yapıları
## (LandmarkToy), o anki bölümün yapım alanını (BuildPlot), bekleyen inşanın akışını ve çocuğun
## avatarını patika içeriğine (`content`) koyar; Bilge'nin isteğini (B2) kurulmuş bir yapıya bağlar.
## Yapı, kurulmuş sınıflarına göre temel görsel + ek parça katmanlarıyla çizilir; daha küçük sınıfta
## kurulmuş yapının bölümü bitince inşa "ek parça" akışıyla oynar (tek dokunuş, `vo.yapi.ek_parca`).
## region_path'e bağı yalnızca `setup`'ta verilen kamera (zıpla, kay) ve iki sinyaldir: tekrar
## dinle satırı `replay_line_requested`, inşa bitince `build_finished`; durak vurgusu, giriş
## yönergesi ve kameranın durağa dönüşü region_path'tedir. Patika geometrisi PathLayout'tadır.

## İnşa bitti: yapı kuruldu, Bilge adını söyledi, `building()` artık false.
signal build_finished
## Tekrar dinle düğmesi bu satırı çalmalı (region_path ayarlar).
signal replay_line_requested(id: String)

const NarrationWait: GDScript = preload("res://scripts/ui/narration_wait.gd")
const LANDMARK_TOY: PackedScene = preload("res://scenes/components/landmark_toy.tscn")
const BUILD_PLOT: PackedScene = preload("res://scenes/components/build_plot.tscn")
const WISH_BALLOON: GDScript = preload("res://scenes/components/wish_balloon.gd")

## Bölüm yapısı, tabela ve avatar boyutları (patika içeriği px).
const LANDMARK_SIZE: float = 240.0
const SIGNPOST_SIZE: float = 120.0
const AVATAR_SIZE: float = 120.0
## Yapım alanı yapının yerini ve boyunu alır (BuildPlot 240×240).
const PLOT_SIZE: float = LANDMARK_SIZE
const AVATAR_HOP_HEIGHT: float = 120.0
const BUILD_LINE: String = "vo.yapi.insa"
const ADDON_LINE: String = "vo.yapi.ek_parca"
## Ön uyarı denetiminin aralığı (sn): süre azalınca yapım alanı kaldırılır.
const PLOT_CHECK_S: float = 1.0

## Yapıların, tabelaların, avatarın ve yapım alanının eklendiği patika içeriği (kaydırılan katman).
var content: Control = null

## region_path'ten gelenler (setup).
var app: Node = null
var _subject: String = ""
var _ids: Array[String] = []
var _jump_to: Callable = Callable()
var _slide_to: Callable = Callable()
## Tabela durağın solunda (durak kenarına bitişik); avatar solunda ve üstünde.
var _signpost_offset: Vector2 = Vector2.ZERO
var _avatar_offset: Vector2 = Vector2.ZERO

## Eşlenmiş bölümler, bölüm sonu durakları ve her durağın önündeki boşluk sayısı.
var _segments: Array[Dictionary] = []
var _segment_ends: PackedStringArray = PackedStringArray()
var _gaps: PackedInt32Array = PackedInt32Array()
## Bütün sınıfların bölüm kimliği -> yapı anahtarı (ek parça seviyeleri için).
var _seg_landmark: Dictionary = {}
## Patikadaki yapılar (bölüm kimliği → LandmarkToy), tabela sayısı ve avatar.
var _landmarks: Dictionary = {}
var _signposts: int = 0
var _avatar: Control = null
var _avatar_target: Vector2 = Vector2.ZERO
## Bekleyen inşalar, yapım alanı ve sürmekte olan inşa.
var _pending: PackedStringArray = PackedStringArray()
var _plot: Control = null
var _build_node: Control = null
var _build_seg: String = ""
## Sürmekte olan inşanın türü: "base" | "addon" (UnitRules.build_kind).
var _build_kind: String = ""
var _building: bool = false
var _build_slide_animated: bool = false
var _plot_check_s: float = 0.0
## Bilge'nin istek balonu (bu girişte istek yoksa null).
var _wish_view: Control = null

## region_path bağlar: durak kimlikleri (doldurulmuş, aynı dizi), durak boyu, kamerayı x'i
## ortalayacak yere hemen koyan `jump_to(x)` ve oraya kaydıran, await edilebilen `slide_to(x, from_x)`.
func setup(app_node: Node, subject: String, ids: Array[String], stop_size: float,
		jump_to: Callable, slide_to: Callable) -> void:
	app = app_node
	_subject = subject
	_ids = ids
	_jump_to = jump_to
	_slide_to = slide_to
	_signpost_offset = Vector2(-stop_size / 2.0 - SIGNPOST_SIZE, -SIGNPOST_SIZE / 2.0)
	_avatar_offset = Vector2(-stop_size / 2.0 - AVATAR_SIZE, -stop_size / 2.0 - AVATAR_SIZE - 10.0)

# --- Bölümler ve yerleşim ---

## Eşlenmiş bölümleri okur, durak önü boşluklarını hesaplar. pending_builds çağrısı
## landmarks_shown alanını ilk girişte tohumlar (sonradan biten bölümler yapı seli yapmaz).
func prepare_segments() -> void:
	_pending = app.progress.pending_builds(app.profile_id, app.current_grade(), _subject)
	_segments = app.progress.landmark_segments(app.current_grade(), _subject)
	_seg_landmark = UnitRules.segment_landmarks(app.content.landmarks())
	_segment_ends = PackedStringArray()
	for s: Dictionary in _segments:
		var nodes: PackedStringArray = s["nodes"]
		if not nodes.is_empty():
			_segment_ends.append(nodes[nodes.size() - 1])
	_gaps = PathLayout.gaps_before(PackedStringArray(_ids), _segment_ends)

## i. durağın merkezi (patika içeriğinde); bölüm aralıkları x'e eklenir.
func stop_center(i: int) -> Vector2:
	return PathLayout.stop_center(i, _gaps)

## Durak eşlenmiş bir bölümün son durağı mı (ondan sonra yapı aralığı açılır).
func ends_segment(node_id: String) -> bool:
	return _segment_ends.has(node_id)

func _segment(seg_id: String) -> Dictionary:
	for s: Dictionary in _segments:
		if str(s["id"]) == seg_id:
			return s
	return {}

## Bölümün yapı verisi (landmarks.json); yoksa {}.
func landmark_info(seg_id: String) -> Dictionary:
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
	return Vector2(PathLayout.landmark_x(end, _gaps[end]), PathLayout.path_y(end + 0.5))

# --- Tabelalar, yapılar ve avatar ---

## Eşlenmiş her ünitenin ilk durağının önüne dokunulmaz tabela koyar (duraklardan önce çağrılır,
## tabela durağın altında kalır).
func add_signposts() -> void:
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
		sign_node.position = stop_center(_ids.find(nodes[0])) + _signpost_offset
		content.add_child(sign_node)
		_signposts += 1

## İnşası gösterilmiş bölümlerin yapılarını aralığa koyar (landmarks_shown yalnızca bitmiş
## bölümlerle dolar). Yapılar durgundur; inşası gösterilmemiş bölüm için hiçbir şey (silüet
## bile) çizilmez.
func add_landmarks() -> void:
	var shown: PackedStringArray = app.progress.landmarks_shown(app.profile_id)
	for s: Dictionary in _segments:
		var seg_id: String = str(s["id"])
		# Kurulmuş yapı kaybolmaz: içerik güncellemesi bölüme bitmemiş durak eklese de çizilir.
		if not shown.has(seg_id):
			continue
		_place_landmark(seg_id)

## Bölümün yapısını aralığına LandmarkToy olarak koyar (veri ya da yer yoksa null).
func _place_landmark(seg_id: String) -> Control:
	var d: Dictionary = landmark_info(seg_id)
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
	toy.call("set_addons", _addon_grades(seg_id), bool(d.get("respectful", false)))
	_landmarks[seg_id] = toy
	return toy

## Bölümün yapısının ek parça sınıfları: yapının bütün sınıflarda kurulmuş bölümlerinden (temel
## en küçük sınıf); böylece yapı her sınıfın patikasında aynı görünür.
func _addon_grades(seg_id: String) -> Array[int]:
	var lm: String = str(_seg_landmark.get(seg_id, ""))
	var shown: PackedStringArray = app.progress.landmarks_shown(app.profile_id)
	return UnitRules.addon_grades(UnitRules.landmark_levels(lm, shown, _seg_landmark))

## Ek parçanın büyüyeceği yapı: patikada aynı yapıyı gösteren oyuncak varsa o; yoksa temel yapı
## animasyonsuz konur. Aynı sınıf ve derste bir yapı iki kez geçemez (doğrulayıcı yasaklar); bu yüzden
## ek parça inşasında temel yapı normalde her zaman yeni konur, ilk dal savunmacı koddur.
func _addon_target(seg: String) -> Control:
	var toys: Array[Control] = _toys_of(str(_seg_landmark.get(seg, "")))
	return toys[0] if not toys.is_empty() else _place_landmark(seg)

## Patikada bu yapıyı (anahtar) gösteren oyuncaklar.
func _toys_of(lm: String) -> Array[Control]:
	var res: Array[Control] = []
	for id: String in _landmarks:
		if str(_seg_landmark.get(id, "")) == lm:
			res.append(_landmarks[id] as Control)
	return res

## Çocuğun avatarı açık durağın (open_i) sol üstünde durur; açık durak bu girişte vurgulanan
## (yeni açılan) duraksa önceki duraktan oraya zıplar.
func add_avatar(open_i: int, highlight: String) -> void:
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
	var hops: bool = from_i >= 0 and _ids[open_i] == highlight and not app.reduce_motion() and app.anim_scale > 0.0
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

func _avatar_pos(i: int) -> Vector2:
	return stop_center(i) + _avatar_offset

func _avatar_key() -> String:
	for p: Dictionary in app.progress.profiles():
		if str(p["id"]) == app.profile_id:
			return str(p["avatar"])
	return ""

func _image(key: String) -> Control:
	var img: Control = (load("res://scenes/components/asset_image.tscn") as PackedScene).instantiate() as Control
	img.set("key", key)
	return img

# --- B2: Bilge'nin küçük isteği (patika tarafı) ---

## Kurulmuş ve dokunulabilen bir yapıya dokunmayı ister: oturumda bir kez, inşa sürmüyorken,
## ön uyarı penceresinde ve süre dolmuşken değil. Balon overlay'e eklenir; left/bottom balonun
## sol alt yerleşimidir (region_path kaydırma okunu bilir).
func offer_wish(overlay: Control, left: float, bottom: float) -> void:
	if _wish_view != null or _building:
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
	overlay.add_child(_wish_view)
	_wish_view.call("setup", wish, str(landmark_info(seg).get("image", "")), left, bottom, true)
	(_landmarks[seg] as Control).connect("tapped", _on_wish_toy_tapped, CONNECT_ONE_SHOT)

## Patikada kurulmuş, dokunma tepkisi olan yapılar (bölüm sırasıyla); saygılı yapılar istenmez.
func _wish_toys() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for s: Dictionary in _segments:
		var seg: String = str(s["id"])
		var info: Dictionary = landmark_info(seg)
		var steps: Variant = info.get("toy", [])
		if _landmarks.has(seg) and not bool(info.get("respectful", false)) and steps is Array and not (steps as Array).is_empty():
			out.append(seg)
	return out

func _on_wish_toy_tapped() -> void:
	if _wish_view != null:
		_wish_view.call("fulfill")

# --- Yapım alanı ---

## O anki bölümün aralığına yapım alanı koyar: bölümün yapısı yoksa, ön uyarı verilmemişse
## ve süre kilitli değilse. Gelecekteki bölümlerde alan yoktur.
func add_plot() -> void:
	if content == null or _segments.is_empty():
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
	content.add_child(p)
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

# --- İnşa ---

## İlk oynatılabilir bekleyen inşa ("" yoksa). Yapı verisi ya da yeri olmayan bölüm gösterilmiş
## sayılır (uyarıyla), yoksa sonraki bütün inşaları sonsuza dek bekletirdi.
func first_playable_build() -> String:
	for seg: String in _pending:
		if not landmark_info(seg).is_empty() and _gap_center(seg) != null:
			return seg
		push_warning("path_landmarks: %s bölümünün yapı verisi ya da yeri yok; inşa atlandı" % seg)
		app.progress.mark_build_shown(app.profile_id, seg)
	return ""

## Bekleyen inşayı oynatır: kamera aralığa kayar (focus_x'ten; < 0 ise doğrudan aralığa konur),
## "kuralım" satırı, dokunarak inşa. respectful yapıda satır ve dokunuş yoktur: yapı kayma
## sürerken belirmeye başlar (~1 sn). Ek parça inşasında ("addon") alan mevcut yapının üstüne
## konur, "kuralım" satırı yoktur ve tek dokunuş yeter.
func play_build(seg: String, focus_x: float) -> void:
	var info: Dictionary = landmark_info(seg)
	_building = true
	_build_seg = seg
	_build_kind = UnitRules.build_kind(seg, app.progress.landmarks_shown(app.profile_id), _seg_landmark)
	var addon: bool = _build_kind == "addon"
	var center: Vector2 = _gap_center(seg) as Vector2
	if addon:
		var target: Control = _addon_target(seg)
		if target != null:
			center = target.position + target.size / 2.0
	var respectful: bool = bool(info.get("respectful", false))
	_build_node = _new_plot("addon" if addon else "build", center)
	_build_node.connect("completed", _on_build_completed.bind(seg), CONNECT_ONE_SHOT)
	_build_slide_animated = not app.reduce_motion() and app.anim_scale > 0.0
	# Odak yoksa kayma 0'dan başlamaz: kamera doğrudan aralığa konur.
	if focus_x < 0.0:
		_jump_to.call(center.x)
		_build_slide_animated = false
	if respectful:
		_start_build_node(info, true)
		_slide_to.call(center.x, focus_x)
		return
	await _slide_to.call(center.x, focus_x)
	if not is_inside_tree():
		return
	if not addon:
		replay_line_requested.emit(BUILD_LINE)
		await NarrationWait.say(self, app.narrator, BUILD_LINE)
		if not is_inside_tree():
			return
	_start_build_node(info, false)

func _start_build_node(info: Dictionary, respectful: bool) -> void:
	if _build_kind == "addon":
		_build_node.call("setup_addon", UnitRules.grade_of_segment(_build_seg), respectful, app.reduce_motion())
	else:
		_build_node.call("setup", str(info.get("image", "")), respectful, app.reduce_motion())

## İnşa bitti: kaydedilir, yapı oyuncak olarak kalır, Bilge adını söyler (ek parçada temel yapı
## yeniden konmaz; aynı yapının patikadaki katmanları yenilenir ve "yeni parça" satırı söylenir);
## sonra `build_finished` (region_path durağa döner).
func _on_build_completed(seg: String) -> void:
	app.progress.mark_build_shown(app.profile_id, seg)
	if _build_node != null:
		_build_node.queue_free()
	_build_node = null
	var voice: String = str(landmark_info(seg).get("voice", ""))
	if _build_kind == "addon":
		_refresh_addons(seg)
		voice = ADDON_LINE
		replay_line_requested.emit(ADDON_LINE)
	else:
		_place_landmark(seg)
	if voice != "":
		await NarrationWait.say(self, app.narrator, voice)
		if not is_inside_tree():
			return
	_building = false
	build_finished.emit()

## Patikadaki bu yapının (aynı anahtar) bütün oyuncaklarında ek parça katmanlarını yeniler.
## Seviyeler ve saygılılık yapıya bağlıdır, hangi bölümün oyuncağı olduğuna değil.
func _refresh_addons(seg: String) -> void:
	var grades: Array[int] = _addon_grades(seg)
	var respectful: bool = bool(landmark_info(seg).get("respectful", false))
	for toy: Control in _toys_of(str(_seg_landmark.get(seg, ""))):
		toy.call("set_addons", grades, respectful)

# --- Test ve ekran kancaları (region_path aynı adlarla iletir) ---

## Balon ve Bilge (bu girişte istek yoksa null).
func wish_view() -> Control:
	return _wish_view

## Patikada kurulmuş yapı var mı (girişte "dokun" satırı ve istek için).
func has_landmarks() -> bool:
	return not _landmarks.is_empty()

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
