extends GutTest
## Bilge'nin deneme turu: günlük sınır, ayar ve yıldız muafiyeti.

const ROOT: String = "res://tests/fixtures/content"
const SAVE_DIR: String = "user://progress_bilge_test"
const N1: String = "g1.matematik.u01.n01"

var _save: Node = null
var _db: Node = null
var _p: Node = null

func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	_save = load("res://autoload/save_service.gd").new()
	_save.set_base_dir(SAVE_DIR)
	_save.load_or_create()
	_db = load("res://autoload/content_db.gd").new()
	_db.outcomes_path = "res://tests/fixtures/outcomes.json"
	_db.has_string = func(_k: String) -> bool: return true
	_db.has_voice = func(_k: String) -> bool: return true
	_db.load_all(ROOT)
	_p = load("res://autoload/progress.gd").new()
	_p.save = _save
	_p.content = _db
	_p.clock = DayClock.new()
	_p.clock.fixed_day = 100

func after_each() -> void:
	for f: String in DirAccess.get_files_at(SAVE_DIR):
		DirAccess.remove_absolute(SAVE_DIR.path_join(f))
	_p.free()
	_db.free()
	_save.free()

func _rr(wrong: int, bilge: bool = false) -> RoundResult:
	var r: RoundResult = RoundResult.new()
	r.attempts = wrong + 1
	r.wrong = wrong
	r.bilge = bilge
	r.outcomes = PackedStringArray(["TEST.1"])
	return r

func _res(list: Array) -> Array[RoundResult]:
	var out: Array[RoundResult] = []
	for x: Variant in list:
		out.append(x)
	return out

func test_round_result_bilge_default_false() -> void:
	assert_false(RoundResult.new().bilge)

func test_allowed_by_default() -> void:
	var id: String = _p.create_profile("a", "n", 1)
	assert_true(_p.bilge_turn_allowed(id, 100))

func test_not_allowed_when_setting_off() -> void:
	var id: String = _p.create_profile("a", "n", 1)
	_save.data["settings"]["bilge_turns_enabled"] = false
	assert_false(_p.bilge_turn_allowed(id, 100))

func test_daily_cap_and_next_day() -> void:
	var id: String = _p.create_profile("a", "n", 1)
	_p.note_bilge_turn(id, 100)
	assert_true(_p.bilge_turn_allowed(id, 100))
	_p.note_bilge_turn(id, 100)
	assert_false(_p.bilge_turn_allowed(id, 100))
	assert_true(_p.bilge_turn_allowed(id, 101))

func test_note_saves_and_unknown_profile_safe() -> void:
	var id: String = _p.create_profile("a", "n", 1)
	_p.note_bilge_turn(id, 100)
	assert_eq(_p.profiles()[0]["bilge_turns"], {"day": 100, "count": 1})
	_p.note_bilge_turn("yok", 100)
	assert_false(_p.bilge_turn_allowed("yok", 100))

func test_note_returns_new_count() -> void:
	var id: String = _p.create_profile("a", "n", 1)
	assert_eq(_p.note_bilge_turn(id, 100), 1)
	assert_eq(_p.note_bilge_turn(id, 100), 2)
	assert_eq(_p.note_bilge_turn(id, 101), 1, "yeni gün sayacı sıfırdan başlatır")
	assert_eq(_p.note_bilge_turn("yok", 100), 0, "bilinmeyen profil 0 döner")

func test_bilge_wrongs_do_not_cost_stars() -> void:
	var id: String = _p.create_profile("a", "n", 1)
	var out: Dictionary = _p.record_node(id, N1, _res([_rr(0), _rr(3, true), _rr(0)]))
	assert_eq(out["stars"], 3)

func test_same_wrongs_without_bilge_cost_stars() -> void:
	var id: String = _p.create_profile("a", "n", 1)
	var out: Dictionary = _p.record_node(id, N1, _res([_rr(0), _rr(3, false), _rr(0)]))
	assert_lt(out["stars"], 3)

func test_bilge_round_counts_in_mastery() -> void:
	var id: String = _p.create_profile("a", "n", 1)
	_p.record_node(id, N1, _res([_rr(0), _rr(2, true)]))
	assert_eq(int(_p.outcome_record(id, "TEST.1").get("n", 0)), 2)
