# Bulmaca Koyu B3a: Eksik Kilim Uygulama Planı

> **Ajan çalışanlar için:** GEREKLİ ALT BECERİ: bu planı görev görev uygulamak için superpowers:subagent-driven-development (önerilen) ya da superpowers:executing-plans kullan. Adımlar izleme için onay kutusu (`- [ ]`) sözdizimini kullanır.

**Goal:** Bulmaca Koyu'nun ikinci oyunu Eksik Kilim'i (`matrix_rug`) kurmak: kural çekirdeği, sabit tohumlu üretici ve 36 bulmaca, seç ve kur kipli oyun sahnesi, iki sözsüz gösterim, basamak 5'e ilk girişte oynayan ikinci gösterim, koy yuvası ve kapanış sahnesi; hepsi yer tutucu görsellerle ve yalnız geliştirme derlemesinde.

**Architecture:** Saf kurallar `scripts/core/matrix_rug.gd`'dedir ve 2. planın çekirdek sözleşmesine uyar. Desenler `scenes/games/matrix_rug/rug_art.gd` ile kodla çizilir; oyun, kapanış, koy yuvası ve denetim sayfası aynı çizimi kullanır. Oyun sahnesi `PuzzleGame`'i genişletir. İkinci gösterim kipi içerik dosyasında isteğe bağlı `demos` alanıyla, bulmacada isteğe bağlı `demo` alanıyla taşınır; `PuzzleRunner` gösterim turunu ihtiyaç doğduğu an kuyruğa ekler.

**Tech Stack:** Godot 4.7.2, statik tipli GDScript, GUT. Yeni bağımlılık yok.

**Spec:** `docs/superpowers/specs/2026-12-22-bulmaca-koyu-design.md` (revizyon 4): §4.3–§4.5, §5.1 (Eksik Kilim), §6, §8.1–§8.4, §8.6–§8.8.

**Bu plan 2. planın üstüne kurulur:** `docs/superpowers/plans/2026-12-23-bulmaca-koyu-b2-kayik.md`. Oradaki "Sonraki planlara verilenler" bölümü bu planın tükettiği arayüzdür; aşağıda "2. plan Görev N" diye anılan her şey o dosyadadır. 4. plan: `b3b-evler-veli`.

---

## Başlama koşulu ve PR sırası

**KAPI-1 ve KAPI-2 geçilmiş, 2. planın sekiz PR'ı da `main`'e birleşmiş olmalıdır.** KAPI-1 sonucu `docs/reviews/<tarih>-bulmaca-koyu-b0-b1-gozlem.md`, KAPI-2 sonucu `docs/reviews/<tarih>-bulmaca-koyu-b2g.md` dosyasındadır; ikisini de oku.

| PR | Dal | Görevler | İçerik |
|---|---|---|---|
| 1 | `feat/bulmaca-koyu-kilim-cekirdek` | 1, 2 | `MatrixRug` çekirdeği; dosyada ikinci gösterim kipi |
| 2 | `content/bulmaca-koyu-kilim` | 3, 4 | Üretici, 36 kilim, iki gösterim, 2 `tts_only` satır, çizim modülü, denetim sayfası |
| 3 | `feat/bulmaca-koyu-kilim-oyun` | 5, 6, 7, 8 | Oyun sahnesi: seç kipi, kur kipi, yardım, gösterimler |
| 4 | `feat/bulmaca-koyu-kilim-koy` | 9, 10 | Kipe göre gösterim; mandal parçası, kapanış, koy yuvası |

Her PR `main`'den açılır, bir önceki birleştikten sonra başlar. PR'ları Emrah birleştirir.

### KAPI-1 bulgusuna bağlı işler

1. planın B1 bulgu tablosundaki satır numaralarıyla. Bulgu yoksa işaretli adım atlanır ve kutusu "uygulanmadı (bulgu yok)" notuyla işaretlenir.

| B1 satırı | Bulgu | Bu planda değişen |
|---|---|---|
| 1 | Kilimde çoğunluk "hayır" | **Plan başlamaz.** Emrah'ın kararı beklenir. |
| 5 ya da 11 | Kilimde çoğunluk "2. gösterim" istedi ya da 1. sınıf çocuğu `K1`'i yardımsız bitiremedi | Görev 3 Step 5: taban gösterim verisine `"emphasis": true`; Görev 8'in "vurgu" bölümü. Satır 5'te ayrıca Emrah'a sorulur: kilim yönergesi B4'ten önce kaydedilsin mi (karar planı durdurmaz). |
| 6 | "Parçayı kur" çoğunlukta "hayır" | **Kur kipi hiç yapılmaz;** aşağıdaki "Satır 6" bölümü. |
| 7 | "Parçayı kur" çoğunlukta "2. gösterim" | Görev 3 Step 5: kur gösterimi verisine `"show": [0, 0]`; Görev 8'in "dolu kareyi kur" bölümü. |

### Satır 6 tetiklenirse plan böyle sadeleşir

Kilimin 5. ve 6. basamağı 4 seçenekli seç kipinde kalır; kural (iki nitelik) değişmez.

