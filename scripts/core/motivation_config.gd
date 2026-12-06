class_name MotivationConfig
## Motivasyon (övgü) ayarları: tek yerde toplanan sabitler.

## Her övgü grubu için kayıtlı satır sayısı (vo.ovgu.<anahtar>.1..3).
const PRAISE_VARIANTS: int = 3

## Her bu kadar turdan birinde (son turda) yalnızca poz ve efekt, söz yok.
const SILENT_PRAISE_EVERY: int = 3

## 2. ve 3. sınıfta ilk yanlıştan sonra yönerge başladıktan bu kadar sn sonra girdi açılır;
## bundan sonra cevap ya da sürükleme başlangıcı yönergeyi keser (R1).
const INTERRUPT_AFTER_S: float = 1.0

## Genel bir satır bu kadar dinlendikten sonra kısa hâli söylenir (R2).
const SHORTEN_AFTER_PLAYS: int = 3

## Son dinlemeden bu kadar gün geçtiyse satır yine tam söylenir, sayaç yeniden başlar.
const SHORTEN_RESET_DAYS: int = 7

## Kısa hâli (<id>.kisa) bulunan genel satırlar.
const SHORTENABLE: PackedStringArray = [
	"vo.genel.durak_sec", "vo.genel.tekrar_bulutu", "vo.genel.ipucu",
	"vo.genel.cozum", "vo.genel.sonra_tekrar",
]

## Turun övgü satırı bitmeden sonraki satır (yönerge, "sonra tekrar") başlamaz; en çok bu kadar
## sn beklenir (R3).
const PRAISE_WAIT_MAX_S: float = 4.0

## Bilge'nin geçici pozunun süresi (sn); sonra varsayılan duruşa döner (R11).
const POSE_SECONDS: float = 1.2

## Bir turun tahmini süresi (sn); durak öncesi süre uyarısı için (R6).
const SECONDS_PER_ROUND_EST: int = 45

## Süre uyarısında turların tahmini süresine eklenen pay (sn) (R6).
const WARN_MARGIN_S: int = 90

## Veli panelinde önerilen günlük süre (dk): en küçük sınıf 1 ise.
const SUGGESTED_LIMIT_G1: int = 15

## Veli panelinde önerilen günlük süre (dk): en küçük sınıf 2 veya 3 ise.
const SUGGESTED_LIMIT_G23: int = 20

## Veli kurulumunda seçilebilen günlük süreler (dk); 0 = Sınırsız, en sonda.
const SETUP_LIMITS: Array[int] = [10, 15, 20, 30, 0]
