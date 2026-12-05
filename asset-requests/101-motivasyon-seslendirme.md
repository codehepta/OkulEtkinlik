# 101 · Motivasyon M1 seslendirmesi: övgü, yıldız, çıkartma, mola ve oturum sonu (yerel VoxCPM2)

**Öncelik: ORTA** (Motivasyon M1, ders içi). `content/voice_lines.tr.json` içine bu dalda eklenen 77 yeni satır, iki giriş metninin kısaltılmış hâli ve kaldırılacak eski anahtarlar. Müzik adayı notu en altta.

> Bu dosya eklenmeden de oyun çalışır: eksik satırları cihazın Türkçe sesiyle okur. Üretim için sahibin açık onayı gerekir; onay gelmeden üretim başlatılmaz. Seçim ve onay sahibindir; onaylanmamış ses `assets/`'e girmez.

## Nasıl üretilir
1. Yerel **VoxCPM2** (Apache 2.0) ile üret (`generating-speech-locally-with-voxcpm2` becerisi). Önceki partilerde seçilen **aynı iki sesi** kullan (Anlatıcı ve Bilge).
2. Her satır için **Ortak üslup talimatları**ndaki konuşmacı talimatını, **Metin** sütununu konuşma metni olarak ver. `Not` sütunundaki altyazı metni **okunmaz**; yalnızca Metin sütunu seslendirilir.
3. Çıktıyı (`.wav`) **Dosya yolu** sütunundaki isimle kaydet; klasörler yoksa oluştur. Mono, 22–44 kHz.
4. Model, sürüm, tohum, okunan metin ve referans ses kaydını tut.
5. Dinleyip kontrol et: Türkçe telaffuz doğru mu, tempo 6–9 yaşındaki bir çocuk için yeterince yavaş mı, `Bilge` satırlarında ses neşeli ama bağırmayan bir tonda mı? Aynı gruptaki üç övgü satırı aynı tonda olmalı; satırlar birbirinin tekrarı gibi duyulmamalı.
6. Üretimden sonra `godot --headless --path . -s res://tools/missing_assets.gd` ile bu partideki satırların eksik listesinden çıktığını doğrula.

## Ortak üslup talimatları
- **ANLATICI:** `Sıcak, sakin ve net bir sesle, 6-8 yaşındaki bir çocuğa konuşur gibi, yavaş ve anlaşılır oku. Kelimeleri tane tane söyle, cümle sonlarında kısa bir duraklama yap.`
- **BILGE:** `Neşeli, sevimli ve enerjik bir çizgi film karakteri gibi konuş. Gülümseyerek, coşkulu ama anlaşılır ve çok hızlı olmayan bir tempoyla söyle.`

Ek notlar:
- Övgü satırları bilgilendiricidir: çocuğun ne yaptığını söyler. Abartılı, alkış gibi ya da sınav sonucu açıklar gibi okunmaz.
- `vo.mola.*` ve `vo.oturum.*` satırları daha sakin okunur; çocuğu telaşlandırmaz, oyunu bitirmeye zorlamaz. Bilge hâlâ gülümsüyordur ama tempo yavaştır.
- "Hikâye", "Matematik", "Türkçe", "Hayat Bilgisi", "Fen Bilimleri" sözcükleri net söylenir.

## Satırlar

### Övgü satırları (`vo.ovgu.*`)

