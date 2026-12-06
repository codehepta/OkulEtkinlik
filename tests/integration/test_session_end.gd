extends GutTest
## Oturum sonu ekranı (R7): gündüz zemini, el sallayan Bilge, bugünün çıkartmaları, satır sırası.

const FakeServices: GDScript = preload("res://tests/helpers/fake_services.gd")
const ROOT: String = "res://tests/fixtures/lesson"
const STICKERS: String = "res://tests/fixtures/stickers.json"
const SAVE_DIR: String = "user://session_end_test"
const TODAY: int = 100

var _fake: Node = null
var _save: Node = null
var _db: Node = null
var _progress: Node = null
var _timer: Node = null
var _app: Node = null
var _root: Control = null
var _pid: String = ""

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
	_progress.clock.fixed_day = TODAY
	_timer = load("res://autoload/session_timer.gd").new()
	_timer.save = _save
	add_child_autofree(_timer)
	_root = Control.new()
	_root.size = Vector2(1920, 1080)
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
	_pid = _progress.create_profile("avatar.kedi", "T", 1)
	_app.select_profile(_pid)

func after_each() -> void:
	for f: String in DirAccess.get_files_at(SAVE_DIR):
		DirAccess.remove_absolute(SAVE_DIR.path_join(f))
	_app.free()
	_progress.free()
	_db.free()
	_save.free()

func _give_stickers(keys: Array, day: int) -> void:
	var p: Dictionary = _save.data["profiles"][0]
	p["stickers"] = keys
	var days: Dictionary = {}
	for k: Variant in keys:
		days[k] = day
	p["sticker_days"] = days

func _screen() -> Node:
	return _app.current_scene()

func _names(n: Node, out: Array[Node]) -> void:
	for c: Node in n.get_children():
		out.append(c)
		_names(c, out)

