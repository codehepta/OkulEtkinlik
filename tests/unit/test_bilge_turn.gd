extends GutTest
## Bilge'nin deneme turu: saf kurallar (uygunluk, sıklık, tipik hatalar).

func _rr(wrong: int = 0, helped: bool = false) -> RoundResult:
	var r: RoundResult = RoundResult.new()
	r.attempts = wrong + 1
	r.wrong = wrong
	r.helped = helped
	return r

func _good_records() -> Array[Dictionary]:
	return [{"mastery": 0.95, "n": 6, "adj": 1}] as Array[Dictionary]

func _rounds(templates: Array) -> Array:
	var out: Array = []
	for t: Variant in templates:
		out.append({"template": str(t), "params": {}})
	return out

## Seçilen bir düğüm kimliği bulur (g2/g3 + matematik/fen).
func _find_selected_id(prefix: String, want_selected: bool) -> String:
	for i: int in range(1, 400):
		var id: String = "%s.u%02d.n01" % [prefix, i]
		if BilgeTurn.selected(id) == want_selected:
			return id
	return ""

# --- fnv1a / selected ---

func test_fnv1a_known_values() -> void:
	assert_eq(BilgeTurn.fnv1a("a"), 0xe40c292c)
	assert_eq(BilgeTurn.fnv1a(""), 0x811c9dc5)

func test_selected_uses_mod() -> void:
	for id: String in ["g2.matematik.u03.n03", "g2.matematik.u03.n09", "g3.fen.u04.n01"]:
		assert_eq(BilgeTurn.selected(id), BilgeTurn.fnv1a(id) % MotivationConfig.BILGE_SELECT_MOD == 0, id)
	assert_true(BilgeTurn.selected("g2.matematik.u03.n03"))
	assert_true(BilgeTurn.selected("g2.matematik.u03.n09"))

# --- template_ok ---

func test_template_ok_matematik() -> void:
	for t: String in ["count_choose", "balloon_pop", "balance"]:
		assert_true(BilgeTurn.template_ok(t, "matematik", {}), t)
	assert_false(BilgeTurn.template_ok("sort_bins", "matematik", {}))
	assert_false(BilgeTurn.template_ok("match_pairs", "matematik", {}))

func test_template_ok_fen_sort_bins() -> void:
	var good: Dictionary = {"bins": [
		{"label": {"type": "text", "value": "fen.txt.kati"}},
		{"label": {"type": "text", "value": "fen.txt.sivi"}}]}
	assert_true(BilgeTurn.template_ok("sort_bins", "fen", good))
	var flat: Dictionary = {"bins": [{"type": "text", "value": "fen.txt.gaz"}, {"type": "text", "value": "fen.txt.sivi"}]}
	assert_true(BilgeTurn.template_ok("sort_bins", "fen", flat))
	var bad: Dictionary = {"bins": [
		{"label": {"type": "text", "value": "fen.txt.kati"}},
		{"label": {"type": "text", "value": "fen.txt.isik"}}]}
	assert_false(BilgeTurn.template_ok("sort_bins", "fen", bad))
	assert_false(BilgeTurn.template_ok("sort_bins", "fen", {}))
	assert_false(BilgeTurn.template_ok("sort_bins", "fen", {"bins": []}))

func test_template_ok_rejects_estimate_mode() -> void:
	assert_false(BilgeTurn.template_ok("count_choose", "matematik", {"estimates": [10, 20]}))
	assert_true(BilgeTurn.template_ok("count_choose", "matematik", {"estimates": []}))
	assert_false(BilgeTurn.template_ok("balance", "matematik", {"ask": "estimate"}))
	assert_true(BilgeTurn.template_ok("balance", "matematik", {"ask": "count"}))

func test_bilge_index_skips_estimate_round() -> void:
	var id: String = _find_selected_id("g2.matematik", true)
	var rounds: Array = _rounds(["match_pairs", "match_pairs", "balloon_pop", "count_choose"])
	(rounds[3] as Dictionary)["params"] = {"estimates": [5, 10]}
	assert_eq(BilgeTurn.bilge_index(id, rounds), 2)

