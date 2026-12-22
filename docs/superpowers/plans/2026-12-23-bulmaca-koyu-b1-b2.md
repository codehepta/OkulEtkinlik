# Bulmaca Koyu B1–B2: Kâğıt Denemesi, Koy ve Kayık Yolu — Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Üç oyunun kuralını kâğıtta deneyecek paketi hazırlamak; deneme olumluysa Bulmaca Koyu'nu Kayık Yolu ile baştan sona oynanır hâle getirmek.

**Architecture:** Önce ders çalıştırıcısından davranışı değiştirmeyen kancalar ayrılır; `puzzle_runner.gd` onu genişletir. Basamak kuralı, bulmaca seçimi ve kayık çözücüsü `scripts/core/` altında sahnesizdir. Bulmacalar aynı çözücüyü kullanan bir araçla üretilip JSON olarak saklanır.

**Tech Stack:** Godot 4.7, statik tipli GDScript, GUT.

**Spec:** `docs/superpowers/specs/2026-12-22-bulmaca-koyu-design.md` (revizyon 3).

**Kapsam:** Eksik Kilim, Kim Nerede? ve veli paneli (B3) ayrı plandadır; kuralları B1'in sonucuna göre değişebileceği için şimdi yazılmaz.

## Sıra, dallar ve kapılar

| Bölüm | Görevler | Dal ve PR | Başlama koşulu |
|---|---|---|---|
| Kâğıt denemesi | 1 | `feat/bulmaca-koyu-kagit` | Plan onayı |
| **KAPI** | — | — | **Emrah B0 gözlemini ve B1 denemesini yapar, sonucu bildirir. Görev 2'ye ondan önce geçilmez.** |
| Çalıştırıcı | 2 | `refactor/tur-calistirici` | Kapı olumlu |
| Çekirdek | 3–6 | `feat/bulmaca-koyu-cekirdek` | Görev 2 birleşti |
| Oyun | 7–11 | `feat/bulmaca-koyu-kayik` | Çekirdek birleşti |

Dallar `main`'den açılır. PR'ları Emrah birleştirir. Her PR'dan önce tam test paketi yerelde çalışır ve sonuç PR'a yazılır.

## Global Constraints

- **Yeni konuşma kaydı üretilmez.** Eldeki kayıtlar kullanılır; kalan satırlar `"tts_only": true` ile yalnızca metindir. Müzik ve efekt serbesttir ama bu planda mevcut dosyalar kullanılır.
- Görsel üretilmez; Görev 11 yalnızca parti dosyasını yazar. Üretim Emrah'ın açık onayıyla başlar, onaysız görsel `assets/`'e girmez.
- Süre baskısı, sayaç, puan, seviye, yıldız, çıkartma, "yeni" işareti ve karşılaştırma yoktur. Hamle sayısı ve basamak çocuğa ya da veliye gösterilmez.
- Bulmaca dosyalarında `outcomes` alanı hatadır. Yıldız, ustalık, çıkartma, yapı ve süs kayıtlarına yazılmaz.
- Ağ isteği yoktur. Oyun sırasında bulmaca uydurulmaz.
- Ekrana ya da sese giden metin yalnızca `content/strings.tr.json` ve `content/voice_lines.tr.json` içindedir. Ekranda yazı yalnızca harita plaketindedir.
- Dokunma alanı en az 128 px. "Hareketi azalt" her animasyonda gözetilir. Taban 1920×1080.
- Kayıt şeması sürümü 3 kalır; eksik alan varsayılanla dolar.
- Statik tipli GDScript; tanımlayıcılar İngilizce, yorumlar Türkçe. Aynı anda tek `godot` süreci.
- Commit ve PR'larda atıf satırı yoktur.
- Tek test: `godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gselect=<dosya> -gexit`. Tam paket: aynı komut `-gselect` olmadan.

## Review Focus

1. **Kayık kayarken yeni itiş, geri al, ipucu ya da ev:** Kayma bitmeden gelen dokunuş yok sayılır; ev düğmesi temiz çıkar. (Görev 7, 8)
2. **Süre gösterimde, bulmacada ya da kapanışta dolarsa:** En çok 60 saniye sonra oturum sonu gelir; koya ya da yeni bulmacaya geçilmez. (Görev 8)
3. **Bozuk ya da eski yedek:** `puzzles` sözlük değilse, basamak 9 ya da metinse açılış çökmez; varsayılana döner, profilin geri kalanı korunur. (Görev 4)
4. **Cihazda Türkçe ses yok:** Akış satırları beklerken takılmaz; gösterim tek başına kuralı anlatır. (Görev 8)
5. **Bütün bulmacalar ve türevler görülmüş:** Oyun boş kalmaz, en eski görülen gelir; aynı ziyarette aynı bulmaca iki kez gelmez. (Görev 3)

