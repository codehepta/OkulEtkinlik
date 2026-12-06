class_name BreakAdvisor
## R6: günlük süre sınırına yaklaşırken çocuğu dinlenmeye hazırlayan eşikler. Sahnesiz, saf mantık.
## Kalan süre -1 ise (sınır yok ya da veli bugünlük açtı) hiçbir uyarı yapılmaz.

## Durak başlarken uyarı gerekir mi? Kalan süre bu durağın tahmini süresine (tur * tahmin +
## pay) yetmiyorsa true: "Önce bu durak, sonra dinleniyoruz."
static func should_warn(remaining_s: int, rounds: int) -> bool:
	if remaining_s < 0:
		return false
	return remaining_s < rounds * MotivationConfig.SECONDS_PER_ROUND_EST + MotivationConfig.WARN_MARGIN_S

## Harita, albüm ya da ağaç evde "birazdan dinlenme zamanı" denecek kadar az süre mi kaldı?
static func near_end(remaining_s: int) -> bool:
	if remaining_s < 0:
		return false
	return remaining_s < MotivationConfig.WARN_MARGIN_S + 3 * MotivationConfig.SECONDS_PER_ROUND_EST