func test_template_ok_other_combinations_false() -> void:
	assert_false(BilgeTurn.template_ok("count_choose", "fen", {}))
	assert_false(BilgeTurn.template_ok("count_choose", "turkce", {}))
	assert_false(BilgeTurn.template_ok("balloon_pop", "hayat_bilgisi", {}))

# --- bilge_index ---

func test_bilge_index_last_eligible_round() -> void:
	var id: String = _find_selected_id("g2.matematik", true)
	var rounds: Array = _rounds(["count_choose", "balloon_pop", "balance", "match_pairs", "count_choose"])
	assert_eq(BilgeTurn.bilge_index(id, rounds), 4)
	rounds = _rounds(["count_choose", "balloon_pop", "balance", "match_pairs", "sort_bins"])
	assert_eq(BilgeTurn.bilge_index(id, rounds), 2)

func test_bilge_index_min_index_and_min_rounds() -> void:
	var id: String = _find_selected_id("g3.matematik", true)
	assert_eq(BilgeTurn.bilge_index(id, _rounds(["count_choose", "balance", "match_pairs", "match_pairs"])), -1, "indeks 0 ve 1 uygun değil")
	assert_eq(BilgeTurn.bilge_index(id, _rounds(["match_pairs", "match_pairs", "count_choose"])), -1, "4'ten az tur")

func test_bilge_index_grade_subject_and_selection() -> void:
	var rounds: Array = _rounds(["match_pairs", "match_pairs", "count_choose", "match_pairs"])
	assert_eq(BilgeTurn.bilge_index(_find_selected_id("g2.matematik", true), rounds), 2)
	assert_eq(BilgeTurn.bilge_index(_find_selected_id("g1.matematik", true), rounds), -1, "1. sınıf yok")
	assert_eq(BilgeTurn.bilge_index(_find_selected_id("g2.turkce", true), rounds), -1)
	assert_eq(BilgeTurn.bilge_index(_find_selected_id("g2.hayat_bilgisi", true), rounds), -1)
	assert_eq(BilgeTurn.bilge_index(_find_selected_id("g2.matematik", false), rounds), -1, "seçilmeyen durak")

func test_bilge_index_fen_needs_matter_bins() -> void:
	var id: String = _find_selected_id("g3.fen", true)
	var matter: Dictionary = {"template": "sort_bins", "params": {"bins": [
		{"label": {"value": "fen.txt.kati"}}, {"label": {"value": "fen.txt.sivi"}}]}}
	var other: Dictionary = {"template": "sort_bins", "params": {"bins": [
		{"label": {"value": "fen.txt.isik"}}, {"label": {"value": "fen.txt.koku"}}]}}
	assert_eq(BilgeTurn.bilge_index(id, [other, other, matter, other]), 2)
	assert_eq(BilgeTurn.bilge_index(id, [other, other, other, other]), -1)

# --- round_ready ---

func test_round_ready_happy_path() -> void:
	assert_true(BilgeTurn.round_ready([_rr(), _rr()] as Array[RoundResult], _good_records()))

func test_round_ready_needs_two_results() -> void:
	assert_false(BilgeTurn.round_ready([_rr()] as Array[RoundResult], _good_records()))
	assert_false(BilgeTurn.round_ready([] as Array[RoundResult], _good_records()))

func test_round_ready_rejects_help_and_double_wrong() -> void:
	assert_false(BilgeTurn.round_ready([_rr(0, true), _rr(), _rr()] as Array[RoundResult], _good_records()))
	assert_false(BilgeTurn.round_ready([_rr(2), _rr(), _rr()] as Array[RoundResult], _good_records()))

func test_round_ready_last_two_must_be_clean() -> void:
	assert_false(BilgeTurn.round_ready([_rr(), _rr(1), _rr()] as Array[RoundResult], _good_records()))
	assert_false(BilgeTurn.round_ready([_rr(), _rr(), _rr(1)] as Array[RoundResult], _good_records()))
	assert_true(BilgeTurn.round_ready([_rr(1), _rr(), _rr()] as Array[RoundResult], _good_records()))