---

### Task 1: Kâğıt denemesi paketi (B1)

**Files:**
- Create: `docs/deneme/bulmaca-koyu-kagit.md` (yetişkin yönergesi ve not formu), `docs/deneme/bulmaca-koyu-kagit.html` (basılacak A4 sayfalar), `docs/deneme/bulmaca-koyu-kagit.pdf`

**İçerik:**
- **Kayık Yolu:** 2, 3 ve 4 hamlelik birer 4×4 ya da 5×5 tahta (hücre 3 cm) ve kesilecek kayık. Kural: "Kayık, önüne bir şey çıkana kadar kayar."
- **Eksik Kilim:** 2×2 satır kuralı, 3×3 tek nitelik ve 3×3 iki nitelik, birer sayfa; kesilecek seçenekler.
- **Kim Nerede?:** çatısı farklı 5 ev, 5 hayvan kartı, kapı kartları; 2, 3 ve 4 evli deneme ile 4 evde yer değiştirme.
- **Form:** çocuk başına yaş bandı ve sınıf; oyun başına "kuralı gösterimden anladı / ikinci gösterimde / anlamadı", "tek başına bitirdi mi", "bir daha istedi mi", çocuğun sözleri. Ad ve tanı yazılmaz; onam ve rıza `docs/gozlem-protokolu.md`'deki gibidir.
- **Geçiş ölçütü:** En az 2 çocuk kuralı en çok iki gösterimde anlıyorsa oyun kalır; yoksa kural değişir ya da oyun çıkar.

- [ ] **Step 1:** Kayık tahtalarını seç; çözüm uzunluğunu ve çıkmaz olmadığını bir betikle doğrula, çözümleri yetişkin yönergesine yaz.
- [ ] **Step 2:** HTML'i yaz, PDF'e çevir, her sayfayı görüntüye çevirip **bak**: kesilen parça yok, 3 cm hücre ölçüsü doğru, siyah-beyaz baskıda desenler ayırt ediliyor.
- [ ] **Step 3:** Commit — `docs(deneme): Bulmaca Koyu kâğıt denemesi paketi`. PR aç, PDF'i Emrah'a gönder.

**KAPI: B0 ve B1 sonucu gelmeden devam etme.** Sonuç kuralı değiştirirse önce spec ve bu plan güncellenir.

---

### Task 2: Çalıştırıcıdan kancaları ayırma (davranış değişmez)

**Files:**
- Modify: `scenes/ui/lesson_runner.gd`
- Test: `tests/integration/test_runner_hooks.gd` (yeni); mevcut testler **değiştirilmez**

**Interfaces — Produces** (`lesson_runner.gd`, alt sınıf ezer; varsayılan bugünkü davranıştır):
- `func _ensure_entry(pos: int) -> void` — `_advance` içinde `_load_round`'dan hemen önce. Varsayılan boş.
- `func _introduce_round(game: MiniGame, entry: Dictionary, voice_id: String, gen: int) -> void` — `await` edilir. Varsayılan `await _say(voice_id)`; yalnızca Bilge'siz, kurulumda konuşmayan dal çağırır.
- `func _on_solution_shown(entry: Dictionary) -> void` — varsayılan: turu sona yeniden ekler (bugünkü `_requeued` bloğu).
- `func _on_round_recorded(result: RoundResult) -> void` — `_on_finished` içinde, sonuç eklendikten sonra ve `_after_round`'dan önce. Varsayılan boş.
- `func _save_on_exit() -> void` — ev düğmesindeki kayıt bloğu.
- `func _finish_session(time_up: bool, partial: bool) -> void` — `_complete`'in kayıt, özet ve `lesson_completed` bölümü; `_active = false` ve `_gen` artışı `_complete`'te kalır.
- `func _background_key(subject: String) -> String` — varsayılan `region_bg_key(subject)`.
- `func _warn_voice() -> String` — süre uyarısı satırı; varsayılan `"vo.mola.once_bu_durak"`.

- [ ] **Step 1: Test** — `lesson_runner.gd`'yi genişleten, çağrıları listeye yazan iç sınıfla: `test_hooks_called_in_order` (tek turlu durak: `ensure`, `introduce`, `recorded`, `finish`), `test_solution_hook_can_skip_requeue` (ezilmiş `_on_solution_shown` ile 3 yanlıştan sonra `round_count()` artmaz), `test_home_calls_save_on_exit_once`.
- [ ] **Step 2:** Çalıştır → FAIL.
- [ ] **Step 3:** Kancaları çıkar; başka satıra dokunma.
- [ ] **Step 4:** Yeni test ve **tam paket** → PASS; `git diff --stat main -- tests` yalnızca yeni dosyayı gösterir.
- [ ] **Step 5:** Commit — `refactor(ders): tur çalıştırıcısından genişletme noktaları ayrıldı`. PR.

