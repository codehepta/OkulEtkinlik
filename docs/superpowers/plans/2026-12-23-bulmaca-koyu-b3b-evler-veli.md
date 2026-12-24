# Bulmaca Koyu B3b–B5: Kim Nerede?, veli tarafı, görsel partisi, pilot ve sürüm Uygulama Planı

> **Ajan çalışanlar için:** GEREKLİ ALT BECERİ: bu planı görev görev uygulamak için superpowers:subagent-driven-development (önerilen) ya da superpowers:executing-plans kullan. Adımlar izleme için onay kutusu (`- [ ]`) sözdizimini kullanır.

**Goal:** Bulmaca Koyu'nun üçüncü oyunu Kim Nerede?'yi (`memory_homes`) kurmak; çözümün yalnız soruyu çözdüğü çalıştırıcı akışını eklemek; veli ayarını, "Bugün" satırını ve gizlilik metinlerini pilot anahtarının arkasında hazırlamak; üç oyunun görsel partisini (110) yazmak; gerçek cihazda pilot gözlemini (B4) yapıp sonucuna göre koyu açmak ve 1.2.0 sürümünü hazırlamak (B5).

**Architecture:** Saf kurallar `scripts/core/memory_homes.gd`'dedir ve 2. planın çekirdek sözleşmesine uyar. Ev, çatı ve kapı `scenes/games/memory_homes/home_art.gd` ile çizilir (çatı biçimi her zaman kodla); oyun, kapanış, koy yuvası ve denetim sayfası aynı çizimi kullanır. Oyun sahnesi `PuzzleGame`'i genişletir ve `solves_per_step()` için `true` döner; `PuzzleRunner._reset_step()` soru bitince yardım düzeyini, yanlış sayacını ve çözüm durumunu sıfırlar. Yer değiştirme gösterimi 3. planın `demos` / `demo` düzeneğiyle gelir (kip `"swap"`). Veli metinlerinin hepsi `PuzzleConfig.visible(...)` kapısının arkasındadır; kapıyı tek bir PR açar.

**Tech Stack:** Godot 4.7.2, statik tipli GDScript, GUT. Yeni bağımlılık yok.

**Spec:** `docs/superpowers/specs/2026-12-22-bulmaca-koyu-design.md` (revizyon 4): §4.2–§4.5, §5.1 (Kim Nerede?), §6, §7, §8.1–§8.8, §9, §10.

**Bu plan 2. ve 3. planın üstüne kurulur:** `docs/superpowers/plans/2026-12-23-bulmaca-koyu-b2-kayik.md` ("2. plan") ve `…-b3a-kilim.md` ("3. plan"). İkisinin "verilenler" bölümleri bu planın tükettiği arayüzdür. Küp Kulesi (spec §9 B5'in öteki seçeneği) bu planda **yoktur**; B4 sonucuna göre ayrı spec ve plan ister.

---

## Başlama koşulu, kapılar ve PR sırası

**KAPI-1 ve KAPI-2 geçilmiş, 2. planın sekiz ve 3. planın dört PR'ı `main`'e birleşmiş olmalıdır.** Sonuç dosyaları: `docs/reviews/<tarih>-bulmaca-koyu-b0-b1-gozlem.md`, `docs/reviews/<tarih>-bulmaca-koyu-b2g.md`; ikisini de oku.

| PR | Dal | Görevler | İçerik |
|---|---|---|---|
| 0 | `feat/bulmaca-koyu-gosterim-kipi` | 0 | **Yalnız KAPI-1 satır 6 tetiklendiyse:** dosyada ikinci gösterim kipi, kipe göre gösterim |
| 1 | `feat/bulmaca-koyu-evler-cekirdek` | 1 | `MemoryHomes` çekirdeği |
| 2 | `content/bulmaca-koyu-evler` | 2, 3 | Üretici, 36 bulmaca, iki gösterim, 3 `tts_only` satır, çizim modülü, denetim sayfası |
| 3 | `feat/bulmaca-koyu-evler-oyun` | 4, 5, 6, 7 | Oyun sahnesi: bakma, kapanma, sorular, yer değiştirme, yardım, gösterimler |
| 4 | `feat/bulmaca-koyu-evler-koy` | 8, 9 | Çalıştırıcıda soru başına çözüm; mandal parçası, kapanış, koy yuvası |
| 5 | `feat/bulmaca-koyu-veli` | 10 | Veli ayarı, "Bugün" satırı, paneldeki gizlilik metni (hepsi kapının arkasında) |
| 6 | `docs/assets-110-bulmaca-koyu` | 11 | Parti dosyası 110, durum tablosu, koy paleti |
| 7 | `feat/assets-bulmaca-koyu` | 12 | Görsel adayları, Emrah'ın seçtikleri (**Emrah'ın "başla" sözünden sonra**) |
| 8 | `docs/bulmaca-koyu-b4` | 13 | Pilot gözlem paketi |
| **KAPI-3** | — | — | Emrah pilotu yapar, sonucu sohbette söyler. **Görev 14'ten önce hiçbir sürüm işi yapılmaz.** |
| 9 | `docs/bulmaca-koyu-b4-sonuc` | 14 | Pilot özeti ve KAPI-3 kararı |
| 10 | `feat/bulmaca-koyu-pilot-acik` | 15 | `PILOT_READY = true`, `PRIVACY.md`, ana spec |
| 11 | `chore/surum-1-2-0` | 16 | Sürüm 1.2.0 (kod 4), mağaza metinleri, sürüm notları |
| 12 | `docs/site-bulmaca-koyu` | 17 | Tanıtım sitesi (**iki mağazada yayından sonra**) |

Her PR `main`'den açılır, bir önceki birleştikten sonra başlar. PR'ları Emrah birleştirir. PR 5 ve 6, PR 4'ü beklemez (PR 1 birleştikten sonra açılabilir); PR 7, PR 6'yı ve Emrah'ın sözünü bekler. Pilot (KAPI-3) PR 4, 5 ve 7 birleştikten sonra yapılır; PR 7 gecikirse Emrah yer tutucularla pilot yapmaya karar verebilir (sorulur, varsayılmaz).

### KAPI-1 ve KAPI-2 bulgusuna bağlı işler

1. planın B1 tablosundaki satır numaralarıyla. Bulgu yoksa işaretli adım atlanır ve kutusu "uygulanmadı (bulgu yok)" notuyla işaretlenir.

| Kaynak | Bulgu | Bu planda değişen |
|---|---|---|
| B1 satır 1 (evler) | Evlerde çoğunluk "hayır" | **Görev 1–9 başlamaz.** Emrah'ın kararı beklenir. Oyun pilottan çıkarsa Görev 10 ve 16'daki oyun adları iki oyunla yazılır (adlar zaten yüklü oyunlardan üretilir), parti 110'dan 5., 11. ve 12. öğe çıkar, Görev 13'ün formundan "Kim Nerede?" bölümü silinir. |
| B1 satır 5 ya da 11 (evler) | Evlerde çoğunluk "2. gösterim" istedi ya da 1. sınıf çocuğu 2 evli denemeyi yardımsız bitiremedi | Görev 2 Step 4: taban gösterim verisine `"emphasis": true`; Görev 7'nin "vurgu" satırı. Satır 5'te ayrıca Emrah'a sorulur: Kim Nerede? yönergesi B4'ten önce kaydedilsin mi (karar planı durdurmaz). |
| B1 satır 6 | "Parçayı kur" çıkmış, 3. plan Görev 2 ve 9 yapılmamış | **Görev 0** bu planın ilk işidir. |
| B1 satır 8 | 5 ev, yer değiştirmeden zor geldi | Görev 2'de `STEP_KIND = [0, 1, 2, 4, 3, 5]`; Görev 1'de `MemoryHomes.STEPS`'in 4. ve 5. satırı yer değiştirir; aşağıda "(S8)" işaretli test değerleri kullanılır. Spec §5.1 basamak satırı aynı PR'da düzeltilir. |
| B1 satır 14 | Çocuklar güneş düğmesine kendiliğinden dokunmadı | Görev 4: `LOOK_RING_S = 0.0` (halka girdi açılır açılmaz bir kez kabarır). |
| B1 satır 12 | En az 2 çocuk ödül sordu | Görev 13'ün formunda 8. soru "özellikle bakılacak" diye işaretlenir. |
| B2g 5. soru | Cihaz sesi "H" | Görev 13'ten önce Emrah'a sorulur: 10 `tts_only` satır pilot öncesi kaydedilsin mi? "Evet" ise kayıt ayrı dalda (`feat/assets-bulmaca-ses`), Emrah'ın "başla" sözü ve onayıyla yapılır; bu plan onu beklemez, Görev 13 bekler. |
| B2g 1. soru | İki çocukta "H" (fener bulunmadı) | Görev 12'de 1. öğe (fener) ilk üretilir ve PR 7 onu beklemeden ayrı küçük PR olarak açılabilir. |

---

## Global Constraints

