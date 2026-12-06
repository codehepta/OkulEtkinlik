# 105 · Bilge'nin deneme turları ve istekleri seslendirmesi (yerel VoxCPM2)

**Öncelik: ORTA** (Motivasyon M3). `content/voice_lines.tr.json` içine bu dalda eklenen 10 satır: 6 `vo.bilge.deneme.*` (deneme turu) ve 4 `vo.bilge.istek.*` (haritada ve patikada Bilge'nin küçük istekleri).

> Bu dosya eklenmeden de oyun çalışır: eksik satırları cihazın Türkçe sesiyle okur. Üretim için sahibin (Emrah'ın) açık onayı gerekir; onay gelmeden üretim başlatılmaz. Seçim ve onay sahibindir; onaylanmamış ses `assets/`'e girmez.

## Nasıl üretilir
1. Yerel **VoxCPM2** (Apache 2.0) ile üret (`generating-speech-locally-with-voxcpm2` becerisi). Önceki partilerde seçilen **aynı iki sesi** kullan (Anlatıcı ve Bilge).
2. Her satır için **Ortak üslup talimatları**ndaki konuşmacı talimatını, **Metin** sütununu konuşma metni olarak ver. `Not` sütunu **okunmaz**.
3. Çıktıyı (`.wav`) **Dosya yolu** sütunundaki isimle kaydet; klasörler yoksa oluştur. Mono, 22–44 kHz.
4. Model, sürüm, tohum, okunan metin ve referans ses kaydını tut.
5. Dinleyip kontrol et: Türkçe telaffuz doğru mu, tempo 6–9 yaşındaki bir çocuk için yeterince yavaş mı, Bilge neşeli ama bağırmayan bir tonda mı? "Hay aksi" satırları utanç ya da üzüntü gibi değil, hafif şaşkın ve sevimli okunmalı; üç varyant aynı tonda olmalı ama birbirinin tekrarı gibi duyulmamalı.
6. Üretimden sonra `godot --headless --path . -s res://tools/missing_assets.gd` ile bu partideki satırların eksik listesinden çıktığını doğrula.

## Ortak üslup talimatları
- **ANLATICI:** `Sıcak, sakin ve net bir sesle, 6-8 yaşındaki bir çocuğa konuşur gibi, yavaş ve anlaşılır oku. Kelimeleri tane tane söyle, cümle sonlarında kısa bir duraklama yap.`
- **BILGE:** `Neşeli, sevimli ve enerjik bir çizgi film karakteri gibi konuş. Gülümseyerek, coşkulu ama anlaşılır ve çok hızlı olmayan bir tempoyla söyle.`

Ek notlar:
- `vo.bilge.deneme.hay_aksi.*` satırlarında Bilge hafifçe şaşırır, sonra teşekkür eder; mahcup ya da üzgün bir ton yoktur.
- `vo.bilge.deneme.birlikte_bakalim` ("Birlikte bakalım.") çocuğun ikinci yanlışında Bilge'nin ilk ipucunu açarken söylenir. Bu satırın hemen ardından çözüm gösterilirken `vo.genel.cozum` ("Gel, birlikte bakalım. Doğru cevap bu!") çalar; iki satırda "birlikte bakalım" sözcükleri tekrar eder. **Öğretmen gözden geçirmesi:** tekrar çocuğa yadırgatıcı geliyor mu, iki satırdan biri başka bir sözle değiştirilmeli mi? (Karar sahibin; metin değişirse bu parti güncellenir.)
- `vo.bilge.istek.*` satırları soru tonuyla ama baskısız söylenir; çocuğa görev vermez, öneri sunar. `vo.bilge.istek.oldu` yalnızca çocuk kurulmuş bir yapıya dokununca duyulur.
- "Ağaç Evi" net söylenir.

## Satırlar

| # | Kimlik (anahtar) | Dosya yolu | Konuşmacı | Metin | Not |
|---|---|---|---|---|---|
| 1 | `vo.bilge.deneme.ben_deneyeyim` | `assets/audio/voice/bilge/deneme/ben_deneyeyim.wav` | BILGE | Ben deneyeyim! |  |
| 2 | `vo.bilge.deneme.sence` | `assets/audio/voice/bilge/deneme/sence.wav` | ANLATICI | Sence Bilge doğru mu yaptı? Doğrusunu sen göster! | öğretmen gözden geçirmesi |
| 3 | `vo.bilge.deneme.hay_aksi.1` | `assets/audio/voice/bilge/deneme/hay_aksi/1.wav` | BILGE | Hay aksi, karıştırdım! Sağ ol! |  |
| 4 | `vo.bilge.deneme.hay_aksi.2` | `assets/audio/voice/bilge/deneme/hay_aksi/2.wav` | BILGE | Aa, şimdi gördüm! Teşekkür ederim! |  |
| 5 | `vo.bilge.deneme.hay_aksi.3` | `assets/audio/voice/bilge/deneme/hay_aksi/3.wav` | BILGE | Doğrusu buymuş! Sağ ol! |  |
| 6 | `vo.bilge.deneme.birlikte_bakalim` | `assets/audio/voice/bilge/deneme/birlikte_bakalim.wav` | BILGE | Birlikte bakalım. | öğretmen gözden geçirmesi (ardından `vo.genel.cozum` ile sözcük tekrarı) |
| 7 | `vo.bilge.istek.bolge` | `assets/audio/voice/bilge/istek/bolge.wav` | BILGE | Hadi buraya gidelim mi? |  |
| 8 | `vo.bilge.istek.agac_evi` | `assets/audio/voice/bilge/istek/agac_evi.wav` | BILGE | Ağaç Evi'ne bir bakalım mı? |  |
| 9 | `vo.bilge.istek.yapi` | `assets/audio/voice/bilge/istek/yapi.wav` | BILGE | Şuna bir dokunsak mı? |  |
| 10 | `vo.bilge.istek.oldu` | `assets/audio/voice/bilge/istek/oldu.wav` | BILGE | Ne güzel oldu! |  |
