# Motivasyon M2a — Ada Yapıları Pilotu Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 1. sınıf Türkçe patikasında her ünite (uzun ünitelerde her konu bölümü) bitince çocuğun dokunarak inşa ettiği kalıcı bir yapı belirir; yapılar dokunulabilir oyuncaktır; Ağaç Evi süsleri yıldız eşiği yerine ünite tamamlamaya bağlanır.

**Architecture:** Hangi ünite bölümünün hangi yapıyı açtığı `content/landmarks.json`'dadır; bölüm, tamamlanma ve bekleyen inşa mantığı `scripts/core/unit_rules.gd`'de saf fonksiyondur. Patika yerleşimi veriyle açılır: landmarks.json'da eşlemesi olmayan ünitelerde patika bugünkü gibi kalır (pilot yalnız g1 Türkçe'yi eşler). Oyuncak tepkileri ortak bir adım sözlüğünden (`toy_steps.gd`) gelir ve hem yapılarda hem Ağaç Evi süslerinde aynı bileşenle (`landmark_toy`) oynatılır.

**Tech Stack:** Godot 4.7, statik tipli GDScript, GUT.

**Spec:** `docs/superpowers/specs/2026-12-05-motivasyon-ve-merak-design.md` Katman 2 (akış, oyuncak, yapım alanı, patika, Ağaç Evi), §3 ödül tablosu, §4 mimari, kararlar S2, S4, S13. Harita süsleri, sınıf değişince ek parça (S3) ve diğer bölgeler M2b'dedir.

**Dal:** `feat/motivasyon-m2a`, `feat/motivasyon-m1b` üzerinden (M1/M1b dosyalarına dayanır).

## Global Constraints

- Kutu açma, şans, nadirlik, sayaç, ilerleme çubuğu, "az kaldı" yok. Gelecekteki yapı ya da süsün silüeti, adı ya da yeri hiçbir yerde gösterilmez.
- Yapım alanı yalnızca o anki bölümün sonunda görünür; ön uyarıdan sonra (`BreakAdvisor.near_end(session_timer.remaining_seconds())`) ve süre kilitliyken gösterilmez, anılmaz.
- Ekranda aynı anda yalnızca sıradaki durak hareketle dikkat çeker; yapılar ve süsler durgun durur, yalnızca dokununca tepki verir. Hiçbir animasyon saniyede 3'ten fazla parlamaz.
- Hareket azaltılınca: kamera kaymaz (doğrudan geçiş), inşa tek dokunuş, tepkiler hareketsiz eşdeğerle (ışık aç/kapa gibi doku/renk değişimi) verilir.
- Dokunma hedefleri en az 128×128 px ve birbirine binmez.
- Ses çalarken yeni dokunuş aynı sesi baştan başlatmaz.
- Atatürk ve bayrakla ilgili yapı (`respectful: true`) oyuncak gibi davranmaz: oyuncak adımı yok, dokunarak inşa yok (kendiliğinden belirir), kutlama sesi yok.
- Bütün yönergeler seslendirilir; metinler `content/voice_lines.tr.json` / `content/strings.tr.json`'da. Görsel ve ses dosyası yoksa `AssetRegistry` yer tutucusu ve TTS ile çalışır; görsel/ses üretimine sahibin onayı olmadan başlanmaz.
- Günlük süre sınırı ve sayaç değişmez; inşa ve oyuncak süresi sayılır. Süre dolunca `limit_reached` bugünkü gibi `session_end`'e götürür.
- Kayıt şeması sürümü değişmez (3); yeni profil alanları `_fill_defaults` içinde varsayılanla ya da mevcut veriden hesaplanarak dolar. Önceden açılmış süsler kilitlenmez.
- GDScript statik tipli; saf mantık `scripts/core/`; tanımlayıcılar İngilizce, yorumlar Türkçe; testler sıralı (tek `godot` süreci).

## Review Focus

1. Eski kayıt (çok yıldızlı, birkaç ünitesi bitmiş çocuk) açılınca: süsleri yerinde kalır, daha önce bitmiş bölümler için inşa animasyonu sel gibi gelmez, sayaç ya da kilit yuvası görünmez. → Task 3, Task 4.
2. Bir bölümün son durağı süre ön uyarısından sonra bitince (yumuşak kapanış) inşa kaybolmaz: bir sonraki patika girişinde oynar. → Task 3, Task 5.
3. Eşlemesi olmayan derslerde (Matematik vb.) patika yerleşimi ve mevcut testler değişmez. → Task 4.
4. İnşa sırasında çocuk hiç dokunmazsa yapı kendiliğinden tamamlanır; hızlı çoklu dokunuş adımları atlatmaz, sesi baştan başlatmaz. → Task 5.
5. Ağaç Evi'nde sürükleme ile dokunma karışmaz: sürüklenen süs oyuncak tepkisi vermez, dokunulan süs yerinden oynamaz. → Task 6.

