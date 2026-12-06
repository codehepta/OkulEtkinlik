extends GutTest
## Sınıf değişince ek parça (landmark_addon fixture'ı): 1. sınıfta kurulmuş yapının aynı temalı
## 2./3. sınıf bölümü bitince patikada ek parça inşası oynar; yapı her sınıfın patikasında
## kurulmuş seviyeleriyle (temel + ek parçalar) çizilir.

const FakeServices: GDScript = preload("res://tests/helpers/fake_services.gd")
const LandmarkAddon: GDScript = preload("res://scenes/components/landmark_addon.gd")
const ROOT: String = "res://tests/fixtures/landmark_addon"
const LANDMARKS: String = "res://tests/fixtures/landmark_addon/landmarks.json"
const STICKERS: String = "res://tests/fixtures/stickers.json"
const SAVE_DIR: String = "user://landmark_addons_test"
## kitaplik: g1.turkce.u05, g2.turkce.u04, g3.turkce.u04. bayrak_diregi (saygılı): g1 u03, g2 u02.
const G1_KITAP: String = "g1.turkce.u05#1"
const G2_KITAP: String = "g2.turkce.u04#1"
const G3_KITAP: String = "g3.turkce.u04#1"
const G1_BAYRAK: String = "g1.turkce.u03#1"
const G2_BAYRAK: String = "g2.turkce.u02#1"
const ADDON_LINE: String = "vo.yapi.ek_parca"
const TAP_WAIT: float = 0.3

var _fake: Node = null
var _save: Node = null
var _db: Node = null
var _progress: Node = null
var _timer: Node = null
var _app: Node = null
var _root: Node = null

func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	_fake = FakeServices.new()
	add_child_autofree(_fake)
	_save = load("res://autoload/save_service.gd").new()
	_save.set_base_dir(SAVE_DIR)
	_save.load_or_create()
	_db = load("res://autoload/content_db.gd").new()
	_db.outcomes_path = "res://tests/fixtures/outcomes.json"
	_db.landmarks_path = LANDMARKS
	_db.has_string = func(_k: String) -> bool: return true
	_db.has_voice = func(_k: String) -> bool: return true
	_db.load_all(ROOT)
	_progress = load("res://autoload/progress.gd").new()
	_progress.save = _save
	_progress.content = _db
	_timer = load("res://autoload/session_timer.gd").new()
	_timer.save = _save
	add_child_autofree(_timer)
	_timer.set_process(false)
	_root = Node.new()
	add_child_autofree(_root)
	_app = load("res://autoload/app_state.gd").new()
	_app.progress = _progress
	_app.session_timer = _timer
	_app.narrator = _fake
	_app.audio = _fake
	_app.save = _save
	_app.content = _db
	_app.scene_root = _root
	_app.stickers_path = STICKERS
	_app.anim_scale = 0.0

func after_each() -> void:
	for f: String in DirAccess.get_files_at(SAVE_DIR):
		DirAccess.remove_absolute(SAVE_DIR.path_join(f))
	_app.free()
	_progress.free()
	_db.free()
	_save.free()

func _screen() -> Node:
	return _app.current_scene()

## Profil açılır ve landmarks_shown boş tohumlanır (sonra biten bölümler bekleyen olur).
func _login(grade: int) -> String:
	var id: String = _progress.create_profile("avatar.kedi", "T", grade)
	_app.select_profile(id)
	_timer.set_process(false)
	_progress.pending_builds(id, grade, "turkce")
	return id

## Bölümün iki durağını bitirir (fixture'da her bölüm n01–n02).
func _finish_seg(id: String, seg: String) -> void:
	var unit: String = seg.get_slice("#", 0)
	var none: Array[RoundResult] = []
	for n: String in ["n01", "n02"]:
		_progress.record_node(id, "%s.%s" % [unit, n], none)

## Bölüm biter ve inşası gösterilmiş sayılır.
func _built(id: String, seg: String) -> void:
	_finish_seg(id, seg)
	_progress.mark_build_shown(id, seg)

