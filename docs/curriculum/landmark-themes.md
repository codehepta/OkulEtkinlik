# Ada yapıları: ünite ve tema eşlemesi (öğretmen gözden geçirmesi)

Bu tablo `content/landmarks.json` eşlemesinin öğretmen için okunur hâlidir (M2b, Görev 1). Her ünite ya da ünite bölümü bitince patikada kalıcı bir **yapı** kurulur ve Bilge yapının adını ve "ne işe yarar" cümlesini söyler (`vo.yapi.<anahtar>`). Spec: `docs/superpowers/specs/2026-12-05-motivasyon-ve-merak-design.md`, Katman 2.

**Durum:** Bütün seçimler ve cümleler **öneridir; öğretmen gözden geçirmesi bekliyor.** 1. sınıf Türkçe satırları M2a'da onaylandı ve değişmedi.

## Kurallar

- Yapı ünitenin **temasından** seçilir. Sınıflar arasında aynı temadaki üniteler aynı yapıyı paylaşır; sonraki sınıfta yapıya küçük bir ek parça gelir (S3).
- Aynı sınıf ve derste bir yapı bir kez kullanılır. Bir yapı yalnızca tek bir derste kullanılır.
- Atatürk temalı ünitelerin yapısı saygılıdır: bayrak direği, oyuncak gibi davranmaz.
- Tehlikeli yer ve nesne yoktur (kuyu, priz, ateş, bıçak, ilaç şişesi). Görsellerde yazı, harf ve rakam yoktur.
- Cümle tek, kısa, soru değil; övgü ya da baskı içermez. "Kelime" yerine "sözcük" kullanılır.

## S13: uzun ünitelerde ikinci yapı

8 ve daha fazla duraklı ünitelerde iki bölüm vardır. Sınır, içerikteki **konu sınırıdır** (spec, S13). Matematik'te sınır her zaman bir **çıktı kodu değişimindedir**: sınırın iki yanındaki düğümlerin ortak çıktı kodu yoktur. Konu sınırı aşağıdaki tabloda ünite ünite gerekçelendirilmiştir; aynı tablo `tests/unit/test_landmarks_content.gd` içinde sabittir.

| Ünite | Durak | Kod değişimleri (sonrası) | Seçilen | Bölümler | Konu gerekçesi |
|---|---|---|---|---|---|
| g1.matematik.u02 | 12 | n05, n06, n07, n08, n10, n11 | n06 sonrası | n01–n06 (MAT.1.1.1, MAT.1.1.2) · n07–n12 (MAT.1.1.3, MAT.1.1.4, MAT.1.1.5, MAT.1.1.6, MAT.1.1.7) | Sayıları tanıma ve grupları sayma biter; sıra, karşılaştırma, ritmik sayma, örüntü ve tahmin başlar. |
| g2.matematik.u01 | 8 | n03, n06, n07 | n03 sonrası | n01–n03 (MAT.2.3.1) · n04–n08 (MAT.2.3.2, MAT.2.3.3, MAT.2.3.4, MAT.2.3.5) | Cisimleri tanıma ve sınıflandırma biter; cisim ve şekillerle yapı ve model kurma başlar. |
| g2.matematik.u02 | 9 | n03, n04, n05, n07, n08 | n05 sonrası | n01–n05 (MAT.2.1.1, MAT.2.1.2, MAT.2.1.3) · n06–n09 (MAT.2.1.4, MAT.2.1.5, MAT.2.1.6) | Sayıların temsili, basamak ve sıralama biter; ritmik sayma, örüntü ve tahmin başlar. |
| g2.matematik.u03 | 9 | n02, n04, n05, n07, n08 | n05 sonrası | n01–n05 (MAT.2.2.1, MAT.2.2.2, MAT.2.2.3) · n06–n09 (MAT.2.2.4, MAT.2.2.5, MAT.2.2.6) | Toplama ve çıkarma biter; çarpma, bölme ve eşitlik başlar. |
| g2.matematik.u04 | 8 | n02, n04, n06, n07 | n04 sonrası | n01–n04 (MAT.2.1.7, MAT.2.1.8) · n05–n08 (MAT.2.1.9, MAT.2.1.10, MAT.2.1.11) | Kesir ve para biter; zaman ve ölçme "Saat kaç?" ile başlar. |
| g3.matematik.u01 | 10 | n01, n02, n04, n06, n07, n08, n09 | n04 sonrası | n01–n04 (MAT.3.1.1, MAT.3.1.2, MAT.3.1.3) · n05–n10 (MAT.3.1.4, MAT.3.1.5, MAT.3.1.6, MAT.3.1.7, MAT.3.1.8) | Sayıların temsili, basamak ve sıralama biter; ritmik sayma ve örüntüler başlar (2. sınıfla aynı sınır). |
| g3.matematik.u02 | 8 | n01, n02, n03, n04, n05, n06, n07 | n03 sonrası | n01–n03 (MAT.3.1.9, MAT.3.1.10, MAT.3.1.11) · n04–n08 (MAT.3.1.12, MAT.3.1.13, MAT.3.1.14, MAT.3.1.15, MAT.3.1.16) | Kesirler biter; zaman ve ölçme "Saat kaç?" ile başlar (2. sınıfla aynı sınır). |
| g3.matematik.u03 | 8 | n01, n02, n03, n04, n05, n06, n07 | n04 sonrası | n01–n04 (MAT.3.2.1, MAT.3.2.2, MAT.3.2.3, MAT.3.2.4) · n05–n08 (MAT.3.2.5, MAT.3.2.6, MAT.3.2.7, MAT.3.2.8) | İşlemleri tahmin ve çözümleme biter; yönerge, problem çözme-kurma ve eşitlik başlar. |

Not: `g2.matematik.u01` içinde n04–n05 ve n05–n06 arası ortak kod (MAT.2.3.2, MAT.2.3.3) taşır; bu yüzden orada sınır olamaz.

## Türkçe

