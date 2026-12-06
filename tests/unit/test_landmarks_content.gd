extends GutTest
## Gerçek içerik: content/landmarks.json bütün 69 üniteyi kapsar (M2b Görev 1).
## Tema paylaşımı, S13 bölüm sınırı, saygılı Atatürk yapıları ve M2a eşlemesinin korunması.

const UNIT_COUNT: int = 69
const LONG_UNIT: int = 8

## M2a'da onaylanan 12 yapının tanımı; değişmemeli.
const M2A_LANDMARKS: Dictionary = {
	"okul_cani": {"image": "landmark.okul_cani", "voice": "vo.yapi.okul_cani", "toy": ["swing", "sound:sfx.toy_bell", "visitor"], "respectful": false, "spin": ""},
	"cop_kutusu": {"image": "landmark.cop_kutusu", "voice": "vo.yapi.cop_kutusu", "toy": ["wobble", "visitor"], "respectful": false, "spin": ""},
	"bayrak_diregi": {"image": "landmark.bayrak_diregi", "voice": "vo.yapi.bayrak_diregi", "toy": [], "respectful": true, "spin": ""},
	"posta_kutusu": {"image": "landmark.posta_kutusu", "voice": "vo.yapi.posta_kutusu", "toy": ["glow", "visitor", "dim"], "respectful": false, "spin": ""},
	"kus_evi": {"image": "landmark.kus_evi", "voice": "vo.yapi.kus_evi", "toy": ["visitor", "sound:sfx.toy_bird", "sparkle"], "respectful": false, "spin": ""},
	"fidan": {"image": "landmark.fidan", "voice": "vo.yapi.fidan", "toy": ["sparkle", "wobble"], "respectful": false, "spin": ""},
	"kitaplik": {"image": "landmark.kitaplik", "voice": "vo.yapi.kitaplik", "toy": ["glow", "dim"], "respectful": false, "spin": ""},
	"okuma_banki": {"image": "landmark.okuma_banki", "voice": "vo.yapi.okuma_banki", "toy": ["visitor", "sparkle"], "respectful": false, "spin": ""},
	"sahne": {"image": "landmark.sahne", "voice": "vo.yapi.sahne", "toy": ["glow", "sound:sfx.toy_drum", "dim"], "respectful": false, "spin": ""},
	"ruzgargulu": {"image": "landmark.ruzgargulu", "voice": "vo.yapi.ruzgargulu", "toy": ["spin", "spin"], "respectful": false, "spin": "landmark.ruzgargulu.parca"},
	"cesme": {"image": "landmark.cesme", "voice": "vo.yapi.cesme", "toy": ["sparkle", "sound:sfx.toy_water", "visitor"], "respectful": false, "spin": ""},
	"trafik_isigi": {"image": "landmark.trafik_isigi", "voice": "vo.yapi.trafik_isigi", "toy": ["glow", "dim", "visitor"], "respectful": false, "spin": ""},
}

## M2a'daki 1. sınıf Türkçe eşlemesi; aynen kalmalı.
const M2A_UNITS: Dictionary = {
	"g1.turkce.u01": [{"until": "g1.turkce.u01.n03", "landmark": "okul_cani"}],
	"g1.turkce.u02": [{"until": "g1.turkce.u02.n07", "landmark": "cop_kutusu"}],
	"g1.turkce.u03": [{"until": "g1.turkce.u03.n03", "landmark": "bayrak_diregi"}, {"until": "g1.turkce.u03.n09", "landmark": "posta_kutusu"}],
	"g1.turkce.u04": [{"until": "g1.turkce.u04.n04", "landmark": "kus_evi"}, {"until": "g1.turkce.u04.n11", "landmark": "fidan"}],
	"g1.turkce.u05": [{"until": "g1.turkce.u05.n06", "landmark": "kitaplik"}, {"until": "g1.turkce.u05.n13", "landmark": "okuma_banki"}],
	"g1.turkce.u06": [{"until": "g1.turkce.u06.n05", "landmark": "sahne"}],
	"g1.turkce.u07": [{"until": "g1.turkce.u07.n06", "landmark": "ruzgargulu"}],
	"g1.turkce.u08": [{"until": "g1.turkce.u08.n06", "landmark": "cesme"}],
	"g1.turkce.u09": [{"until": "g1.turkce.u09.n05", "landmark": "trafik_isigi"}],
}

var _data: Dictionary = {}
var _units: Dictionary = {}
var _voice: Dictionary = {}
var _strings: Dictionary = {}

func before_all() -> void:
	_data = JSON.parse_string(FileAccess.get_file_as_string("res://content/landmarks.json"))
	_voice = JSON.parse_string(FileAccess.get_file_as_string("res://content/voice_lines.tr.json"))
	_strings = JSON.parse_string(FileAccess.get_file_as_string("res://content/strings.tr.json"))
	var files: PackedStringArray = PackedStringArray()
	_collect("res://content", files)
	for path: String in files:
		var u: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if u is Dictionary and (u as Dictionary).has("nodes"):
			_units[str((u as Dictionary)["id"])] = u