func _open_path() -> void:
	_app.goto("region_path", {"subject": "turkce"})

func _plot() -> Control:
	return _screen().build_plot()

func _wait_started() -> bool:
	return await wait_until(func() -> bool: return _plot() != null and bool(_plot().call("started")), 4.0)

func _watch(plot: Control) -> Array[bool]:
	var done: Array[bool] = [false]
	plot.completed.connect(func() -> void: done[0] = true)
	return done

func _addons(node: Node) -> Array[Control]:
	var res: Array[Control] = []
	for c: Node in node.find_children("*", "Control", true, false):
		if c.get_script() == LandmarkAddon and not c.is_queued_for_deletion():
			res.append(c as Control)
	return res

func _toy_count() -> int:
	var n: int = 0
	for c: Node in _screen().find_children("*", "Control", true, false):
		var s: Script = c.get_script() as Script
		if s != null and s.resource_path.ends_with("landmark_toy.gd") and not c.is_queued_for_deletion():
			n += 1
	return n

## 1. sınıfta kitaplık kurulmuş, çocuk 2. sınıfa geçmiş ve 2. sınıf Türkçe u04'ü bitirmiş.
func _g2_addon_pending() -> String:
	var id: String = _login(1)
	_built(id, G1_KITAP)
	_progress.set_grade(id, 2)
	_app.select_profile(id)
	_timer.set_process(false)
	_finish_seg(id, G2_KITAP)
	return id

func test_addon_build_plays_with_single_tap() -> void:
	var id: String = _g2_addon_pending()
	_open_path()
	assert_true(_screen().building())
	assert_eq(_screen().building_segment(), G2_KITAP)
	assert_eq(str(_plot().get("mode")), "addon", "ek parça kipi")
	var toy: Control = _screen().landmark_toy(G2_KITAP)
	assert_not_null(toy, "temel yapı aralığa animasyonsuz yerleşir")
	assert_eq(Array(toy.call("addon_grades")), [], "ek parça henüz yok")
	assert_true(await _wait_started())
	assert_false(_fake.said.has("vo.yapi.insa"), "\"kuralım\" satırı yok")
	var plot: Control = _plot()
	var done: Array[bool] = _watch(plot)
	plot.tap()
	assert_true(plot.is_complete(), "tek dokunuş yeter")
	assert_eq(plot.taps_done(), 1)
	var ok: bool = await wait_until(func() -> bool: return not _screen().building(), 4.0)
	assert_true(ok, "inşa biter")
	assert_true(done[0])
	assert_true(_progress.landmarks_shown(id).has(G2_KITAP))
	assert_eq(_fake.sfx.count("sfx.build_done"), 1)
	assert_eq(_fake.said.count(ADDON_LINE), 1, "Bilge ek parçayı anar")
	assert_false(_fake.said.has("vo.yapi.kitaplik"), "yapının adı yeniden söylenmez")
	assert_eq(_toy_count(), 1, "temel yapı ikinci kez konmaz")
	toy = _screen().landmark_toy(G2_KITAP)
	assert_eq(Array(toy.call("addon_grades")), [2], "yapıda 2. sınıf ek parçası")
	var layers: Array[Control] = _addons(toy)
	assert_eq(layers.size(), 1)
	assert_eq(str(layers[0].call("kind")), "flags", "2. sınıf: flama dizisi")
	ok = await wait_until(func() -> bool: return _fake.said.has("vo.genel.durak_sec"), 4.0)
	assert_true(ok, "giriş yönergesi inşadan sonra")
	assert_gt(_fake.said.find("vo.genel.durak_sec"), _fake.said.find(ADDON_LINE))

