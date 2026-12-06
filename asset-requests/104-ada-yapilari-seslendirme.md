# 104 · Ada yapıları pilotu seslendirmesi (yerel VoxCPM2)

**Öncelik: ORTA** (Motivasyon M2a). `content/voice_lines.tr.json` içine bu dalda eklenen 15 `vo.yapi.*` satırı ve Ağaç Evi'nin boş durumunun yeni satırı (`vo.genel.agac_ev_sakin`). Toplam 16 satır.

> Bu dosya eklenmeden de oyun çalışır: eksik satırları cihazın Türkçe sesiyle okur. Üretim için sahibin açık onayı gerekir; onay gelmeden üretim başlatılmaz. Seçim ve onay sahibindir; onaylanmamış ses `assets/`'e girmez.

Not: `vo.genel.agac_ev_bos` ve `vo.genel.agac_ev_kilitli` kayıtları artık kullanılmıyor (boş Ağaç Evi yıldızdan söz etmeyen `agac_ev_sakin` ile açılır, kilitli yuva kalktı); bu iki satır için yeni kayıt gerekmez, mevcut dosyalar silinmez.

## Nasıl üretilir
1. Yerel **VoxCPM2** (Apache 2.0) ile üret (`generating-speech-locally-with-voxcpm2` becerisi). Önceki partilerde seçilen **aynı Bilge sesini** kullan.
2. Her satır için **Ortak üslup talimatları**ndan o satıra ait Bilge talimatını (iki satırın kendi talimatı var, diğerleri neşeli talimatı kullanır), **Metin** sütununu konuşma metni olarak ver. `Not` sütunu **okunmaz**.
3. Çıktıyı (`.wav`) **Dosya yolu** sütunundaki isimle kaydet; klasörler yoksa oluştur. Mono, 22–44 kHz.
4. Model, sürüm, tohum, okunan metin ve referans ses kaydını tut.
5. Dinleyip kontrol et: Türkçe telaffuz doğru mu, tempo 6–9 yaşındaki bir çocuk için yeterince yavaş mı, ses neşeli ama bağırmayan bir tonda mı (bayrak direği ve ağaç evi satırları sakin mi)? "Rüzgârgülü", "Kuş evi", "Okuma bankı" gibi adlar net söylenmeli.
6. Üretimden sonra `godot --headless --path . -s res://tools/missing_assets.gd` ile bu partideki satırların eksik listesinden çıktığını doğrula.

## Ortak üslup talimatları
- **BILGE (neşeli; aşağıdaki iki satır dışındaki bütün satırlar):** `Neşeli, sevimli ve enerjik bir çizgi film karakteri gibi konuş. Gülümseyerek, coşkulu ama anlaşılır ve çok hızlı olmayan bir tempoyla söyle.`
- **BILGE (saygılı; yalnızca `vo.yapi.bayrak_diregi`):** `Sakin, saygılı ve sıcak bir sesle konuş. Heyecanlı ünlem tonu olmadan, ağırbaşlı, yavaş ve net bir tempoyla söyle.`
- **BILGE (sakin; yalnızca `vo.genel.agac_ev_sakin`):** `Sakin, yumuşak ve huzurlu bir sesle konuş. Fısıldamadan, sıcak, yavaş ve dingin bir tempoyla söyle.`

Ek notlar:
- `vo.yapi.bayrak_diregi` satırı saygılı talimatla okunur (heyecanlı ünlem tonu yok).
- `vo.genel.agac_ev_sakin` sakin talimatla okunur: sessiz, huzurlu bir yer anlatılıyor.
- **Öğretmen gözden geçirmesi** işaretli 12 satır ("ne işe yarar" cümleleri) kayıttan önce bir öğretmen tarafından içerik ve dil açısından okunmalıdır.

## Satırlar

| # | anahtar | Dosya yolu | konuşmacı | Metin | Not |
|---|---|---|---|---|---|
| 1 | `vo.yapi.insa` | `assets/audio/voice/yapi/insa.wav` | BILGE | Burada bir şey yapalım! Dokun, birlikte kuralım. |  |
| 2 | `vo.yapi.alan` | `assets/audio/voice/yapi/alan.wav` | BILGE | Burada bir şey yapılacak. |  |
| 3 | `vo.yapi.dokun` | `assets/audio/voice/yapi/dokun.wav` | BILGE | Yaptıklarımıza dokunabilirsin. |  |
| 4 | `vo.yapi.okul_cani` | `assets/audio/voice/yapi/okul_cani.wav` | BILGE | Okul çanı! Çan çalınca sesini uzaktan duyarız. | öğretmen gözden geçirmesi |
| 5 | `vo.yapi.cop_kutusu` | `assets/audio/voice/yapi/cop_kutusu.wav` | BILGE | Çöp kutusu! Çöplerimizi yere değil, çöp kutusuna atarız. | öğretmen gözden geçirmesi |
| 6 | `vo.yapi.bayrak_diregi` | `assets/audio/voice/yapi/bayrak_diregi.wav` | BILGE | Bayrak direği. Bayrağımız okul bahçesinde dalgalanır. | saygılı talimat; öğretmen gözden geçirmesi |
| 7 | `vo.yapi.posta_kutusu` | `assets/audio/voice/yapi/posta_kutusu.wav` | BILGE | Posta kutusu! Yazdığımız mektupları buraya atarız. | öğretmen gözden geçirmesi |
| 8 | `vo.yapi.kus_evi` | `assets/audio/voice/yapi/kus_evi.wav` | BILGE | Kuş evi! Kuşlar burada dinlenir, biz de onlara yem bırakırız. | öğretmen gözden geçirmesi |
| 9 | `vo.yapi.fidan` | `assets/audio/voice/yapi/fidan.wav` | BILGE | Fidan! Fidanı sularız, zamanla büyür. | öğretmen gözden geçirmesi |
| 10 | `vo.yapi.kitaplik` | `assets/audio/voice/yapi/kitaplik.wav` | BILGE | Kitaplık! Okuduğumuz kitabı yerine koyarız. | öğretmen gözden geçirmesi |
| 11 | `vo.yapi.okuma_banki` | `assets/audio/voice/yapi/okuma_banki.wav` | BILGE | Okuma bankı! Burada oturup kitap okuruz. | öğretmen gözden geçirmesi |
| 12 | `vo.yapi.sahne` | `assets/audio/voice/yapi/sahne.wav` | BILGE | Sahne! Burada şarkı söyler, yeteneklerimizi gösteririz. | öğretmen gözden geçirmesi |
| 13 | `vo.yapi.ruzgargulu` | `assets/audio/voice/yapi/ruzgargulu.wav` | BILGE | Rüzgârgülü! Rüzgârın nereden estiğini gösterir. | öğretmen gözden geçirmesi |
| 14 | `vo.yapi.cesme` | `assets/audio/voice/yapi/cesme.wav` | BILGE | Çeşme! Suyu içeriz ama boşa akıtmayız. | öğretmen gözden geçirmesi |
| 15 | `vo.yapi.trafik_isigi` | `assets/audio/voice/yapi/trafik_isigi.wav` | BILGE | Trafik ışığı! Yeşil ışıkta, sağa sola bakıp geçeriz. | öğretmen gözden geçirmesi |
| 16 | `vo.genel.agac_ev_sakin` | `assets/audio/voice/genel/agac_ev_sakin.wav` | BILGE | Burası bizim ağaç evimiz. Sessiz ve sakin bir yer. | sakin talimat |