| Ünite | Ünite adı | Bölüm sınırı | Yapı | Cümle | Gerekçe | Öğretmen notu |
|---|---|---|---|---|---|---|
| g1.turkce.u01 | Okumaya Hazırlık | tek bölüm (n01–n03) | Okul çanı (`okul_cani`) | Okul çanı! Çan çalınca sesini uzaktan duyarız. | M2a'da seçildi; değişmedi. | M2a'da onaylandı. |
| g1.turkce.u02 | Güzel Davranışlarımız | tek bölüm (n01–n07) | Çöp kutusu (`cop_kutusu`) | Çöp kutusu! Çöplerimizi yere değil, çöp kutusuna atarız. | M2a'da seçildi; değişmedi. | M2a'da onaylandı. |
| g1.turkce.u03 | Mustafa Kemal'den Atatürk'e | n01–n03 | Bayrak direği *(saygılı)* (`bayrak_diregi`) | Bayrak direği. Bayrağımız okul bahçesinde dalgalanır. | M2a'da seçildi; değişmedi. | M2a'da onaylandı. |
| g1.turkce.u03 | Mustafa Kemal'den Atatürk'e | n04–n09 | Posta kutusu (`posta_kutusu`) | Posta kutusu! Yazdığımız mektupları buraya atarız. | M2a'da seçildi; değişmedi. | M2a'da onaylandı. |
| g1.turkce.u04 | Çevremizdeki Yaşam | n01–n04 | Kuş evi (`kus_evi`) | Kuş evi! Kuşlar burada dinlenir, biz de onlara yem bırakırız. | M2a'da seçildi; değişmedi. | M2a'da onaylandı. |
| g1.turkce.u04 | Çevremizdeki Yaşam | n05–n11 | Fidan (`fidan`) | Fidan! Fidanı sularız, zamanla büyür. | M2a'da seçildi; değişmedi. | M2a'da onaylandı. |
| g1.turkce.u05 | Yol Arkadaşımız Kitaplar | n01–n06 | Kitaplık (`kitaplik`) | Kitaplık! Okuduğumuz kitabı yerine koyarız. | M2a'da seçildi; değişmedi. | M2a'da onaylandı. |
| g1.turkce.u05 | Yol Arkadaşımız Kitaplar | n07–n13 | Okuma bankı (`okuma_banki`) | Okuma bankı! Burada oturup kitap okuruz. | M2a'da seçildi; değişmedi. | M2a'da onaylandı. |
| g1.turkce.u06 | Yeteneklerimizi Keşfediyoruz | tek bölüm (n01–n05) | Sahne (`sahne`) | Sahne! Burada şarkı söyler, yeteneklerimizi gösteririz. | M2a'da seçildi; değişmedi. | M2a'da onaylandı. |
| g1.turkce.u07 | Minik Kâşifler | tek bölüm (n01–n06) | Rüzgârgülü (`ruzgargulu`) | Rüzgârgülü! Rüzgârın nereden estiğini gösterir. | M2a'da seçildi; değişmedi. | M2a'da onaylandı. |
| g1.turkce.u08 | Atalarımızın İzleri | tek bölüm (n01–n06) | Çeşme (`cesme`) | Çeşme! Suyu içeriz ama boşa akıtmayız. | M2a'da seçildi; değişmedi. | M2a'da onaylandı. |
| g1.turkce.u09 | Sorumluluklarımızın Farkındayız | tek bölüm (n01–n05) | Trafik ışığı (`trafik_isigi`) | Trafik ışığı! Yeşil ışıkta, sağa sola bakıp geçeriz. | M2a'da seçildi; değişmedi. | M2a'da onaylandı. |
| g2.turkce.u01 | Değerlerimizle Varız | tek bölüm (n01–n05) | Çöp kutusu (`cop_kutusu`) | Çöp kutusu! Çöplerimizi yere değil, çöp kutusuna atarız. | Değerler teması; 1. sınıf "Güzel Davranışlarımız" ile aynı yapı (temiz çevre, güzel davranış). | Gözden geçirilecek. |
| g2.turkce.u02 | Atatürk ve Çocuk | tek bölüm (n01–n05) | Bayrak direği *(saygılı)* (`bayrak_diregi`) | Bayrak direği. Bayrağımız okul bahçesinde dalgalanır. | Atatürk teması; 1. sınıf "Mustafa Kemal'den Atatürk'e" ilk bölümüyle aynı, saygılı ve hareketsiz. | Gözden geçirilecek. Saygılı yapı: oyuncak adımı yok. |
| g2.turkce.u03 | Doğada Neler Oluyor? | tek bölüm (n01–n05) | Kuş evi (`kus_evi`) | Kuş evi! Kuşlar burada dinlenir, biz de onlara yem bırakırız. | Doğa teması; 1. sınıf "Çevremizdeki Yaşam" ilk bölümüyle aynı. | Gözden geçirilecek. |
| g2.turkce.u04 | Okuma Serüvenimiz | tek bölüm (n01–n05) | Kitaplık (`kitaplik`) | Kitaplık! Okuduğumuz kitabı yerine koyarız. | Okuma ve bilgi teması; 1. sınıf "Yol Arkadaşımız Kitaplar" ilk bölümüyle aynı. | Gözden geçirilecek. |
| g2.turkce.u05 | Yeteneklerimizi Tanıyoruz | tek bölüm (n01–n05) | Sahne (`sahne`) | Sahne! Burada şarkı söyler, yeteneklerimizi gösteririz. | Yetenek teması; 1. sınıf "Yeteneklerimizi Keşfediyoruz" ile aynı. | Gözden geçirilecek. |
| g2.turkce.u06 | Mucit Çocuk | tek bölüm (n01–n05) | Rüzgârgülü (`ruzgargulu`) | Rüzgârgülü! Rüzgârın nereden estiğini gösterir. | Bilim ve buluş teması; 1. sınıf "Minik Kâşifler" ile aynı. | Gözden geçirilecek. |
| g2.turkce.u07 | Kültür Hazinemiz | tek bölüm (n01–n05) | Çeşme (`cesme`) | Çeşme! Suyu içeriz ama boşa akıtmayız. | Kültür teması; 1. sınıf "Atalarımızın İzleri" ile aynı. | Gözden geçirilecek. |
| g2.turkce.u08 | Haklarımızı Biliyoruz | tek bölüm (n01–n05) | Trafik ışığı (`trafik_isigi`) | Trafik ışığı! Yeşil ışıkta, sağa sola bakıp geçeriz. | Hak ve sorumluluk teması; 1. sınıf "Sorumluluklarımızın Farkındayız" ile aynı. | Gözden geçirilecek. |
| g3.turkce.u01 | Değerlerimizle Yaşıyoruz | tek bölüm (n01–n05) | Çöp kutusu (`cop_kutusu`) | Çöp kutusu! Çöplerimizi yere değil, çöp kutusuna atarız. | Değerler teması; 1. sınıf "Güzel Davranışlarımız" ile aynı yapı (temiz çevre, güzel davranış). | Gözden geçirilecek. |
| g3.turkce.u02 | Atatürk ve Kahramanlarımız | tek bölüm (n01–n05) | Bayrak direği *(saygılı)* (`bayrak_diregi`) | Bayrak direği. Bayrağımız okul bahçesinde dalgalanır. | Atatürk teması; 1. sınıf "Mustafa Kemal'den Atatürk'e" ilk bölümüyle aynı, saygılı ve hareketsiz. | Gözden geçirilecek. Saygılı yapı: oyuncak adımı yok. |
| g3.turkce.u03 | Doğayı Tanıyoruz | tek bölüm (n01–n05) | Kuş evi (`kus_evi`) | Kuş evi! Kuşlar burada dinlenir, biz de onlara yem bırakırız. | Doğa teması; 1. sınıf "Çevremizdeki Yaşam" ilk bölümüyle aynı. | Gözden geçirilecek. |
| g3.turkce.u04 | Bilgi Hazinemiz | tek bölüm (n01–n05) | Kitaplık (`kitaplik`) | Kitaplık! Okuduğumuz kitabı yerine koyarız. | Okuma ve bilgi teması; 1. sınıf "Yol Arkadaşımız Kitaplar" ilk bölümüyle aynı. | Gözden geçirilecek. 3. sınıf "Bilgi Hazinemiz" bilgi kaynaklarına da yöneliyor; kitaplık bu yüzden de uygun görüldü. |
| g3.turkce.u05 | Yeteneklerimizi Kullanıyoruz | tek bölüm (n01–n05) | Sahne (`sahne`) | Sahne! Burada şarkı söyler, yeteneklerimizi gösteririz. | Yetenek teması; 1. sınıf "Yeteneklerimizi Keşfediyoruz" ile aynı. | Gözden geçirilecek. |
| g3.turkce.u06 | Bilim Yolculuğu | tek bölüm (n01–n05) | Rüzgârgülü (`ruzgargulu`) | Rüzgârgülü! Rüzgârın nereden estiğini gösterir. | Bilim ve buluş teması; 1. sınıf "Minik Kâşifler" ile aynı. | Gözden geçirilecek. |
| g3.turkce.u07 | Millî Kültürümüz | tek bölüm (n01–n05) | Çeşme (`cesme`) | Çeşme! Suyu içeriz ama boşa akıtmayız. | Kültür teması; 1. sınıf "Atalarımızın İzleri" ile aynı. | Gözden geçirilecek. |
| g3.turkce.u08 | Hak ve Sorumluluklarımız | tek bölüm (n01–n05) | Trafik ışığı (`trafik_isigi`) | Trafik ışığı! Yeşil ışıkta, sağa sola bakıp geçeriz. | Hak ve sorumluluk teması; 1. sınıf "Sorumluluklarımızın Farkındayız" ile aynı. | Gözden geçirilecek. |