| # | Kimlik (anahtar) | Dosya yolu | Konuşmacı | Metin | Not |
|---|---|---|---|---|---|
| 1 | `vo.ovgu.ses.1` | `assets/audio/voice/ovgu/ses/1.wav` | BILGE | Sesi doğru duydun! |  |
| 2 | `vo.ovgu.ses.2` | `assets/audio/voice/ovgu/ses/2.wav` | BILGE | Bu sesi tanıdın! |  |
| 3 | `vo.ovgu.ses.3` | `assets/audio/voice/ovgu/ses/3.wav` | BILGE | Kulakların çok iyi dinledi! | öğretmen gözden geçirmesi |
| 4 | `vo.ovgu.trace.1` | `assets/audio/voice/ovgu/trace/1.wav` | BILGE | Harfi doğru yönden yazdın! |  |
| 5 | `vo.ovgu.trace.2` | `assets/audio/voice/ovgu/trace/2.wav` | BILGE | Rakamı yazdın! |  |
| 6 | `vo.ovgu.trace.3` | `assets/audio/voice/ovgu/trace/3.wav` | BILGE | Çizgiyi baştan sona izledin! | öğretmen gözden geçirmesi |
| 7 | `vo.ovgu.syllable_build.1` | `assets/audio/voice/ovgu/syllable_build/1.wav` | BILGE | Heceleri birleştirdin, sözcük oldu! |  |
| 8 | `vo.ovgu.syllable_build.2` | `assets/audio/voice/ovgu/syllable_build/2.wav` | BILGE | Sözcüğü hecelerden kurdun! | öğretmen gözden geçirmesi |
| 9 | `vo.ovgu.syllable_build.3` | `assets/audio/voice/ovgu/syllable_build/3.wav` | BILGE | Heceleri doğru sıraya koydun! | öğretmen gözden geçirmesi |
| 10 | `vo.ovgu.count_choose.1` | `assets/audio/voice/ovgu/count_choose/1.wav` | BILGE | Tek tek saydın, doğru buldun! |  |
| 11 | `vo.ovgu.count_choose.2` | `assets/audio/voice/ovgu/count_choose/2.wav` | BILGE | Hepsini saydın! | öğretmen gözden geçirmesi |
| 12 | `vo.ovgu.count_choose.3` | `assets/audio/voice/ovgu/count_choose/3.wav` | BILGE | Saydın ve doğru sayıyı seçtin! | öğretmen gözden geçirmesi |
| 13 | `vo.ovgu.sort_bins.1` | `assets/audio/voice/ovgu/sort_bins/1.wav` | BILGE | Benzerleri bir araya topladın! |  |
| 14 | `vo.ovgu.sort_bins.2` | `assets/audio/voice/ovgu/sort_bins/2.wav` | BILGE | Her birini doğru kutuya koydun! | öğretmen gözden geçirmesi |
| 15 | `vo.ovgu.sort_bins.3` | `assets/audio/voice/ovgu/sort_bins/3.wav` | BILGE | Grupları doğru ayırdın! | öğretmen gözden geçirmesi |
| 16 | `vo.ovgu.drag_match.1` | `assets/audio/voice/ovgu/drag_match/1.wav` | BILGE | Her birini eşiyle buluşturdun! |  |
| 17 | `vo.ovgu.drag_match.2` | `assets/audio/voice/ovgu/drag_match/2.wav` | BILGE | Eşleri doğru buldun! | öğretmen gözden geçirmesi |
| 18 | `vo.ovgu.drag_match.3` | `assets/audio/voice/ovgu/drag_match/3.wav` | BILGE | Hepsini doğru eşleştirdin! | öğretmen gözden geçirmesi |
| 19 | `vo.ovgu.sequence.1` | `assets/audio/voice/ovgu/sequence/1.wav` | BILGE | Önce ne, sonra ne, buldun! |  |
| 20 | `vo.ovgu.sequence.2` | `assets/audio/voice/ovgu/sequence/2.wav` | BILGE | Kartları doğru sıraya dizdin! | öğretmen gözden geçirmesi |
| 21 | `vo.ovgu.sequence.3` | `assets/audio/voice/ovgu/sequence/3.wav` | BILGE | Sırayı baştan sona kurdun! | öğretmen gözden geçirmesi |
| 22 | `vo.ovgu.pattern.1` | `assets/audio/voice/ovgu/pattern/1.wav` | BILGE | Örüntünün kuralını buldun! |  |
| 23 | `vo.ovgu.pattern.2` | `assets/audio/voice/ovgu/pattern/2.wav` | BILGE | Sırada ne geleceğini buldun! | öğretmen gözden geçirmesi |
| 24 | `vo.ovgu.pattern.3` | `assets/audio/voice/ovgu/pattern/3.wav` | BILGE | Örüntüyü tamamladın! | öğretmen gözden geçirmesi |
| 25 | `vo.ovgu.balance.1` | `assets/audio/voice/ovgu/balance/1.wav` | BILGE | İki tarafı karşılaştırdın! |  |
| 26 | `vo.ovgu.balance.2` | `assets/audio/voice/ovgu/balance/2.wav` | BILGE | Teraziyi doğru okudun! | öğretmen gözden geçirmesi |
| 27 | `vo.ovgu.balance.3` | `assets/audio/voice/ovgu/balance/3.wav` | BILGE | Hangisinin daha çok olduğunu buldun! | öğretmen gözden geçirmesi |
| 28 | `vo.ovgu.saat.1` | `assets/audio/voice/ovgu/saat/1.wav` | BILGE | Saati doğru kurdun! |  |
| 29 | `vo.ovgu.saat.2` | `assets/audio/voice/ovgu/saat/2.wav` | BILGE | Saati doğru okudun! | öğretmen gözden geçirmesi |
| 30 | `vo.ovgu.saat.3` | `assets/audio/voice/ovgu/saat/3.wav` | BILGE | Akrebi ve yelkovanı doğru yerleştirdin! | öğretmen gözden geçirmesi |
| 31 | `vo.ovgu.para.1` | `assets/audio/voice/ovgu/para/1.wav` | BILGE | Parayı doğru saydın! |  |
| 32 | `vo.ovgu.para.2` | `assets/audio/voice/ovgu/para/2.wav` | BILGE | Tutarı doğru buldun! | öğretmen gözden geçirmesi |
| 33 | `vo.ovgu.para.3` | `assets/audio/voice/ovgu/para/3.wav` | BILGE | Paraları doğru topladın! | öğretmen gözden geçirmesi |
| 34 | `vo.ovgu.fraction_pizza.1` | `assets/audio/voice/ovgu/fraction_pizza/1.wav` | BILGE | Bütünü eş parçalara ayırdın! |  |
| 35 | `vo.ovgu.fraction_pizza.2` | `assets/audio/voice/ovgu/fraction_pizza/2.wav` | BILGE | Doğru parçayı seçtin! | öğretmen gözden geçirmesi |
| 36 | `vo.ovgu.fraction_pizza.3` | `assets/audio/voice/ovgu/fraction_pizza/3.wav` | BILGE | Parçaları doğru saydın! | öğretmen gözden geçirmesi |
| 37 | `vo.ovgu.grid.1` | `assets/audio/voice/ovgu/grid/1.wav` | BILGE | Yolu planladın! |  |
| 38 | `vo.ovgu.grid.2` | `assets/audio/voice/ovgu/grid/2.wav` | BILGE | Kareleri doğru boyadın! | öğretmen gözden geçirmesi |
| 39 | `vo.ovgu.grid.3` | `assets/audio/voice/ovgu/grid/3.wav` | BILGE | Yönleri doğru kullandın! | öğretmen gözden geçirmesi |
| 40 | `vo.ovgu.chart_build.1` | `assets/audio/voice/ovgu/chart_build/1.wav` | BILGE | Verileri grafiğe yerleştirdin! |  |
| 41 | `vo.ovgu.chart_build.2` | `assets/audio/voice/ovgu/chart_build/2.wav` | BILGE | Grafiği doğru okudun! | öğretmen gözden geçirmesi |
| 42 | `vo.ovgu.chart_build.3` | `assets/audio/voice/ovgu/chart_build/3.wav` | BILGE | Tabloyu doğru doldurdun! | öğretmen gözden geçirmesi |
| 43 | `vo.ovgu.balloon_pop.1` | `assets/audio/voice/ovgu/balloon_pop/1.wav` | BILGE | Zihninden hesapladın! |  |
| 44 | `vo.ovgu.balloon_pop.2` | `assets/audio/voice/ovgu/balloon_pop/2.wav` | BILGE | Doğru sonucu buldun! | öğretmen gözden geçirmesi |
| 45 | `vo.ovgu.balloon_pop.3` | `assets/audio/voice/ovgu/balloon_pop/3.wav` | BILGE | İşlemi kafandan yaptın! | öğretmen gözden geçirmesi |
| 46 | `vo.ovgu.story.1` | `assets/audio/voice/ovgu/story/1.wav` | BILGE | Hikâyede bunu fark ettin! |  |
| 47 | `vo.ovgu.story.2` | `assets/audio/voice/ovgu/story/2.wav` | BILGE | Hikâyeyi dikkatle dinledin! | öğretmen gözden geçirmesi |
| 48 | `vo.ovgu.story.3` | `assets/audio/voice/ovgu/story/3.wav` | BILGE | Hikâyedeki ipucunu buldun! | öğretmen gözden geçirmesi |
| 49 | `vo.ovgu.surec.1` | `assets/audio/voice/ovgu/surec/1.wav` | BILGE | Bir daha baktın ve buldun! |  |
| 50 | `vo.ovgu.surec.2` | `assets/audio/voice/ovgu/surec/2.wav` | BILGE | Vazgeçmedin, buldun! |  |
| 51 | `vo.ovgu.surec.3` | `assets/audio/voice/ovgu/surec/3.wav` | BILGE | Dikkatle baktın, buldun! | öğretmen gözden geçirmesi |
| 52 | `vo.ovgu.birlikte` | `assets/audio/voice/ovgu/birlikte.wav` | BILGE | Birlikte bulduk! |  |