func test_addon_seen_on_first_grade_path() -> void:
	var id: String = _g2_addon_pending()
	_open_path()
	_plot().set("time_scale", 0.01)
	var ok: bool = await wait_until(func() -> bool: return not _screen().building(), 4.0)
	assert_true(ok)
	_app.goto("world_map")
	_progress.set_grade(id, 1)
	_open_path()
	assert_false(_screen().building())
	var toy: Control = _screen().landmark_toy(G1_KITAP)
	assert_not_null(toy)
	assert_eq(Array(toy.call("addon_grades")), [2], "yapı 1. sınıf patikasında da ek parçayla")
	assert_eq(_addons(toy).size(), 1)

func test_started_in_second_grade_is_base_build() -> void:
	var id: String = _login(2)
	_finish_seg(id, G2_KITAP)
	_open_path()
	assert_eq(_screen().building_segment(), G2_KITAP)
	assert_eq(str(_plot().get("mode")), "build", "daha küçük sınıfta yapı yok: temel inşa")
	assert_true(await _wait_started())
	assert_true(_fake.said.has("vo.yapi.insa"))
	var plot: Control = _plot()
	plot.tap()
	await wait_seconds(TAP_WAIT)
	plot.tap()
	assert_false(plot.is_complete(), "3 dokunuş gerekir")
	await wait_seconds(TAP_WAIT)
	plot.tap()
	assert_true(plot.is_complete())
	var ok: bool = await wait_until(func() -> bool: return not _screen().building(), 4.0)
	assert_true(ok)
	assert_true(_fake.said.has("vo.yapi.kitaplik"))
	assert_false(_fake.said.has(ADDON_LINE))
	assert_eq(Array(_screen().landmark_toy(G2_KITAP).call("addon_grades")), [])

func test_third_grade_addon_over_second_grade_base() -> void:
	var id: String = _login(2)
	_built(id, G2_KITAP)
	_progress.set_grade(id, 3)
	_app.select_profile(id)
	_timer.set_process(false)
	_finish_seg(id, G3_KITAP)
	_open_path()
	assert_eq(str(_plot().get("mode")), "addon")
	_plot().set("time_scale", 0.01)
	var ok: bool = await wait_until(func() -> bool: return not _screen().building(), 4.0)
	assert_true(ok, "dokunulmazsa kendiliğinden tamamlanır")
	assert_eq(_fake.sfx.count("sfx.build_done"), 1)
	var toy: Control = _screen().landmark_toy(G3_KITAP)
	assert_eq(Array(toy.call("addon_grades")), [3])
	assert_eq(str(_addons(toy)[0].call("kind")), "lights", "3. sınıf: renkli ışık dizisi")

func test_all_three_grades_show_flags_and_lights() -> void:
	var id: String = _login(1)
	_built(id, G1_KITAP)
	_built(id, G2_KITAP)
	_built(id, G3_KITAP)
	_open_path()
	var toy: Control = _screen().landmark_toy(G1_KITAP)
	assert_eq(Array(toy.call("addon_grades")), [2, 3])
	var kinds: Array = []
	for a: Control in _addons(toy):
		kinds.append(str(a.call("kind")))
	assert_eq(kinds, ["flags", "lights"])

func test_respectful_addon_is_flowers_without_taps() -> void:
	var id: String = _login(1)
	_built(id, G1_BAYRAK)
	_progress.set_grade(id, 2)
	_app.select_profile(id)
	_timer.set_process(false)
	_finish_seg(id, G2_BAYRAK)
	_open_path()
	assert_eq(_screen().building_segment(), G2_BAYRAK)
	assert_eq(str(_plot().get("mode")), "addon")
	assert_true(await _wait_started())
	var plot: Control = _plot()
	var done: Array[bool] = _watch(plot)
	plot.tap()
	assert_eq(plot.taps_done(), 0, "saygılı yapıda dokunuş beklenmez")
	var ok: bool = await wait_until(func() -> bool: return not _screen().building(), 4.0)
	assert_true(ok)
	assert_true(done[0])
	assert_eq(_fake.sfx.count("sfx.build_done"), 0, "kutlama sesi yok")
	assert_true(_fake.said.has(ADDON_LINE))
	var toy: Control = _screen().landmark_toy(G2_BAYRAK)
	var layers: Array[Control] = _addons(toy)
	assert_eq(layers.size(), 1)
	assert_eq(str(layers[0].call("kind")), "flowers", "saygılı yapı: dipte çiçekler")
	for a: Control in layers:
		assert_ne(str(a.call("kind")), "flags", "flama yok")

