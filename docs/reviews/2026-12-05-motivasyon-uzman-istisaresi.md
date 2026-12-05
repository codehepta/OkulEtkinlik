# Motivasyon spec'i: uzman istişaresi ve karar günlüğü

- **Tarih:** 2026-12-05
- **İncelenen:** `docs/superpowers/specs/2026-12-05-motivasyon-ve-merak-design.md` (ilk taslak, commit `7943a9de`)
- **Yöntem:** Beş bakış açısı, her biri ayrı bir alt ajan. İncelemeciler birbirinin raporunu görmedi.

| Kısaltma | Bakış açısı |
|---|---|
| PSY | Çocuk gelişim psikoloğu (`edu-review-child-psychologist` skill'i, panel kütüphanesinde sayfası doğrulanmış atıflar) |
| OGR | Sınıf öğretmeni ve pedagog |
| OYN | Çocuk oyun tasarımcısı |
| UX | Çocuk UX ve erişilebilirlik uzmanı |
| VEL | İki çocuklu veli (6 ve 9 yaş, ortak tablet) |

Bu raporlar yapay zekâ ön taramasıdır, gerçek uzman değerlendirmesinin yerini tutmaz. Gerçek bir uzmana sorulacak sorular §4'te listelenmiştir.

Kod ve içerikle ilgili iddialar elle doğrulandı:
- `vo.genel.yildiz_3` "Üç yıldızın hepsi senin!" diyor.
- Çözüm gösterildikten sonra da övgü çalıyor (`mini_game.gd:128-129`).
- Hareket azaltılınca `bilge_corner.gd` `cheer()` hiçbir şey yapmıyor.
- Ünite boyları 1–13 durak arasında değişiyor.
- Aynı öğrenme çıktısı birden çok durakta tekrar ediyor.

---

## 1. Uzlaşılan noktalar

Bu noktalarda en az üç incelemeci bağımsız olarak aynı sonuca vardı.

1. **Bilge'nin balonu gelecekteki ödülü göstermemeli** (PSY-M-01, OYN-02, UX-07, VEL-05). Bugünkü taslakta balon sıradaki yapıyı gösteriyor. Bu hem S2'deki "silüet yok" kararıyla çelişiyor hem de beklenen ödülü ve "Bilge için yap" bağını kuruyor. Balon yalnızca çocuğun hemen yapabileceği bir şeyi göstermeli.
2. **Yapım alanı "az kaldı" göstergesine dönüşmemeli** (PSY-M-04, VEL-01, OYN-09, UX S2). Ünite bölümü bayrakla başlayıp yapım alanıyla bitiyor; bu fiilen bir ilerleme çubuğu. Yapım alanı yalnızca o anki ünitede, vurgusuz görünmeli. Ön uyarıdan sonra ve oturum sonunda hiç anılmamalı.
3. **Sınıf değişince yapılar kaybolmamalı** (PSY-M-10, OYN-07, VEL-04; OGR "olursa iyi olur"). Çocuğun emeği bir kayıp gibi silinmemeli.
4. **Ünite sonunda ödüller üst üste binmemeli** (PSY-M-06, OYN-08). Yıldız, çıkartma, yapı ve süs aynı anda geliyor. Süs sonuç ekranından çıkmalı; çocuk onu Ağaç Evi'nde sessizce bulmalı.
5. **"Bilge yanılıyor" turu yıldıza dokunmamalı. ✓/✗ yargısı ustalığa ve yıldıza sayılmamalı** (PSY-M-02, OGR-04, OYN-03). Yargı yazı-tura şansında, ve konuyu bilen çocuk son turda yıldız kaybedebilir.
6. **Bilge ipucunda, girişte ve çözümde asla yanılmamalı. Deneme modu görsel olarak ayrı olmalı** (PSY-M-05, OGR-03).
7. **"Bilge yanılıyor" seyrek olmalı** (PSY-M-05, OGR-10, OYN-03). Önerilen ustalık eşiğiyle güçlü çocukta neredeyse her durak böyle biterdi.
8. **Dokununca kesilen anlatım daraltılmalı** (UX-01, OGR-06, PSY-M-08). Dürtüsel ya da okuma öncesi çocuk yönergeyi kesip tahmin eder ve ipucu adımlarını atlayabilir.
9. **Oturum sonunda "yarın" sözü olmamalı. Gün ortasında "uyku" denmemeli** (PSY-M-07, OGR-11, VEL-06, UX-05).
10. **Ön uyarı tutulamayacak bir söz vermemeli. Uyarıdan sonra çocuk bir durağın ortasında kesilmemeli** (PSY-M-03, UX-04, VEL-02).
11. **Bilgilendirici övgü yardımlı turda çalmamalı** (PSY-M-09, OGR-05). Çözüm gösterildikten sonra "Heceleri birleştirdin!" demek gerçeğe aykırı olur.

## 2. Çelişkiler ve verilen kararlar

| Konu | Görüşler | Karar | Gerekçe |
|---|---|---|---|
| **"Bilge yanılıyor"un biçimi** | UX ✓/✗ düğmelerini ayrıntılı tasarladı (yüzler, mavi/turuncu, 160 px). OYN düğmelerin kalkmasını, çocuğun doğrudan düzeltmesini istedi. OGR yargının kalıp sayılmamasını istedi. PSY yıldıza girmemesini istedi. | **Yargı adımı kalkar. Pilotta Bilge her zaman yanılır; çocuk hatayı doğrudan, şablonun kendi etkileşimiyle düzeltir.** | Yazı-tura sorunu, yıldız kaybı, ✗'in "kapat" sanılması ve "Bilge yanlışına doğru dersen ne olur" belirsizliği birlikte ortadan kalkar. Her seferinde yanılması öngörülebilir, ama mizah Bilge'nin tonundan ve animasyonundan gelir. UX'in renk ve ikon ilkeleri düzeltme ekranında geçerli kalır. |
| **Bilge'nin hatası saçma mı, tipik mi?** | OYN: hataların çoğu gülünç olsun (balığı "uçanlar"a koymak). OGR: çocukların tipik hatası olsun (bir eksik saymak, onluğu unutmak), saçma olmasın. | **Tipik hata.** | Pedagojik değer hata çözümlemesinden gelir ve OGR'nin gösterdiği program adımlarına ("kontrol et, tutarlılığı söyle") bağlanır. Mizahı Bilge'nin tepkisi taşır. |
| **"Bilge yanılıyor"un kapsamı** | Taslak: `listen_find`, `count_choose`, `sort_bins`, `drag_match`, bütün dersler. OGR-02: Hayat Bilgisi'nde sağlık, güvenlik ve değer konusunda yanlış davranışı örneklemek rol modeli olarak zararlı. | **Yalnızca Matematik ve Fen Bilimleri.** Hayat Bilgisi, Türkçe değer temaları ve `scenario` ile `story` şablonları hiç kullanılmaz. Şablonlar: `count_choose`, `balloon_pop`, `balance`, `sort_bins` (yalnızca Fen Bilimleri madde hâlleri). | OGR-02. |
| **Ön uyarıdan sonra ne olur** | VEL-02 ve UX-04: uyarılan durak bitince oturum kapansın, sınırdan erken bitmek kuralı bozmaz. PSY-M-03: eşik geniş paylı olsun, söz vermeyen bir cümle kullanılsın. Taslak: uyarıdan sonra yeni durak başlayabilir. | **Sahibe soruluyor (yeni S12).** Önerilen seçim: uyarılan durak son durak olsun, ardından yumuşak kapanış gelsin. Kalan dakikalar sayaçta kalır, sınır uzamaz. | İki seçenek de kurallara uyuyor. Seçim, velinin "20 dakika" ayarını nasıl anladığına dayanıyor; bu bir ürün kararı. |
| **Süre durağın ortasında dolarsa** | VEL: ertesi gün kaldığı turdan devam etsin. Bugünkü kural: yalnızca ustalık kaydedilir, durak baştan başlar. | **Bu sürümde değişmez.** Oturum sonu "Yaptıkların saklandı" der. Kaldığı yerden devam etme sonraki aday işlere yazıldı. | Turdan devam için yarım durak durumunun kayda girmesi gerekir. Uyarı eşiği bu durumu zaten nadir kılar. |
| **İkinci açık durak (S10)** | VEL istiyor. OGR karşı çıkıyor: 1. sınıf Türkçe ses sırası ve Matematik'teki önkoşul zinciri MEB sırasını izliyor. PSY: küçük seçimler düşünülebilir. | **Değişmez.** | OGR'nin müfredat gerekçesi. Dört bölge paralel olduğu için çocuğun dersler arasında zaten seçimi var. |
| **Sınıf değişince ada (S3)** | PSY, OYN ve VEL: önceki yapılar kalsın. OYN: yeni sınıf yapıyı büyütsün. OGR: bugünkü sınıf gösterilsin, önceki kalırsa iyi olur. | **Önceki sınıfların yapıları adada kalır.** Aynı temanın yeni sınıftaki ünitesi yapıya bir ek parça ekler (bayrak, renkli ışık gibi), tamamen yeni bir yapı gelmez. Ek parçanın maliyeti M2 planında ayrıca değerlendirilir. | Kayıp dili olmamalı. Yapılar temaya göre sınıflar arasında paylaşılıyor (OGR-08). |
| **Varsayılan süre sınırı (S9)** | VEL: cihaz için bir kez sorulsun, ortak olduğu yazılsın, öneri 20 dk, "Sınırsız" suçluluksuz seçilebilsin. OGR: 1. sınıf için 15 dk, 2 ve 3. sınıf için 20 dk. PSY: "Sınırsız" önceden seçili gelmesin. | **İlk profil kurulurken veliye sorulur. Önceden seçili seçenek yoktur. Öneri olarak en küçük profilin sınıfına göre 15 ya da 20 dk görünür.** Sürenin bütün çocuklar için ortak olduğu açıkça yazılır. "Sınırsız" da seçilebilir. | Üç görüşün birleşimi. Sınır cihaz başına olduğu için sınıfa göre ayrı sınır olamaz. |
| **Oturum sonu görseli** | PSY ve OGR: gece görseli yerine nötr bir dinlenme sahnesi. VEL: gündüz dinlenen Bilge daha tutarlı. OYN: `sleepy` pozu. Taslak: gece görseli kalsın. | **Gündüz dinlenme sahnesi.** Bilge Ağaç Evi'nde dinlenir. Yeni görsel gerekir (1 adet). | Dört görüş aynı yönde. |
| **Ağaç Evi kataloğu** | Taslak: en az 28 süs. OYN-06: 28 süs tek odaya sığmaz; üç sınıfta toplam 69 ünite var, katalog 2. sınıfta biter. | **Katalog yaklaşık 30 süs olur. Süslere dokunma tepkisi gelir. Odanın sığası M2'de çözülür (küçültme ya da duvar rafları).** Katalog bitince süs gelmez, yapılar devam eder. | Uzun kuyruğu yapılar taşır, süs taşımaz. |
| **Uzun ünitede ikinci yapı** | OGR-13: 1. sınıf Türkçe ünitesinde 13 durak var; yapı en seyrek, sıkılmanın en çok olduğu patikada geliyor. OYN ve PSY: yapı tahta tahta büyümesin. | **Sahibe soruluyor (yeni S13).** Önerilen seçim: 8 ve daha fazla duraklı ünitede, içerikteki ses grubu sınırında ikinci bir yapı. | Tahta tahta büyüme yasak, ama ayrı ve tamamlanmış bir ikinci yapı ilerleme çubuğu değildir. |

## 3. Reddedilen ya da ertelenen öneriler

| Öneri | Kaynak | Karar | Gerekçe |
|---|---|---|---|
| Bilge'nin hatalarının çoğu gülünç olsun | OYN-03 | Reddedildi | §2'deki gibi tipik hata seçildi. |
| Bilge doğru yaptığında çocuk kanadına dokunup "çak" yapsın | OYN-03 | Reddedildi | Pilotta Bilge hep yanılıyor. |
| ✓/✗ düğmelerinin ayrıntılı tasarımı | UX-08 | Konusu kalmadı | Yargı adımı kalktı. Renk, ikon ve seslendirme ilkeleri düzeltme ekranına uygulanır. |
| Kaldığı turdan devam etme | VEL S7 | Ertelendi (Katman 4) | §2. |
| İkinci açık durak | VEL S10 | Reddedildi | §2, OGR. |
| Ağaç Evi'ne ikinci alan (balkon) | OYN-06 | Ertelendi | Önce oda sığası çözülür. |
| Arka plan oyuncakları (balon, meyve sayma) | OYN fikir 3 | Ertelendi (Katman 4, gözlemle) | Ucuz, ama durak seçerken dikkat dağıtabilir (OYN'nin kendi riski, UX-07 "tek hareketli öğe" kuralı). Önce gözlem yapılır. |
| Ünite sonuna ayrı mini oyuncak sahnesi | Taslak, Katman 4 | Ertelendi | Beş inceleme de ertelemeyi destekliyor. |
| Birine sor ayrı bir sistem olsun | Taslak | Değişti | OGR-12 ve VEL: mevcut ev etkinlikleriyle birleşsin, seslendirilsin, aile sohbeti olsun, oturum sonuna bağlansın. Katman 4'te kaldı. |
| 1. sınıfta "Bilge yanılıyor" (yalnızca gülünç hatalarla) | OYN S11 | Reddedildi | PSY, OGR, UX ve VEL 1. sınıfa karşı. |

## 4. Gerçek uzmana sorulacak sorular
- **Psikolog:** 7–8 yaşındaki bir çocuk, bilerek yanılan bir rehber karakteri nasıl yaşar? Bu, pilotta gözlemle sınanmalı.
- **Öğretmen:** Yapılara eklenecek tek cümlelik "ne işe yarar" bilgileri ve Atatürk temalı ünitelerin yapıları gözden geçirilmeli.
- **UX:** Okuma öncesi çocuklarla "dokununca kesilme" eşikleri (1 sn, 300 ms) sınanmalı.

## 5. İnceleme kimlikleri ve spec'teki karşılıkları

| Kimlik | Spec'teki yeri |
|---|---|
| UX-01, OGR-06, PSY-M-08 | R1 |
| UX-02 | R2 |
| OGR-05, PSY-M-09 | R3 |
| UX-03 | R4, R11 |
| OGR-07 | R5 |
| PSY-M-03, UX-04, VEL-02 | R6, S12 |
| PSY-M-07, OGR-11, VEL-06, UX-05 | R7 |
| UX-11 | R8 |
| OYN-01 | R11 |
| VEL-03, VEL-06, UX-10 | Katman 1b (veli tarafı) |
| PSY-M-04, VEL-01, OYN-05, OYN-07, OYN-08, OYN-09, OYN-10, OGR-08, OGR-13, UX-06, UX-07 | Katman 2 |
| OYN-04, OYN-06 | Oyuncak sözlüğü, Ağaç Evi |
| PSY-M-02, PSY-M-05, OGR-01–04, OGR-10, OYN-03 | B1 |
| PSY-M-01, OYN-02, VEL-05 | B2 |
| OGR-09, OGR-12 | Katman 4 |
| UX-09 | §5 Gözlem |
| VEL-07 | §1.4 (kardeş karşılaştırması yok) |
| VEL-08 | §6 (mağaza metni) |
