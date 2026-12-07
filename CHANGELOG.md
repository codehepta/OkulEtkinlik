# Sürüm notları

Biçim: [Keep a Changelog](https://keepachangelog.com/tr/1.1.0/). Sürüm numaraları: `project.godot` `config/version`, Android `version/name` ve iOS `short_version` aynı tutulur; Android `version/code` her sürümde bir artar. Mağaza sürüm notu: `fastlane/metadata/android/<dil>/changelogs/<version/code>.txt`.

## [1.1.0] — 2026-12-07
### Eklendi
- **Ada canlanıyor:** Her ünite (uzun ünitelerde her konu bölümü) bitince patikada çocuğun dokunarak kurduğu kalıcı bir yapı belirir. 69 ünitede 39 yapı vardır ve yapılar dokununca oyuncak gibi tepki verir. Aynı tema sonraki sınıfta bitince yapıya küçük bir ek parça gelir. Tamamlanan yapılar haritada küçük süsler olarak görünür.
- **Ağaç Evi:** Süsler yıldızla değil ünite bitince açılır; katalog 30 süse çıktı. Sayaç ve kilitli yuva yok; yeni süs rafta bir kez parıldar.
- **Bilge'nin deneme turu** (2. ve 3. sınıf Matematik): Bilge bir soruyu dener, çocukların tipik bir hatasını yapar ve doğrusunu çocuk gösterir. Bu tur yıldızı etkilemez; veli panelinden kapatılabilir.
- **Bilge'nin küçük istekleri:** Haritada ve patikada oturum başına en çok bir kez, sözsüz bir balonla hemen yapılabilecek bir istek.
- **Ders içi:** Şablona ve derse göre çeşitlenen, bilgilendirici övgü satırları; 2. ve 3. sınıfta yanlıştan sonra yönerge kesilebilir. Süre bitmeden nazik bir uyarı gelir; oturum sonu sakin bir "dinlenme" ekranıyla kapanır.
- **Veli:** İlk kurulumda günlük süre sınırı sorulur, çocuk başına günlük dakika gösterilir, Süre sekmesinde "Bugün" kartı vardır.
- Yeni görseller (60), efekt sesleri (17) ve seslendirme satırları (131).

### Düzeltildi
- Ağaç Evi'nin üst raflarına da süs konabiliyor.

## [1.0.1] — 2026-10-31
### Eklendi
- Veli panelinde çevrimdışı "Gizlilik" bölümü (gizlilik politikasının özeti).

## [1.0.0] — 2026-10-31
### Eklendi
- Bilgi Adası: Sayı Ormanı (Matematik 1–3), Harf Vadisi (Türkçe 1–3), Hayat Kasabası (Hayat Bilgisi 1–3), Keşif Laboratuvarı (Fen Bilimleri 3; 1–2. sınıfta kilitli bulut).
- 16 mini oyun şablonu; MEB öğrenme çıktılarına bağlı 328 durak, 1258 tur.
- Uyarlanabilir zorluk (Faz 7b), Leitner tekrarı ve Tekrar Bulutu, çıkartma albümü, Bilge'nin Ağaç Evi.
- 4 çocuk profili; veli kapısı ve veli paneli (ilerleme, günlük süre sınırı, ses ayarları, evde etkinlik önerileri, dışa/içe aktarma).
- Erişilebilirlik: bütün yönergeler seslendirilir, 128 px dokunma hedefleri, WCAG AA kontrast, "hareketi azalt".

- Kil görünümlü görseller (1675) ve bütün yönergelerin insan sesine yakın seslendirmesi (3670 satır); müzik ve efektler.
- Uygulama simgesi (Bilge), mağaza ekran görüntüleri ve metinleri (Play Store, App Store, F-Droid).
- Android'de yedek dışa/içe aktarma sistem dosya seçicisiyle yapılır (izin yok); veli yedeği İndirilenler gibi bir yere kaydedip geri yükleyebilir.

### Bilinen eksikler
- Öğretmen gözden geçirmesi bekleyen metinler: Türkçe hikâyeleri, Hayat Bilgisi (Atatürk, güvenlik), harf vuruş sırası (`docs/qa-checklist.md`).
