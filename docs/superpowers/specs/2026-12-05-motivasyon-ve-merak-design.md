# Bilgi Adası — Motivasyon ve Merak (Spec taslağı)

- **Tarih:** 2026-12-05 · **Revizyon:** 2 (uzman istişaresinden sonra)
- **Durum:** Onaylandı (sahip, 2026-12-05: S1–S13 önerilen seçimlerle toplu onay, "başla"). Uygulama §6'daki aşamalarla yürür.
- **Ana spec:** `docs/superpowers/specs/2026-10-04-bilgi-adasi-design.md`. Bu doküman ana spec'in §3.2, §3.3, §3.5 ve §3.6 bölümlerini genişletir. Ana spec'te değişecek yerler §7'de listelenir.
- **Araştırma:** `docs/research/2026-12-05-motivasyon-arastirmasi.md`. Kaynakların tam künyesi ve bağlantıları orada.
- **Uzman istişaresi ve karar günlüğü:** `docs/reviews/2026-12-05-motivasyon-uzman-istisaresi.md`. Köşeli parantezli kimlikler oradaki bulgulara karşılık gelir, örneğin [UX-01], [OGR-05], [PSY-M-02].
- **Seçilen yönelim:** Katmanlı yönelim (sahip kararı, 2026-12-05). Ünite sonu mini oyunu ilk sürümün merkezinde değil.

---

## 1. Amaç ve ölçüt

### 1.1 Amaç
6–9 yaşındaki çocuk Bilgi Adası'nı oynarken sıkılıp "başka oyun açayım" dememeli. Bunun için oyun içinde ilgiyi ve merakı canlı tutan çeşitlilik, sürpriz ve küçük sevinç anları kurulur.

### 1.2 Ölçüt ve gerilim
İlk istek "çocuğun oyunda kalmasını sağlamak"tı. Bu istek projenin kalıcı kurallarıyla gerilim içindedir: spec §3.5'teki yasaklar, veli günlük süre sınırı, bildirim ve "geri gel" baskısının yasak olması. Bu yüzden ölçüt **oturum süresi değildir**:

> Çocuk oynadığı sürece sıkılmaz, keyifle öğrenir ve ertesi gün kendi isteğiyle geri gelmek ister. Bırakması gerektiğinde de kolayca bırakır.

Hiçbir özellik oturumu uzatmak için tasarlanmaz. Yalnızca oturumu uzattığı için çekici görünen bir öneri reddedilir.

### 1.3 Araştırmadan çıkan ilkeler
1. **Sıkılma dakika ölçeğinde, dersin içinde olur.** Nedenleri: çok kolay ya da çok zor görev, tekdüzelik, yön eksikliği, seçim yokluğu (Pekrun ve Goetz 2024). İlk kaldıraç dersin içidir.
2. **Merakı öğrenilebilir yenilik besler, rastgelelik beslemez** (Loewenstein 1994, Oudeyer 2018). Sürpriz sabit kuralla gelir.
3. **Beklenen, somut ve performansa bağlı ödül, çocukta içten gelen isteği düşürür.** En zararlı durum, en yüksek ödülü kaçırmaktır (Deci, Koestner ve Ryan 1999). Alanda tartışma vardır (Cameron ve Pierce 1994), ama somut ve beklenen ödülün çocuklarda daha zararlı olduğu bulgusu esas alınır. Ödül bir tamamlanmayı kutlar; tekrara ya da sayaca bağlanmaz (DSA Madde 28 kılavuzu §61(b)).
4. **Öğrenme bedel, oyun ödül olmamalı.** Öğrenme oyunun içine gömülür. Habgood ve Ainsworth (2011) 7–8 yaşta, öğrenmenin oyun mekaniğine gömüldüğü sürümün daha iyi öğrettiğini buldu.
5. **Övgü bilgilendirici olur.** Ne başarıldığını söyler. Kişiliğe yönelik, kontrol eden ya da küçümseyen dil kullanılmaz.
6. **Karakter sevinir ama asla suçlamaz.** Özlem, bekleme ya da kayıp diliyle bağ kurmaz (Radesky ve ark. 2022, FTC 2022).

### 1.4 Değişmeyen sınırlar
- Kutu açma, şans mekaniği, nadirlik kademesi ya da kopya ödül yok.
- Seri ve "her gün gel" ödülü yok.
- Süre baskısı, geri sayım, ceza ve can kaybı yok.
- Sosyal karşılaştırma yok. **Kardeşler de karşılaştırılmaz:** profil seçiminde ve veli panelinde yapı, yıldız ya da süs sayısı yan yana gösterilmez [VEL-07].
- Bildirim ve "geri gel" mesajı yok. Bilge çıkışta üzülmez, beklemez, özlemez.
- Ağ isteği, analitik, reklam ve satın alma yok.
- Hiçbir yeni özellik günlük süre sayacını durdurmaz ve süre sınırını aşmanın yolu olamaz.
- Gelecekteki bir ödül ya da onun silüeti hiçbir yerde gösterilmez. Bilge'nin balonu da buna dahildir [PSY-M-01].
- Kullanıcıya görünen bütün metinler `content/strings.tr.json` ve `content/voice_lines.tr.json` içindedir ve bütün yönergeler seslendirilir. Ders adları hep tam ve büyük harfle yazılır: Matematik, Türkçe, Hayat Bilgisi, Fen Bilimleri.
- Yeni öğrenme çıktısı kodu yazılmaz.
- Atatürk ve bayrakla ilgili öğeler oyuncak gibi kullanılmaz, şaka konusu olmaz [OGR-08].

---

## 2. Katmanlar

### Katman 1 — Dersin içi: ritim ve geri bildirim (dakika ölçeği)

