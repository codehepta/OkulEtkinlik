# Motivasyon ve mini oyunlar: araştırma notu

- **Tarih:** 2026-12-05
- **Durum:** Taslak (aşama 1: araştırma). Spec taslağı bu notun onayından sonra yazılır.
- **Ana soru:** 6–9 yaşındaki bir çocuk Bilgi Adası'nda neden sıkılır, onu ne meraklı tutar?
- **Ölçüt:** Oturum süresi ya da geri dönme değil. Çocuk oynarken "sıkıldım, başka oyun açayım" dememeli. Çocuk keyifle öğrenir ve tekrar gelmek ister.
- **Bağlayıcı sınırlar (değişmez):**
  - Spec §3.5'e göre kutu açma, şans mekaniği, seri (streak) baskısı, süre baskısı, sosyal karşılaştırma, ceza ve can kaybı yok.
  - Veli günlük süre sınırı vardır ve mini oyun bu sınırı aşmanın yolu olamaz.
  - Bildirim yok, "geri gel" baskısı yok, ağ isteği yok.

Kanıt etiketleri: **[GÜÇLÜ]** birincil kaynak okundu (meta-analiz, kuram, resmî politika metni). **[ORTA]** tek çalışma, şirket beyanı ya da kısmen okunmuş kaynak. **[ZAYIF]** ikincil kaynak ya da çıkarım.

---

## 1. Mevcut durum: oyunda bugün ne var

| Öğe | Nasıl çalışıyor | Dosya |
|---|---|---|
| Yıldız | Durak başına 1–3 yıldız, toplam yanlışa göre. En yüksek yıldız saklanır, durağı bitirmek en az 1 yıldız verir. | `scripts/core/stars.gd`, `autoload/progress.gd` |
| Çıkartma | Her durak ilk kez bitince tek ve sabit bir çıkartma verir. Albümde ders başına sayfa var, kazanılmamış çıkartma boş yuva olarak görünür. Sınıf başına 103–113 çıkartma. | `content/stickers.json`, `scenes/ui/sticker_album.gd` |
| Ağaç Evi | Toplam yıldız 5, 15, 30, sonra 20'şer arttıkça 12 süs sırayla açılır. Çocuk süsleri sürükleyip odaya yerleştirir. Kilitli yuvada "33 / 50" gibi yıldız sayacı görünür. | `content/tree_house.json`, `scripts/core/tree_house_rules.gd`, `scenes/ui/tree_house.gd` |
| Tekrar Bulutu | Vadesi gelen çıktılar için 3 turluk karışık tekrar. Yıldız ve çıkartma vermez. | `progress.gd` `review_node` |
| Sonuç ekranı | Yıldızlar tek tek gelir. Varsa yeni çıkartma ve süs gösterilir. "Devam" ve "Tekrar oyna" düğmeleri var. | `scenes/ui/result.gd` |
| Uyarlanabilir zorluk | Zorluk, çıktının ustalık tahminine göre durak içinde canlı ayarlanır (Faz 7b). | `scripts/core/adaptive_config.gd` |
| Süre sınırı | Cihaz başına çalışır, seçenekler 10/15/20/30 dk ya da kapalı. Varsayılan **kapalı**. Süre dolunca mevcut tur biter ve "Uyku zamanı" ekranı gelir. Kalan süreyi gösteren `remaining_seconds()` yazılmış ama hiçbir ekranda kullanılmıyor. | `autoload/session_timer.gd`, `scenes/ui/session_end.gd` |

**Sıkılmayla ilgili ölçülen boşluklar:**

