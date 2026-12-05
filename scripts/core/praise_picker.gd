class_name PraisePicker
## Doğru cevap sonrası söylenecek övgü satırını seçer. Yalnızca satır
## kimliği (voice-line anahtarı) döner; metin JSON'dan gelir.

## Şablon adı övgü anahtarı olarak kullanılan şablonlar.
const NAMED_TEMPLATES: Array[String] = [
	"trace", "syllable_build", "count_choose", "sort_bins", "drag_match",
	"sequence", "pattern", "balance", "fraction_pizza", "grid",
	"chart_build", "balloon_pop", "story",
]

## "genel" anahtarı için vo.genel.aferin_1..5 satırları.
const GENEL_VARIANTS: int = 5

## Şablon, mod ve derse göre övgü anahtarını döner.
static func praise_key(template_id: String, mode: String, subject: String) -> String:
	if template_id == "listen_find" and subject == "turkce":
		return "ses"
	if template_id == "clock_money":
		if mode == "clock":
			return "saat"
		if mode == "money":
			return "para"
		return "genel"
	if NAMED_TEMPLATES.has(template_id):
		return template_id
	return "genel"

## Söylenecek satır kimliğini döner; "" ise yalnızca poz ve efekt.
## Sessiz tur kuralı yardım alınmadıysa anahtar/süreç seçiminden önce işler.
static func pick(key: String, wrong: int, helped: bool, round_index: int,
		last_id: String, rng: RandomNumberGenerator) -> String:
	if helped:
		return "vo.ovgu.birlikte"
	var silent_slot: int = MotivationConfig.SILENT_PRAISE_EVERY - 1
	if round_index % MotivationConfig.SILENT_PRAISE_EVERY == silent_slot:
		return ""
	var prefix: String
	var count: int
	if wrong > 0:
		prefix = "vo.ovgu.surec."
		count = MotivationConfig.PRAISE_VARIANTS
	elif key == "genel":
		prefix = "vo.genel.aferin_"
		count = GENEL_VARIANTS
	else:
		prefix = "vo.ovgu.%s." % key
		count = MotivationConfig.PRAISE_VARIANTS
	var candidates: Array[String] = []
	for n: int in range(1, count + 1):
		var id: String = "%s%d" % [prefix, n]
		if id != last_id:
			candidates.append(id)
	return candidates[rng.randi_range(0, candidates.size() - 1)]
