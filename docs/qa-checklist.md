# QA kontrol listesi — Faz 1 dikey dilim (gerçek Android cihaz)

Her maddeyi sırayla uygula; "Beklenen" ile uyuşmayan her şeyi not al.

## 0. Kurulum
1. GitHub'da PR #1 -> **Checks** -> **CI** -> **Artifacts** -> `bilgi-adasi-debug-apk` dosyasını indir, zip'ten çıkar.
2. APK'yı cihaza aktar, "bilinmeyen kaynaklardan kurulum" iznini ver ve kur. Beklenen: uygulama "Bilgi Adası" adıyla kurulur.
3. **İnternet izni yok:** Ayarlar -> Uygulamalar -> Bilgi Adası -> İzinler. Beklenen: hiçbir izin listelenmez (özellikle ağ/internet yok). SDK varsa: `aapt dump permissions bilgi-adasi-debug.apk` çıktısında `INTERNET` bulunmamalı.

## 1. İlk açılış ve profil
1. Uygulamayı aç. Beklenen: açılış ekranı, ardından Bilge'nin "hoş geldin" sesi (ya da Türkçe TTS yedeği).
2. Profil oluştur: avatar seç (ör. tavşan) -> sınıf: 1 -> takma ad (en fazla 12 karakter). Beklenen: her adımda yönerge sesi gelir; sonunda dünya haritası açılır.
3. Haritada Keşif Laboratuvarı'nın rozeti yok (1. sınıf); yalnız Sayı Ormanı, Harf Vadisi, Hayat Kasabası ve Ağaç Ev rozetleri görünür. Laboratuvar binasının olduğu yere dokun: hiçbir şey olmaz.

## 2. Oyun hissi
1. Sayı Ormanı -> ilk durak. Beklenen: yönerge okunur, nesneler ekranda çakışmadan durur.
2. **Dokunma hedefleri:** seçenek kutuları ve düğmeler çocuk parmağıyla rahat basılıyor mu? Yanlış yere basma oluyor mu?
3. **Sürükle-bırak:** ikinci durağa geç (ilk durağı bitirince açılır). Çubuğu sağdaki sayıya sürükle. Beklenen: parmağı takip eder, doğru yuvada oturur, yanlışta geri döner; takılma yok.
4. Yanlış cevap akışı: 1. yanlış -> yönerge tekrar; 2. yanlış -> ipucu; 3. yanlış -> çözüm gösterilir. Ceza, can kaybı ya da süre baskısı olmamalı.
5. Tüm turları doğru bitir. Beklenen: 3 yıldız, çıkartma sesi, "devam" ile patikada sonraki durak açılır. Çıkartma albümünde yeni çıkartma görünür.
6. Her ekranda yönergeyi tekrar dinleme düğmesi çalışır.

## 3. Türkçe TTS yedeği
1. Ayarlar -> Sistem -> Metin okuma (Text-to-speech) -> kurulu Türkçe ses olduğunu doğrula. Beklenen: asset sesi olmayan satırlar Türkçe okunur (doğru telaffuz, anlaşılır).
2. Türkçe ses **yoksa** (ya da kaldır/devre dışı bırak): satırlar sessiz kalmamalı; ekranda altyazı balonu görünmeli.

## 4. Süre sınırı
1. Veli paneli -> **Süre** -> Günlük oyun süresi: **10 dk**.
2. Çocuk profiliyle oyna ve 10 dakika bekle. Beklenen: süre dolunca **mevcut tur biter**, ardından Bilge'nin uyku ekranı gelir; oyun devam ettirilemez.
3. Uyku ekranından çıkıp uygulamayı kapat-aç, aynı profili seç. Beklenen: aynı gün yine uyku ekranı.
4. Uyku ekranındaki "büyüğünü çağır" düğmesiyle veli kapısından geç. Beklenen: veli paneli doğrudan **Süre** bölümünde açılır; "Bugün n dk oynandı · bugünkü süre doldu" yazar. "Bugünlük süreyi aç" ile kilit kalkar ve satır "bugünlük süre açık" olur.
5. **Cihaz başına sınır (Faz 7a):** süre dolunca profil seçimine dön, başka bir profil seç. Beklenen: o profil de uyku ekranına gider; süre bütün profiller için ortaktır.
6. **Günü sıfırla (Faz 7a):** cihaz tarihini 2 gün ileri al, oyna, sonra tarihi bugüne geri getir. Veli paneli -> **Süre** -> "Günü sıfırla". Beklenen: "Oyun günü bugüne döndürüldü." mesajı; süre sınırı bugünün sayacıyla yeniden işler.

## 5. Veli kapısı
1. Profil seçim ekranında dişli simgesine dokun. Beklenen: aritmetik soru çıkar.
2. Çocuğa (ya da kendine) tahminle rastgele cevap verdir. Beklenen: yanlış cevapla geçilmez; art arda tahminle sonuç elde edilemez, soru değişir.
3. Doğru cevap -> veli paneli açılır.

## 6. Veli paneli
**Yerleşim:** panel solda beş bölümle açılır (İlerleme · Evde · Süre · Ses ve ekran · Profil ve yedek); varsayılan İlerleme. Hiçbir bölümde sayfa kaymaz, yalnızca uzun listeler kendi kartında kayar. **Çıkış** her bölümde sağ üstte görünür. Süre ve Ses ve ekran'da çocuk seçici yerine "Bütün çocuklar için ortak" yazar. Bölüm değiştirince seçili çocuk, çocuk değiştirince bölüm ve ders korunur.