---

### Task 1: Yapı verisi ve bölüm kuralları

**Files:**
- Create: `content/landmarks.json`, `scripts/core/unit_rules.gd`, `tests/unit/test_unit_rules.gd`, `tests/fixtures/landmarks.json`, `tests/fixtures/landmark_lesson/g1/turkce/u01.json`, `tests/fixtures/landmark_lesson/g1/turkce/u02.json`
- Modify: `autoload/content_db.gd` (`landmarks_path`, `landmarks() -> Dictionary`), `scripts/core/content_validator.gd` (landmarks denetimi), `scripts/core/asset_paths.gd` (`IMAGE_PREFIXES` içine `landmark`), `docs/assets/naming.md`, `content/strings.tr.json` (`label.landmark.<id>`), `scripts/core/motivation_config.gd`
- Test: `tests/unit/test_unit_rules.gd`, mevcut içerik doğrulama testi

**Interfaces:**
- Produces `content/landmarks.json`:
```json
{
  "landmarks": {
    "<id>": {"image": "landmark.<id>", "voice": "vo.yapi.<id>", "toy": [<adım>...], "respectful": false, "spin": ""}
  },
  "units": {
    "g1.turkce.u03": [{"until": "g1.turkce.u03.n03", "landmark": "bayrak_diregi"}, {"until": "g1.turkce.u03.n09", "landmark": "posta_kutusu"}]
  }
}
```
  `units[unit_id]` bölümlerin sıralı listesidir; her bölüm önceki bölümün `until`'inden sonraki düğümle başlar ve `until` düğümüyle (dahil) biter; son bölümün `until`'i ünitenin son düğümüdür. Bölüm kimliği `"<unit_id>#<sıra>"` (ör. `g1.turkce.u03#1`).