1. **Ağaç Evi erken tükeniyor.** 12 süsün sonuncusu 210 yıldızda açılır, bu da yaklaşık 70 durağı 3 yıldızla bitirmek demek. Bir sınıfta 103–113 durak var. Sınıfın yarısından sonra Ağaç Evi'nde yeni bir şey çıkmaz; 2. ve 3. sınıfa geçen çocuk için hiç çıkmaz.
2. **Bazı duraklarda bütün turlar aynı şablonla oynanıyor.** 1. sınıfta 112 durağın 48'i, 2. sınıfta 103 durağın 46'sı, 3. sınıfta 113 durağın 19'u böyle. 1. sınıf Türkçe'de `listen_find` ve `trace` baskın.
3. **Ünite sonu sessiz geçiyor.** Her derste 5–9 ünite var, ama bir üniteyi bitirmek ne kutlama ne mola ne de yeni bir şey getiriyor. Bu, en doğal "bölüm sonu" noktası.
4. **Çıkartma hep aynı biçimde geliyor.** Durak biter, yıldızlar gelir, çıkartma gelir. Çıkartmanın ne olacağı çocuk için sürprizdir, ama an hiç değişmez.
5. **Bilge yalnızca anlatıyor.** Bilge'nin 425 sesli satırı var, ama çocuğa bir istek getirmiyor, hikâye anlatmıyor, çocuğun yaptığına tepki vermiyor.
6. **Ekim 2026 psikolog ön taramasının ödülle ilgili açık bulguları** (dal `feat/uzman-inceleme`, `docs/reviews/2026-10-12/psy.md`, birleştirilmedi):
   - PSY-04: Ağaç Evi'nde yıldız sayacı ve "biraz daha yıldız toplayalım" cümlesi süsü beklenen ve performansa bağlı bir ödül hâline getiriyor.
   - PSY-17: Süre dolmadan çocuk uyarılmıyor. Son turda kazanılan ödül gösterilmeden oturum kapanabiliyor.
   - PSY-19: Sonuç ekranındaki ve patikadaki boş yıldız yuvaları çocuğa eksik olanı sürekli hatırlatıyor.
   - PSY-08: Günlük süre sınırı varsayılan olarak kapalı ve oyunda mola önerisi yok.

**Zaten iyi olanlar (korunacak):** Kayıp, ceza, şans, seri ve sıralama yok. Bilge hiçbir satırında suçluluk dili kullanmıyor. Ağaç Evi'nde çocuk karar verebiliyor (özerklik). Bütün yönergeler seslendiriliyor.

---

## 2. Dış araştırma

### 2.1 Sıkılma neden olur

- **Kontrol-değer kuramı (Pekrun ve Goetz, 2024).** Sıkılmanın üç ana nedeni var: görev çok kolay (aşırı kontrol), görev çok zor (düşük kontrol) ve görevin değeri düşük. Tekdüzelik de sıkar. Sıkılma basit bir keyifsizlik değil, kaçma güdüsü taşıyan olumsuz bir duygudur; "başka oyun açayım" tam bu kaçma. Özerklik desteği, yani rehberli bir seçim, sıkılmayı azaltır. [GÜÇLÜ] https://repository.essex.ac.uk/38616/1/Pekrun%20%26%20Goetz%202024%20Boredom%20-%20A%20Control-Value%20Approach.pdf
- **Goldilocks etkisi (Kidd, Piantadosi ve Aslin, 2012).** Bebekler ne çok basit ne çok karmaşık olan uyaranlara daha uzun süre bakıyor. [GÜÇLÜ, ama bebek verisi] https://pmc.ncbi.nlm.nih.gov/articles/PMC3359326
- **Yön eksikliği.** Sago Mini, Jinja's Garden'ı önce tamamen açık uçlu yaptı. Çocuklar boş bahçede "Ne yapmalıyım?" diye sordu. Karakterlere sözsüz istekler (düşünce balonu) eklenince katılım belirgin biçimde arttı. [ORTA, geliştiricinin Apple röportajı] https://developer.apple.com/news/?id=3t6o5jec

### 2.2 Merakı ne besler

- **Bilgi boşluğu (Loewenstein, 1994).** Merak, kişinin bilgisindeki bir boşluğu fark etmesiyle doğar. [GÜÇLÜ, klasik kuram]
- **Öğrenme ilerlemesi (Oudeyer, 2018).** İlgi, mevcut bilginin hemen ötesine yönelir. Bu, Berlyne'nin "orta düzey yenilik" ve Csikszentmihalyi'nin "optimal zorluk" kavramlarıyla örtüşür. Kritik nokta: merakı doyuran şey rastgelelik değil, **öğrenilebilir yenilik**. Rastgele sürpriz, içinden öğrenilecek bir şey olmayan durumlara da çeker. [ORTA-GÜÇLÜ, kuramsal derleme] https://arxiv.org/abs/1802.10546
- **Uzun vadeli hedef küçük çocuğu bunaltmıyor.** Sago Mini'nin çok günlük testlerinde çocuklar henüz bulamadıkları bir şeyi aklında tutup günler sonra "Hâlâ X'i bulmam lazım" dedi. [ORTA] (aynı kaynak)

### 2.3 Ödül ve içsel motivasyon

