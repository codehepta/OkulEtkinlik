extends GutTest
## Ağaç evi eşikleri ve katalog (scripts/core/tree_house_rules.gd).

func test_thresholds_follow_spec() -> void:
	var got: Array[int] = []
	for i: int in 6:
		got.append(TreeHouseRules.threshold(i))
	assert_eq(got, [5, 15, 30, 50, 70, 90])

func test_unlocked_count() -> void:
	assert_eq(TreeHouseRules.unlocked_count(0, 12), 0)
	assert_eq(TreeHouseRules.unlocked_count(4, 12), 0)
	assert_eq(TreeHouseRules.unlocked_count(5, 12), 1)
	assert_eq(TreeHouseRules.unlocked_count(29, 12), 2)
	assert_eq(TreeHouseRules.unlocked_count(50, 12), 4)
	assert_eq(TreeHouseRules.unlocked_count(10000, 3), 3, "katalog boyutuyla sınırlı")

func test_catalog_items_are_unique_decor_keys() -> void:
	var items: PackedStringArray = TreeHouseRules.load_items()
	assert_gt(items.size(), 0)
	var seen: Dictionary = {}
	for k: String in items:
		assert_true(k.begins_with("decor."), k)
		assert_ne(AssetPaths.image_path(k), "", k)
		assert_false(seen.has(k), "yinelenen: " + k)
		seen[k] = true

func test_clamp_pos() -> void:
	assert_eq(TreeHouseRules.clamp_pos(Vector2(-1, 2)), Vector2(0, 1))

func test_legacy_catalog_size() -> void:
	assert_eq(TreeHouseRules.LEGACY_CATALOG, 12)

func test_real_catalog_has_30_decor_with_valid_toys() -> void:
	var items: PackedStringArray = TreeHouseRules.load_items()
	assert_eq(items.size(), 30)
	assert_eq(items[0], "decor.mantar_lamba")
	assert_eq(items[11], "decor.yildiz_fener")
	assert_eq(items[12], "decor.ucurtma")
	assert_eq(items[29], "decor.gemi_maketi")
	for k: String in items:
		var toy: Array = TreeHouseRules.item_toy(k)
		assert_between(toy.size(), 1, 3, k)
		for step: Variant in toy:
			assert_true(ToySteps.valid(str(step)), "%s: %s" % [k, str(step)])
		assert_true(Strings.has("label." + k), "etiket eksik: " + k)
	assert_eq(TreeHouseRules.item_toy("decor.mantar_lamba"), ["glow", "dim"])
	assert_eq(TreeHouseRules.item_toy("decor.ksilofon"), ["sound:sfx.toy_xylophone", "wobble"])

func test_new_format_reads_keys_and_toys() -> void:
	var path: String = "res://tests/fixtures/tree_house.json"
	assert_eq(TreeHouseRules.load_items(path), PackedStringArray(["decor.test_a", "decor.test_b", "decor.test_c"]))
	assert_eq(TreeHouseRules.item_toy("decor.test_a", path), ["glow", "dim"])
	assert_eq(TreeHouseRules.item_toy("decor.yok", path), [])

func test_legacy_flat_format_still_readable() -> void:
	var path: String = "res://tests/fixtures/tree_house_legacy.json"
	assert_eq(TreeHouseRules.load_items(path), PackedStringArray(["decor.test_a", "decor.test_b", "decor.test_c"]))
	assert_eq(TreeHouseRules.item_toy("decor.test_a", path), [])
