class_name UnitRules
extends RefCounted
## Ünite bölümü kuralları: bir ünitenin düğümleri `landmarks.json` içindeki `until`
## düğümlerinde bölümlere ayrılır; her bölüm bitince bir yapı kurulur. Saf mantık.

## Oyuncak adım türleri (`sound:<sfx anahtarı>` ayrıca geçerlidir).
const STEP_KINDS: PackedStringArray = ["glow", "dim", "wobble", "swing", "spin", "sparkle", "visitor"]
const SOUND_PREFIX: String = "sound:"

static func is_valid_step(step: String) -> bool:
	if STEP_KINDS.has(step):
		return true
	return step.begins_with(SOUND_PREFIX) and step.length() > SOUND_PREFIX.length()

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

## Ünitenin bütün düğümleri tamamlandı mı.
static func unit_done(unit: Dictionary, done: Callable) -> bool:
	for n: Variant in unit.get("nodes", []):
		if n is Dictionary and not bool(done.call(str((n as Dictionary).get("id", "")))):
			return false
	return true
