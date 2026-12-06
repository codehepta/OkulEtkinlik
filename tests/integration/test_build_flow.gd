extends GutTest
## Patikada yapım alanı ve dokunarak inşa (landmark_lesson fixture'ı): alan yalnızca o anki
## bölümün aralığında, ön uyarıdan sonra yok; bekleyen ilk inşa girişte oynar.

const FakeServices: GDScript = preload("res://tests/helpers/fake_services.gd")
const ROOT: String = "res://tests/fixtures/landmark_lesson"
const LANDMARKS: String = "res://tests/fixtures/landmarks.json"
const STICKERS: String = "res://tests/fixtures/stickers.json"
const SAVE_DIR: String = "user://build_flow_test"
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
## Hızlı dokunuş sınırının (0,25 sn) biraz üstü.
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

## Profil açılır ve landmarks_shown boş olarak tohumlanır (sonra biten bölümler bekleyen olur).
func _login() -> String:
	var id: String = _progress.create_profile("avatar.kedi", "T", 1)
	_app.select_profile(id)
	_timer.set_process(false)
	_progress.pending_builds(id, 1, "turkce")
	return id

func _finish(id: String, nodes: Array) -> void:
	var none: Array[RoundResult] = []
	for n: String in nodes:
		_progress.record_node(id, n, none)

func _open_path() -> void:
	_app.goto("region_path", {"subject": "turkce"})

func _set_remaining(remaining: int) -> void:
	_save.data["settings"]["daily_limit_min"] = LIMIT_MIN
	var usage: Dictionary = _save.data["usage"]
	usage["day"] = _timer.effective_day()
	usage["seconds"] = LIMIT_MIN * 60 - remaining

func _center(node_id: String) -> Vector2:
	var b: Button = _screen().stop_button(node_id)
	return b.position + b.size / 2.0

func _plot() -> Control:
	return _screen().build_plot()

func _plot_count() -> int:
	var n: int = 0
	for c: Node in _screen().find_children("*", "Control", true, false):
		var s: Script = c.get_script() as Script
		if s != null and s.resource_path.ends_with("build_plot.gd"):
			n += 1
	return n

## İnşa kipindeki alan dokunuşa hazır olana kadar bekler (kayma + "inşa" satırı).
func _wait_started() -> bool:
	return await wait_until(func() -> bool: return _plot() != null and bool(_plot().call("started")), 4.0)

## completed sinyalini izler (alan bitince sahneden kalkar; nesneye sonra dokunulmaz).
func _watch(plot: Control) -> Array[bool]:
	var done: Array[bool] = [false]
	plot.completed.connect(func() -> void: done[0] = true)
	return done

func _tap_times(n: int) -> void:
	for i: int in n:
		_plot().tap()
		await wait_seconds(TAP_WAIT)

func test_plot_only_at_current_segment() -> void:
	var id: String = _login()
	_open_path()
	var plot: Control = _plot()
	assert_not_null(plot, "o anki bölümün sonunda alan var")
	assert_eq(str(plot.get("mode")), "plot")
	assert_false(_screen().building())
	assert_eq(_plot_count(), 1, "gelecekteki bölümlerde alan yok")
	var cx: float = plot.position.x + plot.size.x / 2.0
	assert_gt(cx, _center(U1N2).x, "u01 bölümünün aralığında")
	assert_lt(cx, _center(U2N1).x)
	assert_eq(plot.size, Vector2(240, 240))
	var rect: Rect2 = Rect2(plot.position, plot.size)
	for sid: String in _screen().stop_ids():
		assert_false(rect.intersects(_screen().stop_footprint(sid)), "durak %s ile çakışmaz" % sid)
	# u01 biter ve inşası gösterilir: alan u02'nin ilk bölümüne geçer.
	_finish(id, [U1N1, U1N2])
	_progress.mark_build_shown(id, SEG_A)
	_app.goto("world_map")
	_open_path()
	plot = _plot()
	assert_not_null(plot)
	cx = plot.position.x + plot.size.x / 2.0
	assert_gt(cx, _center(U2N2).x)
	assert_lt(cx, _center(U2N3).x)
	assert_eq(_plot_count(), 1)