- **Öz-belirleme kuramı (Deci ve Ryan).** Motivasyonun niteliğini üç temel ihtiyaç belirler: özerklik, yetkinlik ve ilişkililik. [GÜÇLÜ] https://selfdeterminationtheory.org/theory/
- **Aşırı gerekçelendirme (Lepper, Greene ve Nisbett, 1973).** Çizim için ödül alacağını önceden bilen çocuklar, sonraki serbest zamanda daha az çizdi. Ödülü sürpriz olarak alan çocuklarda böyle bir düşüş görülmedi. [GÜÇLÜ, klasik bulgu; özgün makale okunamadı] JPSP 28(1), 129–137.
- **Deci, Koestner ve Ryan (1999) meta-analizi (128 deney).** [GÜÇLÜ] https://depts.washington.edu/techdocs/papers/deciExtrinsicRewardsAndIntrinsicMotivation99.pdf
  - Beklenen ve somut ödüller içsel motivasyonu düşürür. Etki çocuklarda daha büyüktür (d = −0,46).
  - Beklenmedik ödüller etkisizdir (d = 0,01), yani zarar vermez. Ama sık verilirse çocuk "beklenmedik" ödülü de beklemeye başlar.
  - En zararlı durum, performansa bağlı ödülde en yüksek ödülü alamamaktır (d = −0,88).
  - Sözel övgü yetişkinlerde içsel motivasyonu artırır, çocuklarda bu artış anlamlı değil. "Böyle devam etmelisin" gibi kontrol edici dil zarar verir; ne başarıldığını söyleyen bilgilendirici dil zarar vermez.
- **Eğitsel uygulamanın dört sütunu (Hirsh-Pasek ve ark., 2015).** Etkin, bağlı, anlamlı ve sosyal etkileşimli öğrenme. [ORTA] https://www.psychologicalscience.org/publications/educational-apps.html

### 2.4 İyi örnekler

| Uygulama | Ödül ya da mola nasıl | Ne öğretiyor |
|---|---|---|
| Khan Academy Kids | Öğrendikçe karakterlere şapka, oyuncak, böcek toplanır, karakter süslenir. Ücretsiz, reklamsız, çevrimdışı. [ORTA] https://apps.apple.com/us/app/khan-academy-kids/id1378467217 | Koleksiyon öğrenmeye bağlı ve çocuk ödülü bir şey yapmak için kullanıyor. |
| Endless Alphabet | Kelime yapbozu bitince kelimenin anlamını canlandıran kısa animasyon oynar. Skor, başarısızlık ve stres yok. [ORTA] https://apps.apple.com/us/app/endless-alphabet/id591626572 | Ödül öğrenilen içeriğin kendisi. |
| Sago Mini Jinja's Garden | Karakterlerin sözsüz istekleri, küçük ve hızlı ödüller, günlere yayılan keşif hedefleri. [ORTA] https://developer.apple.com/news/?id=3t6o5jec | Yön vermek ve öğrenilebilir keşif sıkılmayı önlüyor. |
| PBS KIDS | Oyunu uzatan ikna edici tasarımı açıkça reddediyor. Bölüm sonu ve ustalık kutlaması doğal mola noktası olarak kullanılıyor. Oyun zorluğu kendisi ayarlıyor. [ORTA] https://www.zerotothree.org/resource/journal/getting-the-most-out-of-screen-time-the-pbs-kids-approach-to-learning-through-media/ | Kutlama tamamlanmaya bağlı ve sonrasında durmak doğal. |
| Toca Boca | "Dijital oyuncak": hedef, puan ve süre yok. [ZAYIF] | Açık uçlu oyun keyifli, ama bazı çocuklar için zamanla sürükleyiciliği azalıyor. |

### 2.5 Karanlık desenler ve düzenlemeler

- **Radesky ve ark. (2022), JAMA Network Open.** 3–5 yaş çocukların kullandığı 133 uygulamanın yalnızca %19,6'sında manipülatif tasarım yoktu. Oyunu uzatan yemler arasında günlük ödüller, tekrara verilen başarımlar ve sanal eşyalar var. Bir de parasosyal baskı var: karakter "Pes mi ediyorsun?" diyor. [GÜÇLÜ] https://pmc.ncbi.nlm.nih.gov/articles/PMC9206186/
- **AB Komisyonu, DSA Madde 28 kılavuzu (2025).** [GÜÇLÜ; çevrimdışı oyunu hukuken bağlamaz ama iyi bir ölçüt] https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=OJ:C_202505519
  - §57(b): seri, otomatik oynatma ve bildirimler varsayılan olarak kapalı.
  - §61(b): tekrarlanan eylemlere sanal ödül, kıtlık ve aciliyet işaretleri yok.
  - §61(c): çocuk dostu zaman yönetimi araçları.
