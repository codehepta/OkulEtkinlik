extends GutTest
## Yasak motivasyon desenleri: içerikte baskı dili, kodda seri/geri sayım tanımlayıcıları yok.

const VOICE_PATH: String = "res://content/voice_lines.tr.json"
const STRINGS_PATH: String = "res://content/strings.tr.json"
const CODE_DIRS: Array[String] = ["res://scripts", "res://scenes", "res://autoload"]
const PRESSURE_PHRASES: Array[String] = ["az kaldı", "bir durak daha", "bir tur daha"]
const TOMORROW_PREFIXES: Array[String] = ["vo.ovgu.", "vo.mola.", "vo.oturum."]

func _load_json(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	assert_true(parsed is Dictionary, path + " okunmalı")
	return parsed as Dictionary if parsed is Dictionary else {}

## Satırın söylenen metni ve (varsa) altyazısı birlikte taranır.
func _text_of(value: Variant) -> String:
	if value is Dictionary:
		var d: Dictionary = value as Dictionary
		return str(d.get("text", "")) + " " + str(d.get("subtitle", ""))
	return str(value)

## Godot'ta (?i) ASCII dışı harfleri katlamaz: önce küçük harfe çevrilir (İ -> i, Ö -> ö, Ü -> ü).
func _has_guilt_phrase(text: String) -> bool:
	var re: RegEx = RegEx.new()
	re.compile("özled|bekliyorum|üzüldüm")
	return re.search(text.to_lower()) != null

func test_guilt_check_catches_uppercase_turkish() -> void:
	for t: String in ["Özledim seni", "Üzüldüm", "Bekliyorum", "ÖZLEDİM", "ÜZÜLDÜM"]:
		assert_true(_has_guilt_phrase(t), t + " yakalanmalı")
	assert_false(_has_guilt_phrase("Hoş geldin!"))

func _seri_regex() -> RegEx:
	var re: RegEx = RegEx.new()
	re.compile("(?i)(?<![\\p{L}\\p{N}_])seri(?![\\p{L}\\p{N}_])")
	return re

func test_no_forbidden_phrases_in_content() -> void:
	var seri: RegEx = _seri_regex()
	for path: String in [VOICE_PATH, STRINGS_PATH]:
		var data: Dictionary = _load_json(path)
		for key: String in data:
			var text: String = _text_of(data[key]).to_lower()
			for phrase: String in PRESSURE_PHRASES:
				assert_false(text.contains(phrase), "%s: '%s' yasak ifade" % [key, phrase])
			assert_null(seri.search(text), "%s: 'seri' sözcüğü yasak" % key)

func test_no_tomorrow_in_praise_break_session_lines() -> void:
	var data: Dictionary = _load_json(VOICE_PATH)
	var checked: int = 0
	for key: String in data:
		for prefix: String in TOMORROW_PREFIXES:
			if key.begins_with(prefix):
				checked += 1
				assert_false(_text_of(data[key]).to_lower().contains("yarın"), "%s: 'yarın' yasak" % key)
	assert_gt(checked, 0, "kontrol edilecek satır bulunmalı")

func test_bilge_lines_have_no_guilt_phrases() -> void:
	var data: Dictionary = _load_json(VOICE_PATH)
	for key: String in data:
		var entry: Variant = data[key]
		if entry is Dictionary and str((entry as Dictionary).get("speaker", "")) == "BILGE":
			assert_false(_has_guilt_phrase(_text_of(entry)), "%s: suçluluk dili yasak" % key)

func _gd_files(dir_path: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for f: String in DirAccess.get_files_at(dir_path):
		if f.ends_with(".gd"):
			out.append(dir_path.path_join(f))
	for d: String in DirAccess.get_directories_at(dir_path):
		out.append_array(_gd_files(dir_path.path_join(d)))
	return out

func test_no_streak_or_countdown_in_code() -> void:
	var re: RegEx = RegEx.new()
	re.compile("(?i)[A-Za-z0-9_]*(streak|countdown)[A-Za-z0-9_]*")
	var scanned: int = 0
	for dir_path: String in CODE_DIRS:
		for file: String in _gd_files(dir_path):
			scanned += 1
			var m: RegExMatch = re.search(FileAccess.get_file_as_string(file))
			assert_null(m, "%s: yasak tanımlayıcı %s" % [file, m.get_string() if m != null else ""])
	assert_gt(scanned, 10, "kod dosyaları taranmalı")

func test_bilge_voice_lines_have_no_tomorrow_or_pressure() -> void:
	var data: Dictionary = _load_json(VOICE_PATH)
	var checked: int = 0
	for key: String in data:
		if key.begins_with("vo.bilge."):
			checked += 1
			var text: String = _text_of(data[key]).to_lower()
			assert_false(_has_guilt_phrase(text), "%s: suçluluk dili yasak" % key)
			assert_false(text.contains("yarın"), "%s: 'yarın' yasak" % key)
			for phrase: String in PRESSURE_PHRASES:
				assert_false(text.contains(phrase), "%s: '%s' yasak" % [key, phrase])
	assert_gt(checked, 9, "vo.bilge.* satırları bulunmalı (deneme 6 + istek 4)")

func test_bilge_trial_and_wish_lines_all_in_voice_json() -> void:
	var data: Dictionary = _load_json(VOICE_PATH)
	var trial: int = 0
	var wish: int = 0
	for key: String in data:
		if key.begins_with("vo.bilge.deneme."):
			trial += 1
		elif key.begins_with("vo.bilge.istek."):
			wish += 1
	assert_eq(trial, 6, "vo.bilge.deneme.* 6 satır")
	assert_eq(wish, 4, "vo.bilge.istek.* 4 satır")

## Bilge'nin isteği yalnızca var olan ya da kurulmuş şeyi anar; gelecekteki yapı göstermez.
func test_bilge_wish_code_never_points_to_future_structures() -> void:
	var src: String = FileAccess.get_file_as_string("res://scripts/core/bilge_wish.gd")
	assert_ne(src, "", "bilge_wish.gd okunmalı")
	var code_only: String = ""
	for line: String in src.split("\n"):
		if not line.strip_edges().begins_with("##") and not line.strip_edges().begins_with("#"):
			code_only += line + "\n"
	for word: String in ["gelecek", "yakında", "yapılacak", "next_structure", "upcoming", "locked_structure", "unbuilt"]:
		assert_false(code_only.to_lower().contains(word), "bilge_wish.gd: '%s' yasak" % word)

func test_bilge_wish_voice_lines_do_not_name_future_things() -> void:
	var data: Dictionary = _load_json(VOICE_PATH)
	for key: String in data:
		if key.begins_with("vo.bilge.istek."):
			var text: String = _text_of(data[key]).to_lower()
			for word: String in ["gelecek", "yakında", "yapılacak", "sonra", "yarın"]:
				assert_false(text.contains(word), "%s: '%s' yasak" % [key, word])

func test_new_bilge_strings_exist_and_have_no_pressure() -> void:
	var data: Dictionary = _load_json(STRINGS_PATH)
	for key: String in ["parent.bilge_turns", "parent.bilge_turns_desc"]:
		assert_true(data.has(key), key + " strings.tr.json'da olmalı")
		assert_false(_has_guilt_phrase(str(data.get(key, ""))), key)