## Matematik

| Ünite | Ünite adı | Bölüm sınırı | Yapı | Cümle | Gerekçe | Öğretmen notu |
|---|---|---|---|---|---|---|
| g1.matematik.u01 | Yer, Yön ve Eş Nesneler | tek bölüm (n01–n04) | Labirent (`labirent`) | Labirent! Doğru yöne dönerek çıkışa ulaşırız. | Hedefe ulaşmak için yön ve mesafe yönergeleri (MAT.1.3.1). | Gözden geçirilecek. Yön tabelası, patikadaki bölüm tabelasıyla karışacağı için seçilmedi. |
| g1.matematik.u02 | Sayılar ve Nicelikler | n01–n06 | Abaküs (`abakus`) | Abaküs! Boncukları kaydırarak sayıları gösteririz. | n01–n06: 20'ye kadar sayıların temsili, grubu parçalara ayırma (MAT.1.1.1, MAT.1.1.2). | Gözden geçirilecek. |
| g1.matematik.u02 | Sayılar ve Nicelikler | n07–n12 | Renkli çit (`renkli_cit`) | Renkli çit! Renkler hep aynı sırayla tekrar eder, buna örüntü denir. | n07–n12: sıra sayısı, karşılaştırma, ritmik sayma, örüntü, tahmin (MAT.1.1.3–MAT.1.1.7); ortak öge sıra ve örüntü. | Gözden geçirilecek. |
| g1.matematik.u03 | Ölçelim | tek bölüm (n01–n02) | Boy cetveli (`boy_cetveli`) | Boy cetveli! Yanına durup ne kadar uzun olduğumuzu ölçeriz. | Uzunluğu standart olmayan araçlarla ölçme ve tahmin (MAT.1.1.8). | Gözden geçirilecek. İkinci durak tartmadır; terazi 2. ve 3. sınıfın eşitlik bölümüne ayrıldı. İstenirse burada da terazi kullanılabilir, ama o zaman bir anahtar iki temaya bağlanır. |
| g1.matematik.u04 | Toplama ve Çıkarma | tek bölüm (n01–n05) | Pazar tezgâhı (`pazar_tezgahi`) | Pazar tezgâhı! Sepete meyve ekleyince meyveler çoğalır, çıkarınca azalır. | Günlük yaşamdaki toplama ve çıkarma (MAT.1.2.1): ekleyince çoğalır, çıkarınca azalır. | Gözden geçirilecek. Ünitede "Terazi dengede" durağı da var; terazi eşitlik bölümlerine ayrıldı. |
| g1.matematik.u05 | Paralarımız | tek bölüm (n01–n03) | Kumbara (`kumbara`) | Kumbara! Paramızı içinde biriktirip saklarız. | Paraların temsil ettiği büyüklükler (MAT.1.1.9); duraktaki "Kumbarada ne var?" ile aynı nesne, spec örneği. | Gözden geçirilecek. |
| g1.matematik.u06 | Şekiller | tek bölüm (n01–n04) | Mozaik duvar (`mozaik_duvar`) | Mozaik duvar! Kare, üçgen ve daire parçalarıyla süslenir. | Yapılardaki şekiller, şekilleri sınıflandırma (MAT.1.3.4, MAT.1.3.5). | Gözden geçirilecek. |
| g1.matematik.u07 | Verileri Düzenleyelim | tek bölüm (n01–n02) | Grafik panosu (`grafik_panosu`) | Grafik panosu! Meyvelere bakınca hangisinin daha çok olduğunu görürüz. | Kategorik veriyle çalışma ve veriye dayalı karar (MAT.1.4.1): grafikte hangisi çok. | Gözden geçirilecek. Pano yazısız: yalnızca satır satır dizilmiş meyve resimleri. |
| g2.matematik.u01 | Nesnelerin Geometrisi (1) | n01–n03 | Oyuncak kale (`oyuncak_kale`) | Oyuncak kale! Küp, silindir ve koni parçalarından kurulur. | n01–n03: nesneleri geometrik cisim olarak sınıflandırma (MAT.2.3.1); kale küp, silindir ve koniden yapılır. | Gözden geçirilecek. |
| g2.matematik.u01 | Nesnelerin Geometrisi (1) | n04–n08 | Mozaik duvar (`mozaik_duvar`) | Mozaik duvar! Kare, üçgen ve daire parçalarıyla süslenir. | n04–n08: cisim modelleriyle yapı, şekillerle model, dönüşüm, sıvı tahmini (MAT.2.3.2–MAT.2.3.5); 1. sınıf şekiller yapısıyla aynı. | Gözden geçirilecek. |
| g2.matematik.u02 | Sayılar ve Nicelikler (1) | n01–n05 | Abaküs (`abakus`) | Abaküs! Boncukları kaydırarak sayıları gösteririz. | n01–n05: 100'e kadar sayıların temsili, onluk-birlik, sıralama (MAT.2.1.1–MAT.2.1.3). | Gözden geçirilecek. |
| g2.matematik.u02 | Sayılar ve Nicelikler (1) | n06–n09 | Renkli çit (`renkli_cit`) | Renkli çit! Renkler hep aynı sırayla tekrar eder, buna örüntü denir. | n06–n09: ritmik sayma, örüntünün kuralı, tahmin (MAT.2.1.4–MAT.2.1.6). | Gözden geçirilecek. |
| g2.matematik.u03 | İşlemlerden Cebirsel Düşünmeye | n01–n05 | Pazar tezgâhı (`pazar_tezgahi`) | Pazar tezgâhı! Sepete meyve ekleyince meyveler çoğalır, çıkarınca azalır. | n01–n05: toplama-çıkarma problemleri, zihinden işlem, işlemler arası ilişki (MAT.2.2.1–MAT.2.2.3). | Gözden geçirilecek. |
| g2.matematik.u03 | İşlemlerden Cebirsel Düşünmeye | n06–n09 | Terazi (`terazi`) | Terazi! İki kefesi eşit ağırlıkta olunca dengede durur. | n06–n09: çarpma-bölme ve eşitliğin anlamı (MAT.2.2.4–MAT.2.2.6); terazi eşitliğin modelidir. | Gözden geçirilecek. |
| g2.matematik.u04 | Sayılar ve Nicelikler (2) | n01–n04 | Bahçe şemsiyesi (`bahce_semsiyesi`) | Bahçe şemsiyesi! Dört eş dilimi var, her dilim bir çeyrektir. | n01–n04: bütün, yarım, çeyrek (MAT.2.1.7) ve paralar (MAT.2.1.8); şemsiyenin dört eş dilimi. | Gözden geçirilecek. Para durakları kumbarayla da eşlenebilirdi; bölüm kesirle başladığı için kesir yapısı seçildi. |
| g2.matematik.u04 | Sayılar ve Nicelikler (2) | n05–n08 | Saat kulesi (`saat_kulesi`) | Saat kulesi! Uzaktan bakınca saatin kaç olduğunu görürüz. | n05–n08: zaman ölçü birimleri (MAT.2.1.9), standart uzunluk ve kütle (MAT.2.1.10, MAT.2.1.11). | Gözden geçirilecek. Saat yüzü rakamsız, yalnızca çentikli. |
| g2.matematik.u05 | Nesnelerin Geometrisi (2) | tek bölüm (n01–n04) | Labirent (`labirent`) | Labirent! Doğru yöne dönerek çıkışa ulaşırız. | Hedefe ulaşma stratejileri, en kısa yol (MAT.2.3.6); 1. sınıf yön yapısıyla aynı. | Gözden geçirilecek. Tek simetri durağı (MAT.2.3.7) yapıda görünmüyor. |
| g2.matematik.u06 | Veriye Dayalı Araştırma | tek bölüm (n01–n04) | Grafik panosu (`grafik_panosu`) | Grafik panosu! Meyvelere bakınca hangisinin daha çok olduğunu görürüz. | En çok iki veri grubu ile çalışma ve karar (MAT.2.4.1). | Gözden geçirilecek. |
| g3.matematik.u01 | Bine Kadar Sayılar | n01–n04 | Abaküs (`abakus`) | Abaküs! Boncukları kaydırarak sayıları gösteririz. | n01–n04: 1000'e kadar sayılar, basamak, sıralama ve yuvarlama (MAT.3.1.1–MAT.3.1.3). | Gözden geçirilecek. |
| g3.matematik.u01 | Bine Kadar Sayılar | n05–n10 | Renkli çit (`renkli_cit`) | Renkli çit! Renkler hep aynı sırayla tekrar eder, buna örüntü denir. | n05–n10: ritmik sayma, örüntü kuralı, tek-çift, şekil örüntüleri, tahmin (MAT.3.1.4–MAT.3.1.8); 1. ve 2. sınıftaki örüntü bölümüyle aynı. | Gözden geçirilecek. |
| g3.matematik.u02 | Kesirler, Zaman ve Ölçüler | n01–n03 | Bahçe şemsiyesi (`bahce_semsiyesi`) | Bahçe şemsiyesi! Dört eş dilimi var, her dilim bir çeyrektir. | n01–n03: bütün-yarım-çeyrek, birim kesir, pay-payda (MAT.3.1.9–MAT.3.1.11); şemsiyenin dört eş dilimi. | Gözden geçirilecek. |
| g3.matematik.u02 | Kesirler, Zaman ve Ölçüler | n04–n08 | Saat kulesi (`saat_kulesi`) | Saat kulesi! Uzaktan bakınca saatin kaç olduğunu görürüz. | n04–n08: saat okuma, zaman birimleri, süre, uzunluk-kütle, para (MAT.3.1.12–MAT.3.1.16); 2. sınıfta olduğu gibi "Saat kaç?" saat kulesi bölümünü açar. | Gözden geçirilecek. |
| g3.matematik.u03 | Dört İşlem | n01–n04 | Pazar tezgâhı (`pazar_tezgahi`) | Pazar tezgâhı! Sepete meyve ekleyince meyveler çoğalır, çıkarınca azalır. | n01–n04: dört işlemi tahminle ve çözümleyerek yapma (MAT.3.2.1–MAT.3.2.4). | Gözden geçirilecek. Pazar tezgâhı cümlesi toplama-çıkarmayı anlatır; bölümde çarpma-bölme durakları da var. |
| g3.matematik.u03 | Dört İşlem | n05–n08 | Terazi (`terazi`) | Terazi! İki kefesi eşit ağırlıkta olunca dengede durur. | n05–n08: yönerge, problem çözme ve kurma, eşitlik (MAT.3.2.5–MAT.3.2.8). | Gözden geçirilecek. |
| g3.matematik.u04 | Şekiller, Cisimler ve Ölçme | tek bölüm (n01–n05) | Oyuncak kale (`oyuncak_kale`) | Oyuncak kale! Küp, silindir ve koni parçalarından kurulur. | Cisimlerin köşe, yüz ve ayrıtları, şekiller, çevre, sıvı ölçme (MAT.3.3.1–MAT.3.3.5); 2. sınıf cisim yapısıyla aynı. | Gözden geçirilecek. |
| g3.matematik.u05 | Simetri | tek bölüm (n01–n03) | Kelebek heykeli (`kelebek_heykeli`) | Kelebek heykeli! Ortadan katlayınca iki kanadı üst üste gelir, buna simetri denir. | Simetri doğrusu, simetrik şekli tamamlama (MAT.3.3.6–MAT.3.3.8): kelebeğin iki kanadı. | Gözden geçirilecek. Uçurtma da düşünüldü; Ağaç Evi'nde süs olarak var (decor.ucurtma). |
| g3.matematik.u06 | Veri ve Grafik | tek bölüm (n01–n02) | Grafik panosu (`grafik_panosu`) | Grafik panosu! Meyvelere bakınca hangisinin daha çok olduğunu görürüz. | Tek veri grubu ile çalışma ve karar (MAT.3.4.1). | Gözden geçirilecek. |

