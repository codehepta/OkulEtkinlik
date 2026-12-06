# Ses dosyalarının kaynak ve lisansları

Bu klasördeki hazır sesler aşağıdaki kaynaklardan alınmıştır. Yalnızca CC0 ya da projenin CC BY 4.0 lisansıyla uyumlu lisanslar kullanılır.

## Efektler (`sfx/`)

Kaynak dosyalar tepe seviyesi −3 dBFS olacak şekilde normalize edilip 44,1 kHz stereo Ogg Vorbis olarak yeniden kodlandı.

| Dosya | Kaynak paket | Özgün dosya | Lisans |
|---|---|---|---|
| `sfx/tap.ogg` | Kenney · [interface-sounds](https://kenney.nl/assets/interface-sounds) | `click_001.ogg` | CC0 1.0 |
| `sfx/correct.ogg` | Kenney · [interface-sounds](https://kenney.nl/assets/interface-sounds) | `confirmation_001.ogg` | CC0 1.0 |
| `sfx/wrong.ogg` | Kenney · [interface-sounds](https://kenney.nl/assets/interface-sounds) | `error_007.ogg` | CC0 1.0 |
| `sfx/pickup.ogg` | Kenney · [interface-sounds](https://kenney.nl/assets/interface-sounds) | `select_001.ogg` | CC0 1.0 |
| `sfx/drop.ogg` | Kenney · [impact-sounds](https://kenney.nl/assets/impact-sounds) | `impactSoft_medium_002.ogg` | CC0 1.0 |
| `sfx/star.ogg` | Kenney · [music-jingles](https://kenney.nl/assets/music-jingles) | `jingles_STEEL00.ogg` | CC0 1.0 |
| `sfx/sticker.ogg` | Kenney · [casino-audio](https://kenney.nl/assets/casino-audio) | `card-place-2.ogg` | CC0 1.0 |
| `sfx/balloon_pop.ogg` | Kenney · [impact-sounds](https://kenney.nl/assets/impact-sounds) | `impactGeneric_light_002.ogg` | CC0 1.0 |
| `sfx/page_turn.ogg` | Kenney · [casino-audio](https://kenney.nl/assets/casino-audio) | `card-slide-3.ogg` | CC0 1.0 |

Kenney (www.kenney.nl) paketleri CC0 1.0 (kamu malı) lisanslıdır; atıf zorunlu değildir, yine de teşekkür ederiz.

## Ada yapıları efektleri (partiler 106 ve 109, 2026-12-06)

Adaylar `build/audio/efekt_motivasyon/` altında üretildi, earshot'un dinleme modelleriyle kontrol edildi; seçimi Emrah yaptı. Hepsi mono 44,1 kHz Ogg Vorbis; anlık en yüksek −16 LUFS hedefi, gerçek tepe ≤ −3,5 dBFS; 9 kHz üstü yumuşatıldı. Ayrıntılı kayıtlar (işlem, ölçüm, dinleme sonucu) aday klasöründeki `cN.source.json` dosyalarındadır.

| Dosya | Kaynak | Ne | Lisans |
|---|---|---|---|
| `sfx/build_step.ogg` | earshot 1.0.0 ile kodla üretildi | earshot 'knock/soft' (küçük yuvarlak vuruş), 0,2 sn'ye kısaltıldı. | Serbest (earshot çıktısı; ticari dahil, atıf gerekmez). Öğrenilmiş tasarımların tabanı CC0 kayıtlar |
| `sfx/build_done.ogg` | earshot 1.0.0 ile kodla üretildi | earshot 'success/triad' marimbada: yükselen majör arpej, oktavda biter. | Serbest (earshot çıktısı; ticari dahil, atıf gerekmez). Öğrenilmiş tasarımların tabanı CC0 kayıtlar |
| `sfx/hammer.ogg` | Kenney · [impact-sounds](https://kenney.nl/assets/impact-sounds) | Kenney Impact Sounds 'impactWood_medium_004.ogg'. | CC0 1.0 |
| `sfx/toy_bell.ogg` | earshot 1.0.0 ile kodla üretildi | Glockenspiel notası 7 yarım ton aşağı, 3,5 kHz altı, 1,03 sn. | Serbest (earshot çıktısı; ticari dahil, atıf gerekmez). Öğrenilmiş tasarımların tabanı CC0 kayıtlar |
| `sfx/toy_bird.ogg` | earshot 1.0.0 ile kodla üretildi | earshot 'chirp/robin' (BigSoundBank kızılgerdan kayıtlarından) 5 yarım ton aşağı, 4 kHz altı. | Serbest (earshot çıktısı; ticari dahil, atıf gerekmez). Öğrenilmiş tasarımların tabanı CC0 kayıtlar |
| `sfx/toy_boing.ogg` | earshot 1.0.0 ile kodla üretildi | earshot 'jump/spring' (titreşen yay 'boing'i), 3,5 kHz altı. | Serbest (earshot çıktısı; ticari dahil, atıf gerekmez). Öğrenilmiş tasarımların tabanı CC0 kayıtlar |
| `sfx/toy_drum.ogg` | earshot 1.0.0 ile kodla üretildi | Orta tom davula iki yumuşak vuruş (0,3 sn arayla), 3 kHz altı. | Serbest (earshot çıktısı; ticari dahil, atıf gerekmez). Öğrenilmiş tasarımların tabanı CC0 kayıtlar |
| `sfx/toy_music.ogg` | earshot 1.0.0 ile kodla üretildi | Müzik kutusu, özgün 5 nota Sol5-Si5-Re6-Mi6-Re6 (ilk turdaki melodi bir dörtlü yukarıda), 0,36 sn aralık. | Serbest (earshot çıktısı; ticari dahil, atıf gerekmez). Öğrenilmiş tasarımların tabanı CC0 kayıtlar |
| `sfx/toy_page.ogg` | Kenney · [casino-audio](https://kenney.nl/assets/casino-audio) | Kenney Casino Audio 'card-slide-5.ogg' (kâğıt kayması; mevcut page_turn.ogg ile aynı aile). | CC0 1.0 |
| `sfx/toy_squeak.ogg` | earshot 1.0.0 ile kodla üretildi | Başka çalım, 9 yarım ton aşağı, 2,5 kHz altı. | Serbest (earshot çıktısı; ticari dahil, atıf gerekmez). Öğrenilmiş tasarımların tabanı CC0 kayıtlar |
| `sfx/toy_water.ogg` | earshot 1.0.0 ile kodla üretildi | Üç su damlası (0, 0,22, 0,42 sn) + 0,6 sn'de küçük yumuşak şıpırtı. | Serbest (earshot çıktısı; ticari dahil, atıf gerekmez). Öğrenilmiş tasarımların tabanı CC0 kayıtlar |
| `sfx/toy_whistle.ogg` | earshot 1.0.0 ile kodla üretildi | earshot 'train/horn' (BigSoundBank tren kornası kayıtlarından) 10 yarım ton tiz, 2,4 kHz altı, 0,64 sn. | Serbest (earshot çıktısı; ticari dahil, atıf gerekmez). Öğrenilmiş tasarımların tabanı CC0 kayıtlar |
| `sfx/toy_whoosh.ogg` | earshot 1.0.0 ile kodla üretildi | Yükselen pembe gürültü 'vıııt'ı (süzgeç 500→2600 Hz açılır) + içinde yumuşak whoosh. | Serbest (earshot çıktısı; ticari dahil, atıf gerekmez). Öğrenilmiş tasarımların tabanı CC0 kayıtlar |
| `sfx/toy_wood.ogg` | earshot 1.0.0 ile kodla üretildi | Tahta blok (wood block) notası iki kez, 7 ve 9 yarım ton aşağı. | Serbest (earshot çıktısı; ticari dahil, atıf gerekmez). Öğrenilmiş tasarımların tabanı CC0 kayıtlar |
| `sfx/toy_xylophone.ogg` | earshot 1.0.0 ile kodla üretildi | Ksilofon Do5-Re5-Mi5-Sol5 yukarı, 0,15 sn aralık. | Serbest (earshot çıktısı; ticari dahil, atıf gerekmez). Öğrenilmiş tasarımların tabanı CC0 kayıtlar |
| `sfx/toy_coin.ogg` | earshot 1.0.0 ile kodla üretildi | earshot 'coin/flip' (BigSoundBank kaynaklı fırlatılan para) 5 yarım ton pes, 3,5 kHz altı, 0,49 sn. | Serbest (earshot çıktısı; ticari dahil, atıf gerekmez). Öğrenilmiş tasarımların tabanı CC0 kayıtlar |
| `sfx/toy_sand.ogg` | martinimeniscus · [Freesound](https://freesound.org/people/martinimeniscus/sounds/199330/) (MP3 önizleme, 2026-12-06 sahip onayıyla indirildi) | Freesound 'sand pour on metal screen FF680' (kumun metal elekten dökülmesi), 1,50-2,47 sn kesiti (earshot find'ın seçtiği pencere), 150 Hz üstü, 4,5 kHz altı (4. derece), 0,12 sn giriş, 0,30 sn çıkış. | CC0 1.0 |

## Müzik (`music/`)

Geçici seçim (2026-10-07): sahip parçaları daha sonra yeniden değerlendirecek. Kaynaklar −22 LUFS'a normalize edildi (anlatımın altında kalsın diye), 44,1 kHz stereo Ogg Vorbis olarak yeniden kodlandı; Godot içe aktarmasında döngü açık.

| Dosya | Parça | Besteci | Kaynak | Lisans |
|---|---|---|---|---|
| `music/menu.ogg` | Good Morning | Cakeflaps (You're Perfect Studio) | [OpenGameArt](https://opengameart.org/content/good-morning) | CC0 1.0 (CC-BY 4.0 / OGA-BY 3.0 / CC0 üçlü lisanstan CC0 seçildi) |
| `music/sayi_ormani.ogg` | Minimalistic Flute & Strings Tune | Spring Spring | [OpenGameArt](https://opengameart.org/content/minimalistic-flute-strings-tune) | CC0 1.0 |
| `music/harf_vadisi.ogg` | Happy Lullaby (song17) | cynicmusic | [OpenGameArt](https://opengameart.org/node/20594) | CC0 1.0 (besteci isim yazılmasını rica ediyor) |
| `music/hayat_kasabasi.ogg` | Village, 2018 | Komiku (Loyalty Freak Music) | [OpenGameArt](https://opengameart.org/node/83183) | CC0 1.0 |
| `music/kesif_laboratuvari.ogg` | Sci-fi Puzzle In-Game 2 | MintoDog | [OpenGameArt](https://opengameart.org/content/sci-fi-puzzle-in-game-2) | CC0 1.0 |
| `music/agac_ev.ogg` | Bluebonnet (looped) | Kistol | [OpenGameArt](https://opengameart.org/content/bluebonnet) | CC0 1.0 |

## Ses kaynakları (`voice/g1/turkce/kaynak/`)

"Sesin sahibi kim?" durağındaki hayvan ve nesne sesleri gerçek kayıtlardır (seslendirme değil). -18 LUFS'a eşitlenip mono Ogg Vorbis olarak kodlandı.

| Dosya | Kayıt | Kaydeden | Kaynak | Lisans |
|---|---|---|---|---|
| `voice/g1/turkce/kaynak/kedi.ogg` | Meow Cat #2 | Joseph SARDIN | [BigSoundBank](https://bigsoundbank.com/meow-cat-2-s1890.html) | CC0 1.0 |
| `voice/g1/turkce/kaynak/kus.ogg` | Robin #4 | Joseph SARDIN | [BigSoundBank](https://bigsoundbank.com/robin-4-s1670.html) | CC0 1.0 |
| `voice/g1/turkce/kaynak/inek.ogg` | Cow moos #3 | Joseph SARDIN | [BigSoundBank](https://bigsoundbank.com/cow-moos-3-s2383.html) | CC0 1.0 |
| `voice/g1/turkce/kaynak/saat.ogg` | Tic Tac Mechanical Alarm Clock #3 (ilk 4 sn) | Joseph SARDIN | [BigSoundBank](https://bigsoundbank.com/tic-tac-mechanical-alarm-clock-3-s2656.html) | CC0 1.0 |
| `voice/g1/turkce/kaynak/horoz.ogg` | Rooster Song | DenisChardonnet | [BigSoundBank](https://bigsoundbank.com/song-of-rooster-s0283.html) | CC0 1.0 |
| `voice/g1/turkce/kaynak/davul.ogg` | Bass Tom #1 (tek vuruş ×3) | Joseph SARDIN | [BigSoundBank](https://bigsoundbank.com/bass-tom-1-s2338.html) | CC0 1.0 |

## Seslendirme (`voice/`)

Yerel VoxCPM2 (openbmb/VoxCPM2, Apache-2.0) ile üretildi; seçim ve onay sahibindir. Satır başına kayıt: `docs/assets/voice-provenance.jsonl`. Referans sesler: `tools/ttsgen/voices/`.