func test_plot_hidden_after_prewarning() -> void:
	_login()
	_set_remaining(100)
	_open_path()
	assert_null(_plot(), "ön uyarıdan sonra alan yok")
	assert_eq(_plot_count(), 0)
	await wait_process_frames(10)
	assert_false(_fake.said.has("vo.yapi.alan"), "alan anılmaz")
	_app.goto("world_map")
	_set_remaining(400)
	_open_path()
	assert_not_null(_plot(), "süre yeterliyse alan var")
	_save.data["settings"]["daily_limit_min"] = 0
	_app.goto("world_map")
	_open_path()
	assert_not_null(_plot(), "sınırsızken alan var")

func test_plot_removed_when_prewarning_starts() -> void:
	_login()
	_set_remaining(400)
	_open_path()
	assert_not_null(_plot())
	_set_remaining(100)
	var ok: bool = await wait_until(func() -> bool: return _screen().build_plot() == null, 3.0)
	assert_true(ok, "ön uyarı eşiğine inince alan kalkar")
	await wait_process_frames(2)
	assert_eq(_plot_count(), 0)

func test_plot_tap_hammer_and_line_once() -> void:
	_login()
	_open_path()
	await wait_process_frames(5)
	var plot: Control = _plot()
	plot.tap()
	assert_eq(_fake.sfx.count("sfx.hammer"), 1)
	assert_eq(_fake.said.count("vo.yapi.alan"), 1)
	assert_eq(float(plot.call("reveal")), 0.0, "yapı görünmez")
	assert_false(plot.is_complete(), "yığın büyümez")
	plot.tap()
	assert_eq(_fake.sfx.count("sfx.hammer"), 1, "ses çalarken baştan başlamaz")
	await wait_seconds(0.7)
	plot.tap()
	assert_eq(_fake.sfx.count("sfx.hammer"), 2)
	assert_eq(_fake.said.count("vo.yapi.alan"), 1, "satır bir kez")
	_app.goto("world_map")
	_open_path()
	await wait_process_frames(5)
	_plot().tap()
	assert_eq(_fake.said.count("vo.yapi.alan"), 1, "sonraki girişte de söylenmez")
	assert_eq(float(_plot().call("reveal")), 0.0)

func test_pending_build_plays_on_entry_and_marks_shown() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2])
	_app.anim_scale = 1.0
	_open_path()
	assert_true(_screen().building())
	assert_eq(str(_plot().get("mode")), "build")
	assert_eq(_screen().building_segment(), SEG_A)
	assert_true(_screen().build_slide_animated(), "kamera yumuşak kayar")
	assert_false(_fake.said.has("vo.genel.durak_sec"), "yönerge inşadan sonra")
	assert_true(await _wait_started())
	assert_true(_fake.said.has("vo.yapi.insa"))
	assert_false(_progress.landmarks_shown(id).has(SEG_A), "bitmeden işaretlenmez")
	await _tap_times(3)
	var ok: bool = await wait_until(func() -> bool: return not _screen().building(), 4.0)
	assert_true(ok, "inşa biter")
	assert_true(_progress.landmarks_shown(id).has(SEG_A))
	assert_eq(_progress.pending_builds(id, 1, "turkce").size(), 0)
	assert_not_null(_screen().landmark_toy(SEG_A), "yapı oyuncak olarak kalır")
	assert_true(_fake.said.has("vo.yapi.yapi_a"))
	ok = await wait_until(func() -> bool: return _fake.said.has("vo.genel.durak_sec"), 4.0)
	assert_true(ok)
	assert_gt(_fake.said.find("vo.genel.durak_sec"), _fake.said.find("vo.yapi.yapi_a"), "yönerge yapı satırından sonra")
	assert_eq(_screen().highlighted(), U2N1, "sıradaki açık durak vurgulanır")