## Hayat Bilgisi

| Ünite | Ünite adı | Bölüm sınırı | Yapı | Cümle | Gerekçe | Öğretmen notu |
|---|---|---|---|---|---|---|
| g1.hayat_bilgisi.u01 | Ben ve Okulum | tek bölüm (n01) | Tahterevalli (`tahterevalli`) | Tahterevalli! Arkadaşımızla sırayla iner, sırayla çıkarız. | Sırayla binilir: okul ve oyun kurallarına uyma (HB.1.1.3), arkadaşlık ilişkileri (HB.2.1.3), okulda hak ve sorumluluk (HB.3.1.2). | Gözden geçirilecek. Okul panosu da düşünüldü (Matematik'teki grafik panosuyla karışmasın diye seçilmedi). Fen Bilimleri'ndeki salıncakla aynı oyun parkı ailesinden. |
| g1.hayat_bilgisi.u02 | Sağlığım ve Güvenliğim | tek bölüm (n01–n04) | İlk yardım çantası (`ilk_yardim_cantasi`) | İlk yardım çantası! Biri yaralanınca büyüklerimiz bunu kullanır. | Acil durumda yapılacaklar (HB.1.2.4), yetkililerle iletişim (HB.2.2.4), güvenliği tehdit eden durumlar (HB.3.2.2); çantayı büyükler kullanır. | Gözden geçirilecek. Görselde kırmızı haç ya da hilal amblemi yok: beyaz artı işaretli yeşil çanta, kapalı. İlaç şişesi görünmez. |
| g1.hayat_bilgisi.u03 | Ailem ve Toplum | tek bölüm (n01–n03) | Piknik masası (`piknik_masasi`) | Piknik masası! Ailecek sofrayı birlikte kurar, birlikte toplarız. | Aile bir arada (HB.1.3.1), aile içi görevler (HB.1.3.3), nezaket ve görgü (HB.1.3.2, HB.2.3.2). | Gözden geçirilecek. |
| g1.hayat_bilgisi.u04 | Yaşadığım Yer ve Ülkem | tek bölüm (n01–n03) | Taş köprü (`tas_kopru`) | Taş köprü! Eski köprüler geçmişten kalır, onları birlikte koruruz. | Yakın çevredeki tarihî mekânları koruma (HB.3.4.1); köprü yerleri birleştirir, birlik ve beraberlik (HB.3.4.4). | Gözden geçirilecek. Ünitede Atatürk ve bayrak durakları da var. Yapı saygılı işaretlenmedi, oyuncağı sakin (ziyaretçi, su sesi). Öğretmen isterse saygılı yapılabilir. |
| g1.hayat_bilgisi.u05 | Doğa ve Çevre | tek bölüm (n01–n04) | Geri dönüşüm kutuları (`geri_donusum_kutulari`) | Geri dönüşüm kutuları! Kâğıdı, camı ve plastiği ayrı kutulara atarız. | Geri dönüştürülebilen atıkları ayırma (HB.1.5.4), doğal kaynakları tasarruflu kullanma (HB.2.5.4), çevresel sürdürülebilirlik (HB.3.5.4). | Gözden geçirilecek. Türkçe'deki çöp kutusundan ayrı: üç renkli kutu, yazısız. |
| g2.hayat_bilgisi.u01 | Ben ve Okulum | tek bölüm (n01–n03) | Tahterevalli (`tahterevalli`) | Tahterevalli! Arkadaşımızla sırayla iner, sırayla çıkarız. | Sırayla binilir: okul ve oyun kurallarına uyma (HB.1.1.3), arkadaşlık ilişkileri (HB.2.1.3), okulda hak ve sorumluluk (HB.3.1.2). | Gözden geçirilecek. Okul panosu da düşünüldü (Matematik'teki grafik panosuyla karışmasın diye seçilmedi). Fen Bilimleri'ndeki salıncakla aynı oyun parkı ailesinden. |
| g2.hayat_bilgisi.u02 | Sağlığım ve Güvenliğim | tek bölüm (n01–n04) | İlk yardım çantası (`ilk_yardim_cantasi`) | İlk yardım çantası! Biri yaralanınca büyüklerimiz bunu kullanır. | Acil durumda yapılacaklar (HB.1.2.4), yetkililerle iletişim (HB.2.2.4), güvenliği tehdit eden durumlar (HB.3.2.2); çantayı büyükler kullanır. | Gözden geçirilecek. Görselde kırmızı haç ya da hilal amblemi yok: beyaz artı işaretli yeşil çanta, kapalı. İlaç şişesi görünmez. |
| g2.hayat_bilgisi.u03 | Ailem ve Toplum | tek bölüm (n01–n03) | Piknik masası (`piknik_masasi`) | Piknik masası! Ailecek sofrayı birlikte kurar, birlikte toplarız. | Aile bir arada (HB.1.3.1), aile içi görevler (HB.1.3.3), nezaket ve görgü (HB.1.3.2, HB.2.3.2). | Gözden geçirilecek. |
| g2.hayat_bilgisi.u04 | Yaşadığım Yer ve Ülkem | tek bölüm (n01–n04) | Taş köprü (`tas_kopru`) | Taş köprü! Eski köprüler geçmişten kalır, onları birlikte koruruz. | Yakın çevredeki tarihî mekânları koruma (HB.3.4.1); köprü yerleri birleştirir, birlik ve beraberlik (HB.3.4.4). | Gözden geçirilecek. Ünitede Atatürk ve bayrak durakları da var. Yapı saygılı işaretlenmedi, oyuncağı sakin (ziyaretçi, su sesi). Öğretmen isterse saygılı yapılabilir. |
| g2.hayat_bilgisi.u05 | Doğa ve Çevre | tek bölüm (n01–n04) | Geri dönüşüm kutuları (`geri_donusum_kutulari`) | Geri dönüşüm kutuları! Kâğıdı, camı ve plastiği ayrı kutulara atarız. | Geri dönüştürülebilen atıkları ayırma (HB.1.5.4), doğal kaynakları tasarruflu kullanma (HB.2.5.4), çevresel sürdürülebilirlik (HB.3.5.4). | Gözden geçirilecek. Türkçe'deki çöp kutusundan ayrı: üç renkli kutu, yazısız. |
| g2.hayat_bilgisi.u06 | Bilim, Teknoloji ve Sanat | tek bölüm (n01–n03) | Güneş paneli (`gunes_paneli`) | Güneş paneli! Güneş ışığından elektrik üretir. | Teknolojik gelişmelerin günlük yaşama etkisi (HB.2.6.2, HB.3.6.2): güneşten elektrik. | Gözden geçirilecek. Ünitenin sanat durağı yapıda görünmüyor. Resim sehpası Ağaç Evi'nde zaten süs (decor.resim_sehpasi), tekrar olmasın diye seçilmedi. |
| g3.hayat_bilgisi.u01 | Ben ve Okulum | tek bölüm (n01) | Tahterevalli (`tahterevalli`) | Tahterevalli! Arkadaşımızla sırayla iner, sırayla çıkarız. | Sırayla binilir: okul ve oyun kurallarına uyma (HB.1.1.3), arkadaşlık ilişkileri (HB.2.1.3), okulda hak ve sorumluluk (HB.3.1.2). | Gözden geçirilecek. Okul panosu da düşünüldü (Matematik'teki grafik panosuyla karışmasın diye seçilmedi). Fen Bilimleri'ndeki salıncakla aynı oyun parkı ailesinden. |
| g3.hayat_bilgisi.u02 | Sağlığım ve Güvenliğim | tek bölüm (n01–n03) | İlk yardım çantası (`ilk_yardim_cantasi`) | İlk yardım çantası! Biri yaralanınca büyüklerimiz bunu kullanır. | Acil durumda yapılacaklar (HB.1.2.4), yetkililerle iletişim (HB.2.2.4), güvenliği tehdit eden durumlar (HB.3.2.2); çantayı büyükler kullanır. | Gözden geçirilecek. Görselde kırmızı haç ya da hilal amblemi yok: beyaz artı işaretli yeşil çanta, kapalı. İlaç şişesi görünmez. |
| g3.hayat_bilgisi.u03 | Ailem ve Toplum | tek bölüm (n01–n02) | Piknik masası (`piknik_masasi`) | Piknik masası! Ailecek sofrayı birlikte kurar, birlikte toplarız. | Aile bir arada (HB.1.3.1), aile içi görevler (HB.1.3.3), nezaket ve görgü (HB.1.3.2, HB.2.3.2). | Gözden geçirilecek. |
| g3.hayat_bilgisi.u04 | Yaşadığım Yer ve Ülkem | tek bölüm (n01–n04) | Taş köprü (`tas_kopru`) | Taş köprü! Eski köprüler geçmişten kalır, onları birlikte koruruz. | Yakın çevredeki tarihî mekânları koruma (HB.3.4.1); köprü yerleri birleştirir, birlik ve beraberlik (HB.3.4.4). | Gözden geçirilecek. Ünitede Atatürk ve bayrak durakları da var. Yapı saygılı işaretlenmedi, oyuncağı sakin (ziyaretçi, su sesi). Öğretmen isterse saygılı yapılabilir. |
| g3.hayat_bilgisi.u05 | Doğa ve Çevre | tek bölüm (n01–n04) | Geri dönüşüm kutuları (`geri_donusum_kutulari`) | Geri dönüşüm kutuları! Kâğıdı, camı ve plastiği ayrı kutulara atarız. | Geri dönüştürülebilen atıkları ayırma (HB.1.5.4), doğal kaynakları tasarruflu kullanma (HB.2.5.4), çevresel sürdürülebilirlik (HB.3.5.4). | Gözden geçirilecek. Türkçe'deki çöp kutusundan ayrı: üç renkli kutu, yazısız. |
| g3.hayat_bilgisi.u06 | Bilim, Teknoloji ve Sanat | tek bölüm (n01–n03) | Güneş paneli (`gunes_paneli`) | Güneş paneli! Güneş ışığından elektrik üretir. | Teknolojik gelişmelerin günlük yaşama etkisi (HB.2.6.2, HB.3.6.2): güneşten elektrik. | Gözden geçirilecek. Ünitenin sanat durağı yapıda görünmüyor. Resim sehpası Ağaç Evi'nde zaten süs (decor.resim_sehpasi), tekrar olmasın diye seçilmedi. |

## Fen Bilimleri

| Ünite | Ünite adı | Bölüm sınırı | Yapı | Cümle | Gerekçe | Öğretmen notu |
|---|---|---|---|---|---|---|
| g3.fen.u01 | Bilimsel Keşif Yolculuğu | tek bölüm (n01–n02) | Büyüteç (`buyutec`) | Büyüteç! Küçük şeyleri büyük gösterir, onları dikkatle inceleriz. | Bilimsel bilgiye ulaşma: gözlem ve bilgi toplama (FB.3.1.1); bilim insanlarının merakı (FB.3.1.2). | Gözden geçirilecek. Güneş ışığını odaklama gösterilmez; oyuncak yalnızca parıltı ve ziyaretçi. |
| g3.fen.u02 | Canlılar Dünyasına Yolculuk | tek bölüm (n01–n03) | Kümes (`kumes`) | Kümes! Yumurtadan civciv çıkar, civciv büyüyüp tavuk olur. | Canlıların yaşam döngüsü (FB.3.2.3): yumurta, civciv, tavuk. | Gözden geçirilecek. Sınıflandırma durağı (FB.3.2.1) için mikroskop da düşünüldü. |
| g3.fen.u03 | Yer Bilimciler İş Başında | tek bölüm (n01–n02) | Fosilli kaya (`fosilli_kaya`) | Fosilli kaya! Bu kayada, çok eskiden yaşamış bir canlının izi var. | Kayaçlar (FB.3.3.1) ve fosil oluşumu (FB.3.3.2). | Gözden geçirilecek. |
| g3.fen.u04 | Maddeyi Tanıyalım, Karıştırıp Ayıralım | tek bölüm (n01–n03) | Elek (`elek`) | Elek! İnce kum deliklerden geçer, taşlar elekte kalır. | Karışımları ayırma yöntemi olarak eleme (FB.3.4.2). | Gözden geçirilecek. |
| g3.fen.u05 | Hareketi Keşfediyorum | tek bölüm (n01–n02) | Salıncak (`salincak`) | Salıncak! İttiğimizde ileri geri sallanır. | Sallanma hareketi (FB.3.5.1; durakta "sallanma" grubu) ve itme kuvvetinin etkisi (FB.3.5.2). | Gözden geçirilecek. |
| g3.fen.u06 | Yaşamımızı Kolaylaştıran Elektrik | tek bölüm (n01–n03) | Pil ve ampul (`pil_ampul`) | Pil ve ampul! Pilin elektriğiyle ampul yanar, işimiz bitince kapatırız. | Elektrikli araç gereç (FB.3.6.1) ve elektriği tasarruflu kullanma (FB.3.6.3). | Gözden geçirilecek. Spec gereği priz gösterilmez; yalnızca pil ve ampul. |
| g3.fen.u07 | Toprağı Tanıyorum, Tarımı Keşfediyorum | tek bölüm (n01–n02) | Sebze bahçesi (`sebze_bahcesi`) | Sebze bahçesi! Bitkiler toprakta, su ve güneş ışığıyla büyür. | Bitkinin yetişmesi için toprak, su ve ışık (FB.3.7.2); toprak (FB.3.7.1). | Gözden geçirilecek. |
| g3.fen.u08 | Canlıların Yaşam Alanlarına Yolculuk | tek bölüm (n01–n03) | Böcek oteli (`bocek_oteli`) | Böcek oteli! Küçük böcekler burada barınır, yaşam alanlarını koruruz. | Canlıların yaşam alanları (FB.3.8.1) ve korunması (FB.3.8.3). | Gözden geçirilecek. Böcek oteli okullarda yapılan bir etkinlik; kuş evine benzer ama farklı ders. |

## Yapı listesi ve oyuncak adımları

Oyuncak adımları `ToySteps` sözlüğündendir. Ses anahtarları `sfx.toy_*`; bu görevde eklenen yeni ses anahtarları: `sfx.toy_coin` (kumbara), `sfx.toy_sand` (elek). Diğerleri mevcut seslerdir.

| Anahtar | Ad | Ders | Kullanıldığı bölümler | Oyuncak |
|---|---|---|---|---|
| `okul_cani` | Okul çanı | Türkçe | g1.turkce.u01 | swing, sound:sfx.toy_bell, visitor |
| `cop_kutusu` | Çöp kutusu | Türkçe | g1.turkce.u02, g2.turkce.u01, g3.turkce.u01 | wobble, visitor |
| `bayrak_diregi` | Bayrak direği | Türkçe | g1.turkce.u03#1, g2.turkce.u02, g3.turkce.u02 | — (saygılı) |
| `posta_kutusu` | Posta kutusu | Türkçe | g1.turkce.u03#2 | glow, visitor, dim |
| `kus_evi` | Kuş evi | Türkçe | g1.turkce.u04#1, g2.turkce.u03, g3.turkce.u03 | visitor, sound:sfx.toy_bird, sparkle |
| `fidan` | Fidan | Türkçe | g1.turkce.u04#2 | sparkle, wobble |
| `kitaplik` | Kitaplık | Türkçe | g1.turkce.u05#1, g2.turkce.u04, g3.turkce.u04 | glow, dim |
| `okuma_banki` | Okuma bankı | Türkçe | g1.turkce.u05#2 | visitor, sparkle |
| `sahne` | Sahne | Türkçe | g1.turkce.u06, g2.turkce.u05, g3.turkce.u05 | glow, sound:sfx.toy_drum, dim |
| `ruzgargulu` | Rüzgârgülü | Türkçe | g1.turkce.u07, g2.turkce.u06, g3.turkce.u06 | spin, spin |
| `cesme` | Çeşme | Türkçe | g1.turkce.u08, g2.turkce.u07, g3.turkce.u07 | sparkle, sound:sfx.toy_water, visitor |
| `trafik_isigi` | Trafik ışığı | Türkçe | g1.turkce.u09, g2.turkce.u08, g3.turkce.u08 | glow, dim, visitor |
| `tahterevalli` | Tahterevalli | Hayat Bilgisi | g1.hayat_bilgisi.u01, g2.hayat_bilgisi.u01, g3.hayat_bilgisi.u01 | swing, visitor |
| `ilk_yardim_cantasi` | İlk yardım çantası | Hayat Bilgisi | g1.hayat_bilgisi.u02, g2.hayat_bilgisi.u02, g3.hayat_bilgisi.u02 | sparkle, visitor |
| `piknik_masasi` | Piknik masası | Hayat Bilgisi | g1.hayat_bilgisi.u03, g2.hayat_bilgisi.u03, g3.hayat_bilgisi.u03 | visitor, sound:sfx.toy_bird, sparkle |
| `tas_kopru` | Taş köprü | Hayat Bilgisi | g1.hayat_bilgisi.u04, g2.hayat_bilgisi.u04, g3.hayat_bilgisi.u04 | visitor, sound:sfx.toy_water |
| `geri_donusum_kutulari` | Geri dönüşüm kutuları | Hayat Bilgisi | g1.hayat_bilgisi.u05, g2.hayat_bilgisi.u05, g3.hayat_bilgisi.u05 | wobble, visitor |
| `gunes_paneli` | Güneş paneli | Hayat Bilgisi | g2.hayat_bilgisi.u06, g3.hayat_bilgisi.u06 | glow, visitor, dim |
| `labirent` | Labirent | Matematik | g1.matematik.u01, g2.matematik.u05 | visitor, sparkle |
| `abakus` | Abaküs | Matematik | g1.matematik.u02#1, g2.matematik.u02#1, g3.matematik.u01#1 | sound:sfx.toy_wood, sparkle |
| `renkli_cit` | Renkli çit | Matematik | g1.matematik.u02#2, g2.matematik.u02#2, g3.matematik.u01#2 | sparkle, visitor |
| `boy_cetveli` | Boy cetveli | Matematik | g1.matematik.u03 | visitor, sparkle |
| `pazar_tezgahi` | Pazar tezgâhı | Matematik | g1.matematik.u04, g2.matematik.u03#1, g3.matematik.u03#1 | wobble, visitor |
| `kumbara` | Kumbara | Matematik | g1.matematik.u05 | wobble, sound:sfx.toy_coin |
| `mozaik_duvar` | Mozaik duvar | Matematik | g1.matematik.u06, g2.matematik.u01#2 | sparkle, visitor |
| `grafik_panosu` | Grafik panosu | Matematik | g1.matematik.u07, g2.matematik.u06, g3.matematik.u06 | glow, visitor, dim |
| `oyuncak_kale` | Oyuncak kale | Matematik | g2.matematik.u01#1, g3.matematik.u04 | glow, visitor, dim |
| `terazi` | Terazi | Matematik | g2.matematik.u03#2, g3.matematik.u03#2 | wobble, visitor |
| `bahce_semsiyesi` | Bahçe şemsiyesi | Matematik | g2.matematik.u04#1, g3.matematik.u02#1 | wobble, sparkle, visitor |
| `saat_kulesi` | Saat kulesi | Matematik | g2.matematik.u04#2, g3.matematik.u02#2 | sound:sfx.toy_bell, sparkle |
| `kelebek_heykeli` | Kelebek heykeli | Matematik | g3.matematik.u05 | wobble, visitor |
| `buyutec` | Büyüteç | Fen Bilimleri | g3.fen.u01 | sparkle, visitor |
| `kumes` | Kümes | Fen Bilimleri | g3.fen.u02 | visitor, sound:sfx.toy_bird, wobble |
| `fosilli_kaya` | Fosilli kaya | Fen Bilimleri | g3.fen.u03 | sparkle, visitor |
| `elek` | Elek | Fen Bilimleri | g3.fen.u04 | wobble, sound:sfx.toy_sand |
| `salincak` | Salıncak | Fen Bilimleri | g3.fen.u05 | swing, sound:sfx.toy_whoosh, visitor |
| `pil_ampul` | Pil ve ampul | Fen Bilimleri | g3.fen.u06 | glow, visitor, dim |
| `sebze_bahcesi` | Sebze bahçesi | Fen Bilimleri | g3.fen.u07 | sound:sfx.toy_water, sparkle, visitor |
| `bocek_oteli` | Böcek oteli | Fen Bilimleri | g3.fen.u08 | visitor, sparkle |
