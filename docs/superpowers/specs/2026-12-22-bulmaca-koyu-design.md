# Bilgi Adası — Bulmaca Koyu (Spec)

- **Tarih:** 2026-12-22 · **Revizyon:** 4 (olay fırtınası işlendi, 2026-12-23; K1–K6 ve ses kararı değişmedi; günlük §13 ve §14'te)
- **Durum:** Tasarım onaylandı (Emrah, 2026-12-23; kararlar §11'de). Oyun kodu gözlemden (B0) ve kâğıt denemesinden (B1) sonra başlar.
- **Planlar:** `docs/superpowers/plans/2026-12-23-bulmaca-koyu-*.md` (sırayla: b1-kagit, b2-kayik, b3a-kilim, b3b-evler-veli)
- **Ana spec:** `docs/superpowers/specs/2026-10-04-bilgi-adasi-design.md`. Orada değişecek yerler §10'da.
- **İlgili:** `docs/superpowers/specs/2026-12-05-motivasyon-ve-merak-design.md` (ödül ve merak ilkeleri), `docs/gozlem-protokolu.md`.

---

## 1. Amaç

### 1.1 Ne ve neden
Bulmaca Koyu, haritada ana adanın yanında duran küçük bir adadır. Çocuk burada ders dışı, süresiz düşünme oyunları oynar: hatırlama, kural bulma, yol planlama, küp sayma.

İki nedeni var:
1. **Çeşitlilik.** Derslerin mekaniği tanıdık hâle geliyor. Başka türden bir düşünme, "sıkıldım, başka oyun açayım" anına bir cevap olabilir. Bu bir varsayımdır; gözlemle sınanır (§9).
2. **Ücretsiz erişim.** Bu tür oyunlar mağazada çoğunlukla abonelikle ve yarış diliyle sunuluyor. Bizdeki sürüm ücretsiz, süresiz ve her çocuğa açık olur.

### 1.2 Ne değil
- **Sınav hazırlığı değil.** Uygulamada, mağazada ve tanıtımda BİLSEM ya da başka bir sınavın adı geçmez.
- **Zekâ ölçümü değil.** Puan, seviye, yüzdelik ya da "zekâ yaşı" ne çocuğa ne veliye gösterilir.
- **Zekâ geliştirme vaadi değil.** "Zekâyı artırır", "dikkati güçlendirir", "okul başarısını yükseltir" denmez (§2).
- **Ders ödülü değil.** Koy, ders bitirince açılmaz. Öğrenme bedel, bulmaca ödül olursa dersin değeri düşer (motivasyon spec'i §1.3, ilke 4).

### 1.3 Başarı ölçütü
- Çocuk kuralı, yetişkin yardımı olmadan gösterimden ve ilk bulmacadan anlar.
- 1. sınıf profili ve kapalı medya sesiyle üç oyun da gösterimden kapanışa kadar yetişkinsiz oynanır.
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

Kural bulma ve yol planlama oyunları için ayrıca kaynak taranmadı; bunlar için de iddia kurulmaz.

- **Söylenebilir:** "Düşünme oyunları. Geri sayım yok, puan yok." ("Süre yok" denmez; günlük süre sınırıyla karışır.)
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

Koordinatlar 1920×1080 tabanındadır. Ekran taslakları aynı ölçülerle çizilip bakıldı; taslaklar yer gösterir, son görsel değildir.

### 4.1 Haritada
- Ana ada görseli değişmez. Koy, sağ alttaki denizde **dar ve yüksek** bir nesnedir: küçük kayalıkta çizgili bir deniz feneri, yanında bağlı bir kayık. Altında iki satırlık küçük plaket durur: "Bulmaca Koyu". Plakette ikon yoktur; nesnenin kendisi ikondur.
- Fener ve plaket birlikte en çok **220×330 px**. 16:9 karede sağ kenardan 24 px payla 220 px genişlikte 342 px, 16:10'da 401 px boş deniz ölçüldü. Yatay bir ada ve ders rozetleri boyunda bir rozet buraya sığmaz.
- Konum ekran köşesine değil, ada dikdörtgenine (`island_rect()`) göre hesaplanır ve güvenli alanın içinde kalır. Dokunma alanı Keşif Laboratuvarı'nınkinin üstündedir ve yapı süslerinin kaçınma listesine girer.
- Derslerden farkı biçimiyle anlatılır: suyun üstündedir ve renkli ders rozeti yoktur. Kayık çok yavaş sallanır; "hareketi azalt" açıksa durur. Fener dönmez, parlamaz.
- Koy ilk günden, bütün sınıflarda açıktır. Kilit, "yeni" rozeti ya da sayaç yoktur. Haritada ilk kez görüldüğünde bir kez "Denizde bir bulmaca koyu var" denir, tekrarlanmaz.
- Bilge'nin istek balonu çocuğu koya **göndermez**.

### 4.2 Koyun içi
- Tek ekran, gün batımı ışığında bir koy. Işık, buranın derslerden başka bir yer olduğunu yazısız anlatır.
- Yerleşim 3×2 yuvadır; her yuva 420×380 px'tir ve bütünü dokunma alanıdır (sütunlar x = 310, 770, 1230; satırlar y = 190, 630). Pilotta üçü doludur: evler (310,190), kayık (1230,190), dokuma tezgâhı (770,630). Boş yuvada dokunulmaz manzara durur; kilit ya da silüet olmaz.
- **Dokunulur olduğu** ortak bir işaretle anlaşılır: her oyun nesnesi yuvarlak kil bir kaidenin üstündedir, manzaranın kaidesi yoktur.
- **Ne olduğu** nesnenin kendisinden anlaşılır: kapıda görünen tavşan, bir karesi eksik kilim, kayanın yanındaki kayık. Dokununca oyunun adı okunur ve oyun açılır; ekranda yazılı etiket yoktur.
- Nesneler arka plana gömülmez, ayrı görseldir; yeni oyun gelince arka plan yeniden üretilmez.
- Seviye, tamamlanma ya da "oynandı" işareti görünmez.
- "Hangi oyunu oynayalım?" uygulama açılışı başına bir kez okunur, koya her dönüşte değil.
- Koy açıkken günlük süre dolarsa haritadaki gibi oturum sonuna geçilir.

### 4.3 Bir ziyaret
```
Koy → oyunu seç → kısa giriş → 3 bulmaca → kapanış sahnesi → koy
```
- Bir ziyaret her zaman 3 bulmacadır; kolayı gelen bulmaca da sayılır. Üstte üç mandallı bir ip durur, biten her bulmaca ipe bir parça asar. Çocuk sonu baştan görür.
- **Kapanış sahnesi** (3–4 sn) üç bulmacayı birleştirir:
  - Eksik Kilim: üç kilim odaya serilir, kedi üstüne kıvrılır.
  - Kim Nerede?: sabah olur, bütün hayvanlar kapıya çıkar.
  - Kayık Yolu: üç kayık iskeleye yan yana bağlanır, hayvanlar el sallar.
- Bilge ne yapıldığını söyler. Sahne her seferinde aynıdır, kaydedilmez ve sayılmaz. Oynarken dokunuş yok sayılır; bitince 2 saniye durur, bu sırada dokunulursa bir kez daha oynar, sonra koya dönülür. "Hareketi azalt" açıksa bitmiş hâli durağan görünür.
- Sonra koya dönülür. Yeni set kendiliğinden başlamaz, "bir tane daha" denmez.
- Ev düğmesi kapanış sahnesi dahil her an çalışır: bulmaca → koy → harita. Yarım bırakılan bulmaca görülmüş sayılmaz ve zorluğu etkilemez; yarım ziyaretin mandalları silinir.
- **Mola uyarısıyla başlayan set son settir:** kapanış → "Bugünlük burada duralım." → oturum sonu. Koya dönülmez.

### 4.4 Yanlış ve ipucu
- Derslerdeki akış korunur: yumuşak ses → ipucu → çözüm birlikte gösterilir (ana spec §3.3). Çözümü gösterilen bulmaca yeniden sorulmaz; sonraki bulmaca daha kolay gelir.
- Bilge'nin üstünde 128 px'lik bir **ipucu düğmesi** (mevcut `ui.hint`) durur. Yanlışı olmayan Kayık Yolu için zorunludur, öbür oyunlarda da çalışır. İpucu istemek çocuğa hiçbir yerde olumsuz gösterilmez.
- Üç düzey vardır: ipucu 1 (nereye bakacağını gösterir), ipucu 2 (kuralı **görselle** gösterir), çözüm (birlikte yapılır).
- **Tek yardım düzeyi:** düğme basışı ve yanlış cevap aynı düzeyi ilerletir (düğme bir artırır; 2. yanlış en az 1'e, 3. yanlış 3'e çıkarır). Düzey soru başınadır. Kayıkta, limana yaklaştıran her itişten sonra sıfırlanır: çözüm ancak aynı konumda üçüncü istekte gelir. Sıfırlanma bulmacayı yeniden temiz yapmaz.
- **Takılan çocuğa dürtme:** kayıkta itiş sayısı en kısa yolun 3 katını geçince ya da 20 saniye girdi gelmeyince ipucu düğmesi bulmaca başına bir kez yumuşakça kabarır. Ses, sayaç ve kayıt yoktur; ipucu kendiliğinden açılmaz.
- **Boşa giden dokunuş yol gösterir:** kayıkta tahtaya dokununca oklar, kilimde boş kareye dokununca seçenekler bir kez kabarır; evlerde gündüz eve dokununca hayvan el sallar.
- **Her sesin görsel ikizi vardır:** kayaya varış, liman, uymayan parça, doğru kapı ses olmadan da anlaşılır.
- Koyda ilk yanlışta yönerge yeniden okunmaz.

### 4.5 İlk oynayış
Her oyunun ilk açılışında sayılmayan bir **gösterim** oynar: Bilge bir bulmacayı yaparak gösterir, sonra aynısını çocuk yapar. Okuma gerekmez.
- **Gösterim kimin neye dokunduğunu gösterir:** Bilge'nin işareti düğmenin üstüne gider, düğme ezilir, sonuç görülür, en az 1 saniye durulur. En çok 15 saniye sürer, hiçbir adım sese dayanmaz; yönerge gösterimle aynı anda okunur.
- **Yeni mekanik yeni gösterim ister:** Eksik Kilim'de "parçayı kur" ve Kim Nerede?'de yer değiştirme ilk geldiğinde kendi gösterimi oynar.
- **Yeniden izlenebilir:** bulmaca ekranındaki tekrar dinle düğmesi yönergeyi okur ve gösterimin izleme bölümünü yineler; çocuğun tahtası bozulmaz, dokununca geçilir.
- Çocuğun gösterimdeki turu mandal ipinde sayılmaz; ip gösterim bitince belirir.

### 4.6 Ödül
Yıldız, çıkartma, ada yapısı ve Ağaç Evi süsü **yoktur**. Karşılık bulmacanın kendisinde ve kapanış sahnesindedir (motivasyon spec'i §1.3, ilke 3).

---

## 5. Oyunlar

Oyunların adları, görselleri ve bulmacaları bu projeye aittir. Her oyunda **6 basamak** vardır; basamak numarası yalnızca kodda bulunur. **"Temiz"**, zorluk kuralının (§6) kullandığı gizli ölçüttür.

### 5.1 İlk küme (pilot)

**Kayık Yolu** (`slide_boat`) — yol planlama
- Kayık, itildiği yönde bir kayaya ya da kıyıya varana kadar kayar. **Liman kıyıda bir girintidir:** kayık o sıradan limana doğru kayarsa içine girer ve durur. Böylece "limanın üstünden geçti" durumu hiç oluşmaz.
- Girdi: sağ altta dört yön için 160 px'lik kil ok düğmeleri; tahtada kaydırma da kabul edilir. Hücreye dokunulmaz.
- Tahta en çok 6×6, hücre 130 px. Liman yalnızca sol ya da sağ kıyıda ve orta satırlardadır; üstte mandal ipi, altta ekran sınırı var.
- **Yanlış hamle yoktur.** Geri al hep açıktır; simgesi geriye giden ayak izidir, çünkü dairesel ok bu oyunda "tekrar dinle" demektir. Basılı tutmanın ayrı bir işlevi yoktur: çıkmaz olmadığı için başa dönmek gerekmez ve küçük çocuk düğmeye uzun basabilir. Hamle sayısı gösterilmez.
- **Çıkmaz yoktur:** kayık nereye giderse gitsin limana yol kalan tahtalar kullanılır.
- Basamaklar en kısa çözüme göre: 2, 3, 4, 5, 6, 7 hamle; alan 4×4'ten 6×6'ya büyür.
- İpucu: önce sonraki doğru yön, sonra kayığın o yönde nerede duracağı gösterilir.
- Temiz: ipucusuz ve en kısa yoldan en çok 2 fazla itişle. Ölçümde rastgele iten bir oyuncu bunu 2 hamlelik tahtada %34–41, 4 hamlelikte %10–14, 7 hamlelikte %1–2 başarıyor. Geri dönmeden ama plansız iten oyuncuda oran daha yüksek (2 hamlede %43, 7 hamlede %18); bu yüzden tahtalar gerçek dalı en çok olan üçte birden seçilir. Seçilen 36 tahtada bu oran basamak 1'den 6'ya %37, 26, 14, 23, 5 ve 8'dir (bir önceki yerine dönmeyen itici, kesin hesap).

**Eksik Kilim** (`matrix_rug`) — kural bulma
- Kilimin bir karesi eksiktir; çocuk uyan parçaya dokunur, parça dikişle yerine oturur. Sürükleme gerekmez.
- Kilim 720 px, hücre 240 px, seçenek 210 px. Desenler büyüktür; hücrede en çok 4 öğe bulunur.
- Zorluğu kural belirler, nitelik adı değil: 2×2 satır kuralı → 2×2 sütun kuralı → 3×3 tek nitelik sabit → 3×3 tek nitelik, her satırda üçü birer kez → iki nitelik sabit → iki nitelik, her satırda üçü birer kez.
- Nitelikler şekil, dolgu, adet ve yöndür; adet ve yön ayrı basamak değil, çeşitliliktir ve aynı bulmacada birlikte kullanılmaz. Dolgular düz, içi boş ve kalın çizgilidir; noktalı dolgu telefonda okunmaz. Renk her zaman dolguyla birlikte değişir. Yön için damla ya da yaprak gibi bakışımsız desen kullanılır.
- **3. basamaktan itibaren 4 seçenek** vardır (öncesinde 3). 5. ve 6. basamakta çocuk **parçayı kurar:** şekli ve dolguyu ayrı seçer. Şansla tutturmak zorlaşır, yanlış da hangi kuralın kaçtığını gösterir.
- **İki nitelikli basamaklarda (5–6)** değişenler tam olarak şekil ve dolgudur ve 9 hücrenin (şekil, dolgu) çiftleri birbirinden farklıdır; yoksa bulmaca tek niteliğe bakarak çözülür. "Birer kez" kuralı satırda **ve** sütunda geçerlidir.
- Doğru cevap hiçbir zaman öbür seçeneklere tek başına en çok benzeyen seçenek değildir; yoksa kilime bakmadan bulunur.
- Kurma kipinde çocuk şekli ve dolguyu seçer, önizlemeye dokununca parça dikilir. Tutan nitelik kilitlenir, tutmayan boşalır. Seçim değiştirmek yanlış sayılmaz.
- İpucu 1: kuralın geçtiği satır ya da sütun parlar. İpucu 2: dolu sıradaki desenin soluk kopyası kayıp eşinin üstüne oturur, sonra boş kareye kayar.
- Temiz: ipucusuz, ilk seçimde doğru.
- Yanlış seçilen parça sallanıp yerine döner, solar ve o bulmacada bir daha seçilemez. 3 seçenekli basamaklarda bu yüzden son kalan parça hep doğrudur; bulmaca temiz sayılmadığı için basamak artmaz. Kur kipinde yanlış palet düğmesi solmaz. (Plan yazılırken verilen karar.)
- Dürtme (§4.4): son cevap denemesinden 20 saniye sonra. Boş kareye dokunmak ve palette seçim değiştirmek süreyi sıfırlamaz.
- Damla ve yaprak yalnızca yönün değiştiği bulmacalarda kullanılır.

**Kim Nerede?** (`memory_homes`) — hatırlama
- Hayvanlar evlerinin kapısındadır. Evler çatı **biçimiyle** ayrılır. Çocuk **istediği kadar bakar**, sonra "güneşten aya" düğmesine dokunur: gece olur, kapılar kapanır.
- Bilge sorar: "Bu hangi evde?" Sorulan hayvan Bilge'nin yanındaki düşünce balonunda da görünür; ses tek taşıyıcı değildir.
- Soru sayısı en çok ev sayısının bir eksiğidir, yoksa son cevap bedavaya gelir.
- Yanlış kapı açılır, içindeki görünür, kapanır ve soluklaşır; o soru boyunca bir daha seçilemez. Doğru kapı açık kalır. Yanlış sayacı ve yardım düzeyi her soruda sıfırdan başlar; gösterilen çözüm yalnızca o soruyu çözer. "Bu hangi evde?" bulmacanın ilk sorusunda okunur, sonrakilerde balon değişir.
- İpucu: 2 evde kapılar bir kez daha açılır. Daha çok evde olmayacak kapıların yarısı elenir; çocuk kalanlar arasından hatırlar. İpucu 2: balonda hayvanın yanında evinin çatı biçimi görünür. Sorulan hayvan yer değiştirdiyse ipucu 1 değişimi yeniden oynatır. Çocuk evlere bakarken ipucu düğmesi yardım saymaz, yalnızca güneş düğmesini gösterir.
- Basamaklar: 2 ev (1 soru) → 3 (2) → 4 (2) → 5 (3) → 4 evde yer değiştiren bir çift → 5 evde yer değiştiren bir çift. Yer değiştirmede evler yerinde kalır; iki hayvan kapıdan çıkar, çalının arkasından yürüyüp birbirinin evine girer. "Hareketi azalt" açıksa ok ile gösterilir. **Yer değiştirme kapılar kapandıktan sonra olur** ve sorulan hayvanlardan tam biri yer değiştirenlerdendir; yoksa zorluk eklemez. 5. ve 6. basamakta soru sayısı 2 ve 3'tür. 4. ve 5. basamağın sırası denemede sınanır.
- 5 evin üstüne çıkılmaz (§2). Karışan çiftler aynı bulmacada olmaz (örneğin civciv ile ördek). Hayvanlar `item.hayvan.*` görsellerinden seçilir; havuz ve karışan çift listesi bulmaca sayfasında Emrah'a gösterilir.
- Temiz: ipucusuz, bütün sorular ilk dokunuşta doğru.

### 5.2 İkinci küme (gözlemden sonra)

**Küp Kulesi** (`cube_tower`) — uzamsal düşünme
- Görünür bir taban tahtasında kil küpler: "Bu kulede kaç küp var?" Cevap üç sayı kartından seçilir.
- **Merdiven kuralı:** izleyene doğru gelindikçe yükseklik artmaz. Bu kuralla 3×3 tabanda en çok 12 küplük 667 kule vardır ve hepsinde küp sayısı görüntüden tek biçimde bulunur (iki ayrı hesapla doğrulandı). "Her sütunun üstü görünsün" kuralı yetmez: 3 küplük ve 4 küplük iki farklı kule aynı görünebilir.
- İpucu: çocuk kuleyi çevirip arkasına bakar. Çözüm küpleri tek sıraya indirir ve `vo.sayi.*` ile sayar.
- Basamaklar küp sayısına ve saklı küp sayısına göre ikinci küme planında tanımlanır.
- Veli panelinin Evde bölümüne bir öneri eklenir: aynı kuleyi gerçek küplerle kurmak (§2).

### 5.3 Kapsam dışına alınan
**Gizli İşaretler** (işaret çözme): ilk basamakları anahtardan bakıp kopyalamaya dönüyor, son basamaklarında anahtar, dizi ve seçenekler ekranı kalabalıklaştırıyor. Yeni bir fikir gelene kadar beklemede.

---

## 6. Zorluk

- **Başlangıç basamağı:** 1. ve 2. sınıf 1, 3. sınıf 2. Her oyun kendi basamağını tutar.
- **Yukarı:** art arda 3 temiz bulmaca bir basamak artırır.
- **Aşağı:** son 3 bulmacanın 2'si temiz değilse ya da çözüm gösterildiyse bir basamak iner. **İstisna:** günlük süre dolduğu için oynatılan çözüm yarım bırakılmış sayılır; basamağı, son sonuçları ve görülenleri değiştirmez.
- Basamak değişince sayım sıfırlanır. 1'in altına inilmez; 6. basamakta kalınır.
- Değişiklik bir sonraki bulmacada işler; çocuğa ya da veliye bildirilmez.
- **Neden bu eşikler:** benzetimde ilk taslaktaki kural (2 temizle yukarı, yalnızca çözümle aşağı) çocuğu zamanın %68–84'ünde düzeyinin üstünde tutuyordu. Bu kuralla oran %34–44'e iniyor; düzeyinin altında geçen süre en çok %19. Güçlü bir çocuk kendi basamağına ortanca 13. bulmacada varıyor. Çocuk modeli varsayımdır; eşikler B2g ve B4'te ayarlanır (kâğıtta ölçülemez). Düşünmeden oynama stratejileri benzetimde zamanın %94–100'ünü 1–2. basamakta geçiriyor.
- **Tekrar:** her basamakta elle denetlenmiş 6 bulmaca ve bunların kuralı değiştirmeyen türevleri vardır (kayıkta 4 ayna görüntüsü, kilimde şekil ve renk değişimi, evlerde hayvan ve sıra değişimi). Görülmemiş bulmaca önce, sonra görülmemiş türev, en son **o basamağın** en eski görüleni gelir. Evlerde türev, dosyada açıkça yazılı ayrı bir hayvan kadrosudur.
- Eşikler `scripts/core/` altında tek dosyada durur. `Mastery` ve Leitner kullanılmaz.

---

## 7. Veli tarafı

- **Ses ve ekran** bölümünde "Bulmaca Koyu" aç/kapa seçeneği olur. Varsayılan açıktır, cihaz geneldir. Kapalıyken koy haritada hiç görünmez.
- "Bugün" kartına yalnızca oynandığı yazılır: "Ece bugün Bulmaca Koyu'nda «Eksik Kilim» oynadı." Yalnızca bulmaca, yalnızca ders, ikisi birden ve hiçbiri için dört metin vardır. Oynandı sayılması için en az bir bulmaca bitmiş olmalıdır.
- Puan, basamak, doğru sayısı ya da başka çocukla karşılaştırma gösterilmez. "Bulmaca oyunları eğlence içindir; zekâ ya da yetenek ölçmez." cümlesi iki yerde durur: ayarın altında ve o gün bulmaca oynandıysa Bugün kartında. Karttaki not ayarın yerini de söyler.
- Basamak yedek dosyasında okunabilir. Gizlilik metinleri (`PRIVACY.md`, paneldeki gizlilik bölümü, mağaza inceleme notu) saklananlar arasında bulmaca kaydını da sayar.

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
- Pilot: 3 oyun × 6 basamak × 6 bulmaca = **108 bulmaca**, artı türevler.
- Bulmacalar oyun sırasında uydurulmaz. `tools/puzzles/` altındaki bir üretici adayları sabit tohumla üretir, **ölçülen** zorluğa göre dizer (en kısa çözüm, ulaşılan konum sayısı, yanıltıcı dal, kural türü), insan gözden geçirir ve JSON commit edilir.

### 8.2 Doğrulama
`ContentValidator` ünite denetimi değişmez; yanına ayrı bir bulmaca denetimi gelir. Çözücüler `scripts/core/` altında, sahnesiz ve testlidir.

| Oyun | Denetim |
|---|---|
| Kayık Yolu | Bütün konumlar gezilir: çözüm var, çıkmaz yok, en kısa yol basamağa uyuyor, liman sol ya da sağ kıyıda |
| Eksik Kilim | Nitelik kuralı koddan sınıflanır ve basamağa uyar; 5–6'da şekil ve dolgu bağımsız; tek doğru seçenek var; yalnızca bildirilen kurala değil, makul öbür kurallara (sabit, sırayla artan, kaydırmalı) göre de. İncelemedeki hesapta, bütün nitelikler sıralı sayıldığında, ilk taslağın 2×2 bulmacalarının %11'i iki savunulabilir cevap verdi; 3×3'te hiç çıkmadı |
| Kim Nerede? | Her kadroda hayvanlar farklı ve karışan çift yok; doğru kapının yeri dengeli; art arda bulmacalarda aynı hayvanlar yok; soru sayısı ≤ ev − 1; yer değiştirme sonrası cevap doğru |
| Küp Kulesi | Merdiven kuralı, ≤ 12 küp |

Çözücülü denetim testte ve geliştirme derlemesinde çalışır; mağaza sürümünde yalnızca dosya yapısı denetlenir (açılış uzamasın). İçerik PR'ına bütün bulmacaları çözümüyle gösteren tek sayfalık görüntü eklenir; Emrah'ın işi o sayfaya bakmaktır.

Kayıkta arz yeterli: çıkmazsız ve girintili kuralla 40.000 rastgele 6×6 tahtanın 397'si 7 hamleliktir.

### 8.3 Oynatma
- Oyunlar mevcut `MiniGame` sözleşmesini uygular ve `TemplateRegistry`'ye eklenir. Ders içeriğinde bu şablonların kullanılması doğrulayıcıda hatadır.
- Bugünkü çalıştırıcı (`lesson_runner.gd`) tur kuyruğunu başta kurar, çözülen turu sona ekler ve sonuç ekranına gider. Koyda üçü de farklıdır. Yapı iki adımda kurulur:
  1. Davranışı değiştirmeyen ayrı bir PR, çalıştırıcıdan genişletme noktalarını ayırır: sıradaki turu seçme, tura giriş, çözüm gösterilince ne olacağı, kayıt ve bitiş. Mevcut testler değişmeden geçer.
  2. `puzzle_runner.gd` bunu genişletir. İpucu, ses kesme ve mola uyarısı ortak koddan gelir. Basamak kuralı `scripts/core/` altında sahnesiz bir dosyadır.
- Çalıştırıcının ders rotası (sonuç ekranı, patika, yıldız kaydı) bulmaca çalıştırıcısına hiç karışmaz. Uygulama arka plandan dönünce gösterim baştan oynar, ek süre tek karede tükenmez.
- `MiniGame`'e "çocuk ipucu istedi" yolu ve soru başına sıfırlama eklenir. Bilge görseli dokunuş almadığı için düğme ayrı bir öğedir.

### 8.4 Kayıt
Profile tek alan eklenir, eksikse varsayılanla dolar:
```json
"puzzles": { "slide_boat": { "step": 2, "recent": [1, 0], "last_day": 0, "demo": ["base"], "seen": ["s2.p02#1"] } }
```
`recent` son en çok 3 bulmacanın temiz olup olmadığını tutar ve hiçbir yerde gösterilmez. `demo` görülen gösterimlerin listesidir (`base`, `build`, `swap`). `last_day` derslerle aynı gün kaynağından (`clock.today()`) yazılır ve "Günü sıfırla" onu da düzeltir. Tanınmayan oyunun kaydı silinmez (sürüm düşürme). Yıldız, ustalık, çıkartma, yapı ve süs kayıtlarına yazılmaz. İçe aktarma bugün yeni alanları denetlemiyor; `puzzles` için tür denetimi ve tam sayıya çevirme eklenir. Ayar: `settings.puzzles_enabled` (varsayılan `true`).

### 8.5 Süre
- Koyda geçen süre günlük sınıra sayılır. Mola uyarısı 3 bulmaca için derstekinden ayrı bir tahmin kullanır.
- Süre bulmacanın ortasında dolarsa çocuk bitirmek için **en çok 60 saniye** devam eder. Bitmezse Bilge "Birlikte bakalım" der ve çözümü oynatır. Sayaç gösterilmez. Süre dolduğu an, bu sette söylenmediyse "Son soru, sonra dinleniyoruz." bir kez okunur ve son mandal dinlenme simgesine döner. Ölçüt: çözüm en geç 60 saniyede başlar, oturum sonu yaklaşık 75 saniyede gelir. Bu üst sınır olmadan, bitirilemeyen bir kayık bulmacası veli sınırını deler.
- "Bugün ne yaptı" bugün yalnızca öğrenme çıktılarından türetiliyor; `last_day` alanı ona eklenir. O gün yalnızca bulmaca oynandıysa oturum sonunda mevcut "Bugün birlikte oynadık, çok keyifliydi!" kaydı çalar; "Bugün öğrendiklerini bir büyüğüne anlatabilirsin." satırı söylenmez.

### 8.6 Asset ihtiyacı (pilot)
| Tür | Yaklaşık | Not |
|---|---|---|
| Görsel | **14** | Harita feneri 1 (bölge ikonu da odur), koy arka planı 1 (oyunlarda bulanık kullanılır), koy nesneleri 3, ev gövdesi ve kapı 2, kayık 1, kaya 1, iskele 1, düğme simgeleri 2 (güneş-ay, geri al), kaide 1, dokuma dokusu 1. Çatılar, kilim desenleri, su, oklar ve mandal ipi kodla çizilir; hayvanlar ve ipucu simgesi eldedir. |
| Konuşma | **0 yeni kayıt** | §8.8 |
| Efekt | 0 zorunlu | Mevcut efektler yeter (su, tahta, çan). Yenisi istenirse CC0 aday gösterilir |
| Müzik | en çok 1 | İsteğe bağlı; seçimi Emrah yapar. O zamana kadar `music.menu` çalar |

Görselsiz de çalışır (yer tutucu, cihaz sesi). Parti dosyaları uygulama sırasında yazılır; **üretim yalnızca Emrah'ın açık onayıyla başlar.** Üç oyunun görselleri tek partide (110), aynı ışık ve paletle, ara denemeden (B2g) sonra üretilir.

### 8.7 Test
Çözücüler ve basamak kuralı için birim testleri; bütün bulmacaları gezen içerik testi; her oyun için doğru, yanlış, ipucu ve çözüm yolunu oynayan test; koy → 3 bulmaca → kapanış → koy akışı; süre dolması ve 60 saniyelik üst sınır; yedekten içe aktarma; koyu kapatma ayarı; yıldız ve ustalık kaydının değişmediğini gösteren test; haritada 16:9, 16:10, 4:3 ve 20:9'da çakışma testi.

### 8.8 Konuşma sesi (sahip kararı, 2026-12-23)
Pilotta (B2 ve B3) **yeni konuşma kaydı üretilmez:** dinleyip onaylanacak ses yoktur, konuşma yüzünden oyun boyutu büyümez. Müzik ve efekt bu kararın dışındadır.
- **Önce eldeki kayıtlar:** ipucu, çözüm, "Hazır mısın? Başlıyoruz!", "Yolu planladın!", "Örüntünün kuralını buldun!", "Doğru olana dokun.", "Birlikte bakalım.", "Ne güzel oldu!" ve oturum sonu satırları zaten kayıtlıdır.
- **Kalan 10 kısa satırı** (koy 3, oyun adı 3, yönerge 3, "Bu hangi evde?") cihazın kendi Türkçe sesi okur. Üst sınır 12'dir. Metin `voice_lines.tr.json`'dadır; kayıt dosyası yoktur. Satırlar `"tts_only": true` ile işaretlenir ve eksik asset raporunda "bilerek kayıtsız" diye ayrı durur.
- Hayvan başına soru satırı yoktur: "Bu hangi evde?" denir, hayvan balonda görünür.
- **Kural sözle değil gösterimle anlatılır** (§4.5). Cihazda Türkçe ses yoksa satır altyazıda görünür; oyun yine oynanabilmelidir.
- Yönerge uygulama açılışı başına oyun başına bir kez kendiliğinden okunur; sonra tekrar dinle ile.
- **Cihaz sesi velinin "Konuşma sesi" ayarına uyar.** Bugün uymuyor (sabit düzey); düzeltilmesi koyun önkoşuludur. Bitiş olayı gelmezse akış, satırın tahmini süresinin kısa bir üstünde ilerler.
- Mağazadaki "Bütün yönergeler seslendirilir" cümlesi, Türkçe sesi olmayan cihazda koy için tutmaz. Koy mağazada "sesli" diye anlatılmaz; yayından önce bir Android ve bir iPhone'da sesli ve sessiz denenir.
- Bedeli: cihaz sesi kayıtlı Bilge ve anlatıcı sesinden farklı duyulur. Pilot gözleminde (B4) bakılır; kayıt kararı ondan sonra verilir.

---

## 9. Aşamalar

| Aşama | İş | Geçiş koşulu |
|---|---|---|
| B0 | Mevcut sürümle çocuk gözlemi (`docs/gozlem-protokolu.md`) | Aşağıdaki karar tablosu |
| B1 | Kâğıt denemesi (basılı tahta, kartlar): üç oyunun kuralını 3 çocuk sözsüz gösterimden anlıyor mu, basamak sırası doğru mu? B0 ile aynı ziyarette yapılabilir | Kuralı anlaşılmayan oyun değişir ya da çıkar. Kayık Yolu kâğıtta tam sınanamaz (kaymayı yetişkin yapar); onun kararı B2g'dedir |
| B2 | Çalıştırıcıyı ayırma PR'ı, sonra koy ve **Kayık Yolu** | Baştan sona bir oyun. En zor teknik uçları (yanlışsız oyun, istekle ipucu, geri al, süre) bu oyun sınar |
| B2g | Ara deneme: geliştirme derlemesi, 2 çocuk, 10 dakika; cihaz sesi bir Android ve bir iPhone'da dinlenir | Kayık kuralı ekranda anlaşılıyor mu? Görsel üretimi ve B3 bundan sonra |
| B3 | **Eksik Kilim** ve **Kim Nerede?**, asset partileri, veli ayarı | Pilot sürüm |
| B4 | Pilot gözlemi | Koy derslerin yerini alıyor mu, hangi oyun seviliyor? |
| B5 | Pilotun düzeltilmesi, koyun açılması ve 1.2.0 sürümü. **Küp Kulesi** bundan sonra, istenirse ayrı spec ve planla | B4 sonucu |

**B0 kararı:**

| Bulgu | Karar |
|---|---|
| En az 2 çocukta sıkılma, tekrar eden mekaniğe bağlı | Koy ilerler |
| Sıkılma beklemeye, ses temposuna ya da zorluğa bağlı | Koy bekler, önce o sorun çözülür |
| Sıkılma görülmedi | Emrah karar verir: ücretsiz erişim gerekçesi tek başına yeter mi? |

**Yarım özellik yayına sızmaz:** pilot tamamlanana kadar fener, veli ayarı, Bugün satırı ve gizlilik metni aynı anahtara bağlıdır. Mağaza metni yalnızca sürüm PR'ında, tanıtım sitesi yalnızca mağazada yayından sonra değişir.

**Geri alma:** veli ayarı; mağazada aşamalı yayını durdurma; koyu gizleyen düzeltme sürümü (kayıt silinmez).

---

## 10. Ana spec'te değişecekler (onaydan sonra)
- §1.4 madde 2: çıktı şartı ders durakları için geçerlidir; Bulmaca Koyu istisnadır ve müfredat uyumu iddiasına girmez.
- §3.1: haritaya Bulmaca Koyu eklenir.
- §3.6: veli ayarı.
- §3.7: dört şablon, "yalnızca Bulmaca Koyu" notuyla.
- §4.3 ve §4.7: `content/puzzles/` ve profil alanı.
- Mağaza ve site metni: "öğrenme çıktılarına bağlı etkinlikler" cümlesi yalnızca dersleri anlatacak biçimde kalır; koy ayrı bir cümleyle, faydası hakkında iddiasız anlatılır.

---

## 11. Kararlar (Emrah, 2026-12-23: altı öneri de onaylandı)

| # | Soru | Karar |
|---|---|---|
| K1 | Yaklaşım A mı, B mi, C mi? | **A**, ayrı küçük ada |
| K2 | Ad: Bulmaca Koyu, Bilmece Adacığı ya da başka? | **Bulmaca Koyu.** "Zekâ" sözcüğü kullanılmaz; çocuğa ölçülüyormuş hissi verebilir |
| K3 | Pilot üç oyun: Kayık Yolu, Eksik Kilim, Kim Nerede? uygun mu? | **Evet** |
| K4 | Koyda ödül hiç olmasın mı? | **Olmasın;** üçlü set kapanış sahnesiyle biter. Gözlem eksikliğini gösterirse yeniden bakılır |
| K5 | Koy hep açık mı, günde bir set mi, dersten sonra mı? | **Hep açık.** Günlük süre sınırı ve veli ayarı yeter |
| K6 | Geliştirme gözlemden önce mi, sonra mı? | **Sonra** (B0) |

## 12. Riskler
| Risk | Önlem |
|---|---|
| Çocuk yalnızca koyda oynar, dersleri bırakır | Balon koya göndermez, veli kapatabilir, B4'te özellikle bakılır |
| Veli bunu zekâ testi sanır | Panelde açık cümle; hiçbir yerde puan yok |
| Kural sesle anlatılamıyor | İlk açılışta sayılmayan gösterim bulmacası (§4.5); B1 denemesi |
| Kapsam büyür | Dörtten fazla oyun bu spec'in dışındadır; ikinci küme gözleme bağlıdır |
| Harita kalabalıklaşır | Tek dar nesne, rozet ve sayaç yok; çakışma testi |
| Cihaz sesi kötü ya da yok | Sözsüz gösterim, altyazı, eldeki kayıtlar; B4'te bakılır (§8.8) |

## 13. İnceleme ve karar günlüğü (2026-12-22)
İki bağımsız inceleme yapıldı: görsel ve çocuk deneyimi (GRS), bulmaca mantığı ve mimari (MNT). Küp, kayık, harita ve basamak bulguları ayrı hesapla yeniden sınandı.

| Bulgu | Karar |
|---|---|
| GRS-01 ada ve rozet boşluğa sığmıyor | Kabul. Dar fener ve iki satırlı plaket; ölçü 220×330'a indirildi, çünkü önerilen 240×340 kenar payıyla sığmıyor |
| GRS-02 koy yazısız fark edilmiyor | Kısmen. Kayık sallanır ve bir kez söylenir; dönen fener dersten dikkat çalacağı için alınmadı |
| GRS-03 koy ekranı tanımsız | Kabul (§4.2) |
| GRS-04 kayıkta girdi ve simgeler | Kabul (§5.1) |
| GRS-05 üçlü set zayıf bitiyor | Kabul (§4.3). Nesnenin koyda bitmiş hâliyle kalması alınmadı; öbür oyunları "eksik" gösterir |
| GRS-06, GRS-07 evler ve kilim ayrıntıları | Kabul |
| GRS-08 görsel sayısı az | Kabul: 14 (4. planda netleşti) |
| GRS-09 küp ve işaret ekranları | Küp için kabul; Gizli İşaretler çıkarıldı |
| MNT-01 basamak aşağı inmiyor | Sorun kabul. Yukarı çıkış için 2 yerine 3 temiz seçildi; benzetimde daha dengeli |
| MNT-02 küp sayısı belirsiz | Kabul, merdiven kuralı |
| MNT-03 liman ve çıkmaz | Kabul; çıkmazsızlık bütün basamaklarda şart, arz yetiyor |
| MNT-04 sorular birbirini çözüyor | Kabul. İpucu kapıların yarısını eler |
| MNT-05 kilimde iki savunulabilir cevap | Kabul |
| MNT-06 tekrar erken başlıyor | Kabul; kayıkta 8 yerine 4 türev, liman yalnızca yanlarda |
| MNT-07 çalıştırıcı yetmiyor | Kabul (§8.3–8.5) |
| MNT-08 tanımsız durumlar | Kabul (§4.3) |
| MNT-09 Gizli İşaretler, küp basamakları | İşaretler çıkarıldı; küp basamakları ikinci küme planına |
| MNT-10 sıra | Kabul: önce Kayık Yolu |

## 14. Olay fırtınası günlüğü (2026-12-23)
Dört Fable katılımcısı ayrı ayrı çalıştı: çocuk yolculuğu (C), bulmaca modeli (M), çalışma zamanı ve kayıt (R), veli ve üretim (V). Koda dayanan ana iddialar dosyada kontrol edildi, hesaplar yeniden çalıştırıldı.

| Bulgu | Karar |
|---|---|
| C-01, C-03, C-06, M-02 gösterim kuralı öğretmiyor, yinelenmiyor, yeni mekaniği kapsamıyor | Kabul (§4.5) |
| C-02 ses kısıkken 1. sınıf ne ses ne yazı alıyor | Kabul; kabul ölçütü (§1.3) ve görsel ikiz (§4.4) |
| C-04, M-05 yardım düzeyi birikiyor, iki ayrı sayaç var | Kabul (§4.4) |
| C-05 takılan çocuk yardım görmüyor | Kabul; yalnızca düğme bir kez kabarır |
| C-07, M-08 "Bilge kuralı söyler" ses kararına sığmıyor | İpucu 2 görsel. Modelin önerdiği iki ek yön satırı alınmadı |
| C-08, C-09, R-09 süre sonu tutarsız | Kabul (§4.3, §8.5) |
| C-11 cihaz sesi çok tekrarlıyor | Kabul (§4.2, §5.1, §8.8) |
| C-12 kolay gelen çocuk yavaş yükseliyor | Şimdilik alınmadı; 3 temiz kuralı benzetimle seçildi, B2g ve B4'te bakılır |
| C-15, R-13 basılı tutma | Kaldırıldı |
| M-01, R-21 yanlış sayacı soru başına sıfırlanamıyor | Kabul; çalıştırıcı kancalarına şimdiden eklenir |
| M-03, M-04, M-12, M-16 kilim ve ev kuralları gevşek | Kabul (§5.1) |
| M-06, R-03 süreyle gelen çözüm basamağı indiriyor | Kabul (§6 istisna) |
| M-07 en eski görülen yanlış basamaktan gelebiliyor | Kabul (§6) |
| M-09 kayıkta plansız itişle temiz çözüm | Dallı tahta seçimiyle; 2 fazla itiş payı kaldı |
| M-10 evlerde 4. ve 5. basamak sırası | B1'de ölçülür |
| R-01, R-02, R-04, R-05, R-10, R-11 çalıştırıcı sırası | Kabul; planda kanca ve durum olarak |
| R-06, R-07, V-03 cihaz sesi | Kabul (§8.8) |
| R-14, V-06 gün kaynağı; R-15 kayıt silinmesi | Kabul (§8.4) |
| V-01, V-02 kapıların karar kuralı, kayığın denenmesi | Kabul (§9) |
| V-04, V-05, V-07 veli metinleri | Kabul (§7) |
| V-08, V-09, V-11 sızma, tek görsel partisi, geri alma | Kabul (§8.6, §9) |
| V-13 eski yedek veli ayarını ezer | Bırakıldı; bütün ayarlarda bugünkü davranış böyle |

**Açık soru (görsel üretiminden önce):** Koyun öğelerinde yalnızca kil aday mı üretilsin, yoksa stil rehberindeki gibi gerçekçi aday da istensin mi? Öneri: yalnızca kil; aynı ekranda kil hayvanlarla duracaklar.
