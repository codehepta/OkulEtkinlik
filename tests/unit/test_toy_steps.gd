extends GutTest
## Oyuncak adım sözlüğü: ayrıştırma, geçerlilik, döngü.

func test_kinds_list() -> void:
	assert_eq(ToySteps.KINDS.size(), 8)
	assert_true(ToySteps.KINDS.has("sound"))

func test_parse_plain_kind() -> void:
	var p: Dictionary = ToySteps.parse("glow")
	assert_eq(p["kind"], "glow")
	assert_eq(p["sfx"], "")

func test_parse_sound_has_sfx() -> void:
	var p: Dictionary = ToySteps.parse("sound:sfx.x")
	assert_eq(p["kind"], "sound")
	assert_eq(p["sfx"], "sfx.x")

func test_valid_cases() -> void:
	for k: String in ["glow", "dim", "wobble", "swing", "spin", "sparkle", "visitor", "sound:sfx.x"]:
		assert_true(ToySteps.valid(k), k)
	for bad: String in ["", "sound", "sound:", "fly", "Glow"]:
		assert_false(ToySteps.valid(bad), bad)

func test_parse_invalid_has_empty_kind() -> void:
	assert_eq(ToySteps.parse("fly")["kind"], "")

func test_next_index_cycles() -> void:
	assert_eq(ToySteps.next_index(0, 3), 1)
	assert_eq(ToySteps.next_index(2, 3), 0)
	assert_eq(ToySteps.next_index(0, 0), 0)
	assert_eq(ToySteps.next_index(5, 0), 0)
