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

## Ada yapıları (patika): iki yapı arası boşluk (px).
const LANDMARK_GAP_PX: int = 300

## İnşa kipinde yapıyı tamamlayan dokunuş sayısı; hareket azaltılmışsa tek dokunuş.
const BUILD_TAPS: int = 3
const BUILD_TAPS_REDUCED: int = 1

## İnşada iki dokunuş arası en kısa süre (sn); daha hızlı dokunuş yok sayılır.
const BUILD_TAP_GAP_S: float = 0.25

## Çocuk dokunmazsa inşa bu kadar sn sonra kendiliğinden biter.
const BUILD_AUTO_S: float = 6.0

## Kameranın yapıya kayma süresi (sn) ve avatarın bir sıçrama süresi (sn).
const CAMERA_SLIDE_S: float = 1.0
const AVATAR_HOP_S: float = 0.5

## Oyuncak dokunma hedefinin en küçük kenarı (px).
const TOY_MIN_TARGET: int = 128

## Yapı efektlerinde saniyede en çok yanıp sönme (ışık hassasiyeti sınırı).
const MAX_FLASH_HZ: int = 3

## Bilge'nin deneme turu: yalnızca bu sınıflarda ve derslerde (ders kodu içerik kimliğindeki gibi).
const BILGE_GRADES: Array[int] = [2, 3]
const BILGE_SUBJECTS: PackedStringArray = ["matematik", "fen"]

## Bilge'nin deneme turu yapabildiği şablonlar (Matematik); Fen Bilimleri'nde yalnızca madde hâli
## kutularıyla sort_bins.
const BILGE_TEMPLATES: PackedStringArray = ["count_choose", "balloon_pop", "balance"]
const BILGE_MATTER_BINS: PackedStringArray = ["fen.txt.kati", "fen.txt.sivi", "fen.txt.gaz"]

## Duraktaki en az tur sayısı ve Bilge turunun en küçük sırası (0'dan).
const BILGE_MIN_ROUNDS: int = 4
const BILGE_MIN_INDEX: int = 2

## Bilge turu için her çıktı kaydında en az ustalık tahmini ve oynanan tur sayısı.
## n eşiği zorluk artışının en az tur sayısıyla aynıdır (AdaptiveConfig.MIN_ROUNDS_UP = 3; S14, B).
const BILGE_MASTERY_AT: float = 0.9
const BILGE_MASTERY_N: int = 3

## Durakların kimlik özetine göre her MOD'dan biri seçilir (rastgelelik yok).
const BILGE_SELECT_MOD: int = 3

## Günde en çok bu kadar deneme turu.
const BILGE_DAILY_MAX: int = 2

## Bilge'nin adım adım çözümünde adımlar arası bekleme (sn).
const BILGE_SLOW_STEP_S: float = 0.7
