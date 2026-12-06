extends GutTest
## Sonuç ekranı (R4/R5): yalnızca kazanılan yıldızlar, çıkartma satırı, hızlandırma.

const FakeServices: GDScript = preload("res://tests/helpers/fake_services.gd")
const ROOT: String = "res://tests/fixtures/lesson"
const STICKERS: String = "res://tests/fixtures/stickers.json"
const SAVE_DIR: String = "user://result_screen_test"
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

func _result(stars: int, sticker: String = "") -> void:
	_app.goto("result", {"stars": stars, "new_sticker": sticker, "unlocked": "", "node_id": N1, "time_up": false, "subject": "matematik"})

func _tap_background() -> void:
	var ev: InputEventMouseButton = InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = Vector2(2, 2)
	_screen().call("_input", ev)

func test_one_star_shows_one_node_no_empty_slot() -> void:
	_login(1)
	_result(1)
	await wait_until(func() -> bool: return _screen().is_sequence_done(), 6.0)
	var burst: Control = _screen()._burst
	assert_eq(burst.shown_count(), 1)
	assert_eq(burst.get_child_count(), 1, "boş yuva yok")

func test_path_star_row_has_no_empty_slots() -> void:
	_login(1)
	_app.goto("region_path", {"subject": "matematik"})
	await wait_process_frames(2)
	for n: int in range(0, 4):
		var row: Control = _screen()._star_row(Vector2.ZERO, n)
		assert_eq(row.get_child_count(), n, "%d yıldız = %d düğüm" % [n, n])
		for c: Node in row.get_children():
			assert_eq(str(c.get("key")), "ui.star", "boş yuva yok")
		row.free()

func test_star_lines_have_equal_shape() -> void:
	var f: FileAccess = FileAccess.open("res://content/voice_lines.tr.json", FileAccess.READ)
	var d: Dictionary = JSON.parse_string(f.get_as_text())
	var texts: Array[String] = []
	for n: int in range(1, 4):
		texts.append(str((d["vo.genel.yildizlar_%d" % n] as Dictionary)["text"]))
	var tails: Array[String] = []
	for t: String in texts:
		assert_false(t.contains("hepsi"), t)
		assert_true(t.begins_with("Durağı bitirdin, ") and t.ends_with(" yıldız senin!"), t)
		tails.append(t.replace("bir", "#").replace("iki", "#").replace("üç", "#"))
	assert_eq(tails[0], tails[1])
	assert_eq(tails[1], tails[2])

func test_sticker_line_not_repeated_twice() -> void:
	_login(1)
	var last: String = ""
	for i: int in 12:
		_fake.said.clear()
		_result(1, "sticker.test_a")
		await wait_until(func() -> bool: return _screen().is_sequence_done(), 6.0)
		var line: String = ""
		for l: String in _fake.said:
			if l.begins_with("vo.genel.cikartma_"):
				line = l
		assert_ne(line, "", "çıkartma satırı okunur")
		assert_ne(line, last, "art arda aynı satır olmaz")
		last = line

func test_replay_disabled_until_sequence_done() -> void:
	_login(1)
	_fake.hold_lines = true
	_result(2)
	await wait_process_frames(3)
	assert_false(_screen().is_sequence_done())
	assert_true(_screen().replay_button().disabled)
	assert_true(_screen().continue_button().disabled)
	_tap_background()
	await wait_until(func() -> bool: return _screen().is_sequence_done(), 3.0)
	assert_false(_screen().replay_button().disabled)
	assert_false(_screen().continue_button().disabled)

func test_tap_outside_buttons_speeds_up() -> void:
	_login(1)
	_fake.hold_lines = true
	_result(3, "sticker.test_a")
	await wait_process_frames(3)
	assert_false(_screen().is_sequence_done())
	_tap_background()
	var ok: bool = await wait_until(func() -> bool: return _screen().is_sequence_done(), 3.0)
	assert_true(ok, "dokunuşla sıra biter")
	assert_gte(_fake.interrupts, 1)
	assert_eq(_screen()._burst.shown_count(), 3)
	assert_true(_screen()._sticker.visible)

func test_tap_on_speaker_button_does_not_speed_up() -> void:
	_login(1)
	_fake.hold_lines = true
	_result(3)
	await wait_process_frames(3)
	var voice: Control = null
	for b: Node in _screen().get_children():
		if b is Button and (b as Button).position == Vector2(24, 24):
			voice = b as Control
	assert_not_null(voice, "tekrar dinle düğmesi")
	var ev: InputEventMouseButton = InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = voice.get_global_rect().get_center()
	_screen().call("_input", ev)
	await wait_process_frames(2)
	assert_eq(_fake.interrupts, 0)
	assert_false(_screen().is_sequence_done())

func test_tap_on_disabled_continue_speeds_up() -> void:
	_login(1)
	_fake.hold_lines = true
	_result(3)
	await wait_process_frames(3)
	var ev: InputEventMouseButton = InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = _screen().continue_button().get_global_rect().get_center()
	_screen().call("_input", ev)
	var ok: bool = await wait_until(func() -> bool: return _screen().is_sequence_done(), 3.0)
	assert_true(ok)
	assert_gte(_fake.interrupts, 1)

func test_time_up_mid_sequence_then_tap_ends_at_session_end() -> void:
	var pid: String = _login(1)
	_fake.hold_lines = true
	_result(2)
	await wait_process_frames(3)
	assert_ne(pid, "")
	_save.data["settings"]["daily_limit_min"] = 10
	_save.data["usage"]["seconds"] = 9999
	_save.data["usage"]["day"] = _timer._effective_day()
	_timer.limit_reached.emit()
	assert_eq(_app.current_scene_name(), "result", "sıra sürerken bekler")
	_tap_background()
	var ok: bool = await wait_until(func() -> bool: return _app.current_scene_name() == "session_end", 3.0)
	assert_true(ok, "sıra bitince session_end")

func test_tap_reveals_sticker_but_not_decor() -> void:
	_login(1)
	_fake.hold_lines = true
	_app.goto("result", {"stars": 3, "new_sticker": "sticker.test_a", "new_decor": "decor.test_a", "unlocked": "", "node_id": N1, "time_up": false, "subject": "matematik"})
	await wait_process_frames(3)
	_tap_background()
	var ok: bool = await wait_until(func() -> bool: return _screen().is_sequence_done(), 3.0)
	assert_true(ok)
	assert_false(_fake.said.has("vo.genel.hediye"))
	assert_true(_screen()._sticker.visible)
	assert_eq(_screen()._burst.shown_count(), 3)
