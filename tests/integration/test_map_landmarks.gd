extends GutTest
## Haritada tamamlanan yapıların süsü: yalnız kurulmuş yapılar, bölgesinde, dokunulamaz, hareketsiz.

const FakeServices: GDScript = preload("res://tests/helpers/fake_services.gd")
const ROOT: String = "res://tests/fixtures/lesson"
const STICKERS: String = "res://tests/fixtures/stickers.json"
const SAVE_DIR: String = "user://map_landmarks_test"
const N1: String = "g1.matematik.u01.n01"
const N2: String = "g1.matematik.u01.n02"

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

func _login(grade: int) -> String:
	var id: String = _progress.create_profile("avatar.kedi", "T", grade)
	_app.select_profile(id)
	return id

func _open(size: Vector2) -> Control:
	var frame: Control = Control.new()
	frame.size = size
	add_child_autofree(frame)
	_app.scene_root = frame
	_app.goto("world_map")
	return _app.current_scene() as Control

func _zone_rect(map: Control, subject: String) -> Rect2:
	return (map.call("region_zone", subject) as Control).get_rect()

func test_only_built_landmarks_appear() -> void:
	var id: String = _login(1)
	var map: Control = _open(Vector2(1920, 1080))
	assert_eq((map.call("decor_nodes") as Array).size(), 0, "hiçbir yapı kurulmadı")
	_progress.mark_build_shown(id, "g1.turkce.u01#1")
	_progress.mark_build_shown(id, "g1.matematik.u01#1")
	map.call("rebuild_decor")
	assert_eq(map.call("decor_keys", "turkce"), ["okul_cani"])
	assert_eq(map.call("decor_keys", "matematik"), ["labirent"])
	assert_eq(map.call("decor_keys", "hayat_bilgisi"), [])
	assert_eq((map.call("decor_nodes") as Array).size(), 2)

func test_order_follows_landmarks_json_without_duplicates() -> void:
	var id: String = _login(1)
	# Sıra: cop_kutusu, bayrak_diregi (landmarks.json'da okul_cani < cop_kutusu < bayrak_diregi).
	_progress.mark_build_shown(id, "g1.turkce.u03#1")
	_progress.mark_build_shown(id, "g1.turkce.u02#1")
	_progress.mark_build_shown(id, "g1.turkce.u01#1")
	_progress.mark_build_shown(id, "g1.turkce.u01#1")
	var map: Control = _open(Vector2(1920, 1080))
	assert_eq(map.call("decor_keys", "turkce"), ["okul_cani", "cop_kutusu", "bayrak_diregi"])

func test_decor_inside_zone_and_clear_of_buttons_on_all_aspects() -> void:
	var id: String = _login(3)
	for seg: String in ["g1.turkce.u01#1", "g1.turkce.u02#1", "g1.turkce.u03#1", "g1.matematik.u01#1", "g1.hayat_bilgisi.u01#1", "g3.fen.u01#1"]:
		_progress.mark_build_shown(id, seg)
	for size: Vector2 in [Vector2(1920, 1080), Vector2(1440, 1080), Vector2(2400, 1080)]:
		var map: Control = _open(size)
		await wait_process_frames(2)
		var n: int = 0
		for subject: String in map.call("visible_subjects"):
			var zone: Rect2 = _zone_rect(map, subject)
			var badge: Rect2 = (map.call("region_button", subject) as Control).get_rect()
			for d: Control in map.call("decor_nodes_of", subject):
				n += 1
				assert_true(zone.encloses(d.get_rect()), "%s süsü bölgede (%s)" % [subject, size])
				assert_false(badge.intersects(d.get_rect()), "rozetle kesişmez")
		assert_gt(n, 0)
		for d: Control in map.call("decor_nodes"):
			var r: Rect2 = d.get_rect()
			assert_false((map.call("tree_button") as Control).get_rect().intersects(r), "ağaç ev düğmesiyle kesişmez")
			assert_false(Rect2(0, size.y - 390.0, 240, 390).intersects(r), "istek balonu alanında yok")
			assert_false(Rect2(0, 0, 176, 176).intersects(r), "tekrar dinle düğmesiyle kesişmez")
			assert_false(Rect2(size.x - 320.0, 0, 320, 176).intersects(r), "köşe düğmeleriyle kesişmez")

func test_decor_ignores_input_and_does_not_animate() -> void:
	var id: String = _login(1)
	_progress.mark_build_shown(id, "g1.turkce.u01#1")
	var map: Control = _open(Vector2(1920, 1080))
	await wait_process_frames(2)
	assert_eq((map.call("decor_nodes") as Array).size(), 1)
	var d: Control = (map.call("decor_nodes") as Array)[0]
	assert_eq(d.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	for c: Node in d.find_children("*", "Control", true, false):
		assert_eq((c as Control).mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_eq(d.find_children("*", "Label", true, false).size(), 0, "yer tutucuda yazı yok")
	var before: Vector2 = d.position
	await wait_seconds(0.4)
	assert_eq(d.position, before)
	assert_eq(get_tree().get_processed_tweens().size(), 0, "süslerde tween yok")

func test_tap_on_zone_over_decor_still_opens_region() -> void:
	var id: String = _login(1)
	_progress.mark_build_shown(id, "g1.turkce.u01#1")
	var map: Control = _open(Vector2(1920, 1080))
	await wait_process_frames(2)
	var zone: Button = map.call("region_zone", "turkce") as Button
	assert_true(zone.get_rect().encloses((map.call("decor_nodes") as Array)[0].get_rect()))
	zone.pressed.emit()
	await wait_until(func() -> bool: return _app.current_scene_name() == "region_path", 4.0)
	assert_eq(_app.current_scene_name(), "region_path")
	assert_eq(_screen().subject, "turkce")

func test_other_profile_gets_own_decor() -> void:
	var a: String = _login(1)
	_progress.mark_build_shown(a, "g1.turkce.u01#1")
	var b: String = _progress.create_profile("avatar.kedi", "B", 1)
	_app.select_profile(b)
	var map: Control = _open(Vector2(1920, 1080))
	assert_eq((map.call("decor_nodes") as Array).size(), 0)