| # | Değişiklik | Bugün | Kural |
|---|---|---|---|
| R1 | **Kesilebilen yönerge tekrarı** [UX-01, OGR-06, PSY-M-08] | İlk yanlışta "tekrar dene" satırı ve yönergenin tamamı okunur. Bu sırada dokunmalar tutulur (`lesson_runner.gd:347-356`). | **"Tekrar dene" satırı kesilmez.** Bu satır kısalır ve R2'deki gibi çeşitlenir.<br>**1. sınıf:** Önce kısa yönerge, sonra hedef uyaran (ses, sözcük) yeniden çalar. Bugün hedef uyaran yeniden çalmıyor (`listen_find.gd:64,168`). Anlatım ancak hedef uyaran bittikten sonra kesilebilir.<br>**2. ve 3. sınıf:** Anlatım, yönerge başladıktan en az 1 sn sonra kesilebilir.<br>**Kesen dokunuş:** Sesi yalnızca bir cevap hedefine yapılan dokunuş keser. Bu dokunuş cevap sayılır. (M1'de cevap bugünkü gibi basışta işlenir; parmak kalkınca işleme 16 şablonun girdi düzenini değiştirdiği için Katman 4'e ertelendi.) Sürükleme şablonlarında sürüklemenin başlaması sesi keser. Boş alan, Bilge ve arka plan sesi kesmez.<br>**Çift dokunuş:** İlk yanlıştan sonraki 300 ms içindeki dokunuş yok sayılır. Çoklu dokunma yok sayılır.<br>**Kesmeden sonra:** Altyazı bir sonraki satıra kadar görünür kalır. Hoparlör her zaman turun yönergesini çalar; bugün son satırı çalıyor (`narrator.gd:99-101`). Kesme, `line_finished` beklentisini de bitirir (`lesson_runner.gd:229-241`). |
| R2 | **Tekrar duyulan genel satırlar kısalır, ama sessiz kalmaz** [UX-02] | "Parlayan taşa dokun, başlayalım!" her dönüşte çalar (`region_path.gd:96`). | Bir genel satır (`vo.genel.*` listesi), profil başına birkaç dinlemeden sonra **kısa sesli sürüme** geçer. Altyazıda tam metin görünür, hoparlör tam sürümü çalar. 7 gün duyulmayan satır yeniden tam çalar.<br>Durak girişleri ve tur yönergeleri hiç kısalmaz.<br>Sıradaki durağın hareketsiz bir işareti olur: kalın halka ya da Bilge'nin `point_right` pozu. Bu işaret hareket azaltılınca da görünür. |
| R3 | **Bilgilendirici ve çeşitli övgü** [OGR-05, PSY-M-09] | Her doğru turda beş genel övgüden biri çalar. Çözüm gösterildikten sonra da çalar (`mini_game.gd:128-129`). | **Anahtar:** Övgü anahtarı şablon × kip ya da derstir; örneğin `clock_money` saat ve para için ayrıdır. Uygun satır yoksa genel övgüye düşülür.<br>**Deneme sayısı:** İlk denemedeki doğruya ne yapıldığını söyleyen övgü gelir. 2. ve 3. denemedeki doğruya süreç övgüsü gelir: "Bir daha baktın ve buldun!", "Vazgeçmedin, buldun!"<br>**Yardımlı tur:** Övgü çalmaz; "Birlikte bulduk!" çalar.<br>**Çeşitlilik:** Aynı satır art arda gelmez. Turların yaklaşık üçte birinde söz yerine Bilge'nin pozu ve efekt kullanılır (R11).<br>Örnek satırlar ve kaçınılacak dil §8'dedir. |
| R4 | **Sonuç ekranı kısalır** [UX-03] | Ödüller sırayla gelir, satırlar hep aynıdır. | Yıldızlar ve çıkartma birlikte gelir. Çıkartma satırının 4–5 çeşidi olur; satır çıkartmanın neyi temsil ettiğini söyleyebilir.<br>Düğmelerin dışına dokunmak sırayı hızlandırır. "Tekrar oyna" sıra bitene kadar pasiftir; bugün aktif (`result.gd:132-139`).<br>**Ağaç Evi süsü sonuç ekranında duyurulmaz** (Katman 2). |
| R5 | **Yıldız sunumu** [PSY-19, OGR-07] | Kazanılmayan yıldızlar boş yuva olarak görünür. Satırın tonu yıldız sayısıyla yükselir: `yildiz_3` "Üç yıldızın hepsi senin!" der. | Yıldız kuralı değişmez (§3.2). Yalnızca kazanılan yıldızlar gösterilir, boş yuva gösterilmez. Yıldızlar şekille gösterilir, yalnızca renge dayanmaz.<br>Üç yıldız satırı aynı sıcaklıktadır ve bir üst sınırı ima etmez; "hepsi" sözü kalkar. |
| R6 | **Süre ön uyarısı** [PSY-M-03, UX-04, VEL-02] | Süre dolmadan uyarı yok. `remaining_seconds()` kullanılmıyor. | **Durağa girerken:** Kalan süre bir durak için geniş payla yetmeyecekse (eşik `motivation_config.gd`'de) Bilge uyarır: **"Önce bu durak, sonra dinleniyoruz."** Tur noktalarından sonuncusu küçük, hareketsiz bir dinlenme simgesine döner. Son tur başlarken bir kez daha söylenir: "Son soru, sonra dinleniyoruz."<br>**Harita, albüm ve Ağaç Evi'nde:** Aynı eşikte tek bir satır çalar: "Birazdan dinlenme zamanı."<br>**Uyarılan durak bitince (S12, A):** Uyarılan durak son duraktır. Sonuç ekranından sonra Bilge "Bugünlük burada duralım" der ve dinlenme ekranı açılır. Kalan dakikalar sayaçta kalır, sınır uzamaz.<br>**Süre durağın ortasında dolarsa:** Bugünkü kural geçerlidir: ustalık kaydedilir, ödül verilmez. Oturum sonu "Yaptıkların saklandı" der.<br>**Durak son turda tamamlandıysa:** Önce sonuç ekranı oynar, sonra kapanılır. Bugün bu ekran atlanıyor (`lesson_runner.gd:254`).<br>**Yasak:** "Bir durak daha", "az kaldı" ve yarım kalan ünitenin anılması. |
| R7 | **Oturum sonu** [PSY-M-07, OGR-11, VEL-06, UX-05] | "Bugünlük bu kadar! Uyku zamanı. Yarın yine oynarız, görüşürüz!" ve gece görseli. | **Görsel:** Gündüz dinlenme sahnesi; Bilge Ağaç Evi'nde dinlenir ve `wave` pozuyla gelir. Nefes animasyonu hareket azaltılınca durur.<br>**Satırlar:** Bilge bugün öğrenileni anar: "Bugün yeni sesler öğrendin!" Hiçbir şey tamamlanmayan gün için başarıya bağlı olmayan bir yedek satır vardır. Ekrandan çıkışa bir köprü kurulur: "Bugün öğrendiklerini bir büyüğüne anlatabilirsin."<br>**Çıkartmalar:** Bugün kazanılanlar küçük resimlerle görünür, sayı yazılmaz.<br>**Yasak:** "Yarın" sözü ve gelecekteki bir ödülün anılması. |
| R8 | **Ev düğmesi** [UX-11] | Onaysız çıkar, ilerleme kaydedilmez. | Oynanan turların ustalığı kaydedilir (`record_partial`). Durak baştan başlar. Onay sorusu yoktur. Ev düğmesi cevap alanından en az 24 px uzakta durur. |
| R9 | **Müzik döngüsü** | Harf Vadisi müziği 39,5 sn'lik bir döngü. | En az 90 sn'lik bir CC0 adayı dinletilir. Seçimi sahip yapar. |
| R10 | **Uzun girişler** | 2 giriş 10 sn'yi aşıyor: `vo.g3.fen.u02.n01.intro` (12,0 sn) ve `vo.g3.fen.u03.n02.intro` (10,4 sn). | Metinler kısaltılır ve yeniden seslendirilir. Ses üretimi sahibin onayıyla yapılır. |
| R11 | **Bilge'nin canlı tepkileri** [OYN-01, UX-03] | Ders ekranında Bilge tek pozda duruyor (`bilge_corner.gd:55-62`). Hareket azaltılınca sevinç tepkisi hiç görünmüyor (`:135-137`). 9 hazır poz var, çoğu kullanılmıyor. | **Pozlar:** `bilge_corner` kısa süreli poz değiştirir. Doğruda `cheer` ya da `happy`, yanlışta `thinking` (asla üzgün değil), ipucunda `point_right`, durak girişinde `wave`. Poz değişimi bir doku değişimidir; hareket azaltılınca da görünür.<br>**Doğru cevap işareti:** Doğru seçilen öğede hareketsiz bir onay işareti çıkar (şekil ve renk birlikte). Hareket azaltılmamışsa küçük bir kil kıvılcımı ve ezilip esneme gelir.<br>**Ses:** `sfx.correct` için 3 çeşit olur. Ses ve parıltı, art arda gelen doğrularla yükselmez; bu seri hissi verir.<br>Yeni görsel gerekmez. |

#### Katman 1b — Veli tarafı (ayrı PR) [VEL-03, VEL-06, UX-10, S9]
- **İlk kurulum.** İlk profil oluşturulurken, veli kapısının arkasında iki soru sorulur:
  - **Günlük süre sınırı.** Önceden seçili seçenek yoktur. Öneri, en küçük profilin sınıfına göre gösterilir: 1. sınıfta 15 dk, 2. ve 3. sınıfta 20 dk. "Süre bütün çocuklar için ortaktır" diye yazılır. "Sınırsız" da suçluluk hissettirmeden seçilebilir.
  - **Altyazı.** "İşitme desteği için altyazıyı her zaman göster" seçeneği sorulur.
- **Veli paneli.** Her çocuğun bugünkü dakikası ayrı görünür. Sınır yine cihaz başınadır.
- **Oturum sonu.** "Bir büyüğünü çağır" düğmesi velinin önüne önce "Bugün ne yaptı" satırını ve bir Evde önerisini getirir. "Bugünlük süreyi aç" daha aşağıda durur.
- **Deneme turları ayarı.** Veli panelinde Bilge'nin deneme turları için bir aç/kapa seçeneği bulunur. Varsayılan açıktır ve yalnızca 2. ve 3. sınıfta görünür [VEL]. (Uygulama notu, 2026-12-06: bu ayar M3'te, Bilge turuyla birlikte eklenir; M1b'de ayarlayacağı bir özellik yok.)

### Katman 2 — Ada canlanıyor: ünite sonu anı (gün ölçeği)

**Fikir.** Her ünitenin bölgede bir **yapısı** vardır. Ünitenin bütün durakları ilk kez bitince yapı tamamlanır ve kalıcı olarak görünür. Ödül bir eşya değil, dünyanın değişmesidir.

**Yapıların seçimi** [OGR-08]:
- Yapı ünitenin **temasından** seçilir. Sınıflar arasında ünite sırasına göre değil, **temaya göre** paylaşılır, çünkü ünite sıraları sınıftan sınıfa kayıyor. Hayat Bilgisi'nin altı ünitesi üç sınıfta aynı adı taşır.
- Her yapı tek cümlelik bir "ne işe yarar" bilgisi verir. Bu cümle bir soru değildir, puan getirmez ve mevcut öğrenme çıktılarıyla uyumludur. Öğretmen gözden geçirir.
- Örnekler:
  - Sağlık ve güvenlik: yaya ışığı ("Yeşil ışıkta, sağa sola bakıp geçeriz.").
  - Elektrik: pil ve ampul. Priz gösterilmez.
  - Paralarımız: kumbara.
  - Kitaplar: kitaplık.
  - Kültür: çeşme.
- Tehlikeli yerler yapı olmaz (kuyu gibi). Atatürk temalı ünitelerin yapısı oyuncak gibi davranmaz; saygılı ve hareketsiz bir öğedir.
- Liste `content/landmarks.json`'da tutulur ve öğretmen gözden geçirmesinden geçer.

**Akış:**
1. Ünitenin son durağı ilk kez bitince sonuç ekranı olağan hâliyle oynar; süs duyurulmaz. Sonra patikaya dönülür.
2. Kamera en çok 1 sn'de, yumuşak geçişle ünitenin yapım alanına kayar. Yakınlaştırma ya da dönme yoktur. Hareket azaltılınca kamera kaymaz; kısa bir solma ya da doğrudan geçiş kullanılır [UX-06].
3. **Dokunarak inşa** [OYN fikir 1]: Çocuk yapım alanına 3 kez dokunur. Her dokunuşta yapı aşağıdan yukarıya bir parça daha belirir ve "tok" sesi gelir. Sonunda kısa bir kutlama sesi çalar. Hareket azaltılınca tek dokunuş yeter. Çocuk dokunmazsa yapı birkaç saniye sonra kendiliğinden tamamlanır.
4. Bilge, altyazıyla birlikte, yapıyı adıyla anar ve "ne işe yarar" cümlesini söyler.
5. Animasyon bitince kamera sıradaki durağı görünür bırakır ve durak vurgulanır.

**Dokunulabilir oyuncak** [OYN-04, UX-07]:
- Patikadaki yapı bir oyuncaktır. Ortak bir **oyuncak sözlüğünden** 2–3 adımlık bir döngüsü vardır. Örnek: ilk dokunuşta ışık yanar, ikincisinde bir ziyaretçi hayvan geçer (avatar görselleri yeniden kullanılır), üçüncüsünde ışık söner.
- Skor, hedef ve süre yoktur.
- Dokunma alanı en az 128×128 px'tir ve başka hedeflerle çakışmaz.
- Ses çalarken yeni bir dokunuş sesi baştan başlatmaz.
- Yapının dokunulabildiği ilk seferde bu bir kez sesle söylenir.
- Ekranda aynı anda yalnızca bir öğe hareketle dikkat çeker: sıradaki durak. Yapılar durgun durur.
- Hiçbir animasyon saniyede 3'ten fazla parlamaz.
- Dönen parçası olan yapı için görsel ayrı katman olarak istenir.

**Haritada** [OYN-05, UX-07]: Tamamlanan yapılar bölgede küçük, dokunulamayan süsler olarak görünür. Haritaya dokununca bölgeye girilir. Görseller 3/4 açıyla üretilir; böylece hem haritada hem patikada kullanılabilir.

**Yapım alanı** [PSY-M-04, VEL-01, OYN-09, S2]:
- Yalnızca o anki ünitenin sonunda küçük ve vurgusuz bir yapım alanı görünür: kazıklar ve küçük bir malzeme yığını. Yığın durak bittikçe büyümez. Silüet gösterilmez.
- Dokununca çekiç sesi ve küçük bir toz bulutu gelir. İlk seferde bir kez "Burada bir şey yapılacak" denir.
- Ön uyarıdan sonra ve oturum sonunda yapım alanı gösterilmez ve anılmaz.
- Gelecekteki ünitelerin sonunda yapım alanı yoktur.

**Patika** [OYN fikir 2, OYN-10]:
- Her ünite bölümünün başında küçük bir tabela durur. Ünite sonuna yaklaşık 300 px'lik bir yapı aralığı eklenir.
- Çocuğun avatarı açık durağın yanında durur. Durak bitip patikaya dönülünce bir sonraki taşa zıplar. Bu bir sayaç değildir, yol duygusu verir.

**Sınıf değişince** [S3]: Önceki sınıflarda tamamlanan yapılar adada kalır. Aynı temanın yeni sınıftaki ünitesi bitince yapıya küçük bir ek parça gelir: bayrak, renkli ışık gibi. Tamamen yeni bir yapı gelmez.

**Uzun üniteler (S13):** 8 ve daha fazla duraklı ünitelerde, içerikteki konu sınırında ikinci ve ayrı bir yapı olur. Yapı tahta tahta büyümez.

**Sürpriz kuralı:** Hangi ünitenin hangi yapıyı açtığı sabittir ve her çocukta aynıdır. Bütün yapılar eşit değerdedir. Çocuk "ünite bitince bir yapı gelir" bilgisini öğrenir; bu kabul edilir. Merak, hangi yapının geleceği ve yapının ne yaptığı üzerinde kalır.

**Ağaç Evi** [PSY-04, PSY-M-06, OYN-06, S4]:
- Her ünite bir süs açar. Katalog 12'den yaklaşık 30'a çıkar. Katalog bitince süs gelmez, yapılar devam eder.
- Yeni süs sonuç ekranında duyurulmaz. Çocuk onu bir sonraki ziyarette rafta, tek bir "yeni" parıltısıyla bulur.
- Yıldız sayacı ("33 / 50") ve "biraz daha yıldız toplayalım" satırı kalkar. Rafta kilitli yuva olmaz.
- Süslerin de dokununca oyuncak sözlüğünden bir tepkisi olur: balık yüzer, lamba yanar.
- Odanın sığası M2'de çözülür: süs boyu küçültülür ya da duvar rafları eklenir.
- Göçte önceden açılmış süsler kilitlenmez.

**Uygulama notu (M2b, 2026-12-06).** Katman 2 bütün derslere ve sınıflara şu kararlarla genişletildi:
- **Tema eşlemesi.** Toplam 39 yapı (M2a'nın 12'si + 27 yeni); Türkçe, Matematik, Hayat Bilgisi ve Fen Bilimleri'nin 69 ünitesinin hepsi eşlendi. Eşleme `content/landmarks.json`'da, öğretmen için okunur hâli `docs/curriculum/landmark-themes.md`'dedir. Bir yapı tek derse aittir (dersler arası paylaşım yok); aynı sınıf ve derste bir yapı bir kez kullanılır; aynı temanın sonraki sınıftaki ünitesi aynı yapıyı paylaşır. Hayat Bilgisi'nde altı tema birden çok sınıfta aynı yapıyı kullanır (1. sınıfta beş Hayat Bilgisi ünitesi vardır; güneş paneli yalnızca 2. ve 3. sınıftadır). Atatürk temalı ünitelerde yapı saygılıdır (bayrak direği gibi). Taş köprü saygılı sayılmadı: Hayat Bilgisi "Yaşadığım Yer ve Ülkem" ünitesi yer ve ülke temalıdır; öğretmen onayı bekler.
- **S13 sınırları.** 8 ve daha fazla duraklı ünitelerde ikinci yapının sınırı, içerikteki konu sınırıdır (Matematik'te çıktı kodu değişimi). Sınırlar ünite ünite gerekçelendirilmiş bir tabloda sabittir (`docs/curriculum/landmark-themes.md`, aynı tablo testte kilitli); örneğin 3. sınıf Matematik ünite 2'de sınır kesirler ile zaman ve ölçme arasındadır.
- **Ek parça biçimi (S3).** Aynı yapının daha büyük sınıftaki bölümü bitince yapı yeniden kurulmaz; temel görselin üstüne kodla çizilmiş bir ek parça katmanı gelir (`LandmarkAddon`): 2. sınıf flama dizisi, 3. sınıf renkli ışık dizisi (sabit), saygılı yapıda dipte çiçek öbeği. Ek parça durgundur, dokunuş almaz, yazı içermez; dönen parçası olan yapıda dönen katmanın üstündedir ve dönmez. Yeni görsel gerekmez. Akış: tek dokunuş (dokunulmazsa kendiliğinden), `vo.yapi.ek_parca` satırı; yapım alanı, üç dokunuş ve yapı adı yoktur. Saygılı ek parçada dokunma, `sfx.build_done` ve oyuncak hareketi yoktur. Hangi bölümün "temel" hangisinin "ek parça" olduğu `UnitRules.build_kind` ile belirlenir (kurulmuş en küçük sınıf temeldir).
- **Bilinen sınır.** Alt sınıfın bölümü bitmiş ama yapısı henüz oynanmamışsa (süre patika ziyaretinden önce bitti) ve veli bir sonraki patika ziyaretinden önce sınıfı yükseltirse, üst sınıfın bölümü ek parça değil temel olarak kurulur. Alt sınıfın inşası sınıf yüksek kaldığı sürece hiç oynanmaz. Sayaç gösterilmediği için çocuk görünür bir şey kaybetmez.
- **Katalog büyümesi.** Kayıtta `landmarks_known` tutulur; katalogda sonradan eklenen ve zaten bitmiş bölümlerin yapıları sessizce "gösterilmiş" sayılır (inşa seli yok). M2a'dan yükseltilen bir kayıtta henüz oynanmamış bir M2a inşası sessizce görünür kalır; M2a mağazaya çıkmadığı için kabul edildi.
- **Harita kuralı.** Tamamlanan yapılar adanın kara yüzeyinde (kum diski elipsi) küçük, dokunulamaz süsler olarak durur (`MapDecor`): deterministik (rastgelesiz) altıgen dağılım, hücre boyu ada ölçeğiyle küçülür (44–56 px). Ağaç Evi görseli, rozetler, köşe düğmeleri ve Bilge'nin balonu alanı boş bırakılır; sığmayan süs çizilmez, sayaç ya da "+N" yoktur; kurulmamış yapı hiç gösterilmez. 4:3 ekranda tam bir kümenin yalnızca bir kısmı sığar (Matematik 8/13, Türkçe 6/12; Hayat Bilgisi ve Fen Bilimleri tam sığar); gerçek görseller (daha küçük sanat) gelince yeniden değerlendirilir.
- **`region_path` bölünmesi.** Patikadaki bölüm yapıları, inşa, yapım alanı, avatar ve Bilge'nin isteği `region_path.gd`'den `path_landmarks.gd`'ye taşındı (sahnesiz yardımcı, `region_path`'in çocuğu); patika geometrisi `PathLayout`'tadır. `region_path.gd` yine de yaklaşık 650 satırdır (hedef 550 aşıldı; kalan sorumluluk durak düğümleridir).
- **Asset partileri.** 107 (27 yapı görseli), 108 (28 seslendirme satırı), 109 (`sfx.toy_coin`, `sfx.toy_sand`). Görsel notları: bahçe şemsiyesi tam dört eş dilim; grafik panosu meyve resim grafiği (ilerleme göstergesine benzemesin); ilk yardım çantası küçük artı (kırmızı haç ve hilal yok, ilaç yok); saat kulesi kadranında rakam yok; büyüteç ışık odaklamaz; pil ve ampulde duy yok.

### Katman 3 — Bilge bir karakter olur

**B1 — Bilge'nin deneme turu (pilot)** [PSY-M-02, PSY-M-05, OGR-01–04, OGR-10, OYN-03]

- **Kapsam:** Yalnızca 2. ve 3. sınıf, yalnızca Matematik ve Fen Bilimleri.
  - Şablonlar: `count_choose`, `balloon_pop`, `balance`. Ayrıca `sort_bins`, yalnızca Fen Bilimleri madde hâllerinde.
  - Hayat Bilgisi'nde, Türkçe'nin değer temalarında ve `scenario` ile `story` şablonlarında hiç kullanılmaz.
- **Uygunluk (durağa bağlı):** Turun Bilge turu olabilmesi için şunların hepsi gerekir:
  - durakta yardımlı tur yok;
  - son iki tur ilk denemede doğru;
  - çıktının ustalık tahmini ≥ 0,9 ve n ≥ 3 (§3.4'teki +1 kuralıyla aynı: zorluk artışı da en az 3 tur ister; S14 kararı, 2026-12-06);
  - durakta en az 4 tur var.

  Yeniden sorulan (`retry`) tur hiçbir zaman Bilge turu olmaz.
- **Sıklık:**
  - Uygun durakların yaklaşık üçte birinde gelir. Hangi durakta geleceği, durak kimliğinden türetilen sabit bir kuralla seçilir.
  - Günde en çok 2 kez gelir.
  - Bilge'nin ipucu verdiği bir durakta gelmez.
- **Akış:**
  1. Son turda Bilge "Ben deneyeyim!" der. Deneme modu görsel olarak ayrıdır: Bilge ortaya gelir, `thinking` pozunu alır, yanında küçük bir tahta durur. Bilge'nin hamlesi sırasında seçenekler kilitlidir.
  2. Bilge cevabını şablonun içinde, yavaşça ve abartılı biçimde verir. **Pilotta Bilge her zaman yanılır.** Hata çocukların tipik hatasıdır: bir eksik saymak, onluğu unutmak, kefeleri ters okumak.
  3. Anlatıcı sorar: "Sence Bilge doğru mu yaptı? Doğrusunu sen göster!" Çocuk hatayı şablonun kendi etkileşimiyle düzeltir: doğru seçeneğe dokunur ya da doğru kutuya sürükler. **Ayrı bir ✓/✗ yargı adımı yoktur.**
  4. Bilge kendine güler: "Hay aksi, karıştırdım! Sağ ol!" Doğru cevap, şablonun mevcut ipucu düzeneğiyle gösterilir ve anlatılır: nesneler `vo.sayi.N` ile tek tek sayılır, terazide bire bir eşleme çizgileri çıkar.
  5. Çocuk düzeltirken yanlış yaparsa "tekrar dene" çalmaz. Bilge "Birlikte bakalım" der ve normal ipucu akışı başlar.
- **Sayım:** Düzeltme adımı ustalığa normal bir tur gibi girer. Bilge turu **yıldızın yanlış sayısına girmez**.
- **Bilge'nin asla yanılmadığı yerler:** İpucu, giriş ve çözüm.
- **Görsel:** Mevcut pozlar kullanılır (`thinking`, `surprised`, `cheer`). Tahta kodla çizilir.
- **Dayanak:** Protégé etkisi (Chase ve ark. 2009) 5. ve 8. sınıfta bulundu. 6–9 yaşa taşınması bir varsayımdır ve pilotta gözlemle sınanır.

**Uygulama notu (M3, 2026-12-06).** B1 ve B2 şu kararlarla uygulandı:
- **Bilge turu durağın "son uygun" turudur.** "Son turda" ifadesi, durağın indeksi ≥ 2 olan son uygun turu diye uygulandı. Gerekçe, içerik sayımı (2. ve 3. sınıf Matematik ve Fen Bilimleri, en az 4 turlu 80 durak: 30'u 2., 50'si 3. sınıf): son turu uygun olan 11 durak var (2. sınıfta 4, 3. sınıfta 7) ve bunlardan seçilenler 2. sınıfta 0, 3. sınıfta 4'tür; kesin "son tur" kuralı 2. sınıfta pilotu hiç çalıştırmazdı. İndeksi ≥ 2 olan bir uygun turu bulunan durak 16'dır (2. sınıfta 7, 3. sınıfta 9); seçilenler `fnv1a(durak kimliği) % 3 == 0` ile 7 tanedir: 2. sınıfta 2, 3. sınıfta 5. Kapsam dışı: tahmin kipindeki turlar ve yeniden sorulan turlar. Gözlemde "mutlaka son tur olsun" istenirse tek satırlık değişiklik (`bilge_index`) yeter.
- **`sort_bins` süzgeci.** Yalnızca Fen Bilimleri'nin madde hâli (katı, sıvı, gaz) kutuları Bilge turu olabilir; diğer sınıflama turlarında Bilge yanılmaz.
- **Yanlış düzeltme.** Bilge turunda çocuğun ilk yanlışında "Birlikte bakalım." ve ilk ipucu gelir; `sfx.wrong` ve "tekrar dene" çalmaz. İkinci yanlışta çözüm gösterilir, tur yeniden sıraya girmez. "Birlikte bakalım." satırının ardından `vo.genel.cozum` ("Gel, birlikte bakalım…") çalar; sözcükler tekrar eder, öğretmen gözden geçirmesine bırakıldı (105. parti). `RoundResult.bilge` yıldız sayımına girmez. Teşekkür satırı günlük sayıya göre `hay_aksi.1..3` arasında döner (rastgelelik yok). Günde en çok 2 kez.
- **Seçilen duraklar ve ulaşım (düzeltme, 2026-12-06).** Seçilen 7 durağın hepsi Matematik'tir. Fen Bilimleri `sort_bins` yolu şu an ulaşılamazdır: madde hâli sınıflaması olan tek durak `g3.fen.u04.n01`'in `fnv1a % 3` değeri 2'dir, seçilmez. İlk taslaktaki n ≥ 4 eşiğiyle ünite sırasıyla ilk oynayışta (tekrar oturumu olmadan) 7 durağın yalnızca 4'ü uygundu ve dördü de 3. sınıftaydı. S14 kararıyla (B) eşik n ≥ 3 oldu: ilk oynayışta 5 durak uygundur, biri 2. sınıfta (`g2.matematik.u03.n03`), dördü 3. sınıfta (`g3.matematik.u01.n06`, `u03.n02`, `u03.n04`, `u03.n08`). Kalan iki durak (biri 2. sınıfta `g2.matematik.u03.n09`) yalnızca yeniden oynayışta uygun olur.
- **Ayar cihaz geneldir.** `settings.bilge_turns_enabled` profile değil cihaza bağlıdır (spec "veli panelinde aç/kapa" diyor, çocuk başına ayrım istemiyor); "Ses ve ekran" sekmesinde yalnızca en az bir profil 2. ya da 3. sınıfsa görünür. Çocuk başına istenirse alan profile taşınır.
- **B2 hedefleri.** Balon yalnızca haritada ve ders patikasında, oturum başına en çok bir kez (`AppState.wish_shown`) görünür. Bilge figürü yalnızca balonla birlikte belirir (boşta sessiz bir figür yok). Haritada hedefler bölgeler ve Ağaç Evi'dir. Patikada hedef yalnızca kurulmuş, saygı gerektirmeyen (bayrak direği değil) yapı oyuncağıdır; gelecekteki yapı hiçbir zaman gösterilmez. Teşekkür ("Ne güzel oldu!") yalnızca patikada yapı oyuncağına dokunulunca çalar, ardından Bilge çekilir. Balonda ve tahtada yazı yoktur; çocuk dokunmadıkça Bilge konuşmaz.

**B2 — Bilge'nin küçük istekleri** [PSY-M-01, OYN-02, VEL-05, UX-07]
- Haritada ve patikada Bilge ara sıra sözsüz bir düşünce balonuyla **hemen yapılabilecek** bir şey ister. Örnekler:
  - "Feneri yaksana" (tamamlanmış bir yapı).
  - "Balık kavanozunu pencereye koyalım" (Ağaç Evi).
  - "Harf Vadisi'ne gidelim."
- Balon gelecekteki bir ödülü göstermez.
- **Ne zaman görünür:** Oturum başına en çok bir kez. Ders sırasında, ilk yönerge çalarken, ön uyarıdan sonra ve oturum sonunda görünmez.
- **Biçim:** Balon durgundur. Dokunma alanı en az 128 px'tir. Çocuk dokunmadıkça Bilge konuşmaz.
- **Açık yasak:** Bilge isteği için beklemez, isteğini tekrarlamaz ve istek yapılmazsa üzülmez.

### Katman 4 — Sonraki aşama adayları (ilk sürümde yok)
- **Parmak kalkınca işleme** (WCAG 2.5.2): Cevabın basışta değil, parmak kalkınca işlenmesi. 16 şablonun girdi düzenini değiştirir [UX-01].
- **Kaldığı turdan devam:** Süre durağın ortasında dolarsa durak ertesi gün kaldığı turdan sürer [VEL].
- **Arka plan oyuncakları:** Harf Vadisi'nde patlatılan balonlar, Sayı Ormanı'nda mevcut `vo.sayi.*` satırlarıyla sayılan düşen meyveler. Önce gözlemle dikkat dağıtıp dağıtmadıklarına bakılır [OYN fikir 3].
- **Benim sayfam:** Çocuğun çıkartmalarla kendi resmini kurduğu bir sahne. Albümdeki çıkartmalara bugün dokunulamıyor (`sticker_album.gd:182`).
- **Birine sor** [OGR-12, VEL]: Mevcut "Evde" etkinlikleriyle birleştirilir. Soru uygulama tarafından seslendirilir ve bir aile sohbeti sorusudur. Oturum sonuna, ekrandan çıkışa bir köprü olarak bağlanır; her durakta gelmez.
- **İçerikte çeşitlilik** [OGR-09]: Ölçüt "art arda gelen duraklarda aynı tur dizisi"dir.
  - 1. sınıf Türkçe'de 28 durak aynı dizide oynanıyor. Bu dizi MEB'in ses öğretimi sırasıdır ve korunur.
  - Çeşitlilik şablonun içinden gelir: sesin başta, ortada ya da sonda olduğu görseller; sözcük yerine kısa cümle.
  - İşe 1. sınıf Türkçe'den başlanır.
- **Temaya gömülü mini oyuncaklar:** Gözlem, yapıların ve arka plan oyuncaklarının yetmediğini gösterirse ele alınır.
- **Ağaç Evi'ne ikinci alan:** Balkon gibi.

---

## 3. Ödülün biçimi, sıklığı ve sınırları

| Ödül ya da an | Tetikleyici | Sıklık | Biçim | Sınır |
|---|---|---|---|---|
| Yıldız | Durak bitti | Her durak | Yalnızca kazanılanlar, eşit sıcaklıkta satır | Kural değişmez |
| Çıkartma | Durak ilk kez bitti | Her yeni durak | Sonuç ekranında, kısa ve çeşitli satırla | Sabit, durağa özgü |
| Övgü | Doğru tur | Çeşitlenerek | Bilgilendirici ya da süreç övgüsü, poz ve efekt | Yardımlı turda yok |
| Yapı | Ünitenin bütün durakları ilk kez bitti | Ünite boyu 1–13 durak | Dokunarak inşa, kalıcı oyuncak | Sabit, eşit değer, sayaç yok |
| Ağaç Evi süsü | Ünite bitti | Yapıyla aynı anda | Rafta sessizce bulunur | Sayaç yok, katalog bitince durur |
| Bilge'nin deneme turu | Uygun durağın son turu | Uygun durakların yaklaşık üçte biri, günde en çok 2 | Tur içeriği | Yıldıza girmez, 2. ve 3. sınıf |
| Bilge'nin balonu | Harita ya da patika | Oturum başına en çok 1 | Hemen yapılabilecek istek | Gelecekteki ödül yok |
| Oturum sonu cümlesi | Süre doldu | Günde en çok 1 | Öğrenileni anar, ekrandan çıkışa köprü | "Yarın" yok |

**Hiçbir ödülde yapılmayacaklar:**
- Geri sayım, ilerleme çubuğu, "az kaldı" ya da "bir durak daha".
- Sayaca bağlı vaat.
- Kaçırılan ödülü gösteren boş yuva ya da silüet.
- Günlük giriş ödülü.
- Art arda gelen doğrularla yükselen ses ya da parıltı.
- Süreyle azalan ya da kaybolan ödül.
- Ünite sonunda ödüllerin üst üste yığılması.

**Süre sınırıyla etkileşim:**
- İnşa, oyuncak dokunuşları ve Bilge turu günlük süreye sayılır.
- Süre dolunca o anki animasyon biter (en çok 3 sn), sonra kapanılır.
- Ön uyarının davranışı R6'da ve S12'dedir.
- Süre dolmuşken harita, yapılar, albüm ve Ağaç Evi de açılmaz (`AppState.PLAY_SCENES`, bugünkü davranış).

---

## 4. Mimari

Saf mantık `scripts/core/` altında, sahnesiz ve GUT ile test edilir. Autoload'lar ince kalır.

| Dosya | Görev |
|---|---|
| `motivation_config.gd` | Bütün eşikler tek yerde: ön uyarı payı, kesme gecikmeleri (1 sn, 300 ms), kısalma için dinleme sayısı ve 7 günlük süre, Bilge turu koşulları ve sıklığı, animasyon üst sınırları. |
| `interrupt_policy.gd` | R1: Hangi satırın, hangi sınıfta, ne zamandan sonra ve hangi dokunuşla kesilebileceği. |
| `narration_policy.gd` | R2: Bir genel satırın tam mı kısa mı çalacağı (profil başına dinleme sayısı ve son dinleme günü). |
| `praise_picker.gd` | R3: Şablon × kip ya da ders anahtarı. İlk deneme, sonraki deneme ve yardımlı tur ayrımı. Art arda tekrar yok. Sözsüz turun seçimi. |
| `break_advisor.gd` | R6: Kalan süreye ve durak uzunluğuna göre uyarı, S12 davranışı. |
| `day_summary.gd` | R7: Oturum sonu cümlesi (bugün oynanan dersler, tamamlanan yapılar, yedek satır). |
| `unit_rules.gd` | Ünitenin tamamlanması, yeni tamamlanan ünitenin bulunması, yapı ve ek parça anahtarı, yapım alanının yalnızca o anki ünitede gösterilmesi. |
| `toy_steps.gd` | Oyuncak sözlüğünün adım dizisi: ışık, ziyaretçi, sallanma, parçacık, ses. Sahneler bunu oynatır. |
| `bilge_turn.gd` | B1: Uygunluk, sabit sıklık kuralı, günlük üst sınır, şablona göre Bilge'nin tipik hatasının üretimi. |
| `bilge_wish.gd` | B2: Hemen yapılabilecek isteğin seçimi ve görünme koşulları. |
| `tree_house_rules.gd` | Ünite tabanlı açılma, göç tabanı. |

**Veri:**
- `content/landmarks.json`: Tema → yapı anahtarı, oyuncak adımları, ek parça anahtarı, harita konumu, ad ve "ne işe yarar" ses satırı. Ünite → tema eşlemesi de burada tutulur. `ContentValidator` her ünitenin bir temaya, her temanın bir yapıya bağlı olduğunu ve anahtarların var olduğunu denetler.
- `content/tree_house.json`: Yaklaşık 30 süs ve her birinin oyuncak adımları.
- Kayıt (`save_schema.gd`): Profil başına şu alanlar eklenir. Şema sürümü değişmez (`main` zaten sürüm 3); eksik alanlar her sürümde varsayılanla doldurulur:
  - `heard`: satır → {sayı, son gün};
  - `decor_floor`;
  - `decor_seen`: "yeni" parıltısı için;
  - `bilge_turns`: {gün, sayı}.

  Tamamlanan üniteler düğüm verisinden türetilir. Göç açık süsleri korur.

**Sahne değişiklikleri:**
- `lesson_runner.gd`: R1, R6, R8, Bilge turu.
- `mini_game.gd`: R3, R11 ve Bilge modu kancaları (`play_proposed_answer`, düzeltme girişi). İlk dalgada 3 şablon ve `sort_bins`.
- `bilge_corner.gd`: `set_pose`.
- `narrator.gd`: Kesme, kısa sürüm, hoparlörün tam sürümü çalması.
- `subtitle_bubble.gd`: Kesmeden sonra altyazının görünür kalması.
- `result.gd`: R4, R5, R6.
- `region_path.gd`: Ünite bölümleri, yapım alanı, inşa, oyuncak, avatar, R2 işareti.
- `world_map.gd`: Yapı süsleri, Bilge balonu.
- `tree_house.gd`: Sayacın kalkması, "yeni" parıltısı, süs oyuncakları, oda sığası.
- `session_end.gd`: R7.
- `parent_panel.gd`, `profile_create.gd`: Katman 1b.

**Testler (TDD):**
- Her `scripts/core` dosyası için birim test.
- Entegrasyon testleri:
  - Hızlı tekrar dokunuşta ikinci yanlış sayılmaz ve ipucu adımı atlanmaz.
  - Ünitenin son durağından sonra inşa, yapı ve sessiz süs gelir.
  - Süre son turda dolarsa sonuç ekranı oynar, sonra kapanılır.
  - Ev düğmesi ustalığı kaydeder.
  - Bilge turu yıldızı değiştirmez.
  - Eski kayıtlara yeni alanlar varsayılanla eklenir, açık süsler korunur.
- Yasak deseni taraması:
  - Kodda ve içerikte `streak`, `countdown`, "az kaldı", "bir durak daha", "bir tur daha" ve "yarın" geçmez.
  - Bilge satırlarında `özled|bekliyorum|üzüldüm` geçmez.
  - Balon içeriğinde gelecekteki yapıların anahtarları geçmez.

---

## 5. Ölçme: gözlem protokolü [UX-09, PSY]

Uygulama analitik toplamaz. Ölçme için `docs/gozlem-protokolu.md` yazılır.

- **Ne zaman:** Katman 1'den önce bir kez (taban), her katmandan sonra bir kez.
- **Kimle:** Toplam 4–6 çocuk, her sınıftan en az biri. Aralarında okuma öncesi bir 1. sınıf çocuğu ve uygunsa dikkat farkı olan bir çocuk bulunur.
- **Nasıl:** Çocuk 15 dakika kendi başına oynar. Oturumlardan biri sesi kapalı ve altyazı açık, biri "hareketi azalt" açık oynanır.
- **Ne not edilir:**
  - Çocuğun "ne yapayım?" ya da "sıkıldım" dediği anlar.
  - Bir şeye kendiliğinden ikinci kez dokunduğu ya da güldüğü anlar.
  - Bilge turuna tepkisi.
  - Oturum sonunda kolayca bırakıp bırakmadığı.
- **Yorum:** Çocuğun ekrandan başka yere bakması tek başına sıkılma sayılmaz. Dikkat farkı olan bazı çocuklar dinlerken başka yere bakar.
- **Son soru:** Oturum sonunda çocuğa üç yüzlü bir gülen yüz ölçeğiyle "En çok neyi sevdin?" diye sorulur.
- **Etik:**
  - Velinin yazılı onamı ve çocuğun kendi dilinde rızası alınır. Çocuk istediği an bırakabilir.
  - Video, ses ya da ekran kaydı yapılmaz.
  - Notlarda ad ve tanı yazılmaz, yalnızca yaş bandı yazılır. Notlar özetlendikten sonra imha edilir.
  - Engel bilgisi KVKK'ya göre özel nitelikli kişisel veridir.

---

## 6. Aşamalandırma

Her aşama `main`'den açılan ayrı bir dalda ve kendi PR'ında yapılır. Her aşamanın görev planı `docs/superpowers/plans/` altında yazılır. Uygulama subagent-driven ve TDD ile yapılır.

| Aşama | Kapsam | Asset | Bağımlılık |
|---|---|---|---|
| M0 | Gözlem protokolü. Taban gözlemi sahip yapar. | — | — |
| M1 | Katman 1: R1–R11 | Ses yaklaşık 70 satır, 1 müzik adayı | M0 tabanı tercihen önce |
| M1b | Katman 1b: veli tarafı | Ses ve metin birkaç satır | M1 ile paralel |
| M2a | Katman 2 pilotu: 1. sınıf Türkçe (9 ünite, en uzun patika). Patika bölümleri, yapım alanı, inşa, oyuncak sözlüğü, avatar, Ağaç Evi'nin üniteye bağlanması, süs oyuncakları, kayıt göçü. | Görsel: 9 yapı, yapım alanı, tabela, yaklaşık 18 yeni süs. Ses yaklaşık 15 satır. 6–8 efekt. | M1 |
| M2b | Gözlemden sonra bütün bölgeler ve sınıflar, ek parçalar, harita | Görsel: kalan temalar (yaklaşık 20) ve ek parçalar. Ses yaklaşık 25 satır. | M2a ve gözlem |
| M3 | Katman 3: B1 pilotu ve B2 | Ses yaklaşık 20 satır, görsel yok | M1 |
| M4 | Gözleme göre Katman 4'ten seçim | Seçime bağlı | M2b, M3 ve gözlem |

M2a ile M3 birbirinden bağımsızdır. Yapılar ve süsler eklendiğinde mağaza metni ve tanıtım sayfası güncellenir [VEL-08].

### 6.1 Asset partileri (tahmini)
- `101-motivasyon-seslendirme.md` (M1): övgü, çıkartma, yıldız, uyarı ve oturum sonu satırları, kısaltılmış girişler, Harf Vadisi müzik adayı notu.
- `102-ada-yapilari-pilot.md` (M2a): 9 yapı (3/4 açı, dönen parça varsa ayrı katman), yapım alanı, tabela.
- `103-agac-evi-susleri-2.md` (M2a): yaklaşık 18 süs.
- `104-ada-yapilari-seslendirme.md` (M2a): yapı adları ve "ne işe yarar" cümleleri (öğretmen gözden geçirmesinden sonra).
- `105-bilge-deneme-seslendirme.md` (M3): Bilge turu ve balon satırları.

Dinlenme sahnesi için yeni görsel gerekmez: Ağaç Evi arka planı açık bir perdeyle kullanılır.

Görsel ve ses üretimine sahibin açık onayı olmadan başlanmaz. Kod asset beklemeden yer tutucuyla ilerler.

---

## 7. Ana spec'te değişecekler (onaydan sonra)
- **§3.2:** Süs eşiklerinin yerine "ünite tamamlanınca yapı ve süs" gelir.
- **§3.3:** 1. yanlış R1'e göre işler. Yardımlı turda övgü yoktur.
- **§3.5:** Ağaç Evi ünite tamamlamaya bağlanır ve sayaç kalkar. Yapılar eklenir. Yasaklar listesi, bu dokümanın §3'teki "yapılmayacaklar" listesiyle genişler.
- **§3.6:** Ön uyarı eklenir. Son turda tamamlanan durağın sonuç ekranı gösterilir. Oturum sonu R7'ye göre değişir. İlk kurulumda süre sınırı sorulur.
- **§4.2 ve §4.7:** Yeni `scripts/core` dosyaları eklenir, kayda profil alanları eklenir.

---

## 8. Övgü ve dil rehberi [OGR-05]

Aşağıdaki satırlar ilk denemedeki doğru içindir. Bütün satırlar öğretmen gözden geçirmesinden geçer.

| Şablon / kip | Satır |
|---|---|
| Ses (Türkçe) | "Sesi doğru duydun!", "Bu sesi tanıdın!" |
| `trace` | "Harfi doğru yönden yazdın!", "Rakamı yazdın!" |
| `syllable_build` | "Heceleri birleştirdin, sözcük oldu!" |
| `count_choose` | "Tek tek saydın, doğru buldun!" |
| `sort_bins` | "Benzerleri bir araya topladın!" |
| `drag_match` | "Her birini eşiyle buluşturdun!" |
| `sequence` | "Önce ne, sonra ne, buldun!" |
| `pattern` | "Örüntünün kuralını buldun!" |
| `balance` | "İki tarafı karşılaştırdın!" |
| `clock_money` saat / para | "Saati doğru kurdun!" / "Parayı doğru saydın!" |
| `fraction_pizza` | "Bütünü eş parçalara ayırdın!" |
| `grid` | "Yolu planladın!" |
| `chart_build` | "Verileri grafiğe yerleştirdin!" |
| `balloon_pop` | "Zihninden hesapladın!" |
| `story` | "Hikâyede bunu fark ettin!" |

- **Süreç övgüsü** (2. ve 3. denemedeki doğru): "Bir daha baktın ve buldun!", "Vazgeçmedin, buldun!"
- **Yardımlı tur:** "Birlikte bulduk!"
- **Kaçınılacak dil:**
  - Kişilik: "Çok zekisin", "En iyisi sensin".
  - Kontrol: "Böyle devam etmelisin".
  - Hatasızlık: "Hiç hata yapmadın".
  - Küçümseme: "Bu çok kolaydı", "Sonunda!".
  - Dışarıdan onay: "Annen seninle gurur duyacak".
  - Argo: "Helal olsun".
  - `scenario` turlarında ahlak dersi tonu: "Sen çok iyi bir çocuksun".
- **Terim:** "Kelime" yerine "sözcük" kullanılır.

---

## Açık sorular

**Karar (sahip, 2026-12-05):** Bütün sorular aşağıdaki önerilen seçimlerle onaylandı. S12'de A seçildi, S13'te ikinci yapı yapılacak. Ayrıntılar karar günlüğünde.

| # | Soru | Karar |
|---|---|---|
| S1 | Boş yıldız yuvaları kaldırılsın mı? | Evet. Yıldız satırları da eşit sıcaklıkta olsun (R5). |
| S2 | Tamamlanmamış ünitenin yeri nasıl görünsün? | Yalnızca o anki ünitede, vurgusuz bir yapım alanı. Dokununca küçük bir oyuncak tepkisi versin. Silüet olmasın. Ön uyarıdan sonra ve oturum sonunda görünmesin. |
| S3 | Sınıf değişince önceki yapılar ne olsun? | Önceki yapılar kalsın. Yeni sınıfta aynı temanın ünitesi bitince yapıya bir ek parça gelsin. |
| S4 | Ağaç Evi ünite tamamlamaya bağlansın mı? | Evet. Sayaç kalksın, süs rafta sessizce bulunsun, katalog yaklaşık 30 olsun. |
| S5 | Bilge turu ustalığa ve yıldıza sayılsın mı? | ✓/✗ yargısı olmasın. Düzeltme adımı ustalığa sayılsın, yıldıza sayılmasın. |
| S6 | "Uyku zamanı" ifadesi kalsın mı? | "Dinlenme zamanı" olsun. Gündüz sahnesi kullanılsın, "yarın" sözü kalksın. |
| S7 | Ev düğmesine basılınca ne olsun? | Ustalık kaydedilsin, durak baştan başlasın, onay sorusu olmasın. |
| S8 | Bilge'nin balonu ne göstersin? | Yalnızca hemen yapılabilecek bir istek. Oturum başına en çok bir kez görünsün. |
| S9 | Varsayılan süre sınırı ne olsun? | İlk kurulumda sorulsun, önceden seçili seçenek olmasın, öneri 15 ya da 20 dk olsun. Sürenin bütün çocuklar için ortak olduğu yazılsın. |
| S10 | İkinci bir açık durak olsun mu? | Hayır. MEB sırası korunsun. |
| S11 | Bilge turu hangi sınıflarda olsun? | Yalnızca 2. ve 3. sınıfta. |
| **S12** (yeni) | Ön uyarıdan sonra, uyarılan durak bitince ne olsun? | **A (önerilen):** Uyarılan durak son durak olur. Bilge "Bugünlük burada duralım" der ve dinlenme ekranı açılır. Kalan dakikalar sayaçta kalır, sınır uzamaz; başka bir profil ya da sonraki oturum bu süreyi kullanabilir.<br>**B:** Çocuk yeni bir durağa başlayabilir. Süre o durağın ortasında dolabilir. |
| **S13** (yeni) | Uzun ünitelerde ikinci bir yapı olsun mu? | 8 ve daha fazla duraklı ünitelerde (1. sınıf Türkçe ve Matematik, 2. ve 3. sınıf Matematik), içerikteki konu sınırında ikinci ve ayrı bir yapı olsun. Yapı tahta tahta büyümesin. |
| **S14** (yeni, M3) | Bilge deneme turu pilotunun erişimi dar kalıyor: ilk oynayışta yalnızca 4 durak (hepsi 3. sınıf Matematik) uygun. Böyle kabul edelim mi, yoksa genişletelim mi? | **A:** Olduğu gibi kalsın.<br>**B:** Ustalık eşiğini n ≥ 3'e indir.<br>**C:** Seçimi her üçüncü yerine her ikinci uygun durağa çıkar (mod 2).<br>**Karar (sahip, 2026-12-06): B.** Eşik zorluk artışının en az tur sayısıyla (3) aynı oldu; ⅓ seçim kuralı korundu. |