func test_three_taps_complete_build() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2])
	_open_path()
	assert_true(await _wait_started())
	var plot: Control = _plot()
	var done: Array[bool] = _watch(plot)
	plot.tap()
	assert_eq(plot.taps_done(), 1)
	assert_almost_eq(float(plot.call("reveal")), 1.0 / 3.0, 0.01, "aşağıdan yukarı parça parça")
	await wait_seconds(TAP_WAIT)
	plot.tap()
	assert_almost_eq(float(plot.call("reveal")), 2.0 / 3.0, 0.01)
	assert_false(plot.is_complete())
	await wait_seconds(TAP_WAIT)
	plot.tap()
	assert_true(plot.is_complete(), "son dokunuştan sonra dokunuş alınmaz")
	assert_false(done[0], "son parça görünmeden completed gelmez")
	assert_eq(_screen().landmark_toy(SEG_A), null, "yapı son parça bitmeden değişmez")
	var ok_done: bool = await wait_until(func() -> bool: return done[0], 2.0)
	assert_true(ok_done, "completed sinyali son parçadan sonra")
	assert_eq(_fake.sfx.count("sfx.build_step"), 3, "her dokunuşta adım sesi")
	assert_eq(_fake.sfx.count("sfx.build_done"), 1)
	var ok: bool = await wait_until(func() -> bool: return _fake.said.has("vo.yapi.yapi_a"), 3.0)
	assert_true(ok, "yapı satırı")
	assert_eq(_fake.said.count("vo.yapi.yapi_a"), 1)

func test_fast_taps_ignored() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2])
	_open_path()
	assert_true(await _wait_started())
	var plot: Control = _plot()
	plot.tap()
	plot.tap()
	plot.tap()
	assert_eq(plot.taps_done(), 1, "0,25 sn'den hızlı dokunuşlar sayılmaz")
	assert_eq(_fake.sfx.count("sfx.build_step"), 1)
	assert_false(plot.is_complete())
	assert_true(_screen().building())

func test_build_auto_completes() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2])
	_open_path()
	_plot().set("time_scale", 0.02)
	assert_true(await _wait_started())
	var plot: Control = _plot()
	assert_false(plot.is_complete())
	var ok: bool = await wait_until(func() -> bool: return not _screen().building(), 3.0)
	assert_true(ok, "dokunulmazsa kendiliğinden tamamlanır")
	assert_eq(_fake.sfx.count("sfx.build_step"), 0, "dokunuş yok")
	assert_eq(_fake.sfx.count("sfx.build_done"), 1)
	assert_true(_progress.landmarks_shown(id).has(SEG_A))
	assert_not_null(_screen().landmark_toy(SEG_A))

func test_build_auto_waits_full_time() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2])
	_open_path()
	_plot().set("time_scale", 0.1)
	assert_true(await _wait_started())
	var done: Array[bool] = _watch(_plot())
	await wait_seconds(MotivationConfig.BUILD_AUTO_S * 0.1 * 0.5)
	assert_false(done[0], "BUILD_AUTO_S dolmadan bitmez")
	var ok: bool = await wait_until(func() -> bool: return done[0], 2.0)
	assert_true(ok)

func test_reduce_motion_single_tap_no_slide() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2])
	_save.data["settings"]["reduce_motion"] = true
	_app.anim_scale = 1.0
	_open_path()
	assert_true(_screen().building())
	assert_false(_screen().build_slide_animated(), "kamera kaymaz")
	assert_true(await _wait_started())
	var plot: Control = _plot()
	plot.tap()
	assert_true(plot.is_complete(), "tek dokunuş")
	assert_eq(plot.taps_done(), 1)
	assert_eq(float(plot.call("reveal")), 1.0)
	assert_eq(int(plot.call("dust_count")), 0, "toz yok")
	var ok: bool = await wait_until(func() -> bool: return not _screen().building(), 3.0)
	assert_true(ok)

func test_reduce_motion_plot_has_no_dust() -> void:
	_login()
	_save.data["settings"]["reduce_motion"] = true
	_open_path()
	_plot().tap()
	assert_eq(_fake.sfx.count("sfx.hammer"), 1)
	assert_eq(int(_plot().call("dust_count")), 0)
	_save.data["settings"]["reduce_motion"] = false
	_app.goto("world_map")
	_open_path()
	_plot().tap()
	assert_eq(int(_plot().call("dust_count")), 1, "hareket varken küçük toz bulutu")