- **Görev 1:** `MatrixRug.BUILD_FROM_STEP = 7` yazılır. `check_build`, `validate_demo`'nun kur dalı ve "(K6)" işaretli testler yazılmaz; `test_step_rules` içindeki `S5` yerine aşağıdaki `S5_PICK` kullanılır.
- **Görev 2 bu planda yapılmaz.** Kim Nerede?'nin yer değiştirme gösterimi aynı düzeneği ister; 4. plan Görev 2 ve Görev 9'u **bu dosyadaki metinleriyle** kendi ilk işi olarak uygular (kip adı `"swap"`).
- **Görev 3:** `DEMO_BUILD` ve `demos` alanı yoktur, hiçbir bulmacada `demo` alanı yoktur. 5–6'nın çeldiricileri Görev 3'teki "Satır 6 çeldiricileri" kuralıyla üretilir; hesap tablosunun "satır 6" sütunu ve `S5_PICK` geçerlidir.
- **Görev 6 ve Görev 8'in kur bölümü yapılmaz;** Görev 7'de kur kipi satırları ve "(K6)" testleri atlanır (iki nitelikli seç kipi yardımı Görev 7'de zaten tanımlıdır).
- **Görev 9 yapılmaz;** PR 4 yalnız Görev 10'dur.
- PR 1 açıklamasına ve spec'e not: §5.1 "5. ve 6. basamakta çocuk parçayı kurar" cümlesi ve §4.5'in kilim maddesi "B1 bulgusuyla kaldırıldı" diye işaretlenir (spec değişikliği Emrah'ın onayıyla, aynı PR'da).

```gdscript
const S5_PICK: Dictionary = {"n": 3, "grid": {"shape": [[5, 5, 5], [0, 0, 0], [3, 3, 3]], "fill": [[1, 2, 0], [1, 2, 0], [1, 2, 0]], "count": 1, "turn": 0}, "hole": [2, 2], "rules": {"shape": "row", "fill": "col"}, "mode": "pick", "distractors": [{"shape": 5}, {"fill": 2}, {"shape": 5, "fill": 2}], "palette": 0}
```

---

## Global Constraints

2. planın "Global Constraints" bölümü aynen geçerlidir (yeni kayıt yok, görsel üretimi yok, `PILOT_READY = false`, ders ilerlemesine yazılmaz, atıf satırı yok, tek `godot` süreci, tam paket her PR'dan önce). Bu plana özgü olanlar:

- **Öğrenme çıktısı kodu yok.** Kilim örüntüye yakın olsa da `outcomes` yazılmaz, müfredat uyumu söylenmez.
- **Yeni `tts_only` satır: 2** (`vo.bulmaca.matrix_rug.ad`, `.yonerge`); toplam 7, tavan 12. Kur kipi ve ipuçları için satır **yoktur**; ikisi de görseldir.
- **Kilim 720 px, hücre 240 px, seçenek 210 px;** hücrede en çok 4 öğe; 1–2. basamakta 3, sonrasında 4 seçenek. Dolgular: düz, içi boş, kalın çizgili; noktalı dolgu yok. **Renk yalnız dolguyla birlikte değişir.**
- Ekranda yazı, sayı, sayaç yok. Sürükleme gerekmez; cevap **basışta** işlenir.
- Yeni efekt dosyası yok: `sfx.tap`, `sfx.toy_wood`, `sfx.correct`, `sfx.wrong` (çalıştırıcıdan), kapanışta `sfx.toy_bell`.
- Geçici çalışma klasörlerine (olay fırtınası notları, Python denemeleri) hiçbir dosyadan başvurulmaz; gereken her sayı bu plandadır.
- Sayılar bu planda yazdığı gibidir; değiştirmek gerekiyorsa dur ve sor.

## Review Focus

Beş arıza durumu; her birinin testi sahibi olan görevde yazılır.

1. **İki savunulabilir cevaplı, kilime bakmadan çözülen ya da üreticiden kaymış bulmaca.** Test: `test_wrong_answer_cell_is_ambiguous`, `test_lookalike_answer_rejected`, `test_dependent_pair_rejected` (Görev 1); `test_generator_matches_reference`, `test_file_matches_generator`, `test_variants_stay_valid_and_distinct` (Görev 3).
2. **Kur kipinde seçim cezalandırılır ya da kilit bozulur.** Seçim değiştirmek yanlış sayılır, tek nitelikle dikilir, kilitli nitelik yeniden açılır, aynı karede iki cevap işlenir. Test: `test_selection_changes_are_not_wrong`, `test_sew_needs_both`, `test_half_right_locks_and_clears`, `test_locked_attr_ignores_taps` (Görev 6); `test_double_press_same_frame_counts_once`, `test_no_input_while_piece_flies` (Görev 5).
3. **Gösterim sayılır, kaçar ya da yinelenir.** Basamak ziyaretin ortasında 5'e çıkar: kur gösterimi oynamaz, mandala sayılır, süreyle zorlanınca "görüldü" olur ya da her ziyarette yeniden gelir. Test: `test_build_demo_inserted_when_step_reaches_five`, `test_forced_build_demo_not_marked`, `test_home_during_build_demo_keeps_unseen`, `test_build_demo_not_repeated_once_seen` (Görev 9).
4. **Dosya biçimi genişlerken Kayık Yolu bozulur.** Test: `test_slide_boat_file_still_valid_without_demos`, `test_puzzle_demo_field_must_name_a_demo` (Görev 2); 2. planın `test_puzzle_content.gd` dosyası yalnız aşağıda adı geçen iki satırda değişir ve geçer (Görev 3).
5. **Ses kapalı ve hareket azaltılmışken geri bildirim kaybolur; yardım düzeyi geri gider.** Test: `test_reduce_motion_wrong_shows_hatch` (Görev 5), `test_half_right_has_visual_twin` (Görev 6), `test_show_hint_one_keeps_highest_level` (Görev 7), `test_button_level_two_then_second_wrong_keeps_level_two` (Görev 10).

---

## Dosya yapısı

| Dosya | Sorumluluk | PR |
|---|---|---|
| `scripts/core/matrix_rug.gd` | Kural sınıflama, dayatılan değerler, seçenekler, kur denetimi, ipucu geometrisi, doğrulama, türev | 1 |
| `scripts/core/puzzle_validator.gd`, `autoload/content_db.gd`, `autoload/progress.gd` (değişir) | `demos` alanı, bulmacada `demo` alanı | 1 |
| `scripts/core/puzzle_config.gd` (değişir) | `GAMES`, `VARIANTS` | 2 |
| `tools/puzzles/matrix_rug_gen.gd`, `make_matrix_rug.gd`, `render_matrix_rug.gd` | Üretici, dosya yazıcı, denetim sayfası | 2 |
| `content/puzzles/matrix_rug.json` | 36 kilim + iki gösterim | 2 |
| `content/voice_lines.tr.json`, `content/strings.tr.json` (değişir) | 2 satır; `err.puzzle.demo_mode` | 1, 2 |
| `scenes/games/matrix_rug/rug_art.gd` | Desen, dolgu, dikiş çizimi | 2 |
| `docs/reviews/bulmaca-koyu-kilim-bulmacalari.png` | 38 kilim çözümleriyle, tek sayfa | 2 |
| `scenes/games/matrix_rug/matrix_rug.gd`, `.tscn` | Oyun sahnesi | 3 |
| `scenes/games/puzzle_game.gd` (değişir) | `help_shown` | 3 |
| `scripts/core/template_registry.gd` (değişir) | `matrix_rug` kaydı | 3 |
| `scenes/ui/puzzle_runner.gd` (değişir) | Kipe göre gösterim; mandal parçası | 4 |
| `scenes/components/peg_line.gd`, `scenes/ui/puzzle_outro.gd`, `scenes/ui/puzzle_cove.gd` (değişir) | Kilim parçası, kilim kapanışı, yuva | 4 |
| `tools/ui_screenshots.gd`, `docs/qa-checklist.md` (değişir) | Çekimler, elle kontrol | 3, 4 |

Testler: `tests/unit/test_matrix_rug.gd`, `test_puzzle_demos.gd`, `test_matrix_rug_gen.gd`, `test_matrix_rug_content.gd`, `test_rug_art.gd`; `tests/integration/test_play_matrix_rug.gd`, `test_puzzle_runner_rug.gd`. Değişen: `tests/unit/test_puzzle_content.gd`, `tests/integration/test_puzzle_cove.gd`, `test_puzzle_runner.gd` (adı geçen satırlar).

## Görsel anahtarları (yer tutucu; parti 110 4. planda)

| Anahtar | Ne | Yer tutucu |
|---|---|---|
| `item.bulmaca.koy_kilim` | Koyda Eksik Kilim yuvasının figürü (tezgâhta bir karesi eksik kilim) | Kodla: 2×2 küçük kilim, sağ alt karesi kesik çizgili boş (Görev 10) |
| `item.bulmaca.dokuma` | Kilim hücrelerinin dokuma dokusu | `ClayStyle.IVORY` düz hücre |

Mevcut olup kullanılanlar: `ui.check`, `item.hayvan.kedi`. Desenler, dolgular, dikişler, palet düğmeleri ve mandal parçası her zaman kodla çizilir (spec §8.6); anahtarları yoktur. `tools/missing_assets.gd` bu 2 anahtarı parti 110'a kadar eksik gösterir; PR 3 ve 4 açıklamalarına yazılır.

---

## Ortak tanımlar

### Bulmaca verisi (`params`)

```json
{"n": 3,
 "grid": {"shape": 0, "fill": [[0, 2, 1], [1, 0, 2], [2, 1, 0]], "count": 1, "turn": 0},
 "hole": [1, 2],
 "rules": {"fill": "latin"},
 "mode": "pick",
 "distractors": [{"fill": 0}, {"fill": 1}, {"fill": 1, "shape": 3}],
 "palette": 1}
```

- `grid` **çözülmüş** kilimdir. Nitelik tek sayıysa sabittir, `n×n` diziyse değişir. Doğru cevap ayrıca yazılmaz: `hole` hücresidir.
- **Hücre adresi JSON'da `[satır, sütun]`'dur;** GDScript'te `Vector2i(x = sütun, y = satır)`.
- `rules` yalnız değişen nitelikleri taşır: `"row"` (satır boyunca aynı), `"col"`, `"latin"` (her satır ve sütunda üçü birer kez).
- `distractors` doğru cevabın üstüne yazılan farklardır. `mode: "build"` iken yoktur; palet `grid`'deki 3 şekil ve 3 dolgudur.
- `palette` (0–2) dolgu-renk takımıdır; yoksa 0.
- Yalnız gösterim verisinde: `order` (seç: seçenek sırası, 0 = doğru cevap), `shape_order`, `fill_order` (kur: palet sırası), `show`, `emphasis` (KAPI-1'e bağlı). Bunlar yoksa sıra `ctx.rng` ile karılır.

| Nitelik | Değerler | Not |
|---|---|---|
| `shape` | 0 daire, 1 kare, 2 üçgen, 3 yıldız, 4 kalp, 5 baklava; 6 damla, 7 yaprak | 6 ve 7 yalnız `turn` değişen bulmacada kullanılır, başka yerde kullanılmaz |
| `fill` | 0 düz, 1 içi boş, 2 kalın çizgili | Renk `PALETTES[palette][fill]` |
| `count` | 1–4 | Değişmiyorsa 1 |
| `turn` | 0–3 çeyrek dönüş (saat yönünde) | Değişmiyorsa 0; değişiyorsa `shape` sabit ve 6 ya da 7 |

### Ekran yerleşimi (oyun alanı 1920×1080)

| Öğe | Dikdörtgen |
|---|---|
| Kilim, 3×3 | `Rect2(360, 240, 720, 720)`; hücre 240 |
| Kilim, 2×2 | `Rect2(480, 360, 480, 480)` (aynı kutuda ortalı) |
| Kilim çerçevesi (saçak ve kenar) | kilimin `grow(24)`'ü: 3×3'te `Rect2(336, 216, 768, 768)` |
| Seçenekler, 3 tane | 210×210; `x = 1375`; `y = 245, 495, 745` |
| Seçenekler, 4 tane | 210×210; `x = 1250, 1500`; `y = 370, 620` (satır satır) |
| Önizleme (kur) | `Rect2(1375, 245, 210, 210)` |
| Şekil düğmeleri (kur) | 160×160; `y = 520`; `x = 1210, 1400, 1590` |
| Dolgu düğmeleri (kur) | 160×128; `y = 730`; `x = 1210, 1400, 1590` |

Kaçınılanlar (çalıştırıcının öğeleri, 16:9'da): Bilge `x 16–266, y 724–1068`; ipucu düğmesi `x 77–205, y 585–713`; üst çubuk `y ≤ 160`; altyazı bandı `y ≤ 200`. Kilim çerçevesi `x = 336`'da başlar. 20:9 ve 4:3'teki denetim Görev 10'un testindedir.

---

## Görev 1: `MatrixRug` çekirdeği (PR 1)

**Dal:** `feat/bulmaca-koyu-kilim-cekirdek`

**Files:**
- Create: `scripts/core/matrix_rug.gd`
- Test: `tests/unit/test_matrix_rug.gd`

**Interfaces (Produces):**

```gdscript
class_name MatrixRug
const ATTRS: PackedStringArray = ["shape", "fill", "count", "turn"]
const DOMAIN: Dictionary = {"shape": [0, 1, 2, 3, 4, 5, 6, 7], "fill": [0, 1, 2], "count": [1, 2, 3, 4], "turn": [0, 1, 2, 3]}
const PLAIN_SHAPES: int = 6                       # 0..5; 6 ve 7 yönlü desen
const STEP_MOD: Dictionary = {"count": 0, "turn": 4}   # sıralı nitelikler; 0 = mod yok
const RULES: PackedStringArray = ["all_same", "row_const", "col_const", "row_latin", "col_latin", "mirror_lr", "mirror_ud", "equal_counts"]
const BUILD_FROM_STEP: int = 5                    # KAPI-1 satır 6: 7
static func matrix(params: Dictionary, attr: String) -> Array                 # n×n; sabit nitelik doldurulur
static func hole(params: Dictionary) -> Vector2i                              # x sütun, y satır
static func cell(params: Dictionary, at: Vector2i) -> Dictionary              # {"shape","fill","count","turn"}
static func answer(params: Dictionary) -> Dictionary
static func options(params: Dictionary) -> Array[Dictionary]                  # [0] doğru cevap, sonra distractors sırasıyla
static func varying(params: Dictionary) -> PackedStringArray                  # rules anahtarları, ATTRS sırasıyla
static func classify(m: Array) -> String                                      # "const" | "row" | "col" | "latin" | "none"
static func rule_holds(name: String, m: Array, mod: int) -> bool
static func forced(params: Dictionary, attr: String) -> Array[int]            # sıralı, tekrarsız
static func similarity(opts: Array[Dictionary]) -> Array[int]
static func check_build(params: Dictionary, shape: int, fill: int) -> Dictionary   # {"shape": bool, "fill": bool}  (K6)
static func hint_lines(params: Dictionary, attr: String) -> PackedStringArray # "row:1", "col:2"
static func ghost_moves(params: Dictionary, attr: String) -> Array[Dictionary]     # {"from": Vector2i, "to": Vector2i, "stay": bool}
static func validate_structure(params: Dictionary) -> Array[String]
static func validate(params: Dictionary, step: int) -> Array[String]
static func validate_demo(params: Dictionary) -> Array[String]
static func variant(params: Dictionary, v: int) -> Dictionary
static func canonical(params: Dictionary) -> String
```

**Kurallar (gövdeyi belirleyenler):**

- **`rule_holds`** (`m` satır dizisi, `n = m.size()`): `all_same` bütün değerler aynı; `row_const` her satır tek değer; `col_const` her sütun tek değer; `row_latin` her satırda `n` farklı değer ve küme ilk satırınkiyle aynı; `col_latin` aynısı sütunlar için; `mirror_lr` her satır tersine eşit; `mirror_ud` satır dizisi tersine eşit; `equal_counts` her değer eşit sayıda geçer; `row_step` / `col_step` bütün komşu farklar (mod verilmişse `posmod`) tek bir sıfırdan farklı değer.
- **`classify`:** sırayla `all_same` → `"const"`; `row_const` ve satırlar ikişer ikişer farklı → `"row"`; `col_const` ve sütunlar farklı → `"col"`; `n == 3`, `row_latin` ve `col_latin` → `"latin"`; yoksa `"none"`.
- **`forced(params, attr)`:** `RULES` (nitelik `STEP_MOD`'daysa ardına `row_step`, `col_step`) içindeki her kural için, delik `DOMAIN[attr]`'in her değeriyle sırayla doldurulur; kural **tam bir** değerle tutuyorsa o değer sonuca girer. Deliği serbest bırakan kural hiçbir şey dayatmaz. Çapraz ayna bilerek yoktur (2×2'de her bulmacaya ikinci cevap üretir).
- **`similarity`:** her seçenek için, öbür seçeneklerle dört nitelikte eşit olan değerlerin toplam sayısı.
- **`check_build`:** seçilen şekil ve dolgunun cevabınkiyle ayrı ayrı eşitliği.
- **`hint_lines(params, attr)`:** kural `row` → `["row:<delik satırı>"]`; `col` → `["col:<delik sütunu>"]`; `latin` → ikisi, önce satır.
- **`ghost_moves(params, attr)`** (ipucu 2'nin ve taban gösterimin geometrisi): başvuru sırası `r0 = delik satırı - 1`, delik ilk satırdaysa `1` (sütun kuralında sütun için aynısı).
  - `row`: `[{from (0, r0), to (n - 1, r0), stay false}, {from (deliğin satırındaki ilk dolu sütun, delik satırı), to delik, stay true}]`.
  - `col`: aynısı, satır ve sütun yer değiştirerek.
  - `latin`: `r0` satırının her hücresi (sütun sırasıyla), deliğin satırında **aynı değeri taşıyan** hücreye gider; eşi olmayan deliğe gider ve `stay` doğrudur. Dönen dizide `stay` olan en sondadır.
- **`validate_structure` kodları:** `bad_n` (2 ya da 3 değil; tek başına döner), `bad_grid` (dört anahtar yok, dizi `n×n` değil, değer alan dışı), `bad_hole`, `bad_mode`, `bad_rules` (boş, anahtar nitelik değil, değer `row`/`col`/`latin` değil), `bad_distractors` (dizi değil, öğe boş ya da alan dışı; kur kipinde öğe var), `bad_palette`, `bad_order` (`order` seçenek dizinlerinin, `shape_order` / `fill_order` kilimdeki değerlerin sıralaması değil).
- **`validate(params, step)`** yapı hatası varsa onu döner; yoksa:
  - `step_shape`: basamak tablosuna ya da kipe uymuyor. Tablo: 1 → `n = 2`, tek nitelik `row`; 2 → `n = 2`, tek nitelik `col`; 3 → `n = 3`, tek nitelik `row` ya da `col`; 4 → `n = 3`, tek nitelik `latin`; 5 → `n = 3`, tam olarak `shape` ve `fill`, biri `row` öbürü `col`; 6 → `n = 3`, `shape` ve `fill` ikisi de `latin`. Kip: `step >= BUILD_FROM_STEP` ise `build`, değilse `pick`.
  - `rules_mismatch`: bir niteliğin `classify` sonucu `rules`'taki değerle (yoksa `"const"`) aynı değil.
  - `count_turn`: `count` ve `turn` birlikte değişiyor; `turn` değişirken `shape` değişiyor ya da 6–7 dışında; `turn` değişmezken kilimde 6–7 var ya da `turn != 0`.
  - `ambiguous`: bir nitelik için `forced` sonucu `[cevabın değeri]` değil.
  - `dependent`: basamak 5–6'da dokuz hücrenin (şekil, dolgu) çiftleri farklı değil.
  - Seç kipinde: `option_count` (seçenek sayısı `n == 2` için 3, değilse 4 değil), `option_dup`, `lookalike` (doğru cevabın `similarity` değeri en büyük **ve** tek).
- **`validate_demo`:** yapı + `rules_mismatch`, `count_turn`, `ambiguous`. Seç kipi: `n == 2`, `hole == [1, 1]`, bütün değişen nitelikler `row` (yoksa `demo_shape`); seçenek denetimleri (3 seçenek). Kur kipi (K6): basamak 5 biçimi ve farklı çiftler (yoksa `demo_shape`); `show` varsa kilimin içinde ve delikten farklı (yoksa `demo_shape`).
- **`variant(params, v)`:** şekil değeri `s < 6` ise `(s + v) % 6`, değilse `6 + (s - 6 + v) % 2`; `grid.shape` ve çeldiricilerdeki `shape` değerlerine uygulanır. `palette = (palette + v) % 3`. Başka hiçbir şey değişmez. (Gösterim verisine türev uygulanmaz.)
- **`canonical`:** parçalar `|` ile birleşir: `n`; delik iki rakam (satır, sütun); kip; `ATTRS` sırasıyla her nitelik için `<kural ya da const>:<matrisin satır satır rakamları>`; son parça çeldiriciler (`shape=1,fill=2` biçiminde, `ATTRS` sırasıyla, dizgi sırasına dizilip `;` ile). `shape` ve `fill` değerleri **ilk görülme sırasına** göre 0'dan numaralanır (önce kilim, sonra çeldiriciler dosya sırasıyla); `count` ve `turn` olduğu gibi yazılır. `palette`, `order`, `show`, `emphasis` girmez.

- [ ] **Step 1: Testleri yaz**

```gdscript
extends GutTest

const S1: Dictionary = {"n": 2, "grid": {"shape": [[4, 4], [5, 5]], "fill": 1, "count": 1, "turn": 0}, "hole": [1, 1], "rules": {"shape": "row"}, "mode": "pick", "distractors": [{"shape": 4}, {"shape": 0}], "palette": 2}
const T1: Dictionary = {"n": 2, "grid": {"shape": 7, "fill": 1, "count": 1, "turn": [[3, 3], [0, 0]]}, "hole": [1, 0], "rules": {"turn": "row"}, "mode": "pick", "distractors": [{"turn": 3}, {"turn": 1}], "palette": 1}
const S3: Dictionary = {"n": 3, "grid": {"shape": 1, "fill": [[2, 0, 1], [2, 0, 1], [2, 0, 1]], "count": 1, "turn": 0}, "hole": [1, 2], "rules": {"fill": "col"}, "mode": "pick", "distractors": [{"fill": 2}, {"fill": 0}, {"fill": 0, "shape": 2}], "palette": 0}
const S4: Dictionary = {"n": 3, "grid": {"shape": 0, "fill": [[0, 2, 1], [1, 0, 2], [2, 1, 0]], "count": 1, "turn": 0}, "hole": [1, 2], "rules": {"fill": "latin"}, "mode": "pick", "distractors": [{"fill": 0}, {"fill": 1}, {"fill": 1, "shape": 3}], "palette": 1}
const S5: Dictionary = {"n": 3, "grid": {"shape": [[5, 5, 5], [0, 0, 0], [3, 3, 3]], "fill": [[1, 2, 0], [1, 2, 0], [1, 2, 0]], "count": 1, "turn": 0}, "hole": [2, 2], "rules": {"shape": "row", "fill": "col"}, "mode": "build", "palette": 0}
const S6: Dictionary = {"n": 3, "grid": {"shape": [[1, 3, 4], [4, 1, 3], [3, 4, 1]], "fill": [[0, 1, 2], [1, 2, 0], [2, 0, 1]], "count": 1, "turn": 0}, "hole": [1, 0], "rules": {"shape": "latin", "fill": "latin"}, "mode": "build", "palette": 2}
const DEMO_BASE: Dictionary = {"n": 2, "grid": {"shape": [[0, 0], [2, 2]], "fill": [[0, 0], [1, 1]], "count": 1, "turn": 0}, "hole": [1, 1], "rules": {"shape": "row", "fill": "row"}, "mode": "pick", "distractors": [{"shape": 0, "fill": 0}, {"shape": 1}], "palette": 0, "order": [1, 0, 2]}
const DEMO_BUILD: Dictionary = {"n": 3, "grid": {"shape": [[2, 2, 2], [0, 0, 0], [3, 3, 3]], "fill": [[0, 1, 2], [0, 1, 2], [0, 1, 2]], "count": 1, "turn": 0}, "hole": [1, 2], "rules": {"shape": "row", "fill": "col"}, "mode": "build", "palette": 0, "shape_order": [0, 3, 2], "fill_order": [1, 2, 0]}

func _with(base: Dictionary, path: Array, value: Variant) -> Dictionary:
	var d: Dictionary = base.duplicate(true)
	var at: Variant = d
	for i: int in path.size() - 1:
		at = at[path[i]]
	at[path[path.size() - 1]] = value
	return d

func test_hole_is_column_then_row() -> void:
	assert_eq(MatrixRug.hole(S4), Vector2i(2, 1))
	assert_eq(MatrixRug.answer(S4), {"shape": 0, "fill": 2, "count": 1, "turn": 0})
	assert_eq(MatrixRug.cell(S4, Vector2i(1, 0)), {"shape": 0, "fill": 2, "count": 1, "turn": 0})
	assert_eq(MatrixRug.varying(S5), PackedStringArray(["shape", "fill"]))

func test_options_put_answer_first() -> void:
	var o: Array[Dictionary] = MatrixRug.options(S4)
	assert_eq(o.size(), 4)
	assert_eq(o[0], MatrixRug.answer(S4))
	assert_eq(o[3], {"shape": 3, "fill": 1, "count": 1, "turn": 0})
	assert_eq(MatrixRug.options(S5).size(), 1)

func test_classify() -> void:
	assert_eq(MatrixRug.classify([[1, 1], [1, 1]]), "const")
	assert_eq(MatrixRug.classify([[4, 4], [5, 5]]), "row")
	assert_eq(MatrixRug.classify([[2, 0, 1], [2, 0, 1], [2, 0, 1]]), "col")
	assert_eq(MatrixRug.classify([[0, 1, 2], [1, 2, 0], [2, 0, 1]]), "latin")
	assert_eq(MatrixRug.classify([[0, 1, 2], [0, 1, 2], [1, 2, 0]]), "none")
	assert_eq(MatrixRug.classify([[4, 5], [5, 4]]), "none", "2×2 çapraz düzen kural sayılmaz")

func test_forced_values_are_exactly_the_answer() -> void:
	for p: Dictionary in [S1, T1, S3, S4, S5, S6, DEMO_BASE, DEMO_BUILD]:
		for a: String in MatrixRug.ATTRS:
			assert_eq(MatrixRug.forced(p, a), [int(MatrixRug.answer(p)[a])] as Array[int], a)

func test_similarity() -> void:
	assert_eq(MatrixRug.similarity(MatrixRug.options(S1)), [6, 6, 6] as Array[int])
	assert_eq(MatrixRug.similarity(MatrixRug.options(S4)), [8, 8, 9, 7] as Array[int])
	assert_eq(MatrixRug.similarity(MatrixRug.options(DEMO_BASE)), [5, 4, 5] as Array[int])

func test_step_rules() -> void:
	assert_eq(MatrixRug.validate(S1, 1), [] as Array[String])
	assert_eq(MatrixRug.validate(T1, 1), [] as Array[String])
	assert_eq(MatrixRug.validate(S3, 3), [] as Array[String])
	assert_eq(MatrixRug.validate(S4, 4), [] as Array[String])
	assert_eq(MatrixRug.validate(S5, 5), [] as Array[String])
	assert_eq(MatrixRug.validate(S6, 6), [] as Array[String])
	assert_eq(MatrixRug.validate(S1, 2), ["step_shape"] as Array[String])
	assert_eq(MatrixRug.validate(S5, 4), ["step_shape"] as Array[String])
	var as_pick: Dictionary = _with(_with(S5, ["mode"], "pick"), ["distractors"], [{"shape": 5}, {"fill": 2}, {"shape": 5, "fill": 2}])
	assert_eq(MatrixRug.validate(as_pick, 5), ["step_shape"] as Array[String], "5. basamak kur kipidir")   # K6'da beklenen []

func test_wrong_answer_cell_is_ambiguous() -> void:
	var p: Dictionary = _with(S1, ["grid", "shape"], [[0, 0], [1, 2]])
	assert_eq(MatrixRug.forced(p, "shape"), [1] as Array[int], "satır kuralı 1'i dayatır, dosya 2 diyor")
	assert_true(MatrixRug.validate(p, 1).has("ambiguous"))
	assert_true(MatrixRug.validate(p, 1).has("rules_mismatch"))

func test_lookalike_answer_rejected() -> void:
	var p: Dictionary = _with(S3, ["distractors"], [{"fill": 2}, {"fill": 0}, {"shape": 2}])
	assert_eq(MatrixRug.similarity(MatrixRug.options(p)), [9, 8, 8, 7] as Array[int])
	assert_eq(MatrixRug.validate(p, 3), ["lookalike"] as Array[String])

func test_option_count_and_duplicates() -> void:
	assert_eq(MatrixRug.validate(_with(S1, ["distractors"], [{"shape": 4}]), 1), ["option_count"] as Array[String])
	assert_eq(MatrixRug.validate(_with(S1, ["distractors"], [{"shape": 4}, {"shape": 4}]), 1), ["option_dup"] as Array[String])

func test_dependent_pair_rejected() -> void:
	var p: Dictionary = _with(S6, ["grid", "fill"], [[2, 1, 0], [1, 0, 2], [0, 2, 1]])
	assert_eq(MatrixRug.validate(p, 6), ["dependent"] as Array[String], "iki nitelik aynı kareyi izliyor")

func test_turn_needs_directional_shape() -> void:
	assert_eq(MatrixRug.validate(_with(T1, ["grid", "shape"], 2), 1), ["count_turn"] as Array[String])
	var drop: Dictionary = _with(_with(S1, ["grid", "shape"], [[6, 6], [7, 7]]), ["distractors"], [{"shape": 6}, {"shape": 0}])
	assert_eq(MatrixRug.validate(drop, 1), ["count_turn"] as Array[String])

func test_structure_errors() -> void:
	assert_eq(MatrixRug.validate_structure({"n": 4}), ["bad_n"] as Array[String])
	var bad: Dictionary = {"n": 2, "grid": {"shape": 9, "fill": 0, "count": 1, "turn": 0}, "hole": [0, 2], "rules": {}, "mode": "x"}
	assert_eq(MatrixRug.validate_structure(bad), ["bad_grid", "bad_hole", "bad_mode", "bad_rules"] as Array[String])
	assert_eq(MatrixRug.validate_structure(_with(S5, ["distractors"], [{"shape": 4}])), ["bad_distractors"] as Array[String])
	assert_eq(MatrixRug.validate_structure(_with(DEMO_BASE, ["order"], [0, 0, 2])), ["bad_order"] as Array[String])
	assert_eq(MatrixRug.validate_structure(S4), [] as Array[String])

func test_validate_demo() -> void:
	assert_eq(MatrixRug.validate_demo(DEMO_BASE), [] as Array[String])
	assert_true(MatrixRug.validate_demo(_with(DEMO_BASE, ["hole"], [0, 0])).has("demo_shape"))
	assert_true(MatrixRug.validate_demo(_with(S1, ["rules"], {"shape": "col"})).size() >= 1)
	assert_eq(MatrixRug.validate_demo(DEMO_BUILD), [] as Array[String])                                   # K6
	assert_eq(MatrixRug.validate_demo(_with(DEMO_BUILD, ["show"], [0, 0])), [] as Array[String])           # K6
	assert_eq(MatrixRug.validate_demo(_with(DEMO_BUILD, ["show"], [1, 2])), ["demo_shape"] as Array[String])   # K6
	assert_eq(MatrixRug.validate_demo(S6), ["demo_shape"] as Array[String])                                # K6

func test_check_build() -> void:                                                                         # K6
	assert_eq(MatrixRug.check_build(S5, 3, 0), {"shape": true, "fill": true})
	assert_eq(MatrixRug.check_build(S5, 3, 1), {"shape": true, "fill": false})
	assert_eq(MatrixRug.check_build(S5, 5, 2), {"shape": false, "fill": false})

func test_hint_lines() -> void:
	assert_eq(MatrixRug.hint_lines(S1, "shape"), PackedStringArray(["row:1"]))
	assert_eq(MatrixRug.hint_lines(S3, "fill"), PackedStringArray(["col:2"]))
	assert_eq(MatrixRug.hint_lines(S4, "fill"), PackedStringArray(["row:1", "col:2"]))
	assert_eq(MatrixRug.hint_lines(S5, "fill"), PackedStringArray(["col:2"]))

func test_ghost_moves() -> void:
	assert_eq(MatrixRug.ghost_moves(S1, "shape"), [
		{"from": Vector2i(0, 0), "to": Vector2i(1, 0), "stay": false},
		{"from": Vector2i(0, 1), "to": Vector2i(1, 1), "stay": true}] as Array[Dictionary])
	assert_eq(MatrixRug.ghost_moves(S5, "fill"), [
		{"from": Vector2i(1, 0), "to": Vector2i(1, 2), "stay": false},
		{"from": Vector2i(2, 0), "to": Vector2i(2, 2), "stay": true}] as Array[Dictionary])
	assert_eq(MatrixRug.ghost_moves(S4, "fill"), [
		{"from": Vector2i(0, 0), "to": Vector2i(1, 1), "stay": false},
		{"from": Vector2i(2, 0), "to": Vector2i(0, 1), "stay": false},
		{"from": Vector2i(1, 0), "to": Vector2i(2, 1), "stay": true}] as Array[Dictionary])

func test_variant_shifts_shapes_and_palette_only() -> void:
	var v: Dictionary = MatrixRug.variant(S1, 1)
	assert_eq(v["grid"]["shape"], [[5, 5], [0, 0]])
	assert_eq(v["distractors"], [{"shape": 5}, {"shape": 1}])
	assert_eq(int(v["palette"]), 0)
	assert_eq(v["hole"], [1, 1])
	assert_eq(int(MatrixRug.variant(T1, 1)["grid"]["shape"]), 6, "damla ile yaprak kendi aralarında döner")
	assert_eq(int(MatrixRug.variant(T1, 3)["palette"]), 1)
	assert_eq(S1["grid"]["shape"], [[4, 4], [5, 5]], "girdi değişmez")

func test_canonical_ignores_naming() -> void:
	assert_eq(MatrixRug.canonical(S1), "2|11|pick|row:0011|const:0000|const:1111|const:0000|shape=0;shape=2")
	assert_eq(MatrixRug.canonical(S4), "3|12|pick|const:000000000|latin:012201120|const:111111111|const:000000000|fill=0;fill=2;shape=1,fill=2")
	assert_eq(MatrixRug.canonical(DEMO_BUILD), "3|12|build|row:000111222|col:012012012|const:111111111|const:000000000|")
	for v: int in 6:
		assert_eq(MatrixRug.canonical(MatrixRug.variant(S4, v)), MatrixRug.canonical(S4))
```

- [ ] **Step 2: Çalıştır** (`-gselect=test_matrix_rug`) → FAIL (sınıf yok).
- [ ] **Step 3: Uygula.** **KAPI-1 satır 6'ya bağlı:** tetiklendiyse "Satır 6" bölümündeki gibi.
- [ ] **Step 4: Çalıştır** → PASS.
- [ ] **Step 5: Commit** — `feat(bulmaca): MatrixRug kural sınıflama, tek cevap denetimi ve türev`

---

## Görev 2: Dosyada ikinci gösterim kipi (PR 1) — KAPI-1 satır 6'da 4. plana geçer

**Files:**
- Modify: `scripts/core/puzzle_validator.gd` (`validate_file`), `autoload/content_db.gd` (`puzzle_demo`), `autoload/progress.gd` (`next_puzzle`), `content/strings.tr.json`
- Test: `tests/unit/test_puzzle_demos.gd`

**Karar: 2. planın `demo` nesnesi taban gösterim olarak kalır; öbür kipler yanına gelir.** Kayık dosyası ve doğrulaması değişmez.

```json
{
  "game": "matrix_rug",
  "demo":  {"voice": "…", "params": {}},
  "demos": {"build": {"voice": "…", "params": {}}},
  "puzzles": [
    {"id": "bulmaca.matrix_rug.s5.p01", "step": 5, "voice": "…", "demo": "build", "params": {}}
  ]
}
```

- `demos` isteğe bağlıdır; anahtarı kip adıdır (`"base"` olamaz; taban `demo`'dadır).
- Bulmacadaki `demo` isteğe bağlıdır: bu bulmacadan önce **görülmüş olması gereken** gösterim kipi. Yoksa `"base"`.
- Oyuna özgü gösterim ekleri (`show`, `emphasis`, sıralar) `params`'ın içindedir; çekirdeğin `validate_demo`'su denetler. (2. planın `trial` ve `pre_start` denetimi Kayık'a özgü kalır.)

**Interfaces (Produces):**

```gdscript
# ContentDB
func puzzle_demo(game: String, mode: String = "base") -> Dictionary   # "base" -> demo; öbürü -> demos[mode]; yoksa {}
# Progress.next_puzzle sonucuna eklenen anahtar
"demo": String                                                        # bulmacanın demo alanı, yoksa "base"
```

**Kurallar (`PuzzleValidator.validate_file` ekleri):**
- `demos` varsa sözlük olmalı, `"base"` anahtarı taşımamalı, her değeri `voice` ve `params` taşımalı; her biri `demo` ile aynı denetimden geçer (ses anahtarı → `err.puzzle.missing_voice`; `validate_structure`, derinse `validate_demo` kodları → `err.puzzle.demo`). Biçim bozuksa tek `err.puzzle.demo`.
- Bulmacada `demo` varsa metin olmalı ve `demos`'un bir anahtarı olmalı; değilse `err.puzzle.demo_mode`.
- Derin denetimde ikiz araması `demos`'taki tahtaları da kapsar (bulmaca ↔ her gösterim).

**Yeni metin:** `err.puzzle.demo_mode` = `{id}: gösterim kipi tanımlı değil: {mode}`.

- [ ] **Step 1: Testleri yaz** (Kayık dosyasıyla; kilim içeriği henüz yok)

```gdscript
extends GutTest

const PATH: String = "res://content/puzzles/slide_boat.json"
const V: String = "vo.bulmaca.slide_boat.yonerge"
const G: Dictionary = {"size": 4, "rocks": [[0, 0]], "start": [0, 3], "harbor": {"side": "right", "row": 1}}
const UNSOLVABLE: Dictionary = {"size": 4, "rocks": [[1, 1], [1, 2]], "start": [3, 3], "harbor": {"side": "left", "row": 1}}

func _data() -> Dictionary:
	return (JSON.parse_string(FileAccess.get_file_as_string(PATH)) as Dictionary).duplicate(true)

func _errs(d: Dictionary, deep: bool = true) -> Array[String]:
	return PuzzleValidator.validate_file(d, func(_k: String) -> bool: return true, deep)

func test_slide_boat_file_still_valid_without_demos() -> void:
	assert_false(_data().has("demos"))
	assert_eq(_errs(_data()), [] as Array[String])

func test_extra_demo_is_validated_like_base() -> void:
	var d: Dictionary = _data()
	d["demos"] = {"ikinci": {"voice": V, "params": G}}
	assert_eq(_errs(d), [] as Array[String])
	d["demos"]["ikinci"]["params"] = UNSOLVABLE
	assert_eq(_errs(d, true).size(), 1)
	assert_eq(_errs(d, false), [] as Array[String], "yapı denetimi çözücüyü çalıştırmaz")
	d["demos"] = {"base": {"voice": V, "params": G}}
	assert_eq(_errs(d).size(), 1, "taban gösterim demo alanındadır")
	d["demos"] = []
	assert_eq(_errs(d).size(), 1)

func test_puzzle_demo_field_must_name_a_demo() -> void:
	var d: Dictionary = _data()
	d["puzzles"][0]["demo"] = "ikinci"
	assert_eq(_errs(d, false).size(), 1)
	d["demos"] = {"ikinci": {"voice": V, "params": G}}
	assert_eq(_errs(d, false), [] as Array[String])
	d["puzzles"][0]["demo"] = 3
	assert_eq(_errs(d, false).size(), 1)

func test_content_db_returns_demo_by_mode() -> void:
	var dir: String = "user://puzzle_demos_test"
	DirAccess.make_dir_recursive_absolute(dir)
	var d: Dictionary = _data()
	d["demos"] = {"ikinci": {"voice": V, "params": G}}
	var f: FileAccess = FileAccess.open(dir.path_join("slide_boat.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	var db: Node = load("res://autoload/content_db.gd").new()
	autofree(db)
	db.has_voice = func(_k: String) -> bool: return true
	db.debug_build = true
	db.load_puzzles(dir)
	assert_eq(db.puzzle_demo("slide_boat")["params"]["start"], [0, 3])
	assert_eq(db.puzzle_demo("slide_boat", "ikinci")["voice"], V)
	assert_eq(db.puzzle_demo("slide_boat", "yok"), {})
	DirAccess.remove_absolute(dir.path_join("slide_boat.json"))
```

`tests/unit/test_progress_puzzles.gd`'ye (2. plan Görev 5; aynı `FakeContent`) bir test eklenir:

```gdscript
func test_next_puzzle_carries_demo_mode() -> void:
	assert_eq(_p.next_puzzle(_pid1, "slide_boat")["demo"], "base")
```

- [ ] **Step 2: Çalıştır** (`-gselect=test_puzzle_demos`, `-gselect=test_progress_puzzles`) → FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → PASS; `test_puzzle_content` **değişmeden** PASS.
- [ ] **Step 5: Tam paket, commit, PR** — `feat(bulmaca): içerik dosyasında kipe göre gösterim (demos)`. PR 1 açıklamasına: Kayık dosyası değişmedi; KAPI-1'den hangi satırların uygulandığı.

---

## Görev 3: Üretici, 36 kilim, iki gösterim, 2 satır (PR 2)

**Dal:** `content/bulmaca-koyu-kilim`

**Files:**
- Create: `tools/puzzles/matrix_rug_gen.gd`, `tools/puzzles/make_matrix_rug.gd`, `content/puzzles/matrix_rug.json`
- Modify: `scripts/core/puzzle_config.gd` (`GAMES = ["slide_boat", "matrix_rug"]`, `VARIANTS["matrix_rug"] = 6`), `scripts/core/puzzle_validator.gd` (`CORES["matrix_rug"]`), `content/voice_lines.tr.json`, `tests/unit/test_puzzle_content.gd`, `tests/integration/test_puzzle_cove.gd`
- Test: `tests/unit/test_matrix_rug_gen.gd`, `tests/unit/test_matrix_rug_content.gd`

**Yeni satırlar** (`"speaker": "ANLATICI", "tts_only": true`):

| Anahtar | Metin |
|---|---|
| `vo.bulmaca.matrix_rug.ad` | `Eksik Kilim` |
| `vo.bulmaca.matrix_rug.yonerge` | `Kilimin bir parçası eksik. Uyan parçayı bul.` |

**Interfaces (Produces):**

```gdscript
# tools/puzzles/matrix_rug_gen.gd  (sahnesiz, statik; preload ile)
const SEED: int = 20261231
const VOICE: String = "vo.bulmaca.matrix_rug.yonerge"
const ATTR_SEQ: PackedStringArray = ["shape", "fill", "count", "shape", "turn", "fill"]   # p01..p06, basamak 1–4
const HOLE_DIST: Dictionary = {2: [0, 0, 1, 1, 1, 2], 3: [0, 1, 1, 2, 2, 3]}             # p01..p06
const LATIN: Array = [[[0, 1, 2], [1, 2, 0], [2, 0, 1]], [[0, 1, 2], [2, 0, 1], [1, 2, 0]]]
const DEMO_BASE: Dictionary      # Görev 1 testindeki DEMO_BASE
const DEMO_BUILD: Dictionary     # Görev 1 testindeki DEMO_BUILD  (K6'da yok)
static func lcg_next(state: Array[int], n: int) -> int          # 2. plan Görev 6'daki gövde, aynen
static func classes(step: int) -> Array[Dictionary]             # {"n", "attrs", "cfg", "hole"}
static func dress(cls: Dictionary, step: int, state: Array[int]) -> Dictionary     # params
static func pool(step: int, state: Array[int]) -> Array[Dictionary]                # {"params", "attr", "cfg"}
static func pick(items: Array[Dictionary], step: int, state: Array[int]) -> Array[Dictionary]   # 6 öğe, p01..p06
static func build() -> Dictionary                               # dosyanın tamamı
```

### Üreticinin kuralı (aynen uygulanır)

Uzay küçüktür; rastgele örnekleme yerine **bütün yapısal sınıflar** sayılır, tohum yalnız giydirmeyi ve seçimi belirler. Her basamak için `state = [(SEED + step) & 0x7fffffff]`; `pool` ve `pick` aynı `state`'i art arda kullanır.

**`classes(step)`** (sıra sabittir): `n = 2` (basamak 1–2) ya da `3`; delikler satır satır (`[0,0]`, `[0,1]`, …).
- Basamak 1–4: dışta nitelik (`ATTRS` sırası), içinde kural seçeneği (`cfg`), en içte delik. Kural seçenekleri: 1 → `["row"]`; 2 → `["col"]`; 3 → `["row", "col"]`; 4 → `["lat0", "lat1"]`. `attrs = {nitelik: kural}`.
- Basamak 5: `cfg 0 = {"shape": "row", "fill": "col"}`, `cfg 1 = {"shape": "col", "fill": "row"}`; basamak 6: `cfg 0 = {"shape": "lat0", "fill": "lat1"}`, `cfg 1 = {"shape": "lat1", "fill": "lat0"}`; içte delik.

**`dress(cls, step, state)`** çekilişleri **bu sırayla** yapar:
1. `palette = lcg_next(state, 3)`.
2. `ATTRS` sırasıyla her nitelik:
   - Değişiyorsa değer dizisi `vals`: `shape` → `[0..5]`'ten, `fill` → `[0, 1, 2]`'den `n` farklı değer, kısmi karıştırmayla (`a = 0 .. n-1`: `j = a + lcg_next(state, uzunluk - a)`, `a` ile `j` yer değiştirir; ilk `n` öğe). `count` → `s0 = lcg_next(state, 5 - n)`, `rev = lcg_next(state, 2)`, `vals = [1 + s0 + i]`; `turn` → `s0 = lcg_next(state, 4)`, `rev = lcg_next(state, 2)`, `vals = [(s0 + i) % 4]`; `rev == 1` ise dizi ters çevrilir. Matris: `row` → `m[r][c] = vals[r]`; `col` → `vals[c]`; `lat0` / `lat1` → `vals[LATIN[k][r][c]]`.
   - Değişmiyorsa: `shape` → `turn` değişiyorsa `6 + lcg_next(state, 2)`, değilse `lcg_next(state, 6)`; `fill` → `lcg_next(state, 3)`; `count` → 1; `turn` → 0 (son ikisi çekilişsiz).
3. Kip: `step >= MatrixRug.BUILD_FROM_STEP` ise `build`, çeldirici yok. Değilse `pick` ve çeldiriciler:
   - Önce cevabın değeri dışındaki `vals` öğeleri, `vals` sırasıyla, her biri `{nitelik: değer}`.
   - Sonra bir tane daha: niteliğin alanında (`shape` için 0–5) `vals`'ta olmayan değerler küçükten büyüğe `unused`; boş değilse `{nitelik: unused[lcg_next(state, unused.size())]}`. Boşsa (yalnız 3×3'te `fill`): `o = öbür iki değerden [lcg_next(state, 2)]`, `{"fill": o, "shape": (sabit şekil + 1 + lcg_next(state, 5)) % 6}`. **Doğru cevabın niteliği bozularak çeldirici yapılmaz.**
4. Anahtar sırası: `n`, `grid`, `hole`, `rules`, `mode`, (`distractors`), `palette`.

**Satır 6 çeldiricileri** (yalnız KAPI-1 satır 6'da; basamak 5–6): kilimdeki üç şekil ve üç dolgu küçükten büyüğe dizilir; `s2` = cevabın şeklinden **sonraki** (döngüsel), `f2` = cevabın dolgusundan **önceki** (döngüsel); çeldiriciler `[{"shape": s2}, {"fill": f2}, {"shape": s2, "fill": f2}]`. Çekiliş yoktur. Dört seçeneğin benzerliği eşittir (8, 8, 8, 8).

**`pool(step, state)`:** görülen anahtarlar kümesi `canonical(DEMO_BASE)` (ve varsa `canonical(DEMO_BUILD)`) ile başlar. `classes(step)` sırasıyla her sınıf giydirilir (elenen sınıf da çekilişlerini yapmış olur); `MatrixRug.validate(params, step)` boş değilse ya da `canonical` görülmüşse atılır; değilse `{"params", "attr": attrs'ın ilk anahtarı, "cfg"}` olarak eklenir.

**`pick(items, step, state)`:** dizin listesi tam karıştırılır (`a = 0 .. boyut-2`: `j = a + lcg_next(state, boyut - a)`). Altı yuva `i = 0..5` **geri izlemeyle** doldurulur: karılmış sırada, henüz alınmamış ve şu koşulların hepsini sağlayan ilk öğe denenir; sonraki yuvalar dolmazsa bir sonrakine geçilir.
- Delik uzaklığı `(n-1-satır) + (n-1-sütun) == HOLE_DIST[n][i]` (ilk bulmaca hep sağ alt delikle, gösterimdeki gibi başlar; delik giderek sola ve yukarı kayar).
- Aynı delik `n == 2` için en çok 2, `n == 3` için en çok 1 kez.
- Basamak 1–4: `attr == ATTR_SEQ[i]`. Basamak 3–6: `cfg == i % 2`.

Altı yuva dolmazsa `build` `push_error` ile durur.

**`build()`:** `{"game", "demo": {"voice": VOICE, "params": DEMO_BASE}, "demos": {"build": {"voice": VOICE, "params": DEMO_BUILD}}, "puzzles": […]}`; bulmacalar basamak, sonra yuva sırasıyla; anahtar sırası `id`, `step`, `voice`, (`demo`), `params`. `mode == "build"` olan her bulmacaya `"demo": "build"` yazılır.

### Hesap: kural her basamakta 6 kilim veriyor

Aynı kural Python'da bire bir uygulanıp çalıştırıldı (`SEED = 20261231`). Sınıfların hepsi denetimden geçti; ayrıca adet ve yön için bütün değer sıralamaları (artan olmayanlar dâhil) tarandı, iki savunulabilir cevaplı sınıf çıkmadı.

| Basamak | Sınıf | Havuz | Seçilen (kural, delik `[satır, sütun]`) p01 → p06 |
|---|---|---|---|
| 1 | 16 | 16 | şekil `[1,1]` · dolgu `[1,1]` · adet `[0,1]` · şekil `[0,1]` · yön `[1,0]` · dolgu `[0,0]` (hepsi satır kuralı) |
| 2 | 16 | 16 | şekil `[1,1]` · dolgu `[1,1]` · adet `[0,1]` · şekil `[1,0]` · yön `[0,1]` · dolgu `[0,0]` (hepsi sütun kuralı) |
| 3 | 72 | 72 | şekil satır `[2,2]` · dolgu sütun `[1,2]` · adet satır `[2,1]` · şekil sütun `[0,2]` · yön satır `[2,0]` · dolgu sütun `[0,1]` |
| 4 | 72 | 72 | şekil `[2,2]` · dolgu `[1,2]` · adet `[2,1]` · şekil `[0,2]` · yön `[1,1]` · dolgu `[1,0]` (hepsi birer kez) |
| 5 | 18 | **17** | şekil satır + dolgu sütun `[2,2]` · tersi `[1,2]` · `[2,1]` · tersi `[1,1]` · `[0,2]` · tersi `[1,0]` |
| 6 | 18 | 18 | `[2,2]` · `[1,2]` · `[2,1]` · `[0,2]` · `[2,0]` · `[1,0]` (iki dik birer kez karesi) |

5. basamakta bir sınıf kur gösteriminin ikizi olduğu için düşer. **Satır 6'da** havuz 16, 16, 72, 72, 18, 18'dir; ilk 24 bulmaca aynıdır, 5. basamağın seçimi `[2,2]` · tersi `[2,1]` · `[1,2]` · tersi `[0,2]` · `[1,1]` · tersi `[1,0]` olur, `s5.p01` "Satır 6" bölümündeki `S5_PICK`'tir.

Seçilen 24 seç kipi bulmacasında kilime bakmadan tutturma oranı: "kilimde görünmeyen değeri ele" stratejisi basamak 1–2'de %50, 3–4'te %33; "öbürlerine en çok benzeyeni seç" stratejisi 1–2'de %33 (rastgeleyle aynı), 3–4'te %17. 2×2'deki %50 kuralın doğasıdır; basamak kuralı böyle oynayanı 1–2'de tutar (spec §6).

Sabit değerler: `s1.p01` = Görev 1'in `S1`'i, `s1.p05` = `T1`, `s3.p02` = `S3`, `s4.p02` = `S4`, `s5.p01` = `S5`, `s6.p06` = `S6`.

- [ ] **Step 1: Testleri yaz**

```gdscript
# tests/unit/test_matrix_rug_gen.gd
extends GutTest

const Gen: GDScript = preload("res://tools/puzzles/matrix_rug_gen.gd")

func _pool(step: int) -> Array[Dictionary]:
	var state: Array[int] = [(Gen.SEED + step) & 0x7fffffff]
	return Gen.pool(step, state)

func test_lcg_sequence_is_fixed() -> void:
	var state: Array[int] = [20261232]
	var got: Array[int] = []
	for i: int in 8:
		got.append(Gen.lcg_next(state, 10))
	assert_eq(got, [0, 3, 0, 4, 6, 6, 2, 4] as Array[int])

func test_class_counts() -> void:
	var sizes: Array[int] = []
	for step: int in range(1, 7):
		sizes.append(Gen.classes(step).size())
	assert_eq(sizes, [16, 16, 72, 72, 18, 18] as Array[int])

func test_generator_matches_reference() -> void:
	var sizes: Array[int] = []
	for step: int in range(1, 7):
		sizes.append(_pool(step).size())
	assert_eq(sizes, [16, 16, 72, 72, 17, 18] as Array[int], "5. basamakta kur gösteriminin ikizi düşer")   # K6: [..., 18, 18]
	assert_eq(_pool(1)[0]["params"], {"n": 2, "grid": {"shape": [[5, 5], [1, 1]], "fill": 0, "count": 1, "turn": 0}, "hole": [0, 0], "rules": {"shape": "row"}, "mode": "pick", "distractors": [{"shape": 1}, {"shape": 3}], "palette": 1})

func test_pick_follows_slot_plan() -> void:
	for step: int in range(1, 7):
		var state: Array[int] = [(Gen.SEED + step) & 0x7fffffff]
		var chosen: Array[Dictionary] = Gen.pick(Gen.pool(step, state), step, state)
		assert_eq(chosen.size(), 6, "basamak %d" % step)
		for i: int in 6:
			var p: Dictionary = chosen[i]["params"]
			var n: int = int(p["n"])
			assert_eq((n - 1 - int(p["hole"][0])) + (n - 1 - int(p["hole"][1])), int(Gen.HOLE_DIST[n][i]))
			if step <= 4:
				assert_eq(str(chosen[i]["attr"]), Gen.ATTR_SEQ[i])
			if step >= 3:
				assert_eq(int(chosen[i]["cfg"]), i % 2)

func test_demos_are_valid() -> void:
	assert_eq(MatrixRug.validate_demo(Gen.DEMO_BASE), [] as Array[String])
	assert_eq(MatrixRug.validate_demo(Gen.DEMO_BUILD), [] as Array[String])   # K6
```

```gdscript
# tests/unit/test_matrix_rug_content.gd
extends GutTest

const Gen: GDScript = preload("res://tools/puzzles/matrix_rug_gen.gd")
const PATH: String = "res://content/puzzles/matrix_rug.json"

func _data() -> Dictionary:
	return (JSON.parse_string(FileAccess.get_file_as_string(PATH)) as Dictionary).duplicate(true)

func _errs(d: Dictionary, deep: bool = true) -> Array[String]:
	return PuzzleValidator.validate_file(d, func(_k: String) -> bool: return true, deep)

func _params(d: Dictionary, short_id: String) -> Dictionary:
	for e: Dictionary in d["puzzles"]:
		if str(e["id"]).ends_with(short_id):
			return e["params"]
	return {}

func test_all_rugs_pass_deep_validation() -> void:
	assert_eq(_errs(_data()), [] as Array[String])
	assert_eq((_data()["puzzles"] as Array).size(), 36)
	assert_false(_data()["puzzles"][0].has("outcomes"))

func test_file_matches_generator() -> void:
	assert_eq(JSON.stringify(_data()), JSON.stringify(JSON.parse_string(JSON.stringify(Gen.build()))), "dosya elle değiştirilmiş ya da üretici kaymış")

func test_pinned_puzzles() -> void:
	var d: Dictionary = _data()
	assert_eq(_params(d, "s1.p01"), {"n": 2, "grid": {"shape": [[4, 4], [5, 5]], "fill": 1, "count": 1, "turn": 0}, "hole": [1, 1], "rules": {"shape": "row"}, "mode": "pick", "distractors": [{"shape": 4}, {"shape": 0}], "palette": 2})
	assert_eq(_params(d, "s6.p06")["hole"], [1, 0])
	assert_eq(_params(d, "s6.p06")["grid"]["shape"], [[1, 3, 4], [4, 1, 3], [3, 4, 1]])

func test_build_puzzles_name_build_demo() -> void:                             # K6: hiçbir bulmacada demo alanı yok
	var builds: int = 0
	for e: Dictionary in _data()["puzzles"]:
		var is_build: bool = str(e["params"]["mode"]) == "build"
		assert_eq(is_build, int(e["step"]) >= 5, str(e["id"]))
		assert_eq(str(e.get("demo", "base")), "build" if is_build else "base", str(e["id"]))
		builds += int(is_build)
	assert_eq(builds, 12)

func test_variants_stay_valid_and_distinct() -> void:
	for e: Dictionary in _data()["puzzles"]:
		var seen: Dictionary = {}
		for v: int in PuzzleConfig.VARIANTS["matrix_rug"]:
			var q: Dictionary = MatrixRug.variant(e["params"], v)
			assert_eq(MatrixRug.validate(q, int(e["step"])), [] as Array[String], "%s#%d" % [e["id"], v])
			assert_eq(MatrixRug.canonical(q), MatrixRug.canonical(e["params"]))
			seen[JSON.stringify(q)] = true
		assert_eq(seen.size(), 6, str(e["id"]))

func test_no_renamed_twins_and_demo_twin_caught() -> void:
	var d: Dictionary = _data()
	var keys: Dictionary = {}
	for e: Dictionary in d["puzzles"]:
		keys[MatrixRug.canonical(e["params"])] = true
	assert_eq(keys.size(), 36)
	d["puzzles"][1]["params"] = MatrixRug.variant(d["puzzles"][0]["params"], 2)
	assert_true(_errs(d).size() >= 1, "şekil adı değişmiş ikiz yakalanır")
	d = _data()
	d["demos"]["build"]["params"] = MatrixRug.variant(_params(d, "s5.p01"), 1)   # K6: bu üç satır yok
	assert_true(_errs(d).size() >= 1, "gösterimin ikizi yakalanır")

func test_spread_of_holes_and_attributes() -> void:
	for step: int in range(1, 7):
		var holes: Dictionary = {}
		var attrs: Dictionary = {}
		for e: Dictionary in _data()["puzzles"]:
			if int(e["step"]) == step:
				holes[str(e["params"]["hole"])] = true
				attrs[str((e["params"]["rules"] as Dictionary).keys())] = true
		assert_true(holes.size() >= 4, "basamak %d: en az 4 farklı delik" % step)
		if step <= 4:
			assert_eq(attrs.size(), 4, "basamak %d: dört nitelik de kullanılır" % step)

func test_structure_break_caught_without_solver() -> void:
	var d: Dictionary = _data()
	d["puzzles"][0]["params"]["hole"] = [0, 5]
	assert_true(_errs(d, false).size() >= 1)
	d = _data()
	d["puzzles"][0]["params"]["grid"]["shape"] = [[0, 0], [1, 2]]
	assert_eq(_errs(d, false), [] as Array[String], "yayın derlemesi kural denetimini çalıştırmaz")
	assert_true(_errs(d, true).size() >= 1)

func test_missing_voice_counts_every_entry() -> void:
	assert_eq(PuzzleValidator.validate_file(_data(), func(_k: String) -> bool: return false, false).size(), 38, "36 bulmaca + iki gösterim")   # K6: 37
```

2. planın testlerinde değişen satırlar:
- `test_puzzle_content.gd` → `test_content_db_loads_puzzles`: `puzzle_games()` beklentisi sıralanarak karşılaştırılır: `var games: Array = Array(db.puzzle_games()); games.sort(); assert_eq(games, ["matrix_rug", "slide_boat"])`.
- `test_puzzle_content.gd` → `test_puzzle_voice_lines_are_tts_only_and_within_budget`: `assert_eq(count, 7)`; kimlik listesine iki yeni anahtar eklenir.
- `test_puzzle_cove.gd`'ye bir test eklenir (kilim dosyası yüklü, yuvası Görev 10'a kadar yok):

```gdscript
func test_cove_skips_loaded_game_without_slot() -> void:
	var cove: Control = _open()
	assert_true(_db.puzzle_games().has("matrix_rug"))
	assert_not_null(cove.slot_button("slide_boat"), "yuvası olmayan oyun koyu bozmaz")
```

- [ ] **Step 2: Çalıştır** (`-gselect=test_matrix_rug_gen`) → FAIL.
- [ ] **Step 3: `matrix_rug_gen.gd`'yi uygula; `PuzzleConfig` ve `CORES` eklemelerini yap; iki ses satırını ekle** → `test_matrix_rug_gen` PASS.
- [ ] **Step 4: `make_matrix_rug.gd`** (`extends SceneTree`): `Gen.build()` sonucunu `content/puzzles/matrix_rug.json`'a girintili (`"\t"`) yazar; her basamak için `basamak N: sınıf=… havuz=… seçilen=6` ve altı bulmacanın `kural delik` özetini basar; `quit(0)`. Çalıştır: `godot --headless --path . -s res://tools/puzzles/make_matrix_rug.gd`. **Çıktıyı yukarıdaki tabloyla karşılaştır; bir hücre bile farklıysa dur.**
- [ ] **Step 5 (KAPI-1'e bağlı): gösterim ekleri.** Satır 5 ya da 11 bulgusu varsa `DEMO_BASE`'e `"emphasis": true`; satır 7 bulgusu varsa `DEMO_BUILD`'e `"show": [0, 0]` eklenir (sabitin kendisine; dosya yeniden üretilir).
- [ ] **Step 6: Çalıştır** → `test_matrix_rug_content`, `test_puzzle_content`, `test_puzzle_cove`, `test_content_validator` PASS (`puzzle_cove.gd` `SLOTS`'ta olmayan oyunu atlamıyorsa bu adımda atlatılır). `godot --headless --path . -s res://tools/missing_assets.gd`: `TOPLAM eksik` değişmedi; `Bilerek kayıtsız (cihaz sesi): 7`.
- [ ] **Step 7: Commit** — `content(bulmaca): Eksik Kilim üreticisi, 36 kilim, iki gösterim ve iki satır`

---

## Görev 4: Çizim modülü ve denetim sayfası (PR 2)

**Files:**
- Create: `scenes/games/matrix_rug/rug_art.gd`, `tools/puzzles/render_matrix_rug.gd`, `docs/reviews/bulmaca-koyu-kilim-bulmacalari.png`
- Test: `tests/unit/test_rug_art.gd`

**Interfaces (Produces):**

```gdscript
# scenes/games/matrix_rug/rug_art.gd  (extends RefCounted; preload ile; class_name yok)
const PALETTES: Array = [["red", "blue", "green"], ["purple", "orange", "blue"], ["green", "red", "purple"]]   # [palette][fill] -> game_widgets COLORS adı
const SILHOUETTE: Color = Color8(187, 187, 187)
const MOTIF_RATIO: float = 0.72            # desen kutusu / hücre kenarı
const OUTLINE_RATIO: float = 0.09          # içi boş dolgunun çizgi kalınlığı / desen kutusu
const STRIPE_RATIO: float = 0.09           # çizgili dolguda çizgi kalınlığı / desen kutusu
const STRIPE_GAP_RATIO: float = 0.20       # çizgi adımı / desen kutusu
static func color_of(palette: int, fill: int) -> Color
static func motif_points(shape: int, r: Rect2, turn: int) -> PackedVector2Array
static func count_rects(count: int, r: Rect2) -> Array[Rect2]
static func draw_motif(ci: CanvasItem, shape: int, fill: int, turn: int, r: Rect2, color: Color) -> void
static func draw_cell(ci: CanvasItem, cell: Dictionary, r: Rect2, palette: int) -> void    # cell: MatrixRug.cell biçimi
static func draw_silhouette(ci: CanvasItem, shape: int, r: Rect2) -> void
static func draw_fill_pill(ci: CanvasItem, fill: int, r: Rect2, palette: int) -> void
static func draw_stitches(ci: CanvasItem, r: Rect2) -> void
static func draw_hatch(ci: CanvasItem, r: Rect2) -> void
```

**Kurallar:**
- **Şekiller 0–5:** `game_widgets.gd`'nin `shape_points`'i (`circle`, `square`, `triangle`, `star`, `heart`, `diamond`). **6 damla:** alt yarısı yarıçapı `0.30 s` olan yay (merkez `c + (0, 0.12 s)`), üstte `c + (0, -0.42 s)` sivri uç. **7 yaprak:** `c + (0, -0.42 s)` ucundan `c + (0, 0.26 s)`'ye iki yaylı mercek (en geniş yeri `0.44 s`), altında `0.10 s × 0.18 s` sap. `s = min(r.size)`. `turn` noktaları `r` merkezinde `turn × 90°` saat yönünde döndürür.
- **Dolgular** (anlam biçimle taşınır, renk yalnız eşlik eder): **düz** = çokgen `color` ile dolu, kenar `color.darkened(0.3)`; **içi boş** = çokgen `ClayStyle.IVORY` dolu, `OUTLINE_RATIO` kalınlığında `color` çizgi; **kalın çizgili** = `ClayStyle.IVORY` dolu, ince (`0.04`) `color` kenar ve 45° çizgiler: her çizgi `Geometry2D.intersect_polyline_with_polygon` ile çokgene kırpılıp `STRIPE_RATIO` kalınlığında çizilir. Noktalı dolgu yoktur.
- **`count_rects`:** 1 → `r`; 2 → yan yana iki kutu (kenar `0.48`), dikeyde ortalı; 3 → üstte iki, altta ortada bir; 4 → 2×2. `draw_cell` deseni `r`'nin ortasındaki `MOTIF_RATIO` kutusuna, `count_rects` ile böler.
- **`draw_silhouette`:** çizgisiz, `SILHOUETTE` dolu (üç dolgudan hiçbirine benzemez; 1. planın kâğıdındaki gibi). **`draw_fill_pill`:** tam yuvarlak uçlu yatay hap, kendi dolgusuyla.
- **`draw_stitches`:** dikdörtgenin her kenarında 8 kısa dik çizgi (uzunluk 16, kalınlık 5, `ClayStyle.COCOA`). **`draw_hatch`:** dikdörtgeni kaplayan seyrek çapraz kafes (`ClayStyle.INK_SOFT`, %60 saydam, adım 28): "uymadı"nın hareketsiz işareti.

**Denetim sayfası** (`render_matrix_rug.gd`, `extends SceneTree`; **başsız çalışmaz**, `tools/ui_screenshots.gd` gibi pencereyle çalıştırılır): `content/puzzles/matrix_rug.json`'ı okur, 1840×2700'lük bir `SubViewport`'a çizer, `docs/reviews/bulmaca-koyu-kilim-bulmacalari.png` olarak kaydeder.
- Izgara: üst satırda iki gösterim (taban, kur), altında 6 satır (basamak 1–6) × 6 sütun (`p01`–`p06`); karo 300×380, kenar 20.
- Karo: üstte kilim (hücre 90 px; 2×2 ortalı), delik kesik çizgili boş. Altında seç kipinde seçenekler dosya sırasıyla (64 px), **doğru olan** 6 px `ClayStyle.TEAL` halka içinde; kur kipinde üç siluet, üç hap ve halka içinde kurulmuş doğru parça.
- Yazı yoktur; satır ve sütun kimliği verir. `palette` uygulanır (renkler oyundaki gibidir).
- Çalıştır: `godot --path . --resolution 1840x1080 -s res://tools/puzzles/render_matrix_rug.gd`.

- [ ] **Step 1: Testleri yaz**

```gdscript
extends GutTest

const Art: GDScript = preload("res://scenes/games/matrix_rug/rug_art.gd")
const BOX: Rect2 = Rect2(0, 0, 176, 176)

func _centroid(pts: PackedVector2Array) -> Vector2:
	var sum: Vector2 = Vector2.ZERO
	for p: Vector2 in pts:
		sum += p
	return sum / float(pts.size())

func test_every_shape_has_points_inside_box() -> void:
	for shape: int in 8:
		var pts: PackedVector2Array = Art.motif_points(shape, BOX, 0)
		assert_true(pts.size() >= 3, "şekil %d" % shape)
		for p: Vector2 in pts:
			assert_true(BOX.grow(1.0).has_point(p), "şekil %d taşıyor" % shape)

func test_directional_shapes_read_in_four_turns() -> void:
	for shape: int in [6, 7]:
		var seen: Array[Vector2] = []
		for turn: int in 4:
			var c: Vector2 = _centroid(Art.motif_points(shape, BOX, turn))
			for other: Vector2 in seen:
				assert_true(c.distance_to(other) > 6.0, "şekil %d: iki yön ayırt edilemiyor" % shape)
			seen.append(c)

func test_count_rects() -> void:
	for count: int in range(1, 5):
		var rects: Array[Rect2] = Art.count_rects(count, BOX)
		assert_eq(rects.size(), count)
		for i: int in rects.size():
			assert_true(BOX.encloses(rects[i]))
			for j: int in i:
				assert_false(rects[i].intersects(rects[j]))

func test_each_fill_has_its_own_color_in_every_palette() -> void:
	for palette: int in 3:
		var colors: Dictionary = {}
		for fill: int in 3:
			colors[Art.color_of(palette, fill)] = true
		assert_eq(colors.size(), 3)
```

- [ ] **Step 2: Çalıştır** (`-gselect=test_rug_art`) → FAIL.
- [ ] **Step 3: `rug_art.gd`'yi uygula** → PASS.
- [ ] **Step 4: `render_matrix_rug.gd`'yi yaz, çalıştır ve görseli aç, bak:** 38 karo; her karoda tek delik ve tek halkalı parça; halkalı parça kilimin kuralına uyuyor; üç dolgu ve damla ile yaprağın dört yönü 90 px'lik hücrede ayırt ediliyor; aynı görünen iki karo yok. Bir sorun görürsen dur, Emrah'a söyle (üreticiyi elle düzeltme).
- [ ] **Step 5: Tam paket, commit, PR** — `content(bulmaca): kilim çizim modülü ve denetim sayfası`. PR 2 açıklamasına: denetim sayfası, `make_matrix_rug.gd` çıktısı, eksik asset raporunun son iki satırı ve **Emrah'ın bakacağı üç şey:** (1) her karoda halkalı parça gerçekten tek uyan parça mı; (2) içi boş ile çizgili, damla ile yaprak küçük ekranda karışıyor mu; (3) yönerge cümlesi ("Kilimin bir parçası eksik. Uyan parçayı bul.") uygun mu.

---

## Görev 5: Oyun sahnesi: kilim ve seç kipi (PR 3)

**Dal:** `feat/bulmaca-koyu-kilim-oyun`

**Files:**
- Create: `scenes/games/matrix_rug/matrix_rug.gd`, `scenes/games/matrix_rug/matrix_rug.tscn` (kök `Control`, betik bağlı, 1920×1080, başka düğüm yok)
- Modify: `scripts/core/template_registry.gd` (`SCENES`'e `"matrix_rug"`)
- Test: `tests/integration/test_play_matrix_rug.gd` (`extends "res://tests/helpers/template_harness.gd"`)

**Interfaces:**
- Consumes: `PuzzleGame` (2. plan Görev 9), `MatrixRug`, `rug_art.gd`.
- Produces (`extends PuzzleGame`):

```gdscript
const CELL: float = 240.0
const RUG_BOX: Rect2 = Rect2(360, 240, 720, 720)
const FRAME: float = 24.0
const OPTION_SIZE: Vector2 = Vector2(210, 210)
const OPTION_POS_3: Array[Vector2] = [Vector2(1375, 245), Vector2(1375, 495), Vector2(1375, 745)]
const OPTION_POS_4: Array[Vector2] = [Vector2(1250, 370), Vector2(1500, 370), Vector2(1250, 620), Vector2(1500, 620)]
const FLY_S: float = 0.6
const WRONG_GO_S: float = 0.3
const WRONG_WIGGLE_S: float = 0.3
const WRONG_BACK_S: float = 0.3
const HATCH_S: float = 0.6
const FADED_ALPHA: float = 0.45
const SWELL_SCALE: float = 1.12
const SWELL_S: float = 0.3
func mode() -> String
func rug_rect() -> Rect2                 # çerçeve dâhil, oyun alanı koordinatı
func cell_rect(at: Vector2i) -> Rect2
func option_count() -> int
func option_rect(i: int) -> Rect2
func correct_index() -> int
func choose(i: int) -> void              # seçeneğe basış; girdi olayı da bunu çağırır
func option_faded(i: int) -> bool
func is_seated() -> bool                 # parça yerinde ve dikişli
func tap_hole() -> void
func swell_count() -> int                # test yardımcısı
func wiggle_count() -> int               # test yardımcısı
func hatch_count() -> int                # test yardımcısı
func touch_targets() -> Array[Control]
func _debug_answer(correct: bool) -> void   # seç: doğru ya da solmamış ilk yanlış seçenek
func _debug_solve() -> void
static func validate_params(p: Dictionary) -> Array[String]   # MatrixRug.validate_structure
```

**Kurallar:**
- **Kilim:** kök nokta `RUG_BOX.position + (RUG_BOX.size - Vector2(n, n) * CELL) / 2`. Çerçeve kilimin `grow(FRAME)`'i: `ClayStyle.CARAMEL` zemin, üst ve alt kenarda saçak (kısa dikey çizgiler, `ClayStyle.COCOA`). Hücreler 6 px aralıklı `ClayStyle.IVORY` yuvarlak köşeli kareler (`item.bulmaca.dokuma` dokusu varsa zemin o); desen `RugArt.draw_cell`. Delik: `ClayStyle.draw_dashed_round_rect` (10 px içeriden, yarıçap 26, kalınlık 6, kesik 18), içi `ClayStyle.COCOA` %12. Hücreler dokunulmazdır; yalnız delik dokunuş alır.
- **Seçenekler:** `MatrixRug.options(params)`; `params.order` varsa o sırayla, yoksa `Widgets.shuffle(…, ctx.rng)` ile karılır. 3 seçenek `OPTION_POS_3`, 4 seçenek `OPTION_POS_4`. Her biri `ClayStyle.PEACH` kil karo, içinde desen (`MOTIF_RATIO` aynı).
- **Cevap basışta işlenir:** `gui_input`'ta `is_press(event)` → `choose(i)`; bırakış ve sürükleme beklenmez (sürüklemeye başlayan çocuk da seçmiş olur). İlk geçerli basışta `input_started` yayılır.
- **`choose(i)`:** `_can_input()` değilse, seçenek solmuşsa ya da aynı karede ikinci kez geldiyse yok sayılır. `_busy = true`, `_tap_feedback`.
  - **Doğru:** parça `FLY_S`'de deliğe uçar (hareket azaltılmışsa yerinde belirir), `RugArt.draw_stitches` hücrenin çevresinde belirir, `sfx.toy_wood`, deliğin satırı bir kez kabarır (hareket azaltılmışsa kabarmaz), `_mark_correct(delik hücresi)`, `_busy = false`, `_submit_answer(true)`.
  - **Yanlış:** `_submit_answer(false, false)` **hemen** çağrılır (çalıştırıcının akışı başlar); parça deliğe gider (`WRONG_GO_S`), ±10° iki kez sallanır (`WRONG_WIGGLE_S`), döner (`WRONG_BACK_S`), sonra `modulate.a = FADED_ALPHA` olur ve **bir daha seçilemez**; `_busy = false`. Hareket azaltılmışsa parça yerinden oynamaz, üstünde `HATCH_S` boyunca `RugArt.draw_hatch` örtüsü görünür, sonra solar. Oyun yanlış sesi çalmaz (ilk yanlışta çalıştırıcı çalar).
- **`tap_hole()`** (boş kareye basış): cevap değildir; solmamış seçenekler bir kez büyür (`SWELL_SCALE`, `SWELL_S`; hareket azaltılmışsa aynı sürede aydınlanır).
- **`puzzle_clean()`** taban gövdesidir (yardımsız ve yanlışsız). **`praise_clean_id()`** → `"vo.ovgu.pattern.1"` ("Örüntünün kuralını buldun!"); temiz değilse tabandan `vo.ovgu.surec.3`, çözümle `vo.ovgu.birlikte` gelir.
- **Hareketler üst üste binmez:** yanlış parçanın gidiş dönüşü (en çok 0,9 sn) sürerken `show_help` çağrılırsa (kısa bir ipucu satırı ya da ek sürenin bitmesi) düzey ve `help_shown` hemen yazılır, görsel kısım `await _motion_done()` ile o hareketin bitmesini bekler. `_busy`'yi yalnız son biten hareket `false` yapar. İpucu çerçevelerini ve soluk kopyayı silmek `choose` / `sew` içinde `_submit_answer`'dan **önce** yapılır; böylece yanlış cevabın getirdiği yeni ipucu silinmez.
- **`cancel_gesture()`:** yapacak iş yoktur (sürükleme yok); taban gövdesi kalır.

- [ ] **Step 1: Testleri yaz** (`S1`, `S3`, `S4`, `DEMO_BASE` Görev 1'deki sabitlerdir; dosyanın başına kopyalanır)

```gdscript
extends "res://tests/helpers/template_harness.gd"

func _rug(params: Dictionary, rng_seed: int = 7) -> PuzzleGame:
	return make("matrix_rug", params, 1, rng_seed) as PuzzleGame

func _settled(g: PuzzleGame) -> void:
	await wait_until(func() -> bool: return g._can_input() or g.is_done(), 4.0)

func _wrong_index(g: PuzzleGame, skip: int = -1) -> int:
	for i: int in g.option_count():
		if i != g.correct_index() and i != skip and not g.option_faded(i):
			return i
	return -1

func test_registered_and_validates_structure() -> void:
	assert_true(TemplateRegistry.has("matrix_rug"))
	assert_eq(TemplateRegistry.validate("matrix_rug", S4), [] as Array[String])
	assert_true(TemplateRegistry.validate("matrix_rug", {"n": 9}).size() >= 1)

func test_layout_three_options() -> void:
	var g: PuzzleGame = _rug(S1)
	assert_eq([g.mode(), g.option_count()], ["pick", 3])
	assert_eq(g.rug_rect(), Rect2(456, 336, 528, 528))
	assert_eq(g.cell_rect(Vector2i(1, 1)), Rect2(720, 600, 240, 240))
	assert_eq([g.option_rect(0), g.option_rect(2)], [Rect2(1375, 245, 210, 210), Rect2(1375, 745, 210, 210)])

func test_layout_four_options() -> void:
	var g: PuzzleGame = _rug(S4)
	assert_eq(g.option_count(), 4)
	assert_eq(g.rug_rect(), Rect2(336, 216, 768, 768))
	assert_eq([g.option_rect(1), g.option_rect(2)], [Rect2(1500, 370, 210, 210), Rect2(1250, 620, 210, 210)])
	for i: int in 4:
		assert_false(g.option_rect(i).intersects(g.rug_rect()))

func test_touch_targets_are_large() -> void:
	var g: PuzzleGame = _rug(S4)
	assert_touch_targets(g)
	assert_eq(g.call("touch_targets").size(), 4)

func test_correct_choice_seats_piece_clean() -> void:
	var g: PuzzleGame = _rug(S4)
	g.choose(g.correct_index())
	await wait_until(func() -> bool: return results.size() == 1, 4.0)
	assert_true(g.is_seated())
	assert_true(g.puzzle_clean())
	assert_eq(g.last_praise_id, "vo.ovgu.pattern.1")
	assert_true(fake.sfx.has("sfx.toy_wood"))

func test_wrong_option_fades_and_cannot_repeat() -> void:
	var g: PuzzleGame = _rug(S4)
	var w: int = _wrong_index(g)
	g.choose(w)
	await _settled(g)
	assert_eq(answers, [false] as Array[bool])
	assert_true(g.option_faded(w))
	assert_eq(g.wiggle_count(), 1)
	g.choose(w)
	await wait_process_frames(2)
	assert_eq(answers.size(), 1, "solmuş seçenek bir daha sayılmaz")

func test_wrong_then_right_is_not_clean() -> void:
	var g: PuzzleGame = _rug(S4)
	g.choose(_wrong_index(g))
	await _settled(g)
	g.choose(g.correct_index())
	await wait_until(func() -> bool: return results.size() == 1, 4.0)
	assert_false(g.puzzle_clean())
	assert_eq(g.last_praise_id, "vo.ovgu.surec.3")

func test_double_press_same_frame_counts_once() -> void:
	var g: PuzzleGame = _rug(S4)
	var w: int = _wrong_index(g)
	g.choose(w)
	g.choose(_wrong_index(g, w))
	await _settled(g)
	assert_eq(answers.size(), 1)

func test_no_input_while_piece_flies() -> void:
	var g: PuzzleGame = _rug(S4)
	g.choose(g.correct_index())
	g.choose(_wrong_index(g))
	await wait_until(func() -> bool: return results.size() == 1, 4.0)
	assert_eq(answers, [true] as Array[bool])

func test_press_answers_without_release() -> void:
	var g: PuzzleGame = _rug(S4)
	var ev: InputEventMouseButton = InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	g.call("_on_option_input", ev, g.correct_index())
	await wait_until(func() -> bool: return results.size() == 1, 4.0)
	assert_true(g.is_seated(), "bırakış beklenmez")

func test_tap_hole_swells_options_without_answer() -> void:
	var g: PuzzleGame = _rug(S4)
	g.tap_hole()
	g.tap_hole()
	assert_eq(g.swell_count(), 2)
	assert_eq([answers.size(), g.wrong_count], [0, 0])

func test_runner_hold_blocks_choice() -> void:
	var g: PuzzleGame = _rug(S4)
	g.runner_hold = true
	g.choose(g.correct_index())
	await wait_process_frames(2)
	assert_eq(answers.size(), 0)

func test_demo_order_is_fixed_and_others_shuffle() -> void:
	assert_eq(_rug(DEMO_BASE, 1).correct_index(), 1)
	assert_eq(_rug(DEMO_BASE, 2).correct_index(), 1)
	var seen: Dictionary = {}
	for rng_seed: int in range(1, 9):
		seen[_rug(S4, rng_seed).correct_index()] = true
	assert_true(seen.size() >= 2, "doğru cevap hep aynı yerde durmaz")

func test_reduce_motion_wrong_shows_hatch() -> void:
	SaveService.data["settings"]["reduce_motion"] = true
	var g: PuzzleGame = _rug(S4)
	var w: int = _wrong_index(g)
	g.choose(w)
	assert_eq([g.hatch_count(), g.wiggle_count()], [1, 0], "sallanma yerine çapraz örtü")
	await _settled(g)
	assert_true(g.option_faded(w))
	g.choose(g.correct_index())
	await wait_until(func() -> bool: return results.size() == 1, 4.0)
	assert_true(g.is_seated(), "dikiş ve onay işareti hareketsiz de görünür")
	SaveService.data["settings"]["reduce_motion"] = false

func test_no_text_on_screen() -> void:
	var g: PuzzleGame = _rug(S4)
	var shown: Array = g.find_children("*", "Label", true, false).filter(func(l: Label) -> bool:
		return l.name != "PlaceholderLabel" and l.is_visible_in_tree() and l.text != "")
	assert_eq(shown.size(), 0)
```

- [ ] **Step 2: Çalıştır** (`-gselect=test_play_matrix_rug`) → FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → PASS; `test_template_params`, `test_templates_play` PASS.
- [ ] **Step 5: Commit** — `feat(bulmaca): Eksik Kilim sahnesi ve seç kipi`

---

## Görev 6: Kur kipi (PR 3) — KAPI-1 satır 6'da yapılmaz

**Files:**
- Modify: `scenes/games/matrix_rug/matrix_rug.gd`
- Test: `tests/integration/test_play_matrix_rug.gd`

**Interfaces (Produces):**

```gdscript
const PREVIEW_RECT: Rect2 = Rect2(1375, 245, 210, 210)
const PALETTE_X: Array[float] = [1210.0, 1400.0, 1590.0]
const SHAPE_BTN: Rect2 = Rect2(0, 520, 160, 160)      # x, PALETTE_X'ten
const FILL_BTN: Rect2 = Rect2(0, 730, 160, 128)
func select(attr: String, value: int) -> void         # "shape" | "fill"; palet düğmesi de bunu çağırır
func selected(attr: String) -> int                    # -1: seçili değil
func is_locked(attr: String) -> bool
func sew() -> void                                    # önizlemeye basış
func preview_rect() -> Rect2
func palette_rect(attr: String, i: int) -> Rect2
func palette_values(attr: String) -> Array[int]       # ekrandaki sırayla
func lock_mark_count() -> int                         # test yardımcısı
```

**Kurallar:**
- **Palet:** kilimdeki üç şekil ve üç dolgu; `shape_order` / `fill_order` varsa o sırayla, yoksa her biri `ctx.rng` ile karılır. Şekil düğmesi `ClayStyle.BUTTER` kil karo, içinde `draw_silhouette`; dolgu düğmesi aynı karo, içinde `draw_fill_pill` (120×64). Seçili düğme `ClayStyle.selected_box()` çerçevesi alır ve 6 px yükselir (biçim, yalnız renk değil).
- **Önizleme:** boşken kesik çizgili boş çerçeve. Yalnız şekil seçiliyse siluet; yalnız dolgu seçiliyse ortada hap; ikisi de seçiliyse tam parça (`draw_cell`, `count` ve `turn` kilimin sabit değerleri) ve çerçeve düz çizgiye döner, önizleme **bir kez** büyür (`SWELL_SCALE`).
- **`select(attr, value)`:** `_can_input()` değilse ya da nitelik kilitliyse yok sayılır. Seçim değişir, `_tap_feedback`. **Cevap değildir:** `answered` yayılmaz, `wrong_count` değişmez. İlk seçimde `input_started` yayılır.
- **`sew()`:** `_can_input()` değilse ya da aynı karede ikinci kez geldiyse yok sayılır. İki nitelikten biri seçili değilse cevap değildir: seçimi eksik olan palet sırası bir kez büyür (`swell_count` artar). İkisi de seçiliyse `MatrixRug.check_build`:
  - **İkisi de tuttu:** Görev 5'in doğru akışı (uçuş, dikiş, `_submit_answer(true)`).
  - **Değilse:** `_submit_answer(false, false)` hemen; parça deliğe gidip sallanıp döner (Görev 5'in yanlış hareketi; hareket azaltılmışsa önizlemede `draw_hatch`). **Tutan nitelik kilitlenir:** düğmesinin çevresinde `draw_stitches` ve köşesinde 48 px `ui.check` belirir, o sıranın öbür iki düğmesi `FADED_ALPHA` olur, `sfx.toy_wood`. **Tutmayan nitelik boşalır:** seçimi kalkar, düğmesi bir kez sallanır (hareket azaltılmışsa düğmede `HATCH_S` boyunca `draw_hatch`). Yanlış palet değeri **solmaz**, yeniden seçilebilir.
- Kilitli nitelik önizlemede kalır; ikinci nitelik seçilince önizleme yine tamdır.
- **`_debug_solve()`:** iki doğru değeri seçer ve `sew()` çağırır. **`_debug_answer(false)`:** doğru şekil ile yanlış bir dolgu seçip diker.
- `touch_targets()` kur kipinde yedi öğedir: üç şekil, üç dolgu, önizleme.

- [ ] **Step 1: Testleri yaz** (`S5`, `DEMO_BUILD` Görev 1'deki sabitlerdir; `S5`'in cevabı şekil 3, dolgu 0)

```gdscript
func test_build_layout() -> void:
	var g: PuzzleGame = _rug(S5)
	assert_eq([g.mode(), g.option_count()], ["build", 0])
	assert_eq(g.preview_rect(), Rect2(1375, 245, 210, 210))
	assert_eq([g.palette_rect("shape", 0), g.palette_rect("shape", 2)], [Rect2(1210, 520, 160, 160), Rect2(1590, 520, 160, 160)])
	assert_eq(g.palette_rect("fill", 1), Rect2(1400, 730, 160, 128))
	assert_touch_targets(g)
	assert_eq(g.call("touch_targets").size(), 7)
	var shapes: Array[int] = g.palette_values("shape")
	shapes.sort()
	assert_eq(shapes, [0, 3, 5] as Array[int])

func test_sew_needs_both() -> void:
	var g: PuzzleGame = _rug(S5)
	g.sew()
	await wait_process_frames(2)
	g.select("shape", 3)
	g.sew()
	await wait_process_frames(2)
	assert_eq([answers.size(), g.wrong_count, g.swell_count()], [0, 0, 2], "eksik seçimle dikiş cevap değildir")

func test_selection_changes_are_not_wrong() -> void:
	var g: PuzzleGame = _rug(S5)
	for s: int in [5, 0, 3]:
		g.select("shape", s)
	for f: int in [1, 2, 0]:
		g.select("fill", f)
	assert_eq([answers.size(), g.wrong_count], [0, 0])
	assert_eq([g.selected("shape"), g.selected("fill")], [3, 0])
	g.sew()
	await wait_until(func() -> bool: return results.size() == 1, 4.0)
	assert_true(g.puzzle_clean(), "seçim değiştirmek temizliği bozmaz")
	assert_eq(g.last_praise_id, "vo.ovgu.pattern.1")

func test_half_right_locks_and_clears() -> void:
	var g: PuzzleGame = _rug(S5)
	g.select("shape", 3)
	g.select("fill", 1)
	g.sew()
	await _settled(g)
	assert_eq(answers, [false] as Array[bool])
	assert_eq([g.is_locked("shape"), g.selected("shape")], [true, 3])
	assert_eq([g.is_locked("fill"), g.selected("fill")], [false, -1])
	g.select("fill", 0)
	g.sew()
	await wait_until(func() -> bool: return results.size() == 1, 4.0)
	assert_false(g.puzzle_clean())

func test_locked_attr_ignores_taps() -> void:
	var g: PuzzleGame = _rug(S5)
	g.select("shape", 3)
	g.select("fill", 1)
	g.sew()
	await _settled(g)
	g.select("shape", 5)
	assert_eq(g.selected("shape"), 3)

func test_both_wrong_locks_nothing_and_value_stays_selectable() -> void:
	var g: PuzzleGame = _rug(S5)
	for i: int in 3:
		g.select("shape", 5)
		g.select("fill", 2)
		g.sew()
		await _settled(g)
	assert_eq(answers, [false, false, false] as Array[bool])
	assert_eq([g.is_locked("shape"), g.is_locked("fill"), g.selected("shape"), g.selected("fill")], [false, false, -1, -1])

func test_half_right_has_visual_twin() -> void:
	SaveService.data["settings"]["reduce_motion"] = true
	var g: PuzzleGame = _rug(S5)
	g.select("shape", 3)
	g.select("fill", 1)
	g.sew()
	assert_eq(g.lock_mark_count(), 1, "kilit dikiş ve onay işaretiyle görünür")
	assert_eq(g.hatch_count(), 2, "önizlemede ve tutmayan düğmede çapraz örtü")
	SaveService.data["settings"]["reduce_motion"] = false

func test_build_double_sew_same_frame_counts_once() -> void:
	var g: PuzzleGame = _rug(S5)
	g.select("shape", 5)
	g.select("fill", 2)
	g.sew()
	g.sew()
	await _settled(g)
	assert_eq(answers.size(), 1)

func test_build_demo_palette_order() -> void:
	var g: PuzzleGame = _rug(DEMO_BUILD)
	assert_eq(g.palette_values("shape"), [0, 3, 2] as Array[int])
	assert_eq(g.palette_values("fill"), [1, 2, 0] as Array[int])
```

- [ ] **Step 2: Çalıştır** → yeni testler FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → PASS.
- [ ] **Step 5: Commit** — `feat(bulmaca): Eksik Kilim kur kipi`

---

## Görev 7: İpuçları, çözüm, dürtme (PR 3)

**Files:**
- Modify: `scenes/games/matrix_rug/matrix_rug.gd`, `scenes/games/puzzle_game.gd`
- Test: `tests/integration/test_play_matrix_rug.gd`

**Interfaces (Produces):**

```gdscript
# PuzzleGame (2. planın tabanına ek)
var help_shown: int = 0                  # bu adımda gösterilen en yüksek yardım düzeyi
# show_help(level): help_shown = maxi(help_shown, level)
# show_hint(1) -> show_help(clampi(help_shown, 1, 2));  show_hint(2) -> show_help(3)
# step_done yayıldığında help_shown = 0 (taban _init'te kendi sinyaline bağlanır)

# matrix_rug.gd
const GHOST_ALPHA: float = 0.35
const GHOST_S: float = 1.0
const GHOST_HOLD_S: float = 0.5
const DEMO_GLOW_IDLE_S: float = 10.0
func hint_lines() -> PackedStringArray   # ekranda işaretli sıralar, yoksa boş
func ghost_cell() -> Vector2i            # delikte soluk kopya varken delik, yoksa Vector2i(-1, -1)
func ghost_attr() -> String              # son soluk kopyanın niteliği
func glow_target() -> String             # gösterim sırası parlaması: "option:2", "shape:3", "fill:0", "preview" ya da ""
```

**Neden `help_shown`:** çalıştırıcı 2. yanlışta taban sınıfın gövdesiyle `show_hint(1)` çağırır. Çocuk o soruda düğmeyle 2. düzeye çıkmışsa 1. düzey yeniden gösterilir; spec §4.4'ün "tek yardım düzeyi" kuralı geri gitmeyi istemez.

**Yardımın niteliği:** seç kipinde değişen niteliklerin hepsi (`MatrixRug.varying`; 1–4. basamakta bir tane, satır 6'da 5–6'da iki tane, sırayla). Kur kipinde **kilitli olmayan ilk nitelik** (`shape`, sonra `fill`).

**Kurallar:**
- **`show_help(1)` (nereye bak):** her nitelik için `MatrixRug.hint_lines` sıraları: hücreler `_glow` alır ve sıranın çevresine 8 px `ClayStyle.EMBER` yuvarlak köşeli çerçeve çizilir (biçim ipucu). Kur kipinde o niteliğin palet sırası bir kez büyür. Çerçeveler bir sonraki cevap denemesinde silinir.
- **`show_help(2)` (kural, görsel):** önce 1. düzeyin çerçeveleri; sonra her nitelik için `MatrixRug.ghost_moves`: her hareket için kaynağın soluk kopyası (`GHOST_ALPHA`) `GHOST_S`'de hedefe kayar; `stay` olmayanlar hedefte oturur, kaynakla hedef birlikte bir kez kabarır ve kopya silinir; `stay` olan delikte **soluk kalır**. Hareketler arasında `GHOST_HOLD_S`. Kopyanın biçimi: tek nitelikli bulmacada hücrenin tam kopyası; iki nitelikli bulmacada yalnız o nitelik (`shape` → siluet, `fill` → hap). Hareket azaltılmışsa kopyalar kaymaz, hedefte belirir. Delikteki kopya bir sonraki cevap denemesinde silinir. **Hiçbir seçenek sökülmez ya da soldurulmaz.** Animasyon boyunca `_busy` doğrudur.
- **`show_help(3)` (çözüm):** `helped = true` (tabandan). Seç: doğru seçenek parlar, 0,4 sn sonra Görev 5'in doğru akışıyla oturur. Kur: kilitli olmayan nitelikler sırayla seçilir (aralarında 0,4 sn), sonra dikilir. Övgü tabandan `vo.ovgu.birlikte`.
- **Dürtme (kilimde koşul):** bulmaca başına bir kez `nudge_requested`: `_can_input()` doğruyken **son cevap denemesinden** (seçeneğe basış ya da iki seçimle dikiş) bu yana geçen süre `PuzzleConfig.NUDGE_IDLE_S`'ye ulaşınca. Süre `_process`'te `minf(delta, 1.0)` ile birikir. Deliğe basış ve palet seçimi süreyi **sıfırlamaz** (20 saniye seçim değiştirip dikmeyen çocuk da takılmıştır). Kilimde itiş sayısı yoktur; başka koşul yoktur. Dürtme yardım sayılmaz.
- **Çocuğun gösterim sırası (`demo_turn`):** dürtme yerine, `DEMO_GLOW_IDLE_S` cevap denemesi gelmezse sıradaki doğru öğe **bir kez** `_glow` alır: seç kipinde doğru seçenek; kur kipinde seçili olmayan ilk niteliğin doğru düğmesi, ikisi de doğru seçiliyse önizleme. `help_used` değişmez.
- **Her sesin görsel ikizi:** oturma sesi ↔ dikiş ve onay işareti; yanlış sesi (çalıştırıcıdan) ↔ sallanma ya da çapraz örtü ve solma; kilit sesi ↔ dikişli çerçeve ve onay işareti; ipucu satırı ↔ sıra çerçevesi ve soluk kopya.

- [ ] **Step 1: Testleri yaz**

```gdscript
func test_hint_one_marks_rule_lines() -> void:
	var g: PuzzleGame = _rug(S1)
	g.show_help(1)
	assert_eq(g.hint_lines(), PackedStringArray(["row:1"]))
	assert_true(g.help_used)
	assert_false(g.helped)
	assert_eq(_rug(S4).hint_lines(), PackedStringArray())
	var latin: PuzzleGame = _rug(S4)
	latin.show_help(1)
	assert_eq(latin.hint_lines(), PackedStringArray(["row:1", "col:2"]))

func test_hint_two_leaves_ghost_until_next_attempt() -> void:
	var g: PuzzleGame = _rug(S1)
	g.show_help(2)
	await _settled(g)
	assert_eq(g.ghost_cell(), Vector2i(1, 1))
	assert_eq(g.option_count(), 3)
	for i: int in 3:
		assert_false(g.option_faded(i), "ipucu seçenek sökmez")
	g.choose(_wrong_index(g))
	await _settled(g)
	assert_eq(g.ghost_cell(), Vector2i(-1, -1))
	assert_eq(g.hint_lines(), PackedStringArray())

func test_show_hint_one_keeps_highest_level() -> void:
	var g: PuzzleGame = _rug(S4)
	g.show_help(2)
	await _settled(g)
	g.choose(_wrong_index(g))
	await _settled(g)
	g.show_hint(1)
	await _settled(g)
	assert_eq(g.help_shown, 2)
	assert_eq(g.ghost_cell(), Vector2i(2, 1), "2. düzey yeniden gösterildi, 1.'ye inilmedi")

func test_help_during_wrong_motion_waits_and_survives() -> void:
	var g: PuzzleGame = _rug(S4)
	var w: int = _wrong_index(g)
	g.choose(w)
	g.show_help(2)                                  # yanlış parça hâlâ yolda
	assert_eq(g.help_shown, 2)
	await _settled(g)
	assert_true(g.option_faded(w))
	assert_eq(g.ghost_cell(), Vector2i(2, 1), "yanlışın temizliği yeni ipucunu silmedi")

func test_solution_during_wrong_motion_finishes_once() -> void:
	var g: PuzzleGame = _rug(S4)
	g.choose(_wrong_index(g))
	g.show_help(3)
	await wait_until(func() -> bool: return results.size() == 1, 6.0)
	await wait_seconds(1.0)
	assert_eq(results.size(), 1)
	assert_true(g.is_seated())

func test_solution_seats_piece_and_praises_together() -> void:
	var g: PuzzleGame = _rug(S4)
	g.show_hint(2)
	await wait_until(func() -> bool: return results.size() == 1, 6.0)
	assert_true(g.is_seated())
	assert_true(results[0].helped)
	assert_eq(g.last_praise_id, "vo.ovgu.birlikte")

func test_helped_puzzle_is_not_clean() -> void:
	var g: PuzzleGame = _rug(S4)
	g.show_help(1)
	g.choose(g.correct_index())
	await wait_until(func() -> bool: return results.size() == 1, 4.0)
	assert_false(g.puzzle_clean())
	assert_eq(g.last_praise_id, "vo.ovgu.surec.3")

func test_nudge_once_after_twenty_idle_seconds() -> void:
	var g: PuzzleGame = _rug(S4)
	var n: Array[int] = [0]
	g.nudge_requested.connect(func() -> void: n[0] += 1)
	g._process(500.0)
	assert_eq(n[0], 0, "tek büyük kare en çok 1 sn sayılır")
	g.tap_hole()
	for i: int in 19:
		g._process(1.0)
	assert_eq(n[0], 1, "deliğe basış süreyi sıfırlamaz")
	for i: int in 30:
		g._process(1.0)
	assert_eq(n[0], 1)
	assert_false(g.help_used)

func test_attempt_resets_idle_time() -> void:
	var g: PuzzleGame = _rug(S4)
	var n: Array[int] = [0]
	g.nudge_requested.connect(func() -> void: n[0] += 1)
	for i: int in 15:
		g._process(1.0)
	g.choose(_wrong_index(g))
	await _settled(g)
	for i: int in 10:
		g._process(1.0)
	assert_eq(n[0], 0)

func test_demo_turn_glows_instead_of_nudging() -> void:
	var g: PuzzleGame = _rug(DEMO_BASE)
	g.demo_turn = true
	var n: Array[int] = [0]
	g.nudge_requested.connect(func() -> void: n[0] += 1)
	for i: int in 10:
		g._process(1.0)
	assert_eq(g.glow_target(), "option:1")
	assert_eq([n[0], g.help_used], [0, false])

# --- K6: aşağıdakiler kur kipi içindir ---

func test_build_hint_targets_first_open_attr() -> void:
	var g: PuzzleGame = _rug(S5)
	g.show_help(1)
	assert_eq(g.hint_lines(), PackedStringArray(["row:2"]))
	g.select("shape", 3)
	g.select("fill", 1)
	g.sew()
	await _settled(g)
	g.show_help(2)
	await _settled(g)
	assert_eq(g.hint_lines(), PackedStringArray(["col:2"]))
	assert_eq([g.ghost_attr(), g.ghost_cell()], ["fill", Vector2i(2, 2)])

func test_build_solution_selects_and_sews() -> void:
	var g: PuzzleGame = _rug(S5)
	g.show_help(3)
	await wait_until(func() -> bool: return results.size() == 1, 6.0)
	assert_eq([g.selected("shape"), g.selected("fill")], [3, 0])
	assert_true(results[0].helped)

func test_build_selection_does_not_reset_idle_time() -> void:
	var g: PuzzleGame = _rug(S5)
	var n: Array[int] = [0]
	g.nudge_requested.connect(func() -> void: n[0] += 1)
	for i: int in 15:
		g._process(1.0)
	g.select("shape", 5)
	for i: int in 5:
		g._process(1.0)
	assert_eq(n[0], 1)

func test_build_demo_turn_glows_next_control() -> void:
	var g: PuzzleGame = _rug(DEMO_BUILD)
	g.demo_turn = true
	for i: int in 10:
		g._process(1.0)
	assert_eq(g.glow_target(), "shape:0")
```

Satır 6'da kur testlerinin yerine bir test yazılır:

```gdscript
func test_two_attribute_pick_hint_shows_both() -> void:      # yalnız K6
	var g: PuzzleGame = _rug(S5_PICK)
	g.show_help(2)
	await _settled(g)
	assert_eq(g.hint_lines(), PackedStringArray(["row:2", "col:2"]))
	assert_eq([g.ghost_attr(), g.ghost_cell()], ["fill", Vector2i(2, 2)])
```

- [ ] **Step 2: Çalıştır** → yeni testler FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → `test_play_matrix_rug`, `test_play_slide_boat`, `test_puzzle_runner` PASS (taban değişikliği Kayık'ı etkilemez: Kayık `show_hint(1)` almaz).
- [ ] **Step 5: Commit** — `feat(bulmaca): Eksik Kilim ipuçları, çözüm ve dürtme`

---

## Görev 8: İki sözsüz gösterim (PR 3) — kur bölümü KAPI-1 satır 6'da yapılmaz

**Files:**
- Modify: `scenes/games/matrix_rug/matrix_rug.gd`
- Test: `tests/integration/test_play_matrix_rug.gd`

**Interfaces:** `play_demo(demo, time_scale)`, `watch_seconds(demo)`, `skip_demo()` (2. plan Görev 9'da imzalı). `play_demo` çağrıldığında oyun `demo["params"]` ile kurulmuştur; girdi baştan sona kapalıdır; hiçbir adım sese bağlı değildir. Kip `demo["params"]["mode"]`'dan okunur.

**Sabitler** (saniye; `time_scale` ile çarpılır):

| Sabit | Değer | Ne |
|---|---|---|
| `DEMO_LEAD_S` | 1.5 | Kilim görünür; seçenekler ya da palet soluk (`modulate.a = 0.45`) |
| `GHOST_S` + `GHOST_HOLD_S` | 1.0 + 0.5 | Bir soluk kopya hareketi (Görev 7) |
| `DEMO_MARK_S` | 0.8 | Bilge'nin işareti (`_bilge_mark`) öğeye süzülür; öğe tam renge döner |
| `DEMO_PRESS_S` | 0.1 | Öğe basılı görünür |
| `DEMO_TRY_S` | 1.1 | Yanlış parça gider, sallanır, döner (`0.4 + 0.4 + 0.3`); ses yok, parça solmaz |
| `FLY_S` | 0.6 | Parça deliğe uçar |
| `DEMO_FINAL_S` | 1.5 | Dikiş, onay işareti; duraklama (≥ 1 sn) |
| `DEMO_RESET_S` | 0.6 | Parça yerine döner, delik boşalır, kopyalar ve işaret silinir, her şey tam renk |
| `DEMO_PICK_HOLD_S` | 0.4 | Palet basışından sonra önizlemeye bakma |
| `DEMO_EMPH_S` | 1.0 | Vurgu (KAPI-1 satır 5 / 11) |
| `DEMO_SHOW_S` | 4.2 | Dolu kareyi kurma (KAPI-1 satır 7) |

**Taban gösterim (`DEMO_BASE`: üst satır iki dolu daire; alt satır içi boş üçgen ve delik; seçenekler yukarıdan aşağı dolu daire, içi boş üçgen, içi boş kare):**

| sn | Ekranda | Çocuk ne anlar |
|---|---|---|
| 0,0 | Kilim; delik kesik çizgili; seçenekler soluk. (Yönerge bu sırada okunur; akış onu beklemez.) | Bir parça eksik. |
| 1,5 | `ghost_moves`'un 1. hareketi: üst satırda soldaki dairenin soluk kopyası sağdakinin üstüne kayıp oturur; ikisi kabarır. | Bu ikisi aynı. |
| 3,0 | 2. hareket: alt satırda üçgenin soluk kopyası deliğe kayar ve **soluk kalır**. | Buraya da aynısı gelmeli. |
| 4,5 | İşaret `distractors[0]`'ın (dolu daire) üstüne gelir, basar; parça deliğe gidip sallanır ve döner. | Bu uymuyor; sallanma "olmadı" demek. |
| 6,5 | İşaret doğru seçeneğe (içi boş üçgen) geçer, basar. | |
| 7,4 | Parça deliğe uçar, soluk kopyanın üstüne oturur; dikiş, onay işareti. | Dokununca parça yerine dikiliyor. |
| 8,0–9,5 | Durulur. | |
| 9,5 | Her şey başa döner; seçenekler tam renk. | |
| 10,1 | Bitti. Çalıştırıcı "Hazır mısın? Başlıyoruz!" der (en çok 3 sn) ve girdiyi açar. | Sıra bende. |

`1.5 + 2 × (1.0 + 0.5) + (0.8 + 0.1 + 1.1) + (0.8 + 0.1 + 0.6 + 1.5) + 0.6 = 10.1` sn; girişle en çok 13,1 (sınır 15).

- **Vurgu (`params.emphasis`, KAPI-1 satır 5 ya da 11):** yanlış denemeden sonra, doğru seçeneğe gitmeden önce deliğin satırı çerçevelenir ve delikteki soluk kopya bir kez kabarır (`DEMO_EMPH_S`). Toplam 11,1; girişle 14,1.

**Kur gösterimi (`DEMO_BUILD`: satırlar üçgen, daire, yıldız; sütunlar düz, içi boş, çizgili; delik orta satırın sağında; cevap çizgili daire):**

| sn | Ekranda | Çocuk ne anlar |
|---|---|---|
| 0,0 | Kilim; önizleme boş çerçeve; palet soluk. | Bu sefer seçenek yok. |
| 1,5 | İşaret daire siluetine gelir, basar; önizlemede gri daire belirir. | Önce şekli seçiyorum. |
| 2,8 | İşaret çizgili hapa gelir, basar; önizleme çizgili daire olur, çerçevesi düzleşir, bir kez büyür. | Sonra içini. Parça hazır. |
| 4,1 | İşaret önizlemeye gelir, basar; parça deliğe uçar. | Parçaya dokununca dikiliyor. |
| 5,6–7,1 | Dikiş, onay işareti; durulur. | |
| 7,1 | Başa döner: seçimler kalkar, delik boşalır, palet tam renk. | |
| 7,7 | Bitti. | Sıra bende. |

`1.5 + 2 × (0.8 + 0.1 + 0.4) + (0.8 + 0.1 + 0.6 + 1.5) + 0.6 = 7.7` sn; girişle en çok 10,7.

- **Dolu kareyi kur (`params.show`, KAPI-1 satır 7; kâğıttaki gösterim):** baştaki beklemenin ardından işaret `show` hücresine gider ve hücre çerçevelenir (`0.8 + 0.2`); işaret o hücrenin şeklini, sonra dolgusunu seçer (`2 × (0.8 + 0.1 + 0.3)`); önizleme ile hücre birlikte iki kez kabarır (0.8), seçimler kalkar. Parça dikilmez. Sonra yukarıdaki akış. `+4.2` → 11,9; girişle 14,9.
- **Hareketi azalt** (iki gösterimde): işaret süzülmeden belirir; kopyalar ve parçalar kaymaz, hedefte belirir; sallanma yerine `draw_hatch`. Süreler değişmez.
- `skip_demo()`: süren bekleme hemen biter, tahta başlangıç durumuna döner, `play_demo` döner.

- [ ] **Step 1: Testleri yaz**

```gdscript
const DEMO: Dictionary = {"voice": "vo.bulmaca.matrix_rug.yonerge", "params": DEMO_BASE}
const DEMO_B: Dictionary = {"voice": "vo.bulmaca.matrix_rug.yonerge", "params": DEMO_BUILD}

func test_watch_seconds_base_and_limit() -> void:
	var g: PuzzleGame = _rug(DEMO_BASE)
	assert_almost_eq(g.watch_seconds(DEMO), 10.1, 0.001)
	assert_true(g.watch_seconds(DEMO) + 3.0 <= 15.0)

func test_base_demo_runs_without_sound_and_restores() -> void:
	var g: PuzzleGame = _rug(DEMO_BASE)
	fake.hold_lines = true
	await g.play_demo(DEMO, 0.0)
	assert_false(g.is_seated())
	for i: int in 3:
		assert_false(g.option_faded(i), "gösterimdeki yanlış deneme seçeneği soldurmaz")
	assert_eq([g.ghost_cell(), g.hint_lines().size(), g.wrong_count, g.help_used], [Vector2i(-1, -1), 0, 0, false])
	assert_eq(results.size(), 0, "gösterim turu bitirmez")
	assert_false(fake.sfx.has("sfx.correct"))
	assert_true(g._can_input())

func test_demo_blocks_input_and_skip_ends_it() -> void:
	var g: PuzzleGame = _rug(DEMO_BASE)
	g.play_demo(DEMO, 1.0)
	await wait_process_frames(2)
	g.choose(g.correct_index())
	assert_eq(answers.size(), 0)
	g.skip_demo()
	await wait_process_frames(2)
	assert_false(g.is_seated())
	assert_true(g._can_input())

func test_watch_seconds_build() -> void:                                # K6
	assert_almost_eq(_rug(DEMO_BUILD).watch_seconds(DEMO_B), 7.7, 0.001)

func test_build_demo_restores_selection() -> void:                      # K6
	var g: PuzzleGame = _rug(DEMO_BUILD)
	await g.play_demo(DEMO_B, 0.0)
	assert_eq([g.selected("shape"), g.selected("fill"), g.is_locked("shape"), g.is_seated()], [-1, -1, false, false])
	assert_eq([answers.size(), results.size()], [0, 0])
```

**KAPI-1'e bağlı testler** (ilgili bulgu varsa eklenir):

```gdscript
func test_watch_seconds_with_emphasis() -> void:                        # satır 5 / 11
	var d: Dictionary = DEMO.duplicate(true)
	d["params"]["emphasis"] = true
	assert_almost_eq(_rug(d["params"]).watch_seconds(d), 11.1, 0.001)

func test_watch_seconds_with_show() -> void:                            # satır 7
	var d: Dictionary = DEMO_B.duplicate(true)
	d["params"]["show"] = [0, 0]
	assert_almost_eq(_rug(d["params"]).watch_seconds(d), 11.9, 0.001)
	assert_true(11.9 + 3.0 <= 15.0)
```

- [ ] **Step 2: Çalıştır** → FAIL.
- [ ] **Step 3: Uygula.** `emphasis` ve `show` dalları yalnız ilgili KAPI-1 bulgusu varsa yazılır; yoksa `play_demo` bu alanları yok sayar.
- [ ] **Step 4: Çalıştır** → PASS.
- [ ] **Step 5: `tools/ui_screenshots.gd`'ye çekim ekle:** oyun tek başına bir `Control` içinde: `24_matrix_rug_pick` (`S4`), `24b_matrix_rug_hint2` (`S4`, `show_help(2)` sonrası), `24c_matrix_rug_build` (`S5`, doğru şekil ve yanlış dolguyla bir dikişten sonra).
- [ ] **Step 6: Tam paket, commit, PR** — `feat(bulmaca): Eksik Kilim gösterimleri`. PR 3 açıklamasına: üç ekran görüntüsü, iki eksik görsel anahtarı (yer tutucu notuyla), KAPI-1'den uygulanan satırlar.

---

## Görev 9: `PuzzleRunner`'da kipe göre gösterim (PR 4) — KAPI-1 satır 6'da 4. plana geçer

**Dal:** `feat/bulmaca-koyu-kilim-koy`

**Files:**
- Modify: `scenes/ui/puzzle_runner.gd`
- Test: `tests/integration/test_puzzle_runner_rug.gd`

**Interfaces:**
- Consumes: `Progress.next_puzzle(...)["demo"]`, `ContentDB.puzzle_demo(game, mode)` (Görev 2); `mark_puzzle_demo`, `puzzle_demo_seen`.
- Produces: `func watch_mode() -> String` (süren ya da son izlemenin kipi; test ve hata ayıklama için).

**İlke (2. planın R-11 kuralı, kipten bağımsız):** gösterim turu bulmaca değildir. Mandala asılmaz, `note_puzzle`'a yazılmaz, `played`'i artırmaz; çocuk gösterim tahtasını **kendisi bitirince** o kip "görüldü" olur; ev düğmesi ya da süreyle zorlanan çözüm "görüldü" yazmaz ve gösterim bir sonraki sefer yeniden oynar.

**Kurallar:**
- **Gösterim turu ihtiyaç anında kuyruğa girer.** `_prepare_round(pos)` bulmaca turunda `next_puzzle` sonucunu aldıktan sonra: `mode = sonuç["demo"]`; `mode != PuzzleConfig.DEMO_BASE`, `not progress.puzzle_demo_seen(pid, game, mode)` ve `content.puzzle_demo(game, mode)` boş değilse, kuyruğun `pos` konumuna `{"index": _queue.size(), "retry": false, "round": {"template": game, "demo": true, "demo_mode": mode, "voice": demo.voice, "params": demo.params}}` **eklenir** ve `true` dönülür; bulmaca yuvası doldurulmadan bir sıra kayar, gösterim bitince aynı `next_puzzle` yeniden istenir. Taban `_advance`, `_update_dots()`'u kancadan **önce** çağırdığı için `_prepare_round` turu ekledikten sonra `_update_dots()`'u bir kez daha çağırır (yoksa ip, gösterim sırasında "şimdiki" halkasıyla kalır). Böylece basamak bir ziyaretin ortasında 4'ten 5'e çıkarsa (üçüncü temiz bulmacanın ardından) kur gösterimi **hemen sonraki bulmacadan önce** oynar; ziyaret yine 3 bulmacadır.
- `start_puzzles`'ın başa koyduğu taban gösterim turu `"demo_mode": "base"` taşır. İçe aktarılmış bir kayıtta basamak 5 ve gösterim listesi boşsa önce taban, ardından kur gösterimi oynar.
- **`_update_dots()`** (2. planın gövdesinin yerine): `done` = `_pos`'tan önceki gösterim **olmayan** tur sayısı; `current` = geçerli tur gösterim değilse `done`, gösterimse `-1`; `total = 3`. Mandal ipi yalnız `geçerli tur gösterim ve done == 0` iken gizlidir: ziyaretin başındaki gösterimde ip yoktur; ortadaki gösterimde ip görünür kalır, asılı parçalar durur, "şimdiki" halkası yoktur.
- **`_introduce_round` gösterim dalı:** yönerge, kip `"base"` ise ya da bu açılışta bu oyun için henüz okunmadıysa (`app.puzzle_intro_said`) okunur; ziyaretin ortasındaki kur gösteriminde **yeniden okunmaz**. İzleme `_watch(gen, demo)` ile o turun gösterimini oynatır (2. planın `_watch(gen)`'i ikinci parametre alır). Sonrası aynıdır: `DEMO_TURN`, "Hazır mısın? Başlıyoruz!", girdi açılır. İpucu düğmesi iki gösterim durumunda da gizlidir.
- **`rewatch()`** geçerli turun kipini izletir: gösterim turunda o tur; bulmaca turunda bulmacanın `demo` kipi (kur bulmacasında kur gösterimi).
- **`_on_round_recorded`:** gösterim turunda `_forced_by_limit` değilse `progress.mark_puzzle_demo(pid, game, demo_mode)`.
- **Süre:** 2. plan Görev 14'ün kuralları kipten bağımsız işler: izlerken süre dolarsa izleme kesilir ve set kapanır; çocuğun gösterim sırasında dolarsa 60 sn ek süre, sonra zorla çözüm (kayda ve gösterim listesine yazılmaz); `_time_up` iken `_prepare_round` zaten seti kapattığı için süre dolduktan sonra yeni gösterim **eklenmez**.
- **Bilinen sınır (değiştirilmez):** uyarılı sette gösterim son bulmacanın önüne eklenirse "Son soru, sonra dinleniyoruz." gösterimden önce okunur (taban sınıf satırı kuyruğa eklemeden önce söyler). Ender bir birleşimdir; satır yine bir kez okunur ve set kapanır.

- [ ] **Step 1: Testleri yaz.** Kurulum `tests/integration/test_puzzle_runner.gd`'deki gibidir (`SAVE_DIR = "user://puzzle_runner_rug_test"`, `_db.load_puzzles("res://content/puzzles")`, `AppState.puzzle_intro_said.clear()`, `_set_remaining` yardımcısı `test_break_flow.gd`'den).

```gdscript
const GAME: String = "matrix_rug"
const INSTR: String = "vo.bulmaca.matrix_rug.yonerge"

func _start(grade: int, record: Dictionary) -> void:
	_pid = _progress.create_profile("av.kedi", "Test", grade)
	(_save.data["profiles"][0] as Dictionary)["puzzles"] = {GAME: record}
	_runner = (load("res://scenes/ui/puzzle_runner.tscn") as PackedScene).instantiate() as Control
	_runner.narrator = _fake
	_runner.audio = _fake
	_runner.progress = _progress
	_runner.content = _db
	_runner.session_timer = _timer
	_runner.step_delay = 0.0
	_runner.demo_time_scale = 0.0
	_runner.outro_time_scale = 0.0
	_runner.puzzles_finished.connect(func(s: Dictionary) -> void: _summary = s)
	add_child_autofree(_runner)
	_runner.start_puzzles(_pid, GAME, 7)
	await wait_until(func() -> bool: return _playable() or _summary.size() > 0, 8.0)

func _rec(step: int, recent: Array, demo: Array) -> Dictionary:
	return {"step": step, "recent": recent, "last_day": 0, "demo": demo, "seen": []}

func _playable() -> bool:
	return _runner.current_game() != null and _runner.current_game()._can_input()

func _solve() -> void:
	var idx: int = _runner.current_round_index()
	_runner.current_game().call("_debug_solve")
	await wait_until(func() -> bool: return (_runner.current_round_index() != idx and _playable()) or _summary.size() > 0, 10.0)

func test_build_demo_inserted_when_step_reaches_five() -> void:
	await _start(1, _rec(4, [1, 1], ["base"]))
	assert_eq(_runner.round_count(), 3)
	await _solve()                                  # üçüncü temiz: basamak 5
	assert_eq(_runner.round_count(), 4, "gösterim turu kuyruğa girdi")
	assert_eq(_runner.phase(), _runner.Phase.DEMO_TURN)
	assert_eq(_runner.current_game().call("mode"), "build")
	assert_eq(_runner.watch_mode(), "build")
	assert_true(_runner.peg_line().visible, "ziyaretin ortasında ip görünür kalır")
	assert_eq(_runner.peg_line().call("done_count"), 1)
	assert_false(_runner.hint_button().visible)
	assert_eq(_fake.said.count(INSTR), 1, "ortadaki gösterimde yönerge yinelenmez")
	assert_false(_progress.puzzle_demo_seen(_pid, GAME, "build"))
	await _solve()                                  # çocuk gösterim tahtasını bitirir
	assert_true(_progress.puzzle_demo_seen(_pid, GAME, "build"))
	assert_eq([_runner.played_count(), _runner.peg_line().call("done_count")], [1, 1], "gösterim sayılmaz")
	assert_eq(_progress.puzzle_record(_pid, GAME)["seen"].size(), 1)
	for i: int in 2:
		await _solve()
	assert_eq(_summary, {"game": GAME, "time_up": false, "soft": false, "played": 3})
	assert_eq(_progress.puzzle_record(_pid, GAME)["seen"], ["s4.p01#0", "s5.p01#0", "s5.p02#0"])

func test_build_demo_at_visit_start_hides_peg_line() -> void:
	await _start(1, _rec(5, [], ["base"]))
	assert_eq([_runner.round_count(), _runner.phase()], [4, _runner.Phase.DEMO_TURN])
	assert_false(_runner.peg_line().visible)
	assert_eq(_fake.said.count(INSTR), 1, "bu açılışta ilk kez: yönerge gösterimle okunur")
	await _solve()
	assert_true(_runner.peg_line().visible)
	assert_eq(_runner.phase(), _runner.Phase.PLAYING)

func test_build_demo_not_repeated_once_seen() -> void:
	await _start(1, _rec(5, [], ["base", "build"]))
	assert_eq([_runner.round_count(), _runner.phase()], [3, _runner.Phase.PLAYING])

func test_step_below_five_never_shows_build_demo() -> void:
	await _start(1, _rec(4, [], ["base"]))
	for i: int in 2:
		await _solve()
	assert_eq(_runner.round_count(), 3)

func test_empty_demo_list_at_step_five_plays_both() -> void:
	await _start(1, _rec(5, [], []))
	assert_eq(_runner.current_game().call("mode"), "pick")
	await _solve()
	assert_eq(_progress.puzzle_record(_pid, GAME)["demo"], ["base"])
	assert_eq([_runner.phase(), _runner.current_game().call("mode")], [_runner.Phase.DEMO_TURN, "build"])
	await _solve()
	assert_eq(_progress.puzzle_record(_pid, GAME)["demo"], ["base", "build"])
	assert_eq(_runner.round_count(), 5)

func test_forced_build_demo_not_marked() -> void:
	await _start(1, _rec(5, [], ["base"]))
	_timer.limit_reached.emit()
	for i: int in 60:
		_runner._tick_grace(1.0)
	await wait_until(func() -> bool: return _summary.size() > 0, 12.0)
	assert_eq(_summary, {"game": GAME, "time_up": true, "soft": false, "played": 0})
	assert_false(_progress.puzzle_demo_seen(_pid, GAME, "build"), "zorlanan gösterim görülmüş sayılmaz")

func test_home_during_build_demo_keeps_unseen() -> void:
	await _start(1, _rec(5, [], ["base"]))
	_runner.get_node("TopBar/HomeButton").pressed.emit()
	assert_false(_progress.puzzle_demo_seen(_pid, GAME, "build"))
	assert_eq(_progress.puzzle_record(_pid, GAME)["seen"], [])

func test_no_demo_inserted_after_time_is_up() -> void:
	await _start(1, _rec(4, [1, 1], ["base"]))
	_timer.limit_reached.emit()
	await _solve()                                  # ek sürede bitirir; basamak 5 olur
	assert_eq(_summary, {"game": GAME, "time_up": true, "soft": false, "played": 1})
	assert_eq(_runner.round_count(), 3, "süre dolduktan sonra gösterim eklenmez")

func test_rewatch_plays_mode_of_current_puzzle() -> void:
	await _start(1, _rec(5, [], ["base", "build"]))
	_runner.demo_time_scale = 1.0
	_runner.rewatch()
	await wait_process_frames(2)
	assert_true(_runner.is_watching())
	assert_eq(_runner.watch_mode(), "build")
```

- [ ] **Step 2: Çalıştır** (`-gselect=test_puzzle_runner_rug`) → FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → `test_puzzle_runner_rug`, `test_puzzle_runner`, `test_puzzle_limit` PASS (Kayık'ın `test_demo_round_not_on_peg_line` testi yeni `_update_dots` ile değişmeden geçer).
- [ ] **Step 5: Commit** — `feat(bulmaca): gösterim turu kipe göre ve ihtiyaç anında`

---

## Görev 10: Ziyaret: yanlış akışı, mandal parçası, kapanış, koy yuvası (PR 4)

**Files:**
- Modify: `scenes/components/peg_line.gd`, `scenes/ui/puzzle_outro.gd`, `scenes/ui/puzzle_runner.gd`, `scenes/ui/puzzle_cove.gd`, `tools/ui_screenshots.gd`, `docs/qa-checklist.md`, `tests/integration/test_puzzle_cove.gd`
- Test: `tests/integration/test_puzzle_runner_rug.gd`, `tests/integration/test_puzzle_cove.gd`, `tests/integration/test_puzzle_runner.gd` (iki kapanış testi eklenir)

**Interfaces (Produces):**

```gdscript
# peg_line.gd
func set_token(kind: String) -> void          # "boat" (varsayılan) | "rug"
func token() -> String

# puzzle_outro.gd
var game: String = "slide_boat"               # play'den önce atanır
const RUG_SIZE: Vector2 = Vector2(300, 300)
const RUG_POS: Array[Vector2] = [Vector2(330, 560), Vector2(810, 560), Vector2(1290, 560)]
const RUG_ROLL_S: float = 0.8                 # kilimler 0.0, 0.8, 1.6. saniyede serilir
const CAT_SIZE: Vector2 = Vector2(160, 160)
const CAT_REST: Vector2 = Vector2(880, 600)   # ortadaki kilimin üstü
const CAT_WALK_S: float = 0.7                 # WAVE_AT_S'de (2.4) yürümeye başlar
const CAT_CURL_S: float = 0.3

# puzzle_runner.gd
const PEG_TOKEN: Dictionary = {"slide_boat": "boat", "matrix_rug": "rug"}

# puzzle_cove.gd
SLOTS["matrix_rug"] = Vector2(770, 630);  SLOT_FIGURE["matrix_rug"] = "item.bulmaca.koy_kilim"
```

**Kurallar:**
- **Yanlış akışı** (yeni kod yok; 2. planın çalıştırıcısı ve Görev 7'nin `help_shown`'u ile): 1. yanlış → Bilge düşünür, `sfx.wrong`, "tekrar dene" satırı; **yönerge yinelenmez** (`PuzzleRunner._first_wrong`). 2. yanlış → ipucu satırı, yardım düzeyi `PuzzleHelp.after_wrong` ile en az 1, oyun o düzeyi gösterir. 3. yanlış → çözüm satırı, parça kendisi oturur; bulmaca yeniden sorulmaz, basamak bir iner. 3 seçenekli basamaklarda (1–2) yanlışlar solduğu için üçüncü dokunuş zorunlu olarak doğrudur; çözüme yalnız düğmeyle ya da süreyle varılır. Bu görev akışı kilimle sınar.
- **Mandal parçası:** `"rug"` iken biten bulmaca mandala asılı küçük kilimdir (40×52 dikdörtgen, `ClayStyle.EMBER`, ortasında `ClayStyle.IVORY` baklava, altında üç saçak çizgisi). Çalıştırıcı `start_puzzles`'ta `peg_line().set_token(PEG_TOKEN.get(game, "boat"))` çağırır.
- **Kapanış (`game == "matrix_rug"`; süreler 2. plan Görev 12'deki `OUTRO_S = 3.5`, `REST_S = 2.0` ile aynı):** zemin, ekranın altında `Rect2(0, 520, 1920, 560)` `ClayStyle.SAND` bandıdır (oda). Üç kilim `RUG_POS`'ta, her biri 2×2 hücreli (150 px) ve deliksiz; `RUG_ROLL_S`'de üstten aşağı serilir (`scale.y` 0 → 1, üst kenar sabit), her serilişin sonunda `sfx.toy_wood`. Desenler sabittir (sahne her seferinde aynıdır): sırasıyla `{"shape": [[0, 0], [2, 2]], "fill": [[0, 0], [1, 1]]}` palet 0, `{"shape": [[3, 4], [3, 4]], "fill": 2}` palet 1, `{"shape": 5, "fill": [[0, 1], [0, 1]]}` palet 2 (`count 1`, `turn 0`). `WAVE_AT_S`'de `item.hayvan.kedi` (160×160) soldan (`x = -200`) `CAT_REST`'e `CAT_WALK_S`'de yürür, sonra `CAT_CURL_S`'de kıvrılır (`rotation` −10°, `scale` `(1.0, 0.85)`) ve `sfx.toy_bell` çalar. `2.4 + 0.7 + 0.3 = 3.4 ≤ 3.5`.
- Dokunma, dinlenme, bir kez yeniden oynatma ve hareketi azalt davranışı 2. plandaki gibidir (hareketi azalt: üç kilim serili, kedi kıvrık, `sfx.toy_bell` bir kez). Çalıştırıcı kapanıştan önce `outro.set("game", _game_id)` atar. Bilge'nin satırı aynıdır: `vo.bilge.istek.oldu` ("Ne güzel oldu!").
- **Koy yuvası:** `(770, 630)`. Figür dokusu yoksa kodla: 2×2 küçük kilim (hücre 110 px, `RugArt.draw_cell`, dolu daire / dolu daire / içi boş üçgen), sağ alt karesi kesik çizgili boş; `AssetImage`'ın yazılı yer tutucusu kullanılmaz. Dokununca `vo.bulmaca.matrix_rug.ad` okunur ve oyun açılır (2. planın `tap_game`'i).
- 2. planın `test_cove_shows_only_loaded_games_without_labels` testindeki `assert_eq(cove.slot_button("matrix_rug"), null)` satırı `"memory_homes"` olur; Görev 3'te eklenen `test_cove_skips_loaded_game_without_slot` silinir.

- [ ] **Step 1: Testleri yaz**

```gdscript
# tests/integration/test_puzzle_runner_rug.gd (devam)
func _wrong() -> void:
	_runner.current_game().call("_debug_answer", false)
	await wait_process_frames(1)
	await wait_until(func() -> bool: return not _runner.is_feedback_busy(), 6.0)

func _said_any(ids: Array[String]) -> bool:
	for id: String in ids:
		if _fake.said.has(id):
			return true
	return false

func test_first_visit_shows_base_demo_then_three_rugs() -> void:
	await _start(1, _rec(1, [], []))
	assert_eq([_runner.round_count(), _runner.phase()], [4, _runner.Phase.DEMO_TURN])
	assert_eq(_runner.peg_line().call("token"), "rug")
	for i: int in 4:
		await _solve()
	assert_eq(_summary, {"game": GAME, "time_up": false, "soft": false, "played": 3})
	assert_eq(int(_progress.puzzle_record(_pid, GAME)["step"]), 2, "üç temiz kilim basamağı artırır")
	assert_eq(_fake.said.count(INSTR), 1)

func test_wrong_flow_retry_hint_solution() -> void:
	await _start(1, _rec(3, [], ["base"]))
	var g: MiniGame = _runner.current_game()
	await _wrong()
	assert_true(_said_any(["vo.genel.tekrar_dene_1", "vo.genel.tekrar_dene_2", "vo.genel.tekrar_dene_3"]))
	assert_eq(_fake.said.count(INSTR), 1, "ilk yanlışta yönerge yinelenmez")
	assert_eq(_runner.help_level(), 0)
	await _wrong()
	assert_eq(_runner.help_level(), 1)
	assert_true(_said_any(["vo.genel.ipucu", "vo.genel.ipucu.kisa"]))
	assert_true(g.call("hint_lines").size() >= 1, "ipucu 1 görünür")
	var idx: int = _runner.current_round_index()
	g.call("_debug_answer", false)
	await wait_until(func() -> bool: return _runner.current_round_index() != idx and _playable(), 10.0)
	assert_true(_said_any(["vo.genel.cozum", "vo.genel.cozum.kisa"]))
	var r: Dictionary = _progress.puzzle_record(_pid, GAME)
	assert_eq([int(r["step"]), r["recent"], r["seen"]], [2, [], ["s3.p01#0"]], "çözüm gösterildi: bir basamak iner, bulmaca yeniden sorulmaz")
	assert_eq(_runner.round_count(), 3)

func test_button_level_two_then_second_wrong_keeps_level_two() -> void:
	await _start(1, _rec(3, [], ["base"]))
	var g: MiniGame = _runner.current_game()
	for i: int in 2:
		_runner.hint_button().pressed.emit()
		await wait_until(func() -> bool: return not _runner.is_feedback_busy() and g._can_input(), 6.0)
	assert_eq(_runner.help_level(), 2)
	await _wrong()
	await _wrong()
	await wait_until(func() -> bool: return g._can_input(), 6.0)
	assert_eq(_runner.help_level(), 2)
	assert_ne(g.call("ghost_cell"), Vector2i(-1, -1), "2. yanlışta 2. düzey yeniden gösterildi")

func test_three_option_step_ends_without_solution() -> void:
	await _start(1, _rec(1, [], ["base"]))
	await _wrong()
	await _wrong()
	await _solve()
	assert_false(_said_any(["vo.genel.cozum", "vo.genel.cozum.kisa"]))
	assert_eq(_progress.puzzle_record(_pid, GAME)["recent"], [0])

func test_rug_set_leaves_lesson_progress_untouched() -> void:
	await _start(1, _rec(1, [], ["base"]))
	var before: Dictionary = (_save.data["profiles"][0] as Dictionary).duplicate(true)
	for i: int in 3:
		await _solve()
	var after: Dictionary = (_save.data["profiles"][0] as Dictionary).duplicate(true)
	for k: String in ["nodes", "outcomes", "stickers", "sticker_days", "decor", "decor_count", "bilge_turns"]:
		assert_eq(after[k], before[k], k)

func test_rug_layout_clear_of_bilge_and_buttons_all_ratios() -> void:
	await _start(1, _rec(3, [], ["base"]))
	var g: MiniGame = _runner.current_game()
	for view: Vector2 in [Vector2(1920, 1080), Vector2(2400, 1080), Vector2(1920, 1440)]:
		_runner.size = view
		await wait_process_frames(2)
		var origin: Vector2 = (_runner.get_node("Host/GameArea") as Control).get_global_rect().position
		var parts: Array[Rect2] = [Rect2(origin + (g.call("rug_rect") as Rect2).position, (g.call("rug_rect") as Rect2).size)]
		for i: int in int(g.call("option_count")):
			parts.append(Rect2(origin + (g.call("option_rect", i) as Rect2).position, Vector2(210, 210)))
		var blockers: Array[Rect2] = [_runner.hint_button().get_global_rect(), (_runner.get_node("Bilge") as Control).get_global_rect(),
			(_runner.get_node("TopBar/HomeButton") as Control).get_global_rect(), (_runner.get_node("TopBar/ReplayButton") as Control).get_global_rect(),
			_runner.peg_line().get_global_rect()]
		for part: Rect2 in parts:
			assert_true(Rect2(Vector2.ZERO, view).encloses(part), "ekranda: %s" % view)
			for b: Rect2 in blockers:
				assert_false(part.intersects(b), "çakışma: %s" % view)
```

Aynı yerleşim testi kur kipi için de yazılır (K6; `_rec(5, [], ["base", "build"])`, parçalar: kilim, `preview_rect`, üç `palette_rect("shape", i)`, üç `palette_rect("fill", i)`).

```gdscript
# tests/integration/test_puzzle_runner.gd (2. planın _outro yardımcısıyla)
func test_peg_line_rug_token() -> void:
	var peg: Control = load("res://scenes/components/peg_line.gd").new()
	add_child_autofree(peg)
	assert_eq(peg.call("token"), "boat")
	peg.call("set_token", "rug")
	assert_eq(peg.call("token"), "rug")

func test_rug_outro_lays_three_rugs_and_cat() -> void:
	var o: Control = _outro()
	o.set("game", "matrix_rug")
	o.call("play", 0.05, true)
	assert_eq(o.find_children("Rug*", "", true, false).size(), 3)
	assert_not_null(o.find_child("Cat", true, false))
	assert_eq(o.find_children("Boat*", "", true, false).size(), 0, "kilim kapanışında kayık yok")
	assert_eq(_fake.sfx.count("sfx.toy_bell"), 1)
	assert_false(o.call("is_playing"), "hareketi azalt: bitmiş hâl durağan")
```

```gdscript
# tests/integration/test_puzzle_cove.gd
func test_rug_slot_position_and_figure_without_label() -> void:
	var cove: Control = _open()
	var slot: Button = cove.slot_button("matrix_rug")
	assert_not_null(slot)
	assert_eq(slot.size, Vector2(420, 380))
	var boat: Rect2 = cove.slot_button("slide_boat").get_global_rect()
	assert_eq(slot.get_global_rect().position - boat.position, Vector2(770, 630) - Vector2(1230, 190))
	assert_eq(slot.find_children("PlaceholderLabel", "Label", true, false).size(), 0, "anahtar adı yazan yer tutucu yok")

func test_tap_rug_says_name_then_opens_puzzle() -> void:
	var cove: Control = _open()
	_progress.mark_puzzle_demo(_app.profile_id, "matrix_rug", "base")
	cove.tap_game("matrix_rug")
	await wait_until(func() -> bool: return _app.current_scene_name() == "puzzle", 4.0)
	assert_eq(_fake.said.count("vo.bulmaca.matrix_rug.ad"), 1)
	await wait_until(func() -> bool: return (_screen() as Control).current_game() != null, 6.0)
	assert_eq((_screen() as Control).current_game().call("mode"), "pick")
```

- [ ] **Step 2: Çalıştır** → FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → `test_puzzle_runner_rug`, `test_puzzle_runner`, `test_puzzle_limit`, `test_puzzle_cove`, `test_map_cove` PASS.
- [ ] **Step 5: `tools/ui_screenshots.gd`'ye çekim ekle** (`25_puzzle_runner_rug`: ikinci kilim, bir mandal parçası asılı; `25b_puzzle_outro_rug`); `23_puzzle_cove` yeniden çekilir (iki yuva). Eksik asset raporu: iki yeni görsel anahtarı listede, başka artış yok.
- [ ] **Step 6: `docs/qa-checklist.md`'nin "Bulmaca Koyu (geliştirme derlemesi)" başlığına ekle:** koy → Eksik Kilim → gösterim → üç kilim → kapanış → koy; yanlış parçanın sallanıp solması; ipucu düğmesiyle 1. ve 2. düzey, 3. basışta çözüm; **1. sınıf profili ve medya sesi kapalıyken** gösterimden kapanışa yetişkinsiz oynanması; Hareketi azalt açıkken çapraz örtü, dikiş ve durağan kapanış; (K6 değilse) profil kaydında basamak 5 yapılarak kur gösterimi, yarım doğru dikişte kilit, ev düğmesiyle çıkınca gösterimin yeniden gelmesi; yayın derlemesinde koyun görünmemesi.
- [ ] **Step 7: Tam paket, commit, PR** — `feat(bulmaca): Eksik Kilim koyda (mandal parçası, kapanış, yuva)`. PR 4 açıklamasına: üç ekran görüntüsü, eksik görsel notu, tam paket sonucu.

---

## 4. plana verilenler

4. plan (`b3b-evler-veli`) 2. planın "Sonraki planlara verilenler" bölümünü ve aşağıdaki **değişen ya da yeni** arayüzleri kullanır.

**Değişen:**

```gdscript
# ContentDB — ikinci parametre eklendi; eski çağrılar aynı çalışır
func puzzle_demo(game: String, mode: String = "base") -> Dictionary

# Progress.next_puzzle — sonuca "demo" anahtarı eklendi
# {"key", "id", "step", "variant", "voice", "params", "demo"}

# PuzzleGame — tek yardım düzeyi tabanda tutulur
var help_shown: int          # show_help ile yükselir, step_done ile sıfırlanır
# show_hint(1) artık show_help(clampi(help_shown, 1, 2)) çağırır

# PuzzleRunner
func watch_mode() -> String
# _watch(gen, demo): ikinci parametre o turun gösterim sözlüğü
# _update_dots(): gösterim olmayan turları sayar; gösterim turu kuyruğun herhangi bir yerinde olabilir
# _prepare_round(pos): bulmacanın demo kipi görülmediyse gösterim turunu kuyruğa ekler
const PEG_TOKEN: Dictionary  # oyun -> mandal parçası; memory_homes kendi parçasını ekler

# PegLine
func set_token(kind: String) -> void;  func token() -> String      # yeni tür: peg_line.gd'ye çizimi eklenir

# PuzzleOutro
var game: String             # play'den önce atanır; yeni oyun kendi sahnesini ekler (sabah, hayvanlar kapıda)
```

**İçerik dosyası:** `demos` (kip → `{"voice", "params"}`) ve bulmacada `demo` (kip adı) isteğe bağlı alanlardır; doğrulama Görev 2'dedir. Kim Nerede? yer değiştirme için kip adı olarak `"swap"` kullanır: `demos.swap` yazar, 5. ve 6. basamağın bulmacalarına `"demo": "swap"` koyar; çalıştırıcıda ek iş gerekmez. Oyuna özgü gösterim ekleri `params`'ın içinde durur ve çekirdeğin `validate_demo`'su denetler.

**KAPI-1 satır 6 tetiklendiyse** Görev 2 ve Görev 9 bu planda yapılmamıştır; 4. plan ikisini bu dosyadaki metinleriyle ilk işi olarak uygular (testlerdeki oyun `memory_homes`, kip `"swap"` olur).

**Sabitler:** `PuzzleConfig.GAMES = ["slide_boat", "matrix_rug"]`, `VARIANTS["matrix_rug"] = 6`; `PuzzleValidator.CORES["matrix_rug"]`. Koy yuvası `(770, 630)` doludur; `memory_homes` `(310, 190)`'a gelir ve `test_cove_shows_only_loaded_games_without_labels` içindeki `null` beklentisi o zaman kalkar.

**Ses:** `tts_only` satır sayısı 7; kalan bütçe 3 (`vo.bulmaca.memory_homes.ad`, `.yonerge`, `.soru`), tavan 12. Kilimde kullanılan kayıtlar: `vo.ovgu.pattern.1`, `vo.ovgu.surec.3`, `vo.ovgu.birlikte`, `vo.genel.ipucu`, `vo.genel.cozum`, `vo.genel.tekrar_dene_1..3`, `vo.genel.hazir_misin`, `vo.bilge.istek.oldu`.

**Görsel:** parti 110'a bu plandan iki anahtar girer: `item.bulmaca.koy_kilim`, `item.bulmaca.dokuma`. Desenler kodla çizilir; parti 110'da kilim deseni istenmez.

**4. plana bırakılanlar:** Kim Nerede?'de çözümün yalnız soruyu çözmesi (`solves_per_step`); veli paneli, gizlilik metni, `PILOT_READY`; kilim yönergesinin kaydı kararı (KAPI-1 satır 5 tetiklendiyse Emrah'ın yanıtı); B4'te bakılacaklar listesine: damla ve yaprağın yönü küçük telefonda okunuyor mu, kur kipinde çocuk önizlemeye dokunmayı buluyor mu.

---

## Self-Review (yazım sonrası denetim)

1. **Spec kapsamı:** §5.1 Eksik Kilim (basamaklar, nitelikler, 3/4 seçenek, kur kipi, bağımsızlık, benzerlik kuralı, ipuçları, temiz) → Görev 1, 5, 6, 7; §4.4 (tek yardım düzeyi, dürtme, boşa giden dokunuş, görsel ikiz, yönerge yinelenmez) → Görev 5, 7, 10; §4.5 (iki gösterim, yeniden izleme, sayılmama) → Görev 8, 9; §4.3 (mandal, kapanış) → Görev 10; §4.2 (yuva) → Görev 10; §6 (türev) → Görev 1, 3; §8.1–§8.2 (üretici, doğrulama, tek sayfa) → Görev 2, 3, 4; §8.4 (`demo` listesi) → Görev 9; §8.6 (görsel anahtarları) → "Görsel anahtarları"; §8.8 (2 satır) → Görev 3. Bu planda olmayanlar "4. plana verilenler"in son maddesindedir.
2. **Adım taraması:** "sonra belirlenir" türü adım yok. Koşullu her adım bir KAPI-1 satırına bağlıdır ve satır 6'nın bütün etkisi tek bölümde yazılıdır.
3. **Ad ve imza tutarlılığı:** `MatrixRug.hole` her yerde `Vector2i(sütun, satır)`; `hint_lines`, `ghost_moves`, `check_build` çekirdekte, `hint_lines()`, `ghost_cell()`, `ghost_attr()` sahnede aynı adla geçer; `select` / `selected` / `is_locked` / `sew` Görev 6, 7, 8'de aynıdır; `puzzle_demo(game, mode)` ve `next_puzzle()["demo"]` Görev 2'de tanımlanır, Görev 9'da tüketilir; `set_token` / `PEG_TOKEN` Görev 10'da tanımlanır ve aynı görevde sınanır.
4. **Zincir:** Görev 2 kilim içeriği olmadan Kayık dosyasıyla sınanır; Görev 4'ün çizim modülü Görev 5'ten önce gelir (denetim sayfası içerik PR'ında durabilsin diye); Görev 3 ile Görev 10 arasında kilim dosyası yüklü ama yuvası yoktur, bunu `test_cove_skips_loaded_game_without_slot` korur.
5. **Review Focus testleri:** beş arıza durumunun testleri sahibi olan görevlerde adıyla yazılıdır (Görev 1, 2, 3, 5, 6, 7, 9, 10).
6. **Oran:** ortak kurallar (çalıştırıcı durumları, süre sınırı, koy, kayıt) yinelenmedi; 2. planın görev numarasına başvuruldu.
