extends GutTest
## BreakAdvisor (R6): süre sınırına yaklaşırken durak öncesi uyarı ve harita satırı eşikleri.

const MOLA_LINES: Dictionary = {
	"vo.mola.once_bu_durak": "Önce bu durak, sonra dinleniyoruz.",
	"vo.mola.son_soru": "Son soru, sonra dinleniyoruz.",
	"vo.mola.birazdan": "Birazdan dinlenme zamanı.",
	"vo.mola.burada_duralim": "Bugünlük burada duralım.",
}

func test_config_values() -> void:
	assert_eq(MotivationConfig.SECONDS_PER_ROUND_EST, 45)
	assert_eq(MotivationConfig.WARN_MARGIN_S, 90)

func test_no_warn_when_unlimited() -> void:
	assert_false(BreakAdvisor.should_warn(-1, 3), "sınır yok ya da bugünlük açık")
	assert_false(BreakAdvisor.should_warn(-1, 0))
	assert_false(BreakAdvisor.near_end(-1))

func test_warn_threshold() -> void:
	# 3 tur: 3 * 45 + 90 = 225 sn.
	assert_true(BreakAdvisor.should_warn(224, 3))
	assert_false(BreakAdvisor.should_warn(225, 3))
	assert_true(BreakAdvisor.should_warn(0, 3))
	assert_false(BreakAdvisor.should_warn(1000, 3))
	# 6 tur: 6 * 45 + 90 = 360 sn.
	assert_true(BreakAdvisor.should_warn(359, 6))
	assert_false(BreakAdvisor.should_warn(360, 6))

func test_near_end_threshold() -> void:
	# 90 + 3 * 45 = 225 sn.
	assert_true(BreakAdvisor.near_end(0))
	assert_true(BreakAdvisor.near_end(224))
	assert_false(BreakAdvisor.near_end(225))
	assert_false(BreakAdvisor.near_end(3600))

func test_mola_lines_exact_and_bilge() -> void:
	var d: Dictionary = _voice_lines()
	for id: String in MOLA_LINES:
		assert_true(d.has(id), id)
		var e: Dictionary = d.get(id, {})
		assert_eq(str(e.get("text", "")), str(MOLA_LINES[id]), id)
		assert_eq(str(e.get("speaker", "")), "BILGE", id)

func test_no_bir_durak_daha_phrases() -> void:
	var d: Dictionary = _voice_lines()
	var n: int = 0
	for id: String in d:
		if not id.begins_with("vo.mola."):
			continue
		n += 1
		var t: String = str((d[id] as Dictionary).get("text", "")).to_lower()
		for bad: String in ["daha", "az kaldı", "yarın"]:
			assert_false(t.contains(bad), "%s: '%s' geçmemeli" % [id, bad])
	assert_eq(n, MOLA_LINES.size(), "yalnızca dört mola satırı")

func _voice_lines() -> Dictionary:
	var f: FileAccess = FileAccess.open("res://content/voice_lines.tr.json", FileAccess.READ)
	return JSON.parse_string(f.get_as_text()) as Dictionary