### Kısa genel satırlar (`vo.genel.*.kisa`)

| # | Kimlik (anahtar) | Dosya yolu | Konuşmacı | Metin | Not |
|---|---|---|---|---|---|
| 53 | `vo.genel.durak_sec.kisa` | `assets/audio/voice/genel/durak_sec/kisa.wav` | BILGE | Hadi başlayalım! | altyazıda tam metin: Parlayan taşa dokun, başlayalım! |
| 54 | `vo.genel.ipucu.kisa` | `assets/audio/voice/genel/ipucu/kisa.wav` | BILGE | Parlayan yere bak! | altyazıda tam metin: Sana bir ipucu vereyim. Parlayan yere bak! |
| 55 | `vo.genel.cozum.kisa` | `assets/audio/voice/genel/cozum/kisa.wav` | BILGE | Birlikte bakalım. | altyazıda tam metin: Gel, birlikte bakalım. Doğru cevap bu! |
| 56 | `vo.genel.sonra_tekrar.kisa` | `assets/audio/voice/genel/sonra_tekrar/kisa.wav` | BILGE | Bunu birazdan yine soracağım. | altyazıda tam metin: Bunu birazdan yine soracağım, hazır ol! |
| 57 | `vo.genel.tekrar_bulutu.kisa` | `assets/audio/voice/genel/tekrar_bulutu/kisa.wav` | BILGE | Tekrar Bulutu geldi! | altyazıda tam metin: Tekrar Bulutu geldi! Öğrendiklerimizi hatırlayalım mı? |

