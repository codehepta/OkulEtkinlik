# Motivasyon M3: Bilge'nin deneme turu ve küçük istekleri — Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** 2. ve 3. sınıf Matematik ve Fen Bilimleri duraklarında Bilge ara sıra bir turu dener, tipik bir çocuk hatası yapar ve çocuk doğrusunu gösterir (B1). Haritada ve patikada Bilge oturumda en çok bir kez sözsüz bir balonla hemen yapılabilecek küçük bir şey ister (B2). Veli panelinde deneme turları kapatılabilir.

**Architecture:** Saf kurallar `scripts/core/bilge_turn.gd` ve `scripts/core/bilge_wish.gd` içinde, sahnesiz ve test edilebilir. `MiniGame` tabanına Bilge kipi kancaları eklenir (`bilge_propose`, `bilge_explain`, `bilge_finish`); dört şablon (`count_choose`, `balloon_pop`, `balance`, `sort_bins`) bunları kendi etkileşimiyle doldurur. `LessonRunner` akışı yönetir. B2 için `BilgeCorner` haritaya ve patikaya konur, balon kodla çizilir.

**Tech Stack:** Godot 4.7.1, statik tipli GDScript, GUT.

**Spec:** `docs/superpowers/specs/2026-12-05-motivasyon-ve-merak-design.md` (Katman 3: B1, B2; §1.4; §3; §4). Karar günlüğü: `docs/reviews/2026-12-05-motivasyon-uzman-istisaresi.md`.

**Dal:** `feat/motivasyon-m3` (`feat/motivasyon-m2a` üzerinden, `main` birleştirilmiş). PR tabanı `main`; önce #80 birleşmeli.

## Global Constraints

- Kapsam: yalnızca 2. ve 3. sınıf, yalnızca Matematik ve Fen Bilimleri. Şablonlar `count_choose`, `balloon_pop`, `balance`; `sort_bins` yalnızca Fen Bilimleri madde hâllerinde (kutuların hepsi `fen.txt.kati` / `fen.txt.sivi` / `fen.txt.gaz`). Hayat Bilgisi, Türkçe, `scenario` ve `story` hiç kullanılmaz. Tekrar Bulutu'nda (review) Bilge turu yoktur.
- Uygunluk: durakta yardımlı tur yok; durakta ipucu verilmemiş (hiçbir turda 2. yanlış yok); önceki iki tur ilk denemede doğru; turun her çıktısında ustalık tahmini ≥ 0,9 ve n ≥ 4; durakta en az 4 tur. Yeniden sorulan (`retry`) tur hiçbir zaman Bilge turu olmaz.
- Sıklık: durak kimliğinden sabit kural, uygun durakların yaklaşık üçte biri; profil başına günde en çok 2.
- Pilotta Bilge **her zaman yanılır**; hata çocukların tipik hatasıdır (bir eksik saymak, onluğu unutmak, kefeleri ters okumak). Bilge ipucunda, girişte ve çözümde asla yanılmaz.
- Ayrı ✓/✗ yargı adımı yoktur; çocuk şablonun kendi etkileşimiyle düzeltir. Düzeltirken yanlışta "tekrar dene" çalmaz, Bilge "Birlikte bakalım" der ve ipucu akışı başlar.
- Düzeltme adımı ustalığa normal tur gibi girer; Bilge turunun yanlışları **yıldızın yanlış sayısına girmez**.
- Bilge'nin hamlesi sırasında seçenekler kilitlidir. Deneme modu görsel olarak ayrıdır: Bilge öne çıkar, `thinking` pozunu alır, yanında kodla çizilmiş küçük bir tahta durur. Mevcut pozlar: `thinking`, `surprised`, `cheer`.
- B2: balon durgundur, dokunma alanı en az 128 px, içinde yazı yok. Oturum başına en çok bir kez; derste, ilk yönerge çalarken, ön uyarı penceresinde (`BreakAdvisor.near_end(SessionTimer.remaining_seconds())`), süre dolmuşken ve oturum sonunda görünmez. Bilge çocuk dokunmadıkça konuşmaz, isteğini tekrarlamaz, beklemez, yapılmazsa üzülmez. Balon gelecekteki bir ödülü ya da yapılmamış bir yapıyı asla göstermez.
- Rastgelelik yok: her seçim deterministiktir (durak kimliği, gün, sayaç).
- Kullanıcıya görünen bütün metin `content/strings.tr.json` / `content/voice_lines.tr.json` içinde; her yönerge seslendirilir. Ders adları tam: Matematik, Türkçe, Hayat Bilgisi, Fen Bilimleri. Bilge satırlarında `özled|bekliyorum|üzüldüm` geçmez; `yarın`, `streak`, `countdown`, "az kaldı", "bir tur daha" geçmez.
- Bilge turu ve balon günlük süreye sayılır; süre sınırını durdurmaz ya da aşmaz.
- Kayıt şeması sürümü değişmez (3); eksik alanlar `_fill_defaults` ile doldurulur.
- GDScript statik tipli, saf mantık `scripts/core/`, tanımlayıcılar İngilizce, yorumlar Türkçe. Test paketi sıralı: aynı anda tek `godot` süreci.
- Ses ve görsel üretimi yok: yeni satırlar 105 partisine yazılır, cihaz TTS'i okur.