func test_respectful_builds_without_taps_no_celebration() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2, U2N1, U2N2])
	_progress.mark_build_shown(id, SEG_A)
	_progress.mark_build_shown(id, SEG_B)
	_finish(id, [U2N3, U2N4])
	_open_path()
	assert_eq(_screen().building_segment(), SEG_C)
	assert_true(await _wait_started())
	var plot: Control = _plot()
	var done: Array[bool] = _watch(plot)
	var t0: int = Time.get_ticks_msec()
	plot.tap()
	assert_eq(plot.taps_done(), 0, "dokunuş beklenmez")
	var ok: bool = await wait_until(func() -> bool: return done[0], 2.0)
	assert_true(ok)
	assert_lte(Time.get_ticks_msec() - t0, 1100, "1 sn içinde belirir")
	ok = await wait_until(func() -> bool: return not _screen().building(), 3.0)
	assert_true(ok)
	assert_false(_fake.said.has("vo.yapi.insa"), "dokun-kur satırı yok")
	assert_eq(_fake.sfx.count("sfx.build_done"), 0, "kutlama sesi yok")
	assert_eq(_fake.sfx.count("sfx.build_step"), 0)
	assert_true(_fake.said.has("vo.yapi.yapi_c"))
	assert_not_null(_screen().landmark_toy(SEG_C))

func test_only_first_pending_build_plays() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2, U2N1, U2N2])
	_open_path()
	assert_eq(_screen().building_segment(), SEG_A)
	_plot().set("time_scale", 0.01)
	var ok: bool = await wait_until(func() -> bool: return not _screen().building(), 3.0)
	assert_true(ok)
	assert_eq(_plot_count(), 1, "yalnızca o anki bölümün alanı kalır")
	assert_eq(str(_plot().get("mode")), "plot")
	assert_eq(Array(_progress.pending_builds(id, 1, "turkce")), [SEG_B], "diğeri sonraki girişe kalır")
	await wait_process_frames(5)
	assert_eq(_fake.said.count("vo.yapi.insa"), 1)
	_app.goto("world_map")
	_open_path()
	assert_eq(_screen().building_segment(), SEG_B)

func test_stops_locked_while_building() -> void:
	var id: String = _login()
	var results: Array[RoundResult] = []
	var r: RoundResult = RoundResult.new()
	r.wrong = 5
	r.outcomes = PackedStringArray(["TEST.1"])
	results.append(r)
	_progress.record_node(id, U1N1, results)
	_progress.record_node(id, U1N2, results)
	_open_path()
	assert_true(_screen().building())
	_screen().tap_stop(U2N1)
	assert_eq(_app.current_scene_name(), "region_path", "durak kilitli")
	assert_not_null(_screen().review_button(), "vadesi gelen çıktı: bulut var")
	_screen().tap_review()
	assert_eq(_app.current_scene_name(), "region_path", "Tekrar Bulutu kilitli")
	_screen().home_button().pressed.emit()
	assert_eq(_app.current_scene_name(), "world_map", "ev düğmesi çalışır")
	assert_false(_progress.landmarks_shown(id).has(SEG_A), "yarım inşa bekleyen kalır")
	_open_path()
	assert_true(_screen().building(), "sonraki girişte yeniden oynar")
	assert_eq(_screen().building_segment(), SEG_A)

func test_stops_unlock_after_build() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2])
	_open_path()
	_plot().set("time_scale", 0.01)
	var ok: bool = await wait_until(func() -> bool: return not _screen().building(), 3.0)
	assert_true(ok)
	_screen().tap_stop(U2N1)
	assert_eq(_app.current_scene_name(), "lesson")