1. **Hareketi azalt** (Ses ve ekran): aç, oyna. Beklenen: zıplama/sallanma animasyonları belirgin biçimde azalır.
2. **1. sınıfta ekran metni göster** (Ses ve ekran): aç/kapat. Beklenen: 1. sınıf profilinde ekran metni görünür/gizlenir.
3. **Yedeği dışa aktar** (Profil ve yedek -> Cihaz yedeği kartı). Android: sistemin dosya seçicisi "bilgi-adasi-yedek-<tarih>.json" adıyla açılır; İndirilenler'i seç ve Kaydet. Beklenen: kartta "Yedek seçtiğiniz yere kaydedildi." yazar, dosya Dosyalar uygulamasında İndirilenler'de görünür; hiçbir izin sorulmaz. Seçicide geri tuşuyla vazgeçince dosya yazılmaz, mesaj çıkmaz. iOS ve masaüstü: "Yedek yazıldı: <yol>" mesajı kartta kalır (iOS'ta dosya Dosyalar → Bilgi Adası klasöründe).
4. Profil ve yedek -> **Profili sil**. Beklenen: kil onay kartı açılır ("Vazgeç" / "Evet, sil"); Vazgeç'te hiçbir şey silinmez. Silmeyi onayla, ardından paneli yeniden aç ve **Yedeği içe aktar** (Android'de sistem seçicisinde İndirilenler'deki yedek dosyasını seç). Beklenen: profil ve ilerleme geri gelir, panel Profil ve yedek bölümünde kalır.
5. Ses ve ekran: ses seviyeleri (konuşma/müzik/efekt) kaydırıcıları anında etki eder.
6. **Faz 2 (müfredat verisi):** Veli paneli -> İlerleme -> Matematik: üstte "X/Y çıktı oynandı · ortalama ustalık %Z" özeti, altta çıktı metinleri (en çok iki satır, MEB kodu gri) görünür (`outcomes.json` şema değişikliği sonrası: `theme` yerine `themes`, yeni alanlar). Beklenen: çıktı metinleri eksiksiz ve doğru yazımla (`’`, `â`) listelenir; boş ya da kod görünen satır yok.

## 7. Dayanıklılık
1. **Ders ortasında kapat:** bir dersin 2. turunda uygulamayı son uygulamalardan kapat, yeniden aç. Beklenen: profil, tamamlanan duraklar ve çıkartmalar duruyor; kayıt bozulması uyarısı yok (en fazla yarım kalan ders baştan başlar).
2. **Uçak modu:** uçak modunu aç, uygulamayı baştan sona oyna (profil, ders, albüm, veli paneli). Beklenen: her şey tam çalışır; hiçbir yerde bağlantı hatası/istek yok.
3. **Yatay döndürme:** cihazı sağa/sola çevir. Beklenen: oyun yatay kalır, ekran bozulmadan ters yatayda da çalışır.

## 8. Asset yokken
Gerçek görsel/ses henüz yok. Beklenen: yer tutucular görünür, sesler TTS'e düşer; hiçbir ekran takılmaz ya da çökmez.

---

# Faz 3a — Altı yeni mini oyun şablonu

Bu şablonların henüz ünite içeriği yok (içerik Faz 2 matrisinden sonra yazılacak). Cihazda denemek için geliştirici bir test durağı ekler ya da `tools/ui_screenshots.gd` karelerine (29–43) bakılır. Her şablonda ortak kontroller:

- **Hata akışı:** 1. yanlış → yönerge tekrar; 2. yanlış → şablonun ipucu 1'i; 3. yanlış → çözüm kendiliğinden gösterilir ve tur biter. Hiçbir şablonda tur takılı kalmamalı.
- **Dokunma:** bütün düğmeler, kartlar, balonlar, çentik şeritleri, dilimler çocuk parmağıyla rahat basılıyor; yanlış hedefe basma olmuyor.
- **Hareketi azalt** açıkken salınım / zıplama / eğilme animasyonları kapanır ya da anında olur; hiçbir yerde yanıp sönme yok.
- **Renk körlüğü:** cihazda Ayarlar → Erişilebilirlik → Renk düzeltme (gri tonlama) açılınca da her soru çözülebiliyor.

## sequence (sıraya diz)
1. Kartı parmakla sürükle, doğru yuvaya bırak. Beklenen: kart yerine oturur; yanlış yuvada geri seker; yuva dışına bırakınca sessizce geri döner (yanlış sayılmaz).
2. Zorluk 1'de ilk (ve 4+ kartta son) kart baştan yerinde durur.
3. İpucu 1: sıradaki boş yuva ve ona ait kart parlar. Çözüm: kalan kartlar soldan sağa sırayla yerleşir.

## balloon_pop (balon patlat)
1. Balonlar yerinde hafifçe salınır; **ekrandan kaçmaz, kaybolmaz, hiçbir sayaç yok.** 1 dakika bekle: aynı balonlar aynı yerde.
2. Doğru balon yumuşak bir sesle patlar; yanlış balon yalnızca hafifçe sallanır ve yerinde kalır.
3. İpucu 1 (küçük sayılar): işlemin altında daire + kare modeli; çıkarmada son taneler çizili. Büyük sayılarda yanlış balonların yarısı soluklaşır.

## pattern (örüntüyü tamamla)
1. Şekil örüntüsü: şekiller (daire, üçgen, yıldız...) renkten bağımsız olarak da ayırt edilebiliyor.
2. Birden çok boşlukta boşluklar soldan sağa dolar; sayı örüntüsünde her boşlukta seçenekler yenilenir.
3. İpucu 1: ilk birim çerçevelenir (şekil) ya da terimler arasına "+5" gibi adım karoları gelir (sayı).

## balance (terazi ve sayı doğrusu)
1. Karşılaştırma: terazi başta mavi takozlar üstünde düz durur; doğru `<`, `=`, `>` seçilince takozlar çekilir ve terazi ağır yana eğilir. İpucu 1: takozlar yarıya iner, terazi biraz eğilir.
2. 1. sınıf nesne grupları (elma) iki kefede rahat sayılabiliyor.
3. Eksik değer: terazi başta eğik; doğru sayı "?" yerine oturunca terazi dengelenir.
4. Sayı doğrusu: işaretçi çentiğin tam üstünde; yerleştirmede doğru çentiğe dokunmak kolay (komşu çentiğe kaymıyor).

## clock_money (saat ve para)
1. Saat oku: rakamlar okunaklı, akrep kısa-kalın, yelkovan uzun-ince. Dijital seçenekler "3.30" biçiminde (bkz. Açık soru S2).
2. Saat kur: akrep ve yelkovan −/+ düğmeleri; yelkovan 12'yi geçince akrep de ilerler. Onay düğmesine basmadan cevap sayılmaz; yanlış onayda kurulan saat bozulmaz.
3. Para say: küpürlerin üstündeki "5 TL", "50 kr" yazıları okunaklı. İpucu 1: paralar büyükten küçüğe dizilir, altlarında ara toplamlar çıkar.
4. Para öde: cüzdandaki paraya dokununca tepsiye eklenir, tepsideki paraya dokununca geri çıkar; zorluk 1'de toplam canlı görünür.

## fraction_pizza (kesir pizzası)
1. Böl: "eş parçalara bölünmüş" pizza ile eşit olmayan bölmeler gözle rahat ayırt ediliyor.
2. Seç: dilime dokununca dilim dışa kayar, kalın kenar ve onay işareti alır; tekrar dokununca geri döner. 12 dilimli pizzada bile doğru dilim seçiliyor.
3. İpucu 1: dilimler sırayla vurgulanıp sesli sayılır, sonra pay parlar.

## Asset geldiğinde (parti 010)
1. `item.para.*`, `item.yiyecek.pizza`, `ui.clock_face` dosyaları eklenince yer tutucu çizimlerin yerini alır; değer etiketleri paraların ortasında, pizza dilimleri görselin çemberiyle örtüşüyor, kadran rakamları kenara taşmıyor.

# Faz 4a — Türkçe şablonları ve sessiz okuma

Bu şablonların henüz ünite içeriği yok (Faz 4b, 4c). Cihazda denemek için geliştirici bir test durağı ekler ya da `tools/ui_screenshots.gd` karelerine (44–55) bakılır. Faz 3a'daki ortak kontroller (hata akışı, dokunma, hareketi azalt, renk körlüğü) burada da geçerlidir.

## trace (iz sür)
1. Harfi parmakla izle: numaralı yeşil noktadan başla, iz yolu boyunca kaydır. Beklenen: parmağın arkasından mürekkep çıkar, vuruş bitince boyanır ve sıradaki vuruşun numaralı noktası belirir.
2. Başka bir yere basmak hiçbir şey yapmaz (yalnızca başlangıç noktası büyüyüp küçülür); yanlış sayılmaz.
3. Yoldan bilerek çok uzaklaş. Beklenen: yumuşak "boop", kalem vuruşu baştan sona yavaşça çizer; yarım kalan mürekkep silinmez, kalınan yerden devam edilebilir.
4. Tolerans: 6 yaşında bir çocuğun biraz titrek izi zorluk 1–2'de kabul ediliyor; sondan başa (ters yönde) izlemek kabul edilmiyor.
5. `i`, `j`, `ö`, `ü`, `İ` gibi noktalı harflerde nokta tek dokunuşla konuyor.
6. **Öğretmen gözden geçirmesi (açık soru):** 29 küçük, 29 büyük harf ve 10 rakamın vuruş sırası ve yönü sınıfta öğretilenle aynı mı? (`content/trace/glyphs.json`; özellikle `T`, `5`, `k`, `K`, `y`.) Farklı olanları listele.

## syllable_build (hece kur)
1. Karoya dokun: sıradaki yuvanın hecesiyse yuvaya uçar ve yeşile döner; değilse hafifçe sallanıp yerinde kalır.
2. Kelime tamamlanınca (ses satırı varsa) kelime okunur.
3. "baba" gibi aynı heceyi iki kez içeren kelimede iki "ba" karosundan hangisine basılsa da doğru sayılır.
4. Zorluk 1'de çeldirici karo yok, zorluk 3'te hepsi var; 5 parçalı bir kelimede bile karolar ekrana sığıyor.

## story (hikâye)
1. Dinleme kipi: her sayfa açılınca okunur; hoparlör sayfayı yeniden okutur; ok sayfayı çevirir (sayfa çevirme sesi).
2. Son sayfadan sonra soru seslendirilir; kitap düğmesi hikâyeye döndürür (yanlış sayılmaz). Dinleme kipinde son sayfanın sesi bitince ok düğmesine dokunmadan da soru kendiliğinden gelir; sessiz okumada ok beklenir.
3. Sayfa metni büyük ve okunaklı; uzun cümleler kutudan taşmıyor.
4. **Sessiz okuma:** yönerge ve soru okunur ama sayfa okunmaz, hoparlör görünmez. İlk cevaptan sonra hikâyeye dönünce hoparlör çıkar. 2. yanlışta sorunun dayandığı sayfa kendiliğinden okunur.

## drag_match (sessiz okuma kipi)
1. `read: silent` durakta sözcük kartını tutmak ilk cevaba kadar ses çıkarmaz; ilk cevaptan sonra tutunca sözcük okunur. 2. yanlışta sıradaki çiftin sözcüğü okunur.
2. Faz 1 ünitesindeki çetele–rakam eşleştirmesi eskisi gibi (kart tutunca ses yok).

## Asset geldiğinde (parti 015, 016)
1. `ui.trace_pencil` gelince yön ipucunda sarı top yerine kalem görünür; kalemin ucu iz yolunun üstünde ilerliyor.
2. `ui.page_next`, `ui.book` hikâye düğmelerinde kodla çizilen ok ve kitabın yerini alır; `sfx.page_turn` sayfa çevrilirken çalar.

## Faz 7a — Ağaç Evi, Tekrar Bulutu, veli paneli
1. **Ağaç Evi girişi:** haritada ortadaki ağaç eve dokun. Beklenen: "Bilge'nin Ağaç Evi" okunur, oda açılır. Hiç süs yokken Bilge "Ağaç evim şimdilik boş..." der; rafta kilitli bir yuva ve yıldız sayacı (ör. "2 / 5") görünür.
2. **Süs açılması:** toplam 5 yıldıza ulaşan durağı bitir. Beklenen: sonuç ekranında çıkartmadan sonra süs görseli çıkar ve Bilge "Ağaç evim için yeni bir süs kazandın!" der.
3. **Sürükle-düzenle:** Ağaç Evi'nde raftaki süsü parmakla odaya sürükle, bırak. Beklenen: süs bırakılan yerde kalır; parmağın altında hafifçe büyür (hareketi azalt açıkken büyümez). Süsü rafa geri sürükle: rafa döner. Uygulamayı kapat-aç: yerleşim korunur.
4. **Kilitli yuva:** kilide dokun. Beklenen: Bilge "Bu süs için biraz daha yıldız toplayalım!" der; ceza ya da bekleme yok.
5. **Tekrar Bulutu:** bir durağı 1 yıldızla bitir (çok yanlış yap) ya da ertesi gün 3 yıldızlı bir durağın patikasına gir. Beklenen: patikanın sağ üstünde Tekrar Bulutu belirir, Bilge "Tekrar Bulutu geldi!" der. Buluta dokun: 3 karışık tur oynanır; sonuçta yıldız görünür, "Tekrar oyna" düğmesi yoktur. "Devam" ile patikaya dönülür; iyi oynandıysa bulut kaybolur.
6. **Evde etkinlik önerileri:** veli paneli -> **Evde** -> ders düğmesi. Beklenen: seçili profilin sınıfında seçili dersin çıktı adı ve öneri metni listelenir; sınıf (Profil ve yedek) değişince liste değişir. Metinler doğru Türkçe yazımla ve çevrimdışı görünür.

## Asset geldiğinde (parti 023, 024)
1. `decor.*` görselleri eklenince rafta ve odada yer tutucuların yerini alır; süsler kırpılmadan ve aynı ışıkta görünür.
2. `vo.genel.tekrar_giris`, `vo.genel.agac_ev_bos`, `vo.genel.agac_ev_kilitli` kayıtları cihaz sesinin yerine çalar.

---

# Faz 5a — `sort_bins` ve `scenario` şablonları

Bu şablonların henüz ünite içeriği yok (içerik Faz 5b, 3c–3e ve 6'da gelir). Cihazda denemek için geliştirici bir test durağı ekler ya da `tools/ui_screenshots.gd` karelerine (60–63) bakılır. Faz 3a'daki ortak kontroller (hata akışı, dokunma, hareketi azalt, renk körlüğü) burada da geçerlidir.

## sort_bins (kutulara ayır)
1. Öğeyi parmakla sürükle, doğru kutuya bırak. Beklenen: öğe küçülerek kutunun iç bölmesine oturur; yanlış kutuda geri seker; kutu dışına bırakınca sessizce geri döner (yanlış sayılmaz).
2. Kutular hem şekil rozetiyle (kalp, kare, yıldız...) hem renkle ayrılıyor; gri tonlamada da hangi kutunun hangisi olduğu anlaşılıyor.
3. Kutuya (öğe sürüklemeden) dokununca etiketin adı okunur; cevap sayılmaz.
4. Zorluk 1'de her kutuda bir örnek öğe baştan durur; zorluk 3'te kutular boş başlar.
5. İpucu 1: sıradaki öğe ve kutusu parlar. Çözüm: kalan öğeler sırayla kutularına yerleşir. 9 öğede bile yerleşen öğeler kutunun içinde kalıyor.

## scenario (durum seç)
1. Üstte durum görseli, altta 2–3 davranış kartı; soru seslendirilir ve tekrar dinlenebilir.
2. Yanlış karta dokun. Beklenen: kart hafifçe eğilir, sahne kısa süre sonucu gösterir, (varsa) sonuç cümlesi okunur, sonra sahne geri gelir. Ceza hissi yok: titreşim ya da kırmızı çarpı yok, yalnızca olağan yumuşak "boop" sesi. Denenen kart soluklaşır ve yeniden seçilemez.
3. Sonuç gösterilirken başka karta dokunmak bir şey yapmaz.
4. Zorluk 1'de 2 seçenek, zorluk 2–3'te 3 seçenek görünür.
5. 2. yanlışta ipucu: ipucu cümlesi okunur, sahne parlar; geriye yalnızca doğru kart kalır.

---

# Faz 4b — 1. sınıf Türkçe (Harf Vadisi)

1. sınıf profilde Harf Vadisi artık açıktır: 9 ünite, 65 durak (`content/g1/turkce/u01–u09.json`). Patika programın işleniş sırasını izler: okumaya hazırlık → harf grupları (a n e t i l / o k u r ı m / ü s ö y d z / ç b g c ş / p h v ğ f j) → bağımsız okuma temaları.

1. **Harita:** 1. sınıf profilde Harf Vadisi'ne dokun. Beklenen: patika açılır, ilk durak "Sesin sahibi kim?" parlar; 2. ve 3. sınıf profillerinde bu duraklar görünmez.
2. **Hazırlık:** "Sesin sahibi kim?" durağında hoparlöre dokununca ses kaynağının sesi yeniden okunur; "Doğal mı, yapay mı?" kutuları yaprak ve çark simgeleriyle ayrılıyor; "Çizgi çalışması"nda dikey, yatay, eğik çizgi ve yuvarlak izlenebiliyor.
3. **Harf durağı (ör. "Aa sesi"):** sırasıyla sesi geçen resmi bulma, sesin harfini bulma, küçük harfi izleme, büyük harfi izleme ve (ikinci harften sonra) hece ya da sözcük yazma. Beklenen: yönergeler harfin **sesini** söyler; harf seçeneklerinde yalnızca öğrenilmiş harfler bulunur.
4. **Ses temelli yöntem:** harf ünitelerindeki okuma ve yazma turlarında (sözcük eşleştirme, hece kurma, cümle kurma) yalnızca o ana kadar öğrenilmiş harfler geçer. Otomatik olarak `tests/unit/test_g1_turkce_content.gd` denetler; cihazda göze çarpan bir tutarsızlık olursa not al.
5. **Rakamlar:** 1. temada 1–4, 2. temada 5–0 yazılıyor; "Dinle ve duyduğun rakama dokun" turlarında sayı sesi okunuyor.
6. **Sessiz okuma:** "İlk sözcüklerim", "Cümle kuruyorum", "... grup tamam!" ve "Oku, anla" duraklarında sözcük, cümle ve hikâye sesi ilk cevaba kadar çıkmıyor; yönerge ve sorular okunuyor.
7. **Okuma üniteleri (5.–8. tema):** dinleme hikâyesi sayfa açılınca okunuyor; sessiz okuma hikâyesinde yalnızca sorular okunuyor. "Nasıl konuşmalı?" durumlarında yanlış seçimde ceza yok, ipucu cümlesi okunuyor.
8. **Öğretmen gözden geçirmesi (açık soru):** hikâyeler, cümleler ve sözcük seçimleri programın tema içeriğine uygun ve 1. sınıf düzeyinde mi? Uygun olmayanları durak adıyla listele.

## Asset geldiğinde (parti 060–066)
1. `item.*` sözcük, sahne ve simge görselleri (060–062) yer tutucuların yerini alır; resimler sözcüğü tek bakışta anlatıyor (ör. "nar", "ırmak", "örtü").
2. Çıkartmalar (063) albümün Türkçe sayfasında görünür.
3. Harf sesleri (064) harfin adını değil sesini söylüyor ("ne" değil "nnn"); ünlü eklenmemiş.
4. Durak ve hikâye seslendirmeleri (065, 066) cihaz sesinin yerine çalar.

# Faz 3b — Matematik için yeni mekanikler

Ekran görüntüleri: `tools/ui_screenshots.gd` (Faz 3b kareleri). Gerçek cihazda kontrol edilecekler:

## Ortak
1. 1. sınıf profilinde terazi karşılaştırma seçenekleri "daha az / eşit / daha çok" sözcük kartı; her kartın üstündeki minik terazi ikonunda ağır kefe aşağıda ve içinde top var. 2. ve 3. sınıfta `<`, `=`, `>`.
2. Çok adımlı turlarda (sıraya diz, örüntü, eşleştir, grafik kur) birkaç yanlış yapınca yıldız yine en çok bir yanlış sayılmış gibi geliyor.

## Tahmin modu (count_choose, balance)
1. Tahmin karoları "≈10" biçiminde; tahmine dokununca cevap sesi (doğru/yanlış) çalmıyor, karo sola geçiyor.
2. Sayma: her nesneye dokununca üstüne sıra numarası çıkıyor ve sayı okunuyor; aynı nesneye ikinci dokunuş sayılmıyor. Hepsi sayılınca "yakın / uzak" kartları geliyor.
3. Tartma: "+" düğmesi her basışta sağ kefeye bir küp koyuyor, terazi her küpte biraz düzeliyor ve küp sayısı nesneye eşit olunca dengeleniyor.
4. İşlem: doğru sonuç "?" yerine oturunca terazi dengeleniyor, sonra yakın/uzak sorusu geliyor. İpucu 1 (yargıda): iki kartın üstünde tahmin ile sonucun farkı görünüyor.

## Rakam karosu girişi (listen_find yazma)
1. Duyulan sayı hoparlör düğmesiyle tekrar dinlenebiliyor; rakam karoları sıradaki boş kutuyu dolduruyor, dolu kutuya dokununca boşalıyor. Kutular dolmadan onay cevap sayılmıyor; yanlış onaydan sonra rakamlar yerinde kalıyor.

## clock_money (1. sınıf)
1. Saat okumada seçenek karolarında rakam yok, hoparlör var; dokununca saat sesle okunuyor ve karo yukarı kalkıp kesik çerçeve alıyor. Onay düğmesi seçimi denetliyor.
2. Saat kurmada hedef saat yazılı değil; hedef karosuna dokununca saat okunuyor. 1 kuruş artık hiçbir yerde çıkmıyor.

## grid (kareli zemin)
1. Yol kur: ok kartlarına dokununca alttaki programa ekleniyor, programdaki karta dokununca çıkıyor. Oynat düğmesiyle gezgin kare kare yürüyor; duvara ya da kenara çarpınca hafifçe sekip duruyor, başa dönüyor ve program kalıyor. Zorluk 1'de program izi zeminde görünüyor.
2. Yolu izle: verilen programın bittiği kareye dokunmak kolay; kareler en az 128 px.
3. Boyama: kareye dokununca boyanıyor, tekrar dokununca siliniyor; boyalı kare renkten başka iç işaretle de ayırt ediliyor. Simetride verilen yarı kilitli ve farklı görünüyor; eksen kalın kesik çizgi.
4. Silüet ve "N parça": silüet zeminde soluk; N parçada sayaç (zorluk 1) doğru sayıyor, bitişik olmayan kareler kabul edilmiyor.

## chart_build (veri)
1. Nesneler doğru satıra/sütuna sürüklenince grafikte çetele çizgisi, sayı, küçük resim ya da nokta beliriyor; yanlış yere bırakılan nesne geri dönüyor. Beşli çetelede beşinci çizgi çapraz.
2. Sorular sesle soruluyor; "en çok / en az" seçenekleri kategori resimleri. Küçük resimler ve noktalar telefonda da seçilebiliyor (dokunma hedefi değiller ama okunaklı olmalılar).

## Asset geldiğinde (parti 011, 012)
1. `char.grid.gezgin`, `ui.grid.hedef`, `ui.grid.duvar` eklenince kodla çizilen piyon, bayrak ve blok yerine geçiyor ve kareden taşmıyor; gezginin yönü oyunun çizdiği okla anlaşılıyor.
2. `vo.tahmin.*` ve `vo.saat.*` kayıtları geldikten sonra cihazın TTS sesi yerine kayıtlar çalıyor.

---

# Faz 3e — 3. sınıf Matematik içeriği

3. sınıf profil açıp Sayı Ormanı'nda 6 ünitenin (36 durak) birkaç durağını oyna. Gerçek cihazda kontrol edilecekler:

## Ortak
1. Kart ve kutu üzerindeki kısa metinler ("yüzler", "tek", "kurala uyar" gibi) telefonda da okunuyor; yazı karoya sığıyor ve çok küçülmüyor.
2. Hikâye turlarında (problem çözme, problem kurma, simetri, cisimler) metin seçenekleri tek satıra sığıyor; sayfa metni sesle okunuyor ve tekrar dinlenebiliyor.
3. Üç basamaklı sayılar (ör. 342, 999) seslendirmede doğru okunuyor.

## Balon patlat: çarpma ve bölme
1. "3 × 4" ve "12 ÷ 3" işlemleri doğru glifle görünüyor; doğru sonuç balonu patlayınca tur bitiyor.
2. Çarpma ve bölmede ipucu 1 sayı doğrusu/blok modeli göstermiyor, yalnızca seçenekleri azaltıyor. Toplama ve çıkarmada model eskisi gibi.

## grid: yatay simetri ekseni
1. "Simetriği tamamla" durağında yatay eksenli turlarda eksen kalın yatay kesik çizgi; verilen yarı üstte, çocuk alt yarıyı boyuyor.

## İçerik
1. Bir öğretmen üniteleri gözden geçirsin: sorular programın işleniş sırasını izliyor mu, problem metinleri 3. sınıfa uygun mu (u03 n05–n07)?
2. Tahmin et, say (u01 n10): nesne sayısı en çok 20; tahmin karoları ve sayma adımı çalışıyor.

## Asset geldiğinde (parti 050–053)
1. `item.blok.*`, `item.sekil.*`, `item.cisim.*`, `item.simetri.*` görselleri eklenince yer tutucuların yerini alıyor; şekillerin köşe sayısı kartta açıkça okunuyor.
2. 36 `st.matematik.*` çıkartması albümde görünüyor.
3. `vo.g3.matematik.*`, `vo.sayi.*`, `vo.ad.*`, `vo.g3m.*` kayıtları gelince cihaz sesi yerine kayıtlar çalıyor.

---
## Faz 3d — 2. sınıf Matematik
1. `grid` döndürme: referans şekil soluk gösteriliyor; döndürülmüş şekil zeminin herhangi bir yerine boyanınca kabul ediliyor, ayna görüntüsü kabul edilmiyor. Büyütmede her kare 2 × 2 boyanınca kabul ediliyor.
2. Haritada 2. sınıf Matematik bölgesinde 6 ünite ve 42 durak açılıyor; her durağın girişini Bilge okuyor, tur yönergeleri hoparlörle tekrar dinlenebiliyor.
3. 21–100 arası sayılar (rakam yazma, sayı adı eşleme, onluk/birlik) doğru seslendiriliyor; kayıt yoksa cihazın Türkçe sesi düzgün okuyor ("kırk yedi").
4. Para turlarında 1 kuruş yok; "100 kuruş = 1 lira", "yarım lira = 50 kuruş" eşleşmeleri tek doğru cevaplı.
5. Tahmin turlarında (bardak, metre çubuğu, kilogramlık ağırlık) tahmin cevap sayılmıyor; kontrol adımında her nesneye dokunuluyor, sonra yakın/uzak kararı geliyor.
6. Veri turlarında grafikler iki kategoriyle kuruluyor; "en çok / en az / kaç fazla / toplam" soruları sesle soruluyor.
7. Bir sınıf öğretmeni ünite içeriklerini programla karşılaştırıyor (özellikle MAT.2.3.2–2.3.3 yapı/model sahneleri ve MAT.2.1.10 zaman birimleri).

## Asset geldiğinde (parti 040–045)
1. `item.cisim.*`, `item.sekil.*`, `item.yapi.*`, `item.model.*` görselleri gelince kartlardaki yazılı yer tutucu kalkıyor; dönmüş ve küçük çeşitler aynı nesne olarak tanınıyor.
2. `vo.sayi.21`–`100`, `vo.mat2.*` ve `vo.g2.matematik.*` kayıtları geldikten sonra cihaz sesi yerine kayıtlar çalıyor.

---

# Faz 3c — 1. sınıf Matematik içeriği

Gerçek cihazda 1. sınıf profiliyle Sayı Ormanı'nda kontrol edilecekler (asset'ler gelmeden yer tutucularla da oynanabilir):

## Sıra ve yol
1. Sayı Ormanı yolu "Kedi nerede?" ile başlıyor (geometri önce); Faz 1 durakları onu izleyen ünitede, "Tahmin et!" o ünitenin sonunda. Toplam 32 durak.
2. Faz 1'den kalan bir kayıtla açınca çökme yok (eski `u01` duraklarının yıldızları kaybolabilir; uygulama yayımlanmadığı için beklenen durum).

## Ünite ünite
1. **Yer, Yön ve Eş Nesneler:** konum seçeneklerinde hedef sesi ("Kedi kutunun içinde.") hoparlörle yeniden dinlenebiliyor. Kareli zeminde gezgin yalnızca ileri / sağa dön / sola dön kartlarıyla yürüyor. "Eşini bul"da sol ve sağ kartlar birebir aynı resim.
2. **Sayılar ve Nicelikler (1):** "Kaçıncı sırada?" turlarında hayvanlar soldan sağa sabit sırada; yönerge "soldan say" diyor. Terazide seçenekler "daha az / eşit / daha çok" sözcük kartı. Ritmik saymada onar sayma 100'e kadar gidiyor; geriye saymada sayılar azalıyor. "Tahmin et!" turları tahmin → sayma → yakın/uzak akışında.
3. **Ölçelim:** ölçme aracı sorusu hoparlörle yeniden dinlenebiliyor; tartma turunda küpler eklenince terazi dengeleniyor.
4. **Toplama ve Çıkarma:** hikâye sayfası okunuyor, resim solda; sayfa hoparlörü Bilge'nin sağında, üstüne binmiyor. İşlem kartlarında `+` ve `−` okunaklı; "3 + 2 = 5" gibi uzun kartlar karoya sığıyor.
5. **Paralarımız:** her para sesle adlandırılıyor; ödeme turunda tepsideki tutar hedefe eşit olunca onay kabul ediyor, tepsiden para geri alınabiliyor.
6. **Şekiller:** yuvarlak / köşeli kutularının etiketine dokununca sözcük okunuyor. Dikdörtgen kutusunun rozeti yıldız; kutunun asıl etiketi dikdörtgen resmi.
7. **Verileri Düzenleyelim:** çetele, tablo ve nesne grafiği turları; sorular sesle soruluyor.

## Asset geldiğinde (parti 030–034)
1. Konum resimlerinde kedi ve kutu her resimde aynı; sağ ve sol bakana göre doğru.
2. Şekil resimlerinde kare ile dikdörtgen kolayca ayırt ediliyor; şekillerde yüz ya da süs yok.
3. Yarışçı hayvanlar sağa bakıyor; küçük ayıcık ve top belirgin biçimde küçük.
4. Hikâye sahnelerinde nesne sayıları hikâyeyle aynı.

---

# Faz 6 — Fen Bilimleri 3 (Keşif Laboratuvarı)

Sekiz ünite, 20 durak (`content/g3/fen/u01`–`u08.json`). Görseller ve sesler gelene kadar her kart Türkçe adını yazan bir yer tutucu, her satır cihazın Türkçe sesi olarak görünür/duyulur.

## Bölge
1. 1. ve 2. sınıf profiliyle haritaya gir. Beklenen: Keşif Laboratuvarı'nın rozeti, kilidi ya da sisi yok; bina alanına dokunmak hiçbir şey yapmaz. 3. sınıf profilinde rozet görünür ve patika açılır.
2. 3. sınıf profiliyle lab'a dokun. Beklenen: patikada 20 durak, ünite sırasıyla (Bilimsel Keşif Yolculuğu ilk).

## İçerik akışı
1. Her ünitenin ilk durağını oyna. Beklenen: Bilge'nin girişi, 3–5 tur, sonuçta yıldız ve Fen albümüne yeni çıkartma.
2. "Bilim insanları" durağı: hikâye iki sayfa, sorular sayfaya dönerek cevaplanabiliyor; metin seçenekli soruda kartlar okunaklı.
3. Metin kartlı turlar ("Dokunma", "Mineraller", "Yön değiştirir"): kart yazısı telefonda rahat okunuyor mu? Küçük kalan varsa not al.
4. `listen_find` metin turlarında hoparlör düğmesi soruyu yeniden okuyor.
5. "Elektriği tasarruflu kullanalım": sayı kartlı sorularda (4, 12) doğru sayı kabul ediliyor; yanlışta nazik sonuç ve ipucu geliyor.
6. Güvenlik turlarında (ıslak el, yıpranmış kablo, fişi kablodan çekmek, yola koşmak) yanlış seçim korkutucu değil; sonuç cümlesi okunuyor.
7. Albümün Fen sayfasında 20 çıkartma yeri var; kazanılanlar renkli görünüyor.

## Asset geldiğinde (parti 090–096)
1. `item.fen.*` görselleri kartlarda ve kutularda kesilmeden, aynı ışık ve bakış açısıyla görünüyor.
2. Senaryo sahneleri (093) çerçeveye sığıyor; `alti_lamba` sahnesinde altı ışıklı pencere sayılabiliyor; `tuketim_grafik` sahnesinde sağdaki sütun belirgin kısa.
3. Seslendirmede (095, 096) bilimsel terimler (paleontolog, mikroskop, mineral) doğru telaffuz ediliyor.

---

# Faz 4c — Türkçe 2. ve 3. sınıf içerikleri

16 ünite (`content/g2/turkce`, `content/g3/turkce`), 80 durak, 274 tur. Profilde sınıfı 2 ya da 3 yapıp Harf Vadisi'ne gir.

## Oynanış
1. Patika: 2. sınıfta 40, 3. sınıfta 40 durak görünür; patika yatay kayar, duraklar sırayla açılır.
2. Dinle ve Anla: hikâye sayfaları kendiliğinden okunur; sorular okunur ve yazılı da durur. Metin seçenekleri tek satırda, rahat okunur boyda.
3. Doğru Seçim: durum görseli (yoksa yer tutucu) ve 2–3 kart. Yanlış kartta nazik sonuç cümlesi okunur, ceza hissi yok. İkinci yanlışta Bilge'nin ipucu okunur.
4. Sessiz Oku: sayfa metni ilk cevaba kadar okunmaz, hoparlör görünmez; ilk cevaptan sonra hoparlör çıkar. Zıt/eş anlam eşleştirmesinde kart sesleri de ilk cevaptan sonra açılır.
5. Uzun kart yazıları (ör. "Türk Dil Kurumu", "Fısıldayarak") karoda iki satıra bölünür, kesilmez ve karodan taşmaz.
6. Yazım Kuralları: soru eki kartları (mı/mi/mu/mü) doğru cümleye oturur; 3. sınıfta pekiştirmeli sözcükler (masmavi, yemyeşil...) hecelerden kurulur, kurulunca sözcük okunur.
7. Durak bitince Türkçe çıkartması albümün Türkçe sayfasına eklenir.

## İçerik gözden geçirme (sınıf öğretmeni)
1. Hikâye ve okuma metinleri 2. ve 3. sınıf düzeyine uygun mu (uzunluk, sözcük seçimi)?
2. Her sorunun tek ve açık bir doğru cevabı var mı? Özellikle tahmin soruları ("Sence ... ne olur?") ve noktalama eşleştirmeleri ("Hava güzel" → ".").
3. Kısaltmaya gelen ekler (TBMM'ye, TDK'ya, TÜBİTAK'a) ve pekiştirmeli sözcüklerin hece bölünüşü doğru mu?
4. Atatürk ve kahramanlar temalarındaki bilgiler doğru mu?

## Asset geldiğinde (parti 070–075)
1. Seslendirme gelince (070, 071, 072) cihaz sesinin yerine kayıtlar çalar; hikâye sayfaları ve kart sözcükleri doğru satırla eşleşir.
2. Hikâye ve durum görselleri (073, 074) yer tutucuların yerini alır; hikâye görseli kitap sayfasında kare, durum görseli üstte geniş görünür.
3. Çıkartmalar (075) albümde görünür.

# Faz 5b — Hayat Kasabası (Hayat Bilgisi 1–3)

17 ünite, 53 durak (`content/g1–g3/hayat_bilgisi/`). Görseller ve sesler gelene kadar kartlar yer tutucu rengiyle, satırlar cihazın Türkçe sesiyle gelir; aşağıdaki adımlar asset'ler gelince yeniden yapılır.

## Akış
1. Her sınıf için bir profil aç (1, 2, 3). Haritada Hayat Kasabası'na dokun. Beklenen: 1. sınıfta 15, 2. sınıfta 21, 3. sınıfta 17 durak; patika kayıyor, numaralar sırayla.
2. Her ünitenin ilk durağını baştan sona oyna. Giriş satırını Bilge söyler, her tur yönergesi okunur ve tekrar dinlenebilir.
3. Senaryo turlarında yanlış karta dokun: ipucu cümlesi okunur, ceza hissi yok.
4. Kutulara ayırma turlarında kutuya dokununca etiketin adı okunur ("Uygun davranış", "Geri dönüşüm" gibi).
5. Hikâye turlarında sayfalar okunur, sorular sesli sorulur. 2–3. sınıftaki metin seçenekli sorularda soru cümlesi iki seçeneği de söylüyor.
6. Durağı bitirince Hayat Bilgisi çıkartması albüme düşer (albüm → Hayat Bilgisi sekmesi).

## İçerik gözden geçirmesi (sınıf öğretmeni)
1. Atatürk durakları: doğum yeri ve yılı, anne ve baba adları, okulların sırası (Mahalle Mektebi → Şemsi Efendi Okulu → Askerî Rüştiye → Askerî İdadi → Harp Okulu), kişilik özelliği ↔ başarı eşleşmeleri.
2. Millî ve dinî bayram hikâyeleri (2. sınıf 4. ünite): dil sıcak, kapsayıcı ve programın vurguladığı değerlerle (paylaşma, büyüklere saygı, dayanışma) uyumlu mu?
3. Kişisel alan ve güvenlik senaryoları (1. sınıf 2. ünite, 3. sınıf 2. ünite): çocuğu korkutmadan doğru davranışı gösteriyor mu?
4. Yön bulma (2. sınıf 5. ünite) ve afet önlemleri (2. sınıf 5. ünite, 3. sınıf 5. ünite) bilgileri doğru mu?
Düzeltmeler yalnızca `content/*.json` dosyalarında yapılır; `ContentValidator` testi geçmelidir.

## Asset geldiğinde (parti 080–086)
1. Davranış kartları yan yana konduğunda çocuk yazıya bakmadan doğru davranışı ayırt edebiliyor mu? Aynı çocuk figürü bütün kartlarda tutarlı mı?
2. Sahneler senaryo çerçevesinde (16:9) kırpılmadan görünüyor mu?
3. Krokiler (3. sınıf 5. ünite): üç kroki aynı mahalle, yalnızca kırmızı yıldızın yeri farklı.
4. Seslendirme: "yüz on iki", tarihler ve özel adlar (Zübeyde Hanım, Ali Rıza Efendi, Şemsi Efendi) doğru okunuyor.

# Faz 7b — Uyarlanabilir zorluk

Eşikler `scripts/core/adaptive_config.gd`'dedir. Simülasyon raporu: `godot --headless --path . -s res://tools/adaptive_report.gd`.

## Cihazda gözlem
1. Yeni bir profille Sayı Ormanı'nın ilk durağını hatasız oyna, durağı tekrar aç. Beklenen: aynı çıktının üç kusursuz turundan sonra turlar bir seviye zorlaşır (daha büyük sayılar, daha çok seçenek). Sıkıcı gelmemeli.
2. Aynı durakta bilerek iki kez yanlış cevap ver. Beklenen: aynı durağın sonraki turu kolaylaşır; ceza hissi yok, yıldız kuralı değişmedi.
3. Bir çocuğun 15–20 dakikalık oyununu izle: tur başına ilk denemede doğru cevap oranı kabaca 3'te 2 ile 10'da 9 arasında mı? Çok kolay ya da çok zorsa gözlemi yaz; düzeltme yalnızca yapılandırma dosyasında yapılır, ardından `tests/integration/test_adaptive_sim.gd` çalıştırılır.
4. Veli paneli -> İlerleme: tek kusursuz turdan sonra ustalık çubuğu %30 civarında (ham ustalık; zorluk kararı ayrı tahmin kullanır).

# Faz 8 — Sürüm adayı (cila, erişilebilirlik, düşük cihaz)

Otomatik denetimler her PR'da çalışır: dokunma hedefleri bütün ekranlarda ≥128 px (`tests/integration/test_a11y_screens.gd`), metin kontrastı WCAG AA (`tests/unit/test_contrast.gd`), düşük cihaz ayarları (`tests/unit/test_low_end_settings.gd`), APK izin ve boyut bütçesi (`scripts/ci-check-apk.sh`, 200 MB). Aşağıdakiler gerçek cihazda yapılır.

## Test cihazı
- Tercihen Android 8 (API 26), 2 GB RAM, 720p ekranlı eski bir telefon ya da tablet. Yoksa en eski erişilebilir cihaz; modeli ve Android sürümünü not et.
- APK: son PR → Checks → CI → Artifacts → `bilgi-adasi-debug-apk`.

## Performans
1. Soğuk açılış: uygulamayı kapat (son uygulamalardan da kaydır), aç. Açılış ekranından profil ekranına geçiş kaç saniye? Hedef: 5 sn altı.
2. Her bölgeye gir, bir durağı baştan sona oyna. Takılma, donma, ses kesilmesi var mı? Özellikle: sürükle-bırak (eşleştirme, kutulara ayırma), balon patlatma, grafik kurma.
3. 15 dakika kesintisiz oyna. Cihaz aşırı ısınıyor mu, oyun yavaşlıyor mu? Ayarlar → Pil'den uygulamanın tüketimine bak.
4. Oyunun ortasında ana ekrana çık, başka bir uygulama aç, 1 dakika sonra geri dön. Oyun kaldığı yerden sürüyor mu ya da en azından ilerleme kaybolmadan açılıyor mu?
5. Masaüstü ölçümü için: `godot --headless --path . -s res://tools/perf_probe.gd` (şablon kurulumu ≤50 ms, içerik yükleme ≤400 ms masaüstünde; düşük cihazda kabaca 6 katı).

## Erişilebilirlik
1. Her ekranda her düğmeye 6–7 yaşında bir çocuğun parmağıyla rahatça dokunulabiliyor mu? Yanlışlıkla komşu düğmeye basılıyor mu?
2. Veli paneli -> Ses ve ekran -> "hareketi azalt"ı aç: yıldız patlaması, Bilge sallanması, patika kayması duruyor ya da sadeleşiyor mu? Yanıp sönen hiçbir şey var mı (olmamalı)?
3. Her yönergenin yanında tekrar dinleme var mı ve çalışıyor mu? Sesi tamamen kıs: 2–3. sınıfta altyazı balonu yönergeyi gösteriyor mu?
4. Renk körlüğü: telefonda Ayarlar → Erişilebilirlik → Renk düzeltme (deuteranomali) aç. Kutulara ayırma, grafik ve doğru/yanlış geri bildirimi şekil ve simgeyle de anlaşılıyor mu?
5. Güneş altında ya da en düşük parlaklıkta yazılar okunuyor mu?

## Ses miksajı
1. Telefon hoparlöründe orta seste: müzik çalarken anlatım rahatça anlaşılıyor mu? (Anlatımda müzik kısılır.)
2. Kulaklıkla en yüksek seste: hiçbir ses patlamıyor, cızırdamıyor mu? "Yanlış" efekti sert değil, yumuşak mı?
3. Veli paneli -> Ses ve ekran'daki üç kaydırıcı ayrı ayrı çalışıyor ve uygulama kapanıp açılınca korunuyor mu?
4. Yeni ses dosyaları: `docs/assets/audio-mix.md` hedeflerine çekildi mi?

## Sürüm adayı ölçütleri
- [ ] CI yeşil (test + android-debug), APK boyutu bütçede.
- [ ] Yukarıdaki cihaz adımlarında engelleyici sorun yok; bulunanlar issue olarak açıldı.
- [ ] Öğretmen gözden geçirmeleri (Türkçe metinler, Hayat Bilgisi, harf vuruş sırası) tamamlandı ya da sürüm notunda "bilinen eksik" olarak yazıldı.
- [ ] En az öncelikli asset partileri (001–006, 064) geldi ya da yer tutucularla yayın kararı verildi.

# Faz 9 — Yayın paketi

1. `v1.0.0` etiketiyle "Sürüm" iş akışı yeşil; taslak GitHub sürümünde `bilgi-adasi.apk` ve `bilgi-adasi.aab` var, notlar `changelogs/1.txt`'den geldi.
2. İmzalı APK'yı eski debug sürümü kaldırdıktan sonra cihaza kur (imzalar farklı olduğu için üstüne kurulmaz). Uygulama adı "Bilgi Adası", simge doğru, Ayarlar → Uygulamalar → İzinler: "izin istenmedi".
3. Uçak modunda baştan sona bir durak oyna: hiçbir şey internet beklemiyor.
4. Play Console dahili testinde AAB'den kurulan sürüm aynı davranıyor; sürüm adı 1.0.0.
5. iOS (Mac hazır olunca): Xcode'dan gerçek cihazda açılış, bir durak, veli kapısı; App Store Connect'te "Veri Toplanmıyor".


## Faz 9b — Mağaza hazırlığı (Emrah, cihazda)
1. Telefona kurulan sürümün ana ekranında simge Bilge. Android 13 ve üzerinde "temalı simgeler" açıkken tek renk Bilge silüeti görünür.
2. Açılışta Godot logosu görünmez: önce deniz rengi ekran, sonra açılış sahnesi.
3. iPad'de (ya da 4:3 tabletlerde) ve 20:9 telefonlarda dünya haritası tek ada olarak görünür. Kenarda ikinci, büyütülmüş ada ya da dikiş yok.
4. Hayat Kasabası patikasında okul tabelası yazısız.
5. iOS: veli paneli → Profil ve yedek → "Yedeği dışa aktar", sonra Dosyalar → "Bu iPhone'da" → Bilgi Adası klasöründe yedek dosyası görünür.
6. Mağaza ekran görüntüleri (`fastlane/metadata/android/en-US/images/`, `fastlane/screenshots/tr/`) güncel arayüzle aynı.

## Motivasyon M1 — dersin içi (Emrah, cihazda)
1. **Yanlış sonrası kesme:** 2. ya da 3. sınıfta bir turda yanlış cevap ver. "Tekrar dene" satırından sonra yönerge tekrar okunurken (en az 1 sn sonra) bir cevaba dokun: ses kesilir ve dokunuş cevap olarak değerlendirilir. 1. sınıfta aynı adımda hedef uyaran (ses ya da sözcük) yeniden çalar. Yanlıştan hemen sonraki çift dokunuş yok sayılır.
2. **Hareketi azalt:** Ayarlarda "Hareketi azalt" açık, ses kapalıyken doğru cevap ver. Bilge'nin sevinç pozu ve doğru seçilen öğede onay işareti yine görünür.
3. **Günlük sınır ve yumuşak kapanış:** Veli panelinden günlük sınırı 10 dk yap. Süre dolmaya yaklaşınca durak başlamadan "Önce bu durak, sonra dinleniyoruz" uyarısı gelir. Durağı bitir: "Bugünlük burada duralım" söylenir ve dinlenme ekranı açılır. Uygulamayı kapatıp yeniden aç: kilitli değil, oyun açılır.
4. **Süre son turda biterse:** Son turda süreyi bitir. Önce sonuç ekranı görünür, ardından dinlenme ekranı gelir; durak yarıda kesilmez.
5. **Oturum sonu ekranı:** Arka planda Ağaç Evi, Bilge el sallıyor, bugün kazanılan çıkartmalar görünür. Metinlerde "yarın" ifadesi yok. Tekrar dinleme düğmesi çalışır.
6. **Ev düğmesi:** Bir durağın ortasında ev düğmesine bas. Öğrenme (ustalık) ilerlemesi kaydedilmiş kalır; durağı yeniden açınca durak baştan başlar. Düğmeye art arda basınca çift kayıt olmaz.
7. **Sonuç ekranı:** Yalnızca kazanılan yıldızlar görünür (boş yuva yok). Arka plana dokunmak sonuç animasyonunu hızlandırır.
8. **Sayma turunda onay işareti:** Bir `count_choose` turunda (ör. 1. sınıf Matematik, sayma) doğru sayıya dokun. Yeşil onay işareti seçilen sayının üstünü örtmez; sayı okunur kalır.
9. **Ev düğmesinin yeri:** Her ders ekranında (bütün şablonlar) sağ üstteki ev düğmesi en yakın cevap hedefinden (seçenek, sürükleme kartı, yuva) en az 24 px uzakta durur. Cevap verirken yanlışlıkla kolayca basılmaz.
10. **Yumuşak kapanıştan dönüş:** 3. adımdaki yumuşak kapanıştan sonra "Bir büyüğünü çağır" ile veli kapısını aç ve Geri'ye bas: profil seçimine dönülür ve çocuk oynamaya devam edebilir. Bu beklenen davranıştır (yumuşak kapanış süreyi kilitlemez).

## Motivasyon M1b — veli tarafı (Emrah, cihazda)
1. **İlk kurulum:** Yeni kurulumda profil oluşturunca veli kapısından sonra ilk kurulum ekranı açılır. Hiçbir süre seçili başlamaz ("Bitti" kapalıdır); "Önerimiz" yazısı önerilen sürenin altındadır (1. sınıf için 15 dk, 2. ve 3. sınıf için 20 dk). Altyazı seçeneği mevcut ayardan başlar (yeni kurulumda kapalı). Bir süre seçince "Bitti" açılır ve oyuna geçilir.
2. **Kapıda Geri:** Veli kapısında Geri'ye bas: kurulum atlanır ve harita açılır (bugünkü süre zaten dolmuşsa dinlenme ekranı açılır). Kurulum ancak bir sonraki yeni profilde yeniden sorulur.
2a. **Eski kurulum:** Günlük süresi daha önce ayarlanmış bir kurulumda yeni profil oluştur: ilk kurulum sorulmaz, doğrudan oyuna geçilir. Panelden süre değiştirilmişse de kurulum bir daha sorulmaz.
3. **İki çocuk, ayrı dakikalar:** İki profil oluştur, ikisinde de oyna. Veli panelinde Süre bölümünde kullanım satırının altında her çocuğun dakikası ayrı yazar ("Ece: 10 dk · Ali: 2 dk"). Tek profilde bu satır yoktur.
   Not: güncelleme günü çocuk başı dakikalar toplamı tutmayabilir (güncellemeden önceki süre çocuklara bölünmedi). Profil, kapı, kurulum ve panel ekranlarındaki süre son seçilen çocuğa yazılır; sayaç bu ekranlarda durmaz (bilerek).
4. **Bugün kartı:** Oturum sonu ekranından "Bir büyüğünü çağır" ile panele gir: Süre bölümünde en üstte "Bugün" kartı (bugün çalışılan dersler ve evde öneri) görünür, "Bugünlük süreyi aç" düğmesi kartın altında kalır. Başka bölüme geçip dönünce kart kalkar.
5. **Fen Bilimleri adı:** Panelde ders düğmelerinde ve Bugün kartında "Fen Bilimleri" adı taşmadan, kesilmeden görünür.

## Motivasyon M2a — ada yapıları pilotu (Emrah, cihazda)
Önkoşul: 1. sınıf profili, Türkçe. Bütün görseller gelmediyse yer tutucular görünür; adımlar yine geçerlidir.
1. **İnşa:** Türkçe ünite 1'in ilk bölümünü bitir (u01'in 3. durağı). Sonuç ekranından patikaya dönünce kamera boş aralığa kayar, "Burada bir şey yapalım! Dokun, birlikte kuralım." söylenir. İlk dokunuştan önce aralıkta yalnızca yapım alanı görünür; yapının kendisi (silüeti bile) görünmez.
2. **Üç dokunuş:** Yapıya üç kez dokun: her dokunuşta yapı biraz daha belirir, üçüncüde biter. Bilge yapının adını ve "ne işe yarar" cümlesini söyler, kamera açık durağa döner. Çok hızlı dokunuşlar (0,25 sn'den sık) sayılmaz.
3. **Dokunmadan bekle:** Başka bir bölümün inşasında hiç dokunma: yapı kendiliğinden kurulur ve tamamlanır.
4. **Hareketi azalt:** Ayarlarda "Hareketi azalt" açıkken inşa 1 dokunuşta biter; toz ve kayma animasyonu yok, yapı yine görünür.
5. **Oyuncak döngüsü:** Kurulmuş bir yapıya dokun: yapıya göre sallanma, parıltı, dönme ya da ses oynar. Aynı yapıya art arda dokununca döngü sırayla ilerler. Rüzgârgülünün kanatları döner; hareket azaltılınca dönmez.
6. **Bayrak direği:** Kurulumda dokunma yok: kamera aralığa kayarken bayrak direği yavaşça belirir, kutlama sesi yok, ardından Bilge'nin saygılı satırı. Kurulduktan sonra dokununca oyuncak hareketi yok. Bayrak direğin tepesinde, doğru oranda ve doğru renkte.
7. **Yapım alanı:** Yalnızca o anki bölümün aralığında görünür; gelecekteki bölümlerde yok. Süre ön uyarısı ("Önce bu durak, sonra dinleniyoruz") geldikten sonra patikaya girince alan görünmez. Alana dokununca "Burada bir şey yapılacak." söylenir.
8. **Ağaç Evi'nde sayaç yok:** Rafta "x/y" ya da "kaç yıldız kaldı" yazısı yok; kilitli yuva yok.
9. **Boş Ağaç Evi:** Hiç süsü olmayan profilde Bilge "Burası bizim ağaç evimiz. Sessiz ve sakin bir yer." der; yıldızdan söz edilmez.
10. **Yeni süs:** Yeni açılan süs rafın en başında, yıldız rozetiyle görünür. Rozet bir kez görünür; Ağaç Evi'ni kapatıp açınca kalkar.
11. **Dokunma ve sürükleme:** Rafta bir süse dokununca oyuncak oynar; parmağı sürükleyince süs odaya taşınır (dokunma sürüklemeyle karışmaz). Telefonda dokunmatik sürükleme de çalışır (fare değil, gerçek parmak). Raf yatay kaydırılabilir; süse basılı tutup kaydırma takılı kalmaz.
12. **Eski kayıt:** Güncellemeden önceki profille aç: odaya yerleştirdiğin süsler yerinde. Eskiden bitmiş bölümlerin yapıları patikada hazır görünür (inşa seli yok).
13. **İnşa sırasında ev düğmesi:** Bir inşa sürerken (dokunuşlar bitmeden) sağ üstteki ev düğmesine bas: harita açılır. Aynı derse yeniden girince o inşa baştan yeniden oynar; yapı kaybolmaz.
14. **Bölüm sonunda yumuşak kapanış:** Süre ön uyarısından sonra bir bölümün son durağını bitir; oturum sonu ekranı gelir. Ertesi girişte (süre yeniden varken) patikaya girince o bölümün inşası oynar.
15. **Türkçe'nin son bölümü:** Türkçe'nin son bölümünü bitirip patikaya dön: kamera patikanın başından sona hızla süpürmez; son duraklar ve aralık yakında görünür, inşa oradan başlar.

## Motivasyon M2b — bütün bölgeler ve ek parçalar (Emrah, cihazda)
Önkoşul: M2a adımları geçerli. Görseller gelmediyse yer tutucular görünür; adımlar yine geçerlidir. Her ders için yapı eşlemesi: `docs/curriculum/landmark-themes.md`.
1. **Ek parçayı görme yolu:** 1. sınıf profiliyle bir Türkçe temasının (ör. Türkçe ünite 1, ilk bölüm) bütün duraklarını bitir ve yapıyı kur. Profilin sınıfını 2 yap ve 2. sınıf Türkçe'de aynı temanın ünitesini bitir (ör. 2. sınıf, aynı yapıyı paylaşan ilk ünite; eşleme tablosunda aynı yapı adına bak). Patikaya dönünce yeni bir yapı değil, aynı yapının üstünde **ek parça** (flama dizisi) belirir.
2. **Ek parçanın akışı:** Ek parça inşasında yapım alanı ya da üç dokunuş yoktur; tek dokunuş yeter, dokunmazsan kendiliğinden tamamlanır. Bilge "Yapımıza yeni bir parça eklendi!" der. `sfx.build_done` ve yapı adı yeniden okunmaz.
3. **Sınıfa göre biçim:** 2. sınıfta flama dizisi (yapının üstünden sarkar), 3. sınıfta renkli ışık dizisi (sabit yanar, yanıp sönmez). Ek parça durgundur, dönmez, yazı içermez. Dönen parçası olan yapıda (rüzgârgülü) ek parça kanatların **üstünde** görünür ve kanatlarla birlikte dönmez.
4. **Saygılı yapı:** Bayrak direği gibi saygılı yapılarda ek parça flama ya da ışık değil, dipte çiçek öbeğidir (2. sınıf solda, 3. sınıf sağda). Kurulumda dokunma, `sfx.build_done` ve oyuncak hareketi yok; yalnızca `vo.yapi.ek_parca` satırı söylenir.
5. **Yeni dersler:** 1. sınıf profiliyle Matematik, Hayat Bilgisi ve (3. sınıf profiliyle) Fen Bilimleri'nde bir bölüm bitir: her derste yapım alanı yalnızca o anki bölümde görünür, inşa, yapı adı ve "ne işe yarar" cümlesi Türkçe'dekiyle aynı akışla gelir. Bir yapı tek derse aittir (başka derste aynı yapı yok).
6. **Uzun ünite:** 8 ve daha fazla duraklı bir ünitede (ör. 1. sınıf Matematik ünite 2) konu sınırında ikinci bir yapı kurulur; ilk yapı ünite ortasında, ikincisi sonunda.
7. **Haritada süsler:** Birkaç yapı kurduktan sonra haritaya dön: tamamlanan yapılar bölge adasının kara yüzeyinde küçük (44–56 px) süsler olarak durur. Süsler dağınık yerleşir (ızgara ya da envanter sırası gibi durmaz), Ağaç Evi görselinin, rozetlerin, köşe düğmelerinin ve Bilge'nin düşünce balonunun üstüne binmez. Süslere dokunmak bir şey yapmaz, hemen altındaki bölgeye girilir. Süsler durgundur ve yazı ya da sayaç ("+3") yoktur. Gelecekteki (kurulmamış) yapılar haritada hiç görünmez.
8. **4:3 ekran (iPad):** Kalabalık bir adada her yapı sığmaz; sığmayanlar haritada çizilmez ama patikada görünür. Sayaç ya da "+N" çıkmaz.
9. **Eski kayıt:** M2a'dan (ya da önceki sürümden) güncellenen profille aç: daha önce bitmiş bölümlerin yapıları patikada hazır görünür; yeni dersler için inşa seli ya da sessiz yeniden oynatma yoktur. Yeni kataloğa eklenen, daha önce bitmiş bölümler sessizce "gösterilmiş" sayılır.
10. **Hareketi azalt:** Ayarlarda açıkken ek parça inşası tek dokunuşta (ya da hemen) biter, kamera kaymaz; ek parça ve süsler yine görünür.
11. **Öğretmen gözden geçirmesi:** `docs/curriculum/landmark-themes.md` içindeki 27 yeni yapı adı, "ne işe yarar" cümleleri ve ünite eşlemesi öneridir; bir öğretmen okumalıdır (özellikle Hayat Bilgisi'nde taş köprü: ünite yer ve ülke temalı, saygılı sayılmadı).
12. **Görseller gelince:** 107'den gelen görseller yerleşince bir yapının patikada (240 px) ve haritada (48 px) okunaklı olduğuna bak; bahçe şemsiyesi dört eş dilim, grafik panosu ilerleme göstergesi gibi görünmüyor, ilk yardım çantasında küçük artı var, saat kulesinde rakam yok, büyüteçte ışık ışını yok, pil ve ampulde duy yok.

## Motivasyon M3 — Bilge'nin deneme turları ve istekleri (Emrah, cihazda)
Önkoşul: Ders Matematik. 1. adım için 3. sınıf profili ya da 2. sınıf profiliyle `g2.matematik.u03.n03`; diğer adımlar için adımın yazdığı sınıf. Veli panelinde "Ses ve ekran" sekmesinde "Bilge'nin deneme turları" açık.
1. **Bilge turunu görme:** Bilge turu için, o turun kazanımında en az 3 deneme (n ≥ 3) gerekir; ilk oynayışta bunu 3. sınıf Matematik'in bazı durakları ve 2. sınıfta `g2.matematik.u03.n03` sağlar. 3. sınıf profiliyle Matematik ünite 1'de `g3.matematik.u01.n06` durağını aç (bu turda n = 9; ünite 3'te `g3.matematik.u03.n02`, `n04` ve `n08` de ilk oynayışta uygundur). Öncesindeki turları hatasız oyna (uygunluk için). 2. sınıfta `g2.matematik.u03.n03` ilk oynayışta da uygundur (n = 3); `g2.matematik.u03.n09` ilk oynayışta uygun değildir (n = 2), onun için durağı bir kez baştan sona oynayıp yeniden aç. Bilge turunda Bilge ortaya gelir, "Ben deneyeyim!" der, yanında tahta belirir ve cevabını yavaşça, yanlış verir; seçenekler o sırada kilitlidir. Anlatıcı "Sence Bilge doğru mu yaptı? Doğrusunu sen göster!" der.
2. **Doğru düzeltme:** Doğru seçeneğe dokun: Bilge "Hay aksi, karıştırdım! Sağ ol!" benzeri bir teşekkür söyler (günlük sayıya göre üç satır sırayla döner), doğru cevap ipucuyla gösterilir. Bilge turu yıldızın yanlış sayısına girmez.
3. **Yanlış düzeltme:** Bilge turunda yanlış seçeneğe dokun: "Birlikte bakalım." ve ilk ipucu gelir; yanlış sesi ve "tekrar dene" çalmaz. İkinci yanlışta çözüm gösterilir, tur yeniden sorulmaz. "Birlikte bakalım" sözcüklerinin çözüm satırında yeniden geçmesi çocuğa yadırgatıcı geliyor mu, not al (öğretmen gözden geçirmesi).
4. **Fen Bilimleri (şimdilik yok):** Mevcut içerikte Bilge turu seçilmiş bir Fen Bilimleri durağı yoktur. Madde hâli (katı, sıvı, gaz) sınıflaması olan tek durak `g3.fen.u04.n01`'in özeti seçim kuralına uymaz (`fnv1a % 3 == 2`), bu yüzden Fen Bilimleri'nde Bilge turu aranmaz. Sınıflama turunun Bilge davranışı yalnızca otomatik testlerle sınanır.
5. **Ayar kapalı:** Veli panelinde "Ses ve ekran" sekmesinde "Bilge'nin deneme turları"nı kapat (1. sınıf profilleri varken bu ayar görünmez; 2. ya da 3. sınıf profil ekleyince görünür). Aynı durağı yeniden aç: Bilge turu gelmez. Ayarı aç, tekrar gelir. Ayar cihaz geneli: farklı profile geçince de aynıdır.
6. **Günlük 2 sınırı:** Aynı gün içinde Bilge turu olan üç farklı durak oyna: ilk ikisinde Bilge turu gelir, üçüncüde gelmez.
7. **Hareketi azalt:** "Hareketi azalt" açıkken Bilge turu yine anlaşılır: Bilge'nin cevabı anında yerleşir, işaret ve tahta görünür, zıplama ve kaydırma animasyonu yoktur.
8. **Balon bir kez:** Haritaya girince (ya da patikada) Bilge bir düşünce balonuyla görünür; balonda ve Bilge'nin yanında yazı yoktur. Balon oturum başına en çok bir kez çıkar: haritadan patikaya geçince ya da geri dönünce ikinci bir balon açılmaz. Uygulamayı yeniden başlatınca yeniden çıkabilir.
9. **Balonun sessizliği:** Bilge konuşmaz, isteğini tekrarlamaz; balon ders sırasında, süre ön uyarısından sonra ve oturum sonunda görünmez. Balona (ya da Bilge'ye) dokununca yalnızca istek satırı seslendirilir; çocuk balonla bölgeye ya da Ağaç Evi'ne gitmez. Çocuk o bölgeye ya da Ağaç Evi'ne kendi dokunuşuyla gidince balon, teşekkür satırı çalmadan kaybolur. Patikada balon, kurulmuş bir yapı oyuncağını gösterir, gelecekteki yapıyı hiç göstermez; istenen yapı oyuncağına dokununca teşekkür satırı çalar, ardından Bilge çekilir.
10. **Teşekkür:** Patikada oyuncağa dokununca Bilge "Ne güzel oldu!" der ve çekilir. Haritada bölgeye gidince teşekkür satırı çalmaz.
