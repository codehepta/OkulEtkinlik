class_name DaySummary
extends RefCounted
## Oturum sonu anlatım satırlarının sırası (R7). Saf mantık; sahne bilmez.

const DINLENME: String = "vo.oturum.dinlenme"
const SAKLANDI: String = "vo.oturum.saklandi"

## dinlenme, (saved ise) saklandi, en çok bir "ogrendin.<ders>" (ilk ders), yoksa genel, en sonda anlat.
## soft: yumuşak kapanış; çocuk "Bugünlük burada duralım"ı yeni duydu, dinlenme satırı atlanır.
## already_said: özet bugün bu profile söylendi (günde en çok 1); yalnızca dinlenme satırı ve
## (saved ise) saklandi: süre durak ortasında dolduysa çocuk bunu yine duyar (R6).
static func lines(subjects_today: PackedStringArray, saved_partial: bool, soft: bool = false,
		already_said: bool = false) -> PackedStringArray:
	if already_said:
		var short: PackedStringArray = PackedStringArray([DINLENME])
		if saved_partial:
			short.append(SAKLANDI)
		return short
	var res: PackedStringArray = PackedStringArray()
	if not soft:
		res.append(DINLENME)
	if saved_partial:
		res.append(SAKLANDI)
	if subjects_today.is_empty():
		res.append("vo.oturum.genel")
	else:
		res.append("vo.oturum.ogrendin." + subjects_today[0])
	res.append("vo.oturum.anlat")
	return res