func test_limit_mid_build_goes_to_session_end_and_stays_pending() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2])
	_open_path()
	assert_true(_screen().building())
	_set_remaining(0)
	_timer.limit_reached.emit()
	assert_eq(_app.current_scene_name(), "session_end")
	await wait_process_frames(5)
	assert_eq(Array(_progress.pending_builds(id, 1, "turkce")), [SEG_A])

func test_soft_close_build_plays_next_entry() -> void:
	var id: String = _login()
	_set_remaining(120)
	_finish(id, [U1N1])
	var res: Dictionary = _progress.record_node(id, U1N2, [] as Array[RoundResult])
	_app.goto("result", {"stars": 1, "new_sticker": "", "unlocked": str(res["unlocked"]), "node_id": U1N2,
		"time_up": false, "partial": false, "last_stop": true, "subject": "turkce"})
	await wait_until(func() -> bool: return _screen().is_sequence_done(), 6.0)
	_screen().continue_button().pressed.emit()
	var ok: bool = await wait_until(func() -> bool: return _app.current_scene_name() == "session_end", 6.0)
	assert_true(ok, "yumuşak kapanış")
	assert_eq(Array(_progress.pending_builds(id, 1, "turkce")), [SEG_A], "inşa kaybolmaz")
	# Sonraki giriş (ertesi gün gibi: süre yeniden var).
	_save.data["settings"]["daily_limit_min"] = 0
	_open_path()
	assert_true(_screen().building())
	assert_eq(_screen().building_segment(), SEG_A)

func test_respectful_visible_within_1s_with_motion() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2, U2N1, U2N2])
	_progress.mark_build_shown(id, SEG_A)
	_progress.mark_build_shown(id, SEG_B)
	_finish(id, [U2N3, U2N4])
	_app.anim_scale = 1.0
	var t0: int = Time.get_ticks_msec()
	_open_path()
	assert_true(_screen().build_slide_animated(), "kamera kayar")
	var done: Array[bool] = _watch(_plot())
	var ok: bool = await wait_until(func() -> bool: return done[0], 3.0)
	assert_true(ok)
	assert_lte(Time.get_ticks_msec() - t0, 1100, "kayma sürerken belirir, ~1 sn içinde tam görünür")

func test_auto_complete_reveals_rest_quickly() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2])
	_open_path()
	_plot().set("time_scale", 0.3)
	assert_true(await _wait_started())
	var plot: Control = _plot()
	var done: Array[bool] = _watch(plot)
	var ok: bool = await wait_until(func() -> bool: return plot.is_complete(), 4.0)
	assert_true(ok)
	assert_false(done[0], "kalan parçalar hızla görünür, anında değil")
	ok = await wait_until(func() -> bool: return done[0], 2.0)
	assert_true(ok)

func test_reduce_motion_completes_without_reveal_wait() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2])
	_save.data["settings"]["reduce_motion"] = true
	_open_path()
	assert_true(await _wait_started())
	var done: Array[bool] = _watch(_plot())
	_plot().tap()
	assert_true(done[0], "hareket azaltılınca bekleme yok")

func _glows() -> int:
	var n: int = 0
	for c: Node in _screen().find_children("*", "Control", true, false):
		if c.has_meta("stop_glow") and not c.is_queued_for_deletion():
			n += 1
	return n

func test_highlight_after_build_has_single_glow() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2])
	# Tamam durağı vurgulu açılır (ör. tekrar oynanan durak); inşadan sonra açık durak vurgulanır.
	_app.goto("region_path", {"subject": "turkce", "highlight": U1N2})
	assert_eq(_glows(), 1)
	_plot().set("time_scale", 0.01)
	var ok: bool = await wait_until(func() -> bool: return not _screen().building(), 3.0)
	assert_true(ok)
	assert_eq(_screen().highlighted(), U2N1)
	assert_eq(_glows(), 1, "tek hale")

