extends GutTest
## Oturum sonu satır sırası (R7).

const VOICE: String = "res://content/voice_lines.tr.json"

func test_lines_order_with_subject() -> void:
	var l: PackedStringArray = DaySummary.lines(PackedStringArray(["fen", "matematik"]), false)
	assert_eq(l, PackedStringArray(["vo.oturum.dinlenme", "vo.oturum.ogrendin.fen", "vo.oturum.anlat"]))

func test_fallback_line_when_nothing_today() -> void:
	var l: PackedStringArray = DaySummary.lines(PackedStringArray(), false)
	assert_eq(l, PackedStringArray(["vo.oturum.dinlenme", "vo.oturum.genel", "vo.oturum.anlat"]))

func test_saved_line_first_after_dinlenme() -> void:
	var l: PackedStringArray = DaySummary.lines(PackedStringArray(["turkce"]), true)
	assert_eq(l, PackedStringArray(["vo.oturum.dinlenme", "vo.oturum.saklandi", "vo.oturum.ogrendin.turkce", "vo.oturum.anlat"]))

func test_soft_close_skips_dinlenme() -> void:
	var l: PackedStringArray = DaySummary.lines(PackedStringArray(["fen"]), false, true)
	assert_eq(l, PackedStringArray(["vo.oturum.ogrendin.fen", "vo.oturum.anlat"]))

func test_soft_close_without_subject_skips_dinlenme() -> void:
	var l: PackedStringArray = DaySummary.lines(PackedStringArray(), false, true)
	assert_eq(l, PackedStringArray(["vo.oturum.genel", "vo.oturum.anlat"]))

func test_repeat_same_day_only_dinlenme() -> void:
	var l: PackedStringArray = DaySummary.lines(PackedStringArray(["fen"]), false, false, true)
	assert_eq(l, PackedStringArray(["vo.oturum.dinlenme"]))
	l = DaySummary.lines(PackedStringArray(), false, true, true)
	assert_eq(l, PackedStringArray(["vo.oturum.dinlenme"]))

func test_repeat_same_day_keeps_saklandi() -> void:
	var l: PackedStringArray = DaySummary.lines(PackedStringArray(["fen"]), true, false, true)
	assert_eq(l, PackedStringArray(["vo.oturum.dinlenme", "vo.oturum.saklandi"]))

func test_no_yarin_in_session_end_lines() -> void:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(VOICE))
	var n: int = 0
	for k: String in (d as Dictionary):
		if k.begins_with("vo.oturum."):
			n += 1
			assert_false(str((d[k] as Dictionary).get("text", "")).to_lower().contains("yarın"), k)
	assert_eq(n, 8)
