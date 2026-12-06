# Motivasyon M2b: Ada yapıları bütün bölgelerde — Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** M2a'da yalnızca 1. sınıf Türkçe'de çalışan ada yapıları bütün sınıflara ve derslere yayılır (69 ünite). Aynı temanın sonraki sınıftaki ünitesi bitince yapıya küçük bir ek parça gelir. Tamamlanan yapılar haritada küçük, dokunulamayan süsler olarak görünür. `region_path.gd` bölünür.

**Architecture:** Veri `content/landmarks.json` içindedir: ünite → bölümler (`until`, `landmark`). Sınıflar arası tema paylaşımı, aynı dersin farklı sınıflardaki ünitelerinin aynı yapı anahtarını kullanmasıyla kurulur. Ek parça kuralı saf mantıktır (`UnitRules`). Patikadaki yapı, yapım alanı, inşa ve avatar kodu `region_path.gd`'den `scenes/ui/path_landmarks.gd` yardımcısına taşınır. Ek parçalar kodla çizilir (görsel gerekmez).

**Tech Stack:** Godot 4.7.1, statik tipli GDScript, GUT.

**Spec:** `docs/superpowers/specs/2026-12-05-motivasyon-ve-merak-design.md` (Katman 2, S3, S13, §1.4, §3, §6 M2b). Karar günlüğü: `docs/reviews/2026-12-05-motivasyon-uzman-istisaresi.md`.