func test_round_ready_records() -> void:
	var two: Array[RoundResult] = [_rr(), _rr()]
	assert_false(BilgeTurn.round_ready(two, [] as Array[Dictionary]))
	assert_false(BilgeTurn.round_ready(two, [{"mastery": 0.95, "n": 2, "adj": 1}] as Array[Dictionary]), "n < 3")
	assert_true(BilgeTurn.round_ready(two, [{"mastery": 0.95, "n": 3, "adj": 1}] as Array[Dictionary]), "n = 3 yeter")
	assert_false(BilgeTurn.round_ready(two, [{"mastery": 0.3, "n": 6, "adj": 0}] as Array[Dictionary]), "düşük ustalık")
	assert_false(BilgeTurn.round_ready(two, [
		{"mastery": 0.95, "n": 6, "adj": 1}, {"mastery": 0.3, "n": 6, "adj": 0}] as Array[Dictionary]), "her kayıt")

# --- günlük sınır ---

func test_daily_cap() -> void:
	assert_true(BilgeTurn.under_daily_cap({}, 100))
	assert_true(BilgeTurn.under_daily_cap({"day": 99, "count": 5}, 100))
	assert_true(BilgeTurn.under_daily_cap({"day": 100, "count": 1}, 100))
	assert_false(BilgeTurn.under_daily_cap({"day": 100, "count": 2}, 100))

func test_noted_returns_new_record() -> void:
	var rec: Dictionary = {"day": 100, "count": 1}
	var n: Dictionary = BilgeTurn.noted(rec, 100)
	assert_eq(int(n["count"]), 2)
	assert_eq(int(n["day"]), 100)
	assert_eq(int(rec["count"]), 1, "girdi değişmez")
	var fresh: Dictionary = BilgeTurn.noted({"day": 99, "count": 2}, 100)
	assert_eq(int(fresh["day"]), 100)
	assert_eq(int(fresh["count"]), 1)
	var empty: Dictionary = BilgeTurn.noted({}, 7)
	assert_eq(int(empty["count"]), 1)

# --- hata üreticileri ---

func test_count_mistake() -> void:
	assert_eq(BilgeTurn.count_mistake(7, [6, 7, 8] as Array[int]), 6)
	assert_eq(BilgeTurn.count_mistake(1, [1, 2, 3] as Array[int]), 2)
	assert_eq(BilgeTurn.count_mistake(5, [5, 9, 12] as Array[int]), 9, "count-1/+1 yoksa en yakın")
	assert_eq(BilgeTurn.count_mistake(5, [5, 3, 7] as Array[int]), 3, "eşitlikte küçük")

func test_arith_mistake_addition_carry() -> void:
	assert_eq(BilgeTurn.arith_mistake(27, "+", 15, 42, [32, 42, 52] as Array[int]), 32)
	# aday seçenekte yoksa near
	assert_eq(BilgeTurn.arith_mistake(27, "+", 15, 42, [41, 42, 50] as Array[int]), 41)
	# elde yok: near
	assert_eq(BilgeTurn.arith_mistake(21, "+", 15, 36, [35, 36, 40] as Array[int]), 35)

func test_arith_mistake_subtraction_borrow() -> void:
	assert_eq(BilgeTurn.arith_mistake(42, "-", 15, 27, [27, 33, 37] as Array[int]), 33)
	assert_eq(BilgeTurn.arith_mistake(48, "-", 15, 33, [32, 33, 40] as Array[int]), 32, "onluk bozma yok: near")

func test_arith_mistake_every_column() -> void:
	assert_eq(BilgeTurn.arith_mistake(608, "-", 259, 349, [349, 451, 359] as Array[int]), 451, "her basamakta küçük-büyük")
	assert_eq(BilgeTurn.arith_mistake(58, "+", 67, 125, [15, 125, 135] as Array[int]), 15, "her basamakta eldesiz")
	assert_eq(BilgeTurn.arith_mistake(58, "+", 67, 125, [124, 125, 135] as Array[int]), 124, "aday seçenekte yok: near")

