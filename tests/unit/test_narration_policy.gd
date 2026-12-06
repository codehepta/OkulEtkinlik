extends GutTest
## Genel satır kısaltma politikası (R2).

const ID: String = "vo.genel.ipucu"

func _heard(n: int, day: int) -> Dictionary:
	return {"n": n, "day": day}

func test_full_until_three_plays() -> void:
	assert_eq(NarrationPolicy.choose(ID, {}, 10), ID)
	assert_eq(NarrationPolicy.choose(ID, _heard(1, 10), 10), ID)
	assert_eq(NarrationPolicy.choose(ID, _heard(2, 10), 10), ID)

func test_short_after_three() -> void:
	assert_eq(NarrationPolicy.choose(ID, _heard(3, 10), 10), ID + ".kisa")
	assert_eq(NarrationPolicy.choose(ID, _heard(9, 14), 16), ID + ".kisa")

func test_full_again_after_seven_days() -> void:
	assert_eq(NarrationPolicy.choose(ID, _heard(5, 10), 16), ID + ".kisa", "6 gün: hâlâ kısa")
	assert_eq(NarrationPolicy.choose(ID, _heard(5, 10), 17), ID, "7 gün: tam")
	var e: Dictionary = NarrationPolicy.record(_heard(5, 10), 17)
	assert_eq(e, {"n": 1, "day": 17}, "uzun aradan sonra sayaç 1'den başlar")

func test_unlisted_never_short() -> void:
	assert_eq(NarrationPolicy.choose("vo.genel.aferin_1", _heard(50, 10), 10), "vo.genel.aferin_1")

func test_record_increments() -> void:
	assert_eq(NarrationPolicy.record({}, 4), {"n": 1, "day": 4})
	assert_eq(NarrationPolicy.record(_heard(2, 4), 6), {"n": 3, "day": 6})

func test_short_line_has_subtitle_of_full() -> void:
	var lines: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/voice_lines.tr.json"))
	for id: String in MotivationConfig.SHORTENABLE:
		assert_true(lines.has(id + ".kisa"), id + ".kisa var")
		var full: Dictionary = lines[id]
		var short: Dictionary = lines[id + ".kisa"]
		assert_eq(short.get("subtitle"), full["text"], id + " altyazı tam metin")
		assert_eq(short["speaker"], full["speaker"])
		assert_true(str(short["text"]).length() < str(full["text"]).length(), id + " kısa metin daha kısa")
