extends GutTest
# Övgü seçici (PraisePicker) için testler.

var rng: RandomNumberGenerator

func before_each() -> void:
	rng = RandomNumberGenerator.new()
	rng.seed = 12345

func test_listen_find_turkce_is_ses() -> void:
	assert_eq(PraisePicker.praise_key("listen_find", "", "turkce"), "ses")

func test_listen_find_matematik_is_genel() -> void:
	assert_eq(PraisePicker.praise_key("listen_find", "", "matematik"), "genel")

func test_clock_money_modes() -> void:
	assert_eq(PraisePicker.praise_key("clock_money", "clock", "matematik"), "saat")
	assert_eq(PraisePicker.praise_key("clock_money", "money", "matematik"), "para")

func test_named_templates_use_own_name() -> void:
	for t: String in ["trace", "syllable_build", "count_choose", "sort_bins", "drag_match", "sequence", "pattern", "balance", "fraction_pizza", "grid", "chart_build", "balloon_pop", "story"]:
		assert_eq(PraisePicker.praise_key(t, "", "matematik"), t)

func test_unknown_template_is_genel() -> void:
	assert_eq(PraisePicker.praise_key("bilinmeyen", "", "fen"), "genel")

func test_helped_says_birlikte() -> void:
	assert_eq(PraisePicker.pick("trace", 0, true, 2, "", rng), "vo.ovgu.birlikte")

func test_retry_success_is_process_praise() -> void:
	assert_true(PraisePicker.pick("trace", 1, false, 0, "", rng).begins_with("vo.ovgu.surec."))

func test_first_try_uses_key() -> void:
	assert_true(PraisePicker.pick("trace", 0, false, 0, "", rng).begins_with("vo.ovgu.trace."))

func test_no_immediate_repeat() -> void:
	var last: String = "vo.ovgu.trace.2"
	for i: int in 50:
		assert_ne(PraisePicker.pick("trace", 0, false, 0, last, rng), last)

func test_no_immediate_repeat_genel() -> void:
	var last: String = "vo.genel.aferin_3"
	for i: int in 50:
		assert_ne(PraisePicker.pick("genel", 0, false, 0, last, rng), last)

func test_every_third_round_is_silent() -> void:
	assert_eq(PraisePicker.pick("trace", 0, false, 2, "", rng), "")
	assert_eq(PraisePicker.pick("trace", 0, false, 5, "", rng), "")
	assert_eq(PraisePicker.pick("trace", 0, true, 2, "", rng), "vo.ovgu.birlikte")

func test_genel_falls_back_to_aferin() -> void:
	assert_true(PraisePicker.pick("genel", 0, false, 0, "", rng).begins_with("vo.genel.aferin_"))
