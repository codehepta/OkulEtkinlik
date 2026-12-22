# Bilgi Adası — Bulmaca Koyu (Spec taslağı)

- **Tarih:** 2026-12-22 · **Revizyon:** 1
- **Durum:** Taslak. Sahip onayı bekliyor; §11'deki açık sorular yanıtlanmadan ve gözlem yapılmadan geliştirme başlamaz.
- **Ana spec:** `docs/superpowers/specs/2026-10-04-bilgi-adasi-design.md`. Orada değişecek yerler §10'da.
- **İlgili:** `docs/superpowers/specs/2026-12-05-motivasyon-ve-merak-design.md` (ödül ve merak ilkeleri), `docs/gozlem-protokolu.md`.

---

## 1. Amaç

### 1.1 Ne ve neden
Bulmaca Koyu, haritada ana adanın yanında duran küçük bir adadır. Çocuk burada ders dışı, süresiz düşünme oyunları oynar: hatırlama, kural bulma, yol planlama, küp sayma, işaret çözme.

İki nedeni var:
1. **Çeşitlilik.** Derslerin mekaniği tanıdık hâle geliyor. Başka türden bir düşünme, "sıkıldım, başka oyun açayım" anına bir cevap olabilir. Bu bir varsayımdır; gözlemle sınanır (§9).
2. **Ücretsiz erişim.** Bu tür oyunlar mağazada çoğunlukla abonelikle ve yarış diliyle sunuluyor. Bizdeki sürüm ücretsiz, süresiz ve her çocuğa açık olur.