---

### Task 3: Basamak kuralı ve bulmaca seçimi

**Files:**
- Create: `scripts/core/puzzle_config.gd`, `scripts/core/puzzle_ladder.gd`
- Test: `tests/unit/test_puzzle_ladder.gd`

**Interfaces — Produces:**
- `class_name PuzzleConfig`: `GAMES: PackedStringArray = ["slide_boat"]`, `STEPS: int = 6`, `PER_STEP: int = 6`, `SET_SIZE: int = 3`, `CLEAN_FOR_UP: int = 3`, `WINDOW: int = 3`, `UNCLEAN_FOR_DOWN: int = 2`, `START_STEP: Dictionary = {1: 1, 2: 1, 3: 2}`, `LIMIT_GRACE_S: float = 60.0`, `EXTRA_PUSHES: int = 2`, `VARIANTS: Dictionary = {"slide_boat": 4}`, `PILOT_READY: bool = false`, `static func visible(debug: bool) -> bool` (`PILOT_READY or debug`).
- `class_name PuzzleLadder` (hepsi `static`):
  - `new_record(grade: int) -> Dictionary` — `{"step", "recent": [], "last_day": -1, "demo": false, "seen": []}`
  - `apply(rec: Dictionary, clean: bool, solution_shown: bool) -> Dictionary` — yeni kayıt döner, girdiyi değiştirmez.
  - `pick(puzzles: Array[Dictionary], step: int, seen: Array, variants: int, exclude: PackedStringArray) -> Dictionary` — `{"puzzle", "variant", "key"}`; `key` = `"<id>#<variant>"`. `exclude`: bu ziyarette oynanan bulmaca kimlikleri.
  - `mark_seen(seen: Array, key: String) -> Array` — anahtarı sona taşır (en eski başta).
  - `sanitize(raw: Variant, grade: int) -> Dictionary`

**Kurallar:** `apply` önce sonucu `recent`'e ekler (en çok 3). Çözüm gösterildiyse ya da pencerede 2 temiz olmayan varsa bir basamak iner; pencere 3 temizle doluysa bir basamak çıkar. İniş çıkıştan önce denetlenir. Basamak 1–6 arasında kalır; kural tetiklenince (sınırda bile) `recent` boşalır. `pick` sırası: görülmemiş `#0` (dosya sırası), görülmemiş `#1`, `#2`…, sonra en eski görülen.

- [ ] **Step 1: Test** — `[1,1]` + temiz → basamak 1'den 2'ye, `recent == []`; `[0,1]` + temiz değil → 3'ten 2'ye; çözüm → hemen iner; basamak 1'de iniş 1'de, 6'da çıkış 6'da kalır; `apply` girdiyi değiştirmez; `new_record(1).step == 1`, `(2) == 1`, `(3) == 2`; `pick` boş `seen` ile ilk bulmaca `#0`; altı `#0` görülünce ilk bulmaca `#1`; 24 anahtarın hepsi görülünce `seen[0]`; `exclude`'daki kimlik hiçbir türevle gelmez; `sanitize("bozuk", 3)`, `{"step": 9}`, `{"step": "x", "recent": 5}` → geçerli kayıt; `{"step": 2.0}` → `int` 2; `visible(false) == false`.
- [ ] **Step 2:** Çalıştır → FAIL. **Step 3:** Uygula. **Step 4:** → PASS.
- [ ] **Step 5:** Commit — `feat(bulmaca): basamak kuralı ve bulmaca seçimi`

---

### Task 4: Kayıt ve ilerleme

**Files:**
- Modify: `scripts/core/save_schema.gd`, `autoload/progress.gd`
- Test: `tests/unit/test_progress_puzzles.gd` (yeni), `tests/unit/test_save_schema.gd`, `tests/unit/test_progress_export.gd`

**Interfaces:**
- Consumes: `PuzzleLadder.new_record/apply/mark_seen/sanitize`.
- Produces: profil alanı `"puzzles": {}` (oyun → kayıt), ayar `"puzzles_enabled": true`; ikisi de `_fill_defaults` ile gelir ve her oyun kaydı `sanitize`'dan geçer (açılış ve içe aktarma aynı yoldur, yedek bu yüzden reddedilmez).
  - `Progress.puzzle_record(profile_id: String, game: String) -> Dictionary` (kopya; yoksa `new_record`)
  - `Progress.note_puzzle(profile_id: String, game: String, key: String, clean: bool, solution_shown: bool, day: int) -> void`
  - `Progress.mark_puzzle_demo(profile_id: String, game: String) -> void`
  - `Progress.puzzles_on_day(profile_id: String, day: int) -> PackedStringArray`
  - `Progress.puzzles_enabled() -> bool`

