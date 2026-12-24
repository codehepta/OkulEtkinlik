# Gözlem protokolü: çocuk oyunda sıkılıyor mu?

Bilgi Adası analitik toplamaz. Motivasyon çalışmasının başarısı (spec: `docs/superpowers/specs/2026-12-05-motivasyon-ve-merak-design.md` §5) küçük, kayıtsız gözlemlerle ölçülür. Bu doküman gözlemi yapan yetişkin içindir.

**Ölçüt:** Oturum süresi değil. Çocuk oynarken sıkılıyor mu, neye merak duyuyor, bırakması gerektiğinde kolayca bırakabiliyor mu?

## Ne zaman
1. **Taban gözlemi:** Motivasyon değişikliklerinden önce, uygulamanın mevcut sürümüyle.
2. **Her aşamadan sonra bir gözlem:**
   - M1: dersin içi;
   - M2a: ada yapıları pilotu;
   - M3: Bilge'nin deneme turu.
3. **Bulmaca Koyu** (spec: `docs/superpowers/specs/2026-12-22-bulmaca-koyu-design.md` §9):
   - B0: koydan önce, uygulamanın mevcut sürümüyle (bu protokol aynen);
   - B1: kâğıt denemesi (`docs/deneme/bulmaca-koyu-kagit.md`); B0 ile aynı ziyarette, 5 dakika aradan sonra yapılabilir;
   - B2g: Kayık Yolu ara denemesi (geliştirme derlemesi, 2 çocuk, 10 dakika);
   - B4: pilot gözlemi.

Aynı çocuklarla tekrarlamak karşılaştırmayı kolaylaştırır, ama şart değildir.

## Kimlerle
- 4–6 çocuk, her sınıftan en az bir çocuk.
- Bunlardan biri henüz okuyamayan bir 1. sınıf çocuğu.
- Uygunsa biri dikkat farkı olan bir çocuk. Tanı sorulmaz ve yazılmaz.
- Kardeşler ayrı ayrı izlenir.
- B0 ve B1 için en az 3 çocuk yeter: her sınıftan biri, biri henüz okuyamayan.

## Onam ve rıza
- Velinin yazılı onamı alınır. Kısa bir metin yeter: ne yapılacak, ne yazılacak, notların ne zaman imha edileceği. Hazır metin: `docs/deneme/bulmaca-koyu-formlar.pdf`, 1. sayfa.
- Çocuğa kendi dilinde sorulur: "Bu oyunu oynarken seni biraz izlesem olur mu? İstediğin zaman bırakabilirsin."
- Çocuk istediği an bırakabilir. Bırakmak da bir bulgudur, ama çocuk ikna edilmeye çalışılmaz.

## Kurulum
- Çocuğun kendi profili ya da yeni bir profil kullanılır. Veli panelinde günlük süre sınırı **15 dakika** yapılır.
- Bir oturum normal ayarlarla oynanır.
- Mümkünse bir oturum **ses kapalı, altyazı açık** oynanır. Veli panelinin "Ses ve ekran" bölümünde anlatım sesi en alta indirilir. 2. ve 3. sınıfta altyazı her zaman görünür; 1. sınıf profilinde ekran metni aynı bölümden açılır.
- Mümkünse bir oturum **"Hareketi azalt" açık** oynanır.
- Gözlemci çocuğun yanında ama biraz arkasında oturur. Yardım istenmedikçe konuşmaz ve ekranı göstermez.

## Video, ses ve ekran kaydı yapılmaz
Gözlem yalnızca elle tutulan notlarla yapılır. Notlarda çocuğun adı ve tanısı yazılmaz, yalnızca yaş bandı (6–7 / 8–9) ve sınıf yazılır. Notlar özetlendikten sonra imha edilir. Engel bilgisi KVKK'ya göre özel nitelikli kişisel veridir; not edilmez.

## Ne not edilir
Gözlem formu tablosuna, her olay için ekranda o an ne olduğu (durak, tur, ekran) ve yaklaşık dakika yazılır.

| İşaret | Not | Dikkat |
|---|---|---|
| "Ne yapayım?", "Sıkıldım", "Bitmedi mi?" | Kelimesi kelimesine ve ekrandaki an | En önemli işaret |
| İç çekme, sandalyede kıpırdanma, başka bir şeye uzanma | An | Tek başına sıkılma sayılmaz |
| Ekrandan bakışın ayrılması | An | Dikkat farkı olan bazı çocuklar dinlerken başka yere bakar; bağlamla yorumlanır |
| Kendiliğinden ikinci kez dokunma, gülme, "Bak!" deme | Neye | Merak işareti |
| Yanlışlıkla dokunma, beklerken sabırsızlanma | Hangi ekranda | Ritim sorunu |
| Bilge'ye tepki (gülme, konuşma, "yanlış yaptı!") | Ne dedi | Özellikle M3'te |
| Süre uyarısında ve oturum sonunda davranış | Kolay mı bıraktı, itiraz etti mi, ne dedi | Bırakma kolaylığı |

## Oturumun sonunda
Çocuğa üç yüzlü bir gülen yüz kartı gösterilir (😟 😐 😀) ve şu sorular sorulur:
1. "Bu oyunu oynamak nasıldı?" Çocuk bir yüze dokunur.
2. "En çok neyi sevdin?"
3. "Sıkıcı olan bir şey var mıydı?"

Cevaplar çocuğun kendi sözleriyle yazılır.

## Özet
Her gözlem turundan sonra bütün çocukların notları tek sayfada toplanır. Özetin bölümleri:
- **Sıkılma anları:** ekran ya da an ve kaç çocukta görüldüğü.
- **Merak anları:** neye ikinci kez dokunuldu, neye gülündü.
- **Bırakma:** uyarı ve oturum sonundaki tepkiler.
- **Erişilebilirlik:** sessiz ve hareketi azaltılmış oturumlarda kaçırılan bir şey oldu mu.
- **Öneriler:** neyin değişmesi gerektiği.

Özet `docs/reviews/` altına tarihli bir dosya olarak eklenir. Adlar, tanılar ve ham notlar eklenmez. Ham notlar imha edilir.

## B0 kararı
B0 turunun özeti şu tabloya göre bir karar satırıyla biter. Kararı Emrah, özet PR'ını birleştirerek onaylar.

| Bulgu | Karar |
|---|---|
| En az 2 çocukta sıkılma, tekrar eden mekaniğe bağlı ("yine mi bu", başka oyun isteme) | Koy ilerler |
| Sıkılma beklemeye, ses temposuna ya da zorluğa bağlı | Koy bekler, önce o sorun çözülür |
| Sıkılma görülmedi | Emrah karar verir: ücretsiz erişim gerekçesi tek başına yeter mi? |

## Gözlem formu (çıktı alınabilir)

```
Tarih: ____  Gözlem turu: Taban / M1 / M2a / M3 / B0 / B1 / B2g / B4
Çocuk: Yaş bandı 6–7 / 8–9   Sınıf: 1 / 2 / 3   Okuyor mu: Evet / Henüz değil
Ayar: Normal / Ses kapalı + altyazı / Hareketi azalt

Dk | Ekran (durak, tur) | Ne oldu | İşaret türü
---|--------------------|---------|------------
   |                    |         |
   |                    |         |

Süre uyarısında: __________________________
Oturum sonunda (kolay bıraktı mı): __________________________
Yüz kartı: 😟 😐 😀   En çok sevdiği: ____________   Sıkıcı bulduğu: ____________
```