### 1.2 Ne değil
- **Sınav hazırlığı değil.** Uygulamada, mağazada ve tanıtımda BİLSEM ya da başka bir sınavın adı geçmez.
- **Zekâ ölçümü değil.** Puan, seviye, yüzdelik ya da "zekâ yaşı" ne çocuğa ne veliye gösterilir.
- **Zekâ geliştirme vaadi değil.** "Zekâyı artırır", "dikkati güçlendirir", "okul başarısını yükseltir" denmez (§2).
- **Ders ödülü değil.** Koy, ders bitirince açılmaz. Öğrenme bedel, bulmaca ödül olursa dersin değeri düşer (motivasyon spec'i §1.3, ilke 4).

### 1.3 Başarı ölçütü
- Çocuk kuralı, yetişkin yardımı olmadan sesli yönergeden ve ilk bulmacadan anlar.
- Takılan çocuk ipucuyla ilerler; bulmacayı bırakıp "yapamıyorum" demez.
- Koy, derslerin yerini almaz: gözlemde çocuk ikisi arasında kendi isteğiyle gidip gelir.
- Süre dolduğunda kolayca bırakır. Oturum süresinin uzaması başarı sayılmaz.

### 1.4 Değişmeyen sınırlar
Motivasyon spec'i §1.4 aynen geçerlidir: süre baskısı, geri sayım, can, ceza, şans mekaniği, seri, sıralama, kardeş karşılaştırması, ağ isteği yok. Günlük süre sınırı koyda da işler.

---

## 2. Dayanak ve söyleyebileceklerimiz

Kaynaklar 2026-12-22'de tarandı. Çoğunun özeti ya da ilgili bölümü okundu, tam metni değil.

| Konu | Bulgu | Tasarıma etkisi |
|---|---|---|
| Bellek alıştırması | Alıştırılan türden görevlerde gelişme olur; aktif kontrol gruplu çalışmalarda zekâya ve okul başarısına aktarım sıfıra yakındır ([Melby-Lervåg ve ark. 2016](https://pmc.ncbi.nlm.nih.gov/articles/PMC4968033), [Sala ve Gobet 2020](https://researchonline.lse.ac.uk/id/eprint/103311/)). | Fayda vaadi yok. Koy eğlence ve çeşitlilik için vardır. |
| Uzamsal beceri | Alıştırmayla gelişir ([Uttal ve ark. 2013](https://groups.psych.northwestern.edu/uttal/vittae/documents/Themalleabilityofspatialskillsametaanalysisoftrainingstudies.pdf)); Matematik'e küçük-orta bir etkisi bulundu (g = 0,28), ama elle tutulan malzeme ekrandan daha etkiliydi ([Hawes ve ark. 2022](https://openresearch.surrey.ac.uk/esploro/outputs/journalArticle/Effects-of-Spatial-Training-on-Mathematics/99783428802346)). | Küp Kulesi yer almaya değer; yanına veli bölümünde gerçek küplerle yapılacak bir "Evde" etkinliği konur. |
| Bellek genişliği | İtalya'da 228 öğrencide uzamsal sıra belleği ortalaması 6–7 yaşta yaklaşık 4, 8 yaşta yaklaşık 5 öğe ([D'Aurizio ve ark. 2023](https://pmc.ncbi.nlm.nih.gov/articles/PMC9936130)). Görev bizimkiyle aynı değildir; Türkiye normu değildir. | Kim Nerede? 2 evle başlar, 5 evi geçmez. |
| Abartılı vaat | ABD'de Lumosity'nin yapımcısı, okul başarısı dahil fayda vaatleri nedeniyle 2 milyon dolar ödeyerek uzlaştı ([FTC 2016](https://ftc.gov/news-events/press-releases/2016/01/lumosity-pay-2-million-settle-ftc-deceptive-advertising-charges)). Türkiye'deki reklam kuralları araştırılmadı. | Vaat dili yasak listesi aşağıda. |
| MEB programı | Resmî "Zekâ Oyunları" modülü **ortaokul** içindir ([2026 modülü](https://tymm.meb.gov.tr/ogretim-programlari/ortaokul-oyun-ve-oyun-etkinlikleri-dersi-zeka-oyunlari/18)); 1–3. sınıf için böyle bir program bulunamadı. | Öğrenme çıktısı kodu yazılmaz, müfredat uyumu söylenmez. |

Kural bulma, işaret çözme ve yol planlama oyunları için ayrıca kaynak taranmadı; bunlar için de iddia kurulmaz.

- **Söylenebilir:** "Düşünme oyunları. Süre yok, puan yok."
- **Söylenmez:** "zekâyı geliştirir", "dikkati güçlendirir", "okul başarısını artırır", "bilimsel olarak kanıtlanmış", "MEB müfredatına uygun" (koy için), "sınava hazırlar".

---

## 3. Yaklaşımlar

| | Yaklaşım | Artısı | Eksisi |
|---|---|---|---|
| **A (önerilen)** | **Ayrı küçük ada.** Kendi içerik dosyaları ve kendi ilerlemesi olur; ders çalıştırıcısının ipucu, ses ve süre davranışını kullanır. | Ders ve bulmaca ayrı kalır. Müfredat kuralı bozulmaz. İstenirse veli kapatır. | Yeni bir ekran ve harita öğesi gerekir. |
| B | **Beşinci ders bölgesi:** patika, duraklar, yıldız. | En az yeni kod. | Durak doğrulanmış bir öğrenme çıktısı ister; bizde yok, uyduramayız. Yıldız ve kilit, oyunu ölçülen bir derse çevirir. Ana adada boş yer yok. |
| C | **Derslerin arasına serpmek:** her birkaç durakta bir bulmaca. | Sıkılmaya tam yerinde dokunur. | Dersin akışını böler ve "önce ders, sonra oyun" pazarlığına kayar. Çocuk seçemez. |

Öneri A'dır. Seçim sahibindir (K1).

---

## 4. Çocuğun gördüğü

### 4.1 Haritada
```
┌──────────────────────────────────────────────────────┐
│ (↻)      Sayı Ormanı          Harf Vadisi     (▣)(🐱)│
│                   Bilge'nin Ağaç Evi                 │
│          Hayat Kasabası      Keşif Lab.              │
│ (balon)                                   ╭───────╮  │
│                                           │ Bulmaca│ │
│                                           ╰─ Koyu ─╯ │
└──────────────────────────────────────────────────────┘
```
- Ana ada görseli değişmez. Koy, sağ alttaki denize konan ayrı bir görseldir (`map.bulmaca_koyu`).
- 1920×1080 ekranda orada yaklaşık 320×249 px boş deniz var (mağaza karesinden ölçüldü). 4:3 ekranda daha geniştir. Sol alt köşe Bilge'nin istek balonuna ayrılmıştır.
- Rozet dardır: "Bulmaca Koyu" yazısı gerekirse iki satır olur. Dokunma alanı en az 128×128 px'tir ve Keşif Laboratuvarı'nın alanının üstünde kalır.
- Koy ilk günden, bütün sınıflarda açıktır. Kilit, "yeni" rozeti ya da sayaç yoktur.
- Bilge'nin istek balonu çocuğu koya **göndermez**; dersin önüne geçmesin.

### 4.2 Koyun içi
- Tek ekran: her oyun, sahnede duran bir nesnedir (kapılı küçük evler, dokuma tezgâhı, kayık…). Nesneye dokununca oyunun adı okunur ve oyun açılır.
- Seviye, yıldız, tamamlanma oranı ya da kilit görünmez.
- Oyun sayısı arttıkça ekran kaymaz: en çok 6 nesne sığacak biçimde çizilir.

### 4.3 Bir ziyaret
```
Koy → oyunu seç → Bilge'nin kısa girişi → 3 bulmaca → koya dönüş
```
- Bir ziyaret 3 bulmacadır. Bittiğinde Bilge ne yapıldığını söyleyen bir övgüyle uğurlar ve koy ekranı açılır.
- Koyda eve dönüş düğmesi ve oyunlar eşit görünür. Yeni set kendiliğinden başlamaz, "bir tane daha" denmez.
- Ev düğmesi her an çalışır. Yarım bırakmak kayıp sayılmaz.

### 4.4 Yanlış ve ipucu
- Derslerdeki akış korunur: yumuşak ses → ipucu → çözüm birlikte gösterilir (ana spec §3.3).
- Fark: çözümü gösterilen bulmaca **yeniden sorulmaz**, çünkü cevabı artık bilinir. Onun yerine bir basamak kolayı gelir.
- Bilge'ye dokunmak her zaman bir ipucu verir. Bu, yanlış cevabı olmayan Kayık Yolu için zorunludur, öbür oyunlarda da çalışır. İpucu istemek hiçbir yerde olumsuz işaretlenmez.

### 4.5 Ödül
Yıldız, çıkartma, ada yapısı ve Ağaç Evi süsü **yoktur**. Karşılık bulmacanın kendisindedir: kapı açılıp kedi çıkar, kilim tamamlanıp serilir, kayık limana girer. Beklenen ve somut ödülün içten gelen isteği düşürebildiği bulgusu esas alınır (motivasyon spec'i §1.3, ilke 3).

---

## 5. Oyunlar

Beş oyunun hepsi bizim tasarımımızdır; adları, görselleri ve kuralları bu projeye aittir. Her oyunda **6 basamak** vardır. Basamak numarası yalnızca kodda bulunur.

### 5.1 İlk küme (pilot)

**Kim Nerede?** (`memory_homes`) — hatırlama
- Hayvanlar evlerinin kapısında durur. Çocuk **istediği kadar bakar**, hazır olunca büyük "hazırım" düğmesine dokunur ve kapılar kapanır.
- Bilge sorar: "Kedi hangi evde?" Çocuk eve dokunur. Bir bulmacada 2–3 soru vardır.
- Yanlış kapı açılır, içindeki görünür ve kapanır; yanlış da bilgi verir.
- İpucu: bütün kapılar yeniden açılır, çocuk yine istediği kadar bakar.
- Basamaklar: 2 ev → 3 → 4 → 5 → 4 evde görünür biçimde yer değiştiren bir çift → 5 evde yer değiştiren bir çift. 5 evin üstüne çıkılmaz (§2). Yer değiştirme yavaş oynar; "hareketi azalt" açıksa oklarla gösterilir.

**Eksik Kilim** (`matrix_rug`) — kural bulma
- Kilimin bir karesi eksiktir. Çocuk 3–4 parçadan uyanı seçip yerine koyar.
- Kural satırda ve sütunda işler: şekil, dolgu, adet, yön.
- Basamaklar: 2×2 tek kural → 2×3 tek kural → 3×3 tek kural → 3×3 iki kural → adet değişen → yön değişen.
- Renk tek başına kural olmaz; her renk kendi dolgu deseniyle (düz, çizgili, noktalı) gelir.
- İpucu: kuralı taşıyan satır, sonra sütun parlatılır ve Bilge kuralı söyler.

**Kayık Yolu** (`slide_boat`) — yol planlama
- Kayık, ittiğin yönde bir kayaya ya da kıyıya varana kadar kayar. Amaç limana girmektir.
- **Yanlış hamle yoktur.** Geri al ve baştan başla her zaman açıktır. Hamle sayısı gösterilmez, "en az hamle" istenmez.
- Basamaklar, en kısa çözümün hamle sayısına göredir: 2, 3, 4, 5, 6, 7. Alan 4×4'ten 6×6'ya büyür.
- İpucu: bulunulan yerden sonraki doğru yön gösterilir. Limana artık ulaşılamıyorsa önce geri alma önerilir.
- `grid` şablonunun yol kipinden farkı: orada kare kare program kurulur, burada kayma kuralıyla ileriyi görmek gerekir.

### 5.2 İkinci küme (gözlemden sonra)

**Küp Kulesi** (`cube_tower`) — uzamsal düşünme
- Kil küplerden bir yapı görünür: "Bu kulede kaç küp var?" Son basamaklarda soru "Yukarıdan bakınca hangisi?" olur.
- Adil olması için iki kural: küpler havada durmaz ve her sütunun üst yüzü görünür. Böylece saklanan küp sayısı tek biçimde bulunur. Bilge "Arkada saklanan küpler de var" der.
- İpucu katları ayırır; çözüm küpleri mevcut `vo.sayi.*` satırlarıyla tek tek sayar. En çok 12 küp.
- Veli panelinin Evde bölümüne eşlik eden bir öneri eklenir: aynı kuleyi gerçek küplerle kurmak (§2).

**Gizli İşaretler** (`secret_signs`) — işaret çözme
- Her işaret bir nesnenin yerine geçer. Çocuk anahtara bakıp işaret dizisini nesnelere çevirir.
- Son basamaklarda anahtarda bir işaret eksiktir; anlamı iki örnekten çıkarılır.
- Harf ve rakam kullanılmaz; okuma bilmeyen çocuk da oynar.

### 5.3 Neden bu sıra
İlk üçü birbirine en az benzeyen üç düşünme türüdür ve en az yeni görseli ister: Kim Nerede? eldeki hayvan görsellerini, Eksik Kilim ve Kayık Yolu büyük ölçüde kodla çizimi kullanır. Küp Kulesi'nin izometrik çizimi ve Gizli İşaretler'in dengesi daha çok iş ister.

---

## 6. Zorluk

- **Başlangıç basamağı:** 1. sınıf 1, 2. sınıf 2, 3. sınıf 3. Her oyun kendi basamağını tutar.
- **Yukarı:** art arda 2 bulmaca ipucusuz ve ilk denemede çözülürse bir basamak artar.
- **Aşağı:** çözüm gösterilirse bir basamak iner.
- **Arada:** değişmez. Değişiklik bir sonraki bulmacada, ziyaret bitmeden işler.
- Kayık Yolu'nda "ilk denemede" yerine "ipucu istemeden" ölçütü kullanılır.
- Basamak değişimi çocuğa ya da veliye bildirilmez.
- Aynı basamakta görülmemiş bulmaca önce gelir; hepsi görüldüyse en eski görülen gelir.
- Eşikler `scripts/core/` altında tek bir ayar dosyasında durur. Müfredattaki ustalık (`Mastery`) ve Leitner kullanılmaz.

---

## 7. Veli tarafı

- **Ses ve ekran** bölümünde "Bulmaca Koyu" aç/kapa seçeneği olur. Varsayılan açıktır, cihaz geneldir. Kapalıyken koy haritada hiç görünmez.
- "Bugün ne yaptı" satırına yalnızca oynandığı yazılır: "Bulmaca Koyu'nda Eksik Kilim oynadı."
- Puan, basamak, doğru sayısı ya da başka çocukla karşılaştırma gösterilmez. Kısa bir açıklama durur: "Bu oyunlar eğlence içindir; zekâ ya da yetenek ölçmez."

---

## 8. Teknik tasarım

### 8.1 İçerik
- Dosyalar `content/puzzles/<oyun>.json`. Ünite yükleyicisi yalnızca `g<1-3>/<ders>/uNN.json` yollarını okuduğu için karışmaz.
```json
{
  "game": "matrix_rug",
  "puzzles": [
    { "id": "bulmaca.matrix_rug.s3.p02", "step": 3, "voice": "vo.bulmaca.matrix_rug.soru", "params": {} }
  ]
}
```
- `outcomes` alanı **bilerek yoktur**; doğrulayıcı bu dosyalarda görürse hata verir. Eksik Kilim örüntüye, Kayık Yolu yön bulmaya yakın olsa da öğrenme çıktısı kodu yazılmaz.
- Pilot: 3 oyun × 6 basamak × 6 bulmaca = **108 bulmaca**.
- Bulmacalar oyun sırasında üretilmez. `tools/puzzles/` altındaki bir araç adayları sabit tohumla üretir, çözücüyle denetler, insan gözden geçirir ve JSON commit edilir. Böylece her çocuk denetlenmiş bulmacayı görür.

### 8.2 Doğrulama
`ContentValidator` ünite denetimi değişmez; yanına ayrı bir bulmaca denetimi gelir. Çözücüler `scripts/core/` altında, sahnesiz ve testlidir.

| Oyun | Denetim |
|---|---|
| Kim Nerede? | Hayvanlar farklı, sorular evlerdekilerden, yer değiştirme sonrası cevap doğru |
| Eksik Kilim | Bildirilen kurallara uyan tek seçenek var; seçenekler yalnızca renkle ayrılmıyor |
| Kayık Yolu | Genişlik öncelikli arama çözüm buluyor; en kısa yol basamağa uyuyor |
| Küp Kulesi | Havada küp yok, her sütunun üstü görünüyor, ≤ 12 küp |
| Gizli İşaretler | Eksik işaretin tek anlamı var |

### 8.3 Oynatma
- Oyunlar mevcut `MiniGame` sözleşmesini uygular ve `TemplateRegistry`'ye eklenir. Ders içeriğinde bu şablonların kullanılması doğrulayıcıda hatadır.
- Çalıştırma, Tekrar Bulutu'nda olduğu gibi sanal bir düğümle yapılır. İpucu, ses kesme, mola uyarısı ve süre dolması derslerle **aynı koddan** gelir; davranış kopyalanmaz.
- Derslerden üç farkı vardır: sıradaki bulmaca basamağa göre o anda seçilir, çözülen bulmaca yeniden sıraya girmez, bitişte sonuç ekranı yerine koya dönülür.
- `lesson_runner.gd` şimdiden 742 satırdır. Bu üç farkın dosyaya koşullarla eklenmesi yerine kipin ayrılması beklenir; biçimi uygulama planında kararlaştırılır.
- `MiniGame`'e "çocuk ipucu istedi" yolu eklenir (Bilge'ye dokunma). Derslerde davranış değişmez.

### 8.4 Kayıt
Profile tek alan eklenir, eksikse varsayılanla dolar:
```json
"puzzles": { "matrix_rug": { "step": 3, "streak": 1, "last_day": 0, "seen": ["bulmaca.matrix_rug.s3.p02"] } }
```
`streak` yalnızca basamak kuralının art arda doğru sayacıdır (0–1); gün serisi değildir ve hiçbir yerde gösterilmez. Yıldız, ustalık, çıkartma, yapı ve süs kayıtlarına yazılmaz. Dışa ve içe aktarma bu alanı taşır. Ayar: `settings.puzzles_enabled` (varsayılan `true`).

### 8.5 Süre
- Koyda geçen süre günlük sınıra sayılır.
- Mola uyarısı 3 bulmaca için derstekinden ayrı bir tahmin kullanır; süresiz bulmaca bir ders turundan uzun sürebilir.
- Süre bulmacanın ortasında dolarsa o bulmaca bitirilir, sonra oturum kapanır.
- Oturum sonunda, o gün yalnızca bulmaca oynandıysa yeni bir satır çalar: "Bugün bulmaca çözdün!"

### 8.6 Asset ihtiyacı (pilot)
| Tür | Yaklaşık | Not |
|---|---|---|
| Görsel | 6–8 | Harita adacığı, bölge ikonu, koy arka planı, ev (açık ve kapalı kapı), kayık, liman, kaya. Kilim ve ızgara kodla çizilir; hayvanlar eldedir. |
| Ses | 40–50 satır | Bölge ve oyun adları, girişler, sorular (hayvan başına bir satır), ipuçları, övgüler, oturum sonu |
| Müzik | 1 | Yeni parça gelene kadar mevcut `music.menu` çalar |

Görselsiz de çalışır (yer tutucu, cihaz sesi). Parti dosyaları uygulama sırasında yazılır; **üretim yalnızca Emrah'ın açık onayıyla başlar.**

### 8.7 Test
Çözücüler ve basamak kuralı için birim testleri; bütün bulmacaları gezen içerik testi; her oyun için doğru, yanlış, ipucu ve çözüm yolunu oynayan test; koy → 3 bulmaca → koy akışı; süre dolması; koyu kapatma ayarı; yıldız ve ustalık kaydının değişmediğini gösteren test; haritada 16:9, 16:10, 4:3 ve 20:9'da çakışma testi.

---

## 9. Aşamalar

| Aşama | İş | Geçiş koşulu |
|---|---|---|
| B0 | Mevcut sürümle çocuk gözlemi (`docs/gozlem-protokolu.md`) | Sıkılma hâlâ görülüyor mu, nerede? |
| B1 | Kâğıt ya da taslak denemesi: üç oyunun kuralını 2–3 çocuk anlıyor mu? | Kuralı anlaşılmayan oyun değişir ya da çıkar |
| B2 | Koy, çalıştırma kipi ve **Eksik Kilim** | Baştan sona bir oyun |
| B3 | **Kim Nerede?** ve **Kayık Yolu**, asset partileri, veli ayarı | Pilot sürüm |
| B4 | Pilot gözlemi | Koy derslerin yerini alıyor mu, hangi oyun seviliyor? |
| B5 | **Küp Kulesi** ve **Gizli İşaretler** ya da pilotun düzeltilmesi | B4 sonucu |

B0, sıkılmanın kaynağını başka yerde gösterirse (örneğin ses temposu) bu tasarım bekler.

---

## 10. Ana spec'te değişecekler (onaydan sonra)
- §1.4 madde 2: çıktı şartı ders durakları için geçerlidir; Bulmaca Koyu istisnadır ve müfredat uyumu iddiasına girmez.
- §3.1: haritaya Bulmaca Koyu eklenir.
- §3.6: veli ayarı.
- §3.7: beş şablon, "yalnızca Bulmaca Koyu" notuyla.
- §4.3 ve §4.7: `content/puzzles/` ve profil alanı.
- Mağaza ve site metni: "öğrenme çıktılarına bağlı etkinlikler" cümlesi yalnızca dersleri anlatacak biçimde kalır; koy ayrı bir cümleyle, faydası hakkında iddiasız anlatılır.

---

## 11. Açık sorular (sahip kararı)

| # | Soru | Öneri |
|---|---|---|
| K1 | Yaklaşım A mı, B mi, C mi? | **A**, ayrı küçük ada |
| K2 | Ad: Bulmaca Koyu, Bilmece Adacığı ya da başka? | **Bulmaca Koyu.** "Zekâ" sözcüğü kullanılmaz; çocuğa ölçülüyormuş hissi verebilir |
| K3 | Pilot üç oyun: Eksik Kilim, Kim Nerede?, Kayık Yolu uygun mu? | **Evet** |
| K4 | Koyda ödül hiç olmasın mı? | **Olmasın.** Gözlem eksikliğini gösterirse yeniden bakılır |
| K5 | Koy hep açık mı, günde bir set mi, dersten sonra mı? | **Hep açık.** Günlük süre sınırı ve veli ayarı yeter |
| K6 | Geliştirme gözlemden önce mi, sonra mı? | **Sonra** (B0) |

## 12. Riskler
| Risk | Önlem |
|---|---|
| Çocuk yalnızca koyda oynar, dersleri bırakır | Balon koya göndermez, veli kapatabilir, B4'te özellikle bakılır |
| Veli bunu zekâ testi sanır | Panelde açık cümle; hiçbir yerde puan yok |
| Kural sesle anlatılamıyor | İlk basamaklar kuralı göstererek öğretir; B1 denemesi |
| Kapsam büyür | Beşten fazla oyun bu spec'in dışındadır; ikinci küme gözleme bağlıdır |
| Harita kalabalıklaşır | Tek küçük ada, rozet ve sayaç yok; çakışma testi |