**Dal:** `feat/motivasyon-m2b` (`main`'den).

## Global Constraints

- Yapı ünitenin **temasından** seçilir; sınıflar arasında ünite sırasına göre değil temaya göre paylaşılır. Aynı sınıf ve derste iki bölüm aynı yapıyı kullanmaz. Farklı dersler aynı yapı anahtarını paylaşmaz.
- Her yapı tek cümlelik bir "ne işe yarar" cümlesi verir: soru değil, puan yok, öğrenme çıktılarıyla uyumlu, öğretmen gözden geçirmesine işaretli. Tehlikeli yerler yapı olmaz (kuyu, priz gibi). Atatürk temalı ünitelerin yapısı saygılıdır (`respectful: true`, oyuncak adımı yok).
- 8 ve daha fazla duraklı ünitelerde içerikteki konu sınırında ikinci, ayrı bir yapı olur (S13). Yapı tahta tahta büyümez.
- Sınıf değişince önceki yapılar kalır; aynı temanın yeni sınıftaki bölümü bitince yapıya küçük bir **ek parça** gelir (S3). Tamamen yeni bir yapı gelmez. Ek parçalar: 2. sınıf → küçük flama dizisi, 3. sınıf → renkli ışık dizisi; saygılı yapıda flama ya da ışık yerine yapının dibinde çiçekler. Hepsi kodla çizilir, yazısızdır, yanıp sönmez (≤ 3 Hz kuralı).
- Haritada tamamlanan yapılar bölgede küçük, **dokunulamayan** süslerdir (`MOUSE_FILTER_IGNORE`); haritaya dokununca bölgeye girilir. Gelecekteki yapı ya da silüet hiçbir yerde görünmez.
- Ekranda aynı anda yalnızca bir öğe hareketle dikkat çeker: sıradaki durak. Yapılar ve harita süsleri durgundur.
- Hangi ünitenin hangi yapıyı açtığı sabittir; rastgelelik yok. Bütün yapılar eşit değerdedir; sayaç yok.
- Kayıt şeması sürümü değişmez (3). `landmarks_shown` bölüm kimlikleri (`<unit_id>#<n>`) tutar; eski kayıtlarda bitmiş bölümler inşa animasyonu oynamadan yerinde görünür (M2a'daki tembel tohumlama kuralı bütün derslere uygulanır).
- Kullanıcıya görünen metin yalnızca `content/strings.tr.json` / `content/voice_lines.tr.json`; her yönerge seslendirilir. Ders adları tam: Matematik, Türkçe, Hayat Bilgisi, Fen Bilimleri. Müfredat kodu uydurulmaz.
- Görsel ve ses üretimi yok: yeni yapı görselleri ve satırları asset partilerine yazılır; kod yer tutucuyla çalışır.
- GDScript statik tipli; saf mantık `scripts/core/`; test paketi sıralı (tek `godot` süreci).

## Review Focus

1. **Önce 2. sınıfta başlayan çocuk:** 1. sınıf geçmişi yokken 2. sınıf bölümü bitince ek parça değil temel yapı kurulur; sonra 3. sınıfta aynı tema bitince 3. sınıf ek parçası gelir.
2. **Eski kayıt:** M2a öncesi ve M2a sonrası kayıtlarda bitmiş bütün bölümler (bütün derslerde) girişte inşa seli olmadan görünür; ek parçalar da animasyonsuz görünür.
3. **Aynı ünitede iki bölüm (S13):** ikinci yapı birinci yapıyla karışmaz; ek parça kuralı bölüm sırasına göre doğru eşleşir.
4. **Harita kalabalığı:** Türkçe bölgesinde 12, Matematik'te 10'dan fazla yapı olduğunda süsler bölge dışına taşmaz, bölge düğmesini ve köşe düğmelerini örtmez, dokunmayı yutmaz.
5. **`region_path` bölünmesi:** M2a ve M3 davranışları (inşa, oyuncak, avatar, istek balonu, süre dolması) değişmeden kalır; mevcut testler değiştirilmeden geçer.

---

### Task 1: Bütün üniteler için tema ve yapı eşlemesi

**Files:**
- Modify: `content/landmarks.json`, `content/voice_lines.tr.json`, `content/strings.tr.json` (yalnızca gerekirse)
- Create: `docs/curriculum/landmark-themes.md` (öğretmen gözden geçirme tablosu)
- Test: `tests/unit/test_landmarks_content.gd` (yeni)

**Interfaces:**
- Produces: `landmarks.json` → `units` bütün 69 ünite için bölüm listesi; `landmarks` yeni yapı anahtarları (`image: "landmark.<key>"`, `voice: "vo.yapi.<key>"`, `respectful`, `spin`, `toy`). Sınıflar arası paylaşım aynı anahtarla.
- Mevcut 12 yapı ve 1. sınıf Türkçe eşlemesi değişmez.

**Kararlar (bu görevde uygulanır):**
- **Türkçe 2. ve 3. sınıf** (16 ünite) yeni yapı istemez, 1. sınıf temalarına bağlanır (tek bölüm, ünite sonu):
  - değerler → `cop_kutusu` (g2.u01, g3.u01)
  - Atatürk → `bayrak_diregi` (g2.u02, g3.u02)
  - doğa → `kus_evi` (g2.u03, g3.u03)
  - okuma → `kitaplik` (g2.u04, g3.u04)
  - yetenek → `sahne` (g2.u05, g3.u05)
  - bilim → `ruzgargulu` (g2.u06, g3.u06)
  - kültür → `cesme` (g2.u07, g3.u07)
  - hak ve sorumluluk → `trafik_isigi` (g2.u08, g3.u08)
- **Hayat Bilgisi** (17 ünite, 6 tema; adlar üç sınıfta aynı): tema başına bir yeni yapı; aynı adlı üniteler aynı yapıyı paylaşır.
- **Matematik** (19 ünite) ve **Fen Bilimleri** (8 ünite, yalnızca 3. sınıf): her ünite temasına göre bir yapı; Matematik'te sınıflar arası aynı temadaki üniteler (sayılar, işlemler, geometri, ölçme, veri) aynı yapıyı paylaşır, ama aynı sınıfta iki ünite aynı yapıyı kullanmaz (ör. 2. sınıfta "Sayılar ve Nicelikler (1)" ve "(2)" farklı yapılar alır).
- **S13:** 8+ duraklı Matematik ünitelerinde (g1.u02, g2.u01–u04, g3.u01–u03) ikinci bölüm sınırı, düğümlerin çıktı kodlarının değiştiği yerde seçilir (`content/g*/matematik/u*.json` düğüm `outcomes` alanları); sınır ünitenin ortasına en yakın kod değişimidir.
- Yeni yapılar güvenli, 6–9 yaş için tanıdık, adada durabilecek nesnelerdir (ör. Hayat Bilgisi: okul panosu, ilk yardım dolabı, piknik masası, pazar tezgâhı, geri dönüşüm kutuları, resim sehpası; Matematik: sayı boncuklu abaküs, terazi, kumbara, saat kulesi, sütun grafikli pano gibi; Fen: büyüteç standı, kaya yığını, termometre değil — tehlikesiz). Kesin seçim uygulayıcının önerisidir ve `landmark-themes.md`'de öğretmen gözden geçirmesine işaretlenir.
- Her yeni yapı için `vo.yapi.<key>` satırı: "<Ad>. <ne işe yarar cümlesi>" biçiminde (mevcut 12 satırla aynı biçim), konuşan BILGE.
- Oyuncak adımları M2a sözlüğünden (`ToySteps`): 2–3 adım, en az biri `visitor` ya da `sound:<sfx>`; ses efekti anahtarları `sfx.toy_*` adlandırmasıyla (yeni efektler Görev 6'da partiye yazılır).

- [ ] **Step 1: Test** — `test_landmarks_content.gd`: (a) içerikteki 69 ünitenin hepsi `units`'te; (b) her bölümün `until`'i ünitenin düğümü ve bölümler ünitenin bütün düğümlerini kapsar; (c) 8+ duraklı ünitelerde tam 2 bölüm, diğerlerinde 1 (1. sınıf Türkçe M2a eşlemesi aynen); (d) aynı sınıf + ders içinde yapı anahtarı tekrar etmez; (e) bir yapı anahtarı yalnızca tek derste kullanılır; (f) her yapının `vo.yapi.<key>` satırı var ve "?" içermez; (g) Atatürk ünitelerinin yapısı `respectful`; (h) `ContentValidator.validate_landmarks` hata vermez; (i) ilk 12 yapının tanımı değişmemiş.
- [ ] **Step 2: Çalıştır → FAIL.**
- [ ] **Step 3: Veriyi, satırları ve `landmark-themes.md` tablosunu yaz** (sütunlar: ünite, ünite adı, bölüm sınırı, yapı, cümle, gerekçe, öğretmen notu).
- [ ] **Step 4: Bu test + `test_all_content_valid` + `test_content_consistency` + `test_region_landmarks` → PASS.**
- [ ] **Step 5: Commit** — `feat(yapilar): bütün üniteler için tema ve yapı eşlemesi`

---

### Task 2: Ek parça kuralları (saf mantık)

**Files:**
- Modify: `scripts/core/unit_rules.gd`, `scripts/core/content_validator.gd`, `autoload/progress.gd`
- Test: `tests/unit/test_unit_rules.gd`, `tests/unit/test_progress.gd` (ya da yeni `test_progress_landmarks.gd`)

**Interfaces:**
- Produces (`UnitRules`, static):
  - `grade_of_segment(seg_id: String) -> int` — `g<N>.` önekinden; tanınmazsa 1.
  - `landmark_levels(landmark: String, built: PackedStringArray, seg_landmark: Dictionary) -> Array[int]` — `built` içindeki (kurulmuş) bölümlerden yapısı `landmark` olanların sınıfları, sıralı ve tekrarsız. `seg_landmark`: bölüm kimliği → yapı anahtarı.
  - `addon_grades(levels: Array[int]) -> Array[int]` — ilk (en küçük) sınıf temeldir; kalanlar ek parçadır.
  - `build_kind(seg_id: String, built: PackedStringArray, seg_landmark: Dictionary) -> String` — `"base"` (bu yapının daha küçük sınıfta kurulmuş bölümü yoksa) ya da `"addon"`.
- `ContentValidator.validate_landmarks`: aynı sınıf + derste yinelenen yapı ve iki derste paylaşılan yapı hata olur.
- **Katalog büyümesi (sessiz tohumlama):** `Progress` profil alanı `landmarks_known: Array` (varsayılan `null`, şema sürümü değişmez, `_fill_defaults` doldurmaz; `null` = hiç bilinmiyor). `Progress.pending_builds` her çağrıda: bütün sınıf ve derslerin güncel bölüm kimlikleri içinde `landmarks_known`'da olmayanlardan **bitmiş** olanlar `landmarks_shown`'a sessizce eklenir, sonra `landmarks_known` = güncel bütün kimlikler. Böylece içerik güncellemesiyle eklenen bölümlerin önceden bitmiş olanları inşa animasyonu oynatmaz (M2a'yı deneyen cihazlar dahil); katalogda zaten bilinen bir bölüm sonradan biterse inşa normal oynar. Saf kısmı `UnitRules.silent_seed(all_ids: PackedStringArray, known: Array, shown: Array, done: Callable) -> Dictionary` (`{"shown": Array, "known": Array}`; girdileri değiştirmez). M2a'nın `landmarks_shown == null` tohumlaması bu kuralla aynı sonucu verir ve korunur.

- [ ] **Step 1: Testler** — `silent_seed`: bilinmeyen + bitmiş → shown'a eklenir; bilinen + sonradan biten → eklenmez (inşa oynar); `known` null → bütün bitmişler sessiz; girdiler değişmez; `Progress.pending_builds` ile M2a tohumlanmış (yalnız 1. sınıf Türkçe) bir kayıtta 2. sınıf Matematik'te bitmiş bölüm bekleyen inşa olarak dönmez. Ayrıca: g1'de kurulmuş `kitaplik` + g2 bölümü → `build_kind == "addon"`, `addon_grades([1,2]) == [2]`; yalnızca g2 kurulmuşsa g2 bölümü `"base"`, sonra g3 → `"addon"` ve `addon_grades([2,3]) == [3]`; aynı sınıfta ikinci bölüm (S13) farklı yapı olduğundan `"base"`; geçersiz kimlikte sınıf 1; doğrulayıcı yinelenen yapıyı ve dersler arası paylaşımı yakalar.
- [ ] **Step 2: Çalıştır → FAIL.**
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: `test_unit_rules.gd` + `test_landmarks_content.gd` + Progress testleri + `test_build_flow.gd` → PASS.**
- [ ] **Step 5: Commit** — `feat(yapilar): sınıf değişince ek parça kuralı`

---

### Task 3: `region_path.gd` bölünmesi (davranış değişmez)

**Files:**
- Create: `scenes/ui/path_landmarks.gd` (Node ya da RefCounted yardımcı; sahnesiz)
- Modify: `scenes/ui/region_path.gd`
- Test: mevcut `test_region_landmarks.gd`, `test_build_flow.gd`, `test_wish_balloon.gd`, `test_map_flow.gd`, `test_break_flow.gd`, `test_a11y_screens.gd` **değiştirilmeden** geçer.

**Interfaces:**
- `path_landmarks.gd`: bölüm hazırlığı (`_prepare_segments`), tabelalar, yapılar (`_add_landmarks`, `_place_landmark`, `_landmark_info`, `_gap_center`), yapım alanı (`_add_plot`, `_plot_allowed`, `_new_plot`), inşa akışı (`_play_build`, `_on_build_completed`), avatar (`_add_avatar`, `_avatar_pos`, `_avatar_key`, zıplama) ve istek balonunun patika tarafı (`_wish_toys`). `region_path.gd`'nin dışa açık test kancaları (`landmark_ids`, `landmark_toy`, `build_plot`, `building`, `building_segment`, `build_slide_animated`, `avatar_view`, `avatar_target`, `signpost_count`, `wish_view`) aynı adla kalır ve yardımcıya iletir.
- Hedef: `region_path.gd` ≤ 550 satır; yardımcı tek sorumluluklu (patikadaki yapılar ve inşa).

- [ ] **Step 1: Taşımadan önce yukarıdaki test dosyalarını çalıştır, sonuçları kaydet (taban).**
- [ ] **Step 2: Taşı; davranış ve zamanlama aynı.**
- [ ] **Step 3: Aynı test dosyaları → taban ile aynı sayılar, PASS, hata/yetim yok.**
- [ ] **Step 4: Commit** — `refactor(patika): yapı ve inşa kodu path_landmarks.gd'ye`

---

### Task 4: Patikada ek parça: çizim ve inşa akışı

**Files:**
- Create: `scenes/components/landmark_addon.gd` (kodla çizilen ek parça katmanı)
- Modify: `scenes/ui/path_landmarks.gd`, `scenes/components/landmark_toy.gd` (ek parça katmanını taşıyabilmek için), `scenes/components/build_plot.gd` (ek parça kipi), `content/voice_lines.tr.json`
- Test: `tests/integration/test_landmark_addons.gd`

**Interfaces:**
- Consumes: Görev 2 (`UnitRules.landmark_levels`, `addon_grades`, `build_kind`), Görev 3 yardımcısı.
- `LandmarkAddon` (Control): `setup(grade: int, respectful: bool)`; 2 → flama dizisi, 3 → renkli ışık dizisi, saygılı → dipte çiçekler; yazı yok, `MOUSE_FILTER_IGNORE`, durgun (ışıklar yanıp sönmez).
- Patikada her yapı, kurulmuş seviyelerine göre temel görsel + `addon_grades` için ek parça katmanlarıyla çizilir (yapı başka sınıfın patikasında da aynı görünür).
- Bekleyen bölüm `"addon"` ise inşa akışı: kamera aynı kurallarla yapıya kayar (yapım alanı yerine mevcut yapının konumu; yapı bu patikada yoksa ünite sonundaki yapı aralığına temel yapı animasyonsuz yerleşir, ek parça oradan büyür), **tek dokunuş** ya da `BUILD_AUTO_S` sonra kendiliğinden ek parça belirir (hareket azaltılmışsa anında), `sfx.build_done`, Bilge `vo.yapi.ek_parca` ("Yapımıza yeni bir parça eklendi!") der. Bölüm `landmarks_shown`'a eklenir.
- `"base"` bölümleri M2a akışını aynen kullanır.

- [ ] **Step 1: Testler** — 1. sınıf `kitaplik` bölümü kurulmuş profil + 2. sınıf Türkçe u04 bitince: girişte ek parça inşası oynar, tek dokunuşla biter, `vo.yapi.ek_parca` söylenir, yapıda 2. sınıf ek parçası var; aynı profil 1. sınıf patikasına dönünce `kitaplik` ek parçayla görünür; yalnız 2. sınıfta başlayan profilde aynı bölüm `"base"` (3 dokunuş); saygılı yapıda çiçek katmanı, flama yok; ek parça katmanında `Label` yok ve fare filtresi IGNORE; hareket azaltılmışken ek parça anında; süre inşa sırasında dolarsa M2a kuralı (inşa bekler).
- [ ] **Step 2: Çalıştır → FAIL.**
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Bu test + Görev 3'teki test dosyaları → PASS.**
- [ ] **Step 5: Commit** — `feat(yapilar): sınıf değişince ek parça, patikada çizim ve inşa`

---

### Task 5: Haritada yapı süsleri

**Files:**
- Modify: `scenes/ui/world_map.gd`
- Create (gerekirse): `scripts/core/map_decor.gd` (yerleşim kuralı, saf)
- Test: `tests/unit/test_map_decor.gd`, `tests/integration/test_map_landmarks.gd`

**Interfaces:**
- `MapDecor.slots(count: int, zone: Rect2, avoid: Array[Rect2]) -> Array[Rect2]` — bölge alanı içinde deterministik ızgara; `avoid` (bölge rozeti, Ağaç Evi düğmesi, köşe düğmeleri, istek balonu alanı) ile kesişmez; sığmayanlar gösterilmez (sayaç ya da "+N" yok).
- Harita, profilin kurulmuş bölümlerinden yapı anahtarlarını (tekrarsız, `landmarks.json` sırasıyla) bölgesine göre yerleştirir; boyut 72 px; `MOUSE_FILTER_IGNORE`; hareket yok; ek parçalar haritada çizilmez (küçük boyda okunmaz).
- Profil değişince süsler o profile göre yeniden kurulur.

- [ ] **Step 1: Testler** — yerleşim deterministik ve `avoid` ile kesişmiyor; 16:9, 4:3 ve 20:9'da süsler bölge alanında; kurulmamış yapı yok; süslere tıklamak bölgeye girişi engellemez (bölge düğmesine yapılan dokunuş yine bölgeyi açar); haritada en fazla bir hareketli öğe kuralı bozulmaz (süslerde tween yok).
- [ ] **Step 2: Çalıştır → FAIL.**
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Bu testler + `test_map_flow.gd` + `test_wish_balloon.gd` → PASS.**
- [ ] **Step 5: Commit** — `feat(harita): tamamlanan yapılar bölgede süs`

---

### Task 6: Asset partileri, QA, spec notu, ekran görüntüleri, tam paket

**Files:**
- Create: `asset-requests/107-ada-yapilari-tum-bolgeler.md` (yeni yapı görselleri, 3/4 açı, dönen parça varsa ayrı katman; 102 biçimi), `asset-requests/108-ada-yapilari-seslendirme-2.md` (yeni `vo.yapi.*` satırları + `vo.yapi.ek_parca`; 104 biçimi, öğretmen gözden geçirmesi sütunu), `asset-requests/109-ada-yapilari-efektler-2.md` (yalnızca Görev 1'de eklenen yeni `sfx.toy_*` anahtarları varsa; 106 biçimi)
- Modify: `asset-requests/README.md`, `docs/qa-checklist.md` ("Motivasyon M2b"), `docs/superpowers/specs/2026-12-05-motivasyon-ve-merak-design.md` (uygulama notu), `tools/ui_screenshots.gd` (`21_region_path_addon`, `22_world_map_landmarks`)

- [ ] **Step 1:** Partileri yaz (görsel promptları İngilizce, kopyala-yapıştıra hazır, stil bloğu tam metin, görselde yazı/harf/rakam yok; `dual-style` kuralı: insan figürü yoksa STYLE_REAL adayı da istenir). README satırları "⏳ Bekliyor (sahip onayı)".
- [ ] **Step 2:** QA bölümü: ek parça görme yolu (1. sınıf profil bir Türkçe teması bitir → profil sınıfını 2 yap → aynı tema), haritada süsler, eski kayıt, hareketi azalt.
- [ ] **Step 3:** Spec notu: tema eşlemesi özeti, ek parça biçimi, harita kuralı, `region_path` bölünmesi.
- [ ] **Step 4:** Ekran görüntülerini al ve PNG'lere bak.
- [ ] **Step 5:** Tam test paketi → hepsi PASS; `tools/missing_assets.gd` yeni satır ve görselleri eksik listeler (beklenen).
- [ ] **Step 6: Commit** — `docs(yapilar): M2b partileri, QA ve spec notu`