## Review Focus

1. **Bilge turu sırasında süre dolması ya da ev düğmesi:** Akış yarıda kalınca bayat `await`'ler sahneyi ya da kaydı bozmamalı; ev düğmesi ustalığı kaydeder, Bilge turu sayacı yalnızca hamle başladıysa artar.
2. **Çocuğun Bilge'nin yanlış seçeneğine dokunması:** Bu bir yanlış denemedir; "tekrar dene" değil "Birlikte bakalım" + ipucu; ikinci yanlışta çözüm, yeniden ekleme yok; yıldız değişmez.
3. **Şablonun o turdaki kipi Bilge'yi desteklemiyorsa** (tahmin kipi, sayı doğrusu dışı kip vb.): Tur sessizce normal oynar, Bilge sayacı artmaz.
4. **Hareketi azalt açık:** Bilge'nin hamlesi, tahta ve balon hareketsiz ya da anlık; akış yine tamamlanır.
5. **Balonun yanlış hedefi:** Patikada yalnızca kurulmuş yapı, haritada yalnızca açık bölge ya da Ağaç Evi hedeflenir; hedef yoksa balon hiç çıkmaz.

---

### Task 1: BilgeTurn saf kuralları

**Files:**
- Create: `scripts/core/bilge_turn.gd`
- Modify: `scripts/core/motivation_config.gd`
- Test: `tests/unit/test_bilge_turn.gd`

**Interfaces:**
- Produces (`class_name BilgeTurn`, hepsi `static`):
  - `fnv1a(s: String) -> int` — UTF-8 baytları üzerinde 32 bit FNV-1a (başlangıç `0x811c9dc5`, çarpan `0x01000193`, her adımda `& 0xffffffff`).
  - `selected(node_id: String) -> bool` — `fnv1a(node_id) % MotivationConfig.BILGE_SELECT_MOD == 0`.
  - `template_ok(template_id: String, subject: String, params: Dictionary) -> bool`
  - `bilge_index(node_id: String, rounds: Array) -> int` — Bilge turunun özgün tur sırası ya da -1.
  - `round_ready(prev: Array[RoundResult], records: Array[Dictionary]) -> bool`
  - `under_daily_cap(rec: Dictionary, day: int) -> bool`, `noted(rec: Dictionary, day: int) -> Dictionary` (yeni kayıt döner, girdiyi değiştirmez).
  - Hata üreticileri: `count_mistake(count: int, choices: Array[int]) -> int`, `arith_mistake(a: int, op: String, b: int, answer: int, choices: Array[int]) -> int`, `relation_mistake(correct: String) -> String`, `near_mistake(answer: int, choices: Array[int]) -> int`, `bin_mistake(targets: Array[int], bin_count: int) -> Vector2i` (x = öğe sırası, y = yanlış kutu).
- `MotivationConfig` sabitleri: `BILGE_GRADES: Array[int] = [2, 3]`, `BILGE_SUBJECTS: PackedStringArray = ["matematik", "fen"]`, `BILGE_TEMPLATES: PackedStringArray = ["count_choose", "balloon_pop", "balance"]`, `BILGE_MATTER_BINS: PackedStringArray = ["fen.txt.kati", "fen.txt.sivi", "fen.txt.gaz"]`, `BILGE_MIN_ROUNDS: int = 4`, `BILGE_MIN_INDEX: int = 2`, `BILGE_MASTERY_AT: float = 0.9`, `BILGE_MASTERY_N: int = 4`, `BILGE_SELECT_MOD: int = 3`, `BILGE_DAILY_MAX: int = 2`, `BILGE_SLOW_STEP_S: float = 0.7`.