- **UK ICO Children's Code, Standart 13.** 6–9 yaş için mola vermeye teşvik ve "seviye ortasında duraklat ve kaydet" araçları öneriliyor. [GÜÇLÜ] https://cy.ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/childrens-information/childrens-code-guidance-and-resources/age-appropriate-design-a-code-of-practice-for-online-services/13-nudge-techniques/
- **Apple 1.3 Kids Category.** Çocuğun dikkatini dağıtan şeyler veli kapısının arkasında olmalı. Analitik ve reklam olmamalı. Rastgele ödül mekanizmasının olasılıkları açıklanmalı (3.1.1). [GÜÇLÜ] https://developer.apple.com/app-store/review/guidelines/
- **Google Play Teacher Approved.** Hedef yaşa uygunluk, çekicilik ve sağlıklı gelişimi destekleme ölçütlerine bakılıyor. Ödül üzerine ayrıntılı bir kural yayımlanmamış. [GÜÇLÜ ama genel] https://support.google.com/googleplay/android-developer/answer/10075896?hl=en
- **FTC, "Bringing Dark Patterns to Light" (2022).** Çocuğun güvendiği karakterle baskı kurmak (s. 21) ve gerçek değeri gizleyen ara para birimi (s. 23) karanlık desen sayılıyor. [GÜÇLÜ] https://www.ftc.gov/system/files/ftc_gov/pdf/P214800%20Dark%20Patterns%20Report%209.14.2022%20-%20FINAL.pdf
- **5Rights, "Disrupted Childhood" (2023).** Rastgele ödülü "kullanıcının bilmediği ve belirlemediği ödül" diye tanımlıyor ve rulet beklentisine benzetiyor. [ORTA] https://5rightsfoundation.com/uploads/Disrupted-Childhood-2023-v2.pdf

### 2.6 Yaşa uygun mini oyun ve motor yük

- **NN/g, Children's UX.** [ORTA] https://www.nngroup.com/articles/children-ux-physical-development/ · https://www.nngroup.com/articles/kids-cognition/
  - Hedefler en az 2×2 cm olmalı.
  - Dokunma ve kaydırma her yaşta kolay; hassas sürükleme 9 yaşın altında zor.
  - 8 yaş altında iki elle yapılan görevler ve hızlı tepki gerektiren görevler olmamalı.
  - Her eylem dokunarak da yapılabilmeli.
  - Hedef açıkça söylenmeli.
- **Hareket molası (Watson ve ark., 2017, meta-analiz).** İlkokulda sınıf içi kısa bedensel etkinlik görevde kalmayı artırıyor (SMD = 0,60). Bu kanıt **ekran dışı** hareket için geçerli; ekrandaki bir mini oyunun dinlendirdiğini göstermez. [ORTA] https://pubmed.ncbi.nlm.nih.gov/28841890/
- **Uygun türler [ZAYIF, çıkarım].**
  - Büyük hedefli dokunma: balon, ritme eşlik.
  - Boyama ve damga.
  - Süsleme ve giydirme.
  - Basit fizik oyuncağı.
  - Müzik yapma.
  - Saklambaç ve "bul".

  Fark bulma ve hafıza oyunları başarısızlık hissi yaratabilir; ancak süresiz ve ipuçlu olursa uygundur.

### 2.7 Kabul edilebilir sürpriz ile kumar benzeri ödül

Bu ayrım Deci, Oudeyer ve 5Rights'tan çıkarıldı. İçerik ve sınıf kuralı olarak kullanılacak.

| | Kabul edilebilir sürpriz | Kumar benzeri (yasak) |
|---|---|---|
| Sonucu ne belirler | Sabit kural ve sabit sıra. Aynı ilerleme her çocukta aynı sonucu verir. | Şans |
| Değer | Bütün ödüller eşit değerde, nadirlik kademesi yok | Nadirlik kademeleri var |
| Açılış anı | Kısa, hikâyeye bağlı | Çark ya da kutu, gerilim, "az kalsın" |
| Tekrar | Kopya ödül yok | Kopya çıkabilir |
| Çocuk ne biliyor | Neyin keşfedilebileceğini görür (silüet, boş yer). İçerik sürprizdir. | Bilmez, yeniden denemeye itilir |

---

## 3. Çıkarımlar: Bilgi Adası için yönelim adayları

Sıra, sıkılmayı önlemedeki ağırlığa göre. Bunlar spec için aday yönlerdir, karar değildir.

