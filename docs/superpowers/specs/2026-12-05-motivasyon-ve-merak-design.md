# Bilgi Adası — Motivasyon ve Merak (Spec taslağı)

- **Tarih:** 2026-12-05
- **Durum:** Taslak (aşama 2). Uzman istişaresi (aşama 3) ve son değerlendirme (aşama 4) bekleniyor. Uygulama sahibin açık "başla" onayından sonra başlar.
- **Ana spec:** `docs/superpowers/specs/2026-10-04-bilgi-adasi-design.md`. Bu doküman ana spec'in §3.2, §3.3, §3.5 ve §3.6 bölümlerini genişletir. Çelişen yerler aşağıda "Ana spec'te değişecekler" başlığında listelenir.
- **Araştırma:** `docs/research/2026-12-05-motivasyon-arastirmasi.md`. Bu dokümanda kaynaklar kısa adıyla anılır; tam künye ve bağlantılar oradadır.
- **Seçilen yönelim:** Katmanlı yönelim (sahip kararı, 2026-12-05). Ünite sonu mini oyunu ilk sürümün merkezinde değil.

---

## 1. Amaç ve ölçüt

### 1.1 Amaç
6–9 yaşındaki çocuk Bilgi Adası'nı oynarken sıkılıp "başka oyun açayım" dememeli. Bunun için oyun içinde ilgiyi ve merakı canlı tutan çeşitlilik, sürpriz ve küçük sevinç anları kurulur.

### 1.2 Ölçüt ve gerilim
İlk istek "çocuğun oyunda kalmasını sağlamak" diye başladı. Bu hedef, projenin kalıcı kurallarıyla gerilim içindedir:
- spec §3.5'teki yasaklar: kutu açma, şans, seri baskısı, süre baskısı, sosyal karşılaştırma;
- veli günlük süre sınırı;
- bildirim ve "geri gel" baskısı yasağı.

Bu yüzden ölçüt **oturum süresi değildir**. Ölçüt şudur:

> Çocuk oynadığı sürece sıkılmaz, keyifle öğrenir ve ertesi gün kendi isteğiyle geri gelmek ister. Bırakması gerektiğinde de kolayca bırakır.

Bu dokümandaki hiçbir özellik oturumu uzatmak için tasarlanmaz. Bir öneri yalnızca oturumu uzattığı için çekici görünüyorsa reddedilir.

