extends GutTest
## Patika: bölüm aralıkları, tabela, avatar ve yapılar (landmark_lesson fixture'ı).

const FakeServices: GDScript = preload("res://tests/helpers/fake_services.gd")
const ROOT: String = "res://tests/fixtures/landmark_lesson"
const PLAIN_ROOT: String = "res://tests/fixtures/lesson"
const LANDMARKS: String = "res://tests/fixtures/landmarks.json"
const STICKERS: String = "res://tests/fixtures/stickers.json"
const SAVE_DIR: String = "user://region_landmarks_test"
const U1N1: String = "g1.turkce.u01.n01"
const U1N2: String = "g1.turkce.u01.n02"
const U2N1: String = "g1.turkce.u02.n01"
const U2N2: String = "g1.turkce.u02.n02"
const U2N3: String = "g1.turkce.u02.n03"
const U2N4: String = "g1.turkce.u02.n04"
const SEG_A: String = "g1.turkce.u01#1"
const SEG_B: String = "g1.turkce.u02#1"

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

func _login() -> String:
	var id: String = _progress.create_profile("avatar.kedi", "T", 1)
	_app.select_profile(id)
	return id

func _finish(id: String, nodes: Array) -> void:
	var none: Array[RoundResult] = []
	for n: String in nodes:
		_progress.record_node(id, n, none)

func _open_path(highlight: String = "") -> void:
	var a: Dictionary = {"subject": "turkce"}
	if highlight != "":
		a["highlight"] = highlight
	_app.goto("region_path", a)

## Eski kayıt gibi: önce tohumla (bitmiş yok), sonra tamamla ve yapıyı göster.
func _built_u01(id: String) -> void:
	_progress.pending_builds(id, 1, "turkce")
	_finish(id, [U1N1, U1N2])
	_progress.mark_build_shown(id, SEG_A)

func _center(node_id: String) -> Vector2:
	var b: Button = _screen().stop_button(node_id)
	return b.position + b.size / 2.0

func test_unmapped_subject_positions_unchanged() -> void:
	_db.load_all(PLAIN_ROOT)
	_login()
	_app.goto("region_path", {"subject": "matematik"})
	var ids: Array[String] = _screen().stop_ids()
	assert_gt(ids.size(), 1)
	for i: int in ids.size():
		assert_eq(_center(ids[i]).x, 260.0 + i * 380.0, "durak %d x" % i)
	assert_eq(_screen().signpost_count(), 0)
	assert_eq(_screen().landmark_ids().size(), 0)

func test_gap_after_segment_end() -> void:
	_login()
	_open_path()
	var gap: float = float(MotivationConfig.LANDMARK_GAP_PX)
	# n01,n02 | u02 n01 (u01 sonu bölüm sonu) -> boşluk
	assert_eq(_center(U1N2).x - _center(U1N1).x, 380.0)
	assert_eq(_center(U2N1).x - _center(U1N2).x, 380.0 + gap)
	assert_eq(_center(U2N2).x - _center(U2N1).x, 380.0)
	assert_eq(_center(U2N3).x - _center(U2N2).x, 380.0 + gap)
	assert_eq(_center(U2N4).x - _center(U2N3).x, 380.0)

func test_signpost_per_mapped_unit() -> void:
	_login()
	_open_path()
	assert_eq(_screen().signpost_count(), 2)

func test_built_landmark_shown_only_when_done_and_shown() -> void:
	var id: String = _login()
	_progress.pending_builds(id, 1, "turkce")
	_finish(id, [U1N1, U1N2])
	_open_path()
	assert_eq(_screen().landmark_ids().size(), 0, "bitti ama inşası gösterilmedi")
	_app.goto("world_map")
	_progress.mark_build_shown(id, SEG_A)
	_open_path()
	assert_eq(Array(_screen().landmark_ids()), [SEG_A])
	assert_not_null(_screen().landmark_toy(SEG_A))

## Kurulmuş yapı kaybolmaz: içerik güncellemesi bölüme bitmemiş bir durak eklese de
## (burada: bölümün bir durağı bitmemiş) inşası gösterilmiş bölümün yapısı çizilir.
func test_shown_landmark_stays_when_segment_gains_unfinished_node() -> void:
	var id: String = _login()
	_progress.pending_builds(id, 1, "turkce")
	_finish(id, [U1N1])
	_progress.mark_build_shown(id, SEG_A)
	_open_path()
	assert_eq(Array(_screen().landmark_ids()), [SEG_A])
	assert_null(_screen().build_plot(), "yapısı olan bölümde yapım alanı yok")
	assert_false(_screen().building())

