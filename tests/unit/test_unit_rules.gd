extends GutTest
## UnitRules (ünite bölümleri) ve ContentValidator.validate_landmarks testleri.

const LESSON_ROOT: String = "res://tests/fixtures/landmark_lesson/g1/turkce/"
const LANDMARKS: String = "res://tests/fixtures/landmarks.json"

var _data: Dictionary
var _u1: Dictionary
var _u2: Dictionary
var _finished: Dictionary = {}

func before_each() -> void:
	_data = JSON.parse_string(FileAccess.get_file_as_string(LANDMARKS))
	_u1 = JSON.parse_string(FileAccess.get_file_as_string(LESSON_ROOT + "u01.json"))
	_u2 = JSON.parse_string(FileAccess.get_file_as_string(LESSON_ROOT + "u02.json"))
	_finished = {}

func _done(id: String) -> bool:
	return _finished.has(id)

func _units() -> Array[Dictionary]:
	return [_u1, _u2] as Array[Dictionary]

func _unit_map() -> Dictionary:
	return {_u1["id"]: _u1, _u2["id"]: _u2}

func _has_voice(_k: String) -> bool:
	return true

func _errs(data: Dictionary) -> Array[String]:
	return ContentValidator.validate_landmarks(data, _unit_map(), _has_voice)

func test_segments_split_at_until() -> void:
	var segs: Array[Dictionary] = UnitRules.segments(_u2, _data)
	assert_eq(segs.size(), 2)
	assert_eq(segs[0]["id"], "g1.turkce.u02#1")
	assert_eq(segs[1]["id"], "g1.turkce.u02#2")
	assert_eq(segs[0]["landmark"], "yapi_b")
	assert_eq(segs[0]["nodes"], PackedStringArray(["g1.turkce.u02.n01", "g1.turkce.u02.n02"]))
	assert_eq(segs[1]["nodes"], PackedStringArray(["g1.turkce.u02.n03", "g1.turkce.u02.n04"]))

func test_unmapped_unit_has_no_segments() -> void:
	var u: Dictionary = _u2.duplicate(true)
	u["id"] = "g1.turkce.u09"
	assert_eq(UnitRules.segments(u, _data).size(), 0)

func test_segments_for_lists_units_in_order() -> void:
	var ids: Array[String] = []
	for s: Dictionary in UnitRules.segments_for(_units(), _data):
		ids.append(s["id"])
	assert_eq(ids, ["g1.turkce.u01#1", "g1.turkce.u02#1", "g1.turkce.u02#2"] as Array[String])

func test_current_segment_first_unfinished() -> void:
	for id: String in ["g1.turkce.u01.n01", "g1.turkce.u01.n02", "g1.turkce.u02.n01"]:
		_finished[id] = true
	var segs: Array[Dictionary] = UnitRules.segments_for(_units(), _data)
	assert_eq(UnitRules.current_segment(segs, _done), "g1.turkce.u02#1")

func test_current_segment_empty_when_all_done() -> void:
	for u: Dictionary in _units():
		for n: Dictionary in u["nodes"]:
			_finished[n["id"]] = true
	var segs: Array[Dictionary] = UnitRules.segments_for(_units(), _data)
	assert_eq(UnitRules.current_segment(segs, _done), "")

func test_pending_builds_excludes_shown() -> void:
	for u: Dictionary in _units():
		for n: Dictionary in u["nodes"]:
			_finished[n["id"]] = true
	var segs: Array[Dictionary] = UnitRules.segments_for(_units(), _data)
	var pending: PackedStringArray = UnitRules.pending_builds(segs, _done, ["g1.turkce.u01#1"])
	assert_eq(pending, PackedStringArray(["g1.turkce.u02#1", "g1.turkce.u02#2"]))

func test_pending_builds_skips_unfinished() -> void:
	_finished["g1.turkce.u01.n01"] = true
	var segs: Array[Dictionary] = UnitRules.segments_for(_units(), _data)
	assert_eq(UnitRules.pending_builds(segs, _done, []).size(), 0)

func test_is_done_and_unit_done() -> void:
	_finished["g1.turkce.u01.n01"] = true
	assert_false(UnitRules.unit_done(_u1, _done))
	_finished["g1.turkce.u01.n02"] = true
	assert_true(UnitRules.unit_done(_u1, _done))
	var seg: Dictionary = UnitRules.segments(_u1, _data)[0]
	assert_true(UnitRules.is_done(seg, _done))

func test_fixture_landmarks_valid() -> void:
	assert_eq(_errs(_data), [] as Array[String])

## Yalnızca "bu ünitede yok" hatası; son konum geçersizken "son düğümde bitmeli" eklenmez.
func test_until_in_other_unit_is_error() -> void:
	_data["units"]["g1.turkce.u01"][0]["until"] = "g1.turkce.u02.n02"
	var expected: Array[String] = [ContentValidator.msg("err.landmarks.until_missing",
		{"id": "g1.turkce.u01", "until": "g1.turkce.u02.n02"})]
	assert_eq(_errs(_data), expected)

