class_name UnitRules
extends RefCounted
## Ünite bölümü kuralları: bir ünitenin düğümleri `landmarks.json` içindeki `until`
## düğümlerinde bölümlere ayrılır; her bölüm bitince bir yapı kurulur. Saf mantık.

## Oyuncak adımı geçerli mi? Tek kaynak: ToySteps.
static func is_valid_step(step: String) -> bool:
	return ToySteps.valid(step)

## Eşlenmiş ünitenin bölümleri: [{id, landmark, nodes}]; eşlenmemişse [].
static func segments(unit: Dictionary, data: Dictionary) -> Array[Dictionary]:
	var res: Array[Dictionary] = []
	var unit_id: String = str(unit.get("id", ""))
	var map: Variant = data.get("units", {})
	if not (map is Dictionary) or not (map as Dictionary).has(unit_id):
		return res
	var node_ids: PackedStringArray = PackedStringArray()
	for n: Variant in unit.get("nodes", []):
		if n is Dictionary:
			node_ids.append(str((n as Dictionary).get("id", "")))
	var start: int = 0
	var order: int = 0
	for entry_v: Variant in (map as Dictionary)[unit_id]:
		if not (entry_v is Dictionary):
			break
		var entry: Dictionary = entry_v
		var end: int = node_ids.find(str(entry.get("until", "")))
		if end < start:
			break
		order += 1
		res.append({
			"id": "%s#%d" % [unit_id, order],
			"landmark": str(entry.get("landmark", "")),
			"nodes": node_ids.slice(start, end + 1),
		})
		start = end + 1
	return res

## Derse ait bütün bölümler, ünite sırasıyla.
static func segments_for(units: Array[Dictionary], data: Dictionary) -> Array[Dictionary]:
	var res: Array[Dictionary] = []
	for u: Dictionary in units:
		res.append_array(segments(u, data))
	return res

## `done.call(node_id) -> bool` bölümün bütün düğümleri için true ise.
static func is_done(segment: Dictionary, done: Callable) -> bool:
	for id: String in segment.get("nodes", PackedStringArray()):
		if not bool(done.call(id)):
			return false
	return true

## İçinde tamamlanmamış düğüm olan ilk bölümün kimliği; hepsi bitmişse "".
static func current_segment(segs: Array[Dictionary], done: Callable) -> String:
	for s: Dictionary in segs:
		if not is_done(s, done):
			return str(s["id"])
	return ""

## Bitmiş ama `shown` içinde olmayan bölüm kimlikleri, sırayla.
static func pending_builds(segs: Array[Dictionary], done: Callable, shown: Array) -> PackedStringArray:
	var res: PackedStringArray = PackedStringArray()
	for s: Dictionary in segs:
		if is_done(s, done) and not shown.has(s["id"]):
			res.append(str(s["id"]))
	return res

## Bölüm kimliğinin (`g<N>.…#<n>`) sınıfı; tanınmazsa 1.
static func grade_of_segment(seg_id: String) -> int:
	var re: RegEx = RegEx.new()
	re.compile("^g(\\d+)\\.")
	var m: RegExMatch = re.search(seg_id)
	return int(m.get_string(1)) if m != null else 1

## `built` içindeki bölümlerden yapısı `landmark` olanların sınıfları (sıralı, tekrarsız).
## `seg_landmark`: bölüm kimliği -> yapı anahtarı.
static func landmark_levels(landmark: String, built: PackedStringArray, seg_landmark: Dictionary) -> Array[int]:
	var res: Array[int] = []
	for id: String in built:
		if str(seg_landmark.get(id, "")) == landmark:
			var g: int = grade_of_segment(id)
			if not res.has(g):
				res.append(g)
	res.sort()
	return res

## Bütün sınıfların bölüm kimliği -> yapı anahtarı eşlemesi (`landmarks.json` ünite listesinden;
## kimlik `segments` ile aynı biçimdedir: `<ünite>#<sıra>`).
static func segment_landmarks(data: Dictionary) -> Dictionary:
	var res: Dictionary = {}
	var map: Variant = data.get("units", {})
	if not (map is Dictionary):
		return res
	for unit_id: String in map:
		var entries: Variant = (map as Dictionary)[unit_id]
		if not (entries is Array):
			continue
		var order: int = 0
		for e: Variant in entries:
			if not (e is Dictionary):
				break
			order += 1
			res["%s#%d" % [unit_id, order]] = str((e as Dictionary).get("landmark", ""))
	return res

## İlk (en küçük) sınıf temeldir; kalan sınıflar ek parçadır.
static func addon_grades(levels: Array[int]) -> Array[int]:
	var res: Array[int] = []
	for i: int in range(1, levels.size()):
		res.append(levels[i])
	return res

## "base": bu yapının daha küçük sınıfta kurulmuş bölümü yok; "addon": var.
static func build_kind(seg_id: String, built: PackedStringArray, seg_landmark: Dictionary) -> String:
	var lm: String = str(seg_landmark.get(seg_id, ""))
	if lm.is_empty():
		return "base"
	var g: int = grade_of_segment(seg_id)
	for id: String in built:
		if id != seg_id and str(seg_landmark.get(id, "")) == lm and grade_of_segment(id) < g:
			return "addon"
	return "base"

## Katalog büyümesi: `known` içinde olmayan (yeni) bölümlerden bitmiş olanlar sessizce `shown`a
## eklenir; `known` güncel bütün kimliklere çıkar. `known` null = hiç bilinmiyor. Girdileri değiştirmez.
static func silent_seed(all_ids: PackedStringArray, known: Variant, shown: Array, done: Callable) -> Dictionary:
	var known_arr: Array = known if known is Array else []
	var new_shown: Array = shown.duplicate()
	var new_known: Array = []
	for id: String in all_ids:
		new_known.append(id)
		if not known_arr.has(id) and bool(done.call(id)) and not new_shown.has(id):
			new_shown.append(id)
	return {"shown": new_shown, "known": new_known}

## Ünitenin bütün düğümleri tamamlandı mı.
static func unit_done(unit: Dictionary, done: Callable) -> bool:
	for n: Variant in unit.get("nodes", []):
		if n is Dictionary and not bool(done.call(str((n as Dictionary).get("id", "")))):
			return false
	return true