- [ ] **Step 1: Test** — `note_puzzle` sonrası `nodes`, `outcomes`, `stickers`, `decor`, `decor_count`, `landmarks_shown` derin eşit kalır; iki profilin kaydı karışmaz; eski kayıtta alanlar varsayılanla gelir, sürüm 3 kalır; `puzzles: "x"` ve `{"slide_boat": {"step": 9}}` içeren yedek içe alınır, profilin durakları korunur; kaydet–yükle turunda `step`, `last_day` ve `recent` öğeleri `int`; `puzzles_on_day` yalnızca o günün oyunlarını döner; bilinmeyen profil çökertmez.
- [ ] **Step 2:** → FAIL. **Step 3:** Uygula. **Step 4:** → PASS.
- [ ] **Step 5:** Commit — `feat(bulmaca): profil kaydı, ayar ve yedek denetimi`

---

### Task 5: Kayık çözücüsü

**Files:**
- Create: `scripts/core/slide_boat.gd`
- Test: `tests/unit/test_slide_boat.gd`

**Interfaces — Produces** (`class_name SlideBoat`, hepsi `static`):
- Tahta: `{"size": int, "rocks": [[x, y], …], "start": [x, y], "harbor": {"side": "left"|"right", "row": int}}`; `x` sağa, `y` aşağı.
- `const HARBOR: Vector2i = Vector2i(-9, -9)`; `const DIRS: Array[Vector2i] = [RIGHT, LEFT, DOWN, UP]` (eşit çözümlerde bu sıra belirleyicidir).
- `slide(board: Dictionary, pos: Vector2i, dir: Vector2i) -> Vector2i` — liman satırında liman yönüne kayan ve engele çarpmayan kayık `HARBOR` döner.
- `solve(board: Dictionary, from: Vector2i) -> Array[Vector2i]` — en kısa yön dizisi; yol yoksa boş.
- `analyze(board: Dictionary) -> Dictionary` — `{"moves", "states", "dead_ends", "misleading", "idle_rocks"}`. `misleading`: en kısa yol üzerindeki konumlarda kayığı yerinden oynatan ama kalan mesafeyi azaltmayan itişlerin sayısı. `idle_rocks`: ulaşılan hiçbir kaymayı durdurmayan kaya sayısı.
- `validate(board: Dictionary, step: int) -> Array[String]` — alan türleri; boyut basamağa göre `[4, 4, 5, 5, 6, 6]`; kaya ve başlangıç tahtada, çakışmasız; `1 <= liman satırı <= size - 2` (dört türev de birbirinden farklı kalsın) ve liman ağzında kaya yok; `moves == step + 1`; `dead_ends == 0`; `idle_rocks == 0`.
- `mirror(board: Dictionary, variant: int) -> Dictionary` — bit 0 yatay, bit 1 dikey ayna.

- [ ] **Step 1: Test** — boş 4×4, başlangıç (0,1), liman sağ satır 1: `slide(RIGHT) == HARBOR`; aynı satırda (2,1)'de kaya: `slide == Vector2i(1,1)`; kıyıdaki kayık o yöne itilince yerinde kalır; `solve` uzunluğu ve uygulanınca `HARBOR`'a varması; çıkmazlı elle yazılmış tahtada `dead_ends > 0` ve `validate` hata verir; liman satırı 0 ve `size - 1` → hata; dört türevin hepsinde `moves`, `states` aynı ve tahta geçerli; `mirror(b, 0) == b`.
- [ ] **Step 2:** → FAIL. **Step 3:** Uygula (genişlik öncelikli arama). **Step 4:** → PASS.
- [ ] **Step 5:** Commit — `feat(bulmaca): Kayık Yolu çözücüsü ve tahta denetimi`

---

### Task 6: İçerik, üretici, ses satırları ve yükleme

**Files:**
- Create: `tools/puzzles/make_slide_boat.gd`, `content/puzzles/slide_boat.json`, `scripts/core/puzzle_validator.gd`
- Modify: `autoload/content_db.gd`, `scripts/core/content_validator.gd`, `content/voice_lines.tr.json`, `content/strings.tr.json`, `scripts/core/missing_assets_scan.gd`, `tools/missing_assets.gd`
- Test: `tests/unit/test_puzzle_content.gd` (yeni), `tests/unit/test_content_validator.gd`, `tests/unit/test_missing_assets_scan.gd`