### Yıldız ve çıkartma satırları

| # | Kimlik (anahtar) | Dosya yolu | Konuşmacı | Metin | Not |
|---|---|---|---|---|---|
| 58 | `vo.genel.yildizlar_1` | `assets/audio/voice/genel/yildizlar_1.wav` | BILGE | Durağı bitirdin, bir yıldız senin! |  |
| 59 | `vo.genel.yildizlar_2` | `assets/audio/voice/genel/yildizlar_2.wav` | BILGE | Durağı bitirdin, iki yıldız senin! |  |
| 60 | `vo.genel.yildizlar_3` | `assets/audio/voice/genel/yildizlar_3.wav` | BILGE | Durağı bitirdin, üç yıldız senin! |  |
| 61 | `vo.genel.cikartma_1` | `assets/audio/voice/genel/cikartma_1.wav` | BILGE | Yeni bir çıkartma kazandın! Albümüne ekledim. |  |
| 62 | `vo.genel.cikartma_2` | `assets/audio/voice/genel/cikartma_2.wav` | BILGE | Albümüne yeni bir çıkartma geldi! |  |
| 63 | `vo.genel.cikartma_3` | `assets/audio/voice/genel/cikartma_3.wav` | BILGE | Bu çıkartmayı albümüne koydum! |  |
| 64 | `vo.genel.cikartma_4` | `assets/audio/voice/genel/cikartma_4.wav` | BILGE | Çıkartman albümünde yerini aldı! |  |
| 65 | `vo.genel.cikartma_5` | `assets/audio/voice/genel/cikartma_5.wav` | BILGE | İşte yeni çıkartman! Albümüne ekledim. |  |

### Mola uyarıları (`vo.mola.*`)

| # | Kimlik (anahtar) | Dosya yolu | Konuşmacı | Metin | Not |
|---|---|---|---|---|---|
| 66 | `vo.mola.once_bu_durak` | `assets/audio/voice/mola/once_bu_durak.wav` | BILGE | Önce bu durak, sonra dinleniyoruz. |  |
| 67 | `vo.mola.son_soru` | `assets/audio/voice/mola/son_soru.wav` | BILGE | Son soru, sonra dinleniyoruz. |  |
| 68 | `vo.mola.birazdan` | `assets/audio/voice/mola/birazdan.wav` | BILGE | Birazdan dinlenme zamanı. |  |
| 69 | `vo.mola.burada_duralim` | `assets/audio/voice/mola/burada_duralim.wav` | BILGE | Bugünlük burada duralım. |  |

### Oturum sonu satırları (`vo.oturum.*`)

