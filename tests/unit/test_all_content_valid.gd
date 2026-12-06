extends GutTest
## İçerik kapısı: res://content altındaki her ünite doğrulayıcıdan temiz geçmeli.

func _collect(dir: String, out: PackedStringArray) -> void:
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".json") and f.begins_with("u"):
			out.append(dir.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		_collect(dir.path_join(d), out)

func test_all_content_valid() -> void:
	assert_true(DirAccess.dir_exists_absolute("res://content"))
	var files: PackedStringArray = PackedStringArray()
	_collect("res://content", files)
	assert_gt(files.size(), 0, "en az bir ünite dosyası doğrulanmalı")
	var known: PackedStringArray = PackedStringArray(
		(JSON.parse_string(FileAccess.get_file_as_string("res://docs/curriculum/outcomes.json")) as Dictionary).keys())
	var voice_lines: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/voice_lines.tr.json"))
	var has_str: Callable = func(k: String) -> bool: return Strings.has(k)
	var has_vo: Callable = func(k: String) -> bool: return voice_lines.has(k)
	for path: String in files:
		var unit: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		assert_true(unit is Dictionary, path)
		var errs: Array[String] = ContentValidator.validate_unit(unit, known, has_str, has_vo)
		assert_eq(errs, [] as Array[String], path)

func test_real_landmarks_valid() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://content/landmarks.json"))
	assert_true(data is Dictionary, "content/landmarks.json okunamadı")
	var files: PackedStringArray = PackedStringArray()
	_collect("res://content", files)
	var units: Dictionary = {}
	for path: String in files:
		var u: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if u is Dictionary and (u as Dictionary).has("nodes"):
			units[str((u as Dictionary).get("id", ""))] = u
	var voice_lines: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/voice_lines.tr.json"))
	var has_vo: Callable = func(k: String) -> bool: return voice_lines.has(k)
	assert_eq(ContentValidator.validate_landmarks(data, units, has_vo), [] as Array[String])
	assert_eq((data["landmarks"] as Dictionary).size(), 39, "12 M2a + 27 M2b yapısı")
	for id: String in data["landmarks"]:
		assert_true(Strings.has("label.landmark." + id), "etiket eksik: " + id)
	for k: String in ["vo.yapi.insa", "vo.yapi.alan", "vo.yapi.dokun"]:
		assert_true(voice_lines.has(k), k)

## Ağaç Evi kataloğu: 30 süs, her süsün 1–3 geçerli oyuncak adımı ve Türkçe etiketi var.
func test_real_tree_house_catalog_valid() -> void:
	var items: PackedStringArray = TreeHouseRules.load_items()
	assert_eq(items.size(), 30)
	for k: String in items:
		var toy: Array = TreeHouseRules.item_toy(k)
		assert_between(toy.size(), 1, 3, k)
		for step: Variant in toy:
			assert_true(ToySteps.valid(str(step)), "%s: %s" % [k, str(step)])
		assert_true(Strings.has("label." + k), "etiket eksik: " + k)