**Interfaces — Produces:**
- Dosya: `{"game": "slide_boat", "voice": "vo.bulmaca.slide_boat.yonerge", "demo": <tahta>, "puzzles": [{"id": "bulmaca.slide_boat.s1.p01", "step": 1, "params": <tahta>}, …]}`. Gösterim tahtası 2 hamleliktir ve 36 bulmacadan biri değildir.
- `PuzzleValidator.validate_file(data: Dictionary, has_voice: Callable) -> Array[String]` — bilinmeyen oyun, herhangi bir düzeyde `outcomes`, yinelenen kimlik, kimlikteki basamağın alanla uyuşmaması, basamak başına 6 dışında sayı, ayna eşi yineleme, `SlideBoat.validate` hataları. İletiler `ContentValidator.msg` ile `err.puzzle.*` anahtarlarından gelir.
- `ContentDB.puzzles(game: String) -> Array[Dictionary]`, `ContentDB.puzzle_demo(game: String) -> Dictionary`, `ContentDB.puzzle_voice(game: String) -> String`. Hatalı dosya `errors`'a yazılır; sürüm derlemesinde o oyun boş sayılır. Klasör yoksa hata yoktur (test fixture'ları).
- `ContentValidator`: ders turunda `PuzzleConfig.GAMES` içindeki bir şablon hatadır.
- Taramada `tts_only` satırlar, anahtar içerikten ya da koddan gelse de, eksik sayılmaz; rapor sonuna `Bilerek kayıtsız (cihaz sesi): N` yazılır.

**Üretici:** Tohum `20261223`. Kaya sayısı 4×4'te 2–4, 5×5'te 3–6, 6×6'da 5–8. Geçerli ve ayna eşi olmayan tahtalar `misleading`, sonra `states` değerine göre dizilir; her basamakta altı eşit aralıktan birer tahta alınır, kolaydan zora yazılır. (Ölçüldü: 60.000 denemede en az bulunan 7 hamlelik basamakta 388 farklı tahta var.)

**Yeni satırlar** (hepsi `"speaker": "ANLATICI", "tts_only": true`):

| Anahtar | Metin |
|---|---|
| `vo.bolge.bulmaca_koyu` | Bulmaca Koyu |
| `vo.bulmaca.koy_ilk` | Denizde bir bulmaca koyu var. |
| `vo.bulmaca.koy_giris` | Hangi oyunu oynayalım? |
| `vo.bulmaca.slide_boat.ad` | Kayık Yolu |
| `vo.bulmaca.slide_boat.yonerge` | Kayığı limana götür. Kayık, önüne bir şey çıkana kadar kayar. |

Metin anahtarı: `region.bulmaca_koyu` = "Bulmaca Koyu".

- [ ] **Step 1: Test** — depodaki dosya hatasız; 36 bulmaca, basamak başına 6; her bulmacanın dört türevi geçerli; `outcomes` eklenmiş kopya, yinelenen kimlik ve ayna eşi hata verir; ders turunda `slide_boat` şablonu hata verir; üretici mantığı aynı tohumla iki kez aynı sonucu verir; `tts_only` satır `find_missing` sonucunda yok; bütün `vo.bulmaca.*` satırları `tts_only` ve ses dosyasız.
- [ ] **Step 2:** → FAIL. **Step 3:** Doğrulayıcıyı, yükleyiciyi ve üreticiyi yaz; `godot --headless --path . -s res://tools/puzzles/make_slide_boat.gd` ile dosyayı üret.
- [ ] **Step 4: Gözden geçir** — 36 tahtayı çözüm yoluyla tek görüntüde çiz, bak; neredeyse aynı görünen ya da ilk bakışta çözülen tahtayı sıradaki adayla değiştir.
- [ ] **Step 5:** Test ve `missing_assets.gd` → PASS; konuşma satırı eksik görünmez.
- [ ] **Step 6:** Commit — `feat(bulmaca): Kayık Yolu içeriği, üretici ve doğrulama`. Tam paket, PR.

---

### Task 7: Kayık Yolu oyunu

**Files:**
- Create: `scenes/games/slide_boat/slide_boat.gd`, `scenes/games/slide_boat/slide_boat.tscn`
- Modify: `scenes/games/mini_game.gd`, `scripts/core/template_registry.gd`, `scripts/core/praise_picker.gd`
- Test: `tests/integration/test_play_slide_boat.gd`