func _collect(dir: String, out: PackedStringArray) -> void:
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".json") and f.begins_with("u"):
			out.append(dir.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		_collect(dir.path_join(d), out)

func _defs() -> Dictionary:
	return _data["landmarks"]

func _map() -> Dictionary:
	return _data["units"]

func _node_ids(unit_id: String) -> PackedStringArray:
	var ids: PackedStringArray = PackedStringArray()
	for n: Variant in (_units[unit_id] as Dictionary)["nodes"]:
		ids.append(str((n as Dictionary)["id"]))
	return ids

## "g2.matematik.u03" → "g2.matematik"
func _grade_subject(unit_id: String) -> String:
	var parts: PackedStringArray = unit_id.split(".")
	return parts[0] + "." + parts[1]

func _subject(unit_id: String) -> String:
	return unit_id.split(".")[1]

## (a) İçerikteki 69 ünitenin hepsi eşlenmiş.
func test_every_unit_mapped() -> void:
	assert_eq(_units.size(), UNIT_COUNT, "içerikteki ünite sayısı")
	for unit_id: String in _units:
		assert_true(_map().has(unit_id), "eşlenmemiş ünite: " + unit_id)
	assert_eq(_map().size(), UNIT_COUNT)

## (b) Bölüm sınırları ünitenin düğümleri, sıralı; son bölüm son düğümde biter.
func test_segments_cover_unit() -> void:
	for unit_id: String in _map():
		if not _units.has(unit_id):
			fail_test("bilinmeyen ünite: " + unit_id)
			continue
		var ids: PackedStringArray = _node_ids(unit_id)
		var prev: int = -1
		for e: Variant in _map()[unit_id]:
			var pos: int = ids.find(str((e as Dictionary)["until"]))
			assert_gt(pos, prev, "%s: until sırası/varlığı" % unit_id)
			prev = pos
		assert_eq(prev, ids.size() - 1, "%s: bölümler bütün düğümleri kapsamalı" % unit_id)

## (c) 8+ duraklı ünitelerde tam 2 bölüm, diğerlerinde 1; M2a eşlemesi aynen.
func test_segment_count_by_length() -> void:
	for unit_id: String in _map():
		if not _units.has(unit_id):
			continue
		var want: int = 2 if _node_ids(unit_id).size() >= LONG_UNIT else 1
		assert_eq((_map()[unit_id] as Array).size(), want, unit_id)
	for unit_id: String in M2A_UNITS:
		assert_eq(_map().get(unit_id), M2A_UNITS[unit_id], "M2a eşlemesi değişti: " + unit_id)

## (d) Aynı sınıf ve derste bir yapı anahtarı yalnızca bir kez kullanılır.
func test_no_repeat_within_grade_subject() -> void:
	var seen: Dictionary = {}
	for unit_id: String in _map():
		var gs: String = _grade_subject(unit_id)
		for e: Variant in _map()[unit_id]:
			var k: String = gs + "/" + str((e as Dictionary)["landmark"])
			assert_false(seen.has(k), "tekrar: %s (%s ve %s)" % [k, seen.get(k, ""), unit_id])
			seen[k] = unit_id

## (e) Bir yapı anahtarı yalnızca tek derste kullanılır; her tanımlı yapı kullanılır.
func test_landmark_belongs_to_one_subject() -> void:
	var subject_of: Dictionary = {}
	for unit_id: String in _map():
		for e: Variant in _map()[unit_id]:
			var lm: String = str((e as Dictionary)["landmark"])
			var s: String = _subject(unit_id)
			assert_eq(str(subject_of.get(lm, s)), s, "%s iki derste: %s / %s" % [lm, subject_of.get(lm, ""), s])
			subject_of[lm] = s
	for lm: String in _defs():
		assert_true(subject_of.has(lm), "kullanılmayan yapı: " + lm)

## (f) Her yapının görsel/ses anahtarı kurala uyar; BILGE satırı var, soru değil, "kelime" yok.
func test_landmark_voice_lines() -> void:
	for lm: String in _defs():
		var d: Dictionary = _defs()[lm]
		assert_eq(str(d["image"]), "landmark." + lm)
		assert_eq(str(d["voice"]), "vo.yapi." + lm)
		var key: String = "vo.yapi." + lm
		assert_true(_voice.has(key), "satır eksik: " + key)
		if not _voice.has(key):
			continue
		var line: Dictionary = _voice[key]
		var text: String = str(line["text"])
		assert_eq(str(line["speaker"]), "BILGE", key)
		assert_false(text.contains("?"), "soru olmamalı: " + key)
		assert_false(text.to_lower().contains("kelime"), "'sözcük' kullanılmalı: " + key)
		assert_true(_strings.has("label.landmark." + lm), "etiket eksik: " + lm)

## (g) Atatürk ünitelerinin (ilk bölüm) yapısı saygılıdır.
func test_ataturk_units_respectful() -> void:
	var checked: int = 0
	for unit_id: String in _units:
		var title: String = str(_strings.get("unit." + unit_id, ""))
		if not title.contains("Atatürk"):
			continue
		checked += 1
		var first: Dictionary = (_map()[unit_id] as Array)[0]
		var d: Dictionary = _defs()[str(first["landmark"])]
		assert_true(bool(d["respectful"]), unit_id)
		assert_eq((d["toy"] as Array).size(), 0, unit_id)
	assert_eq(checked, 3, "Atatürk temalı ünite sayısı (1., 2., 3. sınıf Türkçe)")

## (h) Doğrulayıcı hatasız.
func test_validator_clean() -> void:
	var has_vo: Callable = func(k: String) -> bool: return _voice.has(k)
	assert_eq(ContentValidator.validate_landmarks(_data, _units, has_vo), [] as Array[String])

## (i) İlk 12 yapının tanımı değişmemiş.
func test_m2a_landmarks_unchanged() -> void:
	for lm: String in M2A_LANDMARKS:
		assert_eq(_defs().get(lm), M2A_LANDMARKS[lm], "M2a yapısı değişti: " + lm)

## Yeni yapılar: 2–3 oyuncak adımı, en az biri ziyaretçi ya da ses; saygılı değilse oyuncak.
func test_new_landmark_toys() -> void:
	for lm: String in _defs():
		if M2A_LANDMARKS.has(lm):
			continue
		var d: Dictionary = _defs()[lm]
		var toy: Array = d["toy"]
		assert_false(bool(d["respectful"]), "yeni saygılı yapı beklenmiyor: " + lm)
		assert_between(toy.size(), 2, 3, lm)
		var lively: bool = false
		for step: Variant in toy:
			assert_true(ToySteps.valid(str(step)), "%s: %s" % [lm, str(step)])
			var p: Dictionary = ToySteps.parse(str(step))
			if str(p["kind"]) == "visitor" or (str(p["kind"]) == "sound" and str(p["sfx"]).begins_with("sfx.toy_")):
				lively = true
		assert_true(lively, "ziyaretçi ya da sfx.toy_* sesi yok: " + lm)
		if not toy.has("spin"):
			assert_eq(str(d["spin"]), "", lm)

## S13: uzun Matematik ünitelerinde ilk bölümün son düğümü. Sınır içerikteki konu sınırıdır
## (spec); öğretmen gözden geçirmesinden geçen tablo. Gerekçeler docs/curriculum/landmark-themes.md.
const S13_BOUNDARIES: Dictionary = {
	"g1.matematik.u02": "g1.matematik.u02.n06",
	"g2.matematik.u01": "g2.matematik.u01.n03",
	"g2.matematik.u02": "g2.matematik.u02.n05",
	"g2.matematik.u03": "g2.matematik.u03.n05",
	"g2.matematik.u04": "g2.matematik.u04.n04",
	"g3.matematik.u01": "g3.matematik.u01.n04",
	"g3.matematik.u02": "g3.matematik.u02.n03",
	"g3.matematik.u03": "g3.matematik.u03.n04",
}

## S13: iki bölümlü Matematik üniteleri tam olarak tablodakilerdir, sınır tablodaki düğümdür
## ve sınırın iki yanındaki düğümlerin ortak çıktı kodu yoktur (çıktı kodu değişimi).
func test_math_boundary_reviewed_and_at_outcome_change() -> void:
	var two: PackedStringArray = PackedStringArray()
	for unit_id: String in _map():
		if _subject(unit_id) == "matematik" and (_map()[unit_id] as Array).size() == 2:
			two.append(unit_id)
	two.sort()
	var want: PackedStringArray = PackedStringArray(S13_BOUNDARIES.keys())
	want.sort()
	assert_eq(two, want, "S13 Matematik üniteleri")
	for unit_id: String in S13_BOUNDARIES:
		if not _map().has(unit_id):
			continue
		var until: String = str(((_map()[unit_id] as Array)[0] as Dictionary)["until"])
		assert_eq(until, str(S13_BOUNDARIES[unit_id]), unit_id)
		var nodes: Array = (_units[unit_id] as Dictionary)["nodes"]
		var k: int = _node_ids(unit_id).find(until)
		assert_true(k >= 0 and k + 1 < nodes.size(), "%s: sınır son düğüm olamaz" % unit_id)
		if k >= 0 and k + 1 < nodes.size():
			assert_true(_disjoint(nodes[k], nodes[k + 1]), "%s: sınır çıktı kodu değişiminde olmalı" % unit_id)

func _disjoint(a: Dictionary, b: Dictionary) -> bool:
	for c: Variant in a.get("outcomes", []):
		if (b.get("outcomes", []) as Array).has(c):
			return false
	return true
