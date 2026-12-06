class_name InterruptPolicy
## R1: İlk yanlıştan sonraki yönerge tekrarının sınıfa göre işleyişi. Sahnesiz, saf mantık.
## 1. sınıf: yönerge ve hedef uyaran (ses, sözcük) yeniden çalar; ikisi bitince girdi açılır.
## 2. ve 3. sınıf: yönerge başlar, INTERRUPT_AFTER_S sn sonra girdi açılır; cevap ya da
## sürükleme başlangıcı yönergeyi keser.

## Hedef uyaran ilk yanlıştan sonra yeniden çalar mı? (yalnızca 1. sınıf)
static func replays_stimulus(grade: int) -> bool:
	return grade <= 1

## İlk yanlıştan sonra yönerge başladıktan kaç sn sonra girdi açılır?
## -1.0: bütün satırlar bitince açılır (anlatım kesilmez).
static func release_delay(grade: int) -> float:
	if grade <= 1:
		return -1.0
	return MotivationConfig.INTERRUPT_AFTER_S