func test_missing_landmark_data_does_not_block_builds() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2, U2N1, U2N2])
	(_db.landmarks()["landmarks"] as Dictionary).erase("yapi_a")
	_open_path()
	assert_true(_progress.landmarks_shown(id).has(SEG_A), "verisi olmayan bölüm geçilir")
	assert_eq(_screen().building_segment(), SEG_B, "sonraki geçerli inşa oynar")
	_plot().set("time_scale", 0.01)
	var ok: bool = await wait_until(func() -> bool: return not _screen().building(), 3.0)
	assert_true(ok)
	assert_eq(_progress.pending_builds(id, 1, "turkce").size(), 0)

func test_missing_landmark_data_only_still_shows_plot() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2])
	(_db.landmarks()["landmarks"] as Dictionary).erase("yapi_a")
	_open_path()
	assert_false(_screen().building())
	assert_true(_progress.landmarks_shown(id).has(SEG_A))
	assert_not_null(_plot(), "o anki bölümün alanı yine var")
	var ok: bool = await wait_until(func() -> bool: return _fake.said.has("vo.genel.durak_sec"), 3.0)
	assert_true(ok, "yönerge söylenir")

func test_reduce_motion_scroll_set_before_first_draw() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2, U2N1, U2N2])
	_progress.mark_build_shown(id, SEG_A)
	_save.data["settings"]["reduce_motion"] = true
	_open_path()
	var scroll: ScrollContainer = _screen().find_children("*", "ScrollContainer", true, false)[0] as ScrollContainer
	# Bu karenin ertelenmiş çağrıları (yerleşim dahil) bitince, ilk çizimden önce bakılır.
	var seen: Array[int] = []
	var look: Callable = func() -> void: seen.append(scroll.scroll_horizontal)
	look.call_deferred()
	await wait_process_frames(3)
	assert_eq(seen.size(), 1)
	assert_gt(seen[0], 0, "ilk çizimde kamera zaten inşa aralığında")
	assert_eq(scroll.scroll_horizontal, seen[0], "sonra da yerinde")

func test_scene_freed_during_landmark_line() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2])
	_open_path()
	assert_true(await _wait_started())
	_fake.hold_lines = true
	_plot().set("time_scale", 0.01)
	var ok: bool = await wait_until(func() -> bool: return _fake.said.has("vo.yapi.yapi_a"), 3.0)
	assert_true(ok, "yapı satırı sürüyor")
	assert_true(_screen().building())
	var said_before: int = _fake.said.size()
	_screen().home_button().pressed.emit()
	assert_eq(_app.current_scene_name(), "world_map")
	await wait_process_frames(10)
	var after: Array[String] = _fake.said.slice(said_before)
	assert_false(after.has("vo.genel.durak_sec"), "patika yönergesi söylenmez")
	assert_false(after.has("vo.yapi.dokun"))
	assert_true(_progress.landmarks_shown(id).has(SEG_A), "inşa bitti, kaydedildi")
	_fake.hold_lines = false
	_open_path()
	assert_false(_screen().building(), "yeniden oynamaz")
	assert_not_null(_screen().landmark_toy(SEG_A))

## Ders bitmiş (açık ya da vurgulu durak yok), son bölümün inşası bekliyor: kamera patikanın
## başından (0) bütün yolu süpürmez; kayma aralığa bir ekran içinden başlar ya da hiç olmaz.
func test_last_segment_build_does_not_sweep_from_start() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2, U2N1, U2N2])
	_progress.mark_build_shown(id, SEG_A)
	_progress.mark_build_shown(id, SEG_B)
	_finish(id, [U2N3, U2N4])
	_app.anim_scale = 1.0
	_open_path()
	assert_eq(_screen().building_segment(), SEG_C)
	assert_eq(_screen().highlighted(), "")
	var scroll: ScrollContainer = _screen().find_children("*", "ScrollContainer", true, false)[0] as ScrollContainer
	var samples: Array[int] = []
	var t0: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 1300:
		await wait_process_frames(1)
		samples.append(scroll.scroll_horizontal)
	var final: int = scroll.scroll_horizontal
	assert_gt(final, 0, "aralık patikanın sonunda")
	var lowest: int = samples.min()
	assert_gte(lowest, final - 960, "kayma aralığa yakın başlar, en çok yarım ekran (en düşük %d, son %d)" % [lowest, final])