**Interfaces:**
- Consumes: `SlideBoat.*`, `PuzzleConfig.EXTRA_PUSHES`.
- Produces (`MiniGame`, varsayılanlar): `show_rule_hint() -> void` (→ `show_hint(1)`), `puzzle_clean() -> bool` (→ `wrong_count == 0 and not helped`), `play_demo() -> void` (`await` edilir, boş).
- `slide_boat`: `push(dir: Vector2i) -> void`, `undo() -> void`, `reset_board() -> void`, `boat_cell() -> Vector2i`, `pushes() -> int`, `touch_targets() -> Array[Control]`, `static validate_params(p) -> Array[String]` (tahta boyutundan basamağı çıkarmaz; yalnızca tür ve yerleşim denetler).
- Övgü: `slide_boat` için yalnızca kayıtlı `vo.ovgu.grid.1` ("Yolu planladın!") ve `vo.ovgu.surec.3` ("Dikkatle baktın, buldun!") dönüşümlü.

**Yerleşim (px):** tahta kutusu x 440–1220, y 222–1002; hücre 130, küçük tahta ortalanır. Liman kıyıda 130×114 girinti; bekleyen hayvan limanın hemen üstünde durur. Oklar 160×160: yukarı (1560,630), sol (1376,814), aşağı (1560,814), sağ (1744,814). Geri al (1565,210) 150×150.

**Davranış:**
- Ok ya da tahtada en az 60 px kaydırma iter. Yerinden oynamayan itiş sayılmaz; kayık hafifçe esner, yanlış sesi çalmaz.
- Kayma hücre başına 0,25 sn, en çok 0,8 sn. "Hareketi azalt" açıksa tek adımda geçer, iz çizgisi kalır. Kayarken bütün girdi kapalıdır.
- Geri al bir itişi geri alır; 0,6 sn basılı tutmak başa döndürür. İkisi de `pushes()`'ı azaltmaz.
- Limana varınca `_submit_answer(true)`. Hiçbir yol `answered(false)` yaymaz.
- `show_hint(1)`: bulunulan konumdan `solve`'un ilk yönündeki ok parlar. `show_rule_hint()`: o yönde durulacak hücrede soluk kayık belirir. `show_hint(2)`: `helped = true`, kayık çözümü kendisi oynar ve tur biter. `play_demo()`: aynı oynatma, cevap sayılmaz; bitince `reset_board()`.
- `puzzle_clean()`: `not helped` ve `pushes() <= en kısa + 2`.
- Efektler: kayma `sfx.toy_water`, kayaya varış `sfx.toy_wood`, liman `sfx.toy_bell`.
- Görseller `item.bulmaca.kayik`, `item.bulmaca.kaya`, `item.bulmaca.iskele`; yokken kodla çizilmiş kayık ve kaya görünür (genel yer tutucu kutu oynanışı anlaşılmaz kılar).

- [ ] **Step 1: Test** — `template_harness` ile: çözüm dizisi itilince `finished` bir kez, `answers == [true]`; kayarken ikinci `push` konumu değiştirmez; oynamayan itiş `pushes()`'ı artırmaz; geri al ve başa dönüş; en kısa + 2 temiz, + 3 değil; `show_hint(2)` yarı yoldan da bitirir ve `helped`; `play_demo` sonrası kayık başlangıçta, `answered` yok; hareket azaltılmışken çözüm tamamlanır; oyun kayma ortasında silinince hata yok; `assert_touch_targets`; hiçbir hedef Bilge ya da ipucu düğmesiyle (x < 280) çakışmaz; sol limanlı tahtada da.
- [ ] **Step 2:** → FAIL. **Step 3:** Uygula. **Step 4:** → PASS; `test_mini_game_praise.gd` ve `test_templates_play.gd` değişmeden PASS.
- [ ] **Step 5:** Commit — `feat(bulmaca): Kayık Yolu oyunu`

---

### Task 8: Bulmaca çalıştırıcısı