1. **Önce oyunun kendisi: çeşitlilik.** Zorluk ayarı zaten var. En büyük açık tekdüzelik: duraklarda aynı şablonun art arda gelmesi, bitişin hep aynı olması. İçerikte şablon karışımı ve tur akışında küçük değişiklikler, eklenecek her ödülden daha büyük bir kaldıraç olabilir.
2. **Bölüm sonu kutlaması, "N tur" sayacı değil.** Tetikleyici anlamlı bir tamamlanma olmalı: ünite bitti, albüm sayfası doldu. Kanıtlar bunu destekliyor (PBS, DSA §61(b), Deci). "5 tur oynadın, mini oyun açıldı" sayacı hem beklenen hem tekrara bağlı ödül olur; en riskli seçenek bu.
3. **Mini oyun vaat edilmesin, sürpriz olarak gelsin; sabit kuralla ve seyrek.** Geri sayım ya da "az kaldı" gösterilmesin. Ünite sonunda Bilge'nin "Sana bir şey göstereyim" demesi gibi kısa ve öğrenilebilir bir an.
4. **Mini oyunda başarısızlık, skor ve süre olmasın.** Çocuk istediği an "Bitti" diyebilsin. Mini oyunun ünitenin temasına bağlanması önerilir: Sayı Ormanı'nda ritim, Harf Vadisi'nde harf balonları, Hayat Kasabası'nda süsleme, Keşif Laboratuvarı'nda fizik oyuncağı.
5. **Keşfedilebilir ve öğrenilebilir yenilik.**
   - Albümde kazanılmamış çıkartmanın yerinde silüet.
   - Ağaç Evi'nde henüz açılmamış bir oda ya da pencere.
   - Bilge'nin sözsüz bir isteği.
   - Ünite sonlarında sabit sırayla gelen hikâye parçaları.
6. **Ağaç Evi'nin uzun kuyruğu.** Süsler erken bitiyor. Yeni süs akışı yıldız toplamına değil, ünite ya da albüm sayfası tamamlanmasına bağlanabilir. Bu aynı zamanda PSY-04 bulgusunu kapatır.
7. **Seçim hakkı.** Ünite sonunda iki mini oyundan birini seçmek ya da yeni süsü yerleştirmek gibi küçük ve rehberli seçimler.
8. **Bilgilendirici övgü.** "Onluk bozmayı öğrendin!" gibi, ne başarıldığını söyleyen kısa satırlar. Kontrol edici "-meli/-malı" dili kullanılmaz.
9. **Ekran dışı hareket molası.** Bilge'yle "üç kez zıpla, kollarını aç" gibi bir mola eklenebilir. Ekran içi mini oyunun böyle bir kanıtı yok.
10. **Süre sınırıyla uyum.**
    - Mini oyun sayacı durdurmaz.
    - Kalan süre mini oyuna yetmiyorsa mini oyun önerilmez.
    - Süre dolmadan Bilge önceden uyarır (PSY-17, `remaining_seconds()` hazır).
    - Ödül anı süre dolsa bile gösterilir, sonra kapanılır.
11. **Değerlendirme analitikle değil, gözlemle.** Uygulama analitik toplamaz. Başarı, küçük oyun testlerinde gözlemle ölçülür: "Ne yapayım?" diye sorduğu anlar, gözünü ekrandan ayırdığı anlar, çıkmak istediği anlar.

## 4. Doğrulanamayanlar

Şu kaynaklar tam metin olarak okunamadı: Lepper 1973, Kidd ve Hayden 2015, Watson 2017, 5Rights "Pathways", Hourcade, Toca Boca'nın birincil beyanları ve Lingokids. Mini oyun türlerinin 6–9 yaşta etkisini karşılaştıran doğrudan bir çalışma bulunamadı.

---

## 5. Bağımsız inceleme (Fable modeli) ve revize yönelim

Not, farklı bir bakış açısı için Fable modeline bağımsız olarak inceletildi. İncelemeci notu ve oyunu kendisi okudu. Aşağıdaki kod bulguları ayrıca elle doğrulandı. İncelemecinin getirdiği yeni kaynaklar bellekten aktarılmıştı; ayrı bir doğrulamadan geçirildi (bkz. §5.7).

### 5.1 İncelemenin değiştirdiği ana fikir

**Zaman ölçeği uyuşmuyor.** Sıkılma dakikalar içinde, durağın ortasında olur. Ünite sonu ise kabaca 5 durakta bir gelir. 1. sınıfta 21 ünite ve 112 durak var; 15 dakikalık bir sınırla bu, bir iki günde bir an demek. Ünite sonu ödülü, 3. turda sıkılan çocuğa yetişemez. Bu yüzden ilk kaldıraç dersin içi olmalı.

