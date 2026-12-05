class_name NarrationPolicy
## Tekrar duyulan genel satırların kısalması (R2). Saf mantık, sahnesiz.
## Kayıt biçimi (profil "heard"): satır kimliği -> {"n": dinleme sayısı, "day": son gün}.

## Satır kısaltılabilir listedeyse ve yakın zamanda yeterince duyulmuşsa "<id>.kisa", yoksa id.
static func choose(id: String, entry: Dictionary, today: int) -> String:
	if not MotivationConfig.SHORTENABLE.has(id):
		return id
	if int(entry.get("n", 0)) < MotivationConfig.SHORTEN_AFTER_PLAYS:
		return id
	if today - int(entry.get("day", today)) >= MotivationConfig.SHORTEN_RESET_DAYS:
		return id
	return id + ".kisa"

## Bir dinlemeyi işleyip yeni kaydı döner. Uzun aradan sonra sayaç 1'den başlar.
static func record(entry: Dictionary, today: int) -> Dictionary:
	var n: int = int(entry.get("n", 0))
	if n > 0 and today - int(entry.get("day", today)) >= MotivationConfig.SHORTEN_RESET_DAYS:
		n = 0
	return {"n": n + 1, "day": today}