| # | Kimlik (anahtar) | Dosya yolu | Konuşmacı | Metin | Not |
|---|---|---|---|---|---|
| 70 | `vo.oturum.dinlenme` | `assets/audio/voice/oturum/dinlenme.wav` | BILGE | Bugünlük bu kadar! Şimdi dinlenme zamanı. |  |
| 71 | `vo.oturum.saklandi` | `assets/audio/voice/oturum/saklandi.wav` | BILGE | Yaptıkların saklandı. |  |
| 72 | `vo.oturum.ogrendin.matematik` | `assets/audio/voice/oturum/ogrendin/matematik.wav` | BILGE | Bugün Matematik'te yeni şeyler öğrendin! |  |
| 73 | `vo.oturum.ogrendin.turkce` | `assets/audio/voice/oturum/ogrendin/turkce.wav` | BILGE | Bugün Türkçe'de yeni şeyler öğrendin! |  |
| 74 | `vo.oturum.ogrendin.hayat_bilgisi` | `assets/audio/voice/oturum/ogrendin/hayat_bilgisi.wav` | BILGE | Bugün Hayat Bilgisi'nde yeni şeyler öğrendin! |  |
| 75 | `vo.oturum.ogrendin.fen` | `assets/audio/voice/oturum/ogrendin/fen.wav` | BILGE | Bugün Fen Bilimleri'nde yeni şeyler öğrendin! |  |
| 76 | `vo.oturum.genel` | `assets/audio/voice/oturum/genel.wav` | BILGE | Bugün birlikte oynadık, çok keyifliydi! |  |
| 77 | `vo.oturum.anlat` | `assets/audio/voice/oturum/anlat.wav` | BILGE | Bugün öğrendiklerini bir büyüğüne anlatabilirsin. |  |

## Öğretmen gözden geçirmesi gereken satırlar
Spec §8 örnek satırları yalnızca her grubun ilk (ve ses ile `trace` için ilk iki) satırını sabitler. Aşağıdaki satırlar (3. çeşitler ve tamamlayıcı çeşitler) spec'te sabit değildir; üretimden önce öğretmen onayı alınır, gerekirse metin değişir. Kaçınılacak dil (kişilik övgüsü, kontrol, hatasızlık, küçümseme, dışarıdan onay, argo) için spec §8'e bak. Bütün övgü satırları yine de genel öğretmen gözden geçirmesinden geçer.

- `vo.ovgu.ses.3`: Kulakların çok iyi dinledi!
- `vo.ovgu.trace.3`: Çizgiyi baştan sona izledin!
- `vo.ovgu.syllable_build.2`: Sözcüğü hecelerden kurdun!
- `vo.ovgu.syllable_build.3`: Heceleri doğru sıraya koydun!
- `vo.ovgu.count_choose.2`: Hepsini saydın!
- `vo.ovgu.count_choose.3`: Saydın ve doğru sayıyı seçtin!
- `vo.ovgu.sort_bins.2`: Her birini doğru kutuya koydun!
- `vo.ovgu.sort_bins.3`: Grupları doğru ayırdın!
- `vo.ovgu.drag_match.2`: Eşleri doğru buldun!
- `vo.ovgu.drag_match.3`: Hepsini doğru eşleştirdin!
- `vo.ovgu.sequence.2`: Kartları doğru sıraya dizdin!
- `vo.ovgu.sequence.3`: Sırayı baştan sona kurdun!
- `vo.ovgu.pattern.2`: Sırada ne geleceğini buldun!
- `vo.ovgu.pattern.3`: Örüntüyü tamamladın!
- `vo.ovgu.balance.2`: Teraziyi doğru okudun!
- `vo.ovgu.balance.3`: Hangisinin daha çok olduğunu buldun!
- `vo.ovgu.saat.2`: Saati doğru okudun!
- `vo.ovgu.saat.3`: Akrebi ve yelkovanı doğru yerleştirdin!
- `vo.ovgu.para.2`: Tutarı doğru buldun!
- `vo.ovgu.para.3`: Paraları doğru topladın!
- `vo.ovgu.fraction_pizza.2`: Doğru parçayı seçtin!
- `vo.ovgu.fraction_pizza.3`: Parçaları doğru saydın!
- `vo.ovgu.grid.2`: Kareleri doğru boyadın!
- `vo.ovgu.grid.3`: Yönleri doğru kullandın!
- `vo.ovgu.chart_build.2`: Grafiği doğru okudun!
- `vo.ovgu.chart_build.3`: Tabloyu doğru doldurdun!
- `vo.ovgu.balloon_pop.2`: Doğru sonucu buldun!
- `vo.ovgu.balloon_pop.3`: İşlemi kafandan yaptın!
- `vo.ovgu.story.2`: Hikâyeyi dikkatle dinledin!
- `vo.ovgu.story.3`: Hikâyedeki ipucunu buldun!
- `vo.ovgu.surec.3`: Dikkatle baktın, buldun!