func test_addon_layer_has_no_text_and_ignores_mouse() -> void:
	var id: String = _login(1)
	_built(id, G1_KITAP)
	_built(id, G2_KITAP)
	_built(id, G3_KITAP)
	_built(id, G1_BAYRAK)
	_built(id, G2_BAYRAK)
	_open_path()
	var layers: Array[Control] = _addons(_screen())
	assert_eq(layers.size(), 3, "kitaplık: flama + ışık; bayrak direği: çiçek")
	for a: Control in layers:
		assert_eq(a.mouse_filter, Control.MOUSE_FILTER_IGNORE)
		assert_eq(a.find_children("*", "Label", true, false).size(), 0, "yazı yok")
		assert_false(a.is_processing(), "durgun: kare kare değişmez")
	var toy: Control = _screen().landmark_toy(G1_KITAP)
	assert_eq(toy.mouse_filter, Control.MOUSE_FILTER_STOP, "yapı yine dokunulabilir")

func test_addon_kinds_by_grade_and_respect() -> void:
	var a: Control = LandmarkAddon.new() as Control
	add_child_autofree(a)
	a.call("setup", 2, false)
	assert_eq(str(a.call("kind")), "flags")
	a.call("setup", 3, false)
	assert_eq(str(a.call("kind")), "lights")
	a.call("setup", 2, true)
	assert_eq(str(a.call("kind")), "flowers")
	a.call("setup", 3, true)
	assert_eq(str(a.call("kind")), "flowers")
	assert_eq(a.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_eq(a.get_child_count(), 0, "kodla çizilir, alt düğüm (yazı) yok")

func test_reduce_motion_addon_appears_instantly() -> void:
	_g2_addon_pending()
	_save.data["settings"]["reduce_motion"] = true
	_app.anim_scale = 1.0
	_open_path()
	assert_false(_screen().build_slide_animated(), "kamera kaymaz")
	assert_true(await _wait_started())
	var plot: Control = _plot()
	var done: Array[bool] = _watch(plot)
	plot.tap()
	assert_true(done[0], "ek parça anında, bekleme yok")
	assert_eq(float(plot.call("reveal")), 1.0)

func test_addon_slides_camera_with_motion() -> void:
	_g2_addon_pending()
	_app.anim_scale = 1.0
	_open_path()
	assert_true(_screen().build_slide_animated(), "kamera yapıya yumuşak kayar")
	assert_true(await _wait_started())
	var plot: Control = _plot()
	var toy: Control = _screen().landmark_toy(G2_KITAP)
	assert_eq(plot.position + plot.size / 2.0, toy.position + toy.size / 2.0, "ek parça yapının üstünde büyür")

func test_limit_mid_addon_build_stays_pending() -> void:
	var id: String = _g2_addon_pending()
	_open_path()
	assert_true(_screen().building())
	_save.data["settings"]["daily_limit_min"] = 10
	var usage: Dictionary = _save.data["usage"]
	usage["day"] = _timer.effective_day()
	usage["seconds"] = 600
	_timer.limit_reached.emit()
	assert_eq(_app.current_scene_name(), "session_end")
	await wait_process_frames(5)
	assert_eq(Array(_progress.pending_builds(id, 2, "turkce")), [G2_KITAP], "inşa bekler")
	_save.data["settings"]["daily_limit_min"] = 0
	_open_path()
	assert_true(_screen().building(), "sonraki girişte yeniden oynar")
	assert_eq(str(_plot().get("mode")), "addon")
