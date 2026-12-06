extends GutTest
## B2: haritada ve patikada Bilge'nin sözsüz istek balonu. Oturumda en çok bir kez, giriş satırı
## bittikten sonra; ön uyarı penceresinde yok. Bilge yalnızca dokununca konuşur; teşekkür
## yalnızca patikadaki istenen yapıya dokununca.

const FakeServices: GDScript = preload("res://tests/helpers/fake_services.gd")
const MAP_ROOT: String = "res://tests/fixtures/lesson"
const PATH_ROOT: String = "res://tests/fixtures/landmark_lesson"
const LANDMARKS: String = "res://tests/fixtures/landmarks.json"
const STICKERS: String = "res://tests/fixtures/stickers.json"
const SAVE_DIR: String = "user://wish_balloon_test"
## Çift gün: harita adayları [matematik, Ağaç Evi] -> matematik; tek gün -> Ağaç Evi.
const EVEN_DAY: int = 20000
const ODD_DAY: int = 20001
const U1N1: String = "g1.turkce.u01.n01"
const U1N2: String = "g1.turkce.u01.n02"
const U2N1: String = "g1.turkce.u02.n01"
const U2N2: String = "g1.turkce.u02.n02"
const U2N3: String = "g1.turkce.u02.n03"
const U2N4: String = "g1.turkce.u02.n04"
const SEG_A: String = "g1.turkce.u01#1"
const SEG_B: String = "g1.turkce.u02#1"
const SEG_C: String = "g1.turkce.u02#2"
const LIMIT_MIN: int = 10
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
	_db.load_all(MAP_ROOT)
	_progress = load("res://autoload/progress.gd").new()
	_progress.save = _save
	_progress.content = _db
	_timer = load("res://autoload/session_timer.gd").new()
	_timer.save = _save
	_timer.clock = DayClock.new()
	_timer.clock.fixed_day = EVEN_DAY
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

func _login(grade: int = 1) -> String:
	var id: String = _progress.create_profile("avatar.kedi", "T", grade)
	_app.select_profile(id)
	_timer.set_process(false)
	return id

func _view() -> Control:
	var s: Node = _screen()
	if s == null or not s.has_method("wish_view"):
		return null
	return s.call("wish_view") as Control

func _balloon() -> Control:
	var v: Control = _view()
	return v.call("balloon") as Control if v != null else null

func _wait_balloon(seconds: float = 2.0) -> bool:
	return await wait_until(func() -> bool: return _balloon() != null, seconds)

func _set_remaining(remaining: int) -> void:
	_save.data["settings"]["daily_limit_min"] = LIMIT_MIN
	var usage: Dictionary = _save.data["usage"]
	usage["day"] = _timer.effective_day()
	usage["seconds"] = LIMIT_MIN * 60 - remaining

## Bilge'nin söylediği bütün satırlar (yalnızca dokununca beklenir).
func _bilge_lines() -> Array[String]:
	var out: Array[String] = []
	for l: String in _fake.said:
		if l.begins_with("vo.bilge."):
			out.append(l)
	return out

# --- Harita ---

func test_map_balloon_once_per_session() -> void:
	_login()
	_app.goto("world_map")
	assert_true(await _wait_balloon(), "haritaya ilk girişte balon görünür")
	assert_true(_app.wish_shown)
	assert_eq(_view().call("wish"), BilgeWish.pick_map(EVEN_DAY, PackedStringArray(["matematik"])))
	assert_eq(_view().call("wish"), {"kind": "region", "target": "matematik"})
	assert_eq(str(_view().call("image_key")), "region.sayi_ormani.icon")
	_app.goto("world_map")
	await wait_seconds(0.5)
	assert_null(_balloon(), "ikinci girişte balon yok")
	assert_null(_view(), "Bilge de yalnızca istekle gelir")

func test_select_profile_resets_wish() -> void:
	var id: String = _login()
	_app.goto("world_map")
	assert_true(await _wait_balloon())
	_app.select_profile(id)
	assert_false(_app.wish_shown, "profil seçilince yeni oturum")
	_app.goto("world_map")
	assert_true(await _wait_balloon(), "yeni oturumda balon yeniden görünebilir")

func test_map_no_balloon_near_end() -> void:
	_login()
	var remaining: int = MotivationConfig.WARN_MARGIN_S
	_set_remaining(remaining)
	assert_true(BreakAdvisor.near_end(_timer.remaining_seconds()))
	_app.goto("world_map")
	await wait_seconds(0.5)
	assert_null(_balloon(), "ön uyarı penceresinde balon yok")
	assert_false(_app.wish_shown)