### 1.3 Araştırmadan çıkan ilkeler
1. **Sıkılma dakika ölçeğinde, dersin içinde olur.** Görev çok kolay ya da çok zor gelir, aynı şey tekrar eder, çocuk ne yapacağını bilemez ya da hiç seçim hakkı olmaz (Pekrun ve Goetz 2024). İlk kaldıraç dersin içidir. Ünite sonunda gelecek bir ödül oraya yetişemez.
2. **Merakı öğrenilebilir yenilik besler, rastgelelik beslemez** (Loewenstein 1994, Oudeyer 2018). Çocuk neyin keşfedilebileceğini görür, ama içerik sürprizdir. Sürpriz sabit kuralla gelir.
3. **Beklenen ve performansa bağlı ödül, çocukta içten gelen isteği düşürür.** En zararlı durum, en yüksek ödülü kaçırmaktır (Deci, Koestner ve Ryan 1999). Ödül bir tamamlanmayı kutlar; tekrara ya da sayaca bağlanmaz (DSA Madde 28 kılavuzu §61(b)).
4. **Öğrenme bedel, oyun ödül olmamalı.** Öğrenme oyunun içine gömülür. Habgood ve Ainsworth (2011) 7–8 yaşta, öğrenmenin oyun mekaniğine gömüldüğü sürümün daha iyi öğrettiğini buldu. Ödülün etkisi alanda tartışmalıdır (Cameron ve Pierce 1994'e karşı Deci ve ark. 1999), ama somut ve beklenen ödülün çocuklarda daha zararlı olduğu bulgusu tasarımda esas alınır.
5. **Övgü bilgilendirici olur.** Ne başarıldığını söyler. "Aferin, böyle devam etmelisin" gibi kontrol eden dil kullanılmaz.
6. **Karakter sevinir ama asla suçlamaz, özlem ya da kayıp diliyle bağlamaz** (Radesky ve ark. 2022, FTC 2022).

### 1.4 Değişmeyen sınırlar
- Kutu açma, şans mekaniği, nadirlik kademesi ya da kopya ödül yok.
- Seri ve "her gün gel" ödülü yok.
- Süre baskısı, geri sayım, ceza ve can kaybı yok.
- Sosyal karşılaştırma yok.
- Bildirim yok, "geri gel" mesajı yok. Bilge çıkışta üzülmez.
- Ağ isteği, analitik, reklam ve satın alma yok.
- Hiçbir yeni özellik günlük süre sayacını durdurmaz ve süre sınırını aşmanın yolu olamaz.
- Kullanıcıya görünen bütün metinler `content/strings.tr.json` ve `content/voice_lines.tr.json` içindedir ve bütün yönergeler seslendirilir.
- Yeni öğrenme çıktısı kodu yazılmaz. Bütün turlar mevcut, doğrulanmış çıktılara bağlı kalır.

---

## 2. Katmanlar

Katmanlar zaman ölçeğine göre sıralıdır: dakika, durak, ünite ve sonrası. Uygulama sırası §6'dadır.

### Katman 1 — Dersin içi: ritim ve geri bildirim (dakika ölçeği)

Bu katmanın hedefi, çocuğun beklemeden, tekrar dinlemeye zorlanmadan ve aynı cümleyi yüzlerce kez duymadan oynamasıdır.

| # | Değişiklik | Bugün | Öneri |
|---|---|---|---|
| R1 | **Dokununca kesilen anlatım** | İlk yanlışta "tekrar dene" satırı ve yönergenin tamamı okunur, bu sırada dokunmalar tutulur (`scenes/ui/lesson_runner.gd:347-356`). | Yönerge yine okunur, ama çocuk ekrana dokununca kesilir ve cevap verebilir. İpucu adımları (2. ve 3. yanlış) bugünkü gibi bekletilir. Hoparlör düğmesi her zaman çalışır. |
| R2 | **Daha önce duyulan genel satırlar kısalır** | Patikaya her dönüşte "Parlayan taşa dokun, başlayalım!" çalar (`region_path.gd:96`). Sonuç ekranı satırları her durakta sırayla beklenir (`result.gd:69,78,87`). | Genel yönlendirme satırlarından (`vo.genel.*`) her biri profil başına ilk birkaç dinlemede tam çalar, sonra kısalır ya da yalnızca efektle geçer. Hangi satırların kısalacağı listede tutulur. Durak girişleri ve tur yönergeleri hiç kısalmaz, çünkü öğretici. |
| R3 | **Bilgilendirici ve çeşitli övgü** | Her doğru turda beş genel övgüden biri çalar: "Aferin!" ve benzerleri (`mini_game.gd:129`). Sınıf başına yaklaşık 400 tur var. | Şablona özgü, ne yapıldığını söyleyen satırlar gelir: "Heceleri birleştirdin!", "Saati kurdun!", "Doğru kutuya koydun!". Şablon başına 3 satır olur; aynı satır art arda gelmez. Bazı turlarda söz yerine Bilge'nin sevinç pozu ve efekt kullanılır. Kontrol eden dil ("-meli/-malı") kullanılmaz. |
| R4 | **Sonuç ekranı kısalır ve değişir** | Yıldız, yıldız satırı, çıkartma, çıkartma satırı, süs ve süs satırı sırayla gelir. `vo.genel.cikartma` hep aynı satırdır. | Yıldızlar ve çıkartma birlikte gelir. Çıkartma satırının 4–5 çeşidi olur ve satır, çıkartmanın neyi temsil ettiğini söyleyebilir. Dokununca sıra hızlanır. |
| R5 | **Yıldız sunumu** (PSY-19) | Sonuç ekranında ve patikada kazanılmamış yıldızlar boş yuva olarak görünür. | Yıldız kuralı aynen kalır (§3.2), yalnızca kazanılan yıldızlar gösterilir, boş yuva gösterilmez. **Açık soru S1.** |
| R6 | **Süre ön uyarısı ve ödülün gösterilmesi** (PSY-17) | Süre dolmadan uyarı yok; `SessionTimer.remaining_seconds()` hiçbir ekranda kullanılmıyor. Süre son turda dolarsa durak tamamlanıyor ve ödül kaydediliyor, ama sonuç ekranı atlanıp doğrudan oturum sonuna geçiliyor (`result.gd` `enter`, `lesson_runner.gd:254`). | Kalan süre bir durak için yetmeyecekse (eşik `motivation_config.gd`'de, öneri 3 dk) Bilge yeni durağa girerken söyler: "Bu duraktan sonra dinlenme zamanı." Durak yine oynanır. Süre durağın ortasında dolarsa bugünkü kural geçerlidir (tur biter, ödül yoktur). Durak tamamlandıysa sonuç ekranı oynar, sonra oturum sonuna geçilir. |
| R7 | **Oturum sonu çocuğa ne yaptığını söyler** (PSY-17 önerisi) | Gün ortasında da "Uyku zamanı!" denir. Tek düğme "Bir büyüğünü çağır"dır. | Bilge bugün yapılanı sayısız, sıcak bir cümleyle anar: "Bugün köprüyü tamamladın!" ya da "Bugün yeni harfler öğrendin!". "Dinlenme zamanı" denir, gece görseli kalabilir. Düğme aynı kalır. **Açık soru S6.** |
| R8 | **Ev düğmesiyle çıkış** | Onaysız çıkar ve oynanan turlar kaydedilmez (`lesson_runner.gd:423-427`). | Süre dolduğundaki gibi oynanan turların ustalığı kaydedilir (`record_partial`). Onay sorusu eklenmez. **Açık soru S7.** |
| R9 | **Müzik döngüleri** | Harf Vadisi müziği 39,5 sn'lik bir döngü, oysa en uzun patika (1. sınıf Türkçe, 65 durak) bu bölgede. | Harf Vadisi için en az 90 sn'lik CC0 bir aday dinletilir. Seçimi sahip yapar. Diğer parçalar geçici seçim notuna göre ayrıca değerlendirilir. |
| R10 | **Uzun girişler** | 2 giriş 10 sn'yi aşıyor: `vo.g3.fen.u02.n01.intro` (12,0 sn) ve `vo.g3.fen.u03.n02.intro` (10,4 sn). | Metinler kısaltılır ve yeniden seslendirilir. Ses üretimi sahibin onayıyla yapılır. |

### Katman 2 — Ada canlanıyor: ünite sonu anı (gün ölçeği)

**Fikir.** Her ünitenin bölgede bir **yapısı** vardır: köprü, fener, değirmen, kuyu, kuşluk, sera gibi. Çocuk ünitenin bütün duraklarını bitirince yapı tamamlanır ve hem patikada hem haritada kalıcı olarak görünür. Ödül bir eşya değil, dünyanın değişmesidir.

**Akış.**
1. Ünitenin son durağı ilk kez bitince sonuç ekranından sonra patikaya dönülür. Kamera ünitenin yapısına kayar.
2. Yapı kısa ve yumuşak bir animasyonla belirir (en çok 3 sn). "Hareketi azalt" açıksa doğrudan görünür. Bilge yapıyı adıyla anar: "Köprü tamamlandı! Artık hayvanlar dereden geçebilir."
3. Yapı **dokunulabilir bir oyuncaktır**. Dokununca küçük bir şey olur: değirmen döner, fener yanar, köprüden bir hayvan geçer, kuyudan su sesi gelir. Skor, hedef ve süre yoktur. Çocuk istediği kadar dokunabilir, istediği an yoluna devam eder.
4. Yapı hem patikada hem haritadaki bölgede görünür ve her zaman dokunulabilir. Ada, çocuğun yaptıklarıyla değişir.

**Patikada ünite bölümleri.** Patika, ünitelere görsel olarak bölünür. Her ünitenin başında küçük bir bayrak ya da tabela vardır. Ünitenin yapısı, bölümün sonunda durur. Tamamlanmamış ünitelerin yerinde ortak bir "yapım alanı" görseli durur (kazıklar ve ip). Yapının silüeti gösterilmez; böylece neyin geleceği sürpriz kalır, ama "burada bir şey olacak" bilgisi görünür (bkz. §3, **Açık soru S2**).

**Sürpriz kuralı.** Hangi ünitenin hangi yapıyı açtığı sabittir ve `content/landmarks.json` içinde tanımlıdır. Her çocukta aynıdır. Yapıların hepsi eşit değerdedir, nadirlik yoktur. Çocuk ikinci üniteden sonra "ünite bitince bir yapı gelir" bilgisini öğrenir; bu kabul edilir. Merak, *hangi* yapının geleceği ve yapının *ne yaptığı* üzerinde kalır. Tasarım, çocuk ödülü tamamen beklediğinde de savunulabilir olmalıdır: yapı bir ücret değil, dünyanın bir parçasıdır.

**Sınıf değişince.** Ada profilin o anki sınıfının ünitelerini gösterir. **Açık soru S3.**

**Ağaç Evi bağı** (PSY-04 ve uzun kuyruk sorunu):
- Yeni süs, yıldız toplamına değil **ünite tamamlamaya** bağlanır: her ünite bir süs açar.
- Süs kataloğu 12'den, bir sınıfın ünite sayısını karşılayacak şekilde en az 28'e çıkar. Kataloğun sonuna gelen çocuk için süs açılmaz, ama yapılar devam eder.
- Yıldız sayacı ("33 / 50") ve "biraz daha yıldız toplayalım" satırı çocuk ekranından kalkar. Kilitli yuva yerine rafta yalnızca açılmış süsler durur.
- Göç: daha önce açılmış süsler kilitlenmez. Göç anındaki açık süs sayısı profilde taban olarak saklanır.
- **Açık soru S4.**

**Temaya gömülü mini oyuncak (ertelendi, Katman 4 adayı).** Ünite sonunda 30–90 sn'lik, temaya bağlı, başarısızlığı olmayan bir mini oyuncak. Örnekler: Sayı Ormanı'nda ritim davulu, Harf Vadisi'nde harf balonları, Hayat Kasabası'nda süsleme, Keşif Laboratuvarı'nda basit bir fizik oyuncağı. İlk sürümde bunun yerini dokunulabilir yapı alır. Gözlem (§5) yapıların yetmediğini gösterirse Katman 4'te ele alınır.

### Katman 3 — Bilge bir karakter olur

Bugün Bilge çoğunlukla bir anlatıcıdır. 3.670 ses satırının 425'i Bilge'nindir ve hiçbiri bir şey istemez, yanılmaz ya da güldürmez. Bu katman Bilge'ye istekleri ve mizahı olan bir karakter rolü verir.

**B1 — "Bilge yanılıyor" pilotu (yalnızca 2. ve 3. sınıf).**
- **Ne zaman:** Durağın son turu şu koşulda bu moda geçer: turun çıktısının ustalık tahmini ≥ 0,8 olmalı, yani çocuk konuyu zaten biliyor. Bu, "çok kolay" sıkılmasına meydan okuma olarak cevap verir ve kavram yanılgısı riskini düşürür.
- **Ne olur:** Bilge "Ben deneyeyim!" der ve bir cevap verir. Çocuğa sorulur: "Bilge doğru mu yaptı?" Çocuk iki büyük düğmeden birine dokunur (✓ / ✗). Bilge yanlış yaptıysa çocuk doğru cevabı seçer. Tur her zaman doğru cevabın gösterilmesi ve anlatılmasıyla biter.
- **Bilge'nin doğru mu yanlış mı yapacağı:** Durak kimliğinden türetilen sabit bir kuralla belirlenir; her çocukta aynıdır. Bilge bazen doğru yapar, böylece çocuk her seferinde "yanlış" demeyi öğrenmez. Bu bir ödül değil, tur içeriğidir.
- **Şablonlar (ilk dalga):** `listen_find`, `count_choose`, `sort_bins`, `drag_match`. Bunlarda tek bir cevap gösterilebilir.
- **Tepkiler:** Bilge yanıldığını görünce kendine güler: "Hay aksi, karıştırdım! Sağ ol!" Asla üzülmez ve çocuğu suçlamaz. Mevcut pozlar (`surprised`, `thinking`, `cheer`) kullanılır, yeni görsel gerekmez.
- **Ustalık:** Çocuğun ✓/✗ kararı ve doğru seçimi normal tur sonucu gibi işlenir. **Açık soru S5.**
- **Dayanak:** öğreterek öğrenme ve "protégé etkisi" (Chase ve ark. 2009). Araştırma 5. ve 8. sınıfla yapıldı; 6–9 yaşa taşınması bir varsayımdır ve uzman istişaresinde ayrıca sorulur.

**B2 — Bilge'nin küçük istekleri.** Haritada ve patikada Bilge ara sıra sözsüz bir düşünce balonuyla bir şey ister. Balonda tamamlanmamış bir yapının küçük resmi ya da Ağaç Evi'nde bir süs görünür. İstek sabit kurala bağlıdır (sıradaki ünitenin yapısı) ve hiçbir zaman süre ya da kayıp dili taşımaz. Çocuk balona dokunursa Bilge isteğini tek cümleyle söyler. Bu, Sago Mini gözleminin karşılığıdır: çocuğa sözsüz bir yön verir. **Açık soru S8.**

### Katman 4 — Sonraki aşama adayları (ilk sürümde yok)
- **Benim sayfam:** Kazanılan çıkartmalar damgaya dönüşür, çocuk onları bir bölge sahnesine yerleştirip kendi resmini kurar. Skor ve hedef yoktur. Albümdeki çıkartmalara bugün dokunulamıyor (`sticker_album.gd:182`).
- **Birine sor:** Durak sonunda isteğe bağlı bir düğme. Çocuk, az önceki duraktan bir soruyu evdeki birine sorar ve cevabı kendisi değerlendirir. Puan yoktur, kimse yoksa atlanır (Takeuchi ve Stevens 2011, birlikte medya kullanımı).
- **Temaya gömülü mini oyuncaklar:** Katman 2'de anlatılan, ertelenen öğe.
- **Tek şablonlu duraklara karışım:** Bütün turları aynı şablonla oynanan durak sayısı 1. sınıfta 48, 2. sınıfta 46, 3. sınıfta 19. Bu duraklara mevcut çıktılarla başka bir şablondan bir tur eklemek içerik ve seslendirme işidir; öğretmen gözden geçirmesi gerekir.
- **Ekran dışı hareket molası:** Bilge'yle "üç kez zıpla". Hareket molasının kanıtı öğretmenin yönettiği sınıf içindir; tabletle tek başına oynayan çocukta işe yarayıp yaramadığı gözlemle sınanmalı.

---

## 3. Ödülün biçimi, sıklığı ve sınırları

| Ödül ya da an | Tetikleyici | Sıklık (1. sınıf, tahmini) | Biçim | Sınır |
|---|---|---|---|---|
| Yıldız | Durak bitti | Her durak | Yalnızca kazanılan yıldızlar gösterilir | Kural değişmez (§3.2) |
| Çıkartma | Durak ilk kez bitti | Her yeni durak | Albüme eklenir, sonuç ekranında kısa satırla gelir | Sabit, durağa özgü |
| Bilgilendirici övgü | Doğru tur | Her tur, çeşitlenerek | Şablona özgü satır ya da Bilge pozu ve efekt | Kontrol eden dil yok |
| Yapı | Ünitenin bütün durakları ilk kez bitti | 112 durakta 21 kez (yaklaşık 5 durakta bir) | Patikada ve haritada kalıcı, dokunulabilir oyuncak | Sabit sıra, eşit değer, sayaç yok |
| Ağaç Evi süsü | Ünite bitti | Yapıyla aynı an | Rafa gelir | Sayaç yok, katalog bitince durur |
| Bilge yanılıyor | Son tur ve ustalık tahmini ≥ 0,8 | Durak başına en çok 1 (2–3. sınıf) | Tur içeriği | Her zaman doğru cevapla biter |
| Oturum sonu cümlesi | Süre doldu | Günde en çok 1 | Yapılanı anan tek cümle | Kayıp ya da özlem dili yok |

**Hiçbir ödül için yapılmayacaklar:**
- Geri sayım, ilerleme çubuğu ya da "az kaldı" göstergesi.
- Sayaca bağlı vaat ("3 durak daha oyna, …").
- Kaçırılan ödülü gösteren boş yuva ya da silüet.
- Günlük giriş ödülü.
- Ödülün süreyle azalması ya da kaybolması.

**Süre sınırıyla etkileşim:**
- Yapı animasyonu, oyuncak dokunuşları ve Bilge'nin turu günlük süreye sayılır.
- Süre dolunca o anki animasyon biter (en çok 3 sn), sonra oturum sonuna geçilir. Bu, sonuç ekranının bugünkü davranışıyla aynıdır.
- Ön uyarı (R6) yalnızca bilgi verir. Uyarıdan sonra çocuk yeni bir durağa başlayabilir.
- Süre dolmuşken yapılar ve albüm de açılmaz (`AppState.PLAY_SCENES`, bugünkü davranış).

---

## 4. Mimari

Saf mantık `scripts/core/` altında, sahnesiz ve GUT ile test edilir. Autoload'lar ince kalır.

| Dosya | Görev |
|---|---|
| `scripts/core/motivation_config.gd` | Bütün eşikler tek yerde: ön uyarı süresi, kısalma için dinleme sayısı, Bilge turu ustalık eşiği, animasyon üst sınırı. |
| `scripts/core/unit_rules.gd` | Ünitenin tamamlanma durumu; bir `record_node` sonucunun yeni bir ünite tamamlayıp tamamlamadığı; ünitenin yapı anahtarı. |
| `scripts/core/praise_picker.gd` | Şablona göre övgü satırı seçimi; art arda tekrar yok; bazı turlarda yalnızca poz ve efekt. |
| `scripts/core/narration_policy.gd` | Bir genel satırın tam mı, kısa mı çalacağına karar verir. Profil başına dinleme sayısı alır. |
| `scripts/core/break_advisor.gd` | Kalan süreye ve durak uzunluğuna göre ön uyarı gerekip gerekmediğine karar verir. |
| `scripts/core/bilge_turn.gd` | Bir turun Bilge moduna uygunluğu (sınıf, şablon, son tur, ustalık tahmini) ve Bilge'nin cevabı (sabit kuralla doğru ya da yanlış, hangi yanlış). |
| `scripts/core/day_summary.gd` | Oturum sonu cümlesinin seçimi (bugün tamamlanan yapılar, dersler). Sayı seslendirmez. |
| `scripts/core/tree_house_rules.gd` | Ünite tabanlı açılma; göç tabanı. |

**Veri:**
- `content/landmarks.json`: ders, sınıf, ünite sırası, yapı anahtarı, oyuncak davranışı (döner, yanar, geçer, ses), haritadaki konum (bölgeye göre 0–1 oranı) ve ses satırı anahtarı. `ContentValidator` her ünitenin bir yapısı olduğunu ve anahtarların var olduğunu denetler.
- `content/tree_house.json`: katalog en az 28 süse çıkar.
- Kayıt (`save_schema.gd` sürüm 3):
  - profil başına `heard` (genel satır anahtarı → dinleme sayısı) ve `decor_floor`;
  - `nodes` ve `units` verisi türetilir, ayrıca saklanmaz;
  - göç, mevcut açık süsleri korur.

**Sahne değişiklikleri:**
- `lesson_runner.gd`: R1, R8, Bilge turu.
- `mini_game.gd`: R3, ayrıca Bilge modu için `show_proposed_answer(answer)` kancası; ilk dalgada 4 şablon.
- `result.gd`: R4, R5, R6.
- `region_path.gd`: ünite bölümleri, yapılar, kamera kayması, R2.
- `world_map.gd`: yapı bindirmesi, Bilge balonu.
- `tree_house.gd`: sayacın kaldırılması.
- `session_end.gd`: R7.

**Testler (TDD):**
- Her `scripts/core` dosyası için birim test.
- Entegrasyon testleri:
  - ünitenin son durağı → yapı açılır → Ağaç Evi süsü gelir;
  - süre son turda dolar → sonuç ekranı oynar → oturum sonuna geçilir;
  - ev düğmesi → ustalık kaydedilir;
  - göç sürüm 2 → 3 açık süsleri korur.
- Yasak deseni taraması: `streak`, `countdown`, "az kaldı", "bir tur daha" ve benzerleri hiçbir içerikte ve kodda yok.

---

## 5. Ölçme: gözlem protokolü

Uygulama analitik toplamaz. Başarı, sahibin ve gönüllü ailelerin yaptığı küçük gözlemlerle ölçülür. `docs/gozlem-protokolu.md` yazılır.

- **Ne zaman:** Katman 1'den önce bir kez (taban), her katmandan sonra bir kez.
- **Kimle:** Her sınıftan 1–2 çocuk, toplam 4–6 çocuk. Çocuk 15 dakika kendi başına oynar, yetişkin yalnızca izler.
- **Ne not edilir:**
  - Çocuğun gözünü ekrandan ayırdığı ya da iç çektiği anlar ve o an ekranda ne olduğu.
  - Çocuğun "ne yapayım?" ya da "sıkıldım" dediği anlar.
  - Çocuğun bir şeye kendiliğinden ikinci kez dokunduğu ya da güldüğü anlar.
  - Oturum sonunda çocuğun kolayca bırakıp bırakmadığı.
- **Gizlilik:** Kayıt cihazda kalmaz, yalnızca yetişkinin el notları tutulur. Çocuğun adı yazılmaz.

---

## 6. Aşamalandırma

Her aşama `main`'den açılan ayrı bir dalda ve kendi PR'ında yapılır. Her aşamanın kendi görev planı `docs/superpowers/plans/` altında yazılır. Uygulama subagent-driven ve TDD ile yapılır.

| Aşama | Kapsam | Asset | Bağımlılık |
|---|---|---|---|
| M0 | Gözlem protokolü dokümanı. Taban gözlemi sahip yapar. | — | — |
| M1 | Katman 1: R1–R10 | Ses: yaklaşık 60 satır. Müzik: 1 aday. | M0 tabanı tercihen önce |
| M2 | Katman 2: patika bölümleri, yapılar, dokunulabilir oyuncak, harita bindirmesi, Ağaç Evi ünite bağı, kayıt göçü | Görsel: yaklaşık 30 yapı, 1 yapım alanı, en az 16 yeni süs. Ses: yaklaşık 35 satır. Efekt: 6–8. | M1 |
| M3 | Katman 3: Bilge yanılıyor pilotu (2–3. sınıf, 4 şablon), Bilge balonu | Ses: yaklaşık 20 satır. Görsel yok. | M1 |
| M4 | Gözlem sonucuna göre Katman 4 adaylarından seçim | Seçime bağlı | M2, M3 ve gözlem |

M2 ile M3 birbirinden bağımsızdır, sırası değişebilir.

### 6.1 Asset ihtiyacı (tahmini)

**Görseller.** Hepsi kil stilinde, metinsiz ve şeffaf arka planlı. Partiler: `asset-requests/101-ada-yapilari.md` ve `102-agac-evi-susleri-2.md`.
- Yapılar: ders başına, ünite sırasına göre ve sınıflar arasında paylaşılabilir. Matematik 7, Türkçe 9, Hayat Bilgisi 6, Fen Bilimleri 8: toplam 30.
- 1 ortak yapım alanı (kazıklar ve ip).
- 1 ünite tabelası.
- En az 16 yeni Ağaç Evi süsü.

**Sesler.** Partiler: `103-motivasyon-seslendirme.md` ve `104-ada-yapilari-seslendirme.md`.
- Şablon başına 3 övgü (16 şablon, yaklaşık 48 satır; ilk dalgada en çok kullanılan 8 şablon, 24 satır).
- 5 çıkartma satırı çeşidi.
- 2 ön uyarı satırı.
- 4–6 oturum sonu cümlesi.
- 2 kısaltılmış giriş.
- 30 yapı satırı.
- Yaklaşık 15 Bilge turu satırı.
- Yaklaşık 5 Bilge isteği satırı.
- Seslendirme mevcut yerel akışla yapılır: VoxCPM2 temel ses ve `rules.py`.

**Efektler ve müzik.**
- 6–8 oyuncak efekti (döner, yanar, su, çan, hayvan adımı): Kenney CC0 ya da earshot ile, kayıtlarıyla birlikte.
- 1 Harf Vadisi müzik adayı (CC0).

**Kural.** Görsel ve ses üretimine sahibin açık onayı olmadan başlanmaz. Partiler aşamanın görev planıyla birlikte yazılır. `AssetRegistry` yer tutucuları sayesinde kod asset beklemeden ilerler.

---

## 7. Ana spec'te değişecekler (onaydan sonra)

- **§3.2 Çekirdek döngü:** "ağaç evi için süs eşyası (eşiklerde)" yerine "ünite tamamlanınca yapı ve süs".
- **§3.3 Hata ve ipucu akışı:** 1. yanlıştaki yönerge tekrarı dokununca kesilebilir.
- **§3.5 Ödül sistemi:** Ağaç Evi eşikleri ünite tamamlamaya taşınır, sayaç kaldırılır; yapılar eklenir; yasaklar listesine şunlar eklenir: "geri sayım, 'az kaldı' göstergesi, sayaca bağlı vaat, günlük giriş ödülü, kaçırılan ödülü gösteren boş yuva".
- **§3.6:** Süre dolunca davranışa ön uyarı ve sonuç ekranının gösterilmesi eklenir; "Uyku zamanı" ifadesi gözden geçirilir.
- **§4.2:** yeni `scripts/core` dosyaları.
- **§4.7:** kayıt sürüm 3.

---

## Açık sorular

- **S1 — Boş yıldız yuvaları (R5):** Kazanılmayan yıldızların boş yuvası sonuç ekranında ve patikada kaldırılsın mı? Önerilen seçim: kaldırılsın, yıldız kuralı aynen kalsın. Gerekçe: Deci ve ark. 1999'a göre en yüksek ödülü kaçırma bilgisi en zararlı durum; ayrıca PSY-19.
- **S2 — Tamamlanmamış ünitenin yeri:** Ortak bir "yapım alanı" mı görünsün, yoksa hiçbir şey mi? Önerilen seçim: yapım alanı görünsün, yapının silüeti görünmesin. Gerekçe: çocuk bir şeyin geleceğini bilir, içerik sürpriz kalır; silüet ise "eksiği gösteren boş yuva" olurdu.
- **S3 — Sınıf değişince ada:** Ada yalnızca o anki sınıfın yapılarını mı göstersin, yoksa önceki sınıflarda tamamlanan yapılar da bir yerde (Ağaç Evi penceresi gibi) kalsın mı? Önerilen seçim: o anki sınıfın yapıları gösterilsin; önceki sınıfın Ağaç Evi süsleri zaten kalıcı.
- **S4 — Ağaç Evi ünite bağı:** Süsler ünite tamamlamaya bağlansın ve sayaç kalksın mı? Katalog 28'e çıksın mı? Önerilen seçim: evet. Göç açık süsleri korur.
- **S5 — Bilge turu ve ustalık:** "Bilge doğru mu?" turu ustalık hesabına normal tur gibi girsin mi? Önerilen seçim: girsin; çocuğun doğru cevabı seçmesi beceriyi gösterir. Pedagoğun görüşü alınacak.
- **S6 — "Uyku zamanı" ifadesi:** Gün ortasında da "uyku" deniyor. "Dinlenme zamanı" olarak değişsin mi? Gece görseli kalsın mı? Önerilen seçim: ifade değişsin, görsel kalsın. Mevcut `vo.genel.uyku_zamani` satırı yeniden seslendirilir.
- **S7 — Ev düğmesi:** Oynanan turların ustalığı kaydedilsin mi? Durak kaldığı turdan mı devam etsin, baştan mı başlasın? Önerilen seçim: ustalık kaydedilsin, durak baştan başlasın, onay sorusu eklenmesin.
- **S8 — Bilge balonu:** Bilge'nin isteği kalıcı ödül baskısına dönüşür mü? Önerilen seçim: yalnızca haritada ve patikada, sessiz bir balon olsun; çocuk dokunmadıkça konuşmasın; günde en çok birkaç kez görünsün.
- **S9 — Varsayılan süre sınırı (PSY-08):** Bu katmanlar oyunu daha çekici yaptığı için varsayılan "Sınırsız" gözden geçirilsin mi? Önerilen seçim: ilk profil oluşturulurken veli kapısının arkasında süre sınırı sorulsun, önerilen seçenek 20 dk olsun. Bu iş veli tarafındadır, ayrı bir PR olabilir.
- **S10 — İki açık durak:** Patika tamamen doğrusal; konuyu bilen çocuk da bütün durakları sırayla geçiyor. Bir sonraki ünitenin ilk durağı, mevcut ünitenin yarısı bitince açılsın mı? Önerilen seçim: bu sürümde değişmesin, öğretmen ve pedagog görüşüne bırakılsın; müfredat sırasıyla çelişebilir.
- **S11 — Bilge yanılıyor'un yaşı:** Pilot yalnızca 2–3. sınıfta mı kalsın? Önerilen seçim: evet; 1. sınıfta okuma bilmeyen çocukta kavram yanılgısı riski daha yüksek.