**Kurallar (testler bunları sabitler):**
- `template_ok`: `matematik` + {`count_choose`, `balloon_pop`, `balance`} → true; `fen` + `sort_bins` yalnızca `params.bins`'in her öğesinin `value`'su `BILGE_MATTER_BINS` içindeyse true; diğer her şey false (ör. `fen` + `count_choose` false, `matematik` + `sort_bins` false). Şablonun kip ayrıntısı (tahmin kipi) burada değil, şablonun `supports_bilge()`'unda elenir.
- `bilge_index`: sınıf (`g<N>.`) `BILGE_GRADES` içinde, ders `BILGE_SUBJECTS` içinde, `rounds.size() >= BILGE_MIN_ROUNDS`, `selected(node_id)`; uygun tur = `template_ok` olan ve sırası ≥ `BILGE_MIN_INDEX` olan **son** tur. Bulunamazsa -1.
  - Uygulama kararı (spec "son turda" der): içerikte son turu uygun şablonlu yalnızca 11 durak var ve bunların hiçbiri 2. sınıfta seçilmiyor; "son uygun tur" kuralıyla 15 uygun durak ve 7 seçilen durak (2'si 2. sınıf) çıkıyor. Spec'e uygulama notu olarak yazılır (Görev 8), Emrah'a sorulur.
- `round_ready`: `prev` (bu turdan önce oynanan sonuçlar) en az 2 öğe; hiçbirinde `helped` yok ve `wrong >= 2` yok; son ikisinde `wrong == 0`; `records` boş değil ve her kayıtta `Mastery.estimate(mastery, n) >= BILGE_MASTERY_AT` ve `n >= BILGE_MASTERY_N`.
- `under_daily_cap`: `rec.day != day` ise true; aynı günse `count < BILGE_DAILY_MAX`. `noted`: aynı günse count+1, yeni günse `{day, count: 1}`.
- `count_mistake`: tercih sırası count-1, count+1, sonra count'a en yakın yanlış seçenek (eşitlikte küçük olan); sonuç her zaman `choices` içinde ve ≠ count. `count_mistake(7, [6,7,8]) == 6`, `count_mistake(1, [1,2,3]) == 2`.
- `arith_mistake`: `+` ve elde varsa (birler toplamı ≥ 10) eldeyi unutmak: `27+15` → 32; `-` ve onluk bozma varsa onluğu unutup büyükten küçüğü çıkarmak: `42-15` → 33 (birlerde 5-2=3, onlarda 4-1=3); `×` → bir grup eksik `(b-1)*a`; `÷` ve diğerleri → `near_mistake`. Aday `choices` içinde değilse ya da doğruya eşitse `near_mistake`.
- `relation_mistake`: `"<"` → `">"`, `">"` → `"<"`, `"="` → `">"`.
- `near_mistake`: answer-1, answer+1, sonra en yakın yanlış seçenek (eşitlikte küçük olan).
- `bin_mistake`: öğe = tepsideki son öğe (`targets.size()-1`), yanlış kutu = `(targets[last] + 1) % bin_count`.

- [x] **Step 1: Testleri yaz** — `tests/unit/test_bilge_turn.gd`: yukarıdaki her kural için en az bir test; ayrıca gerçek içerik testi: `content/g2` ve `content/g3` içindeki bütün düğümler için `bilge_index` hesaplanır; seçilen durak sayısı ≥ 1 olan sınıflar {2, 3}; seçilenlerin hiçbiri `hayat_bilgisi` / `turkce` değil; `fnv1a("a") == 0xe40c292c`.
- [x] **Step 2: Çalıştır, başarısız olduğunu gör** — `godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gselect=test_bilge_turn.gd -gexit` → FAIL (sınıf yok).
- [x] **Step 3: `bilge_turn.gd` ve sabitleri yaz.**
- [x] **Step 4: Aynı komut → PASS.**
- [x] **Step 5: Commit** — `feat(bilge): deneme turu uygunluğu, sıklığı ve tipik hata kuralları`

---

### Task 2: Kayıt, ilerleme ve yıldız

**Files:**
- Modify: `scripts/core/save_schema.gd`, `autoload/progress.gd`, `scripts/core/round_result.gd`
- Test: `tests/unit/test_save_schema.gd` (ya da mevcut göç testi), `tests/unit/test_progress_bilge.gd` (yeni)

**Interfaces:**
- Consumes: `BilgeTurn.under_daily_cap`, `BilgeTurn.noted`.
- Produces:
  - Profil alanı `bilge_turns: {"day": int, "count": int}` (varsayılan `{"day": -1, "count": 0}`), ayar `settings.bilge_turns_enabled: bool` (varsayılan `true`); ikisi de `_fill_defaults` ile eski kayıtlara eklenir, sürüm 3 kalır.
  - `RoundResult.bilge: bool = false`.
  - `Progress.bilge_turn_allowed(profile_id: String, day: int) -> bool` — ayar açık ve günlük sınırın altında.
  - `Progress.note_bilge_turn(profile_id: String, day: int) -> void` — kaydeder.
  - Yıldız: `Progress._stars_of` `bilge == true` sonuçların yanlışını saymaz; ustalık (`_apply_outcomes`) bu sonuçları normal işler.
  - Gün değeri her yerde `SessionTimer.effective_day()`'den gelir (çağıran verir; Progress gün hesaplamaz).

- [x] **Step 1: Testler** — eski (alanları olmayan) kayıt yüklenince iki alan varsayılanla gelir ve sürüm 3 kalır; `bilge_turn_allowed` ayar kapalıyken false; aynı gün 2 notdan sonra false, ertesi gün true; `record_node` aynı sonuç listesinde Bilge turunun 3 yanlışı varken 3 yıldız verir (diğer turlar hatasız), aynı yanlışlar `bilge=false` olunca daha az yıldız verir; Bilge turunun ustalığa işlendiği (`n` arttığı) doğrulanır.
- [x] **Step 2: Çalıştır → FAIL.**
- [x] **Step 3: Uygula.**
- [x] **Step 4: İlgili test dosyaları → PASS.**
- [x] **Step 5: Commit** — `feat(bilge): kayıt alanları, günlük sınır ve yıldızdan muafiyet`

---

### Task 3: MiniGame Bilge kipi kancaları ve BilgeCorner deneme görünümü

**Files:**
- Modify: `scenes/games/mini_game.gd`, `scenes/components/bilge_corner.gd`
- Create: `scenes/components/bilge_board.gd` (kodla çizilen küçük tahta, yazısız)
- Test: `tests/integration/test_bilge_hooks.gd` (yalancı şablonla)

**Interfaces:**
- Produces (`MiniGame`):
  - `var bilge_mode: bool = false` — runner `setup`'tan **önce** atar.
  - `func supports_bilge() -> bool` — varsayılan `false`; `setup`'tan sonra çağrılır.
  - `func bilge_propose() -> void` — `await` edilir; Bilge'nin hatalı cevabını şablonun içinde yavaşça gösterir. Cevap sayılmaz: `answered` yaymaz, `attempts`/`wrong_count` değişmez, yanlış sesi çalmaz. Varsayılan boş.
  - `func bilge_explain() -> void` — `await` edilir; doğru cevaptan **sonra** (`_done` iken de) şablonun ipucu-1 görselini oynatır. Varsayılan boş.
  - `func bilge_finish() -> void` — `finished`'ı tur başına bir kez yayar.
  - `_submit_answer`: `bilge_mode` ve tur bitiyorsa övgü söylenmez (`last_praise_id = ""`) ve `finished` kendiliğinden yayılmaz; kilit süresi yine uygulanır. Yanlış cevap yolu değişmez.
  - `func _bilge_mark(c: Control) -> Control` — Bilge'nin seçtiği öğenin üstüne kodla çizilmiş, yazısız bir işaret (Bilge renginde halka ve küçük tüy) koyar; hareket azaltılmamışsa işaret `BILGE_SLOW_STEP_S` sürede yukarıdan süzülüp öğeye oturur ve hafifçe zıplar, azaltılmışsa anında belirir. İşaret `MOUSE_FILTER_IGNORE`'dur ve öğe silinince onunla gider.
- Produces (`BilgeCorner`):
  - `func set_trial(on: bool) -> void` — açılınca figür köşeden ekranın sol orta bölgesine (oyun alanının sol kenar boşluğu: x 24–300, dikey ortası 540) kayar, yanında `BilgeBoard` belirir, poz `thinking` olur; kapanınca köşeye döner ve tahta kalkar. Hareket azaltılmışsa anında. `func is_trial() -> bool`.
  - Konum sabitleri `bilge_corner.gd` içinde; tahta 1920×1080 tabanda en çok 220×160 px.

- [x] **Step 1: Testler** — yalancı şablon (`MiniGame` alt sınıfı, tek doğru düğmeli) ile: `bilge_mode` iken doğru cevapta `finished` kendiliğinden gelmez ve `last_praise_id == ""`; `bilge_finish()` iki kez çağrılınca `finished` bir kez gelir; `bilge_mode` kapalıyken davranış eskisi gibi (övgü + `finished`); `_bilge_mark` işareti eklenmiş ve dokunmayı yutmuyor; `BilgeCorner.set_trial(true)` sonrası `is_trial()` true, tahta görünür, `set_trial(false)` sonrası tahta yok; hareket azaltılmışken `set_trial` aynı karede son konuma geçer.
- [x] **Step 2: Çalıştır → FAIL.**
- [x] **Step 3: Uygula.**
- [x] **Step 4: Test → PASS; ayrıca `-gselect=test_mini_game` (varsa) ve bütün `tests/integration/test_*template*` dosyaları değişmeden PASS.**
- [x] **Step 5: Commit** — `feat(bilge): şablon kancaları, Bilge işareti ve deneme tahtası`

---

### Task 4: `count_choose` ve `balloon_pop` Bilge kipi

**Files:**
- Modify: `scenes/games/count_choose/count_choose.gd`, `scenes/games/balloon_pop/balloon_pop.gd`
- Test: `tests/integration/test_bilge_count_balloon.gd`

**Interfaces:**
- Consumes: Görev 3 kancaları; `BilgeTurn.count_mistake`, `BilgeTurn.arith_mistake`.
- `count_choose`:
  - `supports_bilge()`: yalnızca normal kip (`_phase == ""`, tahmin kipi değil) → true.
  - `bilge_propose()`: Bilge nesneleri sırayla sayar ve `count_mistake` değerine varır: değer `count`'tan küçükse son nesne(ler)i atlar (onluk dizilişte birlikler sırasının sonundakiler), büyükse son nesneyi bir kez daha sayar; her sayılan nesne hafifçe zıplar ve `vo.sayi.<n>` okunur (`MAX_VOICED_COUNT` üstünde ses yok); sonra `count_mistake` seçeneğine `_bilge_mark` konur. Hareket azaltılmışsa zıplama yok, sayma sesi yine okunur.
  - `bilge_explain()`: `_hint_count_aloud()`'ın `_done` iken de çalışan biçimi (bütün nesneler sayılır).
- `balloon_pop`:
  - `supports_bilge()`: her zaman true.
  - `bilge_propose()`: `arith_mistake` balonuna `_bilge_mark` konur ve balon hafifçe sallanır; patlamaz.
  - `bilge_explain()`: toplama/çıkarma ve küçük sayılarda (`MODEL_MAX`) somut model (`_show_model`) gösterilir; diğerlerinde boş döner.
- Bilge'nin işaretlediği seçeneğe çocuk dokunursa bu normal bir yanlış cevaptır (`_submit_answer(false)`); işaret yerinde kalır.

- [x] **Step 1: Testler** — her şablon için: Bilge kipinde `bilge_propose` sonrası işaretli seçenek beklenen hata değeri (ör. 7 nesne + seçenekler [6,7,8] → 6; `27+15` → 32 balonu), `attempts == 0`, `answered` yayılmamış; doğru seçeneğe dokunulunca `finished` gelmez, `bilge_explain` sonra `bilge_finish` ile gelir; işaretli seçeneğe dokunmak `answered(false)` yayar; tahmin kipindeki `count_choose` için `supports_bilge() == false`; hareket azaltılmışken `bilge_propose` 3 sn içinde biter.
- [x] **Step 2: Çalıştır → FAIL.**
- [x] **Step 3: Uygula.**
- [x] **Step 4: Bu test ve şablonların mevcut test dosyaları → PASS.**
- [x] **Step 5: Commit** — `feat(bilge): say-seç ve balon şablonlarında Bilge'nin denemesi`

---

### Task 5: `balance` ve `sort_bins` Bilge kipi

**Files:**
- Modify: `scenes/games/balance/balance.gd`, `scenes/games/sort_bins/sort_bins.gd`
- Test: `tests/integration/test_bilge_balance_sort.gd`

**Interfaces:**
- Consumes: Görev 3 kancaları; `BilgeTurn.relation_mistake`, `BilgeTurn.near_mistake`, `BilgeTurn.bin_mistake`.
- `balance`:
  - `supports_bilge()`: `scale/compare`, `scale/missing`, `number_line/find`, `number_line/place` → true; `scale/estimate` ve tahmin aşamaları false.
  - `bilge_propose()`: compare → `relation_mistake` kartına işaret (kefeler ters okunur; terazi eğilmez); missing ve find → `near_mistake` seçeneğine işaret; place → doğru çentiğin bir yanındaki çentiğe işaret (sol komşu, yoksa sağ).
  - `bilge_explain()`: compare + `item` → bire bir eşleme çizgileri (`_show_pairs`), compare sayılarla → boş (terazi doğru cevapta zaten eğilir); missing → dolu kefenin toplam kartı; number_line → komşu çentik etiketleri.
- `sort_bins`:
  - `supports_bilge()`: her zaman true (ders/kutu süzgeci runner'da `BilgeTurn.template_ok` ile yapılır).
  - `bilge_propose()`: Bilge öğeleri tepsi sırasıyla `BILGE_SLOW_STEP_S` aralıkla doğru kutularına yerleştirir, **bir öğeyi** (`bin_mistake`) yanlış kutuya koyar; bu öğe yanlış kutuda işaretli durur, mantıkta yerleşmemiş sayılır (`open_items()` yalnızca onu döner) ve oradan sürüklenebilir. Bilge'nin doğru yerleştirmeleri cevap sayılmaz (`answered` yaymaz).
  - Çocuk o öğeyi doğru kutuya bırakınca tur biter (Bilge kipinde `finished` runner'ı bekler); başka yanlış kutuya bırakırsa normal yanlıştır, öğe bırakıldığı yerden değil Bilge'nin kutusundan sürüklenmeye devam edebilir ya da tepsiye döner (uygulayıcı mevcut geri sekme davranışına en yakın olanı seçer ve testte sabitler).
  - `bilge_explain()`: öğe ve kutusu parlar (`_glow`), kutunun etiket sesi okunur.

- [x] **Step 1: Testler** — compare `3 < 5` → işaret `>` kartında; `=` → `>`; missing doğru 7 seçenekler [6,7,9] → 6; place doğru çentik 0 → işaret 1. çentikte; sort_bins 4 öğe 2 kutu: `bilge_propose` sonrası 3 öğe doğru kutuda, `open_items()` tek öğe ve görünümü yanlış kutunun içinde; o öğeyi doğru kutuya bırakmak (`_debug_drop`) doğru cevap; `attempts` öneri sırasında 0; `scale/estimate` için `supports_bilge() == false`.
- [x] **Step 2: Çalıştır → FAIL.**
- [x] **Step 3: Uygula.**
- [x] **Step 4: Bu test ve şablonların mevcut test dosyaları → PASS.**
- [x] **Step 5: Commit** — `feat(bilge): terazi, sayı doğrusu ve kutulara ayırmada Bilge'nin denemesi`

---

### Task 6: LessonRunner Bilge turu akışı ve satırları

**Files:**
- Modify: `scenes/ui/lesson_runner.gd`, `content/voice_lines.tr.json`
- Test: `tests/integration/test_bilge_turn_flow.gd`

**Interfaces:**
- Consumes: Görev 1 (`BilgeTurn.bilge_index`, `round_ready`), Görev 2 (`Progress.bilge_turn_allowed`, `note_bilge_turn`, `RoundResult.bilge`), Görev 3–5 kancaları, `BilgeCorner.set_trial`, `SessionTimer.effective_day()`.
- Yeni seslendirme satırları (`voice_lines.tr.json`, metin = altyazı):
  - `vo.bilge.deneme.ben_deneyeyim`: "Ben deneyeyim!"
  - `vo.bilge.deneme.sence`: "Sence Bilge doğru mu yaptı? Doğrusunu sen göster!"
  - `vo.bilge.deneme.hay_aksi.1`: "Hay aksi, karıştırdım! Sağ ol!"
  - `vo.bilge.deneme.hay_aksi.2`: "Aa, şimdi gördüm! Teşekkür ederim!"
  - `vo.bilge.deneme.hay_aksi.3`: "Doğrusu buymuş! Sağ ol!"
  - `vo.bilge.deneme.birlikte_bakalim`: "Birlikte bakalım."
- Akış:
  1. `_begin`'de review değilse `_bilge_index = BilgeTurn.bilge_index(node_id, rounds)`.
  2. `_load_round`: giriş `retry == false` ve `index == _bilge_index` ise ve `BilgeTurn.round_ready(_played_results(), <turun çıktılarının canlı kayıtları>)` ve `progress.bilge_turn_allowed(profile, day)` ise `game.bilge_mode = true` atanır, sonra `setup`. `setup` sonrası `supports_bilge()` false ise `bilge_mode = false` ve tur normal oynar (sayaç artmaz).
  3. Bilge turunda: girdi tutulur (`runner_hold`), turun yönergesi okunur, `progress.note_bilge_turn`, `_bilge.set_trial(true)` + `ben_deneyeyim`, `await game.bilge_propose()`, `_bilge.set_trial(false)`, `sence` okunur, tekrar dinle satırı `sence` olur, girdi bırakılır.
  4. Yanlışlar: 1. yanlış → `sfx.wrong` ve "tekrar dene" yok; `birlikte_bakalim` + `show_hint(1)`; 2. yanlış → `vo.genel.cozum` + `show_hint(2)`, tur yardımlı, **sona yeniden ekleme yok**.
  5. Doğru (tur bitti): yardımsızsa `surprised` pozu → `hay_aksi.<k>` (k = `((day + o günkü Bilge turu sayısı - 1) % 3) + 1`; sayı `note_bilge_turn` sonrası değerdir) → `cheer` pozu → `await game.bilge_explain()` → `game.bilge_finish()`; yardımlıysa doğrudan `game.bilge_finish()`.
  6. `_on_finished`: sonuç `r.bilge = true`; ustalık normal işlenir.
  7. Ev düğmesi, süre dolması ve `_gen` değişimi her `await` sonrası `_stale` ile kontrol edilir; `set_trial(false)` çıkışta da çağrılır.

- [x] **Step 1: Testler** (yalancı anlatıcı ve `step_delay = 0`; fikstür: `tests/fixtures/bilge_lesson/` altında seçilen bir 2. sınıf matematik düğümü kimliğiyle 4 turlu küçük ders, son tur `count_choose`; ustalık kayıtları test içinde hazırlanır):
  - koşullar sağlanınca son tur Bilge turu olur, satır sırası `ben_deneyeyim`, `sence`, (doğru) `hay_aksi.1`; sonuç `bilge == true`;
  - önceki turlardan birinde 2 yanlış varsa Bilge turu yok;
  - ayar kapalıyken yok; aynı gün 2 turdan sonra üçüncü durakta yok;
  - review'da yok; retry turunda yok;
  - Bilge turunda 1 yanlış: "tekrar dene" satırı çalmaz, `birlikte_bakalim` çalar; 2 yanlış: kuyruk uzunluğu değişmez;
  - Bilge turunda yanlışlar olsa da durak 3 yıldız (diğer turlar hatasız);
  - Bilge hamlesi sırasında ev düğmesi: hata yok, `set_trial` kapalı, ustalık kaydedilir.
- [x] **Step 2: Çalıştır → FAIL.**
- [x] **Step 3: Uygula; `ContentValidator` içerik testleri PASS kalır.**
- [x] **Step 4: Bu test + `test_lesson_runner*` + `test_content*` → PASS.**
- [x] **Step 5: Commit** — `feat(bilge): derste Bilge'nin deneme turu akışı`

---

### Task 7: B2 — Bilge'nin küçük istekleri

**Files:**
- Create: `scripts/core/bilge_wish.gd`, `scenes/components/wish_balloon.gd` (+ `.tscn` gerekiyorsa)
- Modify: `scenes/ui/world_map.gd` (+ `.tscn`), `scenes/ui/region_path.gd` (+ `.tscn`), `autoload/app_state.gd`, `content/voice_lines.tr.json`
- Test: `tests/unit/test_bilge_wish.gd`, `tests/integration/test_wish_balloon.gd`

**Interfaces:**
- `class_name BilgeWish` (static):
  - `can_show(shown_this_session: bool, near_end: bool, locked: bool) -> bool` — üçü de false iken true.
  - `pick_map(day: int, regions: PackedStringArray) -> Dictionary` — adaylar: profilin sınıfında içeriği olan her ders bölgesi (`{"kind": "region", "target": <subject>}`) ve Ağaç Evi (`{"kind": "tree_house", "target": ""}`); seçim `adaylar[day % adaylar.size()]`; aday yoksa `{}`.
  - `pick_path(day: int, built: PackedStringArray) -> Dictionary` — yalnızca bu patikada **kurulmuş** yapı anahtarları; `{"kind": "toy", "target": built[day % built.size()]}`; boşsa `{}`.
  - `voice_for(kind: String) -> String` — `region` → `vo.bilge.istek.bolge`, `tree_house` → `vo.bilge.istek.agac_evi`, `toy` → `vo.bilge.istek.yapi`.
- `AppState`: `var wish_shown: bool` — `select_profile`'da false olur; balon görününce true.
- Yeni satırlar: `vo.bilge.istek.bolge` "Hadi buraya gidelim mi?", `vo.bilge.istek.agac_evi` "Ağaç Evi'ne bir bakalım mı?", `vo.bilge.istek.yapi` "Şuna bir dokunsak mı?", `vo.bilge.istek.oldu` "Ne güzel oldu!"
- `WishBalloon`: kodla çizilmiş durgun düşünce balonu; içinde hedefin görseli (bölge simgesi / `ui` Ağaç Evi simgesi / yapının dokusu; yoksa yer tutucu), yazı yok; dokunma alanı ≥ `TOY_MIN_TARGET`. Haritada ve patikada `BilgeCorner` sol altta durur; balon onun üstündedir.
- Davranış: sahnenin giriş satırı bittikten sonra `can_show` doğruysa balon belirir (sessiz). Çocuk balona ya da Bilge'ye dokununca istek satırı okunur (tekrar dokunuşta yine okunur; kendiliğinden tekrar yok). Çocuk isteği yaparsa (o bölgeye girer, Ağaç Evi'ne girer, o yapıya dokunur) Bilge bir kez `cheer` + `vo.bilge.istek.oldu` (bölge/Ağaç Evi için yeni sahnede değil, sahneden çıkarken değil: yalnızca patikadaki yapı dokunuşunda anında; bölge ve Ağaç Evi isteklerinde teşekkür yok, balon yalnızca kalkar). Balon sahneden çıkınca kalkar ve oturumda yeniden çıkmaz.

- [x] **Step 1: Testler** — `can_show` tablo testi; `pick_path` kurulmamış yapı asla dönmez, boş listede `{}`; `pick_map` gün 0/1/2'de farklı adaylar sırayla; haritaya girişte balon bir kez görünür, ikinci girişte görünmez; `BreakAdvisor.near_end(remaining)` doğruyken görünmez; balona dokunmak `vo.bilge.istek.*` okutur ve Bilge kendiliğinden hiçbir satır okumaz (5 sn bekle, yalancı anlatıcıda satır yok); patikada kurulmuş yapı yoksa balon yok; istenen yapıya dokununca `vo.bilge.istek.oldu` bir kez ve balon kalkar; balon `Label` içermez.
- [x] **Step 2: Çalıştır → FAIL.**
- [x] **Step 3: Uygula.**
- [x] **Step 4: Bu testler + `test_world_map*` + `test_region*` → PASS.**
- [x] **Step 5: Commit** — `feat(bilge): haritada ve patikada Bilge'nin küçük istekleri`

---

### Task 8: Veli ayarı, yasak taraması, belgeler ve asset partisi

**Files:**
- Modify: `scenes/ui/parent_panel.gd`, `content/strings.tr.json`, `tests/unit/test_motivation_guards.gd`, `docs/superpowers/specs/2026-12-05-motivasyon-ve-merak-design.md`, `docs/qa-checklist.md`, `tools/ui_screenshots.gd`, `asset-requests/README.md`
- Create: `asset-requests/105-bilge-deneme-seslendirme.md`

**Interfaces:**
- Veli paneli Ayarlar sekmesi: "Bilge'nin deneme turları" aç/kapa (`settings.bilge_turns_enabled`), altında tek cümle açıklama: "2. ve 3. sınıfta Matematik ve Fen Bilimleri duraklarında Bilge ara sıra bir soruyu dener ve yanılır; çocuk doğrusunu gösterir." Yalnızca en az bir profil 2. ya da 3. sınıfsa görünür. Metinler `strings.tr.json` içinde (`parent.bilge_turns`, `parent.bilge_turns_desc`).
- `test_motivation_guards.gd`: `vo.bilge.*` satırlarında `özled|bekliyorum|üzüldüm|yarın` yok; `bilge_wish.gd` gelecekteki yapı göstermez (Görev 7 testine ek olarak içerik taraması); yeni satırların hepsi `voice_lines.tr.json`'da.
- 105 partisi: Görev 6 ve 7'deki 10 satır, mevcut 101/104 biçiminde (anahtar, metin, ton notu); "öğretmen gözden geçirmesi" sütunu; VoxCPM2 notu; üretim yalnızca Emrah'ın onayıyla. README satırı "⏳ Bekliyor (sahip onayı)".
- Spec'e "Uygulama notu (M3, 2026-12-06)": Bilge turu durağın son uygun turudur (gerekçe sayılarla), sort_bins madde hâlleri süzgeci, ayar cihaz geneli, B2 hedefleri (bölge, Ağaç Evi, kurulmuş yapı) ve teşekkür yalnızca yapı dokunuşunda.
- QA: "Motivasyon M3" bölümü: Bilge turu görme yolu (2. sınıf profil, seçilen duraklardan biri, önceki turlar hatasız), yanlış düzeltme, ayar kapalı, günlük 2 sınırı, hareketi azalt, balon bir kez, balonun sessizliği.
- Ekran görüntüleri: `19_bilge_trial` (deneme tahtası ve işaret), `20_wish_balloon_map`.

- [x] **Step 1: Önce test** — ayar görünürlüğü (yalnızca 1. sınıf profiller varken gizli, 2. sınıf eklenince görünür), aç/kapa kaydı; yasak taraması.
- [x] **Step 2: Çalıştır → FAIL.**
- [x] **Step 3: Uygula, belgeleri yaz, ekran görüntülerini al ve bak.**
- [x] **Step 4: Tam test paketi** — `godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gexit` → hepsi PASS, uyarı yok. `godot --headless --path . -s res://tools/missing_assets.gd` yeni satırları eksik ses olarak listeler (beklenen).
- [x] **Step 5: Commit** — `feat(bilge): veli ayarı, yasak taraması, 105 partisi ve QA`
