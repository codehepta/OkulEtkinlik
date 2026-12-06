extends Node
## Günlük süre sınırı, cihaz başına: bütün profillerin süresi tek sayaçta toplanır, profil
## değiştirerek sınır aşılamaz. Etkin gün = max(saat günü, last_day_seen); saat geri alınsa
## bile kullanım sıfırlanmaz. Ebeveyn kilidi açması yalnızca o güne geçerlidir. Saat ileri
## alınıp geri getirildiyse veli "günü sıfırla" ile etkin günü saate döndürür.

const DayReset: GDScript = preload("res://scripts/core/day_reset.gd")

signal limit_reached

## Birikmiş süre bu kadar saniyede bir diske yazılır.
const SAVE_INTERVAL_S: float = 15.0
## Bir karede sayılacak en uzun süre: askıdan dönüşteki dev kare süresi süreyi şişirmesin.
const MAX_FRAME_DELTA_S: float = 1.0

var clock: DayClock = DayClock.new()
## Testlerde değiştirilebilir; boşsa _ready'de autoload bağlanır.
var save: Node = null

var _started: bool = false
var _frac: float = 0.0
## Sayacın saniye yazdığı profil ("" = yalnızca toplam).
var _profile_id: String = ""
var _since_save: float = 0.0
## Sinyalin yayıldığı gün; aynı gün tekrar yayılmaz.
var _emitted_day: int = -1
## "Birazdan dinlenme zamanı" satırının söylendiği etkin gün (-1 = söylenmedi). Kalıcı değil:
## harita, albüm ve ağaç ev aynı gün bu oturumda satırı bir kez söyler (R6).
var near_end_said_day: int = -1
## Profil kimliği -> oturum sonu özetinin o profile söylendiği etkin gün. Kalıcı değil: aynı
## profil aynı gün yeniden girince (kilitliyken yeniden açma, veli kapısından geri) yalnızca
## dinlenme (ve gerekirse saklandı) satırı okunur (R7). Başka profil kendi özetini duyar.
var summary_said_days: Dictionary = {}

func _ready() -> void:
	if save == null:
		save = get_node("/root/SaveService")

func _process(delta: float) -> void:
	if _started:
		tick(minf(delta, MAX_FRAME_DELTA_S))

## Arka plana geçerken ya da kapanırken birikmiş kullanımı diske yazar.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if _started and save != null:
			_since_save = 0.0
			save.save()

## Sayacı başlatır. Profil değişince sayaç sıfırlanmaz (sınır cihaz başınadır).
## profile_id doluysa oynanan saniye toplama ek olarak o profile de yazılır; boşsa yalnızca toplam.
func start(profile_id: String = "") -> void:
	_profile_id = profile_id
	_started = true
	_frac = 0.0
	_since_save = 0.0

func stop() -> void:
	if _started:
		_started = false
		save.save()

func tick(delta_s: float) -> void:
	if not _started:
		return
	var usage: Dictionary = _usage()
	_frac += delta_s
	var whole: int = int(_frac)
	_frac -= float(whole)
	usage["seconds"] = int(usage["seconds"]) + whole
	if _profile_id != "" and whole > 0:
		var per: Dictionary = usage["profiles"]
		per[_profile_id] = int(per.get(_profile_id, 0)) + whole
	_since_save += delta_s
	if _since_save >= SAVE_INTERVAL_S:
		_since_save = 0.0
		save.save()
	if not is_locked():
		# Sınır sonradan yükseltildiyse yeniden dolunca sinyal yine yayılabilsin.
		_emitted_day = -1
	else:
		var day: int = _effective_day()
		if _emitted_day != day:
			_emitted_day = day
			limit_reached.emit()

func is_locked() -> bool:
	var limit: int = _limit_min()
	if limit <= 0:
		return false
	var usage: Dictionary = _usage()
	if int(usage["unlocked_day"]) == _effective_day():
		return false
	return int(usage["seconds"]) >= limit * 60

## Sınır kapalıysa ya da bugünlük açıldıysa -1.
func remaining_seconds() -> int:
	var limit: int = _limit_min()
	var usage: Dictionary = _usage()
	if limit <= 0 or int(usage["unlocked_day"]) == _effective_day():
		return -1
	return maxi(0, limit * 60 - int(usage["seconds"]))

## Bugün (etkin gün) oynanan toplam saniye; veli panelindeki süre satırı için.
func used_seconds() -> int:
	return int(_usage()["seconds"])

## Bugün (etkin gün) bu profilin oynadığı saniye; kayıt yoksa 0. Sınır yine cihaz başınadır.
func used_seconds_of(profile_id: String) -> int:
	return int((_usage()["profiles"] as Dictionary).get(profile_id, 0))

## Veli bugünlük süreyi açtı mı?
func unlocked_today() -> bool:
	return int(_usage()["unlocked_day"]) == _effective_day()

func parent_unlock_today() -> void:
	_usage()["unlocked_day"] = _effective_day()
	save.save()

## Veli "günü sıfırla": etkin gün saatin gösterdiği güne döner; gelecekte kalan
## kullanım, açma ve tekrar tarihleri bugüne çekilir (scripts/core/day_reset.gd).
func reset_day() -> void:
	DayReset.apply(save.data, clock.today())
	_emitted_day = -1
	save.save()

## Etkin gün saatin gününden ileride mi (saat ileri alınıp geri getirilmiş)?
func day_ahead() -> bool:
	return int(save.data.get("last_day_seen", 0)) > clock.today()

## Etkin gün (saat geri alınsa da geriye gitmez).
func effective_day() -> int:
	return _effective_day()

## Harita, albüm ya da ağaç evde "birazdan dinlenme zamanı" denmeli mi? Süre azaldıysa ve
## bugün henüz söylenmediyse true. Sayaca ve süreye dokunmaz.
func near_end_due() -> bool:
	return BreakAdvisor.near_end(remaining_seconds()) and near_end_said_day != _effective_day()

## Satır söylendi: aynı gün yeniden söylenmez.
func mark_near_end_said() -> void:
	near_end_said_day = _effective_day()

## Oturum sonu özeti bugün bu profile söylendi mi?
func summary_said_today(profile_id: String) -> bool:
	return int(summary_said_days.get(profile_id, -1)) == _effective_day()

## Özet bu profile söylendi: aynı gün yeniden söylenmez.
func mark_summary_said(profile_id: String) -> void:
	summary_said_days[profile_id] = _effective_day()

func _limit_min() -> int:
	return int(save.data["settings"].get("daily_limit_min", 0))

## last_day_seen asla azalmaz (yalnızca reset_day ile).
func _effective_day() -> int:
	var seen: int = int(save.data.get("last_day_seen", 0))
	var today: int = clock.today()
	if today > seen:
		save.data["last_day_seen"] = today
		seen = today
	return seen

## Cihazın kullanım kaydı; yeni güne geçildiyse sıfırlanmış halde döner.
func _usage() -> Dictionary:
	var day: int = _effective_day()
	if not (save.data.get("usage") is Dictionary):
		save.data["usage"] = SaveSchema.new_usage()
	var usage: Dictionary = save.data["usage"]
	if not usage.has("unlocked_day"):
		usage["unlocked_day"] = -1
	if int(usage.get("day", 0)) < day:
		usage["day"] = day
		usage["seconds"] = 0
		usage["profiles"] = {}
	if not (usage.get("profiles") is Dictionary):
		usage["profiles"] = {}
	return usage