func test_respectful_with_toy_is_error() -> void:
	_data["landmarks"]["yapi_c"]["toy"] = ["glow"]
	assert_gt(_errs(_data).size(), 0)

func test_unknown_step_kind_is_error() -> void:
	_data["landmarks"]["yapi_a"]["toy"] = ["glow", "yuvarlan"]
	assert_gt(_errs(_data).size(), 0)

func test_spin_step_needs_spin_key() -> void:
	_data["landmarks"]["yapi_b"]["spin"] = ""
	assert_gt(_errs(_data).size(), 0)

func test_until_must_increase_and_end_at_last_node() -> void:
	_data["units"]["g1.turkce.u02"][1]["until"] = "g1.turkce.u02.n03"
	assert_gt(_errs(_data).size(), 0, "son bölüm son düğümde bitmeli")
	_data["units"]["g1.turkce.u02"][1]["until"] = "g1.turkce.u02.n02"
	assert_gt(_errs(_data).size(), 0, "sıra artmalı")

func test_undefined_landmark_and_unknown_unit_are_errors() -> void:
	_data["units"]["g1.turkce.u01"][0]["landmark"] = "yok"
	assert_gt(_errs(_data).size(), 0)
	_data = JSON.parse_string(FileAccess.get_file_as_string(LANDMARKS))
	_data["units"]["g1.turkce.u77"] = []
	assert_gt(_errs(_data).size(), 0)

func test_missing_voice_is_error() -> void:
	var none: Callable = func(_k: String) -> bool: return false
	assert_gt(ContentValidator.validate_landmarks(_data, _unit_map(), none).size(), 0)

func test_constants() -> void:
	assert_eq(MotivationConfig.LANDMARK_GAP_PX, 300)
	assert_eq(MotivationConfig.BUILD_TAPS, 3)
	assert_eq(MotivationConfig.BUILD_TAPS_REDUCED, 1)
	assert_eq(MotivationConfig.TOY_MIN_TARGET, 128)
	assert_eq(MotivationConfig.MAX_FLASH_HZ, 3)

func test_asset_prefix_landmark() -> void:
	assert_eq(AssetPaths.image_path("landmark.okul_cani"), "res://assets/images/landmarks/okul_cani.png")

func test_content_db_landmarks_missing_file_is_empty() -> void:
	var db: Node = autofree(load("res://autoload/content_db.gd").new())
	db.landmarks_path = "res://tests/fixtures/yok.json"
	assert_eq(db.landmarks(), {"landmarks": {}, "units": {}})

func test_content_db_landmarks_reads_and_caches() -> void:
	var db: Node = autofree(load("res://autoload/content_db.gd").new())
	db.landmarks_path = LANDMARKS
	assert_true((db.landmarks()["landmarks"] as Dictionary).has("yapi_a"))
	db.landmarks_path = "res://tests/fixtures/yok.json"
	assert_true((db.landmarks()["landmarks"] as Dictionary).has("yapi_a"), "önbellekten gelir")

# --- Ek parça kuralları ---

const SEG_LM: Dictionary = {
	"g1.turkce.u05#1": "kitaplik", "g2.turkce.u04#1": "kitaplik", "g3.turkce.u04#1": "kitaplik",
	"g2.turkce.u04#2": "okul",
}

func test_grade_of_segment() -> void:
	assert_eq(UnitRules.grade_of_segment("g2.turkce.u04#1"), 2)
	assert_eq(UnitRules.grade_of_segment("g3.fen.u01#2"), 3)
	assert_eq(UnitRules.grade_of_segment("bozuk"), 1)
	assert_eq(UnitRules.grade_of_segment("gx.turkce.u01#1"), 1)
	assert_eq(UnitRules.grade_of_segment(""), 1)

func test_landmark_levels_sorted_unique() -> void:
	var built: PackedStringArray = PackedStringArray(["g3.turkce.u04#1", "g1.turkce.u05#1", "g2.turkce.u04#2"])
	assert_eq(UnitRules.landmark_levels("kitaplik", built, SEG_LM), [1, 3] as Array[int])
	assert_eq(UnitRules.landmark_levels("okul", built, SEG_LM), [2] as Array[int])
	assert_eq(UnitRules.landmark_levels("yok", built, SEG_LM), [] as Array[int])

func test_addon_grades_first_is_base() -> void:
	assert_eq(UnitRules.addon_grades([1, 2] as Array[int]), [2] as Array[int])
	assert_eq(UnitRules.addon_grades([2, 3] as Array[int]), [3] as Array[int])
	assert_eq(UnitRules.addon_grades([1, 2, 3] as Array[int]), [2, 3] as Array[int])
	assert_eq(UnitRules.addon_grades([3] as Array[int]), [] as Array[int])
	assert_eq(UnitRules.addon_grades([] as Array[int]), [] as Array[int])

func test_build_kind_addon_when_lower_grade_built() -> void:
	var built: PackedStringArray = PackedStringArray(["g1.turkce.u05#1"])
	assert_eq(UnitRules.build_kind("g2.turkce.u04#1", built, SEG_LM), "addon")

