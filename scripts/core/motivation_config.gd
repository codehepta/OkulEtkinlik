class_name MotivationConfig
## Motivasyon (övgü) ayarları: tek yerde toplanan sabitler.

## Her övgü grubu için kayıtlı satır sayısı (vo.ovgu.<anahtar>.1..3).
const PRAISE_VARIANTS: int = 3

## Her bu kadar turdan birinde (son turda) yalnızca poz ve efekt, söz yok.
const SILENT_PRAISE_EVERY: int = 3

## 2. ve 3. sınıfta ilk yanlıştan sonra yönerge başladıktan bu kadar sn sonra girdi açılır;
## bundan sonra cevap ya da sürükleme başlangıcı yönergeyi keser (R1).
const INTERRUPT_AFTER_S: float = 1.0