func test_arith_mistake_multiplication_and_division() -> void:
	assert_eq(BilgeTurn.arith_mistake(4, "×", 3, 12, [8, 12, 16] as Array[int]), 8)
	assert_eq(BilgeTurn.arith_mistake(4, "×", 3, 12, [11, 12, 16] as Array[int]), 11, "aday seçenekte yok")
	assert_eq(BilgeTurn.arith_mistake(12, "÷", 3, 4, [3, 4, 9] as Array[int]), 3)

func test_relation_mistake() -> void:
	assert_eq(BilgeTurn.relation_mistake("<"), ">")
	assert_eq(BilgeTurn.relation_mistake(">"), "<")
	assert_eq(BilgeTurn.relation_mistake("="), ">")

func test_near_mistake() -> void:
	assert_eq(BilgeTurn.near_mistake(10, [9, 10, 11] as Array[int]), 9)
	assert_eq(BilgeTurn.near_mistake(10, [10, 11, 20] as Array[int]), 11)
	assert_eq(BilgeTurn.near_mistake(10, [10, 14, 20] as Array[int]), 14)
	assert_eq(BilgeTurn.near_mistake(10, [10, 7, 13] as Array[int]), 7, "eşitlikte küçük")

func test_bin_mistake_guards() -> void:
	assert_eq(BilgeTurn.bin_mistake([] as Array[int], 2), Vector2i(-1, -1))
	assert_eq(BilgeTurn.bin_mistake([0] as Array[int], 1), Vector2i(-1, -1))

func test_bin_mistake() -> void:
	assert_eq(BilgeTurn.bin_mistake([0, 1, 0] as Array[int], 2), Vector2i(2, 1))
	assert_eq(BilgeTurn.bin_mistake([0, 1, 2] as Array[int], 3), Vector2i(2, 0))
	assert_eq(BilgeTurn.bin_mistake([1, 1] as Array[int], 3), Vector2i(1, 2))

# --- gerçek içerik ---

func _collect(dir: String, out: PackedStringArray) -> void:
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".json") and f.begins_with("u"):
			out.append(dir.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		_collect(dir.path_join(d), out)

func _g2_u04_n08_rounds() -> Array:
	var u: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/g2/matematik/u04.json"))
	for n: Variant in (u["nodes"] as Array):
		if str((n as Dictionary)["id"]) == "g2.matematik.u04.n08":
			return (n as Dictionary)["rounds"] as Array
	return []

func test_real_content_selection() -> void:
	var files: PackedStringArray = PackedStringArray()
	_collect("res://content/g2", files)
	_collect("res://content/g3", files)
	assert_gt(files.size(), 0)
	var per_grade: Dictionary = {}
	for path: String in files:
		var u: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not (u is Dictionary):
			continue
		for n: Variant in ((u as Dictionary).get("nodes", []) as Array):
			var node: Dictionary = n as Dictionary
			var id: String = str(node.get("id", ""))
			var idx: int = BilgeTurn.bilge_index(id, node.get("rounds", []) as Array)
			if idx < 0:
				continue
			var parts: PackedStringArray = id.split(".")
			assert_does_not_have(["hayat_bilgisi", "turkce"], parts[1], id)
			assert_true(BilgeTurn.selected(id), id)
			var g: int = int(parts[0].substr(1))
			per_grade[g] = int(per_grade.get(g, 0)) + 1
	gut.p("seçilen durak: %s" % str(per_grade))
	assert_gte(int(per_grade.get(2, 0)), 1, "2. sınıfta seçilen durak")
	assert_gte(int(per_grade.get(3, 0)), 1, "3. sınıfta seçilen durak")
	assert_eq(per_grade.keys().size(), 2, "yalnızca 2. ve 3. sınıf")
	assert_eq(int(per_grade.get(2, 0)) + int(per_grade.get(3, 0)), 7, "tahmin kipi elenince 7 durak")
	assert_eq(BilgeTurn.bilge_index("g2.matematik.u04.n08", _g2_u04_n08_rounds()), -1)