**Files:**
- Create: `scenes/ui/puzzle_runner.gd`, `scenes/ui/puzzle_runner.tscn` (`lesson_runner.tscn`'den türeyen sahne), `scenes/components/peg_line.gd`, `scenes/ui/puzzle_outro.gd`
- Test: `tests/integration/test_puzzle_runner.gd`

**Interfaces:**
- Consumes: Görev 2 kancaları, `PuzzleLadder.pick`, `Progress.puzzle_record/note_puzzle/mark_puzzle_demo`, `ContentDB.puzzles/puzzle_demo/puzzle_voice`, `MiniGame.show_rule_hint/puzzle_clean/play_demo`, `SlideBoat.mirror`.
- Produces:
  - `puzzle_runner.gd`: `enter({"game": String})`, `start_set(profile_id: String, game: String, rng_seed: int = -1) -> void`, `signal set_finished(game: String, time_up: bool)`, `hint_button() -> Button`, `press_hint() -> void`, `var grace_seconds: float = PuzzleConfig.LIMIT_GRACE_S`.
  - `peg_line.gd`: `round_dots.gd` ile aynı arayüz (`set_progress`, `set_rest_marker`, `done_count`, `total_count`); ip, üç mandal ve asılan parçalar kodla çizilir.
  - `puzzle_outro.gd`: `play(game: String, reduce_motion: bool) -> void` (`await` edilir, en çok 4 sn).

**Davranış:**
- Kuyruk 3 yer tutucuyla kurulur; `_ensure_entry` sıradaki bulmacayı **o anki** basamaktan seçer. `outcomes` boştur; Bilge turu yoktur.
- `demo == false` ise ilk bulmacadan önce gösterim: yönerge okunur, `play_demo()`, "Hazır mısın? Başlıyoruz!" (`vo.genel.hazir_misin`), sonra aynı tahtayı çocuk oynar. Bu tur kaydedilmez, mandala asılmaz; bitince `mark_puzzle_demo`.
- Yönerge ziyarette bir kez okunur; tekrar dinle hep onu çalar. Koyda durak olmadığı için `_warn_voice()` `"vo.mola.birazdan"` ("Birazdan dinlenme zamanı.") döner.
- İpucu düğmesi (81,585) 128×128, `ui.hint`. Basışlar sırayla: `show_hint(1)` ve `progress.general_line(…, "vo.genel.ipucu")`; `show_rule_hint()`; çözüm (`vo.genel.cozum`, `show_hint(2)`). Yeni bulmacada baştan başlar; `_can_input()` false iken etkisizdir.
- Temiz = `game.puzzle_clean()` ve ipucu basışı yok. `_on_round_recorded` `note_puzzle`'ı çağırır; gün `session_timer.effective_day()`. `_on_solution_shown` hiçbir şey eklemez, `_save_on_exit` hiçbir şey yazmaz.
- Üçüncüden sonra kapanış: üç kayık iskeleye bağlanır, hayvanlar el sallar, `vo.bilge.istek.oldu` ("Ne güzel oldu!"). Sahneye dokununca bir kez daha oynar. Sonra `goto("puzzle_cove")`.
- Süre dolunca `grace_seconds` sayacı başlar (görünmez). Bulmaca o sürede biterse ya da sayaç dolup `vo.bilge.deneme.birlikte_bakalim` ile çözüm oynarsa oturum sonuna geçilir. Kapanış sahnesi ve yeni bulmaca gelmez. Gösterim sırasında dolarsa hemen oturum sonu.

- [ ] **Step 1: Test** (`FakeServices`, `step_delay = 0`, `grace_seconds = 0.1` gereken yerde) — üç bulmaca → `set_finished(…, false)`, `seen` 3 farklı kimlik; ilk oynayışta gösterim ve sonrası `demo == true`, ikinci ziyarette yok; gösterim basamağı değiştirmez; üç temiz bulmacadan sonraki ziyaret bir üst basamaktan; üçüncü ipucu basışı çözer, sonraki bulmaca bir alt basamaktan, kuyruk 3 kalır; ev düğmesi yarım bulmacayı `seen`'e yazmaz; bulmaca ortasında süre: `grace_seconds` sonra çözüm ve `time_up == true`; gösterimde ve kapanışta süre; `nodes`/`outcomes` değişmez; `hold_lines = true` iken akış `SAY_TIMEOUT_SECONDS` sonunda ilerler.
- [ ] **Step 2:** → FAIL. **Step 3:** Uygula. **Step 4:** → PASS; `test_lesson_runner.gd` ve `test_break_flow.gd` değişmeden PASS.
- [ ] **Step 5:** Commit — `feat(bulmaca): üçlü set, ipucu düğmesi, kapanış ve süre sınırı`

---

### Task 9: Koy ekranı

**Files:**
- Create: `scenes/ui/puzzle_cove.gd`, `scenes/ui/puzzle_cove.tscn`
- Modify: `autoload/app_state.gd` (`SCENES` ve `PLAY_SCENES`: `"puzzle_cove"`, `"puzzle"`), `scripts/ui/clay_style.gd` (koyun günbatımı renkleri)
- Test: `tests/integration/test_puzzle_cove.gd`

**Interfaces — Produces:** `slot_button(game: String) -> Button` (yoksa `null`), `open_game(game: String) -> void`.

**Davranış:** Yuvalar 420×380; `slide_boat` (1230,190). Yalnızca `content.puzzles(game)` doluysa yuva kurulur; boş yuvada düğme, kilit ya da silüet yoktur. Dokununca `vo.bulmaca.<oyun>.ad` okunur, `goto("puzzle", {"game": …})`. Girişte `BreakNotice.intro` ile `vo.bulmaca.koy_giris`. Tekrar dinle sol üstte, ev sağ üstte (→ `world_map`). Müzik `music.menu`. Görseller `region.bulmaca_koyu.bg` ve `item.bulmaca.koy_kayik`; yokken kod çizimi zemin, kaide ve kayık. Kayık hafifçe sallanır; "hareketi azalt" açıksa durur.

- [ ] **Step 1: Test** — yuva açılınca doğru sahne ve argüman; hızlı çift dokunuş tek geçiş; içeriği boş oyunun yuvası yok; ev haritaya; süre kilitliyken `goto("puzzle_cove")` ve `goto("puzzle")` → `session_end`; ekranda `Label` yok; dokunma alanları ≥ 128 px.
- [ ] **Step 2:** → FAIL. **Step 3:** Uygula. **Step 4:** → PASS.
- [ ] **Step 5:** Commit — `feat(bulmaca): koy ekranı`

---

### Task 10: Haritada fener

**Files:**
- Modify: `scenes/ui/world_map.gd`
- Test: `tests/integration/test_map_cove.gd` (yeni)

**Interfaces — Produces:** `cove_button() -> Button` (görünmüyorsa `null`), `cove_rect() -> Rect2`, `tap_cove() -> void`.

**Davranış:** Kutu 220×330; sağ ve alt kenarı, `island_rect()` ile ekranın kesişiminin sağ alt köşesinden 24 px içeride. Üstte `region.bulmaca_koyu.icon` (yokken kod çizimi fener ve kayık), altta iki satırlık plaket (`region.bulmaca_koyu`). Keşif Laboratuvarı alanının üstündedir; `_place_decor` kaçınma listesine girer. Yalnızca `PuzzleConfig.visible(OS.is_debug_build())` ve `progress.puzzles_enabled()` ise kurulur. Bir profilde ilk görüşte, giriş satırından sonra `say_once(…, "vo.bulmaca.koy_ilk")`; o girişte istek balonu çıkmaz. `BilgeWish` koyu hiç seçmez.

- [ ] **Step 1: Test** — 1920×1080, 1920×1200, 1920×1440 ve 2400×1080'de: kutu ekranın içinde, hiçbir rozet, köşe düğmesi, istek balonu alanı ya da süsle kesişmez; fenerin ortasına gerçek dokunuş koyu, laboratuvarın kendi alanına dokunuş `region_path`'i açar; üç sınıfta görünür; ayar kapalıyken `null` ve süs yerleşimi eskisiyle aynı; ilk görüş satırı bir kez; süre kilitliyken `session_end`.
- [ ] **Step 2:** → FAIL. **Step 3:** Uygula. **Step 4:** → PASS; `test_map_flow.gd`, `test_map_landmarks.gd`, `test_wish_balloon.gd` PASS.
- [ ] **Step 5:** Commit — `feat(bulmaca): haritada Bulmaca Koyu feneri`

---

### Task 11: Görsel denetim, görsel partisi ve dokümanlar

**Files:**
- Create: `asset-requests/110-bulmaca-koyu-gorseller.md`
- Modify: `tools/ui_screenshots.gd`, `asset-requests/README.md`, `docs/superpowers/specs/2026-10-04-bilgi-adasi-design.md` (koy spec'i §10'daki maddeler), `docs/qa-checklist.md`, `CHANGELOG.md` (Yayımlanmadı)

- [ ] **Step 1:** Harita, koy, dört ayrı tahta (4×4, 6×6, sol ve sağ liman), ipucu ve kapanış ekranlarını 16:9 ve 4:3'te al, **bak**, kusurları düzelt.
- [ ] **Step 2:** 110 partisi: Kayık Yolu'nun ve koyun gerektirdiği görseller (harita feneri, koy arka planı, koy kayığı, kayık, kaya, iskele, geri al simgesi). Biçim 107 gibi; istemler İngilizce, tam stil bloklu, yazısız. **Üretim başlatma.**
- [ ] **Step 3:** QA adımları: gerçek telefonda cihaz sesiyle ve Türkçe ses kapalıyken bir ziyaret; ipucu ve süre sınırı; kaydırma ve oklarla oynama.
- [ ] **Step 4:** Tam paket → PASS. Debug APK'yı `main` ile karşılaştır, boyut farkını PR'a yaz.
- [ ] **Step 5:** Commit — `docs(bulmaca): görsel partisi, kontrol listesi ve ana spec`. PR.

`PILOT_READY` bu planda `false` kalır: koy geliştirme derlemesinde görünür, mağaza sürümüne çıkmaz. B3 tamamlanınca açılır.
