extends GutTest
## Kayıt şeması: heard / sticker_days alanları ve göç (R2).

func test_migrate_v2_adds_heard_and_sticker_days_keeps_nodes() -> void:
	var v2: Dictionary = {"schema_version": 2, "profiles": [
		{"id": "p1", "grade": 1, "nodes": {"n": {"best_stars": 3.0, "plays": 2.0}}, "stickers": ["s1"]},
	]}
	var m: Dictionary = SaveSchema.migrate(v2)
	var p: Dictionary = m["profiles"][0]
	assert_eq(p["heard"], {})
	assert_eq(p["sticker_days"], {})
	assert_eq(p["nodes"], {"n": {"best_stars": 3, "plays": 2}})
	assert_eq(p["stickers"], ["s1"])
	assert_eq(m["schema_version"], SaveSchema.VERSION)

func test_new_profile_has_heard_and_sticker_days() -> void:
	var p: Dictionary = SaveSchema.new_profile("p1", "a", "b", 1)
	assert_eq(p["heard"], {})
	assert_eq(p["sticker_days"], {})

func test_heard_entries_become_ints() -> void:
	var d: Dictionary = {"schema_version": 3, "profiles": [
		{"id": "p1", "heard": {"vo.genel.ipucu": {"n": 3.0, "day": 100.0}}},
	]}
	var e: Dictionary = SaveSchema.migrate(d)["profiles"][0]["heard"]["vo.genel.ipucu"]
	assert_typeof(e["n"], TYPE_INT)
	assert_typeof(e["day"], TYPE_INT)

func test_old_usage_gets_empty_profiles() -> void:
	var d: Dictionary = {"schema_version": 3, "usage": {"day": 5, "seconds": 7.0, "unlocked_day": -1}}
	var m: Dictionary = SaveSchema.migrate(d)
	assert_eq(m["usage"]["profiles"], {})
	assert_eq(m["usage"]["seconds"], 7)

func test_usage_profiles_become_ints() -> void:
	var d: Dictionary = {"schema_version": 3, "usage": {"profiles": {"p1": 12.0}}}
	var m: Dictionary = SaveSchema.migrate(d)
	assert_typeof(m["usage"]["profiles"]["p1"], TYPE_INT)

func test_new_profile_has_decor_fields() -> void:
	var p: Dictionary = SaveSchema.new_profile("p1", "a", "b", 1)
	assert_eq(p["decor_count"], 0)
	assert_eq(p["decor_seen"], 0)
	assert_null(p["landmarks_shown"])

func test_landmarks_known_not_filled_by_defaults() -> void:
	assert_false(SaveSchema.new_profile("p1", "a", "b", 1).has("landmarks_known"))
	var d: Dictionary = {"schema_version": 3, "profiles": [{"id": "p1", "grade": 1}]}
	assert_false(SaveSchema.migrate(d)["profiles"][0].has("landmarks_known"), "yok = bilinmiyor")
	assert_eq(SaveSchema.VERSION, 3)

func test_decor_ints_normalized() -> void:
	var d: Dictionary = {"schema_version": 3, "profiles": [{"id": "p1", "decor_count": 2.0, "decor_seen": 1.0}]}
	var p: Dictionary = SaveSchema.migrate(d)["profiles"][0]
	assert_typeof(p["decor_count"], TYPE_INT)
	assert_typeof(p["decor_seen"], TYPE_INT)

func test_bilge_defaults_added_to_old_save() -> void:
	var d: Dictionary = {"schema_version": 3, "settings": {"daily_limit_min": 20}, "profiles": [{"id": "p1"}]}
	var m: Dictionary = SaveSchema.migrate(d)
	assert_eq(m["schema_version"], 3)
	assert_true(m["settings"]["bilge_turns_enabled"])
	assert_eq(m["profiles"][0]["bilge_turns"], {"day": -1, "count": 0})

func test_bilge_turns_malformed_repaired_and_ints() -> void:
	var d: Dictionary = {"schema_version": 3, "profiles": [{"id": "p1", "bilge_turns": 5}, {"id": "p2", "bilge_turns": {"day": 7.0, "count": 2.0}}]}
	var m: Dictionary = SaveSchema.migrate(d)
	assert_eq(m["profiles"][0]["bilge_turns"], {"day": -1, "count": 0})
	assert_typeof(m["profiles"][1]["bilge_turns"]["day"], TYPE_INT)
	assert_typeof(m["profiles"][1]["bilge_turns"]["count"], TYPE_INT)
	assert_eq(m["profiles"][1]["bilge_turns"]["count"], 2)