- Pilot eşlemesi (yapı kimliği → ünite bölümü; ses metni Task 7'de):

| Ünite | Bölüm sonu | Yapı | respectful | toy |
|---|---|---|---|---|
| u01 | n03 | `okul_cani` | false | `["swing", "sound:sfx.toy_bell", "visitor"]` |
| u02 | n07 | `cop_kutusu` | false | `["wobble", "visitor"]` |
| u03 | n03 | `bayrak_diregi` | **true** | `[]` |
| u03 | n09 | `posta_kutusu` | false | `["glow", "visitor", "dim"]` |
| u04 | n04 | `kus_evi` | false | `["visitor", "sound:sfx.toy_bird", "sparkle"]` |
| u04 | n11 | `fidan` | false | `["sparkle", "wobble"]` |
| u05 | n06 | `kitaplik` | false | `["glow", "dim"]` |
| u05 | n13 | `okuma_banki` | false | `["visitor", "sparkle"]` |
| u06 | n05 | `sahne` | false | `["glow", "sound:sfx.toy_drum", "dim"]` |
| u07 | n06 | `ruzgargulu` | false | `["spin", "spin"]` (spin: `landmark.ruzgargulu.parca`) |
| u08 | n06 | `cesme` | false | `["sparkle", "sound:sfx.toy_water", "visitor"]` |
| u09 | n05 | `trafik_isigi` | false | `["glow", "dim", "visitor"]` |

- Adım türleri (Task 2 tanımlar): `glow`, `dim`, `wobble`, `swing`, `spin`, `sparkle`, `visitor`, `sound:<sfx anahtarı>`.
- Produces `ContentDB.landmarks() -> Dictionary` (dosya yoksa ya da okunamazsa `{"landmarks": {}, "units": {}}`; `landmarks_path` testlerde değişir).
- Produces `UnitRules` (`class_name UnitRules`, statik):
  - `segments(unit: Dictionary, data: Dictionary) -> Array[Dictionary]` — eşlenmiş ünitede `[{id, landmark, nodes: PackedStringArray}]`; eşlenmemişse `[]`.
  - `segments_for(units: Array[Dictionary], data: Dictionary) -> Array[Dictionary]` — derse ait bütün bölümler, ünite sırasıyla.
  - `is_done(segment: Dictionary, done: Callable) -> bool` — `done.call(node_id) -> bool` hepsi için true.
  - `current_segment(segments, done: Callable) -> String` — içinde tamamlanmamış düğüm olan ilk bölümün kimliği; hepsi bitmişse `""`.
  - `pending_builds(segments, done: Callable, shown: Array) -> PackedStringArray` — bitmiş ama `shown`'da olmayan bölüm kimlikleri, sırayla.
  - `unit_done(unit: Dictionary, done: Callable) -> bool`.
- Produces `MotivationConfig`: `LANDMARK_GAP_PX = 300`, `BUILD_TAPS = 3`, `BUILD_TAPS_REDUCED = 1`, `BUILD_AUTO_S = 6.0`, `CAMERA_SLIDE_S = 1.0`, `AVATAR_HOP_S = 0.5`, `TOY_MIN_TARGET = 128`, `MAX_FLASH_HZ = 3`.
- `ContentValidator` landmarks denetimi: her `units` anahtarı var olan bir ünite; `until` düğümleri o ünitede ve sırası artan; son bölümün `until`'i son düğüm; her `landmark` `landmarks`'ta tanımlı; `respectful: true` ise `toy` boş; adım türü listede; `spin` adımı varsa `spin` anahtarı dolu; `voice` anahtarı `voice_lines.tr.json`'da var.

- [ ] **Step 1: Başarısız testleri yaz.** Fixture: `landmark_lesson` g1 turkce u01 (2 düğüm), u02 (4 düğüm); `tests/fixtures/landmarks.json` u01 → tek bölüm (`yapi_a`), u02 → iki bölüm (`until` n02 → `yapi_b`, n04 → `yapi_c`, `yapi_c` respectful). Testler: `test_segments_split_at_until` (u02 → 2 bölüm, düğümleri [n01,n02] ve [n03,n04], kimlikler `g1.turkce.u02#1`, `#2`); `test_unmapped_unit_has_no_segments`; `test_current_segment_first_unfinished` (u01 bitmiş, u02.n01 bitmiş → `g1.turkce.u02#1`); `test_current_segment_empty_when_all_done`; `test_pending_builds_excludes_shown`; `test_unit_done`; validator: `until` başka ünitede → hata, respectful + toy dolu → hata, bilinmeyen adım türü → hata, gerçek `content/landmarks.json` → hata yok.
- [ ] **Step 2: Çalıştır, FAIL gör.**
- [ ] **Step 3: Uygula** (veri, UnitRules, ContentDB, validator, asset prefix `landmark` → `assets/images/landmarks/`, naming.md satırı, 12 `label.landmark.<id>` etiketi, sabitler). `vo.yapi.<id>` satırları Task 7'de eklenir; bu görevde validator testinin gerçek dosya kontrolü için 12 satırı ve `vo.yapi.insa`, `vo.yapi.alan`, `vo.yapi.dokun` satırlarını Task 7'deki metinlerle şimdiden `voice_lines.tr.json`'a ekle (metinler Task 7 tablosunda).
- [ ] **Step 4: Çalıştır, PASS gör** (`test_unit_rules.gd`, içerik doğrulama testleri, `test_motivation_guards.gd`).
- [ ] **Step 5: Commit** `feat(yapilar): yapı verisi ve ünite bölüm kuralları`

### Task 2: Oyuncak sözlüğü ve oyuncak bileşeni

**Files:**
- Create: `scripts/core/toy_steps.gd`, `scenes/components/landmark_toy.gd`, `scenes/components/landmark_toy.tscn`, `tests/unit/test_toy_steps.gd`, `tests/integration/test_landmark_toy.gd`

**Interfaces:**
- Produces `ToySteps` (`class_name ToySteps`, statik): `KINDS: Array[String] = ["glow", "dim", "wobble", "swing", "spin", "sparkle", "visitor", "sound"]`; `parse(step: String) -> Dictionary` (`{"kind": ..., "sfx": ...}`; `sound:sfx.x` → kind `sound`, sfx `sfx.x`); `valid(step: String) -> bool`; `next_index(i: int, count: int) -> int` (döngü, count 0 → 0).
- Produces `LandmarkToy` (Control, `class_name` yok; sahne `landmark_toy.tscn`): `setup(image_key: String, steps: Array, spin_key: String = "", visitors: PackedStringArray = []) -> void`, `tap() -> void`, `step_index() -> int`, `is_lit() -> bool`, `is_busy() -> bool`, sinyal `tapped`. Boyut en az `TOY_MIN_TARGET`. `app`/`audio` alanları testte değişir.
  - Her `tap()` sıradaki adımı oynatır ve indeksi ilerletir. Adım oynarken gelen dokunuş yok sayılır (`is_busy`), en çok 0,8 sn.
  - `glow`: ışık açılır (modulate parlak, kalıcı) — `is_lit` true; `dim`: söner. Hareket azaltılınca da aynıdır (renk değişimi).
  - `wobble`/`swing`/`spin`: kısa dönme ya da sallanma; hareket azaltılınca yerine 0,4 sn'lik renk vurgusu.
  - `sparkle`: tek seferlik kıvılcım (`CPUParticles2D`, tek atım); hareket azaltılınca renk vurgusu. Bir adımda en çok bir parlama.
  - `visitor`: `visitors` listesinden sıradaki avatar görseli yapının önünden geçer (≤0,8 sn); hareket azaltılınca 0,6 sn yanında görünüp kaybolur. Liste boşsa renk vurgusu.
  - `sound`: `audio.play_sfx(sfx)`; aynı ses 0,8 sn içinde yeniden başlatılmaz.
  - `toy` boşsa (`respectful`) `tap()` hiçbir şey yapmaz.

- [ ] **Step 1: Başarısız testleri yaz:** `parse`/`valid`/`next_index`; bileşende `test_tap_cycles_steps` (3 adım, 4 dokunuş → indeks 1'e döner), `test_glow_then_dim_toggles_lit`, `test_tap_while_busy_ignored`, `test_sound_step_plays_once_per_window` (FakeServices `sfx` listesi), `test_respectful_tap_does_nothing`, `test_reduce_motion_no_rotation` (hareket azaltılınca `rotation` 0 kalır), `test_min_target_size`.
- [ ] **Step 2: FAIL gör. Step 3: Uygula. Step 4: PASS gör.**
- [ ] **Step 5: Commit** `feat(yapilar): oyuncak sözlüğü ve oyuncak bileşeni`

### Task 3: İlerleme ve kayıt: ünite süsü, bekleyen inşa

**Files:**
- Modify: `autoload/progress.gd`, `scripts/core/save_schema.gd`, `scripts/core/tree_house_rules.gd`
- Test: `tests/unit/test_progress.gd`, `tests/unit/test_save_schema.gd`, `tests/unit/test_tree_house_rules.gd`

**Interfaces:**
- Profil alanları (`new_profile`): `decor_count: int = 0` (açılmış süs sayısı), `decor_seen: int = 0` (Ağaç Evi'nde görülmüş süs sayısı; "yeni" parıltısı için), `landmarks_shown: Variant = null` (inşası gösterilmiş bölüm kimlikleri; `null` = henüz tohumlanmadı).
- `SaveSchema._fill_defaults`: profilde `decor_count` yoksa `TreeHouseRules.unlocked_count(toplam best_stars, TreeHouseRules.LEGACY_CATALOG)` (LEGACY_CATALOG = 12) ile, `decor_seen` yoksa `decor_count` ile doldurulur. `landmarks_shown` yoksa `null`. VERSION 3 kalır. `_normalize` `decor_count`/`decor_seen`'i int yapar.
- `Progress.record_node` sonucu yeni anahtar: `unit_done: bool` (bu kayıtla ünitenin bütün düğümleri ilk kez bitti). `unit_done` ise `decor_count = mini(decor_count + 1, katalog boyu)`. `new_decor` artık bu artışla dolar (geriye uyum; sonuç ekranı Task 6'da duyurmayı bırakır). `record_partial` ve `record_review` süs açmaz.
- `Progress.decor_unlocked(pid)` = katalogun ilk `decor_count` öğesi. `next_decor_threshold` kaldırılır (çağıranlar Task 6'da güncellenir; bu görevde derleme kırılmasın diye `tree_house.gd`'deki çağrıyı geçici olarak `-1` döndüren bir sürüme bağlamak yerine fonksiyonu Task 6'ya kadar `-1` döndürecek şekilde bırak ve yorumla işaretle).
- `Progress.decor_new_keys(pid) -> PackedStringArray` (indeksi `decor_seen` ve üstü olan açık süsler), `Progress.mark_decor_seen(pid)`.
- `Progress.landmark_segments(grade: int, subject: String) -> Array[Dictionary]` (`UnitRules.segments_for(content.units(...), content.landmarks())`).
- `Progress.pending_builds(pid, grade, subject) -> PackedStringArray`: `landmarks_shown` null ise önce o anda bitmiş bütün bölümlerle tohumlar ve kaydeder (eski kayıtta inşa seli olmaz), sonra `UnitRules.pending_builds`. `Progress.mark_build_shown(pid, segment_id)`.
- `Progress.say_once(pid, line_id) -> bool`: satır bu profile daha önce söylenmediyse true döner ve `heard`'e kaydeder; söylendiyse false.

- [ ] **Step 1: Başarısız testleri yaz:** `test_unit_done_increments_decor_count_once` (üniteyi bitir → +1; aynı düğümü tekrar oyna → artmaz); `test_decor_count_capped_by_catalog`; `test_partial_and_review_do_not_unlock_decor`; `test_old_profile_decor_count_from_stars` (best_stars toplamı 31 → 4, `decor_seen` 4); `test_existing_decor_placement_kept`; `test_pending_builds_seed_on_first_use` (iki bölüm önceden bitmiş, `landmarks_shown` null → `pending_builds` boş, alan tohumlandı); `test_pending_build_after_new_completion`; `test_mark_build_shown`; `test_say_once`; `test_decor_new_keys_and_mark_seen`.
- [ ] **Step 2: FAIL gör. Step 3: Uygula. Step 4: PASS gör** (`test_progress.gd`, `test_save_schema.gd`, `test_save_service.gd`, `test_tree_house_rules.gd`, `test_map_flow.gd`).
- [ ] **Step 5: Commit** `feat(yapilar): ünite süsü sayacı ve bekleyen inşa kaydı`

### Task 4: Patika: bölüm aralıkları, tabela, avatar, yapılar

**Files:**
- Modify: `scenes/ui/region_path.gd`
- Create: `scripts/core/path_layout.gd`, `tests/unit/test_path_layout.gd`, `tests/integration/test_region_landmarks.gd`

**Interfaces:**
- Produces `PathLayout` (statik): `stop_x(i: int, gap_slots_before: int) -> float` = `MARGIN + i*SPACING + gap_slots_before*LANDMARK_GAP_PX`; `gaps_before(ids: PackedStringArray, segment_ends: PackedStringArray) -> PackedInt32Array` (her durak için kendinden önce biten bölüm sayısı); `landmark_x(end_index: int, gaps_before_end: int) -> float` (bölümün son durağından sonra aralığın ortası).
- `region_path`:
  - `_stop_center(i)` x'i `PathLayout` ile hesaplanır; eşlenmemiş derste boşluk sayısı 0 olduğundan konumlar bugünküyle birebir aynıdır. Yol eğrisi (`_path_points`) ve içerik genişliği aynı hesabı kullanır.
  - Her eşlenmiş ünitenin ilk durağından önce tabela (`map.tabela`, 120×120, dokunulmaz).
  - Bitmiş ve inşası gösterilmiş her bölümün aralığında `LandmarkToy` (görsel 240×240, `toy`, `spin`, ziyaretçiler = 6 avatar anahtarı). Yapı durgundur.
  - Yapılardan biri ilk kez dokunulabilir olduğunda (`say_once(pid, "vo.yapi.dokun")`) satır bir kez söylenir.
  - Çocuğun avatarı (profil `avatar` anahtarı, 120×120, dokunulmaz) açık durağın sol üstünde durur. `highlight` ile dönülünce önceki duraktan yeni durağa `AVATAR_HOP_S` içinde yay çizerek zıplar; hareket azaltılınca doğrudan yeni yerde. Avatar bütün derslerde görünür.
  - Sorgular: `landmark_ids() -> PackedStringArray` (patikada görünen yapılar), `landmark_toy(id) -> Control`, `signpost_count() -> int`, `avatar_view() -> Control`, `avatar_target() -> Vector2`.

- [ ] **Step 1: Başarısız testleri yaz:** `PathLayout` birim testleri (boşluksuz konum = eski formül; bölüm sonundan sonraki durak `LANDMARK_GAP_PX` kadar kayar). Entegrasyon (`landmark_lesson` fixture + `tests/fixtures/landmarks.json`, `test_map_flow.gd` kurulum düzeni): `test_unmapped_subject_positions_unchanged` (g1 matematik fixture'ında durak x'leri `260 + i*380`); `test_gap_after_segment_end`; `test_signpost_per_mapped_unit`; `test_built_landmark_shown_only_when_done_and_shown`; `test_no_future_landmark_or_silhouette` (bitmemiş bölüm için yapı düğümü yok); `test_landmark_touch_target_and_no_overlap` (yapı dikdörtgeni ≥128 px, durak düğmeleriyle kesişmez); `test_touch_line_said_once`; `test_avatar_next_to_open_stop`; `test_avatar_static_with_reduce_motion`; mevcut `test_map_flow.gd` geçer.
- [ ] **Step 2: FAIL gör. Step 3: Uygula. Step 4: PASS gör** (`test_path_layout.gd`, `test_region_landmarks.gd`, `test_map_flow.gd`, `test_a11y_screens.gd`).
- [ ] **Step 5: Commit** `feat(yapilar): patikada bölüm aralığı, tabela, avatar ve yapılar`

### Task 5: Yapım alanı ve dokunarak inşa

**Files:**
- Create: `scenes/components/build_plot.gd`, `scenes/components/build_plot.tscn`, `tests/integration/test_build_flow.gd`
- Modify: `scenes/ui/region_path.gd`

**Interfaces:**
- `BuildPlot` (Control): `setup(image_key: String, respectful: bool, reduce_motion: bool)`, `mode` = `"plot"` (yapım alanı) | `"build"`; `tap()`; `taps_done() -> int`; `is_complete() -> bool`; sinyal `completed`. Görseller: alan `map.yapim_alani`, yapı `image_key`. Boyut 240×240.
  - **Alan kipi:** dokununca `sfx.hammer` ve küçük toz bulutu (hareket azaltılınca toz yok); ilk kez `say_once(pid, "vo.yapi.alan")`. Yığın büyümez, yapı görseli görünmez.
  - **İnşa kipi:** `BUILD_TAPS` (hareket azaltılınca `BUILD_TAPS_REDUCED`) dokunuşta yapı aşağıdan yukarı parça parça görünür (kırpma), her dokunuşta `sfx.build_step`; dokunuşlar arası 0,25 sn'den hızlı dokunuş yok sayılır. `BUILD_AUTO_S` içinde dokunulmazsa kalan parçalar kendiliğinden tamamlanır. Bitince `sfx.build_done` (respectful'da yok) ve `completed`. `respectful` ise dokunuş beklenmez, yapı 1 sn içinde kendiliğinden belirir.
- `region_path` akışı:
  - Yapım alanı yalnızca `UnitRules.current_segment` bölümünün aralığında, o bölümün yapısı yoksa ve `not BreakAdvisor.near_end(remaining_seconds())` ve `not session_timer.is_locked()` iken görünür. Gelecekteki bölümlerde alan yoktur.
  - Girişte `pending_builds` boş değilse **yalnızca ilki** oynatılır: kamera `CAMERA_SLIDE_S` içinde (yumuşak) bölüm aralığına kayar (hareket azaltılınca doğrudan), `vo.yapi.insa` söylenir (respectful'da söylenmez), `BuildPlot` inşa kipinde açılır. `completed` → `mark_build_shown`, Bilge `vo.<landmark voice>` satırını söyler (altyazılı), sonra kamera sıradaki açık durağı görünür yapar ve durak vurgulanır; yapı yerinde `LandmarkToy` olarak kalır. Diğer bekleyenler sonraki girişlere kalır.
  - İnşa sırasında durak düğmeleri ve Tekrar Bulutu kilitlidir; ev düğmesi çalışır (inşa yarım kalırsa bölüm bekleyen kalır ve sonraki girişte yeniden oynar).
  - Giriş yönergesi (`vo.genel.durak_sec`) inşa varsa inşadan sonra söylenir.
  - Sorgular: `build_plot() -> Control` (görünür alan ya da inşa; yoksa null), `building() -> bool`.

- [ ] **Step 1: Başarısız testleri yaz:** `test_plot_only_at_current_segment`; `test_plot_hidden_after_prewarning` (sınır 10 dk, kalan 100 sn); `test_plot_tap_hammer_and_line_once`; `test_pending_build_plays_on_entry_and_marks_shown`; `test_three_taps_complete_build` (her dokunuşta `sfx.build_step`, sonunda `sfx.build_done` ve yapı satırı); `test_fast_taps_ignored`; `test_build_auto_completes` (`BUILD_AUTO_S` dolunca; test zaman ölçeğini küçültebilir); `test_reduce_motion_single_tap_no_slide`; `test_respectful_builds_without_taps_no_celebration`; `test_only_first_pending_build_plays`; `test_stops_locked_while_building`; `test_soft_close_build_plays_next_entry` (son durak `last_stop` ile bitti → sonraki girişte inşa).
- [ ] **Step 2: FAIL gör. Step 3: Uygula. Step 4: PASS gör** (`test_build_flow.gd`, `test_region_landmarks.gd`, `test_map_flow.gd`, `test_break_flow.gd`).
- [ ] **Step 5: Commit** `feat(yapilar): yapım alanı ve dokunarak inşa`

### Task 6: Ağaç Evi ünite bağı, "yeni" parıltısı, süs oyuncakları; sonuç ekranı

**Files:**
- Modify: `content/tree_house.json`, `scenes/ui/tree_house.gd`, `scenes/ui/result.gd`, `scripts/core/tree_house_rules.gd`, `content/strings.tr.json`, `autoload/progress.gd` (`next_decor_threshold` kaldırılır)
- Test: `tests/integration/test_map_flow.gd`, `tests/unit/test_tree_house_rules.gd`, `tests/integration/test_result_screen.gd`

**Interfaces:**
- `content/tree_house.json` biçimi: `{"items": [{"key": "decor.<ad>", "toy": [<adım>...]}, ...]}` — mevcut 12 süs aynı sırada başta, ardından 18 yeni süs (toplam 30): `ucurtma, oyuncak_tren, ksilofon, yapboz, renkli_top, sallanan_at, kus_yemligi, teraryum, deniz_kabugu, muzik_kutusu, boya_paleti, tahta_bloklar, kaktus, pelus_ayi, gezegen_mobil, davul, cicek_vazo, gemi_maketi`. Her süsün 1–3 adımlık `toy`'u (ör. `mantar_lamba: ["glow","dim"]`, `balik_kavanozu: ["sparkle","wobble"]`, `ruzgar_cani: ["swing","sound:sfx.toy_bell"]`, `ksilofon: ["sound:sfx.toy_xylophone","wobble"]`). `TreeHouseRules.load_items` eski düz-dize biçimini de okur (testler için) ve `item_toy(key)` verir; `LEGACY_CATALOG = 12`. 18 `label.decor.<ad>` etiketi eklenir. Validator: her adım `ToySteps.valid`.
- `tree_house.gd`:
  - Sayaç etiketi, kilit yuvası ve `vo.genel.agac_ev_kilitli` kullanımı kaldırılır (satır `voice_lines`'ta kalır, kullanılmaz).
  - Raf, yerleştirilmemiş süsleri yatay kaydırılabilir bir sırada tutar (30 süs sığar; süs boyu değişmez).
  - `decor_new_keys` içindeki süsler rafta tek seferlik "yeni" işaretiyle görünür: hareketsiz küçük yıldız rozeti (`ui.star`, 48 px, sağ üst) ve hareket azaltılmamışsa bir kez yumuşak parıltı (≤3 parlama/sn). Sahneden çıkınca `mark_decor_seen`.
  - Odadaki ya da raftaki süse **dokunma** (basış ve bırakış arasında < 12 px hareket ve < 0,4 sn) o süsün `toy` adımını `LandmarkToy` mantığıyla oynatır ve süs yerinden oynamaz; daha uzun ya da hareketli basış bugünkü gibi sürüklemedir ve oyuncak adımı oynatmaz.
  - Sorgular: `new_badge_keys() -> PackedStringArray`, `tap_item(key)`, `item_toy_index(key) -> int`; `counter_text()` ve `lock_slot()` kaldırılır (testler güncellenir).
- `result.gd`: `new_decor` artık gösterilmez ve duyurulmaz (`vo.genel.hediye` ve süs görseli çıkar; çıkartma sırası aynı kalır).

- [ ] **Step 1: Başarısız testleri yaz / güncelle:** `test_no_counter_or_lock_slot`; `test_new_badge_once_then_cleared`; `test_tap_plays_toy_not_drag`; `test_drag_does_not_play_toy`; `test_shelf_scrolls_with_30_items` (30 açık süs, raftaki son süse kaydırarak ulaşılır, hiçbiri ekran dışına taşmaz); `test_result_does_not_announce_decor`; `tree_house_rules` yeni biçim ve eski biçim okuma; eski `test_lock_slot_says_more_stars` ve `test_result_shows_new_decor` kaldırılır ya da yeni davranışa çevrilir.
- [ ] **Step 2: FAIL gör. Step 3: Uygula. Step 4: PASS gör** (`test_map_flow.gd`, `test_tree_house_rules.gd`, `test_result_screen.gd`, `test_progress.gd`, `test_a11y_screens.gd`, `test_motivation_guards.gd`).
- [ ] **Step 5: Commit** `feat(agac-evi): süsler üniteye bağlı, sayaç yok, yeni parıltısı ve süs oyuncakları`

### Task 7: Asset partileri, QA ve ekran görüntüleri

**Files:**
- Create: `asset-requests/102-ada-yapilari-pilot.md`, `asset-requests/103-agac-evi-susleri-2.md`, `asset-requests/104-ada-yapilari-seslendirme.md`, `asset-requests/106-ada-yapilari-efektler.md`
- Modify: `asset-requests/README.md`, `docs/qa-checklist.md`, `tools/ui_screenshots.gd`, `content/voice_lines.tr.json` (Task 1'de eklenen satırların son kontrolü)

**Partiler** (biçim: 023/100 görsel, 101 ses; prompt'lar İngilizce, kopyala-yapıştıra hazır, stil bloğu tam metin, metin/harf/rakam yok, `İnsan: yok`):
- **102** (görsel, STYLE_SPRITE, Harf Vadisi paleti, 3/4 açı, şeffaf, 1:1): 12 yapı (`assets/images/landmarks/<id>.png`), `ruzgargulu.parca` ayrı katman, `map.yapim_alani` (kazıklar ve küçük malzeme yığını; yapı silüeti yok), `map.tabela` (yazısız tahta tabela). Bayrak direğinde Türk bayrağı doğru oranlarla, saygılı, sade.
- **103** (görsel, STYLE_SPRITE, Ağaç Evi paleti): 18 yeni süs, mevcut 12 süsle aynı boy ve çerçeve.
- **104** (ses, VoxCPM2, BILGE): aşağıdaki 15 satır; "ne işe yarar" cümleleri **öğretmen gözden geçirmesi** işaretiyle.

| anahtar | konuşmacı | metin |
|---|---|---|
| vo.yapi.insa | BILGE | Burada bir şey yapalım! Dokun, birlikte kuralım. |
| vo.yapi.alan | BILGE | Burada bir şey yapılacak. |
| vo.yapi.dokun | BILGE | Yaptıklarımıza dokunabilirsin. |
| vo.yapi.okul_cani | BILGE | Okul çanı! Çan çalınca sesini uzaktan duyarız. |
| vo.yapi.cop_kutusu | BILGE | Çöp kutusu! Çöplerimizi yere değil, çöp kutusuna atarız. |
| vo.yapi.bayrak_diregi | BILGE | Bayrak direği. Bayrağımız okul bahçesinde dalgalanır. |
| vo.yapi.posta_kutusu | BILGE | Posta kutusu! Yazdığımız mektupları buraya atarız. |
| vo.yapi.kus_evi | BILGE | Kuş evi! Kuşlar burada dinlenir, biz de onlara yem bırakırız. |
| vo.yapi.fidan | BILGE | Fidan! Fidanı sularız, zamanla büyür. |
| vo.yapi.kitaplik | BILGE | Kitaplık! Okuduğumuz kitabı yerine koyarız. |
| vo.yapi.okuma_banki | BILGE | Okuma bankı! Burada oturup kitap okuruz. |
| vo.yapi.sahne | BILGE | Sahne! Burada şarkı söyler, yeteneklerimizi gösteririz. |
| vo.yapi.ruzgargulu | BILGE | Rüzgârgülü! Rüzgârın nereden estiğini gösterir. |
| vo.yapi.cesme | BILGE | Çeşme! Suyu içeriz ama boşa akıtmayız. |
| vo.yapi.trafik_isigi | BILGE | Trafik ışığı! Yeşil ışıkta, sağa sola bakıp geçeriz. |

- **106** (efekt adayları, CC0 ya da kodla üretilmiş; üretim/indirme sahibin onayından sonra): `sfx.build_step` (tahta "tok"), `sfx.build_done` (kısa, yumuşak kutlama), `sfx.hammer`, `sfx.toy_bell`, `sfx.toy_bird`, `sfx.toy_drum`, `sfx.toy_water`, `sfx.toy_xylophone`.
- README durum tablosuna 102, 103, 104, 106 satırları: `⏳ Bekliyor (sahip onayı)`.
- `docs/qa-checklist.md`: "Motivasyon M2a — ada yapıları pilotu (Emrah, cihazda)" — en az 8 adım (u01'i bitir → patikaya dönüşte inşa; 3 dokunuş; dokunmadan bekle → kendiliğinden; hareket azaltılmış inşa; yapıya dokununca oyuncak döngüsü; yapım alanı yalnız o anki bölümde ve ön uyarıdan sonra yok; Ağaç Evi'nde sayaç yok, yeni süs parıltısı bir kez; süse dokunma ile sürükleme ayrımı; eski kayıtta süsler yerinde).
- `tools/ui_screenshots.gd`: g1 Türkçe patikasında bitmiş iki bölüm, yapım alanı ve avatar (`17_region_path_landmarks`); inşa ortası (`17b_region_path_build`); 30 süslü Ağaç Evi rafı (`18_tree_house_full_shelf`).

- [ ] **Step 1: Partileri, README'yi, QA bölümünü ve ekran görüntüsü adımlarını yaz.**
- [ ] **Step 2: Doğrula:** `test_all_content_valid` ve `test_motivation_guards.gd` PASS; ekran görüntüsü aracını çalıştırma (denetleyici çalıştırır).
- [ ] **Step 3: Commit** `docs(asset): ada yapıları pilotu partileri 102–104, 106; QA ve ekran görüntüleri`

---

## Kapsam dışı (M2b)
- Dünya haritasında yapı süsleri, sınıf değişince ek parça (S3), diğer sınıf ve dersler için tema eşlemesi.
- Mağaza metni ve tanıtım sayfası güncellemesi [VEL-08] (yapılar bütün bölgelere gelince).