func test_map_balloon_waits_for_intro_line() -> void:
	_login()
	_fake.hold_lines = true
	_app.goto("world_map")
	await wait_seconds(0.5)
	assert_true(_fake.said.has("vo.genel.harita_giris"))
	assert_null(_balloon(), "giriş satırı çalarken balon yok")
	_fake.interrupt()
	assert_true(await _wait_balloon(), "satır bitince balon belirir")

func test_balloon_silent_until_tapped_then_says_each_tap() -> void:
	_login()
	_app.goto("world_map")
	assert_true(await _wait_balloon())
	await wait_seconds(5.0)
	assert_eq(_bilge_lines(), [] as Array[String], "Bilge kendiliğinden konuşmaz, isteğini tekrarlamaz")
	_view().call("tap")
	assert_eq(_bilge_lines(), ["vo.bilge.istek.bolge"] as Array[String])
	_view().call("tap")
	assert_eq(_bilge_lines(), ["vo.bilge.istek.bolge", "vo.bilge.istek.bolge"] as Array[String], "her dokunuşta yine okunur")
	await wait_seconds(1.0)
	assert_eq(_bilge_lines().size(), 2, "kendiliğinden tekrar yok")

func test_tapping_balloon_and_bilge_with_pointer() -> void:
	_login()
	_app.goto("world_map")
	assert_true(await _wait_balloon())
	var press: InputEventMouseButton = InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	_balloon().gui_input.emit(press)
	assert_eq(_fake.said.count("vo.bilge.istek.bolge"), 1, "balona dokunmak satırı okutur")
	var bilge_tap: Control = _view().call("bilge_tap_area") as Control
	assert_eq(bilge_tap.mouse_filter, Control.MOUSE_FILTER_STOP)
	bilge_tap.gui_input.emit(press)
	assert_eq(_fake.said.count("vo.bilge.istek.bolge"), 2, "Bilge'ye dokunmak da okutur")

func test_balloon_has_no_text_and_big_target_above_bilge() -> void:
	_login()
	_app.goto("world_map")
	assert_true(await _wait_balloon())
	var b: Control = _balloon()
	assert_eq(b.find_children("*", "Label", true, false).size(), 0, "balonda yazı yok")
	assert_eq(b.find_children("*", "RichTextLabel", true, false).size(), 0)
	assert_gte(b.size.x, float(MotivationConfig.TOY_MIN_TARGET))
	assert_gte(b.size.y, float(MotivationConfig.TOY_MIN_TARGET))
	assert_eq(b.mouse_filter, Control.MOUSE_FILTER_STOP)
	var bilge: Control = _view().call("bilge") as Control
	assert_not_null(bilge)
	assert_lte(b.get_global_rect().end.y, bilge.get_global_rect().position.y, "balon Bilge'nin üstünde")
	var screen: Rect2 = (_screen() as Control).get_global_rect()
	assert_lt(bilge.get_global_rect().position.x, screen.position.x + screen.size.x / 4.0, "sol alt")
	assert_gt(bilge.get_global_rect().end.y, screen.position.y + screen.size.y * 0.75, "sol alt")

func test_tree_house_wish_on_odd_day() -> void:
	_timer.clock.fixed_day = ODD_DAY
	_login()
	_app.goto("world_map")
	assert_true(await _wait_balloon())
	assert_eq(_view().call("wish"), {"kind": "tree_house", "target": ""})
	assert_eq(str(_view().call("image_key")), "region.agac_ev.icon")
	_view().call("tap")
	assert_true(_fake.said.has("vo.bilge.istek.agac_evi"))
	_screen().tap_tree_house()
	assert_null(_balloon(), "istek yapılınca balon kalkar")
	assert_false(_fake.said.has(BilgeWish.THANKS_LINE), "Ağaç Evi isteğinde teşekkür yok")

func test_region_wish_done_no_thanks_and_no_balloon_on_path() -> void:
	_login()
	_app.goto("world_map")
	assert_true(await _wait_balloon())
	_screen().tap_region("matematik")
	assert_null(_balloon(), "bölgeye girince balon kalkar")
	var ok: bool = await wait_until(func() -> bool: return _app.current_scene_name() == "region_path", 4.0)
	assert_true(ok)
	await wait_seconds(0.5)
	assert_null(_balloon(), "oturumda yeniden çıkmaz")
	assert_false(_fake.said.has(BilgeWish.THANKS_LINE), "bölge isteğinde teşekkür yok")