**"Öğren, sonra oyna" çerçevesi ters tepebilir.** Habgood ve Ainsworth (2011) "Zombie Division" çalışmasında öğrenmenin oyunun çekirdeğine gömüldüğü sürüm, öğrenmeden sonra ödül olarak oyun veren sürümden daha iyi öğretti (7–8 yaş, gecikmeli testte) ve ayrı bir 10 yaş grubunda yedi kat uzun oynandı (§5.7). Mini oyunu ödül yapmak, öğrenmeyi ödenecek bir bedel gibi gösterir. Notun kendi Endless Alphabet örneği de aynı şeyi söylüyor.

**Yıldız kuralının kendisi bir risk.** Deci'nin en büyük olumsuz etkisi (d = −0,88) performansa bağlı ödülde en yüksek ödülü alamamak. 1–3 yıldız tam olarak bu düzen ve 2 yıldız alan çocuk bunu her durakta yaşıyor. Bu, mini oyundan daha büyük bir risk (PSY-19 ile aynı yön).

### 5.2 Doğrulanmış yeni sıkılma kaynakları

| Kaynak | Kanıt |
|---|---|
| İlk yanlışta "tekrar dene" satırından sonra tur yönergesinin tamamı yeniden okunuyor. Bu sırada dokunmalar tutuluyor; yanlışlıkla dokunan çocuk bekliyor. | `scenes/ui/lesson_runner.gd:347-356` |
| Ev düğmesi onaysız çıkıyor ve oynanan turlar kaydedilmiyor. Durak baştan başlıyor. | `scenes/ui/lesson_runner.gd:423-427` |
| Her doğru turda beş genel "aferin" satırından biri çalıyor. Sınıf başına yaklaşık 400 tur var. | `scenes/games/mini_game.gd:129` |
| Sonuç ekranında her durakta aynı satırlar sırayla bekleniyor. `vo.genel.cikartma` sınıf başına 100'den fazla kez duyuluyor. | `scenes/ui/result.gd:69,78,87` |
| Patikaya her dönüşte "Parlayan taşa dokun, başlayalım!" çalıyor. | `scenes/ui/region_path.gd:96` |
| Bütün duraklar aynı taş görseliyle çiziliyor, ünite sınırı görünmüyor. 1. sınıf Türkçe'de 65 taş arka arkaya diziliyor. | `scenes/ui/region_path.gd` |
| Harf Vadisi müziği 39,5 saniyelik bir döngü, oysa en uzun patika bu bölgede. Sayı Ormanı'nın döngüsü 194 saniye. | `assets/audio/music/harf_vadisi.ogg` |
| 3. sınıf girişlerinin 9'u 18 sözcükten uzun (en uzunu 23 sözcük), ama ölçülen süreye göre yalnızca 2 giriş 10 sn'yi aşıyor: `vo.g3.fen.u02.n01.intro` 12,0 sn, `vo.g3.fen.u03.n02.intro` 10,4 sn. Spec §3.2 en çok 10 sn diyor. | `assets/audio/voice/g3/fen/` |
| Albümdeki çıkartmalara dokunulamıyor; albüm yalnızca bakılan bir liste. | `scenes/ui/sticker_album.gd:182` |
| Patika tamamen doğrusal. Konuyu bilen çocuk da bütün durakları sırayla geçmek zorunda ("aşırı kontrol" sıkılması). | `autoload/progress.gd:71` |
| Bilge tur yönergelerini okumuyor. 3.670 ses satırının 425'i Bilge'nin, gerisi Anlatıcı'nın. Köşedeki Bilge tek bir pozda duruyor. | `scenes/components/bilge_corner.gd`, `content/voice_lines.tr.json` |
| Ada haritası hiç değişmiyor; ilerleme haritada görünmüyor. | `scenes/ui/world_map.gd:61` |

### 5.3 Notun hafif tuttuğu yönler

