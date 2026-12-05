class_name DaySummary
extends RefCounted
## Oturum sonu anlatım satırlarının sırası (R7). Saf mantık; sahne bilmez.

## dinlenme, (saved ise) saklandi, en çok bir "ogrendin.<ders>" (ilk ders), yoksa genel, en sonda anlat.
static func lines(subjects_today: PackedStringArray, saved_partial: bool) -> PackedStringArray:
	var res: PackedStringArray = PackedStringArray(["vo.oturum.dinlenme"])
	if saved_partial:
		res.append("vo.oturum.saklandi")
	if subjects_today.is_empty():
		res.append("vo.oturum.genel")
	else:
		res.append("vo.oturum.ogrendin." + subjects_today[0])
	res.append("vo.oturum.anlat")
	return res
