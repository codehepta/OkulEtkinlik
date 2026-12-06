class_name BilgeTurn
## Bilge'nin deneme turu: saf kurallar. Rastgelelik yok; seçim düğüm kimliğinin özetine bağlıdır.
## Şablonun kip ayrıntısı (ör. tahmin kipi) burada değil, şablonun supports_bilge()'unda elenir.

## UTF-8 baytları üzerinde 32 bit FNV-1a.
static func fnv1a(s: String) -> int:
	var h: int = 0x811c9dc5
	for b: int in s.to_utf8_buffer():
		h = ((h ^ b) * 0x01000193) & 0xffffffff
	return h

## Bu durakta Bilge'nin deneme turu seçilmiş mi?
static func selected(node_id: String) -> bool:
	return fnv1a(node_id) % MotivationConfig.BILGE_SELECT_MOD == 0

## Şablon, ders ve parametreler Bilge'ye uygun mu? Tahmin kipi turları (count_choose + estimates,
## balance + ask == "estimate") uygun değildir.
static func template_ok(template_id: String, subject: String, params: Dictionary) -> bool:
	if subject == "matematik":
		if not MotivationConfig.BILGE_TEMPLATES.has(template_id):
			return false
		# Tahmin kipi oynanamaz: Bilge'nin tek bir doğru cevabı yok.
		if template_id == "count_choose":
			var est: Variant = params.get("estimates", null)
			return not (est is Array and not (est as Array).is_empty())
		if template_id == "balance":
			return str(params.get("ask", "")) != "estimate"
		return true
	if subject == "fen" and template_id == "sort_bins":
		var bins: Variant = params.get("bins", null)
		if not (bins is Array) or (bins as Array).is_empty():
			return false
		for b: Variant in (bins as Array):
			if not (b is Dictionary):
				return false
			# İçerikte değer kutunun `label` alanında durur; düz biçim de kabul edilir.
			var d: Dictionary = b as Dictionary
			var label: Variant = d.get("label", d)
			var v: String = str((label as Dictionary).get("value", "")) if label is Dictionary else ""
			if not MotivationConfig.BILGE_MATTER_BINS.has(v):
				return false
		return true
	return false

## Bilge turunun özgün tur sırası (son uygun tur) ya da -1.
static func bilge_index(node_id: String, rounds: Array) -> int:
	var parts: PackedStringArray = node_id.split(".")
	if parts.size() < 2 or not parts[0].begins_with("g") or not parts[0].substr(1).is_valid_int():
		return -1
	if not MotivationConfig.BILGE_GRADES.has(int(parts[0].substr(1))):
		return -1
	var subject: String = parts[1]
	if not MotivationConfig.BILGE_SUBJECTS.has(subject):
		return -1
	if rounds.size() < MotivationConfig.BILGE_MIN_ROUNDS or not selected(node_id):
		return -1
	for i: int in range(rounds.size() - 1, MotivationConfig.BILGE_MIN_INDEX - 1, -1):
		var r: Variant = rounds[i]
		if not (r is Dictionary):
			continue
		var rd: Dictionary = r as Dictionary
		var params: Variant = rd.get("params", {})
		if template_ok(str(rd.get("template", "")), subject, params as Dictionary if params is Dictionary else {}):
			return i
	return -1

## Çocuk bu durakta rahat gidiyor mu? prev: bu turdan önceki sonuçlar.
static func round_ready(prev: Array[RoundResult], records: Array[Dictionary]) -> bool:
	if prev.size() < 2 or records.is_empty():
		return false
	for r: RoundResult in prev:
		if r.helped or r.wrong >= 2:
			return false
	if prev[prev.size() - 1].wrong != 0 or prev[prev.size() - 2].wrong != 0:
		return false
	for rec: Dictionary in records:
		var n: int = int(rec.get("n", 0))
		if n < MotivationConfig.BILGE_MASTERY_N:
			return false
		if Mastery.estimate(float(rec.get("mastery", 0.0)), n) < MotivationConfig.BILGE_MASTERY_AT:
			return false
	return true