## R10: kısaltılacak iki giriş metni
İçerik JSON'u **ses onaylandıktan sonra** değişir; şimdi `content/` dosyalarına dokunulmaz. Hedef: yeni ses 10 sn'nin altında kalır. İki metin de **öğretmen gözden geçirmesinden** geçer; karşılaştırma için eski metin (`content/voice_lines.tr.json`) yanında verilir. Mevcut dosyanın üzerine yazılır (aynı yol).

| # | Kimlik (anahtar) | Dosya yolu | Konuşmacı | Önerilen yeni metin | Eski metin (karşılaştırma için, okunmaz) | Not |
|---|---|---|---|---|---|---|
| 1 | `vo.g3.fen.u02.n01.intro` | `assets/audio/voice/g3/fen/u02/n01/intro.wav` | BILGE | Canlılar dünyasına hoş geldin! Bitki, hayvan, mantar ve mikroskopla görülen canlılar var. Doğadaki mantarlara dokunma! | Canlılar dünyasına hoş geldin! Bitkiler, hayvanlar, mantarlar ve mikroskopla görülebilen canlılar var. Bir uyarı: Doğada gördüğün mantarlara dokunma, bazıları zehirli olabilir! | öğretmen gözden geçirmesi |
| 2 | `vo.g3.fen.u03.n02.intro` | `assets/audio/voice/g3/fen/u03/n02/intro.wav` | BILGE | Fosiller, çok eski canlıların taşlaşmış kalıntılarıdır. Onları paleontologlar inceler. Fosil nasıl oluşur, izleyelim! | Fosiller, çok uzun zaman önce yaşamış canlıların taşlaşmış kalıntılarıdır. Fosilleri inceleyen bilim insanlarına paleontolog denir. Bir fosilin oluşumunu adım adım izleyelim! | öğretmen gözden geçirmesi |

## Ses onayından sonra kaldırılacak eski anahtarlar
Yeni satırlar onaylanıp kodda kullanıma geçtikten sonra aşağıdakiler `content/voice_lines.tr.json`, `scripts/core/missing_assets_scan.gd` (`NUMBERED_VOICES`) ve varsa ses dosyalarından silinir. Şimdi silinmez.
- `vo.genel.yildiz_1`, `vo.genel.yildiz_2`, `vo.genel.yildiz_3` (yerine `vo.genel.yildizlar_1..3`)
- `vo.genel.cikartma` (yerine `vo.genel.cikartma_1..5`)
- `vo.genel.uyku_zamani` (yerine `vo.oturum.*` ve `vo.mola.*`)
- `vo.genel.aferin_*` **kalır**: genel yedek övgü (`PraisePicker`, anahtar `genel`).

## R9: Harf Vadisi arka plan müziği (aday arama notu)
- Şimdiki Harf Vadisi parçası kısa; **en az 90 sn** uzunlukta, döngüde dikiş duyulmayan bir aday aranır.
- Lisans yalnızca **CC0** (ya da proje lisansıyla uyumlu); Higgsfield'in müzik modelleri kullanılmaz.
- Sakin, melodisi sade, sözsüz, konuşmayı bastırmayan bir parça (ders sırasında yönerge sesinin altında çalar).
- Adaylar `docs/assets/audio-mix.md` seviyelerine göre dinlenir; kaynak, yazar, lisans ve indirme tarihi kaydedilir.
- **Seçimi sahip yapar.** Müzik parçaları geçici seçimdir (sahip sonra yeniden değerlendirecek). Seçilmeden `assets/`'e girmez.

## Teslim kontrol listesi
- [ ] 77 yeni satırın `.wav` dosyaları üretildi, sahip dinledi ve seçti.
- [ ] Öğretmen gözden geçirmesi gereken 31 satır onaylandı ya da metni değişti.
- [ ] R10: iki giriş metni öğretmen gözden geçirmesinden geçti, sesleri onaylandı, ardından `content/g3/fen/` metinleri kısaltıldı.
- [ ] Eski anahtarlar kaldırıldı, `aferin_*` yerinde.
- [ ] Harf Vadisi müzik adayı seçildi (CC0, ≥ 90 sn) ya da erteleme kararı verildi.
- [ ] `tools/missing_assets.gd` raporu temiz.
