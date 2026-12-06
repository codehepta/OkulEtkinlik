extends GutTest
## İlk kurulum ekranı: günlük süre (hiçbiri seçili başlamaz) ve altyazı seçeneği; profil
## oluşturmadan veli kapısı üzerinden gelir.

const FakeServices: GDScript = preload("res://tests/helpers/fake_services.gd")
const SAVE_DIR: String = "user://first_setup_test"

var _fake: Node = null
var _save: Node = null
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
	_progress = load("res://autoload/progress.gd").new()
	_progress.save = _save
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
	_app.scene_root = _root
	_app.anim_scale = 0.0

func after_each() -> void:
	for f: String in DirAccess.get_files_at(SAVE_DIR):
		DirAccess.remove_absolute(SAVE_DIR.path_join(f))
	_app.free()
	_progress.free()
	_save.free()

func _open_setup(grades: Array[int]) -> Node:
	for g: int in grades:
		_progress.create_profile("avatar.kedi", "P%d" % g, g)
	var list: Array[Dictionary] = _progress.profiles()
	_app.select_profile(str(list[0]["id"]))
	_app.goto("first_setup")
	return _app.current_scene()

func test_no_limit_preselected_and_done_disabled() -> void:
	var s: Node = _open_setup([2] as Array[int])
	assert_eq(s.selected_limit(), -1)
	assert_true(s.done_button().disabled)
	var pressed: int = 0
	var buttons: Array[Node] = s.find_children("Limit_*", "Button", true, false)
	assert_eq(buttons.size(), MotivationConfig.SETUP_LIMITS.size())
	for b: Node in buttons:
		if (b as Button).button_pressed:
			pressed += 1
	assert_eq(pressed, 0)

func test_suggestion_follows_youngest_grade() -> void:
	var s: Node = _open_setup([2, 3] as Array[int])
	assert_eq(s.suggested_minutes(), 20)
	_progress.create_profile("avatar.ayi", "Bir", 1)
	_app.goto("first_setup")
	assert_eq(_app.current_scene().suggested_minutes(), 15)

func test_confirm_saves_choices_and_enters_game() -> void:
	var s: Node = _open_setup([2] as Array[int])
	s.choose_limit(20)
	s.set_subtitles(true)
	s.confirm()
	var st: Dictionary = _save.data["settings"]
	assert_eq(int(st["daily_limit_min"]), 20)
	assert_true(bool(st["show_text_g1"]))
	assert_true(bool(st["limit_chosen"]))
	assert_eq(_app.current_scene_name(), "world_map")

func test_unlimited_is_a_plain_choice() -> void:
	var s: Node = _open_setup([3] as Array[int])
	s.choose_limit(0)
	assert_false(s.done_button().disabled)
	s.confirm()
	assert_eq(int(_save.data["settings"]["daily_limit_min"]), 0)
	assert_true(bool(_save.data["settings"]["limit_chosen"]))

func test_confirm_without_choice_is_ignored() -> void:
	var s: Node = _open_setup([3] as Array[int])
	s.confirm()
	assert_eq(_app.current_scene_name(), "first_setup")
	assert_false(bool(_save.data["settings"]["limit_chosen"]))

func test_double_confirm_navigates_once() -> void:
	var s: Node = _open_setup([3] as Array[int])
	s.choose_limit(15)
	s.confirm()
	var first: Node = _app.current_scene()
	s.confirm()
	assert_eq(_app.current_scene(), first)

func test_profile_create_routes_through_gate_once() -> void:
	_app.goto("profile_create")
	var pc: Node = _app.current_scene()
	pc.pick_avatar("avatar.tavsan")
	pc.pick_grade(2)
	pc.confirm()
	assert_eq(_app.current_scene_name(), "parent_gate")
	var args: Dictionary = _app.current_scene().args
	assert_eq(str((args["next"] as Dictionary)["scene"]), "first_setup")
	assert_eq(str(args["back"]), "world_map")

func test_profile_create_goes_straight_in_when_limit_chosen() -> void:
	_save.data["settings"]["limit_chosen"] = true
	_app.goto("profile_create")
	var pc: Node = _app.current_scene()
	pc.pick_avatar("avatar.tavsan")
	pc.pick_grade(2)
	pc.confirm()
	assert_eq(_app.current_scene_name(), "world_map")

func test_old_save_gets_limit_chosen_false() -> void:
	var old: Dictionary = {"schema_version": 3, "settings": {"daily_limit_min": 0}, "profiles": []}
	var migrated: Dictionary = SaveSchema.migrate(old)
	assert_false(bool(migrated["settings"]["limit_chosen"]))
	assert_eq(int(migrated["settings"]["daily_limit_min"]), 0)

func test_old_save_with_limit_counts_as_chosen() -> void:
	var old: Dictionary = {"schema_version": 3, "settings": {"daily_limit_min": 15}, "profiles": []}
	var migrated: Dictionary = SaveSchema.migrate(old)
	assert_true(bool(migrated["settings"]["limit_chosen"]))
	assert_eq(int(migrated["settings"]["daily_limit_min"]), 15)

func test_stored_limit_chosen_false_stays_false() -> void:
	var old: Dictionary = {"schema_version": 3, "settings": {"daily_limit_min": 15, "limit_chosen": false}, "profiles": []}
	var migrated: Dictionary = SaveSchema.migrate(old)
	assert_false(bool(migrated["settings"]["limit_chosen"]))

func test_choosing_another_limit_unpresses_the_first() -> void:
	var s: Node = _open_setup([2] as Array[int])
	s.choose_limit(15)
	s.choose_limit(20)
	var pressed: Array[int] = []
	for b: Node in s.find_children("Limit_*", "Button", true, false):
		if (b as Button).button_pressed:
			pressed.append(int(b.name.trim_prefix("Limit_")))
	assert_eq(pressed, [20] as Array[int])

func test_setup_strings_have_no_blaming_words() -> void:
	var f: FileAccess = FileAccess.open("res://content/strings.tr.json", FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text()) as Dictionary
	var found: int = 0
	for k: String in d:
		if k.begins_with("setup."):
			found += 1
			var v: String = str(d[k]).to_lower()
			for bad: String in ["önemle", "zararlı", "dikkat", "tehlike", "uyarı"]:
				assert_false(v.contains(bad), "%s: %s" % [k, bad])
	assert_gte(found, 6)

func test_layout_fits_1080p() -> void:
	var s: Node = _open_setup([1] as Array[int])
	var margin: Control = s.get_child(1) as Control
	assert_lte(margin.get_combined_minimum_size().y, 1080.0, "içerik 1080 yüksekliğe sığar")
	assert_lte(margin.get_combined_minimum_size().x, 1920.0)

func test_existing_subtitle_setting_is_kept() -> void:
	_save.data["settings"]["show_text_g1"] = true
	var s: Node = _open_setup([2] as Array[int])
	assert_true((s.find_children("*", "CheckButton", true, false)[0] as CheckButton).button_pressed)
	s.choose_limit(15)
	s.confirm()
	assert_true(bool(_save.data["settings"]["show_text_g1"]))