func test_no_future_landmark_or_silhouette() -> void:
	var id: String = _login()
	_built_u01(id)
	_open_path()
	var toys: int = 0
	for c: Node in _screen().find_children("*", "Control", true, false):
		var s: Script = c.get_script() as Script
		if s != null and s.resource_path.ends_with("landmark_toy.gd"):
			toys += 1
	assert_eq(toys, 1, "yalnızca biten bölümün yapısı")
	assert_null(_screen().landmark_toy(SEG_B))

func test_landmark_touch_target_and_no_overlap() -> void:
	var id: String = _login()
	_built_u01(id)
	_open_path()
	var toy: Control = _screen().landmark_toy(SEG_A)
	var rect: Rect2 = Rect2(toy.position, toy.size)
	assert_gte(rect.size.x, 128.0)
	assert_gte(rect.size.y, 128.0)
	for sid: String in _screen().stop_ids():
		assert_false(rect.intersects(_screen().stop_footprint(sid)), "durak %s ile çakışmaz" % sid)
		for r: Rect2 in _screen().star_rects(sid):
			assert_false(rect.intersects(r), "yıldızlarla çakışmaz")

func test_touch_line_said_once() -> void:
	var id: String = _login()
	_built_u01(id)
	_open_path()
	await wait_until(func() -> bool: return _fake.said.has("vo.yapi.dokun"), 3.0)
	assert_eq(_fake.said.count("vo.yapi.dokun"), 1)
	_app.goto("world_map")
	_open_path()
	await wait_process_frames(10)
	assert_eq(_fake.said.count("vo.yapi.dokun"), 1, "ikinci girişte söylenmez")

func test_touch_line_not_said_without_landmark() -> void:
	_login()
	_open_path()
	await wait_process_frames(10)
	assert_false(_fake.said.has("vo.yapi.dokun"))

func test_avatar_next_to_open_stop() -> void:
	_login()
	_open_path()
	var av: Control = _screen().avatar_view()
	assert_not_null(av)
	assert_eq(av.size, Vector2(120, 120))
	assert_eq(av.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	var c: Vector2 = _center(U1N1)
	var t: Vector2 = _screen().avatar_target()
	assert_lt(t.x + 120.0, c.x, "açık durağın solunda")
	assert_lt(t.y + 120.0, c.y + 1.0, "açık durağın üstünde")
	assert_lt(c.distance_to(t + Vector2(60, 60)), 400.0)
	var stop_rect: Rect2 = Rect2(c - Vector2(100, 100), Vector2(200, 200))
	assert_false(Rect2(t, Vector2(120, 120)).intersects(stop_rect))
	assert_eq(av.position, t, "ilk girişte doğrudan yerinde")

func test_avatar_static_with_reduce_motion() -> void:
	var id: String = _login()
	_save.data["settings"]["reduce_motion"] = true
	_app.anim_scale = 1.0
	_finish(id, [U1N1])
	_open_path(U1N2)
	assert_eq(_screen().avatar_view().position, _screen().avatar_target())

func test_avatar_hops_to_new_stop() -> void:
	var id: String = _login()
	_app.anim_scale = 1.0
	_finish(id, [U1N1])
	_open_path(U1N2)
	var av: Control = _screen().avatar_view()
	var target: Vector2 = _screen().avatar_target()
	assert_ne(av.position, target, "önceki duraktan başlar")
	await wait_until(func() -> bool: return av.position.is_equal_approx(target), 2.0)
	assert_eq(av.position, target)

func test_avatar_visible_in_every_subject() -> void:
	_db.load_all(PLAIN_ROOT)
	_login()
	_app.goto("region_path", {"subject": "matematik"})
	assert_not_null(_screen().avatar_view())

## Eski kayıt (landmarks_shown alanı yok) ve iki bitmiş bölüm: patikaya girince iki yapı da
## hazır çizilir, inşa oynamaz, "dokun" satırı bir kez söylenir.
func test_upgrade_profile_without_landmarks_shown() -> void:
	var id: String = _login()
	_finish(id, [U1N1, U1N2, U2N1, U2N2])
	var prof: Dictionary = _save.data["profiles"][0]
	prof.erase("landmarks_shown")
	assert_null(prof.get("landmarks_shown"))
	_open_path()
	assert_false(_screen().building(), "inşa seli yok")
	assert_eq(_screen().building_segment(), "")
	var ids: Array = Array(_screen().landmark_ids())
	ids.sort()
	assert_eq(ids, [SEG_A, SEG_B])
	assert_eq(Array(_progress.landmarks_shown(id)), [SEG_A, SEG_B], "tohumlandı")
	var ok: bool = await wait_until(func() -> bool: return _fake.said.has("vo.yapi.dokun"), 3.0)
	assert_true(ok)
	await wait_process_frames(10)
	assert_eq(_fake.said.count("vo.yapi.dokun"), 1)
	assert_false(_fake.said.has("vo.yapi.insa"))