- **Yaş farkı.** 2. ve 3. sınıfta turların %61–69'u dinle-seç türünde (`scenario`, `story`, `sort_bins`, `drag_match`). Hayat Bilgisi'nde `scenario` tek başına %46–49. Okuyabilen 9 yaşındaki çocuğu sıkan şey, hep aynı etkileşim biçimi ve hep aynı övgü tonu olabilir.
- **Kurgu ve fantezi.** Malone ve Lepper (1987) içsel motivasyonun dört kaynağını sayar: zorluk, merak, kontrol ve fantezi. Cordova ve Lepper (1996) ilkokul matematiğinde kurgusal bağlam, kişiselleştirme ve seçimin hem motivasyonu hem öğrenmeyi artırdığını bulmuş (doğrulandı; Cordova ve Lepper'ın örneklemi 4–5. sınıf, §5.7). Not fanteziyi neredeyse hiç işlemiyor.
- **Birlikte oyun.** Hirsh-Pasek'in dört sütunundan "sosyal etkileşim" oyunda hiç yok. Cihazda dört profil olabiliyor, yani kardeşler var.

### 5.4 Tartışmalı bulunan çıkarımlar

- **"Sabit kuralla sürpriz" kendi içinde çelişiyor.** İkinci ünitede çocuk ödülü bekler. Tasarım, çocuk ödülü tamamen beklediğinde de savunulabilir olmalı.
- **Deci 1999 laboratuvar görevlerine dayanıyor.** Deneylerde görevler başta ilgi çekiciydi; her müfredat alıştırması öyle değil. Alanda karşı görüş de var: Cameron ve Pierce (1994) ve sonraki çalışmaları.
- **Goldilocks bebek verisi.** 6–9 yaşa taşınması bir benzetme, kanıt değil.
- **Sago Mini okul öncesi ve açık uçlu bir oyuncak.** Bulgusu yalnızca Ağaç Evi gibi açık uçlu kısımlara ışık tutar.
- **Albümde silüet önerisi (Madde 5) PSY-19 ile çelişiyor.** 100'ü aşkın silüet, "eksiği hatırlatan boş yuva"nın büyütülmüş hâli olur.
- **Dört temalı mini oyun pahalı.** Dört yeni sahne ve görsel partisi gerekiyor, buna karşılık yılda yaklaşık 20 kez görülecek. Yeniliği de üç dört oynayıştan sonra söner.
- **Hareket molası kanıtı öğretmenli sınıftan.** Tabletle tek başına oturan çocuğun kalkıp zıplayacağı bir varsayım.

### 5.5 İncelemecinin alternatif kavramları

| Kavram | Çocuk ne yaşar | Maliyet | Ana risk |
|---|---|---|---|
| **A. Bilge yanılıyor** | Son turda Bilge cevap verir, bazen yanlış verir. Çocuk hatayı yakalayıp düzeltir. Öğreterek öğrenme (Chase ve ark. 2009, "protégé etkisi"; örneklem 5. ve 8. sınıf, §5.7). | 3–4 şablonda mod, 10–15 ses satırı, yeni görsel yok | Yanlış cevabı görmek 6 yaşta kavram yanılgısı bırakabilir. Önce 2–3. sınıfta denenmeli ve tur her zaman doğru gösterimle bitmeli. |
| **B. Ada canlanıyor** | Patika ünitelere bölünür. Her ünitenin bir yapısı olur (köprü, fener, değirmen). Ünite bitince yapı kalıcı olarak tamamlanır ve haritada görünür. | Bölge başına 5–9 küçük görsel, ünite başına en çok bir ses satırı, patika ve harita katmanı | Görsel onay yükü. Çocuk yapıya dokunamazsa yalnızca "büyük çıkartma" olur. |
| **C. Benim sayfam** | Kazanılan çıkartmalar damgaya dönüşür. Çocuk onları bir sahneye yerleştirip kendi resmini kurar; dokununca çıkartma kıpırdar. Skor ve hedef yok. | Ağaç Evi koduna benzer tek sahne, yeni görsel yok, 2–3 ses satırı | Çocuğun "ne yapayım?" diye kalması; günlük sürenin öğrenme dışına akması. |
| **D. Birine sor** | Durak sonunda isteğe bağlı bir düğme. Çocuk az önceki duraktan bir soruyu odadaki birine sorar ve cevabı kendisi değerlendirir. Puan yok. (Takeuchi ve Stevens 2011, birlikte medya kullanımı; deney değil, tasarım rehberi, §5.7.) | Mevcut turlar, yaklaşık 6 ses satırı | Yalnız oynayan çocuk için boş kalır. "Hadi birini çağır" baskısına dönmemeli. |
| **E. Ritim düzeltmesi** | Tekrar duyulan satırlar dokununca kısalır, sonuç ekranı kısalır, övgü ne yapıldığını söyler, müzik döngüleri uzar, aynı anda iki açık durak olur. | Çoğu kod, 15–20 ses satırı, bir müzik adayı | Görünmez bir iş. İki açık durak müfredat sırasıyla çelişebilir. |

**İncelemecinin hükmü:** İlk sürümde önce dersin içini onarmak (E), tek yeni öğe olarak 2–3. sınıfta A'yı denemek. Ünite sonu mini oyunu ertelenmeli. Ünite sonu için bir an isteniyorsa B, mini oyundan ucuz ve kalıcı.

### 5.6 Revize yönelim (aşama 2'ye girdi)

İnceleme ana çerçeveyi değiştirdi. Spec taslağı şu katmanlarla kurulacak; hangilerinin ilk sürüme gireceği Emrah'ın kararı.

1. **Dersin içi (dakika ölçeği).** Ritim düzeltmesi (E), bilgilendirici ve çeşitli övgü, tek şablonlu duraklara içerikte karışım, yıldız yuvalarının sunumu (PSY-19), süre ön uyarısı (PSY-17).
2. **Kurgu ve karakter.** Bilge'ye istekleri ve mizahı olan bir karakter rolü vermek; 2–3. sınıfta "Bilge yanılıyor" (A) pilotu.
3. **Ünite sonu anı (gün ölçeği).** Ada canlanıyor (B). Ağaç Evi'nin yeni süslerini yıldız toplamından ünite tamamlamaya bağlamak (PSY-04). Mini oyun bu katmanda, ödül olarak değil, ünitenin temasına gömülü kısa bir oyuncak olarak değerlendirilecek.
4. **Çocuğun kendi üretimi ve birlikte oyun.** Benim sayfam (C) ve Birine sor (D), sonraki aşama adayları.
5. **Ölçme.** Analitik yok. Karardan önce ve sonra 4–5 çocukla gözlem yapılacak: çocuğun hangi anda gözünü ekrandan ayırdığına, "ne yapayım?" ya da "sıkıldım" dediğine bakılacak.

### 5.7 Yeni kaynakların doğrulanması

İncelemecinin bellekten aktardığı altı kaynak ayrıca arandı ve okundu. Altısı da gerçek ve künyeleri doğru. Üçünde içerik özeti düzeltildi.

| Kaynak | Sonuç | Yaş | Not |
|---|---|---|---|
| Habgood ve Ainsworth (2011), *J. of the Learning Sciences* 20(2), 169–206. https://shura.shu.ac.uk/3556/1/Habgood_Ainsworth_final.pdf | Kısmen | Çalışma 1: 7–8 yaş (58 çocuk). Çalışma 2: 10–11 yaş (16 çocuk). | Öğrenmenin oyun mekaniğine gömüldüğü sürüm, bölüm sonunda ayrı quiz veren sürümden gecikmeli testte daha iyi öğretti (7–8 yaş). "Yedi kat uzun oynandı" ve "tercih edildi" bulgusu ayrı ve büyük bir gruptan geliyor (10 yaş civarı). Karşılaştırılan sürüm "ödül olarak oyun" değil, ayrı bir quiz. |
| Cordova ve Lepper (1996), *J. of Educational Psychology* 88(4), 715–730. https://doi.org/10.1037/0022-0663.88.4.715 | Doğrulandı | 4–5. sınıf | Kurgusal bağlam, kişiselleştirme ve seçim motivasyonu ve öğrenmeyi artırdı. Yaş bandın üst ucunda. |
| Malone ve Lepper (1987), *Aptitude, Learning, and Instruction* cilt 3, s. 223–253 | Doğrulandı (ikincil) | — | Kuramsal taksonomi: meydan okuma, merak, kontrol, fantezi. Fantezinin ampirik dayanağı zayıf sayılıyor. |
| Chase ve ark. (2009), *J. of Science Education and Technology* 18(4), 334–352. https://purl.stanford.edu/zm369yx3532 | Kısmen | 5. ve 8. sınıf | Ajana öğrettiğine inanan öğrenci daha çok çaba harcadı. 6–9 yaşa taşınması bir varsayımdır. |
| Takeuchi ve Stevens (2011), Joan Ganz Cooney Center. https://joanganzcooneycenter.org/wp-content/uploads/2011/12/jgc_coviewing_desktop.pdf | Kısmen | Okul öncesi ve ilkokul | Deney değil, tasarım rehberi ve literatür sentezi. |
| Cameron ve Pierce (1994), *RER* 64(3); Cameron, Banko ve Pierce (2001), *The Behavior Analyst* 24(1). https://pmc.ncbi.nlm.nih.gov/articles/PMC2731358 | Doğrulandı | Karma | Ödülün olumsuz etkisi dar koşullarla sınırlı: ilgi çekici görev, somut, beklenen ödül. Düşük ilgi uyandıran görevde ödül işe yarıyor. Deci ve ark. (1999) ters sonuca vardı. Bu süren bir tartışma; tek yanlı sunulmamalı. Çocuklar için Deci'nin "somut ödül çocuklarda daha zararlı" bulgusu belirleyici. |