func test_session_end_shows_today_stickers_without_numbers() -> void:
	_give_stickers(["st.a", "st.b", "st.c", "st.d", "st.e", "st.f", "st.g", "st.h"], TODAY)
	_save.data["profiles"][0]["sticker_days"]["st.a"] = TODAY - 1
	_app.goto("session_end", {})
	await wait_process_frames(3)
	var row: Node = _screen().find_child("TodayStickers", true, false)
	assert_not_null(row)
	assert_eq(row.get_child_count(), 6, "en çok 6")
	for c: Node in row.get_children():
		assert_eq((c as Control).mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_eq(row.get_child(0).get("key"), "st.b", "dünkü çıkartma yok")
	var all: Array[Node] = []
	_names(_screen(), all)
	for n: Node in all:
		if n is Label and not (n.get_parent().name == "CallGrownupButton" or n.get_parent().get_parent().name == "CallGrownupButton"):
			assert_false(str((n as Label).text).is_valid_int(), "sayı yazılmaz")

func test_no_stickers_row_when_none_today() -> void:
	_app.goto("session_end", {})
	await wait_process_frames(3)
	assert_null(_screen().find_child("TodayStickers", true, false))

func test_lines_sequence_uses_args() -> void:
	_save.data["profiles"][0]["outcomes"]["MAT.1.1.1"] = {"mastery": 0.5, "last_day": TODAY}
	_app.goto("session_end", {"saved": true})
	await wait_until(func() -> bool: return _fake.said.has("vo.oturum.anlat"), 6.0)
	assert_eq(PackedStringArray(_fake.said), PackedStringArray(["vo.oturum.dinlenme", "vo.oturum.saklandi", "vo.oturum.ogrendin.matematik", "vo.oturum.anlat"]))

func test_generic_line_when_nothing_played_today() -> void:
	_app.goto("session_end", {})
	await wait_until(func() -> bool: return _fake.said.has("vo.oturum.anlat"), 6.0)
	assert_eq(PackedStringArray(_fake.said), PackedStringArray(["vo.oturum.dinlenme", "vo.oturum.genel", "vo.oturum.anlat"]))

## Yumuşak kapanış: çocuk "Bugünlük burada duralım"ı yeni duydu; dinlenme satırı atlanır.
func test_soft_close_skips_dinlenme() -> void:
	_app.goto("session_end", {"soft": true})
	await wait_until(func() -> bool: return _fake.said.has("vo.oturum.anlat"), 6.0)
	assert_eq(PackedStringArray(_fake.said), PackedStringArray(["vo.oturum.genel", "vo.oturum.anlat"]))
	assert_eq(_fake.replay_line, "vo.oturum.genel", "tekrar dinle söylenen ilk satırı çalar")

## Özet profile günde en çok bir kez: aynı gün yeniden girişte yalnızca dinlenme satırı.
func test_summary_said_once_per_day() -> void:
	_app.goto("session_end", {})
	await wait_until(func() -> bool: return _fake.said.has("vo.oturum.anlat"), 6.0)
	assert_true(_timer.summary_said_today(_pid))
	_fake.said.clear()
	_app.goto("session_end", {})
	await wait_process_frames(6)
	assert_eq(PackedStringArray(_fake.said), PackedStringArray(["vo.oturum.dinlenme"]), "yalnızca dinlenme")
	_fake.said.clear()
	_app.goto("session_end", {"soft": true})
	await wait_process_frames(6)
	assert_eq(PackedStringArray(_fake.said), PackedStringArray(["vo.oturum.dinlenme"]), "yumuşak girişte de")

## Akış A: yumuşak kapanışta özet söylendi, çocuk veli kapısından döndü, süre durak ortasında
## doldu: "Yaptıkların saklandı" yine söylenir.
func test_repeat_entry_with_saved_still_says_saklandi() -> void:
	_app.goto("session_end", {"soft": true})
	await wait_until(func() -> bool: return _fake.said.has("vo.oturum.anlat"), 6.0)
	_fake.said.clear()
	_app.goto("session_end", {"saved": true})
	await wait_until(func() -> bool: return _fake.said.has("vo.oturum.saklandi"), 6.0)
	await wait_process_frames(4)
	assert_eq(PackedStringArray(_fake.said), PackedStringArray(["vo.oturum.dinlenme", "vo.oturum.saklandi"]))

## Akış B: A çocuğu yumuşak kapanışla bitirdi, B çocuğu kalan süreyi kullandı: B kendi özetini duyar.
func test_other_profile_same_day_gets_full_summary() -> void:
	_app.goto("session_end", {"soft": true})
	await wait_until(func() -> bool: return _fake.said.has("vo.oturum.anlat"), 6.0)
	var other: String = _progress.create_profile("avatar.tavsan", "B", 1)
	_app.select_profile(other)
	_fake.said.clear()
	_app.goto("session_end", {"saved": true})
	await wait_until(func() -> bool: return _fake.said.has("vo.oturum.anlat"), 6.0)
	assert_eq(PackedStringArray(_fake.said), PackedStringArray(["vo.oturum.dinlenme", "vo.oturum.saklandi", "vo.oturum.genel", "vo.oturum.anlat"]))
	assert_true(_timer.summary_said_today(_pid))
	assert_true(_timer.summary_said_today(other))

func test_summary_said_again_on_new_day() -> void:
	_timer.summary_said_days[_pid] = _timer.effective_day() - 1
	_app.goto("session_end", {})
	await wait_until(func() -> bool: return _fake.said.has("vo.oturum.anlat"), 6.0)
	assert_eq(PackedStringArray(_fake.said), PackedStringArray(["vo.oturum.dinlenme", "vo.oturum.genel", "vo.oturum.anlat"]))

func test_day_background_and_wave_pose() -> void:
	_app.goto("session_end", {})
	await wait_process_frames(3)
	assert_null(_screen().find_child("NightBackdrop", true, false), "gece zemini yok")
	assert_not_null(_screen().find_child("DayBackdrop", true, false))
	assert_eq(_screen().bilge_view().get("key"), "char.bilge.wave")

func test_buttons_unchanged() -> void:
	_app.goto("session_end", {})
	await wait_process_frames(3)
	assert_not_null(_screen().parent_button())
	_screen().parent_button().pressed.emit()
	await wait_process_frames(2)
	assert_eq(_app.current_scene_name(), "parent_gate")

func test_breathing_off_with_reduce_motion() -> void:
	_save.data["settings"]["reduce_motion"] = true
	_app.goto("session_end", {})
	await wait_process_frames(4)
	assert_eq(_screen().bilge_view().scale, Vector2.ONE)
	assert_false(_screen().is_breathing())

func test_breathing_on_without_reduce_motion() -> void:
	_save.data["settings"]["reduce_motion"] = false
	_app.goto("session_end", {})
	await wait_process_frames(4)
	assert_true(_screen().is_breathing())

func test_replay_line_cleared_after_leaving() -> void:
	_app.goto("session_end", {})
	await wait_process_frames(2)
	assert_eq(_fake.replay_line, "vo.oturum.dinlenme")
	_screen().open_parent_gate()
	await wait_process_frames(3)
	assert_eq(_fake.replay_line, "")

func test_renders_with_empty_profile_id() -> void:
	_app.profile_id = ""
	_app.goto("session_end", {})
	await wait_until(func() -> bool: return _fake.said.has("vo.oturum.anlat"), 6.0)
	assert_not_null(_screen().parent_button())
	assert_true(_fake.said.has("vo.oturum.genel"))

func test_parent_button_stops_sequence() -> void:
	_fake.hold_lines = true
	_app.goto("session_end", {})
	await wait_process_frames(2)
	assert_eq(_fake.said, ["vo.oturum.dinlenme"] as Array[String])
	_screen().parent_button().pressed.emit()
	_fake.line_finished.emit("vo.oturum.dinlenme")
	await wait_process_frames(6)
	assert_false(_fake.said.has("vo.oturum.anlat"))
	assert_eq(_fake.said.filter(func(l: String) -> bool: return l.begins_with("vo.oturum.")).size(), 1, "kapıdan sonra oturum satırı yok")

func test_session_end_opens_panel_today() -> void:
	_app.goto("session_end", {})
	await wait_process_frames(2)
	_screen().open_parent_gate()
	await wait_process_frames(2)
	assert_eq(_app.current_scene_name(), "parent_gate")
	assert_eq(_screen().args["next"]["args"], {"tab": "time", "today": true})