# --- Patika ---

func _path_login() -> String:
	_db.load_all(PATH_ROOT)
	var id: String = _login(1)
	_progress.pending_builds(id, 1, "turkce")
	return id

func _finish(id: String, nodes: Array) -> void:
	var none: Array[RoundResult] = []
	for n: String in nodes:
		_progress.record_node(id, n, none)

func _built(id: String, seg: String, nodes: Array) -> void:
	_finish(id, nodes)
	_progress.mark_build_shown(id, seg)

func _open_path() -> void:
	_app.goto("region_path", {"subject": "turkce"})

func test_path_no_balloon_without_built_landmark() -> void:
	_path_login()
	_open_path()
	await wait_seconds(0.5)
	assert_null(_balloon(), "kurulmuş yapı yoksa balon yok")
	assert_false(_app.wish_shown)

func test_path_respectful_landmark_never_wished() -> void:
	var id: String = _path_login()
	# Yalnızca saygılı yapı (dokunma tepkisi yok) kurulu: hemen yapılabilecek istek yok.
	_built(id, SEG_C, [U2N3, U2N4])
	_open_path()
	assert_false(_screen().building())
	assert_eq(_screen().landmark_ids(), PackedStringArray([SEG_C]))
	await wait_seconds(0.5)
	assert_null(_balloon(), "saygılı yapı istenmez")
	assert_false(_app.wish_shown)

func test_path_balloon_targets_built_toy() -> void:
	var id: String = _path_login()
	_built(id, SEG_A, [U1N1, U1N2])
	_open_path()
	assert_true(await _wait_balloon(), "kurulmuş yapı varsa balon görünür")
	assert_eq(_view().call("wish"), {"kind": "toy", "target": SEG_A})
	assert_eq(str(_view().call("image_key")), "landmark.yapi_a", "yapının kendi görseli")
	await wait_seconds(1.0)
	assert_eq(_bilge_lines(), [] as Array[String], "balon sessiz belirir, Bilge kendiliğinden konuşmaz")
	_view().call("tap")
	assert_eq(_bilge_lines(), ["vo.bilge.istek.yapi"] as Array[String])

func test_tapping_wished_toy_thanks_once_and_removes_balloon() -> void:
	var id: String = _path_login()
	_built(id, SEG_A, [U1N1, U1N2])
	_open_path()
	assert_true(await _wait_balloon())
	var toy: Control = _screen().landmark_toy(SEG_A)
	toy.set("time_scale", 0.05)
	assert_eq(_bilge_lines(), [] as Array[String])
	toy.call("tap")
	assert_eq(_bilge_lines(), [BilgeWish.THANKS_LINE] as Array[String], "teşekkür anında, başka Bilge satırı yok")
	assert_null(_balloon(), "balon kalkar")
	await wait_seconds(TAP_WAIT)
	toy.call("tap")
	await wait_seconds(TAP_WAIT)
	assert_eq(_fake.said.count(BilgeWish.THANKS_LINE), 1, "teşekkür bir kez")
	_view().call("tap")
	assert_eq(_bilge_lines(), [BilgeWish.THANKS_LINE] as Array[String], "istek bitince Bilge'ye dokunmak satır okutmaz")

func test_after_thanks_bilge_leaves_and_tap_area_ignores() -> void:
	var id: String = _path_login()
	_built(id, SEG_A, [U1N1, U1N2])
	_fake.hold_lines = true
	_open_path()
	# Giriş ve "dokun" satırları elle bitirilir.
	assert_true(await wait_until(func() -> bool: return _fake.said.has("vo.genel.durak_sec"), 2.0))
	_fake.interrupt()
	assert_true(await wait_until(func() -> bool: return _fake.said.has("vo.yapi.dokun"), 2.0))
	_fake.interrupt()
	assert_true(await _wait_balloon())
	var view: Control = _view()
	var tap_area: Control = view.call("bilge_tap_area") as Control
	(_screen().landmark_toy(SEG_A) as Control).call("tap")
	assert_eq(tap_area.mouse_filter, Control.MOUSE_FILTER_IGNORE, "teşekkürden sonra Bilge'ye dokunulmaz")
	await wait_seconds(0.3)
	assert_true(view.visible, "teşekkür sürerken Bilge görünür")
	_fake.interrupt()
	var gone: bool = await wait_until(func() -> bool: return not view.visible, 2.0)
	assert_true(gone, "teşekkür bitince Bilge ve balon çekilir")
	assert_eq(_bilge_lines(), [BilgeWish.THANKS_LINE] as Array[String])