func test_build_kind_base_when_only_this_grade() -> void:
	var built: PackedStringArray = PackedStringArray(["g2.turkce.u04#1"])
	assert_eq(UnitRules.build_kind("g2.turkce.u04#1", built, SEG_LM), "base", "kendisi kurulmuş sayılsa da temel")
	built = PackedStringArray(["g2.turkce.u04#1", "g3.turkce.u04#1"])
	assert_eq(UnitRules.build_kind("g3.turkce.u04#1", built, SEG_LM), "addon")
	assert_eq(UnitRules.addon_grades(UnitRules.landmark_levels("kitaplik", built, SEG_LM)), [3] as Array[int])

func test_build_kind_same_grade_other_landmark_is_base() -> void:
	var built: PackedStringArray = PackedStringArray(["g2.turkce.u04#1"])
	assert_eq(UnitRules.build_kind("g2.turkce.u04#2", built, SEG_LM), "base")

func test_build_kind_unknown_segment_is_base() -> void:
	assert_eq(UnitRules.build_kind("g9.x.u01#1", PackedStringArray(), SEG_LM), "base")

func test_segment_landmarks_from_unit_map() -> void:
	var data: Dictionary = {"units": {
		"g1.turkce.u05": [{"until": "a", "landmark": "kitaplik"}, {"until": "b", "landmark": "okuma_banki"}],
		"g2.turkce.u04": [{"until": "c", "landmark": "kitaplik"}],
		"g2.turkce.u09": "bozuk",
	}}
	assert_eq(UnitRules.segment_landmarks(data), {
		"g1.turkce.u05#1": "kitaplik", "g1.turkce.u05#2": "okuma_banki", "g2.turkce.u04#1": "kitaplik"})
	assert_eq(UnitRules.segment_landmarks({}), {})

# --- Sessiz tohumlama ---

func _done_set(ids: Array) -> Callable:
	return func(id: String) -> bool: return ids.has(id)

func test_silent_seed_unknown_done_is_shown() -> void:
	var r: Dictionary = UnitRules.silent_seed(PackedStringArray(["a#1", "b#1"]), ["a#1"], [], _done_set(["a#1", "b#1"]))
	assert_eq(r["shown"], ["b#1"], "yalnız bilinmeyen + bitmiş sessiz")
	assert_eq(r["known"], ["a#1", "b#1"])

func test_silent_seed_known_later_done_not_shown() -> void:
	var r: Dictionary = UnitRules.silent_seed(PackedStringArray(["a#1", "b#1"]), ["a#1", "b#1"], [], _done_set(["a#1"]))
	assert_eq(r["shown"], [], "bilinen bölüm sonradan bitti: inşa oynar")

func test_silent_seed_null_known_marks_all_done() -> void:
	var r: Dictionary = UnitRules.silent_seed(PackedStringArray(["a#1", "b#1", "c#1"]), null, ["z#1"], _done_set(["a#1", "c#1"]))
	assert_eq(r["shown"], ["z#1", "a#1", "c#1"])
	assert_eq(r["known"], ["a#1", "b#1", "c#1"])

func test_silent_seed_no_duplicates_and_inputs_untouched() -> void:
	var known: Array = ["a#1"]
	var shown: Array = ["b#1"]
	var r: Dictionary = UnitRules.silent_seed(PackedStringArray(["a#1", "b#1"]), known, shown, _done_set(["a#1", "b#1"]))
	assert_eq(r["shown"], ["b#1"], "zaten gösterilen tekrarlanmaz")
	assert_eq(known, ["a#1"])
	assert_eq(shown, ["b#1"])

# --- Doğrulayıcı: yinelenen ve paylaşılan yapı ---

func test_duplicate_landmark_in_same_grade_subject_is_error() -> void:
	_data["units"]["g1.turkce.u02"][0]["landmark"] = "yapi_a"
	assert_gt(_errs(_data).size(), 0, "aynı sınıf+derste yinelenen yapı")

func test_landmark_shared_across_subjects_is_error() -> void:
	var u: Dictionary = _u2.duplicate(true)
	u["id"] = "g1.matematik.u02"
	var units: Dictionary = _unit_map()
	units[u["id"]] = u
	_data["units"]["g1.matematik.u02"] = [{"until": "g1.turkce.u02.n04", "landmark": "yapi_a"}]
	var errs: Array[String] = ContentValidator.validate_landmarks(_data, units, _has_voice)
	assert_gt(errs.size(), 0, "iki derste paylaşılan yapı")

func test_same_landmark_in_different_grades_same_subject_is_ok() -> void:
	var u: Dictionary = _u2.duplicate(true)
	u["id"] = "g2.turkce.u02"
	var units: Dictionary = _unit_map()
	units[u["id"]] = u
	_data["units"]["g2.turkce.u02"] = [{"until": "g1.turkce.u02.n04", "landmark": "yapi_a"}]
	assert_eq(ContentValidator.validate_landmarks(_data, units, _has_voice), [] as Array[String])