2. planın "Global Constraints" bölümü aynen geçerlidir (yeni konuşma kaydı yok, `PILOT_READY = false`, ders ilerlemesine yazılmaz, atıf satırı yok, tek `godot` süreci, tam paket her PR'dan önce, uygulama ağ isteği yapmaz). Bu plana özgü olanlar:

- **Öğrenme çıktısı kodu yok.** `outcomes` yazılmaz; hiçbir metin öğrenme, zekâ ya da yetenek artışı vaat etmez; BİLSEM anılmaz.
- **Süre baskısı yok.** Bakma evresi çocuk güneş düğmesine basana kadar sürer; hiçbir şey kendiliğinden kapanmaz. Veli ve mağaza metinlerinde "süre yok", "süre tutulmaz" **yazılmaz** (günlük süre sınırı koyda da işler); "Yarış yok, puan yok" yazılır.
- **Yeni `tts_only` satır: 3** (`vo.bulmaca.memory_homes.ad`, `.yonerge`, `.soru`); toplam 10, tavan 12. Hayvan başına satır, ipucu satırı, yer değiştirme satırı yoktur.
- **En çok 5 ev;** soru sayısı ≤ ev − 1; evler çatı **biçimiyle** ayrılır (renk ikinci ipucudur). Ekranda yazı, sayı, sayaç yok. Cevap **basışta** işlenir.
- **Yeni ses dosyası yok.** Efektler: `sfx.tap`, `sfx.toy_wood` (kapı), `sfx.toy_whoosh` (gece ve sabah geçişi), `sfx.correct`, `sfx.wrong` (çalıştırıcıdan), `sfx.toy_bell` (kapanış). Müzik: koyda ve oyunda `music.menu` sürer (2. plan); `music.bulmaca_koyu` yazılmaz. Parti 110'da ses öğesi yoktur.
- **Görsel üretimi Emrah'ın ayrı "başla" sözüyle başlar;** seçim ve onay Emrah'ındır; onaylanmayan görsel `assets/`'e girmez.
- **Dış adımlar Emrah'ındır:** mağaza gönderimi, beyan, onay kutuları, etiket atma, aşamalı yayın. Her biri ayrı onay ister; ajan hiçbirini yapmaz.
- **Çocuklara ait kişisel bilgi depoya yazılmaz.** Pilot özeti çocukları "Ç1 (6–7, 1. sınıf, okumuyor)" biçiminde anar; ad, okul, yer, aile bilgisi geçen söz yazılmaz.
- Ders adları büyük ve tam yazılır: Matematik, Türkçe, Hayat Bilgisi, Fen Bilimleri.
- Geçici çalışma klasörlerine hiçbir dosyadan başvurulmaz; gereken her sayı bu plandadır. Sayılar yazdığı gibidir; değiştirmek gerekiyorsa dur ve sor.

## Review Focus

Beş arıza durumu; her birinin testi sahibi olan görevde yazılır.

1. **Çözüm soruyu çözer ama ziyaret kilitlenir ya da kayıt yanlış yazılır.** Çalıştırıcı `SOLUTION`'da kalır, tutma bırakılmaz, 3. yanlıştan sonraki sorularda yanlışlar sayılmaz, çözüm ikinci kez gelince tur iki kez yazılır ya da "çözüm gösterildi" unutulup tur temiz yazılır. Test: `test_solution_button_solves_question_and_returns_to_playing`, `test_third_wrong_solves_question_then_wrongs_count_again`, `test_two_solutions_in_one_round_record_once`, `test_solution_round_is_never_clean` (Görev 8).
2. **Yer değiştirmeden sonra cevap yanlış hesaplanır.** Eski ev doğru sayılır, sorulanların ikisi de ya da hiçbiri yer değiştirendir, ayna türevi cevabı kaydırır, dosya üreticiden kayar. Test: `test_answers_follow_swap`, `test_exactly_one_asked_is_swapped`, `test_variant_rotates_cast_and_mirrors_odd` (Görev 1); `test_generator_matches_reference`, `test_file_matches_generator` (Görev 2); `test_stale_house_is_wrong_after_swap` (Görev 5).
3. **Süre baskısı sızar ya da süre sonu yarım kalır.** Bakma evresi kendiliğinden biter; süreyle zorlanan çözüm ilk soruda durur, bakma evresinde hiçbir şey yapmaz ya da basamağı düşürür. Test: `test_no_time_pressure_while_looking` (Görev 4); `test_forced_solution_solves_all_questions_and_is_not_recorded`, `test_forced_solution_while_looking` (Görev 8).
4. **Pilot kapalıyken veli metni sızar; açılınca gizlilik kopyaları ayrışır.** Yayın derlemesinde ayar, "Bugün" satırı ya da bulmaca sözü görünür; `PRIVACY.md`, panel ve inceleme notu farklı şey söyler; mağaza metni "süre yok" ya da fayda vaadi taşır. Test: `test_release_build_shows_no_puzzle_text` (Görev 10); `test_pilot_ready_and_privacy_copies_agree` (Görev 15); `test_store_texts_make_no_claims` (Görev 16).
5. **Ses kapalı ve hareket azaltılmışken bilgi kaybolur; hareketler üst üste biner.** Yer değiştirme ya da yanlış kapı yalnız hareketle anlatılır; yer değiştirme sürerken kapıya basılır; ipucu, süren hareketin üstüne biner. Test: `test_reduce_motion_swap_shows_arrow`, `test_no_input_during_swap` (Görev 5); `test_reduce_motion_wrong_shows_halo` (Görev 4); `test_hint_waits_for_running_motion` (Görev 6).

---

## Dosya yapısı

| Dosya | Sorumluluk | PR |
|---|---|---|
| `scripts/core/memory_homes.gd` | Basamak tablosu, cevap hesabı, eleme sayısı, doğrulama, türev | 1 |
| `scripts/core/puzzle_config.gd`, `puzzle_validator.gd` (değişir) | `GAMES`, `VARIANTS`, `CORES` | 2 |
| `tools/puzzles/memory_homes_gen.gd`, `make_memory_homes.gd`, `render_memory_homes.gd` | Üretici, dosya yazıcı, denetim sayfası | 2 |
| `content/puzzles/memory_homes.json` | 36 bulmaca + iki gösterim | 2 |
| `content/voice_lines.tr.json` (değişir) | 3 satır | 2 |
| `scenes/games/memory_homes/home_art.gd` | Çatı, ev, kapı, çalı çizimi | 2 |
| `docs/reviews/bulmaca-koyu-evler-bulmacalari.png` | 38 köy, hayvan havuzu ve karışan çiftler; tek sayfa | 2 |
| `scenes/games/memory_homes/memory_homes.gd`, `.tscn` | Oyun sahnesi | 3 |
| `scenes/games/puzzle_game.gd` (değişir) | `help_available()`, `show_help(0)` | 3 |
| `scripts/core/template_registry.gd` (değişir) | `memory_homes` kaydı | 3 |
| `scenes/ui/puzzle_runner.gd` (değişir) | `_reset_step`, `_on_hint_pressed`, mandal parçası | 4 |
| `scenes/components/peg_line.gd`, `scenes/ui/puzzle_outro.gd`, `scenes/ui/puzzle_cove.gd` (değişir) | Ev parçası, sabah kapanışı, yuva, kaide dokusu | 4 |
| `scenes/ui/parent_panel.gd`, `content/strings.tr.json` (değişir) | Ayar, "Bugün" satırı, gizlilik satırı | 5 |
| `asset-requests/110-bulmaca-koyu.md`, `asset-requests/README.md`, `docs/assets/style-guide.md` | Parti, durum, koy paleti | 6 |
| `docs/pilot/bulmaca-koyu-b4.md`, `docs/pilot/.gdignore` | Pilot protokolü ve formu | 8 |
| `docs/reviews/<tarih>-bulmaca-koyu-b4-pilot.md` | Pilot özeti, KAPI-3 kararı | 9 |
| `PRIVACY.md`, `docs/superpowers/specs/2026-10-04-bilgi-adasi-design.md`, `scripts/core/puzzle_config.gd` | Koyun açılması | 10 |
| `project.godot`, `export_presets.cfg`, `CHANGELOG.md`, `fastlane/metadata/**`, `docs/release/README.md` | Sürüm 1.2.0 | 11 |
| `site/index.html` | Tanıtım sitesi | 12 |
| `tools/ui_screenshots.gd`, `docs/qa-checklist.md` (değişir) | Çekimler, elle kontrol | 3, 4, 5, 11 |

Testler: `tests/unit/test_memory_homes.gd`, `test_memory_homes_gen.gd`, `test_memory_homes_content.gd`, `test_home_art.gd`; `tests/integration/test_play_memory_homes.gd`, `test_puzzle_runner_homes.gd`. Değişen: `tests/unit/test_puzzle_content.gd`, `test_puzzle_ladder.gd`, `test_release_metadata.gd`, `tests/integration/test_puzzle_cove.gd`, `test_puzzle_runner.gd`, `test_parent_flow.gd` (adı geçen satırlar).

## Görsel anahtarları (yer tutucu; parti 110 Görev 11'de)

| Anahtar | Ne | Yer tutucu |
|---|---|---|
| `item.bulmaca.koy_evler` | Koyda Kim Nerede? yuvasının figürü | Kodla: yan yana iki küçük ev (çatı 0 ve 1), kapılar kapalı |
| `item.bulmaca.ev` | Evin çatısız gövdesi (kapı boşluklu duvar) | `ClayStyle.IVORY` yuvarlak köşeli gövde, `ClayStyle.COCOA` kapı boşluğu |
| `item.bulmaca.kapi` | Kapı kanadı | `ClayStyle.CARAMEL` üstü yuvarlak kanat, `ClayStyle.COCOA` tokmak |
| `ui.day_night` | Güneşten aya düğmesinin simgesi | Kodla: sol yarısı sarı güneş, sağ yarısı lacivert zeminde hilal |
| `item.bulmaca.kaide` | Koy yuvalarının kil kaidesi | 2. planın elipsi (`ClayStyle.SAND`) |

**Çatılar, çalılar, düşünce balonu, yer değiştirme oku, mandal parçası her zaman kodla çizilir;** anahtarları yoktur (çatı biçimi bilgiyi taşır; balonda, denetim sayfasında ve kapanışta aynı biçim küçük boyda da okunmalıdır). Hayvanlar mevcut `item.hayvan.*` görselleridir. `tools/missing_assets.gd` bu 5 anahtarı parti 110'a kadar eksik gösterir; PR 3 ve 4 açıklamalarına yazılır.

---

## Ortak tanımlar

### Bulmaca verisi (`params`)

```json
{"mode": "swap",
 "roofs": [2, 4, 0, 3],
 "casts": [["kus", "at", "inek", "zurafa"], ["kedi", "horoz", "kaplumbaga", "tavsan"], ["kus", "kaplumbaga", "kirpi", "ayi"],
           ["zurafa", "ordek", "kaplumbaga", "fil"], ["fil", "kaplumbaga", "kus", "tavsan"], ["kaplumbaga", "zurafa", "tavsan", "horoz"]],
 "ask": [2, 1],
 "swap": [2, 3]}
```

- Ev sayısı `roofs.size()`'dır; evler soldan sağa `0 … n-1`. `roofs[i]` o evin çatısıdır: **0 sivri, 1 kubbe, 2 düz, 3 basamaklı, 4 çift tepe.**
- `casts[k][i]`, `k`. kadroda **başlangıçta** `i`. evdeki hayvandır (`item.hayvan.<ad>`). **Oynanan kadro her zaman `casts[0]`'dır;** türev kadroları döndürür (aşağıda). Bulmacada 6, gösterim verisinde 1 kadro vardır.
- `ask`, sorulacak hayvanların **başlangıç** ev sıralarıdır, soru sırasıyla. Doğru kapı dosyada yazmaz; `MemoryHomes.answers` hesaplar.
- `swap` yalnız `mode == "swap"` iken vardır: kapılar kapandıktan sonra bu iki evin hayvanları yer değiştirir. **Sorulanlardan tam biri bu iki evden birindedir.**
- Yalnız gösterim verisinde: `emphasis` (KAPI-1'e bağlı).

**Basamaklar** (`MemoryHomes.STEPS`; "(S8)": KAPI-1 satır 8'de 4. ve 5. satır yer değiştirir):

| Basamak | Ev | Soru | Yer değiştirme | Hiç hatırlamadan temiz |
|---|---|---|---|---|
| 1 | 2 | 1 | yok | 1/2 |
| 2 | 3 | 2 | yok | 1/6 |
| 3 | 4 | 2 | yok | 1/12 |
| 4 | 5 | 3 | yok | 1/60 |
| 5 | 4 | 2 | var | 1/12 |
| 6 | 5 | 3 | var | 1/60 |

**Hayvan havuzu** (`MemoryHomes.POOL`, 12 hayvan, hepsinin görseli `assets/images/items/hayvan/` altında vardır): `at, ayi, fil, horoz, inek, kaplumbaga, kedi, kirpi, kus, ordek, tavsan, zurafa`.

**Karışan çiftler** (`MemoryHomes.CONFUSABLE`; aynı kadroda birlikte bulunmaz; havuz dışındaki hayvanlar da listededir ki havuz büyürse kural hazır olsun): `civciv–ordek, civciv–kus, kus–ordek, kedi–kopek, tavuk–horoz, fare–ayi, kus–horoz, ordek–horoz, at–ayi, at–kopek, tavsan–tavuk, fare–fil, civciv–tavuk`. Havuz ve bu liste Görev 3'ün denetim sayfasında Emrah'a gösterilir; Emrah bir çift ekler ya da bir hayvanı çıkarırsa üretici yeniden çalıştırılır ve Görev 2'nin başvuru değerleri güncellenir.

### Ekran yerleşimi (oyun alanı 1920×1080)

| Öğe | Dikdörtgen |
|---|---|
| Ev (çatı 130 + gövde 230) | 260×360; `y = 330`; `x = 1080 − (n·260 + (n−1)·40) / 2 + i·300` |
| Ev sırası, `n = 2 … 5` | ilk evin `x`'i: `800, 650, 500, 350`; 5 evde son evin sağ kenarı 1810 |
| Kapı (ev içi koordinat) | `Rect2(55, 170, 150, 190)`; kapıdaki hayvan 140×140, kapı boşluğunda ortalı |
| Çalı şeridi | `Rect2(330, 700, 1500, 110)` |
| Düşünce balonu | `Rect2(290, 820, 380, 230)`; hayvan `Rect2(315, 845, 180, 180)`; çatı simgesi `Rect2(515, 875, 130, 120)` |
| Güneşten aya düğmesi | `Rect2(1630, 850, 180, 180)` |

**Dokunma hedefi evin bütünüdür** (260×360), kapı değil. Kaçınılanlar 3. planın "Ekran yerleşimi" bölümündeki gibidir (Bilge `x 16–266`, ipucu düğmesi `x 77–205`, üst çubuk `y ≤ 160`, altyazı bandı `y ≤ 200`); bu oyunun bütün öğeleri `x ≥ 290`, `y ≥ 330`'dadır. 20:9 ve 4:3 denetimi Görev 9'un testindedir.

### Hesap: şansla ve tek ipucuyla temiz oranı

Kesin hesap (kesirler), seçilen 36 bulmacanın her birinde aynıdır:

| Basamak | Rastgele dokunan | Yalnız yer değiştirmeyi izleyen | Gündüzü ezberleyip değişimi izlemeyen | Tek bir evi hatırlayan |
|---|---|---|---|---|
| 1 | 1/2 | — | 1 | 1 |
| 2 | 1/6 | — | 1 | 1/2 |
| 3 | 1/12 | — | 1 | 1/4 |
| 4 | 1/60 | — | 1 | 1/15 |
| 5 | 1/12 | **1/2** | **0** | — |
| 6 | 1/60 | **1/6** | **0** | — |

- "Rastgele dokunan": kapalı kapılardan eşit olasılıkla seçer; cevaplanan kapı açık kaldığı için payda her soruda bir azalır.
- "Yalnız yer değiştirmeyi izleyen": gündüz hiç bakmaz, yalnız iki hayvanın **son** evini bilir; öteki soruda o iki ev dışındaki kapalı kapılardan seçer. 5. basamakta yarı yarıya temiz çıkar: kural gereği (4 ev, 2 soru, sorulanlardan biri yer değiştiren) öteki hayvan kalan iki evden birindedir. Art arda üç temiz olasılığı 1/8'dir; 6. basamakta 1/216. Spec'in basamak tanımı değiştirilmeden düşürülemez; **B4'te bakılır** (Görev 13, soru 4) ve Emrah'a bildirilir.
- "Değişimi izlemeyen": sorulanlardan tam biri yer değiştiren olduğu için hiçbir zaman temiz çıkmaz; kural amacına ulaşıyor.

---

## Görev 0: İkinci gösterim kipi (PR 0) — yalnız KAPI-1 satır 6 tetiklendiyse

**Dal:** `feat/bulmaca-koyu-gosterim-kipi`

3. planın **Görev 2** ("Dosyada ikinci gösterim kipi") ve **Görev 9** ("`PuzzleRunner`'da kipe göre gösterim") o dosyadaki metinleriyle, şu değişikliklerle uygulanır:

| 3. plandaki | Burada |
|---|---|
| kip adı `"build"` | `"swap"` |
| Görev 2 testlerinde `demos` taşıyan örnek dosya (kilim) | Kayık dosyasının kopyasına eklenen `"demos": {"swap": {"voice": …, "params": <kayık gösterim tahtası>}}` ve bir bulmacaya `"demo": "swap"` (düzenek oyundan bağımsızdır; `memory_homes` içeriği henüz yoktur) |
| Görev 9 testleri (`test_puzzle_runner_rug.gd`, oyun `matrix_rug`, basamak 4 → 5) | Bu planın Görev 8'indeki `test_swap_demo_inserted_when_step_reaches_five` ve üç kardeşi; **Görev 0'da yalnız Görev 2'nin birim testleri ve çalıştırıcı kodu yazılır**, bütünleşik testler Görev 8'de `memory_homes` içeriğiyle koşar |

- [ ] **Step 1:** 3. plan Görev 2'nin testlerini yukarıdaki örnekle yaz → FAIL. **Step 2:** Görev 2 ve Görev 9'un kodunu uygula → PASS; `test_slide_boat_file_still_valid_without_demos` geçer. **Step 3:** Tam paket, commit (`feat(bulmaca): dosyada ikinci gösterim kipi ve kipe göre gösterim`), PR.

Satır 6 tetiklenmediyse bu görev atlanır; düzenek 3. planla gelmiştir.

---

## Görev 1: `MemoryHomes` çekirdeği (PR 1)

**Dal:** `feat/bulmaca-koyu-evler-cekirdek`

**Files:**
- Create: `scripts/core/memory_homes.gd`
- Test: `tests/unit/test_memory_homes.gd`

**Interfaces (Produces):**

```gdscript
class_name MemoryHomes
const STEPS: Array[Dictionary] = [
	{"houses": 2, "asks": 1, "swap": false}, {"houses": 3, "asks": 2, "swap": false}, {"houses": 4, "asks": 2, "swap": false},
	{"houses": 5, "asks": 3, "swap": false}, {"houses": 4, "asks": 2, "swap": true}, {"houses": 5, "asks": 3, "swap": true}]
const ROOF_COUNT: int = 5
const CAST_COUNT: int = 6
const POOL: PackedStringArray = ["at", "ayi", "fil", "horoz", "inek", "kaplumbaga", "kedi", "kirpi", "kus", "ordek", "tavsan", "zurafa"]
const CONFUSABLE: Array = [["civciv", "ordek"], ["civciv", "kus"], ["kus", "ordek"], ["kedi", "kopek"], ["tavuk", "horoz"], ["fare", "ayi"],
	["kus", "horoz"], ["ordek", "horoz"], ["at", "ayi"], ["at", "kopek"], ["tavsan", "tavuk"], ["fare", "fil"], ["civciv", "tavuk"]]
static func houses(params: Dictionary) -> int
static func is_swap(params: Dictionary) -> bool
static func cast(params: Dictionary) -> PackedStringArray            # casts[0]
static func home_of(params: Dictionary, start: int) -> int           # başlangıçta `start`. evdeki hayvanın soru anındaki evi
static func animal_at(params: Dictionary, house: int) -> String      # soru anında o evdeki hayvan (casts[0]'dan)
static func answers(params: Dictionary) -> Array[int]                # ask sırasıyla doğru kapılar
static func asked_moved(params: Dictionary, q: int) -> bool          # q. soruda sorulan hayvan yer değiştirdi mi
static func eliminate_count(candidates: int) -> int
static func confusable(animals: PackedStringArray) -> bool
static func validate_structure(params: Dictionary) -> Array[String]
static func validate(params: Dictionary, step: int) -> Array[String]
static func validate_demo(params: Dictionary) -> Array[String]
static func variant(params: Dictionary, v: int) -> Dictionary
static func canonical(params: Dictionary) -> String
```

**Kurallar (gövdeyi belirleyenler):**
- **`home_of`:** `swap` yoksa `start`; `start == swap[0]` ise `swap[1]`, `start == swap[1]` ise `swap[0]`, yoksa `start`. `answers` = `ask`'ın her öğesi için `home_of`. `animal_at(house)` = `cast[home_of(house)]` (yer değiştirme kendi tersidir).
- **`eliminate_count(c)`:** `c <= 0` → 0; `c == 1` → 1; yoksa `mini((c + 1) / 2, c - 1)` (yarısı, yukarı yuvarlanır; en az bir yanlış kapı kalır). Değerler: `0, 1, 1, 2, 2` (`c = 0 … 4`).
- **`validate_structure` kodları** (ilk ikisi tek başına döner): `bad_mode` (`"base"` ya da `"swap"` değil); `bad_roofs` (dizi değil, boyu 2–5 değil, değer `0 … ROOF_COUNT-1` değil, tekrar var); `bad_casts` (dizi değil, boş, bir kadronun boyu ev sayısı değil, kadroda tekrar, `POOL` dışı ad); `confusable` (bir kadroda karışan çift); `bad_ask` (boş, tekrar, alan dışı, boyu `> ev − 1`); `bad_swap` (`swap` kipinde iki farklı geçerli ev değil; `base` kipinde `swap` anahtarı var); `swap_ask` (`swap` kipinde sorulanlardan yer değiştiren sayısı 1 değil).
- **`validate(params, step)`:** yapı kodları + `step_shape` (ev sayısı, soru sayısı ya da kip `STEPS[step - 1]`'e uymuyor); `cast_count` (kadro sayısı `CAST_COUNT` değil); `cast_twin` (iki kadronun hayvan kümesi aynı); `ask_order` (3 soruda cevap evleri soldan sağa ya da sağdan sola sıralı: balondaki sıra ev sırasını vermesin).
- **`validate_demo`:** yapı kodları + `demo_shape`: tek kadro; `base` kipinde 2 ev, 1 soru; `swap` kipinde 3 ev, 1 soru ve sorulan hayvan yer değiştiren.
- **`variant(params, v)`:** kadrolar `v` kadar döner (`casts[i] = eski casts[(i + v) % kadro sayısı]`). `v` tek ise ev sırası **aynalanır:** `roofs` ve her kadro ters çevrilir, `ask`'ın her öğesi `n − 1 − a`, `swap` `[n − 1 − b, n − 1 − a]` sıralı olur. Başka hiçbir şey değişmez. (Gösterim verisine türev uygulanmaz.)
- **`canonical`:** tek biçimin anahtarı: ev sayısı + kipin ilk harfi (`b` / `s`) + çatı rakamları + `|` + sıralı `swap` rakamları (yoksa boş) + `|` + `ask` rakamları. `canonical` = bu anahtar ile aynalanmış biçimin anahtarından dizgi sırasıyla küçüğü. Kadrolar anahtara girmez (ad değişimi aynı bulmacadır).

- [ ] **Step 1: Testleri yaz**

```gdscript
# tests/unit/test_memory_homes.gd
extends GutTest

const S1: Dictionary = {"mode": "base", "roofs": [4, 3], "casts": [["ordek", "kaplumbaga"], ["at", "horoz"], ["kirpi", "zurafa"], ["kaplumbaga", "horoz"], ["ordek", "kirpi"], ["zurafa", "kaplumbaga"]], "ask": [1]}
const S2: Dictionary = {"mode": "base", "roofs": [0, 2, 1], "casts": [["fil", "at", "inek"], ["kirpi", "zurafa", "kedi"], ["ordek", "ayi", "kaplumbaga"], ["kus", "ayi", "kirpi"], ["kus", "kirpi", "kaplumbaga"], ["at", "kirpi", "kus"]], "ask": [2, 1]}
const S4: Dictionary = {"mode": "base", "roofs": [0, 3, 4, 2, 1], "casts": [["zurafa", "horoz", "fil", "kirpi", "inek"], ["ordek", "fil", "ayi", "kirpi", "zurafa"], ["kaplumbaga", "ayi", "kus", "zurafa", "kedi"], ["zurafa", "kedi", "ordek", "ayi", "inek"], ["kedi", "kus", "kaplumbaga", "at", "zurafa"], ["kirpi", "ayi", "zurafa", "kedi", "kus"]], "ask": [2, 4, 0]}
const S5: Dictionary = {"mode": "swap", "roofs": [2, 4, 0, 3], "casts": [["kus", "at", "inek", "zurafa"], ["kedi", "horoz", "kaplumbaga", "tavsan"], ["kus", "kaplumbaga", "kirpi", "ayi"], ["zurafa", "ordek", "kaplumbaga", "fil"], ["fil", "kaplumbaga", "kus", "tavsan"], ["kaplumbaga", "zurafa", "tavsan", "horoz"]], "ask": [2, 1], "swap": [2, 3]}
const S6: Dictionary = {"mode": "swap", "roofs": [0, 1, 2, 3, 4], "casts": [["ayi", "inek", "tavsan", "kedi", "kaplumbaga"], ["ordek", "zurafa", "inek", "tavsan", "ayi"], ["kaplumbaga", "horoz", "ayi", "zurafa", "tavsan"], ["zurafa", "kirpi", "horoz", "at", "tavsan"], ["kedi", "zurafa", "horoz", "kirpi", "fil"], ["ordek", "zurafa", "kedi", "at", "kirpi"]], "ask": [1, 0, 3], "swap": [1, 4]}
const DEMO_BASE: Dictionary = {"mode": "base", "roofs": [0, 1], "casts": [["tavsan", "ayi"]], "ask": [0]}
const DEMO_SWAP: Dictionary = {"mode": "swap", "roofs": [2, 0, 3], "casts": [["kedi", "fil", "kaplumbaga"]], "swap": [0, 2], "ask": [0]}

func _with(p: Dictionary, key: String, value: Variant) -> Dictionary:
	var d: Dictionary = p.duplicate(true)
	d[key] = value
	return d

func _no(codes: Array[String]) -> void:
	assert_eq(codes, [] as Array[String])

func test_step_table() -> void:
	assert_eq(MemoryHomes.STEPS.size(), 6)
	for s: Dictionary in MemoryHomes.STEPS:
		assert_true(int(s["houses"]) <= 5 and int(s["asks"]) <= int(s["houses"]) - 1)
	assert_eq([MemoryHomes.STEPS[4]["houses"], MemoryHomes.STEPS[4]["swap"]], [4, true])   # (S8): STEPS[3]

func test_answers_follow_swap() -> void:
	assert_eq(MemoryHomes.answers(S4), [2, 4, 0] as Array[int])
	assert_eq(MemoryHomes.answers(S5), [3, 1] as Array[int], "2. evdeki hayvan 3. eve geçti")
	assert_eq(MemoryHomes.answers(S6), [4, 0, 3] as Array[int])
	assert_eq([MemoryHomes.animal_at(S5, 0), MemoryHomes.animal_at(S5, 2), MemoryHomes.animal_at(S5, 3)], ["kus", "zurafa", "inek"])
	assert_eq([MemoryHomes.asked_moved(S5, 0), MemoryHomes.asked_moved(S5, 1)], [true, false])
	assert_false(MemoryHomes.asked_moved(S4, 0))

func test_exactly_one_asked_is_swapped() -> void:
	assert_eq(MemoryHomes.validate_structure(_with(S5, "ask", [2, 3])), ["swap_ask"] as Array[String], "ikisi de yer değiştiren")
	assert_eq(MemoryHomes.validate_structure(_with(S5, "ask", [0, 1])), ["swap_ask"] as Array[String], "hiçbiri yer değiştiren değil")
	_no(MemoryHomes.validate_structure(S5))

func test_structure_codes() -> void:
	assert_eq(MemoryHomes.validate_structure({"mode": "x"}), ["bad_mode"] as Array[String])
	assert_eq(MemoryHomes.validate_structure(_with(S2, "roofs", [0, 0, 1])), ["bad_roofs"] as Array[String])
	assert_eq(MemoryHomes.validate_structure(_with(S2, "roofs", [0, 1, 2, 3, 4, 0])), ["bad_roofs"] as Array[String], "en çok 5 ev")
	assert_true(MemoryHomes.validate_structure(_with(S1, "casts", [["tilki", "kedi"]])).has("bad_casts"), "havuz dışı")
	assert_true(MemoryHomes.validate_structure(_with(S1, "casts", [["kus", "ordek"]])).has("confusable"))
	assert_true(MemoryHomes.validate_structure(_with(S1, "casts", [["at", "ayi"]])).has("confusable"))
	assert_eq(MemoryHomes.validate_structure(_with(S2, "ask", [0, 1, 2])), ["bad_ask"] as Array[String], "soru sayısı en çok ev - 1")
	assert_eq(MemoryHomes.validate_structure(_with(S2, "swap", [0, 1])), ["bad_swap"] as Array[String], "base kipinde swap olmaz")
	assert_true(MemoryHomes.validate_structure(_with(S5, "swap", [2, 2])).has("bad_swap"))

func test_validate_step() -> void:
	_no(MemoryHomes.validate(S1, 1))
	_no(MemoryHomes.validate(S4, 4))      # (S8): 5
	_no(MemoryHomes.validate(S5, 5))      # (S8): 4
	_no(MemoryHomes.validate(S6, 6))
	assert_eq(MemoryHomes.validate(S4, 3), ["step_shape"] as Array[String])
	assert_eq(MemoryHomes.validate(S5, 3), ["step_shape"] as Array[String], "ev ve soru sayısı uysa da kip uymuyor")
	assert_eq(MemoryHomes.validate(_with(S4, "ask", [0, 2, 4]), 4), ["ask_order"] as Array[String])
	assert_eq(MemoryHomes.validate(_with(S1, "casts", (S1["casts"] as Array).slice(0, 5)), 1), ["cast_count"] as Array[String])
	var twin: Array = (S1["casts"] as Array).duplicate(true)
	twin[5] = ["kaplumbaga", "ordek"]
	assert_eq(MemoryHomes.validate(_with(S1, "casts", twin), 1), ["cast_twin"] as Array[String])

func test_validate_demo() -> void:
	_no(MemoryHomes.validate_demo(DEMO_BASE))
	_no(MemoryHomes.validate_demo(DEMO_SWAP))
	assert_eq(MemoryHomes.validate_demo(S1), ["demo_shape"] as Array[String], "gösterimde tek kadro")
	assert_eq(MemoryHomes.validate_demo(_with(DEMO_SWAP, "ask", [1])), ["swap_ask", "demo_shape"] as Array[String])

func test_variant_rotates_cast_and_mirrors_odd() -> void:
	var v1: Dictionary = MemoryHomes.variant(S5, 1)
	assert_eq([v1["roofs"], v1["ask"], v1["swap"]], [[3, 0, 4, 2], [1, 2], [0, 1]])
	assert_eq(MemoryHomes.cast(v1), PackedStringArray(["tavsan", "kaplumbaga", "horoz", "kedi"]))
	assert_eq(MemoryHomes.answers(v1), [0, 2] as Array[int], "ayna cevabı da aynalar: 3 -> 0, 1 -> 2")
	var v2: Dictionary = MemoryHomes.variant(S5, 2)
	assert_eq([v2["roofs"], v2["ask"], v2["swap"]], [S5["roofs"], S5["ask"], S5["swap"]], "çift türev aynalamaz")
	assert_eq(MemoryHomes.cast(v2), PackedStringArray(["kus", "kaplumbaga", "kirpi", "ayi"]))
	assert_eq(MemoryHomes.cast(MemoryHomes.variant(S1, 1)), PackedStringArray(["horoz", "at"]))
	assert_eq(MemoryHomes.variant(S5, 0), S5)

func test_canonical() -> void:
	assert_eq(MemoryHomes.canonical(S1), "2b34||0")
	assert_eq(MemoryHomes.canonical(S2), "3b021||21")
	assert_eq(MemoryHomes.canonical(S4), "5b03421||240")
	assert_eq(MemoryHomes.canonical(S5), "4s2403|23|21")
	assert_eq(MemoryHomes.canonical(S6), "5s01234|14|103")
	assert_eq([MemoryHomes.canonical(DEMO_BASE), MemoryHomes.canonical(DEMO_SWAP)], ["2b01||0", "3s203|02|0"])

func test_variants_keep_canonical_and_validity() -> void:
	var steps: Dictionary = {1: S1, 2: S2, 4: S4, 5: S5, 6: S6}      # (S8): {1: S1, 2: S2, 5: S4, 4: S5, 6: S6}
	for step: int in steps:
		for v: int in 6:
			var q: Dictionary = MemoryHomes.variant(steps[step], v)
			_no(MemoryHomes.validate(q, step))
			assert_eq(MemoryHomes.canonical(q), MemoryHomes.canonical(steps[step]))

func test_eliminate_count() -> void:
	var got: Array[int] = []
	for c: int in 5:
		got.append(MemoryHomes.eliminate_count(c))
	assert_eq(got, [0, 1, 1, 2, 2] as Array[int])
```

- [ ] **Step 2: Çalıştır** → FAIL (`MemoryHomes` yok).

```bash
godot --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_memory_homes.gd -gexit
```

- [ ] **Step 3: `scripts/core/memory_homes.gd`'yi yaz** (yukarıdaki imzalar ve kurallar; sahnesiz, statik).
- [ ] **Step 4: Çalıştır** → PASS.
- [ ] **Step 5: Tam paket, commit, PR** — `feat(bulmaca): Kim Nerede? çekirdeği (cevap hesabı, doğrulama, türev)`.

---

## Görev 2: Üretici, 36 bulmaca, iki gösterim, 3 satır (PR 2)

**Dal:** `content/bulmaca-koyu-evler`

**Files:**
- Create: `tools/puzzles/memory_homes_gen.gd`, `tools/puzzles/make_memory_homes.gd`, `content/puzzles/memory_homes.json`
- Modify: `scripts/core/puzzle_config.gd` (`GAMES`'e `"memory_homes"`, `VARIANTS["memory_homes"] = 6`), `scripts/core/puzzle_validator.gd` (`CORES["memory_homes"]`), `content/voice_lines.tr.json`, `tests/unit/test_puzzle_content.gd`, `tests/integration/test_puzzle_cove.gd`
- Test: `tests/unit/test_memory_homes_gen.gd`, `tests/unit/test_memory_homes_content.gd`

**Interfaces (Produces):**

```gdscript
# tools/puzzles/memory_homes_gen.gd  (sahnesiz, statik; class_name yok, preload ile kullanılır)
const SEED: int = 20270104
const TRIES: int = 500
const STEP_KIND: Array[int] = [0, 1, 2, 3, 4, 5]          # (S8): [0, 1, 2, 4, 3, 5]
const KINDS: Array[Dictionary] = [                        # spec sırası; tohum türe bağlıdır, basamağa değil
	{"houses": 2, "asks": 1, "swap": false}, {"houses": 3, "asks": 2, "swap": false}, {"houses": 4, "asks": 2, "swap": false},
	{"houses": 5, "asks": 3, "swap": false}, {"houses": 4, "asks": 2, "swap": true}, {"houses": 5, "asks": 3, "swap": true}]
const VOICE: String = "vo.bulmaca.memory_homes.yonerge"
const DEMO_BASE: Dictionary = {"mode": "base", "roofs": [0, 1], "casts": [["tavsan", "ayi"]], "ask": [0]}
const DEMO_SWAP: Dictionary = {"mode": "swap", "roofs": [2, 0, 3], "casts": [["kedi", "fil", "kaplumbaga"]], "swap": [0, 2], "ask": [0]}
static func lcg_next(state: Array[int], n: int) -> int          # 2. plan Görev 6'daki gövdeyle aynı
static func structures(kind: int) -> Array[Dictionary]          # her öğe {"ask": [...], "swap": [a, b] ya da null}
static func pick_structures(kind: int, state: Array[int]) -> Array[Dictionary]   # 6 yapı
static func build_kind(kind: int, seen: Dictionary) -> Array[Dictionary]         # 6 params; seen kanonik anahtar kümesi
static func last_state(kind: int) -> int                        # build_kind bittiğinde üretecin durumu (test için)
static func build() -> Dictionary                               # dosyanın tamamı
```

**Dosya biçimi:** 3. planın biçimi. `"demo"` taban gösterimdir; `"demos": {"swap": {"voice": VOICE, "params": DEMO_SWAP}}`; yer değiştirmeli basamakların (5 ve 6; S8'de 4 ve 6) her bulmacası `"demo": "swap"` taşır. Kimlik `bulmaca.memory_homes.s<basamak>.p<01–06>`. `outcomes` alanı yoktur. Dosya 2. planın `make_slide_boat.gd`'si gibi yazılır.

### Üreticinin kuralı (aynen uygulanır)

Rastgelelik yalnız `lcg_next`'ten gelir. Her tür (`kind = 0 … 5`) kendi üreteciyle çalışır: `state = [(SEED + kind + 1) & 0x7fffffff]`. Görülen kanonik anahtarlar kümesi `canonical(DEMO_BASE)` ve `canonical(DEMO_SWAP)` ile başlar ve türler arasında ortaktır. Türler `0`'dan `5`'e sırayla kurulur.

**1. `structures(kind)`** (sabit sıra): yer değiştirme yoksa çift `null`; varsa `(a, b)`, `a < b`, sözlük sırasıyla. Her çift için `ask`, `0 … n-1`'in `q` öğeli sıralı seçimleri (permütasyon), sözlük sırasıyla. Atılanlar: yer değiştirmede sorulanlardan yer değiştiren sayısı 1 olmayanlar; `q == 3` iken cevap evleri artan ya da azalan sırada olanlar. Sayılar: `2, 6, 12, 40, 48, 240`.

**2. `pick_structures(kind, state)`:** `TRIES` kez dene:
- `order` = yapı listesi (yapı sayısı 6'dan azsa liste `ceil(6 / sayı)` kez art arda eklenir). Sondan başa karıştır: `i = boy-1 … 1` için `j = lcg_next(state, i + 1)`, `order[i]` ile `order[j]` yer değiştirir.
- `order`'ı sırayla gez; bir yapı şu koşulların hepsini sağlıyorsa seçilir, 6'ya ulaşınca gezme biter:
  - **ilk cevabın evi** o evde `ceil(6 / n)`'den az kez seçilmiş;
  - yapının her cevap evi için **toplam cevap sayısı** `ceil(6·q / n)`'yi aşmıyor;
  - toplam yapı sayısı ≥ 6 ise aynı yapı daha önce seçilmemiş; ayna sınıfı sayısı ≥ 6 ise aynası da seçilmemiş (ayna: `ask → n-1-a`, çift → sıralı `n-1-x`);
  - yer değiştirmede: yer değiştiren hayvanın **soru sırası** o sırada `6 / q`'dan az kez seçilmiş (2 soruda 3'er, 3 soruda 2'şer) ve **aynı çift** daha önce seçilmemiş.
- 6 yapı seçildiyse ve her ev en az `6 / n` (tam sayı bölme) kez ilk cevap olduysa dön; değilse sonraki deneme (üreteç kaldığı yerden sürer).

**3. Çatılar:** seçilen her yapı için, sırayla: `perm = [0, 1, 2, 3, 4]`; `a = 0 … n-1` için `j = a + lcg_next(state, 5 - a)`, `perm[a]` ile `perm[j]` yer değiştirir; `roofs = perm[0 … n-1]`. `canonical` görülmüşse yeniden çek (en çok `TRIES`); değilse kümeye ekle.

**4. Kadrolar** (oynanış sırasıyla: dışta `v = 0 … 5`, içte bulmaca `0 … 5`): `prev` başlangıçta o kipin gösterim kadrosunun hayvan kümesidir (`DEMO_BASE` ya da `DEMO_SWAP`). Her kadro için çek: `perm = [0 … 11]`; `a = 0 … n-1` için `j = a + lcg_next(state, 12 - a)`, yer değiştir; kadro `POOL[perm[0 … n-1]]`. Çekiliş yapıldıktan **sonra** elenir: karışan çift var; `prev` ile ortak hayvan var; aynı bulmacanın önceki bir kadrosuyla aynı küme. Kabul edilen kadro bulmacaya eklenir ve `prev` olur. Böylece bir basamağın oynanış sırasında (`p01#0 … p06#0, p01#1 …`) art arda gelen iki bulmacada ortak hayvan olmaz ve gösterimden sonraki ilk bulmaca gösterimin hayvanlarını taşımaz.

**5. `build()`:** basamak `s`, `KINDS[STEP_KIND[s - 1]]` türünün 6 bulmacasını `p01 … p06` adıyla alır.

**Bilinen sınır:** basamak değişirken (örneğin `s3.p03`'ten `s4.p01`'e) iki bulmacanın ortak hayvanı olabilir (60 olası geçişin 48'inde var). Durağan dosyayla giderilemez; B4'te karışıklık görülürse (Görev 14, satır 3) çalışma anında kadro seçimi ayrı iş olarak açılır.

### Hesap: kural her türde 6 bulmaca veriyor

Aynı kural Python'da bire bir uygulanarak çalıştırıldı (`SEED = 20270104`):

| Tür | Ev, soru | Yapı / ayna sınıfı | Yapı denemesi | Kadro çekilişi | Üretecin son durumu | İlk cevabın evi (0 … n-1) | Bütün cevapların evi |
|---|---|---|---|---|---|---|---|
| 0 | 2, 1 | 2 / 1 | 1 | 50 | 870734024 | 3, 3 | 3, 3 |
| 1 | 3, 2 | 6 / 3 | 1 | 101 | 1699257236 | 2, 2, 2 | 4, 4, 4 |
| 2 | 4, 2 | 12 / 6 | 1 | 442 | 315060174 | 1, 1, 2, 2 | 3, 3, 3, 3 |
| 3 | 5, 3 | 40 / 20 | 3 | 3930 | 1774173649 | 1, 2, 1, 1, 1 | 4, 4, 4, 3, 3 |
| 4 | 4, 2, değişim | 48 / 24 | 7 | 245 | 1106752238 | 1, 1, 2, 2 | 3, 3, 3, 3 |
| 5 | 5, 3, değişim | 240 / 120 | 3 | 5638 | 1617447927 | 1, 2, 1, 1, 1 | 3, 3, 4, 4, 4 |

Seçilen bulmacalar (çatılar; sorulan evler; yer değiştiren çift):

| Tür | p01 | p02 | p03 | p04 | p05 | p06 |
|---|---|---|---|---|---|---|
| 0 | `[4,3]` `[1]` | `[4,2]` `[0]` | `[1,4]` `[1]` | `[2,1]` `[0]` | `[3,2]` `[1]` | `[2,0]` `[0]` |
| 1 | `[0,2,1]` `[2,1]` | `[2,0,1]` `[2,0]` | `[4,3,1]` `[0,1]` | `[4,0,2]` `[1,0]` | `[2,0,1]` `[0,2]` | `[2,3,0]` `[1,2]` |
| 2 | `[0,1,4,2]` `[2,3]` | `[3,1,4,2]` `[0,1]` | `[4,0,1,3]` `[2,0]` | `[2,0,3,4]` `[3,0]` | `[1,2,4,0]` `[3,1]` | `[0,1,2,3]` `[1,2]` |
| 3 | `[0,3,4,2,1]` `[2,4,0]` | `[3,0,4,1,2]` `[1,0,2]` | `[2,4,0,1,3]` `[1,4,0]` | `[3,2,4,0,1]` `[3,1,2]` | `[3,1,4,2,0]` `[0,3,1]` | `[1,2,3,4,0]` `[4,2,3]` |
| 4 | `[2,4,0,3]` `[2,1]` `(2,3)` | `[3,0,1,2]` `[0,2]` `(0,3)` | `[3,2,1,0]` `[2,1]` `(0,1)` | `[4,3,1,0]` `[1,3]` `(1,2)` | `[0,3,4,2]` `[0,3]` `(1,3)` | `[3,2,1,4]` `[1,2]` `(0,2)` |
| 5 | `[0,2,1,4,3]` `[2,0,3]` `(0,1)` | `[3,0,4,2,1]` `[1,4,2]` `(3,4)` | `[4,0,2,1,3]` `[3,4,1]` `(1,2)` | `[1,4,2,0,3]` `[1,0,2]` `(2,4)` | `[0,2,3,4,1]` `[3,4,2]` `(0,3)` | `[0,1,2,3,4]` `[1,0,3]` `(1,4)` |

Tür 4'te altı çiftin altısı da birer kez kullanılır; yer değiştiren hayvan üç bulmacada ilk, üçünde ikinci sorudur. Hayvan kullanımı (216 kadro yerinde): en az `kus` 49, en çok `kirpi` ve `zurafa` 81 (kuş, ördek ve horoz birbirini dışladığı için az çıkar). 36 kanonik anahtar birbirinden ve iki gösterimden farklıdır; her bulmacanın 6 türevi geçerlidir ve aynı anahtarı verir.

**Ses satırları (`content/voice_lines.tr.json`, üçü de `"tts_only": true`):**

| Anahtar | Metin |
|---|---|
| `vo.bulmaca.memory_homes.ad` | `Kim Nerede?` |
| `vo.bulmaca.memory_homes.yonerge` | `Hayvanlara iyi bak. Hazır olunca güneşe dokun.` |
| `vo.bulmaca.memory_homes.soru` | `Bu hangi evde?` |

- [ ] **Step 1: Testleri yaz**

```gdscript
# tests/unit/test_memory_homes_gen.gd
extends GutTest
const Gen: GDScript = preload("res://tools/puzzles/memory_homes_gen.gd")

func test_lcg_matches_reference() -> void:
	var st: Array[int] = [20270105]
	var got: Array[int] = []
	for i: int in 8:
		got.append(Gen.lcg_next(st, 10))
	assert_eq(got, [4, 6, 5, 6, 2, 9, 6, 9] as Array[int])

func test_structure_counts() -> void:
	var got: Array[int] = []
	for k: int in 6:
		got.append(Gen.structures(k).size())
	assert_eq(got, [2, 6, 12, 40, 48, 240] as Array[int])

func test_generator_matches_reference() -> void:
	var d: Dictionary = Gen.build()
	var got: Array[int] = []
	for k: int in 6:
		got.append(Gen.last_state(k))
	assert_eq(got, [870734024, 1699257236, 315060174, 1774173649, 1106752238, 1617447927] as Array[int])
	assert_eq((d["puzzles"] as Array).size(), 36)
	var first: Dictionary = d["puzzles"][0]["params"]
	assert_eq([first["roofs"], first["ask"], first["casts"][0], first["casts"][5]], [[4, 3], [1], ["ordek", "kaplumbaga"], ["zurafa", "kaplumbaga"]])
	var last: Dictionary = d["puzzles"][35]["params"]
	assert_eq([last["roofs"], last["ask"], last["swap"], last["casts"][0]], [[0, 1, 2, 3, 4], [1, 0, 3], [1, 4], ["ayi", "inek", "tavsan", "kedi", "kaplumbaga"]])
	var s5: Dictionary = d["puzzles"][24]      # (S8): d["puzzles"][18]
	assert_eq([s5["id"], s5["demo"], s5["params"]["swap"]], ["bulmaca.memory_homes.s5.p01", "swap", [2, 3]])   # (S8): "…s4.p01"

func test_demos_are_valid() -> void:
	assert_eq(MemoryHomes.validate_demo(Gen.DEMO_BASE), [] as Array[String])
	assert_eq(MemoryHomes.validate_demo(Gen.DEMO_SWAP), [] as Array[String])

func test_answer_door_is_balanced() -> void:
	var d: Dictionary = Gen.build()
	for step: int in range(1, 7):
		var n: int = int(MemoryHomes.STEPS[step - 1]["houses"])
		var first: Array[int] = []
		first.resize(n)
		first.fill(0)
		for e: Dictionary in d["puzzles"]:
			if int(e["step"]) == step:
				first[MemoryHomes.answers(e["params"])[0]] += 1
		assert_true(first.min() >= 6 / n and first.max() <= ceili(6.0 / n), "basamak %d: %s" % [step, first])

func test_swap_pairs_and_question_slot_rotate() -> void:
	var d: Dictionary = Gen.build()
	var pairs: Dictionary = {}
	var slots: Array[int] = [0, 0]
	for e: Dictionary in d["puzzles"]:
		var p: Dictionary = e["params"]
		if MemoryHomes.is_swap(p) and MemoryHomes.houses(p) == 4:
			pairs[str(p["swap"])] = true
			slots[0 if MemoryHomes.asked_moved(p, 0) else 1] += 1
	assert_eq(pairs.size(), 6, "4 evde altı çiftin hepsi")
	assert_eq(slots, [3, 3] as Array[int])

func test_consecutive_puzzles_share_no_animal() -> void:
	var d: Dictionary = Gen.build()
	for step: int in range(1, 7):
		var ps: Array = (d["puzzles"] as Array).filter(func(e: Dictionary) -> bool: return int(e["step"]) == step)
		var prev: Array = (Gen.DEMO_SWAP if MemoryHomes.is_swap(ps[0]["params"]) else Gen.DEMO_BASE)["casts"][0]
		for v: int in 6:
			for e: Dictionary in ps:
				var c: Array = e["params"]["casts"][v]
				for a: String in c:
					assert_false(prev.has(a), "%s#%d: %s" % [e["id"], v, a])
				prev = c
```

```gdscript
# tests/unit/test_memory_homes_content.gd
extends GutTest
const Gen: GDScript = preload("res://tools/puzzles/memory_homes_gen.gd")

func _file() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://content/puzzles/memory_homes.json"))

func test_file_matches_generator() -> void:
	assert_eq(_file(), JSON.parse_string(JSON.stringify(Gen.build())), "dosya elle değiştirilmiş ya da üretici kaymış")

func test_every_puzzle_valid_and_variants_distinct_from_others() -> void:
	var keys: Dictionary = {MemoryHomes.canonical(Gen.DEMO_BASE): true, MemoryHomes.canonical(Gen.DEMO_SWAP): true}
	for e: Dictionary in _file()["puzzles"]:
		assert_false(e.has("outcomes"))
		assert_eq(MemoryHomes.validate(e["params"], int(e["step"])), [] as Array[String], e["id"])
		for v: int in 6:
			var q: Dictionary = MemoryHomes.variant(e["params"], v)
			assert_eq(MemoryHomes.validate(q, int(e["step"])), [] as Array[String], "%s#%d" % [e["id"], v])
			for i: int in MemoryHomes.houses(q):
				assert_true(ResourceLoader.exists("res://assets/images/items/hayvan/%s.png" % MemoryHomes.cast(q)[i]))
		var k: String = MemoryHomes.canonical(e["params"])
		assert_false(keys.has(k), e["id"])
		keys[k] = true
	assert_eq(keys.size(), 38)

func test_swap_steps_name_the_swap_demo() -> void:
	for e: Dictionary in _file()["puzzles"]:
		assert_eq(str(e.get("demo", "")), "swap" if MemoryHomes.is_swap(e["params"]) else "", e["id"])

func test_real_content_loads_three_games() -> void:
	var db: Node = load("res://autoload/content_db.gd").new()
	autofree(db)
	db.debug_build = true
	assert_eq(db.load_puzzles("res://content/puzzles"), [] as Array[String])
	assert_eq(db.puzzle_games(), PackedStringArray(["slide_boat", "matrix_rug", "memory_homes"]))
	assert_eq(db.puzzle_demo("memory_homes", "swap")["params"], Gen.DEMO_SWAP)
```

`tests/unit/test_puzzle_content.gd`: `test_puzzle_voice_lines_are_tts_only_and_within_budget` içinde sayı `10` olur, kimlik listesine üç yeni anahtar eklenir. `tests/unit/test_puzzle_ladder.gd`: `GAMES` beklentisi üç oyun olur. `tests/integration/test_puzzle_cove.gd`: bu PR ile Görev 9 arasında dosya yüklü ama yuva yoktur; `test_cove_shows_only_loaded_games_without_labels` içindeki `assert_eq(cove.slot_button("memory_homes"), null)` kalır ve 3. planın sildiği `test_cove_skips_loaded_game_without_slot` `memory_homes` için yeniden eklenir (Görev 9'da silinir).

- [ ] **Step 2: Çalıştır** → FAIL.
- [ ] **Step 3: Üreticiyi ve yazıcıyı yaz; dosyayı üret:** `godot --headless --path . -s res://tools/puzzles/make_memory_homes.gd`. `PuzzleConfig` ve `PuzzleValidator`'a oyunu, üç ses satırını ekle.
- [ ] **Step 4 (KAPI-1 satır 5 / 11):** `DEMO_BASE`'e `"emphasis": true` ekle; `validate_demo` bu anahtarı kabul eder (bool değilse `demo_shape`); `test_generator_matches_reference` etkilenmez (kanonik anahtar aynı).
- [ ] **Step 5: Çalıştır** → `test_memory_homes_gen`, `test_memory_homes_content`, `test_puzzle_content`, `test_puzzle_ladder`, `test_puzzle_cove` PASS. `test_generator_matches_reference` tutmuyorsa **dosyayı ya da beklenen değeri değiştirme:** üreticinin kuralı bu görevdeki metinle satır satır karşılaştırılır (en sık kayma: çekilişin elemeden önce yapılmaması, karıştırmanın yönü, `STEP_KIND`).
- [ ] **Step 6: Commit** — `content(bulmaca): Kim Nerede? üreticisi, 36 bulmaca, iki gösterim, 3 satır` (PR, Görev 3'ün sonunda açılır).

---

## Görev 3: Çizim modülü ve denetim sayfası (PR 2)

**Files:**
- Create: `scenes/games/memory_homes/home_art.gd`, `tools/puzzles/render_memory_homes.gd`, `docs/reviews/bulmaca-koyu-evler-bulmacalari.png`
- Test: `tests/unit/test_home_art.gd`

**Interfaces (Produces):**

```gdscript
# home_art.gd  (class_name HomeArt; statik)
const ROOF_COLORS: Array[Color] = [Color("d9534f"), Color("4f8fd9"), Color("5baf6a"), Color("e0a93b"), Color("8e6bc2")]
const ROOF_H: float = 130.0
const DOOR_RECT: Rect2 = Rect2(55, 170, 150, 190)                    # 260x360 ev içinde
static func roof_points(roof: int, box: Rect2) -> PackedVector2Array  # kapalı çokgen, saat yönünde
static func draw_roof(canvas: CanvasItem, box: Rect2, roof: int) -> void
static func draw_house(canvas: CanvasItem, rect: Rect2, roof: int) -> void     # gövde + çatı; kapı ayrı düğümdür
static func draw_door(canvas: CanvasItem, rect: Rect2) -> void
static func draw_bush(canvas: CanvasItem, rect: Rect2) -> void                 # yan yana yeşil yuvarlaklar
static func draw_swap_arrow(canvas: CanvasItem, from: Vector2, to: Vector2) -> void   # iki uçlu, yukarı kavisli ok
```

**Kurallar:**
- **Çatı çokgenleri** (birim kutuda, `(0,0)` sol üst; `box`'a ölçeklenir; çatı gövdeden iki yanda 10 px taşar):
  - 0 sivri: `(0,1) (0.5,0) (1,1)`
  - 1 kubbe: taban `(0,1)`–`(1,1)`, üstü yarım elips, 16 kirişle
  - 2 düz: `(0,1) (0,0.55) (1,0.55) (1,1)`
  - 3 basamaklı: `(0,1) (0,0.66) (0.2,0.66) (0.2,0.33) (0.4,0.33) (0.4,0) (0.6,0) (0.6,0.33) (0.8,0.33) (0.8,0.66) (1,0.66) (1,1)`
  - 4 çift tepe: `(0,1) (0.25,0) (0.5,0.6) (0.75,0) (1,1)`
- Çatı `ROOF_COLORS[roof]` dolgu, 6 px `ClayStyle.COCOA` kenar. **Biçim birincil, renk ikincil ipucudur;** beş siluet gri tonda da ayrışmalıdır (denetim sayfasında bakılır).
- Gövde ve kapı: doku varsa (`item.bulmaca.ev`, `item.bulmaca.kapi`) doku, yoksa "Görsel anahtarları" tablosundaki biçim.
- **Denetim sayfası** (`render_memory_homes.gd`, 3. planın `render_matrix_rug.gd`'si gibi pencereli çalışır): 38 satır (2 gösterim + 36 bulmaca). Her satır: kimlik; evler çatılarıyla, kapılarda `casts[0]`; sorulan evlerin üstünde soru sırası (1, 2, 3); doğru kapılar yeşil çerçeveli; yer değiştiren iki ev arasında ok; sağda altı kadronun küçük şeridi (60 px hayvanlar). Sayfanın altında **hayvan havuzu** (12 hayvan, 120 px) ve **karışan çiftler** (havuzdaki çiftler yan yana). Geliştirici aracıdır; yazı ve rakam içerebilir.

- [ ] **Step 1: Testleri yaz**

```gdscript
# tests/unit/test_home_art.gd
extends GutTest

func test_five_roofs_have_distinct_silhouettes() -> void:
	var box: Rect2 = Rect2(0, 0, 280, 130)
	var sizes: Array[int] = []
	var seen: Dictionary = {}
	for r: int in MemoryHomes.ROOF_COUNT:
		var pts: PackedVector2Array = HomeArt.roof_points(r, box)
		sizes.append(pts.size())
		seen[str(pts)] = true
		for p: Vector2 in pts:
			assert_true(box.grow(0.5).has_point(p), "çatı %d kutunun dışına taşıyor" % r)
	assert_eq(seen.size(), 5)
	assert_eq([sizes[0], sizes[2], sizes[3], sizes[4]], [3, 4, 12, 5])
	assert_gt(sizes[1], 12, "kubbe eğridir")

func test_roof_areas_differ_enough_to_read_small() -> void:
	var areas: Array[float] = []
	for r: int in MemoryHomes.ROOF_COUNT:
		var pts: PackedVector2Array = HomeArt.roof_points(r, Rect2(0, 0, 130, 120))
		var a: float = 0.0
		for i: int in pts.size():
			a += pts[i].cross(pts[(i + 1) % pts.size()])
		areas.append(absf(a) / 2.0)
	assert_gt(areas.min(), 130.0 * 120.0 * 0.25, "balondaki küçük simgede de dolu görünür")

func test_colors_are_five_and_distinct() -> void:
	var seen: Dictionary = {}
	for c: Color in HomeArt.ROOF_COLORS:
		seen[c.to_html()] = true
	assert_eq(seen.size(), 5)
```

- [ ] **Step 2: Çalıştır** → FAIL. **Step 3:** `home_art.gd` ve `render_memory_homes.gd`'yi yaz. **Step 4:** Çalıştır → PASS.
- [ ] **Step 5: Denetim sayfasını üret ve bak:** `godot --path . -s res://tools/puzzles/render_memory_homes.gd` → `docs/reviews/bulmaca-koyu-evler-bulmacalari.png`. Gözle: beş çatı 130 px'de ve gri tonda ayrışıyor; hiçbir kadroda birbirine benzeyen iki hayvan yok; doğru kapılar ekranın bir yanına yığılmıyor. Sorun varsa dur ve Emrah'a göster.
- [ ] **Step 6: Tam paket, commit, PR** — `content(bulmaca): Kim Nerede? çizim modülü ve denetim sayfası`. PR açıklamasına: denetim sayfası, "hayvan havuzu ve karışan çift listesi onayını bekliyor" notu, hesap tablosu, tam paket sonucu. **Emrah havuzu ya da listeyi değiştirirse** Görev 2'nin sabitleri, dosya ve başvuru değerleri aynı PR'da yenilenir.

---

## Görev 4: Oyun sahnesi: bakma, kapanma, sorular (PR 3)

**Dal:** `feat/bulmaca-koyu-evler-oyun`

**Files:**
- Create: `scenes/games/memory_homes/memory_homes.gd`, `scenes/games/memory_homes/memory_homes.tscn` (kök `Control`, betik bağlı, 1920×1080, başka düğüm yok)
- Modify: `scripts/core/template_registry.gd` (`SCENES`'e `"memory_homes"`)
- Test: `tests/integration/test_play_memory_homes.gd` (`extends "res://tests/helpers/template_harness.gd"`)

**Interfaces:**
- Consumes: `PuzzleGame` (2. plan Görev 9; `help_shown` 3. plan Görev 7), `MemoryHomes`, `HomeArt`.
- Produces (`extends PuzzleGame`):

```gdscript
enum Stage { LOOK, CLOSING, SWAPPING, ASK, DONE }
const HOUSE_SIZE: Vector2 = Vector2(260, 360)
const HOUSE_GAP: float = 40.0
const HOUSE_Y: float = 330.0
const ROW_CENTER_X: float = 1080.0
const ANIMAL_SIZE: Vector2 = Vector2(140, 140)
const BUSH_RECT: Rect2 = Rect2(330, 700, 1500, 110)
const BALLOON_RECT: Rect2 = Rect2(290, 820, 380, 230)
const BALLOON_ANIMAL: Rect2 = Rect2(315, 845, 180, 180)
const BALLOON_ROOF: Rect2 = Rect2(515, 875, 130, 120)
const DAY_BUTTON_RECT: Rect2 = Rect2(1630, 850, 180, 180)
const NIGHT_TINT: Color = Color(0.16, 0.2, 0.42, 0.45)
const NIGHT_S: float = 0.8
const CLOSE_S: float = 0.5
const OPEN_S: float = 0.4
const WAVE_S: float = 0.5
const WRONG_SHOW_S: float = 0.9             # yanlış kapı açık kalır, içindeki görünür
const NEXT_S: float = 0.6                   # doğru cevaptan sonra balonun değişmesi
const HALO_S: float = 0.6
const FADED_ALPHA: float = 0.45
const LOOK_RING_S: float = 12.0             # KAPI-1 satır 14: 0.0
const RING_SWELL_S: float = 0.6
static var test_time_scale: float = 1.0     # yalnız testler değiştirir; bütün süreler bununla çarpılır
func stage() -> int
func house_count() -> int
func house_rect(i: int) -> Rect2
func door_open(i: int) -> bool
func door_faded(i: int) -> bool
func press_day_button() -> void             # güneşten aya; girdi olayı da bunu çağırır
func tap_house(i: int) -> void              # eve basış; girdi olayı da bunu çağırır
func question() -> int                      # geçerli soru sırası; ASK öncesi -1
func asked_animal() -> String               # balondaki hayvan ("kedi"); balon yokken ""
func correct_house() -> int                 # geçerli sorunun doğru kapısı; ASK dışında -1
func day_button_visible() -> bool
func wave_count() -> int                    # test yardımcıları
func halo_count() -> int
func ring_swells() -> int
func solves_per_step() -> bool              # true
func _is_multi_step() -> bool               # true
func touch_targets() -> Array[Control]      # evler + görünürse güneş düğmesi
func _debug_answer(correct: bool) -> void   # LOOK'ta önce düğmeye basar, ASK'i bekler; sonra doğru ya da solmamış ilk yanlış kapı
func _debug_solve() -> void                 # bütün soruları sırayla doğru cevaplar
static func validate_params(p: Dictionary) -> Array[String]   # MemoryHomes.validate_structure
```

**Kurallar:**
- **Kurulum (`LOOK`):** evler "Ekran yerleşimi"ndeki sırada; her ev bir `Control` (260×360), `HomeArt.draw_house` ile çizilir. Kapılar **açıktır:** kapı kanadı sola yaslı dar bir şerittir (`scale.x = 0.15`, menteşe solda), kapı boşluğunda `casts[0][i]` hayvanı (`AssetImage`, 140×140). Çalı şeridi evlerin önünde (`z` üstte) çizilir. Güneş düğmesi `DAY_BUTTON_RECT`'te görünür; balon gizlidir.
- **Bakma evresinde süre yoktur.** Hiçbir sayaç, kendiliğinden kapanma, solma yoktur; çocuk istediği kadar bakar. Eve basış cevap **değildir:** hayvan el sallar (`WAVE_S`: yukarı 16 px zıplayıp döner; hareket azaltılmışsa kapı boşluğunun çevresinde `HALO_S` süren `ClayStyle.EMBER` hale), `sfx.tap`. İlk geçerli basışta `input_started` yayılır.
- **Halka:** `_can_input()` doğruyken düğmeye basılmadan `LOOK_RING_S` geçerse düğmenin çevresindeki halka **bir kez** kabarır (`RING_SWELL_S`; ölçek 1,0 → 1,2 → 1,0; hareket azaltılmışsa aynı sürede aydınlanıp döner). Ses yok, yardım sayılmaz, bulmaca başına bir kez. Süre `_process`'te `minf(delta, 1.0)` ile birikir.
- **`press_day_button()`:** yalnız `LOOK`'ta ve `_can_input()` iken; aynı karede ikinci kez gelirse yok sayılır. `_busy = true`, `CLOSING`: `sfx.toy_whoosh`, gece örtüsü (`NIGHT_TINT`, tam ekran `ColorRect`, evlerin arkasında) `NIGHT_S`'de belirir; düğme kaybolur; sonra bütün kapılar `CLOSE_S`'de kapanır (`scale.x` 0,15 → 1,0), `sfx.toy_wood` bir kez. Hareket azaltılmışsa örtü ve kapılar anında son hâlindedir, toplam 0,3 sn beklenir. Kapılar kapandıktan sonra kapı boşluğundaki hayvan düğümleri `MemoryHomes.animal_at` sırasına göre **yeniden yerleştirilir** (yer değiştirme Görev 5; `base` kipinde yerleşim aynıdır). Ardından `ASK`.
- **`ASK`'e giriş:** `_q = 0`; balon `BALLOON_RECT`'te belirir (kuyruğu sola, Bilge'ye bakar; `ClayStyle.IVORY` dolgu, 6 px `ClayStyle.COCOA` kenar), içinde `BALLOON_ANIMAL`'da sorulan hayvan. **Yalnız ilk soruda** `narrator.say("vo.bulmaca.memory_homes.soru")` (beklenmez). `_busy = false`.
- **`tap_house(i)` (`ASK`):** `_can_input()` değilse, kapı açıksa (cevaplanmış), solmuşsa ya da aynı karede ikinci kez geldiyse yok sayılır. `_busy = true`, `_tap_feedback(ev)`.
  - **Doğru:** ipucu izleri silinir (Görev 6); kapı `OPEN_S`'de açılır, `sfx.toy_wood`, hayvan el sallar, `_mark_correct(ev)`; **kapı açık kalır.** Son soruysa `DONE`, `_busy = false`, `_submit_answer(true)`. Değilse `_submit_answer(true, false)`; `NEXT_S` sonra solmuş kapılar eski hâline döner, balondaki hayvan değişir (balon bir kez kabarır; hareket azaltılmışsa kabarmaz), `_q += 1`, `_busy = false`, `step_done` yayılır. **Soru cümlesi yeniden okunmaz.**
  - **Yanlış:** ipucu izleri silinir; `_submit_answer(false, false)` **hemen** çağrılır (çalıştırıcının akışı başlar; oyun yanlış sesi çalmaz). Kapı `OPEN_S`'de açılır, içindeki hayvan `WRONG_SHOW_S` boyunca görünür, kapı `CLOSE_S`'de kapanır, ev `modulate.a = FADED_ALPHA` olur ve **o soru boyunca bir daha seçilemez;** `_busy = false`. Hareket azaltılmışsa kapı anında açılıp kapanır, arada `WRONG_SHOW_S` beklenir ve kapı boşluğunda `HALO_S` süren hale görünür. (Karar: yanlış kapı solar; 3. planın kilimindeki kuralla aynıdır. 2 evde yanlıştan sonra kalan kapı zorunlu olarak doğrudur; bulmaca temiz sayılmaz.)
- **`puzzle_clean()`** taban gövdesidir (`wrong_count` tur boyunca birikir): yardımsız ve bütün sorular ilk dokunuşta doğru.
- **Övgü:** `praise_clean_id()` → `"vo.ovgu.surec.3"` ("Dikkatle baktın, buldun!"). `_praise_line()` ezilir: `helped` → `"vo.ovgu.birlikte"`; temiz → `"vo.ovgu.surec.3"`; değilse `"vo.ovgu.surec.1"` ("Bir daha baktın ve buldun!"). Üçü de kayıtlıdır. Sorular arasında övgü satırı yoktur (yalnız `sfx.correct`, çalıştırıcıdan).
- **Hareketler üst üste binmez** (3. plan Görev 5'in kuralı): süren bir hareket varken gelen `show_help` düzeyi hemen yazar, görsel kısmı `await _motion_done()` ile bekletir; `_busy`'yi yalnız son biten hareket `false` yapar.
- **`cancel_gesture()`:** yapacak iş yoktur (sürükleme yok).
- **Her sesin görsel ikizi:** kapı sesi ↔ kapının açılıp kapanması; geçiş sesi ↔ gece örtüsü; soru cümlesi ↔ balondaki hayvan; yanlış sesi (çalıştırıcıdan) ↔ kapının açılıp içindekini göstermesi ve solma; doğru sesi ↔ açık kalan kapı, el sallayan hayvan, onay işareti.

- [ ] **Step 1: Testleri yaz** (`S1`, `S2`, `S4`, `S5`, `S6`, `DEMO_BASE`, `DEMO_SWAP` Görev 1'deki sabitlerdir; dosyanın başına kopyalanır)

```gdscript
extends "res://tests/helpers/template_harness.gd"
const Homes: GDScript = preload("res://scenes/games/memory_homes/memory_homes.gd")
const SORU: String = "vo.bulmaca.memory_homes.soru"

func before_each() -> void:
	super()
	Homes.test_time_scale = 0.05

func after_each() -> void:
	Homes.test_time_scale = 1.0

func _homes(params: Dictionary, rng_seed: int = 7) -> PuzzleGame:
	return make("memory_homes", params, 1, rng_seed) as PuzzleGame

func _settled(g: PuzzleGame) -> void:
	await wait_until(func() -> bool: return g._can_input() or g.is_done(), 6.0)

func _to_ask(g: PuzzleGame) -> void:
	g.press_day_button()
	await wait_until(func() -> bool: return g.stage() == g.Stage.ASK and g._can_input(), 6.0)

func _wrong_house(g: PuzzleGame) -> int:
	for i: int in g.house_count():
		if i != g.correct_house() and not g.door_open(i) and not g.door_faded(i):
			return i
	return -1

func test_registered_and_validates_structure() -> void:
	assert_true(TemplateRegistry.has("memory_homes"))
	assert_eq(TemplateRegistry.validate("memory_homes", S4), [] as Array[String])
	assert_true(TemplateRegistry.validate("memory_homes", {"mode": "x"}).size() >= 1)

func test_layout_by_house_count() -> void:
	var g2: PuzzleGame = _homes(S1)
	assert_eq([g2.house_rect(0), g2.house_rect(1)], [Rect2(800, 330, 260, 360), Rect2(1100, 330, 260, 360)])
	var g5: PuzzleGame = _homes(S4)
	assert_eq([g5.house_count(), g5.house_rect(0), g5.house_rect(4)], [5, Rect2(350, 330, 260, 360), Rect2(1550, 330, 260, 360)])
	for i: int in 5:
		assert_false(g5.house_rect(i).intersects(Homes.DAY_BUTTON_RECT))
		assert_false(g5.house_rect(i).intersects(Homes.BALLOON_RECT))

func test_touch_targets_are_large() -> void:
	var g: PuzzleGame = _homes(S4)
	assert_touch_targets(g)
	assert_eq(g.call("touch_targets").size(), 6, "beş ev ve güneş düğmesi")

func test_look_tap_waves_and_is_not_answer() -> void:
	var g: PuzzleGame = _homes(S2)
	assert_eq([g.stage(), g.question(), g.asked_animal(), g.day_button_visible()], [g.Stage.LOOK, -1, "", true])
	assert_true(g.door_open(0) and g.door_open(2), "gündüz kapılar açık")
	g.tap_house(1)
	await _settled(g)
	assert_eq([g.wave_count(), answers.size(), g.wrong_count], [1, 0, 0])
	assert_false(fake.said.has(SORU))

func test_no_time_pressure_while_looking() -> void:
	var g: PuzzleGame = _homes(S2)
	for i: int in 120:
		g._process(1.0)
	assert_eq(g.stage(), g.Stage.LOOK, "iki dakika beklemek hiçbir şeyi kapatmaz")
	assert_true(g.door_open(0) and g.door_open(1) and g.door_open(2))
	assert_eq(g.ring_swells(), 1, "halka bir kez kabarır")
	assert_false(g.help_used)

func test_day_button_closes_doors_and_asks() -> void:
	var g: PuzzleGame = _homes(S2)
	await _to_ask(g)
	assert_false(g.door_open(0) or g.door_open(1) or g.door_open(2))
	assert_eq([g.question(), g.asked_animal(), g.correct_house(), g.day_button_visible()], [0, "inek", 2, false])
	assert_eq(fake.said.count(SORU), 1)
	assert_true(fake.sfx.has("sfx.toy_wood") and fake.sfx.has("sfx.toy_whoosh"))

func test_correct_door_stays_open_and_next_question_comes() -> void:
	var g: PuzzleGame = _homes(S2)
	var steps: Array[int] = [0]
	g.step_done.connect(func() -> void: steps[0] += 1)
	await _to_ask(g)
	g.tap_house(2)
	await wait_until(func() -> bool: return g.question() == 1 and g._can_input(), 6.0)
	assert_true(g.door_open(2), "doğru kapı açık kalır")
	assert_eq([answers, results.size(), steps[0], g.asked_animal(), g.correct_house()], [[true] as Array[bool], 0, 1, "at", 1])
	assert_eq(fake.said.count(SORU), 1, "soru cümlesi yalnız ilk soruda")
	g.tap_house(2)
	await wait_process_frames(2)
	assert_eq(answers.size(), 1, "açık kapı dokunuş almaz")

func test_last_question_finishes_round_clean() -> void:
	var g: PuzzleGame = _homes(S2)
	await _to_ask(g)
	g.tap_house(2)
	await wait_until(func() -> bool: return g.question() == 1 and g._can_input(), 6.0)
	g.tap_house(1)
	await wait_until(func() -> bool: return results.size() == 1, 6.0)
	assert_true(g.puzzle_clean())
	assert_eq([g.stage(), g.last_praise_id], [g.Stage.DONE, "vo.ovgu.surec.3"])
	assert_true(results[0].multi_step)

func test_wrong_door_shows_animal_then_fades() -> void:
	var g: PuzzleGame = _homes(S4)
	await _to_ask(g)
	var w: int = _wrong_house(g)
	g.tap_house(w)
	assert_eq(answers, [false] as Array[bool], "yanlış hemen bildirilir")
	await _settled(g)
	assert_false(g.door_open(w))
	assert_true(g.door_faded(w))
	g.tap_house(w)
	await wait_process_frames(2)
	assert_eq(answers.size(), 1, "solmuş kapı bir daha sayılmaz")
	g.tap_house(g.correct_house())
	await wait_until(func() -> bool: return g.question() == 1 and g._can_input(), 6.0)
	assert_false(g.door_faded(w), "yeni soruda kapılar eski hâline döner")
	assert_false(g.puzzle_clean())

func test_wrong_then_finish_praises_process() -> void:
	var g: PuzzleGame = _homes(S1)
	await _to_ask(g)
	g.tap_house(0)
	await _settled(g)
	g.tap_house(1)
	await wait_until(func() -> bool: return results.size() == 1, 6.0)
	assert_eq(g.last_praise_id, "vo.ovgu.surec.1")

func test_double_press_same_frame_counts_once() -> void:
	var g: PuzzleGame = _homes(S4)
	await _to_ask(g)
	var w: int = _wrong_house(g)
	g.tap_house(w)
	g.tap_house(g.correct_house())
	await _settled(g)
	assert_eq(answers, [false] as Array[bool])

func test_reduce_motion_wrong_shows_halo() -> void:
	SaveService.data["settings"]["reduce_motion"] = true
	var g: PuzzleGame = _homes(S4)
	await _to_ask(g)
	g.tap_house(_wrong_house(g))
	await _settled(g)
	assert_eq(g.halo_count(), 1, "hareket yokken de yanlış kapı görünür")
	SaveService.data["settings"]["reduce_motion"] = false
```

- [ ] **Step 2: Çalıştır** → FAIL.
- [ ] **Step 3: Sahneyi yaz** (yukarıdaki kurallar; yer değiştirme ve yardım sonraki görevlerde).
- [ ] **Step 4: Çalıştır** → PASS.
- [ ] **Step 5: Commit** — `feat(bulmaca): Kim Nerede? sahnesi (bakma, kapanma, sorular)`.

---

## Görev 5: Yer değiştirme (PR 3)

**Files:**
- Modify: `scenes/games/memory_homes/memory_homes.gd`
- Test: `tests/integration/test_play_memory_homes.gd`

**Interfaces (Produces):**

```gdscript
const SWAP_LEAD_S: float = 0.6        # kapılar kapandıktan sonra bekleme
const SWAP_DOOR_S: float = 0.4        # iki kapı açılır / kapanır
const SWAP_STEP_S: float = 0.5        # kapıdan çalı yoluna iniş / yoldan kapıya çıkış
const SWAP_WALK_S: float = 2.2        # çalının arkasında yürüyüş (uzaklıktan bağımsız)
const SWAP_ARROW_S: float = 2.0       # hareketi azalt: ok
const PATH_Y: float = 730.0           # yürüyüş yolunun hayvan merkezine göre y'si
func swap_seconds() -> float          # 0.6 + 0.4 + 0.5 + 2.2 + 0.5 + 0.4 = 4.6; hareketi azaltta 0.6 + 2.0 = 2.6
func swap_plays() -> int              # test yardımcısı: oynatılan yer değiştirme sayısı (yeniden oynatma dâhil)
func arrow_shown() -> bool            # test yardımcısı
```

**Kurallar:**
- **Sıra:** `press_day_button()` → `CLOSING` (Görev 4) → `mode == "swap"` ise `SWAPPING` → `ASK`. Yer değiştirme **kapılar kapandıktan sonra** oynar; baştan sona `_busy` doğrudur.
- **`SWAPPING`:** `SWAP_LEAD_S` beklenir. İki evin kapısı `SWAP_DOOR_S`'de açılır (`sfx.toy_wood`); iki hayvan kapıdan `PATH_Y`'ye iner (`SWAP_STEP_S`), **aynı anda** çalının arkasından karşı eve yürür (`SWAP_WALK_S`; çalı önde olduğu için gövdelerinin altı örtülür, başları görünür; ortada yan yana geçerler), öteki evin kapısına çıkar (`SWAP_STEP_S`), kapılar kapanır (`SWAP_DOOR_S`, `sfx.toy_wood`). Sonra kapı boşluğundaki düğümler `animal_at` sırasına göre yerleştirilir ve `ASK`'e geçilir. Hız çocuğun izleyebileceği kadar yavaştır; dokunmayla atlanamaz.
- **Hareketi azalt:** yürüyüş yoktur. İki evin üstünde `HomeArt.draw_swap_arrow` (iki uçlu kavisli ok, `ClayStyle.EMBER`, 14 px) `SWAP_ARROW_S` boyunca görünür ve iki kapının çevresinde hale durur; ok silinince `ASK`.
- **Yeniden izleme:** çocuk yer değiştirmeyi kendisi yeniden oynatamaz. Yeniden oynatma yalnız **ipucu 1**'dir ve yalnız sorulan hayvan yer değiştirdiyse gelir (Görev 6; spec §5.1). Tekrar dinle düğmesinin yeniden izlemesi **gösterimi** oynatır (çalıştırıcıdan), bu bulmacanın değişimini değil.
- `base` kipinde `SWAPPING` hiç yaşanmaz.

- [ ] **Step 1: Testleri yaz**

```gdscript
func test_swap_plays_after_doors_close() -> void:
	var g: PuzzleGame = _homes(S5)
	var seen: Array[int] = []
	g.press_day_button()
	await wait_until(func() -> bool:
		if seen.is_empty() or seen[-1] != g.stage():
			seen.append(g.stage())
		return g.stage() == g.Stage.ASK and g._can_input(), 8.0)
	assert_eq(seen, [g.Stage.CLOSING, g.Stage.SWAPPING, g.Stage.ASK] as Array[int])
	assert_eq([g.swap_plays(), g.asked_animal(), g.correct_house()], [1, "inek", 3])
	assert_eq(g.swap_seconds(), 4.6)

func test_stale_house_is_wrong_after_swap() -> void:
	var g: PuzzleGame = _homes(S5)
	await _to_ask(g)
	g.tap_house(2)                       # ineğin gündüzki evi
	await _settled(g)
	assert_eq(answers, [false] as Array[bool])
	g.tap_house(3)
	await wait_until(func() -> bool: return g.question() == 1 and g._can_input(), 6.0)
	assert_eq(answers, [false, true] as Array[bool])
	assert_eq([g.asked_animal(), g.correct_house()], ["at", 1], "yer değiştirmeyen hayvan yerinde")

func test_no_input_during_swap() -> void:
	var g: PuzzleGame = _homes(S5)
	g.press_day_button()
	await wait_until(func() -> bool: return g.stage() == g.Stage.SWAPPING, 6.0)
	assert_false(g._can_input())
	g.tap_house(3)
	g.press_day_button()
	await _to_ask_done(g)
	assert_eq([answers.size(), g.swap_plays()], [0, 1])

func _to_ask_done(g: PuzzleGame) -> void:
	await wait_until(func() -> bool: return g.stage() == g.Stage.ASK and g._can_input(), 8.0)

func test_reduce_motion_swap_shows_arrow() -> void:
	SaveService.data["settings"]["reduce_motion"] = true
	var g: PuzzleGame = _homes(S5)
	g.press_day_button()
	await wait_until(func() -> bool: return g.stage() == g.Stage.SWAPPING, 6.0)
	assert_true(g.arrow_shown(), "hareket yokken değişim okla anlatılır")
	assert_eq(g.swap_seconds(), 2.6)
	await _to_ask_done(g)
	assert_false(g.arrow_shown())
	assert_eq(g.correct_house(), 3)
	SaveService.data["settings"]["reduce_motion"] = false

func test_base_mode_has_no_swap() -> void:
	var g: PuzzleGame = _homes(S4)
	await _to_ask(g)
	assert_eq(g.swap_plays(), 0)
```

- [ ] **Step 2: Çalıştır** → FAIL. **Step 3:** Uygula. **Step 4:** Çalıştır → PASS.
- [ ] **Step 5: Commit** — `feat(bulmaca): Kim Nerede? yer değiştirme`.

---

## Görev 6: İpuçları, çözüm, dürtme (PR 3)

**Files:**
- Modify: `scenes/games/memory_homes/memory_homes.gd`, `scenes/games/puzzle_game.gd`
- Test: `tests/integration/test_play_memory_homes.gd`

**Interfaces (Produces):**

```gdscript
# PuzzleGame (tabana ek)
func help_available() -> bool            # varsayılan true; false iken ipucu düğmesi yardım saymaz
# show_help(level): level <= 0 ise taban hiçbir şey yazmaz (help_used, help_shown, helped değişmez)

# memory_homes.gd
const PEEK_S: float = 1.2                # 2 evde kapıların yeniden açık kaldığı süre
const SOLVE_GLOW_S: float = 0.4
const DEMO_GLOW_IDLE_S: float = 10.0
func help_available() -> bool            # stage() == Stage.ASK
func balloon_roof() -> int               # balonda çatı simgesi varsa çatı numarası, yoksa -1
func peek_count() -> int                 # test yardımcısı
func glow_target() -> String             # gösterim sırası parlaması: "day", "house:2" ya da ""
```

**Yardım düzeyleri soru başınadır** (taban `help_shown`'u `step_done`'da sıfırlar; çalıştırıcının düzeyi Görev 8'de sıfırlanır). Spec §5.1'e göre **eleme ipucu 1, çatı biçimi ipucu 2'dir.**

**Kurallar:**
- **`show_help(0)`** (yalnız `LOOK`'ta, çalıştırıcı ipucu düğmesine basılınca çağırır): güneş düğmesinin halkası kabarır. Yardım sayılmaz.
- **`show_help(1)`** (`ASK`): sırayla ilk uyan dal:
  1. **Sorulan hayvan yer değiştirdiyse** (`MemoryHomes.asked_moved`): yer değiştirme Görev 5'teki gibi **yeniden oynar** (iki hayvan başlangıç evlerinden çıkıp yeni evlerine girer; `swap_plays()` artar; hareketi azaltta ok). Kapı elenmez.
  2. **Köy 2 evliyse:** iki kapı `OPEN_S`'de açılır, `PEEK_S` açık kalır, `CLOSE_S`'de kapanır (spec: "kapılar bir kez daha açılır").
  3. **Değilse eleme:** adaylar kapalı, solmamış ve doğru olmayan kapılardır; `MemoryHomes.eliminate_count(aday sayısı)` kadarı `Widgets.shuffle(adaylar, ctx.rng)` sırasının başından alınır ve solar (`FADED_ALPHA`, o soru boyunca seçilemez). Aday yoksa kalan tek kapalı kapı bir kez `_glow` alır.
- **`show_help(2)`:** balonda hayvanın yanında, `BALLOON_ROOF`'ta, doğru evin çatısı `HomeArt.draw_roof` ile belirir (0,3 sn'de büyüyerek; hareket azaltılmışsa anında) ve o soru boyunca kalır. Kapılara dokunulmaz.
- **`show_help(3)` (çözüm):** `helped = true` (tabandan).
  - `ASK`: doğru kapı `SOLVE_GLOW_S` parlar, sonra Görev 4'ün **doğru akışı** işler (kapı açık kalır; son soru değilse sıradaki soruya geçilir ve `step_done` yayılır; son soruysa tur biter, övgü `vo.ovgu.birlikte`). **Çözüm yalnız geçerli soruyu çözer.**
  - `LOOK` (yalnız süreyle zorlanan çözümde, Görev 8): güneş düğmesine basılmış gibi kapılar kapanır; yer değiştirme **yürüyüşsüz** uygulanır (ok da gösterilmez); `ASK`'e geçilir ve ilk soru çözülür. Soru cümlesi okunmaz.
  - `CLOSING` ya da `SWAPPING`: `await _motion_done()`, sonra `ASK` dalı.
- **İpucu izleri** (solmuş kapılar, balondaki çatı) cevap denemesinde `_submit_answer`'dan **önce** silinmez; solmuş kapılar ve çatı **o soru boyunca kalır,** sıradaki soruya geçerken silinir. (Kilimden farkı: burada iz, yanlış denemeden sonra da geçerli bilgidir.)
- **Dürtme:** bulmaca başına bir kez `nudge_requested`: `ASK`'te `_can_input()` doğruyken son kapı basışından (ya da soruya girişten) bu yana `PuzzleConfig.NUDGE_IDLE_S` geçince. `LOOK`'ta dürtme **yoktur** (bakmak takılmak değildir; yalnız halka kabarır).
- **Çocuğun gösterim sırası (`demo_turn`):** `DEMO_GLOW_IDLE_S` boyunca basış gelmezse sıradaki doğru öğe bir kez `_glow` alır: `LOOK`'ta güneş düğmesi, `ASK`'te doğru kapı. `help_used` değişmez.
- **Görsel ikizler:** ipucu satırı (çalıştırıcıdan) ↔ solan kapılar, yeniden açılan kapılar, yeniden oynayan değişim ya da balondaki çatı; çözüm satırı ↔ parlayan ve açılan kapı.

- [ ] **Step 1: Testleri yaz**

```gdscript
func _faded(g: PuzzleGame) -> int:
	var n: int = 0
	for i: int in g.house_count():
		if g.door_faded(i):
			n += 1
	return n

func test_help_unavailable_while_looking() -> void:
	var g: PuzzleGame = _homes(S4)
	assert_false(g.help_available())
	g.show_help(0)
	await _settled(g)
	assert_eq([g.ring_swells(), g.help_used, g.help_shown], [1, false, 0])
	await _to_ask(g)
	assert_true(g.help_available())

func test_hint_one_two_houses_peeks() -> void:
	var g: PuzzleGame = _homes(S1)
	await _to_ask(g)
	g.show_help(1)
	await _settled(g)
	assert_eq([g.peek_count(), _faded(g), g.help_used, g.helped], [1, 0, true, false])
	assert_false(g.door_open(0) or g.door_open(1), "bakıştan sonra kapılar yine kapalı")

func test_hint_one_eliminates_half_and_keeps_a_wrong_door() -> void:
	var g: PuzzleGame = _homes(S4)                 # 5 ev: 4 yanlış aday -> 2 solar
	await _to_ask(g)
	g.show_help(1)
	await _settled(g)
	assert_eq(_faded(g), 2)
	assert_false(g.door_faded(g.correct_house()))
	var g3: PuzzleGame = _homes(S2)                # 3 ev: 2 aday -> 1 solar, 1 yanlış kalır
	await _to_ask(g3)
	g3.show_help(1)
	await _settled(g3)
	assert_eq(_faded(g3), 1)
	g3.tap_house(g3.correct_house())
	await wait_until(func() -> bool: return g3.question() == 1 and g3._can_input(), 6.0)
	g3.show_help(1)                                # 2 kapalı kapı: 1 aday -> o solar
	await _settled(g3)
	assert_eq(_faded(g3), 1)
	assert_false(g3.door_faded(g3.correct_house()))

func test_hint_one_replays_swap_for_moved_animal() -> void:
	var g: PuzzleGame = _homes(S5)                 # ilk soru yer değiştiren hayvan
	await _to_ask(g)
	g.show_help(1)
	await _settled(g)
	assert_eq([g.swap_plays(), _faded(g)], [2, 0])
	g.tap_house(3)
	await wait_until(func() -> bool: return g.question() == 1 and g._can_input(), 6.0)
	g.show_help(1)                                 # ikinci soru yerinde duran hayvan: eleme
	await _settled(g)
	assert_eq([g.swap_plays(), _faded(g)], [2, 1])

func test_hint_two_shows_roof_in_balloon() -> void:
	var g: PuzzleGame = _homes(S4)
	await _to_ask(g)
	assert_eq(g.balloon_roof(), -1)
	g.show_help(2)
	await _settled(g)
	assert_eq(g.balloon_roof(), 4, "S4'te 2. evin çatısı çift tepe")
	assert_eq(_faded(g), 0)

func test_help_traces_last_for_the_question_only() -> void:
	var g: PuzzleGame = _homes(S4)
	await _to_ask(g)
	g.show_help(1)
	g.show_help(2)
	await _settled(g)
	g.tap_house(_wrong_house(g))
	await _settled(g)
	assert_eq([_faded(g), g.balloon_roof()], [3, 4], "yanlış denemeden sonra izler durur")
	g.tap_house(g.correct_house())
	await wait_until(func() -> bool: return g.question() == 1 and g._can_input(), 6.0)
	assert_eq([_faded(g), g.balloon_roof(), g.help_shown], [0, -1, 0])
	assert_true(g.help_used, "tur artık temiz değil")

func test_solution_solves_only_current_question() -> void:
	var g: PuzzleGame = _homes(S4)
	await _to_ask(g)
	g.show_help(3)
	await wait_until(func() -> bool: return g.question() == 1 and g._can_input(), 6.0)
	assert_true(g.door_open(2))
	assert_eq([answers, results.size(), g.helped, g.is_done()], [[true] as Array[bool], 0, true, false])

func test_solution_on_last_question_finishes_together() -> void:
	var g: PuzzleGame = _homes(S1)
	await _to_ask(g)
	g.show_help(3)
	await wait_until(func() -> bool: return results.size() == 1, 6.0)
	assert_eq(g.last_praise_id, "vo.ovgu.birlikte")
	assert_true(results[0].helped)

func test_solution_while_looking_closes_and_solves() -> void:
	var g: PuzzleGame = _homes(S5)
	g.show_help(3)
	await wait_until(func() -> bool: return g.question() == 1, 8.0)
	assert_eq([g.swap_plays(), g.arrow_shown()], [0, false], "zorla çözümde değişim yürüyüşsüz uygulanır")
	assert_true(g.door_open(3), "değişimden sonraki ev açıldı")
	assert_false(fake.said.has(SORU))

func test_hint_waits_for_running_motion() -> void:
	var g: PuzzleGame = _homes(S4)
	await _to_ask(g)
	g.tap_house(_wrong_house(g))
	g.show_help(1)                                 # yanlış kapı hâlâ açılıp kapanıyor
	assert_eq(g.help_shown, 1, "düzey hemen yazılır")
	assert_eq(_faded(g), 0, "görsel kısım bekler")
	await _settled(g)
	assert_eq(_faded(g), 3, "yanlış kapı + elenen iki kapı (kalan 3 adayın 2'si)")

func test_nudge_once_after_idle_only_while_asking() -> void:
	var g: PuzzleGame = _homes(S4)
	var nudges: Array[int] = [0]
	g.nudge_requested.connect(func() -> void: nudges[0] += 1)
	for i: int in 60:
		g._process(1.0)
	assert_eq(nudges[0], 0, "bakarken dürtme yok")
	await _to_ask(g)
	for i: int in 45:
		g._process(1.0)
	assert_eq(nudges[0], 1)

func test_demo_turn_glows_next_target() -> void:
	var g: PuzzleGame = _homes(DEMO_BASE)
	g.demo_turn = true
	for i: int in 11:
		g._process(1.0)
	assert_eq(g.glow_target(), "day")
	await _to_ask(g)
	for i: int in 11:
		g._process(1.0)
	assert_eq(g.glow_target(), "house:0")
	assert_false(g.help_used)
```

- [ ] **Step 2: Çalıştır** → FAIL. **Step 3:** Uygula (`puzzle_game.gd`'ye `help_available()` ve `show_help(0)` kuralı). **Step 4:** Çalıştır → `test_play_memory_homes`, `test_play_matrix_rug`, `test_play_slide_boat` PASS.
- [ ] **Step 5: Commit** — `feat(bulmaca): Kim Nerede? ipuçları, soru başına çözüm, dürtme`.

---

## Görev 7: İki sözsüz gösterim (PR 3)

**Files:**
- Modify: `scenes/games/memory_homes/memory_homes.gd`, `tools/ui_screenshots.gd`
- Test: `tests/integration/test_play_memory_homes.gd`

**Interfaces:** `play_demo(demo, time_scale)`, `watch_seconds(demo)`, `skip_demo()` (2. plan Görev 9). Oyun `demo["params"]` ile kurulmuştur; girdi baştan sona kapalıdır; hiçbir adım sese bağlı değildir; `test_time_scale` gösterime **uygulanmaz** (`time_scale` yeter). Kip `demo["params"]["mode"]`'dan okunur.

**Sabitler** (saniye; `time_scale` ile çarpılır):

| Sabit | Değer | Ne |
|---|---|---|
| `DEMO_LEAD_S` | 1.5 | Köy görünür (taban gösterim) |
| `DEMO_SWAP_LEAD_S` | 1.0 | Köy görünür (yer değiştirme gösterimi) |
| `DEMO_MARK_S` | 0.8 | Bilge'nin işareti (`_bilge_mark`) öğeye süzülür |
| `DEMO_PRESS_S` | 0.1 | Öğe basılı görünür |
| `DEMO_ASK_S` | 1.0 | Balon belirir (0,4) ve bakılır (0,6) |
| `DEMO_FINAL_S` | 1.5 | Kapı açılır, hayvan el sallar, onay işareti; duraklama (≥ 1 sn) |
| `DEMO_RESET_S` | 0.6 | Sabah olur, kapılar açılır, düğme geri gelir, işaret silinir |
| `DEMO_EMPH_S` | 1.0 | Vurgu (KAPI-1 satır 5 / 11) |

**Taban gösterim** (`DEMO_BASE`: solda sivri çatılı evde tavşan, sağda kubbeli evde ayı):

| sn | Ekranda | Çocuk ne anlar |
|---|---|---|
| 0,0 | Gündüz; iki kapı açık; güneş düğmesi görünür. (Yönerge bu sırada okunur; akış onu beklemez.) | Evlerde hayvanlar var. |
| 1,5 | İşaret sol eve gider (0,8), tavşan el sallar (0,5). | Tavşan burada. |
| 2,8 | İşaret sağ eve gider (0,8), ayı el sallar (0,5). | Ayı burada. Önce bakılıyor. |
| 4,1 | İşaret güneş düğmesine gider (0,8), basar (0,1). | Bakınca güneşe dokunuluyor. |
| 5,0 | Gece olur, kapılar kapanır (`NIGHT_S + CLOSE_S` = 1,3). | Artık göremiyorum. |
| 6,3 | Balon belirir, içinde tavşan (1,0). | Tavşanı soruyor. |
| 7,3 | İşaret sol kapıya gider (0,8), basar (0,1). | Tavşan soldaydı. |
| 8,2 | Kapı açılır, tavşan el sallar, onay işareti; durulur (1,5). | Doğru kapı açılıyor. |
| 9,7 | Sabah olur, her şey başa döner (0,6). | |
| 10,3 | Bitti. Çalıştırıcı "Hazır mısın? Başlıyoruz!" der (en çok 3 sn) ve girdiyi açar. | Sıra bende. |

`1.5 + 1.3 + 1.3 + 0.9 + 1.3 + 1.0 + 0.9 + 1.5 + 0.6 = 10.3` sn; girişle en çok 13,3 (sınır 15). Yanlış kapı örneği gösterilmez (iki evde yanlış, cevabı ele verir).

- **Vurgu (`params.emphasis`):** balon belirdikten sonra işaret balondaki tavşandan sol evin çatısına gider ve çatı bir kez kabarır (`DEMO_EMPH_S`); sonra kapıya iner. Toplam 11,3; girişle 14,3.

**Yer değiştirme gösterimi** (`DEMO_SWAP`: düz çatılı evde kedi, sivri çatılıda fil, basamaklıda kaplumbağa; kedi ile kaplumbağa yer değiştirir; kedi sorulur):

| sn | Ekranda | Çocuk ne anlar |
|---|---|---|
| 0,0 | Gündüz; üç kapı açık. | |
| 1,0 | İşaret güneş düğmesine gider, basar (0,9). | |
| 1,9 | Gece olur, kapılar kapanır (1,3). | |
| 3,2 | Kedi ile kaplumbağa kapıdan çıkar, çalının arkasından yürür, birbirinin evine girer (`swap_seconds()` = 4,6). | İkisi yer değiştirdi. |
| 7,8 | Balon belirir, içinde kedi (1,0). | Kediyi soruyor. |
| 8,8 | İşaret **sağdaki** kapıya (kedinin yeni evi) gider (0,8), basar (0,1). | Eski evine değil, girdiği eve dokunuluyor. |
| 9,7 | Kapı açılır, kedi el sallar, onay işareti; durulur (1,5). | |
| 11,2 | Başa döner (0,6). | |
| 11,8 | Bitti. | |

`1.0 + 0.9 + 1.3 + 4.6 + 1.0 + 0.9 + 1.5 + 0.6 = 11.8` sn; girişle en çok 14,8 (sınır 15). Hareket azaltılmışsa yürüyüş yerine ok (2,6): toplam 9,8. **Bu gösterime vurgu eklenmez** (sığmaz).

- `watch_seconds(demo)`: taban `10.3` (+ vurgu `1.0`); yer değiştirme `11.8`, hareket azaltılmışsa `9.8`.
- `skip_demo()`: süren adım kesilir, sahne başlangıç hâline döner (gündüz, kapılar açık, hayvanlar **başlangıç** evlerinde), `play_demo` hemen biter.
- Gösterimden sonra oyun `LOOK`'tadır ve çocuk aynı köyü kendisi oynar (çocuğun gösterim sırası; yer değiştirme gösteriminde değişim yeniden oynar).

- [ ] **Step 1: Testleri yaz**

```gdscript
func test_watch_seconds_within_budget() -> void:
	var g: PuzzleGame = _homes(DEMO_BASE)
	assert_almost_eq(g.watch_seconds({"params": DEMO_BASE}), 10.3, 0.001)
	assert_almost_eq(g.watch_seconds({"params": DEMO_SWAP}), 11.8, 0.001)
	var emph: Dictionary = DEMO_BASE.duplicate(true)
	emph["emphasis"] = true
	for d: Dictionary in [DEMO_BASE, DEMO_SWAP, emph]:
		assert_true(g.watch_seconds({"params": d}) + 3.0 <= 15.0)

func test_play_demo_base_is_silent_and_resets() -> void:
	var g: PuzzleGame = _homes(DEMO_BASE)
	g.runner_hold = true
	await g.play_demo({"params": DEMO_BASE}, 0.02)
	assert_eq([g.stage(), answers.size(), results.size(), g.wrong_count], [g.Stage.LOOK, 0, 0, 0])
	assert_true(g.door_open(0) and g.door_open(1))
	assert_eq(fake.said.size(), 0, "gösterim sözsüzdür")
	assert_false(g.help_used)

func test_play_demo_swap_shows_the_walk_and_resets_animals() -> void:
	var g: PuzzleGame = _homes(DEMO_SWAP)
	g.runner_hold = true
	await g.play_demo({"params": DEMO_SWAP}, 0.02)
	assert_eq([g.swap_plays(), g.stage()], [1, g.Stage.LOOK])
	g.runner_hold = false
	await _to_ask(g)
	assert_eq([g.swap_plays(), g.asked_animal(), g.correct_house()], [2, "kedi", 2], "çocuğun sırasında değişim yeniden oynar")

func test_skip_demo_ends_quickly() -> void:
	var g: PuzzleGame = _homes(DEMO_SWAP)
	g.runner_hold = true
	var done: Array[bool] = [false]
	var run: Callable = func() -> void:
		await g.play_demo({"params": DEMO_SWAP}, 1.0)
		done[0] = true
	run.call()
	await wait_seconds(0.2)
	g.skip_demo()
	await wait_until(func() -> bool: return done[0], 1.0)
	assert_true(done[0])
	assert_eq(g.stage(), g.Stage.LOOK)
```

- [ ] **Step 2: Çalıştır** → FAIL. **Step 3:** Uygula. **Step 4:** Çalıştır → PASS.
- [ ] **Step 5: `tools/ui_screenshots.gd`'ye çekim ekle:** `26_puzzle_homes_look` (5 ev, gündüz), `26b_puzzle_homes_ask` (gece, balon, bir kapı açık, bir kapı solmuş), `26c_puzzle_homes_swap` (yürüyüşün ortası), `26d_puzzle_homes_hint2` (balonda çatı). Çekimlere `judging-rendered-images` becerisiyle bak: beş çatı ayrışıyor mu, balon Bilge'ye ait görünüyor mu, gece örtüsü hayvanları okunmaz yapıyor mu.
- [ ] **Step 6: Tam paket, commit, PR** — `feat(bulmaca): Kim Nerede? gösterimleri`. PR 3 açıklamasına: dört ekran görüntüsü, beş yer tutucu anahtarın notu, tam paket sonucu.

---

## Görev 8: Çalıştırıcıda soru başına çözüm (PR 4)

**Dal:** `feat/bulmaca-koyu-evler-koy`

**Files:**
- Modify: `scenes/ui/puzzle_runner.gd`
- Test: `tests/integration/test_puzzle_runner_homes.gd` (kurulum ve `_start`, `_rec`, `_playable`, `_solve` yardımcıları 3. plan Görev 9'daki `test_puzzle_runner_rug.gd` ile aynıdır; `SAVE_DIR = "user://puzzle_runner_homes_test"`, `GAME = "memory_homes"`; `before_each` `Homes.test_time_scale = 0.0`, `after_each` `1.0` yapar)

**Sorun (2. planın bıraktığı):** `_on_hint_pressed` 3. düzeyde ve taban `_on_answered` 3. yanlışta `SOLUTION`'a geçer, `game.show_help(3)` çağırır ve oyunun kendini bitirmesini bekler; tutma bırakılmaz. Kim Nerede?'de çözüm yalnız soruyu çözer: oyun bitmez, `step_done` yayar. 2. planın `_reset_step`'i `SOLUTION`'da hiçbir şey yapmadığı için ziyaret kilitlenir; ayrıca taban `_on_answered` `_round_wrong >= 3` iken yanlışları yok sayar.

**Kurallar:**
- **`_reset_step()`** (2. planın gövdesinin yerine):

```gdscript
func _reset_step() -> void:
	var g: PuzzleGame = _game as PuzzleGame
	if g == null:
		return
	if not g.solves_per_step():
		if _phase != Phase.SOLUTION:
			_help = 0                      # 2. planın davranışı: Kayık ve Kilim
		return
	_help = 0
	_round_wrong = 0                       # sayaç soru başınadır
	if _phase != Phase.SOLUTION:
		return                             # olağan doğru cevap: oyun sürüyor
	if _forced_by_limit:
		g.show_help(3)                     # süre doldu: kalan sorular art arda çözülür, satır yeniden okunmaz
		return
	_feedback_busy = false
	_set_phase(Phase.PLAYING)
	_bilge_pose("idle")
	_release(g)                            # runner_hold = false
```

- **Kayıt çözümü unutmaz.** `_round_helped` ve oyunun `helped` alanı `_reset_step`'te **sıfırlanmaz;** ikisi de yalnız yeni turda sıfırlanır. Böylece `_on_round_recorded` (2. plan) turu `clean = false`, `solution_shown = true` ile **bir kez** yazar ve basamak bir iner. `puzzle_clean()` oyunun tur boyunca biriken `wrong_count`'una baktığı için, `_round_wrong` sıfırlansa da yanlışlı tur temiz yazılmaz.
- **`_on_solution_shown(entry)`** bir turda birden çok kez gelebilir (her soruda 3. yanlış); gövdesi değişmez (`SOLUTION`, `_help = 3`), sona ekleme yapmaz, kayda dokunmaz.
- **`_on_hint_pressed()`** başına ek (öteki denetimlerden sonra, `_help` değişmeden önce): `not (game as PuzzleGame).help_available()` ise `game.show_help(0)` çağrılır ve dönülür. Satır okunmaz, durum değişmez, yardım sayılmaz. (Kim Nerede?'nin bakma evresi: ipucu düğmesi güneş düğmesini gösterir.)
- **Süreyle zorlanan çözüm** (2. plan Görev 14, `_tick_grace`): gövde değişmez; çözüm satırı **bir kez** okunur, `game.show_help(3)` çağrılır. Oyun soruyu çözüp `step_done` yaydıkça yukarıdaki `_forced_by_limit` dalı sıradaki soruyu çözdürür; son soruda tur biter. Bakma evresinde dolan sürede oyun önce kapıları kapatır (Görev 6). En uzun hâl (5 ev, 3 soru, bakma evresinde): `0.8 + 0.5 + 3 × (0.4 + 0.4 + 0.6)` ≈ 5,5 sn + satır. Zorlanan tur kayda yazılmaz (2. plan).
- **Gösterim turu:** gösterim verisi tek sorudur; çözüm turu bitirir, bu görevin dalları işlemez.
- Kayık ve Kilim `solves_per_step()` için `false` döner; davranışları değişmez.

- [ ] **Step 1: Testleri yaz**

```gdscript
const Homes: GDScript = preload("res://scenes/games/memory_homes/memory_homes.gd")
const INSTR: String = "vo.bulmaca.memory_homes.yonerge"
const COZUM: String = "vo.genel.cozum"

func _g() -> PuzzleGame:
	return _runner.current_game() as PuzzleGame

func _idle() -> void:
	await wait_process_frames(1)
	await wait_until(func() -> bool: return (not _runner.is_feedback_busy() and _playable()) or _summary.size() > 0, 8.0)

func _to_ask() -> void:
	_g().press_day_button()
	await wait_until(func() -> bool: return _g().stage() == Homes.Stage.ASK and _playable(), 8.0)

func _hint() -> void:
	_runner.hint_button().pressed.emit()
	await _idle()

func _wrong() -> void:
	_g().call("_debug_answer", false)
	await _idle()

func _right() -> void:
	_g().tap_house(_g().correct_house())
	await _idle()

func _said_count(prefix: String) -> int:
	var n: int = 0
	for id: String in _fake.said:
		if id.begins_with(prefix):
			n += 1
	return n

func test_first_visit_shows_base_demo_then_three_puzzles() -> void:
	await _start(1, _rec(1, [], []))
	assert_eq([_runner.round_count(), _runner.phase()], [4, _runner.Phase.DEMO_TURN])
	assert_eq(_runner.peg_line().call("token"), "home")
	for i: int in 4:
		await _solve()
	assert_eq(_summary, {"game": GAME, "time_up": false, "soft": false, "played": 3})
	assert_eq(int(_progress.puzzle_record(_pid, GAME)["step"]), 2)
	assert_eq(_fake.said.count(INSTR), 1)

func test_solution_button_solves_question_and_returns_to_playing() -> void:
	await _start(1, _rec(2, [], ["base"]))                # 3 ev, 2 soru
	await _to_ask()
	await _hint()
	await _hint()
	assert_eq(_runner.help_level(), 2)
	_runner.hint_button().pressed.emit()                  # üçüncü basış: çözüm
	await wait_until(func() -> bool: return _g().question() == 1 and _playable(), 8.0)
	assert_eq([_runner.phase(), _runner.help_level(), _g().runner_hold], [_runner.Phase.PLAYING, 0, false])
	assert_eq(_g().help_shown, 0)
	assert_eq(_fake.said.count(COZUM), 1)
	assert_eq(_runner.peg_line().call("done_count"), 0, "tur bitmedi")
	await _right()                                        # ikinci soruyu çocuk bulur
	var r: Dictionary = _progress.puzzle_record(_pid, GAME)
	assert_eq([int(r["step"]), r["recent"], (r["seen"] as Array).size()], [1, [], 1], "çözüm gösterildi: basamak iner")
	assert_true(_fake.said.has("vo.ovgu.birlikte"))

func test_third_wrong_solves_question_then_wrongs_count_again() -> void:
	await _start(1, _rec(4, [], ["base"]))                # 5 ev, 3 soru      (S8): _rec(5, …)
	await _to_ask()
	await _wrong()
	await _wrong()
	assert_eq(_runner.help_level(), 1)
	_g().call("_debug_answer", false)                     # üçüncü yanlış: çözüm
	await wait_until(func() -> bool: return _g().question() == 1 and _playable(), 8.0)
	assert_eq([_runner.phase(), _runner.help_level()], [_runner.Phase.PLAYING, 0])
	assert_eq(_said_count("vo.genel.tekrar_dene_"), 1)
	await _wrong()                                        # yeni soruda ilk yanlış yeniden sayılır
	assert_eq(_said_count("vo.genel.tekrar_dene_"), 2, "sayaç soru başına sıfırlandı")
	assert_eq(_runner.help_level(), 0)

func test_two_solutions_in_one_round_record_once() -> void:
	await _start(1, _rec(2, [], ["base"]))
	await _to_ask()
	for q: int in 2:
		await _hint()
		await _hint()
		_runner.hint_button().pressed.emit()
		await wait_until(func() -> bool: return _g() == null or _g().question() != q or _summary.size() > 0 or _runner.current_round_index() > 0, 8.0)
	await wait_until(func() -> bool: return _runner.current_round_index() == 1 and _playable(), 10.0)
	var r: Dictionary = _progress.puzzle_record(_pid, GAME)
	assert_eq([_fake.said.count(COZUM), (r["seen"] as Array).size(), int(r["step"])], [2, 1, 1], "iki çözüm, tek kayıt, bir basamak")

func test_solution_round_is_never_clean() -> void:
	await _start(1, _rec(2, [1, 1], ["base"]))            # bir temiz daha gelse basamak 3 olurdu
	await _to_ask()
	for i: int in 3:
		_runner.hint_button().pressed.emit()
		await wait_process_frames(1)
		await wait_until(func() -> bool: return not _runner.is_feedback_busy() and _playable(), 8.0)
	await _right()
	assert_eq(int(_progress.puzzle_record(_pid, GAME)["step"]), 1, "çözümden sonra ilk dokunuşta doğru da olsa tur temiz değildir")

func test_help_level_resets_per_question() -> void:
	await _start(1, _rec(2, [], ["base"]))
	await _to_ask()
	await _hint()
	assert_eq(_runner.help_level(), 1)
	await _right()
	assert_eq([_runner.help_level(), _g().help_shown], [0, 0])
	await _hint()
	assert_eq(_runner.help_level(), 1, "yeni soruda yardım yeniden 1'den başlar")

func test_hint_while_looking_is_not_help() -> void:
	await _start(1, _rec(2, [], ["base"]))
	_runner.hint_button().pressed.emit()
	await wait_process_frames(2)
	assert_eq([_runner.help_level(), _runner.phase(), _g().help_used, _g().ring_swells()], [0, _runner.Phase.PLAYING, false, 1])
	assert_false(_fake.said.has("vo.genel.ipucu"))

func test_forced_solution_solves_all_questions_and_is_not_recorded() -> void:
	await _start(1, _rec(4, [], ["base"]))                # (S8): _rec(5, …)
	await _to_ask()
	_set_remaining(0)
	_runner._on_limit_reached()
	for i: int in 61:
		_runner._tick_grace(1.0)
	await wait_until(func() -> bool: return _summary.size() > 0, 12.0)
	assert_eq([_summary["time_up"], _summary["played"]], [true, 0])
	assert_eq(_fake.said.count(COZUM), 1, "satır bir kez")
	var r: Dictionary = _progress.puzzle_record(_pid, GAME)
	assert_eq([int(r["step"]), (r["seen"] as Array).size()], [4, 0], "zorlanan tur basamağı düşürmez")   # (S8): 5

func test_forced_solution_while_looking() -> void:
	await _start(1, _rec(5, [], ["base", "swap"]))        # yer değiştirmeli, çocuk hâlâ bakıyor   (S8): _rec(4, …)
	_set_remaining(0)
	_runner._on_limit_reached()
	for i: int in 61:
		_runner._tick_grace(1.0)
	await wait_until(func() -> bool: return _summary.size() > 0, 12.0)
	assert_true(bool(_summary["time_up"]))
	assert_eq(int(_progress.puzzle_record(_pid, GAME)["step"]), 5)   # (S8): 4

func test_swap_demo_inserted_when_step_reaches_five() -> void:
	await _start(1, _rec(4, [1, 1], ["base"]))            # (S8): _rec(3, [1, 1], ["base"])
	assert_eq(_runner.round_count(), 3)
	await _solve()                                        # üçüncü temiz: yer değiştirmeli basamak
	assert_eq(_runner.round_count(), 4, "gösterim turu kuyruğa girdi")
	assert_eq([_runner.phase(), _runner.watch_mode()], [_runner.Phase.DEMO_TURN, "swap"])
	assert_true(MemoryHomes.is_swap((_g() as Object).get("params")))
	assert_eq(_fake.said.count(INSTR), 1, "ziyaretin ortasında yönerge yeniden okunmaz")
	await _solve()                                        # çocuk gösterim köyünü bitirir
	assert_true(_progress.puzzle_demo_seen(_pid, GAME, "swap"))
	assert_eq(_runner.peg_line().call("done_count"), 1, "gösterim mandala sayılmaz")

func test_swap_demo_not_repeated_once_seen() -> void:
	await _start(1, _rec(5, [], ["base", "swap"]))        # (S8): _rec(4, …)
	assert_eq([_runner.round_count(), _runner.phase()], [3, _runner.Phase.PLAYING])

func test_home_during_swap_demo_keeps_unseen() -> void:
	await _start(1, _rec(5, [], ["base"]))                # (S8): _rec(4, …)
	assert_eq(_runner.watch_mode(), "swap")
	_runner.get_node("TopBar/HomeButton").pressed.emit()
	await wait_process_frames(2)
	assert_false(_progress.puzzle_demo_seen(_pid, GAME, "swap"))

func test_homes_set_leaves_lesson_progress_untouched() -> void:
	await _start(1, _rec(1, [], ["base"]))
	var before: Dictionary = (_save.data["profiles"][0] as Dictionary).duplicate(true)
	for i: int in 3:
		await _solve()
	var after: Dictionary = (_save.data["profiles"][0] as Dictionary).duplicate(true)
	for k: String in ["nodes", "outcomes", "stickers", "sticker_days", "decor", "decor_count", "bilge_turns"]:
		assert_eq(after[k], before[k], k)
```

`_set_remaining` 3. plandaki gibidir (`test_break_flow.gd`'den). `params` oyunun `setup`'ta sakladığı sözlüktür (`MiniGame.params`; ad farklıysa testte o ad kullanılır).

- [ ] **Step 2: Çalıştır** → FAIL (ilk test `token` yüzünden Görev 9'a kadar kırmızı kalır; öbürleri bu görevde yeşile döner).
- [ ] **Step 3: `_reset_step` ve `_on_hint_pressed` değişikliğini uygula.**
- [ ] **Step 4: Çalıştır** → `test_puzzle_runner_homes` (ilk test hariç), `test_puzzle_runner`, `test_puzzle_runner_rug`, `test_puzzle_limit`, `test_runner_hooks` PASS. **Kayık ve Kilim testlerinde tek satır değişmez;** değişmesi gerekiyorsa dur.
- [ ] **Step 5: Commit** — `feat(bulmaca): çalıştırıcıda soru başına çözüm ve yardım sıfırlama`.

---

## Görev 9: Ziyaret: mandal parçası, kapanış, koy yuvası, yerleşim (PR 4)

**Files:**
- Modify: `scenes/components/peg_line.gd`, `scenes/ui/puzzle_outro.gd`, `scenes/ui/puzzle_runner.gd`, `scenes/ui/puzzle_cove.gd`, `tools/ui_screenshots.gd`, `docs/qa-checklist.md`, `tests/integration/test_puzzle_cove.gd`
- Test: `tests/integration/test_puzzle_runner_homes.gd`, `test_puzzle_cove.gd`, `test_puzzle_runner.gd`

**Interfaces (Produces):**

```gdscript
# puzzle_runner.gd
PEG_TOKEN["memory_homes"] = "home"

# puzzle_outro.gd  (game == "memory_homes")
const HOME_POS: Array[Vector2] = [Vector2(370, 400), Vector2(830, 400), Vector2(1290, 400)]   # 260x360 evler
const HOME_ROOFS: Array[int] = [0, 1, 4]
const HOME_ANIMALS: Array[String] = ["item.hayvan.tavsan", "item.hayvan.kedi", "item.hayvan.ordek"]
const DAWN_S: float = 1.0                  # gece örtüsü kalkar
const HOME_OPEN_AT: Array[float] = [1.0, 1.5, 2.0]   # kapılar sırayla açılır

# puzzle_cove.gd
SLOTS["memory_homes"] = Vector2(310, 190);  SLOT_FIGURE["memory_homes"] = "item.bulmaca.koy_evler"
const PEDESTAL_KEY: String = "item.bulmaca.kaide"
```

**Kurallar:**
- **Mandal parçası `"home"`:** asılı küçük ev (40×52): `ClayStyle.IVORY` gövde (40×30), üstünde `ClayStyle.EMBER` üçgen çatı, ortada `ClayStyle.COCOA` kapı. `peg_line.gd`'nin `set_token`'ına eklenir.
- **Kapanış (spec §4.3: "sabah olur, bütün hayvanlar kapıya çıkar"; süreler 2. plan Görev 12'deki `OUTRO_S = 3.5`, `REST_S = 2.0`):** üç ev `HOME_POS`'ta, çatıları `HOME_ROOFS`, kapılar kapalı, üstte gece örtüsü (`NIGHT_TINT`). `0,0`'da `sfx.toy_whoosh`, örtü `DAWN_S`'de kalkar. `HOME_OPEN_AT` anlarında kapılar soldan sağa `0,4` sn'de açılır, her birinde `sfx.toy_wood`, kapıda `HOME_ANIMALS` hayvanı görünür. `WAVE_AT_S`'de (2,4) üç hayvan birlikte el sallar (0,6) ve `sfx.toy_bell` çalar. `2.4 + 0.6 = 3.0 ≤ 3.5`. Sahne her seferinde aynıdır. Düğüm adları `Home0…2`, `Animal0…2`. Hareketi azalt: gündüz, üç kapı açık, hayvanlar kapıda, `sfx.toy_bell` bir kez. Bilge'nin satırı aynıdır (`vo.bilge.istek.oldu`).
- **Koy yuvası:** `(310, 190)`. Figür dokusu yoksa kodla: yan yana iki küçük ev (`HomeArt.draw_house`, 130×180, çatı 0 ve 1, kapılar kapalı); `AssetImage`'ın yazılı yer tutucusu kullanılmaz. Dokununca `vo.bulmaca.memory_homes.ad` okunur ve oyun açılır (2. planın `tap_game`'i).
- **Kaide:** yuvaların kil tabanı, `PEDESTAL_KEY` dokusu varsa o dokuyla (360×90'a sığdırılır), yoksa 2. planın elipsiyle çizilir. Üç yuvada da aynıdır.
- `test_cove_shows_only_loaded_games_without_labels` içindeki `assert_eq(cove.slot_button("memory_homes"), null)` satırı **silinir;** Görev 2'de eklenen `test_cove_skips_loaded_game_without_slot` silinir. Koy artık üç yuvalıdır.

- [ ] **Step 1: Testleri yaz**

```gdscript
# tests/integration/test_puzzle_runner_homes.gd (devam)
func test_homes_layout_clear_of_bilge_and_buttons_all_ratios() -> void:
	await _start(1, _rec(4, [], ["base"]))                # 5 ev      (S8): _rec(5, …)
	var g: PuzzleGame = _g()
	for view: Vector2 in [Vector2(1920, 1080), Vector2(2400, 1080), Vector2(1920, 1440)]:
		_runner.size = view
		await wait_process_frames(2)
		var origin: Vector2 = (_runner.get_node("Host/GameArea") as Control).get_global_rect().position
		var parts: Array[Rect2] = [Rect2(origin + Homes.BALLOON_RECT.position, Homes.BALLOON_RECT.size),
			Rect2(origin + Homes.DAY_BUTTON_RECT.position, Homes.DAY_BUTTON_RECT.size),
			Rect2(origin + Homes.BUSH_RECT.position, Homes.BUSH_RECT.size)]
		for i: int in g.house_count():
			parts.append(Rect2(origin + g.house_rect(i).position, g.house_rect(i).size))
		var blockers: Array[Rect2] = [_runner.hint_button().get_global_rect(), (_runner.get_node("Bilge") as Control).get_global_rect(),
			(_runner.get_node("TopBar/HomeButton") as Control).get_global_rect(), (_runner.get_node("TopBar/ReplayButton") as Control).get_global_rect(),
			_runner.peg_line().get_global_rect()]
		for part: Rect2 in parts:
			assert_true(Rect2(Vector2.ZERO, view).encloses(part), "ekranda: %s" % view)
			for b: Rect2 in blockers:
				assert_false(part.intersects(b), "çakışma: %s" % view)

func test_homes_outro_morning_and_animals_at_doors() -> void:
	var o: Control = _outro()
	o.set("game", "memory_homes")
	o.call("play", 0.05, true)
	assert_eq(o.find_children("Home*", "", true, false).size(), 3)
	assert_eq(o.find_children("Animal*", "", true, false).size(), 3)
	assert_eq(o.find_children("Boat*", "", true, false).size() + o.find_children("Rug*", "", true, false).size(), 0)
	assert_eq(_fake.sfx.count("sfx.toy_bell"), 1)
	assert_false(o.call("is_playing"), "hareketi azalt: bitmiş hâl durağan")
```

```gdscript
# tests/integration/test_puzzle_runner.gd
func test_peg_line_home_token() -> void:
	var peg: Control = load("res://scenes/components/peg_line.gd").new()
	add_child_autofree(peg)
	peg.call("set_token", "home")
	assert_eq(peg.call("token"), "home")

# tests/integration/test_puzzle_cove.gd
func test_cove_has_three_slots_without_labels() -> void:
	var cove: Control = _open()
	var boat: Rect2 = cove.slot_button("slide_boat").get_global_rect()
	var homes: Button = cove.slot_button("memory_homes")
	assert_not_null(homes)
	assert_not_null(cove.slot_button("matrix_rug"))
	assert_eq(homes.size, Vector2(420, 380))
	assert_eq(homes.get_global_rect().position - boat.position, Vector2(310, 190) - Vector2(1230, 190))
	assert_eq(cove.find_children("PlaceholderLabel", "Label", true, false).size(), 0)
	assert_eq(cove.find_children("*", "Label", true, false).size(), 0, "koyda yazı yok")

func test_tap_homes_says_name_then_opens_puzzle() -> void:
	var cove: Control = _open()
	_progress.mark_puzzle_demo(_app.profile_id, "memory_homes", "base")
	cove.tap_game("memory_homes")
	await wait_until(func() -> bool: return _app.current_scene_name() == "puzzle", 4.0)
	assert_eq(_fake.said.count("vo.bulmaca.memory_homes.ad"), 1)
	await wait_until(func() -> bool: return (_screen() as Control).current_game() != null, 6.0)
	assert_eq((_screen() as Control).current_game().call("house_count"), 2)
```

`_outro()` 3. planın `test_puzzle_runner_rug.gd`'sindeki yardımcıdır; bu dosyaya kopyalanır.

- [ ] **Step 2: Çalıştır** → FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → `test_puzzle_runner_homes` (hepsi), `test_puzzle_runner`, `test_puzzle_runner_rug`, `test_puzzle_limit`, `test_puzzle_cove`, `test_map_cove` PASS.
- [ ] **Step 5: `tools/ui_screenshots.gd`'ye çekim ekle** (`27_puzzle_runner_homes`: ikinci köy, bir mandal parçası asılı; `27b_puzzle_outro_homes`); `23_puzzle_cove` yeniden çekilir (üç yuva). Eksik asset raporu: beş yeni görsel anahtarı listede, başka artış yok.
- [ ] **Step 6: `docs/qa-checklist.md`'nin "Bulmaca Koyu (geliştirme derlemesi)" başlığına ekle:** koy → Kim Nerede? → gösterim → üç köy → kapanış → koy; bakma evresinde iki dakika beklemek (hiçbir şey kapanmaz, halka bir kez kabarır); yanlış kapının içindekini gösterip solması; ipucu düğmesi bakarken (güneş halkası), sorarken 1. düzey (2 evde bakış, 5 evde iki kapı solar), 2. düzey (balonda çatı), 3. basışta kapı açılır ve **oyun sıradaki soruyla sürer;** profil kaydında basamak 5 yapılarak yer değiştirme gösterimi ve yürüyüş; **1. sınıf profili ve medya sesi kapalıyken** gösterimden kapanışa yetişkinsiz oynanması; Hareketi azalt açıkken ok, hale ve durağan kapanış; günlük süre bakma evresinde dolunca 60 sn sonra kapıların kapanıp soruların kendiliğinden çözülmesi ve oturum sonu; yayın derlemesinde koyun görünmemesi.
- [ ] **Step 7: Tam paket, commit, PR** — `feat(bulmaca): Kim Nerede? koyda (mandal parçası, kapanış, yuva)`. PR 4 açıklamasına: üç ekran görüntüsü, eksik görsel notu, tam paket sonucu.

---

## Görev 10: Veli ayarı, "Bugün" satırı, paneldeki gizlilik satırı (PR 5)

**Dal:** `feat/bulmaca-koyu-veli`

**Files:**
- Modify: `scenes/ui/parent_panel.gd` (`_build_sound`, `today_text`, `_build_time`'ın Bugün kartı, `_build_privacy`), `content/strings.tr.json`, `tools/ui_screenshots.gd`, `docs/qa-checklist.md`
- Test: `tests/integration/test_parent_flow.gd`

**Kapı:** bu görevin eklediği her düğüm ve metin yalnız `PuzzleConfig.visible(app.content.debug_build)` doğruyken kurulur. Yayın derlemesinde panel bugünküyle **aynıdır** (tek fark: "Ses ve ekran" kaydırma kutusundadır, aşağıda).

**Interfaces (Produces):**

```gdscript
# parent_panel.gd
func puzzles_visible() -> bool                 # PuzzleConfig.visible(app.content.debug_build)
func today_puzzle_text() -> String             # dersle birlikte bulmaca oynandıysa ikinci satır; yoksa ""
func today_puzzle_note() -> String             # o gün bulmaca oynandıysa not; yoksa ""
func puzzle_names(games: PackedStringArray) -> String   # «Kayık Yolu», «Eksik Kilim» ve «Kim Nerede?»
# düğüm: Toggle_puzzles_enabled (yalnız puzzles_visible() iken)
```

**Yeni metinler (`content/strings.tr.json`):**

| Anahtar | Metin |
|---|---|
| `puzzle.slide_boat.name` | `Kayık Yolu` |
| `puzzle.matrix_rug.name` | `Eksik Kilim` |
| `puzzle.memory_homes.name` | `Kim Nerede?` |
| `parent.puzzle_name_quoted` | `«{name}»` |
| `parent.puzzles_desc` | `Haritadaki küçük koyda dersin dışında bulmaca oyunları vardır: {games}. Yarış yok, puan yok; günlük süre sınırı koyda da geçerlidir. Kapatırsanız koy haritada görünmez, çocuğun kaldığı yer saklanır.` |
| `parent.puzzles_note` | `Bulmaca oyunları eğlence içindir; zekâ ya da yetenek ölçmez.` |
| `parent.today_puzzles_only` | `{name} bugün Bulmaca Koyu'nda {games} oynadı.` |
| `parent.today_puzzles` | `Bulmaca Koyu'nda {games} oynadı.` |
| `parent.today_puzzles_where` | `İsterseniz «Ses ve ekran» bölümünden kapatabilirsiniz.` |
| `parent.privacy_on_device_puzzles` | `Çocuk profilleri (hayvan avatarı, isteğe bağlı takma ad, sınıf), oyun ilerlemesi (bulmaca oyunlarında kalınan yer dahil) ve ayarlar yalnızca bu cihazda saklanır. Uygulamayı silmek hepsini siler; bir profil "Profil ve yedek" bölümünden tek başına da silinebilir.` |

Ayarın etiketi mevcut `region.bulmaca_koyu` ("Bulmaca Koyu") anahtarıdır; yeni etiket anahtarı açılmaz.

**Kurallar:**
- **Ayar (spec §7):** "Ses ve ekran" bölümünde "Hareketi azalt"tan sonra, "Bilge'nin deneme turları"ndan önce; `TOGGLES`'taki düğmelerle aynı biçimde kurulur, düğüm adı `Toggle_puzzles_enabled` (`TOGGLES` döngüsündeki düğmelerin bugün adı yoktur; döngüye `cb.name = "Toggle_" + key` eklenir, testler sırayı böyle denetler), başlangıç değeri `app.progress.puzzles_enabled()`; değişince `set_toggle("puzzles_enabled", on)` (ayar `settings.puzzles_enabled`'a yazılır ve kaydedilir; 2. plan Görev 5). Bütün sınıflarda görünür; cihaz geneldir. Altında iki satır (`_wrap_label`, `FONT_SMALL`, `SOFT_COLOR`): `parent.puzzles_desc` (`{games}` = `puzzle_names(app.content.puzzle_games())`) ve `parent.puzzles_note`.
- **Taşma:** bölüm üç kaydırıcı, üç ya da dört anahtar ve açıklamalarla 1080 px'lik ekrana sığmayabilir. `_build_sound` içeriğini `_card(c)` yerine `_scroll_card(c)` ile kurar (öteki uzun bölümlerin kullandığı kap). Bu değişiklik kapıdan bağımsızdır.
- **`puzzle_names`:** `PuzzleConfig.GAMES` sırasıyla (Kayık Yolu, Eksik Kilim, Kim Nerede?), her ad `parent.puzzle_name_quoted` ile, `_join_names` ile birleştirilir. `GAMES`'te olmayan ad atılır.
- **Bugün kartı (dört durum):** `games = app.progress.puzzles_on_day(_today_pid, bugün)`; kapı kapalıysa `games` boş sayılır.

| Ders | Bulmaca | `today_text()` | `today_puzzle_text()` | `today_puzzle_note()` |
|---|---|---|---|---|
| yok | yok | `parent.today_none` (değişmez) | `""` | `""` |
| var | yok | `parent.today_subjects` (değişmez) | `""` | `""` |
| yok | var | `parent.today_puzzles_only` | `""` | not |
| var | var | `parent.today_subjects` | `parent.today_puzzles` | not |

  Not: `parent.puzzles_note`; ayar açıksa (`app.progress.puzzles_enabled()`) arkasına boşlukla `parent.today_puzzles_where` eklenir. Kartta sıra: başlık, `today_text()`, (varsa) `today_puzzle_text()` (`FONT_BODY`), (varsa) not (`FONT_SMALL`, `SOFT_COLOR`), evde önerisi. Basamak, doğru sayısı, süre, karşılaştırma **gösterilmez.**
- **Evde önerisi değişmez.** Yalnız bulmaca oynanan günde `subjects_on_day` boştur; `ParentSummary.pick_home_activity` bugünkü gibi bütün satırlardan seçer. Bulmacaya özgü "evde deneyin" metni yazılmaz (fayda iddiası olurdu).
- **Yedek ve silme metinleri değişmez.** `parent.backup_hint` ("Bütün profiller, ilerleme ve ayarlar…"), `parent.privacy_backup` ve `parent.delete_confirm` ("…tüm ilerlemesi…") bulmaca kaydını zaten kapsar: kayıt profilin içindedir, yedekle gider, profille silinir (2. plan Görev 5'in testleri). Kapsam testle sabitlenir.
- **Gizlilik bölümü:** `_build_privacy`'nin anahtar listesinde, kapı açıkken `parent.privacy_on_device` yerine `parent.privacy_on_device_puzzles` kullanılır. `parent.privacy_voice` değişmez (cihaz sesini zaten anlatır).

- [ ] **Step 1: Testleri yaz** (`tests/integration/test_parent_flow.gd`; `_login_named(nick, grade)`, `_play_today(id, codes)`, `_open_panel()`, `_open_today_panel()` dosyadaki yardımcılardır ve imzaları değişmez; `_tab(section)` bu görevde eklenir)

```gdscript
func _puzzle_today(game: String) -> void:
	_progress.note_puzzle(_app.profile_id, game, "s1.p01#0", true, false)

func _tab(section: String) -> Control:
	var panel: Node = _open_panel()
	panel.select_tab(section)
	await wait_process_frames(2)
	return panel as Control

func _labels_text(root: Node) -> String:
	var parts: PackedStringArray = PackedStringArray()
	for l: Node in root.find_children("*", "Label", true, false):
		parts.append((l as Label).text)
	return "\n".join(parts)

func test_puzzle_toggle_sits_between_motion_and_bilge_and_saves() -> void:
	_login(1)
	_db.load_puzzles("res://content/puzzles")
	var panel: Control = await _tab("sound")
	var t: BaseButton = panel.find_child("Toggle_puzzles_enabled", true, false) as BaseButton
	assert_not_null(t)
	assert_true(t.button_pressed, "varsayılan açık")
	assert_true(t.size.y >= 128.0)
	var motion: Control = panel.find_child("Toggle_reduce_motion", true, false) as Control
	assert_gt(t.get_global_rect().position.y, motion.get_global_rect().position.y)
	var text: String = _labels_text(panel)
	assert_true(text.contains("«Kayık Yolu», «Eksik Kilim» ve «Kim Nerede?»"))
	assert_true(text.contains("Bulmaca oyunları eğlence içindir; zekâ ya da yetenek ölçmez."))
	panel.set_toggle("puzzles_enabled", false)
	assert_false(_progress.puzzles_enabled())
	assert_eq(_save.data["settings"]["puzzles_enabled"], false)

func test_today_card_four_cases() -> void:
	var id: String = _login_named("Ece", 1)
	var panel: Node = _open_today_panel()
	assert_eq([panel.today_text(), panel.today_puzzle_text(), panel.today_puzzle_note()], ["Bugün Ece için kayıtlı bir ders yok.", "", ""])
	_puzzle_today("matrix_rug")
	assert_eq(panel.today_text(), "Ece bugün Bulmaca Koyu'nda «Eksik Kilim» oynadı.")
	assert_eq(panel.today_puzzle_text(), "")
	assert_eq(panel.today_puzzle_note(), "Bulmaca oyunları eğlence içindir; zekâ ya da yetenek ölçmez. İsterseniz «Ses ve ekran» bölümünden kapatabilirsiniz.")
	_play_today(id, ["MAT.1.1.1", "T.1.1.1"])
	_puzzle_today("slide_boat")
	assert_eq(panel.today_text(), "Ece bugün Matematik ve Türkçe çalıştı.")
	assert_eq(panel.today_puzzle_text(), "Bulmaca Koyu'nda «Kayık Yolu» ve «Eksik Kilim» oynadı.", "sıra sabit: oynanış sırası değil")

func test_today_note_drops_where_when_setting_is_off() -> void:
	_login_named("Ece", 2)
	_puzzle_today("memory_homes")
	_save.data["settings"]["puzzles_enabled"] = false
	var panel: Node = _open_today_panel()
	assert_eq(panel.today_puzzle_note(), "Bulmaca oyunları eğlence içindir; zekâ ya da yetenek ölçmez.")

func test_today_card_shows_no_score_or_step() -> void:
	_login_named("Ece", 2)
	_puzzle_today("slide_boat")
	var panel: Node = _open_today_panel()
	var card: Node = panel.find_child("TodayCard", true, false)
	# Evde önerisi güne göre değişir ve "basamak", "doğru" gibi ders sözcükleri taşıyabilir; denetim dışı.
	var text: String = _labels_text(card)
	var home: String = panel.today_home_text()
	if home != "":
		text = text.replace(home, "")
	assert_true(text.contains("Kayık Yolu"), "kart kuruldu")
	for bad: String in ["basamak", "puan", "doğru", "dakika", "%"]:
		assert_false(text.to_lower().contains(bad), bad)

func test_home_suggestion_unchanged_on_puzzle_only_day() -> void:
	_login_named("Ece", 2)
	var panel: Node = _open_today_panel()
	var before: String = panel.today_home_text()
	_puzzle_today("slide_boat")
	assert_eq(panel.today_home_text(), before)

func test_privacy_section_names_puzzle_record() -> void:
	_login(1)
	var panel: Control = await _tab("privacy")
	assert_true(_labels_text(panel).contains("bulmaca oyunlarında kalınan yer dahil"))

func test_release_build_shows_no_puzzle_text() -> void:
	if PuzzleConfig.PILOT_READY:
		pass_test("koy açıldı; kapı testi Görev 15'te kaldırıldı")
		return
	_db.debug_build = false
	_login_named("Ece", 2)
	_puzzle_today("slide_boat")
	for section: String in ["sound", "time", "privacy"]:
		var panel: Control = await _tab(section)
		assert_null(panel.find_child("Toggle_puzzles_enabled", true, false), section)
		var text: String = _labels_text(panel).to_lower()
		for bad: String in ["bulmaca", "kayık yolu", "eksik kilim", "kim nerede"]:
			assert_false(text.contains(bad), "%s: %s" % [section, bad])
		assert_eq([panel.today_puzzle_text(), panel.today_puzzle_note()], ["", ""])
		panel.queue_free()
	_db.debug_build = true

func test_puzzle_strings_avoid_forbidden_wording() -> void:
	var strings: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/strings.tr.json"))
	for k: String in strings:
		if k.begins_with("parent.puzzles") or k.begins_with("parent.today_puzzles") or k.begins_with("puzzle."):
			var t: String = str(strings[k]).to_lower()
			for bad: String in ["süre yok", "süre tutulmaz", "bilsem", "geliştirir", "artırır", "zekâsını", "iq"]:
				assert_false(t.contains(bad), "%s: %s" % [k, bad])
```

`today_text()` ve kardeşleri çağrıldıkları anda hesaplanır (kart yeniden kurulmadan); kartın düğümlerine bakan testlerde bulmaca kaydı panel açılmadan önce yazılır. `test_exit_and_buttons_inside_viewport_in_every_section` değişmeden geçmelidir.

- [ ] **Step 2: Çalıştır** → FAIL. **Step 3:** Uygula. **Step 4:** Çalıştır → `test_parent_flow`, `test_parent_summary`, `test_progress_export`, `test_a11y_screens` PASS.
- [ ] **Step 5: Ekran görüntüleri:** `tools/ui_screenshots.gd`'de veli paneli çekimlerine "Ses ve ekran" (ayar görünür) ve "Süre" (yalnız bulmaca günü; ders + bulmaca günü) eklenir. Bak: ayar ve iki açıklama satırı kaydırmadan görünüyor mu; görünmüyorsa PR açıklamasına yaz (kaydırma kabul edilen çözümdür).
- [ ] **Step 6: `docs/qa-checklist.md`'ye "Bulmaca Koyu — veli (geliştirme derlemesi)" başlığı:** ayarı kapat → harita fenersiz, koy ve bulmaca sahnesi açılmıyor, kayıt duruyor; aç → kaldığı basamaktan sürüyor; bir bulmaca bitir → Bugün kartında satır ve not; yedeği dışa aktar, profili sil, içe aktar → basamak geri geliyor; yayın derlemesinde hiçbiri yok.
- [ ] **Step 7: Tam paket, commit, PR** — `feat(veli): Bulmaca Koyu ayarı, Bugün satırı, gizlilik satırı (pilot anahtarının arkasında)`.

---

## Görev 11: Parti dosyası 110 (PR 6)

**Dal:** `docs/assets-110-bulmaca-koyu`

**Files:**
- Create: `asset-requests/110-bulmaca-koyu.md`
- Modify: `asset-requests/README.md` (durum tablosuna satır), `docs/assets/style-guide.md` (§3 tablosuna koy paleti)

**Önce sor (spec'in açık sorusu, üretimden ve bu PR'dan önce):** "Koyun görsellerinde yalnız kil aday mı üretilsin, yoksa stil rehberindeki gibi gerçekçi aday da istensin mi? Öneri: yalnız kil; aynı ekranda kil hayvanlarla duracaklar." Emrah "yalnız kil" derse dosyanın girişine "bu partide `STYLE_REAL` adayı üretilmez (Emrah, <tarih>)" yazılır; "gerçekçi de" derse her öğenin altına `STYLE_REAL` satırı eklenir.

**Kapsam: 14 görsel, 0 ses.** Üç planın bütün yer tutucu anahtarları tek partidedir (spec §8.6: aynı ışık ve palet). Spec 15–18 görsel öngörmüştü; 2. plan harita fenerini ve bölge ikonunu tek anahtarda birleştirdi, tek kaya biçimi yetti, çatılar kodla çizildi. Müzik ve efekt istenmez: koy `music.menu` ile, oyunlar mevcut efektlerle çalışır.

**Palet cümlesi** (`docs/assets/style-guide.md` §3 tablosuna "Bulmaca Koyu" satırı olarak eklenir; her promptun sonunda durur): `dominant palette: warm sunset coral and peach, calm teal sea, cream and sand, small lighthouse-red accents`

**Dosyanın biçimi** önceki partilerle aynıdır (giriş, özet tablo, numaralı promptlar, teslim kontrol listesi). Girişte: öncelik **ORTA**; görseller gelmeden oyun çalışır; hepsi insansızdır (`- **İnsan:** yok`); cansız nesnelerde yüz yok; görsellerde yazı, harf, rakam yok; üretim Emrah'ın "başla" sözüyle; seçim ve onay Emrah'ın.

| # | Anahtar | Dosya yolu | Oran | Ne | Ekranda |
|---|---|---|---|---|---|
| 1 | `region.bulmaca_koyu.icon` | `assets/images/regions/bulmaca_koyu/icon.png` | 1:1 | Kayalıkta çizgili deniz feneri | Haritada 220×202 |
| 2 | `region.bulmaca_koyu.bg` | `assets/images/regions/bulmaca_koyu/bg.png` | 16:9 | Gün batımında koy | Koy zemini; oyunlarda zemin |
| 3 | `item.bulmaca.koy_kayik` | `assets/images/items/bulmaca/koy_kayik.png` | 1:1 | Yelkenli küçük kayık (yandan) | Haritada sallanır; koy yuvası 300×260 |
| 4 | `item.bulmaca.koy_kilim` | `assets/images/items/bulmaca/koy_kilim.png` | 1:1 | Tezgâhta bir karesi eksik kilim | Koy yuvası |
| 5 | `item.bulmaca.koy_evler` | `assets/images/items/bulmaca/koy_evler.png` | 1:1 | Üç küçük ev | Koy yuvası |
| 6 | `item.bulmaca.kaide` | `assets/images/items/bulmaca/kaide.png` | 1:1 | Yuvarlak kil kaide | Yuvaların altında 360×90 |
| 7 | `item.bulmaca.kayik` | `assets/images/items/bulmaca/kayik.png` | 1:1 | Kayık, tam üstten, burnu yukarı | Tahtada 130 px |
| 8 | `item.bulmaca.kaya` | `assets/images/items/bulmaca/kaya.png` | 1:1 | Deniz kayası, tam üstten | Tahtada 130 px |
| 9 | `item.bulmaca.iskele` | `assets/images/items/bulmaca/iskele.png` | 1:1 | Kısa tahta iskele, tam üstten | Liman çentiği 130×114 |
| 10 | `item.bulmaca.dokuma` | `assets/images/items/bulmaca/dokuma.png` | 1:1 | Düz dokuma kumaş parçası | Kilim hücresi zemini 240 px |
| 11 | `item.bulmaca.ev` | `assets/images/items/bulmaca/ev.png` | 1:1 | Çatısız ev gövdesi, kapı boşluklu | 260×230 |
| 12 | `item.bulmaca.kapi` | `assets/images/items/bulmaca/kapi.png` | 3:4 | Üstü yuvarlak kapı kanadı | 150×190 |
| 13 | `ui.day_night` | `assets/images/ui/day_night.png` | 1:1 | Yarısı güneş, yarısı ay | Düğme 180 px |
| 14 | `ui.undo` | `assets/images/ui/undo.png` | 1:1 | Geriye giden iki ayak izi | Düğme 150 px |

**Promptlar** (dosyaya aynen yazılır; her biri stil bloğunu tam metin taşır ve palet cümlesiyle biter). Aşağıda `«SPRITE»`, `«SCENE»`, `«ICON»` kısaltmaları **yalnız bu planda** kullanılır; dosyada yerlerine `docs/assets/style-guide.md`'deki `STYLE_SPRITE`, `STYLE_SCENE`, `STYLE_ICON` bloklarının tam metni yazılır. `«P»` yukarıdaki palet cümlesidir.

1. `A small striped lighthouse standing on a tiny rounded grey rock islet, seen from slightly above and slightly from the front. Chubby tapering tower with three wide red bands on cream white, a small lantern room with warm honey-yellow glass and a little pointed red roof on top, a tiny arched door at the base. The lamp is not shining: no light beam, no glow, no rays. Tall narrow silhouette that reads clearly at small size. It has no face, no eyes and no mouth. «SPRITE» «P»`
2. `A calm small sea cove at sunset, seen from slightly above. A curved sandy beach runs along the bottom and both sides, gentle teal water fills the middle, a few rounded rocks sit at the far edges, a low warm sun touches the horizon at the top, soft orange and pink sky. Large open empty areas of calm water and sand in the center and across the whole middle of the picture for game elements. No boats, no houses, no lighthouse, no animals, no people. «SCENE» «P»`
3. `A small toy sailboat seen from the side: a chubby coral-red hull, one short mast and a single cream triangular sail, a tiny rope loop at the bow. No water, no waves, no flag. It has no face, no eyes and no mouth. «SPRITE» «P»`
4. `A small upright wooden weaving loom seen from the front holding a square rug made of four big plain coloured squares in a two by two grid: three squares are woven (coral, teal, cream) and the lower right square is missing, showing only bare vertical warp threads. Short fringe at the bottom edge. The squares are plain colour with no patterns and no symbols. It has no face, no eyes and no mouth. «SPRITE» «P»`
5. `Three tiny toy houses standing side by side in a row, seen from the front and slightly above: cream walls, each with a closed round-topped wooden door and no windows. The three roofs have clearly different shapes: the left one a pointed triangle roof in red, the middle one a round dome roof in blue, the right one a stepped block roof in yellow. No animals, no people, no plants. They have no faces, no eyes and no mouths. «SPRITE» «P»`
6. `A low round clay pedestal disc seen from slightly above so that its top is a wide flat ellipse: smooth sand-coloured top, slightly darker rounded rim. Completely empty top, nothing standing on it. It has no face, no eyes and no mouth. «SPRITE» «P»`
7. `A small toy rowboat seen from directly above (top-down view), pointed bow at the top of the picture and flat stern at the bottom: chubby coral-red hull, cream inside with two small wooden bench planks. No oars, no sail, no water, no person. It has no face, no eyes and no mouth. «SPRITE» «P»`
8. `A single rounded sea rock seen from directly above (top-down view): chunky grey-brown clay boulder with a few soft bumps and a small patch of green moss, roughly round outline that fills a square. No water, no starfish, no shells. It has no face, no eyes and no mouth. «SPRITE» «P»`
9. `A short wooden pier seen from directly above (top-down view): three chubby warm-brown planks side by side forming a small rectangle, with one round post at each of the four corners and a small rope ring on one post. No water, no boat, no person. It has no face, no eyes and no mouth. «SPRITE» «P»`
10. `A flat square patch of plain hand-woven wool cloth seen from directly above, filling almost the whole picture: even chunky basket weave in a single cream colour, soft visible threads, straight edges. Completely plain: no pattern, no stripes, no symbols, no fringe. It has no face, no eyes and no mouth. «SPRITE» «P»`
11. `The front wall of a small toy house with no roof, seen straight from the front: a chubby cream clay wall with a flat top edge, slightly rounded corners, and one large round-topped doorway opening in the middle showing a plain dark warm-brown empty inside. No door leaf, no roof, no chimney, no windows, no plants, no animals. It has no face, no eyes and no mouth. «SPRITE» «P»`
12. `A single closed wooden door leaf seen straight from the front: round-topped, made of three chubby vertical warm-brown planks, with one small round coral knob on the right side. No wall, no frame, no window, no keyhole. It has no face, no eyes and no mouth. «SPRITE» «P»`
13. `A round disc split down the middle into two halves: the left half is a bright yellow sun with short chunky rays on a light sky-blue field, the right half is a pale cream crescent moon with two tiny round dots on a deep night-blue field. It has no face, no eyes and no mouth. «ICON» «P»`
14. `Two chunky bare footprints one behind the other, both with the toes pointing to the left, the rear footprint slightly smaller and paler than the front one, in warm coral on a cream round button disc. No arrow, no shoes. «ICON» «P»`

**Öğe notları** (dosyada her öğenin "Açıklama" satırına): 2 — üç yuva `(310,190)`, `(770,630)`, `(1230,190)`'da 420×380 durur, oyunlarda evler `y 330–690`, tahta `x 440–1220` aralığındadır; bu alanlarda yoğun ayrıntı olmamalı. 4 — kareler düz renk; desen harf ya da rakama benzememeli. 5 — üç çatı oyundaki kodla çizilen çatılarla aynı biçim ailesinden. 7 — burun **yukarı** bakar; sahne dokuyu kayma yönüne döndürür (Görev 12'de denetlenir). 10 — hücre zemini olarak ortasından kırpılır. 11 ve 12 — kapı, gövdedeki boşluğu tam örtmeli (Görev 12'de üst üste konarak bakılır). 13 — düğme gündüz görünür; "gece yap" anlamı sözsüz gösterimle öğretilir. 14 — dairesel ok kullanılmaz (bu oyunda "tekrar dinle" demektir).

**Teslim kontrol listesi** (dosyanın sonuna): 14 PNG tabloda yazılı yollarda; sprite ve ikonlar şeffaf zeminli, sahne 16:9; hiçbirinde yazı, harf, rakam, insan, yüz yok; hepsi aynı ışık ve palette, mevcut kil hayvanların yanında yabancı durmuyor; 48 px'e küçültünce fener, kayık ve iki simge okunuyor; kapı gövdedeki boşluğu örtüyor; kayığın burnu yukarıda; model, sürüm, tohum ve prompt kaydı `docs/assets/image-provenance.jsonl`'de; `godot --headless --path . --import`, `import_presets.py`, yeniden `--import`, sonra `tools/missing_assets.gd` ile eksik listesinden çıktıkları doğrulandı.

- [ ] **Step 1:** Emrah'a "yalnız kil mi" sorusunu sor; yanıtı bekle.
- [ ] **Step 2:** `asset-requests/110-bulmaca-koyu.md`'yi yaz (kısaltmaların yerine tam stil blokları). Denetim: `grep -c "no text, no letters, no numbers, no watermark" asset-requests/110-bulmaca-koyu.md` → 14; `grep -c "«" asset-requests/110-bulmaca-koyu.md` → 0.
- [ ] **Step 3:** `asset-requests/README.md` durum tablosuna: `| 110 | Bulmaca Koyu: fener, koy, üç oyunun nesneleri, iki simge (14 görsel) | Orta | ⏳ Bekliyor |`. `docs/assets/style-guide.md` §3'e palet satırı.
- [ ] **Step 4: Commit, PR** — `docs(assets): parti 110 Bulmaca Koyu (14 görsel)`. PR açıklamasına: Emrah'ın kil yanıtı; "üretim ayrı 'başla' sözünü bekliyor".

---

## Görev 12: Görsel adayları ve yerleştirme (PR 7) — Emrah'ın "başla" sözünden sonra

**Dal:** `feat/assets-bulmaca-koyu`

**Bu görev Emrah sohbette açıkça "başla" demeden başlamaz** (PR 6'nın birleşmesi "başla" değildir). KAPI-2'de fener bulunmadıysa 1. öğe önce üretilir.

- [ ] **Step 1: Adaylar.** `uv run --project tools/imagegen python tools/imagegen/generate.py 110 --items 1-14` (yalnız izinli modeller: Z-Image Turbo, FLUX.2 [klein] 4B, ERNIE-Image-Turbo; arka plan silme BiRefNet). Her adayın kil temasına uyumu not edilir (style-guide §1.9). Emrah "gerçekçi de" dediyse `STYLE_REAL` adayları da.
- [ ] **Step 2: Ajanın ön elemesi** (`judging-rendered-images`): yazı, harf, rakam, yüz, insan olan aday atılır; 7. öğede burun yukarı mı; 11 + 12 üst üste konunca kapı boşluğu örtüyor mu; 13 ve 14 128 px'de okunuyor mu. Elenenler Emrah'a gösterilmez; neden elendikleri PR açıklamasına yazılır.
- [ ] **Step 3: Emrah seçer.** Adaylar sohbette gösterilir; Emrah her öğe için bir aday seçer ya da "yeniden" der. **Onaysız hiçbir görsel `assets/`'e girmez.**
- [ ] **Step 4: Yerleştir.** `approve.py 110 <öğe>=<tohum> …`; `godot --headless --path . --import`; `import_presets.py`; yeniden `--import`; `tools/missing_assets.gd` → 14 anahtar eksik listesinde değil.
- [ ] **Step 5: Yerinde bak.** `tools/ui_screenshots.gd` çekimleri yeniden alınır (harita, koy, üç oyun, üç kapanış). Bak: kayık dokusu kayma yönüne dönüyor mu (dönmüyorsa `slide_boat.gd`'de dokunun "yukarı = 0°" kabulü düzeltilir, testiyle); koy zemini oyunlarda tahtanın ve evlerin okunmasını bozuyor mu (bozuyorsa oyun sahnelerinde zemin `modulate` ile %60'a soldurulur; spec §8.6 "oyunlarda bulanık kullanılır"); fener 220 px'de okunuyor mu; kodla çizilen çatılar kil gövdenin üstünde yabancı duruyor mu (duruyorsa dur ve Emrah'a göster: çatı görseli ek öğe olarak partiye eklenebilir).
- [ ] **Step 6: Boyut.** `godot --headless --path . --export-debug "Android" build/android/bilgi-adasi-debug.apk` → boyutu PR açıklamasına yaz; 1.1.0 debug APK'sına göre artış **8 MB'ı geçiyorsa dur** (Görev 16'nın ölçütü).
- [ ] **Step 7: Tam paket, commit, PR** — `feat(assets): parti 110 Bulmaca Koyu görselleri (Emrah onaylı)`. `asset-requests/README.md` satırı "✅ Tamam (model, tarih)" olur. PR açıklamasına: önce/sonra çekimleri, model ve tohum kaydı, APK boyutu.

---

## Görev 13: Pilot gözlem paketi (PR 8)

**Dal:** `docs/bulmaca-koyu-b4`

**Files:**
- Create: `docs/pilot/bulmaca-koyu-b4.md` (protokol, onam metni, form), `docs/pilot/.gdignore` (boş)

**Pilotun biçimi (spec §9 B4: "Koy derslerin yerini alıyor mu, hangi oyun seviliyor?"):**
- **Derleme:** geliştirme derlemesi (koy yalnız orada görünür); bir Android telefon (`--export-debug`, USB ile kurulur) ve bir iPhone (Xcode'dan kurulur). Mağazaya, TestFlight'a ya da Play test kanalına **yüklenmez.** Ölçüm, günlük, ekran kaydı yoktur; uygulama ağ isteği yapmaz.
- **Çocuklar:** 4–6 çocuk; her sınıftan (1, 2, 3) en az biri; en az biri okumayı bilmeyen. Onam ve rıza `docs/gozlem-protokolu.md`'deki gibi alınır; **1. planın onam kâğıdı burada kullanılmaz** (tek ziyareti ve 35 dakikayı anlatır), aşağıdaki metin imzalanır. Çocuğun adı hiçbir yere yazılmaz.
- **İki oturum,** aynı çocukla en az üç gün arayla, her biri 15 dakika, **serbest:** yetişkin "istediğini oyna" der, yönlendirmez. Her çocuğa yeni profil açılır (kendi sınıfı); ikinci oturumda aynı profil. İlk oturumda çocuk koya 5 dakika içinde kendiliğinden girmezse yetişkin yalnız "şuraya da bakabilirsin" der ve formda işaretler.
- **Ayarlar:** çocukların yarısında medya sesi açık, yarısında kısık; bir çocukta "Hareketi azalt" açık; bir oturumda günlük süre sınırı 15 dakikaya alınır (süre sonu görülsün).
- **Cihaz sesi (spec §8.8):** pilottan önce Emrah iki cihazda 10 `tts_only` satırı sesli ve sessiz dinler; Türkçe ses yoksa altyazının göründüğünü ve oyunun oynanabildiğini dener.

**Onam metni** (`docs/pilot/bulmaca-koyu-b4.md`'ye aynen; 1. planın metninden yalnız amaç, süre ve profil cümleleri farklıdır):

```
VELİ ONAMI

Bilgi Adası, 6–9 yaş için ücretsiz ve açık kaynak bir eğitim oyunudur. Oyuna eklenen
bulmaca oyunlarının çocuklar için anlaşılır olup olmadığını ve derslerin yerini alıp
almadığını görmek istiyorum.

Ne yapacağım: Çocuğunuzla iki ayrı günde 15'er dakika geçireceğim. Oyunun henüz
yayımlanmamış sürümünü benim cihazımda, istediği gibi oynayacak. Ben yanında oturup
izleyeceğim. Oyundaki ilerlemesi iki gün arasında yalnızca bu cihazda, adsız bir profilde
durur; ikinci günden sonra silerim.

Ne yazacağım: Yalnızca elle not tutarım. Notta çocuğunuzun adı, okulu ya da sağlık
bilgisi yer almaz; yalnızca yaş bandı (6–7 ya da 8–9), sınıfı ve okumayı bilip bilmediği
yazar. Ses, görüntü ya da ekran kaydı almam. Uygulama internete bağlanmaz ve veri toplamaz.

Notlara ne olacak: Bütün çocukların notlarını adsız tek bir özette toplar, sonra kâğıt
notları imha ederim. Özeti hazırlarken bir yapay zekâ yardımcısı kullanırım. Oyun açık
kaynak olduğu için özet internette herkese açık yayımlanır; içinde çocuğunuzu tanıtacak
bir bilgi olmaz, söylediği bir söz adsız yer alabilir. Bu onam kâğıdı bende kalır,
kimseyle paylaşılmaz.

Çocuğunuzun hakları: Çocuğunuza da her iki gün ayrıca sorarım. İstediği an bırakabilir;
bırakırsa devam etmesi için ısrar etmem. Bu bir ölçme ya da değerlendirme değildir;
çocuğunuza puan ya da sonuç verilmez. Siz de istediğiniz an onayınızı geri alabilirsiniz.

Okudum, onaylıyorum.        Veli imzası: ______________        Tarih: ______________
```

**Form** (çocuk ve oturum başına bir sayfa; `docs/pilot/bulmaca-koyu-b4.md` içinde; yazdırılabilir):

| # | Soru | Yanıt biçimi |
|---|---|---|
| 0 | Çocuk kodu, yaş bandı, sınıf, okuyor mu; oturum (1 / 2); cihaz; ses (açık / kısık); hareketi azalt | kısa |
| 1 | 15 dakikanın kaçı derste, kaçı koyda geçti? | iki sayı (yaklaşık dakika) |
| 2 | Feneri kendiliğinden buldu mu? Koya kendiliğinden girdi mi? | E / H; E / H |
| 3 | Oyun başına (Kayık Yolu, Eksik Kilim, Kim Nerede?): girdi mi; kaç set bitirdi; "bir daha" dedi mi; ipucu düğmesine bastı mı; çözümü gördü mü; yarıda bıraktı mı | oyun × 6 kutu |
| 4 | Kim Nerede?: güneş düğmesini kendisi buldu mu; evlere bakarak mı bastı, bakmadan mı; yer değiştirmeyi izledi mi; yer değiştirmeden sonra eski eve mi dokundu; hangi iki hayvanı karıştırdı | E / H ×4; kısa |
| 5 | Eksik Kilim: damla ve yaprağın yönünü ayırt etti mi; kur kipinde önizlemeye dokunmayı buldu mu (o basamağa çıktıysa) | E / H / görülmedi |
| 6 | Kayık Yolu: geri alı kullandı mı; okla mı, kaydırarak mı itti | E / H; ok / kaydırma |
| 7 | Cihaz sesi: satırları anladı mı; Bilge'nin sesinden farkına tepki verdi mi | E / H; kısa |
| 8 | Ödül, yıldız ya da çıkartma sordu mu; kapanış sahnesine tepkisi | E / H; kısa |
| 9 | Süre dolunca ne oldu (yalnız süre sınırlı oturum): kendiliğinden çözülen bulmacaya tepkisi; oturum sonu ekranına tepkisi | kısa |
| 10 | 2. oturum: açılır açılmaz nereye gitti (ders / koy / Ağaç Evi)? | tek sözcük |
| 11 | Sıkıldığı, takıldığı ya da güldüğü an (ekran ve ne olduğu) | kısa; ad geçmez |
| 12 | Çocuğun sözleri (aynen; ad, okul, yer, aile geçen söz yazılmaz) | kısa |
| 13 | Veli (pilot boyunca bir veli yeter): "Ses ve ekran"daki ayarı buldu mu; Bugün kartındaki satırı ve notu nasıl anladı | E / H; kısa |

- [ ] **Step 1:** `docs/pilot/bulmaca-koyu-b4.md`'yi yaz: yukarıdaki biçim, onam metni, form (sayfa başına bir çocuk-oturum), kurulum adımları (iki cihaza derleme; her çocuğa takma adsız profil; ayar tablosu; ikinci oturumdan sonra profilin silinmesi), "ne yapılmaz" listesi (ipucu verme, yönlendirme, ad yazma, ekran kaydı). KAPI-1 satır 12 tetiklendiyse 8. soru "özellikle bak" diye işaretlenir. 3. planın bıraktığı iki soru 5. satırdadır.
- [ ] **Step 2:** `docs/pilot/.gdignore` (boş) ekle (2. planın kuralı: `docs` altındaki klasörler Godot'ya içe aktarılmaz).
- [ ] **Step 3: Commit, PR** — `docs(pilot): Bulmaca Koyu B4 gözlem protokolü ve formu`. PR açıklaması: "Emrah için iş: 4–6 çocuk × 2 oturum × 15 dakika; birleştirip yazdırdıktan sonra pilot yapılır."

**KAPI-3: Emrah pilot sonuçlarını sohbette vermeden Görev 14'e ve hiçbir sürüm işine geçme.**

---

## Görev 14: Pilot özeti ve KAPI-3 kararı (PR 9) — sonuç geldikten sonra

**Dal:** `docs/bulmaca-koyu-b4-sonuc`

**Files:**
- Create: `docs/reviews/<YYYY-AA-GG>-bulmaca-koyu-b4-pilot.md`
- Modify (yalnız aşağıdaki tablo tetiklerse): spec, ilgili plan

**Girdi kuralları** 1. plan Görev 5'tekiyle aynıdır: çocuklar kodla anılır; söylenmeyen alan "ölçülmedi" yazılır, tahmin yürütülmez; "çoğu" = verisi olan çocukların yarısından fazlası; 4'ten az çocukta ya da bir sınıf eksikse özet yazılır ama KAPI-3 açık kalır.

**Özetin bölümleri:** (1) kapsam: tarih aralığı, çocuk sayısı, yaş, sınıf, okuma dağılımı, cihazlar, ayarlar; (2) ders ve koy süresi tablosu (çocuk × oturum); (3) oyun tablosu (oyun × çocuk: set, "bir daha", ipucu, çözüm, bırakma); (4) oyuna özgü sorular; (5) cihaz sesi; (6) bulgu → karar; (7) KAPI-3 kararı ve Emrah'a kalan sorular.

**Bulgu → karar tablosu:**

| # | Bulgu | Karar | Değişen iş |
|---|---|---|---|
| 1 | 2. oturumda çocukların çoğu derse 3 dakikadan az girdi | **Koy açılmaz.** Emrah'a sorulur: K5 ("hep açık") yerine günde bir set ya da dersten sonra açılma | Spec §11 K5; yeni plan; Görev 15 bekler |
| 2 | Bir oyunda çocukların çoğu ilk seti bitirmeden bıraktı | O oyun pilottan çıkar: `PuzzleConfig.GAMES`'ten düşer (yuvası kurulmaz, kaydı durur) | Görev 15'e ek commit; Görev 16 ve 17'de oyun adı yazılmaz |
| 3 | Kim Nerede?'de aynı iki hayvan iki çocukta karıştı | Çift `CONFUSABLE`'a eklenir, üretici yeniden çalışır, başvuru değerleri güncellenir | Görev 2 (düzeltme PR'ı), Görev 3'ün sayfası |
| 4 | Yer değiştirmeden sonra çocukların çoğu gösterime rağmen eski eve dokundu | Emrah'a sorulur: yer değiştirmeli basamaklar pilotta kapansın mı (tavan 4. basamak) yoksa gösterim iki kez mi oynasın | Spec §5.1; düzeltme planı |
| 5 | Çocukların çoğu evlere bakmadan güneşe bastı ve yine temiz bitirdi | "Hesap" bölümündeki zayıflık gerçek: Emrah'a sorulur (2 evli basamak 2 soruya çıkamaz; seçenek: 1. basamak 3 ev 1 soru) | Spec §5.1; Görev 1–2 |
| 6 | Çocukların çoğu güneş düğmesini bulamadı | `LOOK_RING_S = 0.0`; gösterimde düğme vurgusu | Görev 4, 7 |
| 7 | Cihaz sesi çoğunlukta anlaşılmadı ya da rahatsız etti | 10 satır kaydedilir (VoxCPM2 adayları; Emrah'ın "başla" sözü ve onayı), `tts_only` kalkar; **koy kayıttan sonra açılır** | Yeni dal `feat/assets-bulmaca-ses`; spec §8.8 |
| 8 | Türkçe sesi olmayan cihazda bir oyun oynanamadı | Engelleyici; düzeltilmeden koy açılmaz | İlgili oyunun planı |
| 9 | En az 2 çocuk ödül sordu ya da kapanışta hayal kırıklığı gösterdi | Emrah'a sorulur: K4 yeniden mi; koyun açılması bunu bekler mi | Spec §11 K4 |
| 10 | Çocukların çoğu 2. oturum sonunda hâlâ 1. basamakta ya da çözümle indi | Basamak eşikleri (2. plan `PuzzleLadder`) için öneri yazılır; Emrah'a sorulur | Spec §6; 2. plan |
| 11 | Süreyle zorlanan çözümde çocuk üzüldü ya da şaşırdı | Emrah'a sorulur: ek süre 60 sn'den uzasın mı, çözüm yerine "burada duralım" mı | Spec §8.5 |
| 12 | Damla ve yaprağın yönü çoğunlukta ayırt edilmedi | Yön değişen kilimler üreticiden çıkar | 3. plan Görev 3 |
| 13 | Kur kipinde önizleme bulunmadı | Önizleme iki seçimden sonra kendiliğinden parlar | 3. plan Görev 6 |
| 14 | Veli ayarı bulamadı ya da notu yanlış anladı | Metin düzeltilir | Görev 10 |
| 15 | Hiçbir satır tetiklenmedi ya da yalnız 3, 6, 12, 13, 14 | **Devam** | Düzeltmeler ayrı küçük PR'larda; ardından Görev 15 |

**KAPI-3 kararı** (tek satır): **Devam** (koy açılır) / **Düzeltmeyle devam** (adı geçen PR'lardan sonra) / **Emrah'a soru** (1, 4, 5, 9, 10, 11) / **Bekle** (1, 7, 8). Birden çok satır uyarsa en kısıtlayıcısı geçerlidir. Tabloda olmayan bulgu "Öneriler"e yazılır ve Emrah'a sorulur; ajan kendiliğinden spec değiştirmez. Kararı Emrah söyler; ajan öneri yazar.

- [ ] **Step 1:** Formları çocuk çocuk tabloya dök; eksik alanları Emrah'a tek mesajda sor.
- [ ] **Step 2:** Özeti yaz; tabloyu uygula; KAPI-3 satırını öner.
- [ ] **Step 3:** Çocuk adı, okul, yer taraması: `grep -n -i "okul\|ilkokul\|mahalle\|abla\|abi\|anne\|baba" docs/reviews/*b4-pilot.md` → her eşleşmeye bak.
- [ ] **Step 4: Commit, PR** — `docs(reviews): Bulmaca Koyu B4 pilot özeti ve KAPI-3 kararı`. Sohbette: karar tek cümleyle.

---

## Görev 15: Koyun açılması (PR 10) — KAPI-3 "Devam" ise

**Dal:** `feat/bulmaca-koyu-pilot-acik`

**Tek PR, tek geri alma:** bu PR'ın geri alınması (`git revert`) koyu, veli ayarını, "Bugün" satırını ve gizlilik metnini birlikte kapatır. Sürüm numarası, mağaza metni ve site bu PR'da **değişmez.**

**Files:**
- Modify: `scripts/core/puzzle_config.gd` (`PILOT_READY = true`), `PRIVACY.md`, `content/strings.tr.json`, `scenes/ui/parent_panel.gd`, `tools/missing_assets.gd`, `docs/superpowers/specs/2026-10-04-bilgi-adasi-design.md`, `docs/qa-checklist.md`, `tests/unit/test_puzzle_ladder.gd`, `tests/unit/test_release_metadata.gd`, `tests/integration/test_parent_flow.gd`, ve `debug_build = false` iken koyun kapalı olduğunu sınayan 2. plan testleri

**Kurallar:**
- **`PILOT_READY = true`.** `PuzzleConfig.visible(false)` artık doğrudur. 2. planın "yayın derlemesinde koy yok" testleri (`test_pilot_ready_is_false`, harita, koy ve bulmaca sahnesinin `debug_build = false` dalları) "yayın derlemesinde koy var" olarak çevrilir; **silinmez.** Derin içerik denetimi yine yalnız geliştirme derlemesindedir (2. plan Görev 7); değişmez.
- **Paneldeki gizlilik satırı:** `parent.privacy_on_device`'ın metni `parent.privacy_on_device_puzzles`'ın metniyle değiştirilir; `_puzzles` anahtarı ve `_build_privacy`'deki dal silinir. Görev 10'un `test_release_build_shows_no_puzzle_text` testi silinir (ilk satırı zaten atlıyordu).
- **`PRIVACY.md`:** "Cihazda saklananlar" → "Oyun ilerlemesi" maddesi: `Oyun ilerlemesi: tamamlanan duraklar, yıldızlar, ustalık değerleri, tekrar takvimi, çıkartmalar, Ağaç Evi düzeni, bulmaca oyunlarında kalınan yer (basamak ve yakın zamanda görülen bulmacalar).` "Ayarlar" maddesi varsa sonuna "Bulmaca Koyu'nun açık ya da kapalı olması" eklenir. İngilizce özet paragrafındaki saklananlar listesine `and the place reached in the puzzle games` eklenir. Son satır: `Son güncelleme: <PR günü> · Sürüm 1.2.0`. Başka cümle değişmez (Seslendirme bölümü cihaz sesini zaten anlatır). Bu dosya `main`'e birleştiği an mağazaların gösterdiği adreste yayındadır; metin o an için de doğrudur (kayıt alanı geliştirme derlemelerinde vardır, 1.1.0'da yoktur ve "saklanabilir" listesinin fazlası zarar vermez).
- **`tools/missing_assets.gd`:** `REGIONS` listesine `"bulmaca_koyu"` eklenir (2. planın bıraktığı); `music.bulmaca_koyu` istenmemesi için aracın müzik anahtarı üreten satırı koyu atlar (koy `music.menu` kullanır). Rapor: eksik görsel 0 (parti 110 yerleştiyse), `tts_only` 10 satır "bilerek kayıtsız".
- **Ana spec (koy spec'i §10):** `docs/superpowers/specs/2026-10-04-bilgi-adasi-design.md`'de §1.4 madde 2 (çıktı şartı ders durakları içindir; Bulmaca Koyu istisnadır ve müfredat uyumu iddiasına girmez), §3.1 (haritada Bulmaca Koyu), §3.6 (veli ayarı), §3.7 (üç şablon: `slide_boat`, `matrix_rug`, `memory_homes`, "yalnızca Bulmaca Koyu" notuyla; Küp Kulesi yok), §4.3 ve §4.7 (`content/puzzles/`, profilde `puzzles`). Her ek, koy spec'ine başvurur; ayrıntı yinelenmez.
- KAPI-3 tablosunun 2. satırı tetiklendiyse çıkan oyun `GAMES`'ten bu PR'da düşer.

- [ ] **Step 1: Testleri yaz / çevir**

```gdscript
# tests/unit/test_puzzle_ladder.gd  (test_pilot_ready_is_false'un yerine)
func test_pilot_is_open() -> void:
	assert_true(PuzzleConfig.PILOT_READY)
	assert_true(PuzzleConfig.visible(false), "yayın derlemesinde de görünür")

# tests/unit/test_release_metadata.gd
func test_pilot_ready_and_privacy_copies_agree() -> void:
	var privacy: String = FileAccess.get_file_as_string("res://PRIVACY.md")
	var strings: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/strings.tr.json"))
	var panel: String = str(strings["parent.privacy_on_device"])
	assert_eq(PuzzleConfig.PILOT_READY, privacy.contains("bulmaca oyunlarında kalınan yer"), "PRIVACY.md ile anahtar birlikte değişir")
	assert_eq(PuzzleConfig.PILOT_READY, panel.contains("bulmaca oyunlarında kalınan yer"), "panel ile anahtar birlikte değişir")
	assert_false(strings.has("parent.privacy_on_device_puzzles"), "geçici anahtar kaldırıldı")
	assert_true(privacy.contains("the place reached in the puzzle games"))

# tests/integration/test_parent_flow.gd
func test_release_build_now_shows_puzzle_setting() -> void:
	_login(1)
	_db.debug_build = false
	_db.load_puzzles("res://content/puzzles")
	var panel: Control = await _tab("sound")
	assert_not_null(panel.find_child("Toggle_puzzles_enabled", true, false))
	_db.debug_build = true
```

- [ ] **Step 2: Çalıştır** → FAIL. **Step 3:** Uygula. **Step 4:** Tam paket → PASS.
- [ ] **Step 5: Yayın derlemesiyle elle bak** (Android `--export-release` yerel imzayla ya da iOS Release şeması; Emrah'ın cihazında): fener haritada; üç oyun; veli ayarı; Bugün satırı; gizlilik bölümü; uçak modunda baştan sona bir set. `docs/qa-checklist.md`'deki "geliştirme derlemesi" sözleri "1.2.0" olur.
- [ ] **Step 6: Commit, PR** — `feat(bulmaca): Bulmaca Koyu pilotu açıldı (PILOT_READY)`. PR açıklamasına: KAPI-3 özetinin bağlantısı; "geri alma: bu PR'ın revert'i"; tam paket sonucu; eksik asset raporu.

**Geri alma (sürümden önce):** `git revert <birleştirme commit'i>` ile açılan PR; kayıt biçimi (`SaveSchema` 3, profilde `puzzles`) geri alınmaz, veri silinmez.

---

## Görev 16: Sürüm 1.2.0 (PR 11)

**Dal:** `chore/surum-1-2-0`

**Files:**
- Modify: `project.godot` (`config/version="1.2.0"`), `export_presets.cfg` (iki Android ön ayarında `version/name="1.2.0"`, `version/code=4`; iOS `application/short_version="1.2.0"`, `application/version="4"`), `CHANGELOG.md`, `fastlane/metadata/android/{tr-TR,en-US}/full_description.txt`, `fastlane/metadata/android/{tr-TR,en-US}/changelogs/4.txt` (yeni), `fastlane/metadata/ios/{tr,en-US}/description.txt`, `release_notes.txt`, `promotional_text.txt`, `fastlane/metadata/ios/review_notes.txt`, `docs/release/README.md`, mağaza ekran görüntüsü dosyaları (aşağıda), `tests/unit/test_release_metadata.gd`

**Metinler** (iddiasız; "süre yok", fayda vaadi, "zekâ", BİLSEM, "sesli" sözü yok):

- **Sürüm notu, Türkçe** (`changelogs/4.txt` ve iOS `release_notes.txt`):

```
Yenilikler (1.2.0):
• Bulmaca Koyu: haritanın köşesinde, dersin dışında üç bulmaca oyunu (Kayık Yolu, Eksik Kilim, Kim Nerede?). Yarış yok, puan yok.
• Veli: Bulmaca Koyu «Ses ve ekran» bölümünden kapatılabilir; Bugün kartı oynanan bulmaca oyunlarını da yazar.
```

- **Sürüm notu, İngilizce:**

```
What's new (1.2.0):
• Puzzle Cove: three puzzle games outside the lessons, in a corner of the map (Boat Path, Missing Rug, Who Lives Where?). No racing, no score.
• Parents: Puzzle Cove can be turned off under "Sound and screen"; the Today card also lists the puzzle games played.
```

- **Açıklama (dört dosya), "Öne çıkanlar"a bir madde:** `• Bulmaca Koyu: dersin dışında üç bulmaca oyunu (Kayık Yolu, Eksik Kilim, Kim Nerede?). Yarış yok, puan yok; veli panelinden kapatılabilir. Bu oyunlar eğlence içindir, bir öğrenme çıktısına bağlı değildir.` İngilizcesi: `• Puzzle Cove: three puzzle games outside the lessons (Boat Path, Missing Rug, Who Lives Where?). No racing, no score; parents can turn it off. These games are for fun and are not tied to a learning outcome.`
- **"Bütün yönergeler seslendirilir" cümlesi** (spec §8.8: Türkçe sesi olmayan cihazda koy için tutmaz): açıklamalarda `Derslerdeki bütün yönergeler seslendirilir ve tekrar dinlenebilir; …` (İngilizce: `• Every instruction in the lessons is narrated and can be replayed, so pre-readers can play alone.`); iOS `promotional_text.txt`: `… Derslerdeki bütün yönergeler seslendirilir; veri toplanmaz.` "Öğrenme çıktılarına bağlı yüzlerce kısa etkinlik" maddesi olduğu gibi kalır (yalnız dersleri anlatır).
- **Android tr-TR açıklaması** 1.1.0'ın özelliklerini (ada yapıları, süsler, Bilge'nin deneme turu, çocuk başına günlük dakika) taşımıyor; bu PR'da iOS tr açıklamasıyla **eşitlenir** (aynı maddeler, Play'in 4000 karakter sınırı içinde). Android en-US de iOS en-US ile aynı biçimde eşitlenir. Anahtar sözcük dosyalarına (`keywords.txt`) "zekâ", "IQ", "BİLSEM" **eklenmez;** dosya değişmez.
- **İnceleme notu** (`review_notes.txt`, İngilizce): saklananlar listesine `puzzle game position (step and recently seen puzzles)`; yeni paragraf: `New in 1.2.0: "Puzzle Cove" (lighthouse at the lower right of the map) has three non-curricular puzzle games. A parent can turn it off in Parent panel → Sound and screen. A few short lines in Puzzle Cove have no recording and are always read by the on-device text-to-speech; if the device has no Turkish voice they appear as subtitles. No network access, no data collection, no purchases, as before.`
- **`CHANGELOG.md`:** `## [1.2.0] — <tarih>`; "Eklendi": Bulmaca Koyu (üç oyun, her birinde 6 basamak ve 36 bulmaca; sözsüz gösterim; ipucu ve çözüm; ödül, yıldız, çıkartma yok; ders ilerlemesini etkilemez), veli ayarı ve Bugün satırı, 14 yeni görsel, cihaz sesiyle okunan 10 kısa satır; "Değişti": cihaz sesi "Konuşma sesi" ayarına uyar (2. plan Görev 1), "Ses ve ekran" bölümü kaydırılabilir.
- **Mağaza ekran görüntüleri:** dünya haritası karesi mağaza setinde varsa **fenerli hâliyle yenilenir** (`docs/release/README.md` §7'deki araçla, aynı kare; "güncel arayüzle aynı" ölçütü). Koyun kendi ekran görüntüsü eklenmez (Emrah isterse eklenir; sorulur). Görsellerde yazı yoktur.
- **`docs/release/README.md`:** §0'a "1.2.0: Bulmaca Koyu; iki cihazda sesli ve sessiz deneme" maddesi; §4 ve §6'daki form yanıtları değişmez (veri toplanmıyor, hedef yaş aynı); "Geri alma" bölümü (aşağıdaki tablo) eklenir.

**Paket boyutu ölçütü:** yayın APK'sı CI bütçesinin (`scripts/ci-check-apk.sh`, 200 MB) altında **ve** 1.1.0 yayın APK'sından en çok **8 MB** büyük olmalıdır (beklenen: 14 kayıplı WebP görsel ≈ 3–4 MB; ses dosyası yok). Aşarsa dur: `import_presets.py`'nin koy görsellerine uyguladığı uzun kenar sınırı gözden geçirilir; Emrah'a sorulmadan bütçe değiştirilmez.

- [ ] **Step 1: Testleri yaz**

```gdscript
# tests/unit/test_release_metadata.gd
const STORE_FILES: PackedStringArray = [
	"res://fastlane/metadata/android/tr-TR/full_description.txt", "res://fastlane/metadata/android/en-US/full_description.txt",
	"res://fastlane/metadata/android/tr-TR/changelogs/4.txt", "res://fastlane/metadata/android/en-US/changelogs/4.txt",
	"res://fastlane/metadata/ios/tr/description.txt", "res://fastlane/metadata/ios/en-US/description.txt",
	"res://fastlane/metadata/ios/tr/release_notes.txt", "res://fastlane/metadata/ios/en-US/release_notes.txt",
	"res://fastlane/metadata/ios/tr/promotional_text.txt", "res://fastlane/metadata/ios/en-US/promotional_text.txt"]

func test_version_is_1_2_0_code_4() -> void:
	assert_eq(str(ProjectSettings.get_setting("application/config/version")), "1.2.0")
	assert_eq(_version_code(), 4)
	assert_eq(int(_opt("iOS", "application/version")), 4)

func test_store_texts_make_no_claims() -> void:
	for path: String in STORE_FILES:
		var t: String = FileAccess.get_file_as_string(path).to_lower()
		assert_ne(t, "", path)
		for bad: String in ["süre yok", "süre tutulmaz", "no timer", "no time limit", "zekâ", "zeka", "iq", "bilsem", "brain training", "smarter", "geliştirir", "improves"]:
			assert_false(t.contains(bad), "%s: %s" % [path, bad])
		assert_false(t.contains("bütün yönergeler seslendirilir") and not t.contains("derslerdeki bütün yönergeler"), "%s: koy için tutmayan cümle" % path)
		assert_false(t.contains("every instruction is narrated"), "%s: koy için tutmayan cümle (İngilizce)" % path)

func test_store_texts_name_the_cove_and_only_open_games() -> void:
	for path: String in ["res://fastlane/metadata/android/tr-TR/full_description.txt", "res://fastlane/metadata/ios/tr/description.txt", "res://fastlane/metadata/android/tr-TR/changelogs/4.txt"]:
		var t: String = FileAccess.get_file_as_string(path)
		assert_true(t.contains("Bulmaca Koyu"), path)
		var strings: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/strings.tr.json"))
		for game: String in ["slide_boat", "matrix_rug", "memory_homes"]:
			assert_eq(t.contains(str(strings["puzzle.%s.name" % game])), PuzzleConfig.GAMES.has(game), "%s: %s" % [path, game])

func test_android_tr_description_has_1_1_0_features() -> void:
	var t: String = FileAccess.get_file_as_string("res://fastlane/metadata/android/tr-TR/full_description.txt")
	for must: String in ["Ada canlanıyor", "Bilge ara sıra bir soruyu dener", "çocuk başına günlük dakika"]:
		assert_true(t.contains(must), must)

func test_review_notes_name_puzzle_record_and_device_voice() -> void:
	var t: String = FileAccess.get_file_as_string("res://fastlane/metadata/ios/review_notes.txt")
	assert_true(t.contains("puzzle game position") and t.contains("Puzzle Cove") and t.contains("text-to-speech"))
```

Mevcut `test_versions_match_everywhere`, `test_store_texts_fit_limits`, `test_changelog_for_current_version_code` değişmeden geçmelidir.

- [ ] **Step 2: Çalıştır** → FAIL. **Step 3:** Dosyaları yaz. **Step 4:** Tam paket → PASS.
- [ ] **Step 5: Boyut ve içerik:** `godot --headless --path . --export-release "Android" build/android/bilgi-adasi.apk` (Emrah'ın yerel imza değişkenleriyle; yoksa `--export-debug` ile ölç ve öyle yaz), `scripts/ci-check-apk.sh` → izin yok, boyut bütçede; 1.1.0'a göre artış PR açıklamasına.
- [ ] **Step 6: Cihaz denemesi (Emrah; spec §8.8):** bir Android ve bir iPhone'da, sesli ve sessiz: harita → koy → üç oyundan birer set; veli ayarını kapat ve aç; yedek dışa ve içe aktarma. `docs/qa-checklist.md`'ye "1.2.0 — Bulmaca Koyu (Emrah, cihazda)" başlığı bu adımlarla.
- [ ] **Step 7: Commit, PR** — `chore(surum): 1.2.0 (Bulmaca Koyu)`. PR açıklamasına: dört metnin son hâli, boyut, tam paket sonucu, "birleştikten sonraki dış adımlar Emrah'ındır" listesi (aşağıda).

**Emrah'ın dış adımları (her biri ayrı onay; ajan yapmaz, sırayı hatırlatır):**

| Sıra | Adım | Not |
|---|---|---|
| 1 | `v1.2.0` etiketi | "Sürüm" iş akışı imzalı AAB ve APK'yı üretir, taslak GitHub sürümü açar |
| 2 | Play Console: AAB'yi üretime **aşamalı yayınla** yükle (%20) | Metinler `fastlane/metadata/android/` dosyalarından; veri güvenliği ve hedef kitle beyanı değişmez |
| 3 | App Store Connect: yeni sürüm, derlemeyi yükle, metinleri ve inceleme notunu gir, incelemeye gönder; **"Phased Release"** açık | Yaş derecelendirmesi ve "Veri Toplanmıyor" beyanı değişmez |
| 4 | 7 gün: mağaza yorumları ve Emrah'a gelen geri bildirim | Sorun yoksa Play %100; App Store aşamalı yayın kendiliğinden tamamlanır |
| 5 | Taslak GitHub sürümünü yayımla | F-Droid kaydı varsa etiketle kendiliğinden güncellenir |
| 6 | İki mağazada da yayında olduğunu ajana söyle | Görev 17 bundan sonra başlar |

**Geri alma:**

| Durum | Geri alma | Veri |
|---|---|---|
| Bir aile koyu istemiyor | Veli paneli → Ses ve ekran → Bulmaca Koyu kapalı | Kayıt durur |
| PR 10 birleşti, sürüm çıkmadı | PR 10'un revert PR'ı | Kayıt biçimi geri alınmaz |
| İncelemede ya da yayına girmeden sorun | Emrah gönderimi geri çeker | — |
| Aşamalı yayında sorun | Emrah Play'de yayını duraklatır, App Store'da "Pause Phased Release" | Güncellemeyi almış cihazlarda koy durur; veli ayarı önerilir |
| Tam yayında sorun | Düzeltme sürümü **1.2.1 (kod 5):** `PILOT_READY = false`; `CHANGELOG`, sürüm notları | Profildeki `puzzles` kaydı **silinmez**, yedekte kalır; `PRIVACY.md` ve paneldeki gizlilik satırı **geri alınmaz** (veri hâlâ cihazdadır); mağaza açıklamasından koy maddesi çıkar; site satırı aynı gün kaldırılır |

---

## Görev 17: Tanıtım sitesi (PR 12) — iki mağazada yayından sonra

**Dal:** `docs/site-bulmaca-koyu`

**`site/` klasörü `main`'e her push'ta yayınlanır** (`.github/workflows/pages.yml`); bu yüzden site metni başka hiçbir PR'da değişmez ve bu PR **Emrah "iki mağazada da yayında" dedikten sonra** açılır. Bir mağaza 7 günden uzun gecikirse Emrah'a sorulur: beklenir mi, yoksa satır "Google Play'de" / "App Store'da" kaydıyla mı yazılır.

**Files:**
- Modify: `site/index.html`
- Test: `tests/unit/test_release_metadata.gd`

**Kurallar:**
- Özellik kartlarına bir kart (mevcut kartların biçiminde): başlık `Bulmaca Koyu`; metin `Dersin dışında üç bulmaca oyunu: Kayık Yolu, Eksik Kilim, Kim Nerede?. Yarış yok, puan yok. Bu oyunlar eğlence içindir; veli panelinden kapatılabilir.` (KAPI-3'te çıkan oyun yazılmaz.)
- "Okuma bilmeyen çocuk da oynayabilir" kartındaki cümle `Derslerdeki bütün yönergeler seslendirilir ve istendiğinde tekrar dinlenir.` olur.
- Gizlilik kartı ve `PRIVACY.md` bağlantısı değişmez (sitede ayrı gizlilik metni yoktur). Yeni görsel eklenmez; eklenecekse yalnız parti 110'un onaylı görsellerinden ve kaynak kaydıyla.
- Öğretmen ve veliye dönük cümlelerde müfredat uyumu yalnız dersler için söylenir.

- [ ] **Step 1: Testi yaz**

```gdscript
func test_site_mentions_cove_without_claims() -> void:
	var t: String = FileAccess.get_file_as_string("res://site/index.html")
	assert_true(t.contains("Bulmaca Koyu"))
	assert_true(t.contains("Derslerdeki bütün yönergeler seslendirilir"))
	for bad: String in ["süre yok", "zekâ", "BİLSEM", "Bütün yönergeler seslendirilir"]:
		assert_false(t.contains(bad), bad)
```

(`site/` Godot'ya içe aktarılmıyorsa test dosyayı `ProjectSettings.globalize_path("res://site/index.html")` ile okur.)

- [ ] **Step 2:** FAIL → uygula → PASS. Sayfayı yerelde aç, masaüstü ve 375 px genişlikte bak (`judging-rendered-images`).
- [ ] **Step 3: Commit, PR** — `docs(tanitim): Bulmaca Koyu kartı`. Birleşince site kendiliğinden yayınlanır; Emrah'a canlı adres hatırlatılır.

---

## Bu planın sonunda açık kalanlar

- **Küp Kulesi** (spec §9 B5'in öteki seçeneği): bu planda yok; KAPI-3'ten sonra Emrah isterse ayrı spec ve plan.
- **Konuşma kaydı** (10 `tts_only` satır): karar B4'ten sonra (Görev 14, satır 7); kayıt ayrı dal ve Emrah'ın "başla" sözü ister.
- **Basamak değişiminde ortak hayvan** (Görev 2 "Bilinen sınır") ve **yalnız yer değiştirmeyi izleyerek 5. basamakta yarı yarıya temiz** ("Hesap"): ikisi de B4'te gözlenir.
- **Müzik:** spec §8.6 "en çok 1, isteğe bağlı" diyor; bu planda üretilmez. Emrah koy için ayrı parça isterse CC0 aday + onay ile ayrı parti.
- **F-Droid:** kayıt yapılmışsa 1.2.0 etiketle gider; yapılmamışsa bu planın işi değildir.

---

## Self-Review (yazım sonrası denetim)

1. **Spec kapsamı (bu plan):** §5.1 Kim Nerede? (çatı biçimi, istediği kadar bakma, güneşten aya düğmesi, balon, soru ≤ ev − 1, yanlış kapı, açık kalan kapı, soru başına sayaç ve yardım, soru cümlesi yalnız ilk soruda, üç yardım düzeyi, 6 basamak, kapılar kapandıktan sonra yer değiştirme, hareketi azaltta ok, sorulanlardan tam biri, en çok 5 ev, karışan çiftler, temiz tanımı) → Görev 1, 4, 5, 6; §4.4 (gündüz eve dokununca el sallama, dürtme, görsel ikiz, yönerge yinelenmez) → Görev 4, 6, 8; §4.5 (iki gösterim, ≤ 15 sn, yeni mekanik yeni gösterim) → Görev 0, 7, 8; §4.3 (mandal, kapanış) → Görev 9; §4.2 (yuva, kaide) → Görev 9; §6 (türev: dosyada yazılı kadro) → Görev 1, 2; §7 (ayar, dört metin, not iki yerde, gizlilik üç kopya) → Görev 10, 15, 16; §8.1–§8.2 (üretici, denetim, tek sayfa, havuzun gösterilmesi) → Görev 2, 3; §8.6 (tek parti, kil sorusu, müzik ve efekt) → Görev 11, 12; §8.7 (yedek, koyu kapatma, yıldızın değişmemesi, çakışma) → Görev 8, 9, 10; §8.8 (3 satır, iki cihazda deneme, "sesli" denmemesi) → Görev 2, 13, 16; §9 (B4, sızmama, mağaza ve site sırası, geri alma) → Görev 13–17; §10 (ana spec) → Görev 15.
2. **Dört plan birlikte:** B0–B1 → 1. plan; §4, §5.1 Kayık, §6, §8.3–§8.5, cihaz sesi ayarı → 2. plan; §5.1 Kilim, ikinci gösterim kipi → 3. plan; kalan her şey → bu plan. Spec'te olup hiçbir planda olmayanlar "Bu planın sonunda açık kalanlar"dadır; ayrıca haritanın 16:10'daki çakışma denetimi 2. planın harita testindedir (bu plan yalnız oyun alanını 16:9, 20:9, 4:3'te sınar).
3. **Adım taraması:** "sonra belirlenir" türü adım yok. Koşullu her adım bir kapı satırına ya da Emrah'ın sözüne bağlıdır ve hangisine bağlı olduğu yazılıdır. `(S8)` işaretli değerler tek bir bulguya (KAPI-1 satır 8) bağlıdır.
4. **Ad ve imza tutarlılığı:** `MemoryHomes.answers` / `home_of` / `animal_at` / `asked_moved` / `eliminate_count` Görev 1'de tanımlanır, Görev 4–6'da aynı adla tüketilir; `stage()`, `question()`, `correct_house()`, `door_open`, `door_faded`, `press_day_button`, `tap_house` Görev 4'te, `swap_plays` / `arrow_shown` / `swap_seconds` Görev 5'te, `balloon_roof` / `peek_count` / `glow_target` / `help_available` Görev 6'da tanımlanır ve Görev 7–9'un testlerinde aynı adla geçer; `test_time_scale` Görev 4'te tanımlanır, Görev 8'de kullanılır; `today_puzzle_text` / `today_puzzle_note` / `puzzle_names` Görev 10'da tanımlanır ve yalnız orada sınanır; `parent.privacy_on_device_puzzles` Görev 10'da doğar, Görev 15'te kalkar.
5. **Zincir:** Görev 2 ile Görev 9 arasında dosya yüklü, yuva yoktur (`test_cove_skips_loaded_game_without_slot`); Görev 8'in ilk testi Görev 9'un mandal parçasını bekler (adımında yazılı); Görev 10, Görev 2'nin `GAMES`'ine dayanır ama oyun sahnesini beklemez; Görev 15, Görev 10'un geçici anahtarını kaldırır; Görev 16, Görev 15'in `PILOT_READY`'sine ve Görev 10'un `puzzle.*.name` anahtarlarına dayanır.
6. **Review Focus testleri:** beş arıza durumunun testleri sahibi olan görevlerde adıyla yazılıdır (Görev 1, 2, 4, 5, 6, 8, 10, 15, 16).
7. **Oran:** çalıştırıcı durumları, süre sınırı, koy, kayıt, gösterim kipi düzeneği yinelenmedi; 2. ve 3. planın görev numarasına başvuruldu.