## Günlük sınırın altında mıyız? rec: {day, count}.
static func under_daily_cap(rec: Dictionary, day: int) -> bool:
	if int(rec.get("day", -1)) != day:
		return true
	return int(rec.get("count", 0)) < MotivationConfig.BILGE_DAILY_MAX

## Bir deneme turu yapıldığını işler; yeni kayıt döner, girdiyi değiştirmez.
static func noted(rec: Dictionary, day: int) -> Dictionary:
	if int(rec.get("day", -1)) == day:
		return {"day": day, "count": int(rec.get("count", 0)) + 1}
	return {"day": day, "count": 1}

## Verilen değerlerden doğruya en yakın yanlış seçenek (eşitlikte küçük olan); yoksa answer + 1.
static func _closest_wrong(answer: int, choices: Array[int]) -> int:
	var best: int = answer + 1
	var best_d: int = -1
	for c: int in choices:
		if c == answer:
			continue
		var d: int = absi(c - answer)
		if best_d < 0 or d < best_d or (d == best_d and c < best):
			best = c
			best_d = d
	return best

## answer-1, answer+1, sonra en yakın yanlış seçenek.
## Önkoşul: choices en az bir yanlış seçenek içermeli; yoksa sonuç choices dışında kalabilir.
static func near_mistake(answer: int, choices: Array[int]) -> int:
	if choices.has(answer - 1):
		return answer - 1
	if choices.has(answer + 1):
		return answer + 1
	return _closest_wrong(answer, choices)

## Sayarken bir eksik/fazla say; yoksa en yakın yanlış seçenek.
## Önkoşul: choices en az bir yanlış seçenek içermeli; yoksa sonuç choices dışında kalabilir.
static func count_mistake(count: int, choices: Array[int]) -> int:
	return near_mistake(count, choices)

## Tipik işlem hatası: eldeyi unutmak, onluk bozmayı unutmak, bir grup eksik çarpmak.
static func arith_mistake(a: int, op: String, b: int, answer: int, choices: Array[int]) -> int:
	var cand: int = answer
	match op:
		"+":
			# Her basamakta eldeyi unutmak: basamak basamak toplam, mod 10.
			cand = _column_wise(a, b, true)
		"-":
			# Her basamakta küçük rakamı büyükten çıkarmak (onluk bozmayı unutmak).
			cand = _column_wise(a, b, false)
		"×":
			cand = (b - 1) * a
	if cand != answer and choices.has(cand):
		return cand
	return near_mistake(answer, choices)

## Basamak basamak işlem: toplamada eldesiz (mod 10), çıkarmada küçük rakamı büyükten çıkarma.
static func _column_wise(a: int, b: int, add: bool) -> int:
	var result: int = 0
	var place: int = 1
	var x: int = a
	var y: int = b
	while x > 0 or y > 0:
		var dx: int = x % 10
		var dy: int = y % 10
		var d: int = (dx + dy) % 10 if add else absi(dx - dy)
		result += d * place
		place *= 10
		x = floori(x / 10.0)
		y = floori(y / 10.0)
	return result

## Karşılaştırma işaretini ters (ya da eşitte ">") söyler.
static func relation_mistake(correct: String) -> String:
	if correct == "<":
		return ">"
	if correct == ">":
		return "<"
	return ">"

## Tepsideki son öğeyi bir sonraki kutuya koyar: x = öğe sırası, y = yanlış kutu.
## targets boşsa ya da bin_count < 2 ise Vector2i(-1, -1).
static func bin_mistake(targets: Array[int], bin_count: int) -> Vector2i:
	if targets.is_empty() or bin_count < 2:
		return Vector2i(-1, -1)
	var last: int = targets.size() - 1
	return Vector2i(last, (targets[last] + 1) % bin_count)