func test_path_balloon_outside_stop_and_landmark_band() -> void:
	var id: String = _path_login()
	_built(id, SEG_A, [U1N1, U1N2])
	_built(id, SEG_B, [U2N1, U2N2])
	# En kısa ekran: "expand" ölçeklemede yükseklik 1080'in altına inmez.
	var frame: Control = Control.new()
	frame.size = Vector2(1920, 1080)
	add_child_autofree(frame)
	_app.scene_root = frame
	_open_path()
	assert_true(await _wait_balloon())
	var s: Node = _screen()
	assert_eq((s as Control).size, Vector2(1920, 1080))
	# Duraklar, haleleri, yapılar ve yapım alanı bu y'nin altına inmez (patika içeriğinde).
	var band_bottom: float = float(s.BASE_Y) + float(s.AMPLITUDE) + maxf(float(s.FOOTPRINT), float(s.LANDMARK_SIZE)) / 2.0
	var areas: Array[Control] = [_balloon(), _view().call("bilge_tap_area") as Control]
	for a: Control in areas:
		assert_gte(a.get_global_rect().position.y, band_bottom, "%s durak bandının altında" % a.name)
	# Her durak ve yapı balonun x'ine kaydırıldığında üst üste binmez.
	var targets: Array[Control] = []
	for sid: String in s.stop_ids():
		targets.append(s.stop_button(sid))
	for seg: String in s.landmark_ids():
		targets.append(s.landmark_toy(seg))
	var balloon_x: float = _balloon().get_global_rect().get_center().x
	for t: Control in targets:
		s.call("_jump_to", t.position.x + t.size.x / 2.0 + 960.0 - balloon_x)
		await wait_process_frames(2)
		for a: Control in areas:
			assert_false(t.get_global_rect().intersects(a.get_global_rect()), "%s ile %s kesişmez" % [t.name, a.name])

func test_tapping_other_toy_is_not_the_wish() -> void:
	var id: String = _path_login()
	_built(id, SEG_A, [U1N1, U1N2])
	_built(id, SEG_B, [U2N1, U2N2])
	_open_path()
	assert_true(await _wait_balloon())
	var target: String = str((_view().call("wish") as Dictionary)["target"])
	assert_eq(target, BilgeWish.pick_path(EVEN_DAY, PackedStringArray([SEG_A, SEG_B]))["target"])
	var other: String = SEG_B if target == SEG_A else SEG_A
	(_screen().landmark_toy(other) as Control).call("tap")
	assert_eq(_bilge_lines(), [] as Array[String], "başka yapı istek sayılmaz, Bilge konuşmaz")
	assert_not_null(_balloon())

func test_path_no_balloon_while_build_plays() -> void:
	var id: String = _path_login()
	_built(id, SEG_A, [U1N1, U1N2])
	_finish(id, [U2N1, U2N2])
	_open_path()
	assert_true(_screen().building(), "bekleyen inşa oynuyor")
	await wait_seconds(0.5)
	assert_null(_balloon(), "inşa sürerken balon yok")
	var started: bool = await wait_until(func() -> bool: return _screen().build_plot() != null and bool(_screen().build_plot().call("started")), 4.0)
	assert_true(started)
	var plot: Control = _screen().build_plot()
	for i: int in 3:
		plot.call("tap")
		await wait_seconds(TAP_WAIT)
	var done: bool = await wait_until(func() -> bool: return not _screen().building(), 4.0)
	assert_true(done)
	assert_true(await _wait_balloon(3.0), "inşa ve giriş satırı bitince balon belirir")
	assert_gt(_fake.said.find("vo.genel.durak_sec"), _fake.said.find("vo.yapi.yapi_b"), "giriş satırı inşadan sonra")

func test_path_no_balloon_near_end() -> void:
	var id: String = _path_login()
	_built(id, SEG_A, [U1N1, U1N2])
	_set_remaining(MotivationConfig.WARN_MARGIN_S)
	_open_path()
	await wait_seconds(0.5)
	assert_null(_balloon(), "ön uyarı penceresinde patikada da balon yok")
	assert_false(_app.wish_shown)

func test_map_then_path_only_once() -> void:
	var id: String = _path_login()
	_built(id, SEG_A, [U1N1, U1N2])
	_app.goto("world_map")
	assert_true(await _wait_balloon())
	_open_path()
	await wait_seconds(0.5)
	assert_null(_balloon(), "oturumda bir kez: haritada çıktıysa patikada yok")
