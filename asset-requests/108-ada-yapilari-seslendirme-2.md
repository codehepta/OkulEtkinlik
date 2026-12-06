# 108 · Ada yapıları: bütün bölgeler seslendirmesi (yerel VoxCPM2)

**Öncelik: ORTA** (Motivasyon M2b). `content/voice_lines.tr.json` içine bu dalda eklenen 27 yeni `vo.yapi.*` satırı ve ek parça satırı `vo.yapi.ek_parca`. Toplam 28 satır. (104, ilk 15 satırı ve Ağaç Evi satırını kapsar.)

> Bu dosya eklenmeden de oyun çalışır: eksik satırları cihazın Türkçe sesiyle okur. Üretim için sahibin açık onayı gerekir; onay gelmeden üretim başlatılmaz. Seçim ve onay sahibindir; onaylanmamış ses `assets/`'e girmez.

## Nasıl üretilir
1. Yerel **VoxCPM2** (Apache 2.0) ile üret (`generating-speech-locally-with-voxcpm2` becerisi). Önceki partilerde (104 dahil) seçilen **aynı Bilge sesini** kullan.
2. Her satır için **Ortak üslup talimatları**ndan Bilge talimatını, **Metin** sütununu konuşma metni olarak ver. `Not` sütunu **okunmaz**.
3. Çıktıyı (`.wav`) **Dosya yolu** sütunundaki isimle kaydet; klasörler yoksa oluştur. Mono, 22–44 kHz.
4. Model, sürüm, tohum, okunan metin ve referans ses kaydını tut.
5. Dinleyip kontrol et: Türkçe telaffuz doğru mu, tempo 6–9 yaşındaki bir çocuk için yeterince yavaş mı, ses neşeli ama bağırmayan bir tonda mı? "Abaküs", "Kümes", "Böcek oteli", "Rüzgârgülü" gibi adlar net söylenmeli; "dilim", "çeyrek", "örüntü", "simetri", "fosil" sözcükleri açık duyulmalı.
6. Üretimden sonra `godot --headless --path . -s res://tools/missing_assets.gd` ile bu partideki satırların eksik listesinden çıktığını doğrula.

## Ortak üslup talimatları
- **BILGE (neşeli; bu partideki bütün satırlar):** `Neşeli, sevimli ve enerjik bir çizgi film karakteri gibi konuş. Gülümseyerek, coşkulu ama anlaşılır ve çok hızlı olmayan bir tempoyla söyle.`

Ek notlar:
- Bu partide saygılı yapı (bayrak direği gibi) satırı yoktur; hepsi neşeli talimatla okunur. `vo.yapi.tas_kopru` satırı tarihî bir yapıdan söz eder ama oyuncak gibi davranılan bir yapı değildir; neşeli ama sakin tempoda okunur.
- **Öğretmen gözden geçirmesi** işaretli 27 satır ("ne işe yarar" cümleleri; ders içeriği ve dil açısından) kayıttan önce bir öğretmen tarafından okunmalıdır. Öneri tablosu: `docs/curriculum/landmark-themes.md`. `vo.yapi.ek_parca` kısa bir geri bildirim cümlesidir, öğretmen gözden geçirmesi gerekmez.
- `vo.yapi.tas_kopru` için ayrıca not: Hayat Bilgisi "Yaşadığım Yer ve Ülkem" ünitesi Atatürk temalı olmadığından yapı saygılı sayılmamıştır; öğretmen bu seçimi onaylamalı.

## Satırlar

