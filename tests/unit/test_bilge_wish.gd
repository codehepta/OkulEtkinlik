extends GutTest
## B2: Bilge'nin küçük isteklerinin saf kuralları (görünme koşulu, hedef seçimi, satır).

func test_can_show_only_when_all_false() -> void:
	# [gösterildi, ön uyarı penceresi, kilitli] -> beklenen
	var table: Array = [
		[false, false, false, true],
		[true, false, false, false],
		[false, true, false, false],
		[false, false, true, false],
		[true, true, false, false],
		[true, false, true, false],
		[false, true, true, false],
		[true, true, true, false],
	]
	for row: Array in table:
		assert_eq(BilgeWish.can_show(bool(row[0]), bool(row[1]), bool(row[2])), bool(row[3]), str(row))

func test_pick_map_cycles_candidates_by_day() -> void:
	var regions: PackedStringArray = PackedStringArray(["matematik", "turkce"])
	assert_eq(BilgeWish.pick_map(0, regions), {"kind": "region", "target": "matematik"})
	assert_eq(BilgeWish.pick_map(1, regions), {"kind": "region", "target": "turkce"})
	assert_eq(BilgeWish.pick_map(2, regions), {"kind": "tree_house", "target": ""})
	assert_eq(BilgeWish.pick_map(3, regions), {"kind": "region", "target": "matematik"})

func test_pick_map_days_differ() -> void:
	var regions: PackedStringArray = PackedStringArray(["matematik", "turkce", "hayat_bilgisi"])
	var a: Dictionary = BilgeWish.pick_map(0, regions)
	var b: Dictionary = BilgeWish.pick_map(1, regions)
	var c: Dictionary = BilgeWish.pick_map(2, regions)
	assert_ne(a, b)
	assert_ne(b, c)
	assert_ne(a, c)

func test_pick_map_is_deterministic_on_real_day_numbers() -> void:
	var regions: PackedStringArray = PackedStringArray(["matematik", "turkce", "hayat_bilgisi"])
	assert_eq(BilgeWish.pick_map(20429, regions), BilgeWish.pick_map(20429, regions))
	# 4 aday: 20429 % 4 == 1 -> turkce
	assert_eq(BilgeWish.pick_map(20429, regions), {"kind": "region", "target": "turkce"})

func test_pick_map_without_regions_is_tree_house() -> void:
	assert_eq(BilgeWish.pick_map(5, PackedStringArray()), {"kind": "tree_house", "target": ""})

func test_pick_path_only_returns_built() -> void:
	var built: PackedStringArray = PackedStringArray(["g1.turkce.u01#1", "g1.turkce.u02#1"])
	for day: int in 30:
		var w: Dictionary = BilgeWish.pick_path(day, built)
		assert_eq(str(w["kind"]), "toy")
		assert_true(built.has(str(w["target"])), "gün %d: kurulmamış yapı dönmemeli" % day)
	assert_eq(str(BilgeWish.pick_path(0, built)["target"]), "g1.turkce.u01#1")
	assert_eq(str(BilgeWish.pick_path(1, built)["target"]), "g1.turkce.u02#1")
	assert_eq(str(BilgeWish.pick_path(2, built)["target"]), "g1.turkce.u01#1")

func test_pick_path_empty_is_empty() -> void:
	assert_eq(BilgeWish.pick_path(3, PackedStringArray()), {})

func test_voice_for_kinds() -> void:
	assert_eq(BilgeWish.voice_for("region"), "vo.bilge.istek.bolge")
	assert_eq(BilgeWish.voice_for("tree_house"), "vo.bilge.istek.agac_evi")
	assert_eq(BilgeWish.voice_for("toy"), "vo.bilge.istek.yapi")
	assert_eq(BilgeWish.voice_for("baska"), "")

func test_wish_lines_exist_and_are_gentle() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/voice_lines.tr.json"))
	assert_true(data is Dictionary)
	var lines: Dictionary = data as Dictionary
	var expected: Dictionary = {
		"vo.bilge.istek.bolge": "Hadi buraya gidelim mi?",
		"vo.bilge.istek.agac_evi": "Ağaç Evi'ne bir bakalım mı?",
		"vo.bilge.istek.yapi": "Şuna bir dokunsak mı?",
		"vo.bilge.istek.oldu": "Ne güzel oldu!",
	}
	for k: String in expected:
		assert_true(lines.has(k), k)
		if lines.has(k):
			assert_eq(str((lines[k] as Dictionary)["text"]), str(expected[k]))
			assert_eq(str((lines[k] as Dictionary)["speaker"]), "BILGE")
	assert_eq(BilgeWish.THANKS_LINE, "vo.bilge.istek.oldu")