| # | anahtar | Dosya yolu | konuşmacı | Metin | Not |
|---|---|---|---|---|---|
| 1 | `vo.yapi.tahterevalli` | `assets/audio/voice/yapi/tahterevalli.wav` | BILGE | Tahterevalli! Arkadaşımızla sırayla iner, sırayla çıkarız. | öğretmen gözden geçirmesi |
| 2 | `vo.yapi.ilk_yardim_cantasi` | `assets/audio/voice/yapi/ilk_yardim_cantasi.wav` | BILGE | İlk yardım çantası! Biri yaralanınca büyüklerimiz bunu kullanır. | öğretmen gözden geçirmesi |
| 3 | `vo.yapi.piknik_masasi` | `assets/audio/voice/yapi/piknik_masasi.wav` | BILGE | Piknik masası! Ailecek sofrayı birlikte kurar, birlikte toplarız. | öğretmen gözden geçirmesi |
| 4 | `vo.yapi.tas_kopru` | `assets/audio/voice/yapi/tas_kopru.wav` | BILGE | Taş köprü! Eski köprüler geçmişten kalır, onları birlikte koruruz. | öğretmen gözden geçirmesi (yapı ünite temasına göre saygılı değil; teması yer ve ülke) |
| 5 | `vo.yapi.geri_donusum_kutulari` | `assets/audio/voice/yapi/geri_donusum_kutulari.wav` | BILGE | Geri dönüşüm kutuları! Kâğıdı, camı ve plastiği ayrı kutulara atarız. | öğretmen gözden geçirmesi |
| 6 | `vo.yapi.gunes_paneli` | `assets/audio/voice/yapi/gunes_paneli.wav` | BILGE | Güneş paneli! Güneş ışığından elektrik üretir. | öğretmen gözden geçirmesi |
| 7 | `vo.yapi.labirent` | `assets/audio/voice/yapi/labirent.wav` | BILGE | Labirent! Doğru yöne dönerek çıkışa ulaşırız. | öğretmen gözden geçirmesi |
| 8 | `vo.yapi.abakus` | `assets/audio/voice/yapi/abakus.wav` | BILGE | Abaküs! Boncukları kaydırarak sayıları gösteririz. | öğretmen gözden geçirmesi |
| 9 | `vo.yapi.renkli_cit` | `assets/audio/voice/yapi/renkli_cit.wav` | BILGE | Renkli çit! Renkler hep aynı sırayla tekrar eder, buna örüntü denir. | öğretmen gözden geçirmesi |
| 10 | `vo.yapi.boy_cetveli` | `assets/audio/voice/yapi/boy_cetveli.wav` | BILGE | Boy cetveli! Yanına durup ne kadar uzun olduğumuzu ölçeriz. | öğretmen gözden geçirmesi |
| 11 | `vo.yapi.pazar_tezgahi` | `assets/audio/voice/yapi/pazar_tezgahi.wav` | BILGE | Pazar tezgâhı! Sepete meyve ekleyince meyveler çoğalır, çıkarınca azalır. | öğretmen gözden geçirmesi |
| 12 | `vo.yapi.kumbara` | `assets/audio/voice/yapi/kumbara.wav` | BILGE | Kumbara! Paramızı içinde biriktirip saklarız. | öğretmen gözden geçirmesi |
| 13 | `vo.yapi.mozaik_duvar` | `assets/audio/voice/yapi/mozaik_duvar.wav` | BILGE | Mozaik duvar! Kare, üçgen ve daire parçalarıyla süslenir. | öğretmen gözden geçirmesi |
| 14 | `vo.yapi.grafik_panosu` | `assets/audio/voice/yapi/grafik_panosu.wav` | BILGE | Grafik panosu! Sütunlara bakınca hangisinin daha çok olduğunu görürüz. | öğretmen gözden geçirmesi |
| 15 | `vo.yapi.oyuncak_kale` | `assets/audio/voice/yapi/oyuncak_kale.wav` | BILGE | Oyuncak kale! Küp, silindir ve koni parçalarından kurulur. | öğretmen gözden geçirmesi |
| 16 | `vo.yapi.terazi` | `assets/audio/voice/yapi/terazi.wav` | BILGE | Terazi! İki kefesi eşit ağırlıkta olunca dengede durur. | öğretmen gözden geçirmesi |
| 17 | `vo.yapi.bahce_semsiyesi` | `assets/audio/voice/yapi/bahce_semsiyesi.wav` | BILGE | Bahçe şemsiyesi! Dört eş dilimi var, her dilim bir çeyrektir. | öğretmen gözden geçirmesi |
| 18 | `vo.yapi.saat_kulesi` | `assets/audio/voice/yapi/saat_kulesi.wav` | BILGE | Saat kulesi! Uzaktan bakınca saatin kaç olduğunu görürüz. | öğretmen gözden geçirmesi |
| 19 | `vo.yapi.kelebek_heykeli` | `assets/audio/voice/yapi/kelebek_heykeli.wav` | BILGE | Kelebek heykeli! Ortadan katlayınca iki kanadı üst üste gelir, buna simetri denir. | öğretmen gözden geçirmesi |
| 20 | `vo.yapi.buyutec` | `assets/audio/voice/yapi/buyutec.wav` | BILGE | Büyüteç! Küçük şeyleri büyük gösterir, onları dikkatle inceleriz. | öğretmen gözden geçirmesi |
| 21 | `vo.yapi.kumes` | `assets/audio/voice/yapi/kumes.wav` | BILGE | Kümes! Yumurtadan civciv çıkar, civciv büyüyüp tavuk olur. | öğretmen gözden geçirmesi |
| 22 | `vo.yapi.fosilli_kaya` | `assets/audio/voice/yapi/fosilli_kaya.wav` | BILGE | Fosilli kaya! Bu kayada, çok eskiden yaşamış bir canlının izi var. | öğretmen gözden geçirmesi |
| 23 | `vo.yapi.elek` | `assets/audio/voice/yapi/elek.wav` | BILGE | Elek! İnce kum deliklerden geçer, taşlar elekte kalır. | öğretmen gözden geçirmesi |
| 24 | `vo.yapi.salincak` | `assets/audio/voice/yapi/salincak.wav` | BILGE | Salıncak! İttiğimizde ileri geri sallanır. | öğretmen gözden geçirmesi |
| 25 | `vo.yapi.pil_ampul` | `assets/audio/voice/yapi/pil_ampul.wav` | BILGE | Pil ve ampul! Pilin elektriğiyle ampul yanar, işimiz bitince kapatırız. | öğretmen gözden geçirmesi |
| 26 | `vo.yapi.sebze_bahcesi` | `assets/audio/voice/yapi/sebze_bahcesi.wav` | BILGE | Sebze bahçesi! Bitkiler toprakta, su ve güneş ışığıyla büyür. | öğretmen gözden geçirmesi |
| 27 | `vo.yapi.bocek_oteli` | `assets/audio/voice/yapi/bocek_oteli.wav` | BILGE | Böcek oteli! Küçük böcekler burada barınır, yaşam alanlarını koruruz. | öğretmen gözden geçirmesi |
| 28 | `vo.yapi.ek_parca` | `assets/audio/voice/yapi/ek_parca.wav` | BILGE | Yapımıza yeni bir parça eklendi! |  |
