# Motivasyon M1b — Veli Tarafı Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Veli ilk profil kurulurken günlük süre sınırını ve altyazıyı kendisi seçer; veli panelinde her çocuğun bugünkü dakikası görünür; oturum sonundan gelen veli önce "bugün ne yaptı" satırını ve bir evde önerisini görür.

**Architecture:** Çocuk başına günlük saniye, cihazın tek kullanım kaydının (`usage`) içinde tutulur; sınır yine cihaz başınadır. Seçim ve öneri mantığı saf fonksiyon olarak `scripts/core/parent_summary.gd`'ye eklenir. İlk kurulum ayrı bir yetişkin ekranıdır (`first_setup`) ve veli kapısının arkasında açılır.

**Tech Stack:** Godot 4.7, statik tipli GDScript, GUT.

**Spec:** `docs/superpowers/specs/2026-12-05-motivasyon-ve-merak-design.md` (PR #75 dalında), Katman 1b; karar S9. Ana spec §3.6.

**Dal:** `feat/motivasyon-m1b`, `feat/motivasyon-m1` üzerinden açılır (M1'in `session_end.gd` ve `session_timer.gd` değişikliklerine dayanır).

## Global Constraints

- Kullanıcıya görünen bütün metinler `content/strings.tr.json` içindedir; kodda sabit metin yok. Yetişkin ekranları (veli kapısının arkası) seslendirilmez; çocuğa giden yönergeler seslendirilir.
- Ders adları hep tam ve büyük harfle: Matematik, Türkçe, Hayat Bilgisi, Fen Bilimleri.
- Günlük süre sınırı cihaz başınadır. Hiçbir yeni özellik sayacı durdurmaz ve sınırı aşmanın yolu olamaz.
- İlk kurulumda süre seçeneklerinden hiçbiri önceden seçili değildir. "Sınırsız" uyarı ya da suçluluk metni olmadan seçilir.
- Kardeşler karşılaştırılmaz: yıldız, yapı ya da süs sayısı yan yana gösterilmez (dakika satırı spec'in istediği tek istisnadır; sıralama ya da vurgu yoktur, profil sırasıyla gösterilir).
- Ağ isteği, analitik, bildirim yok.
- GDScript statik tipli; saf mantık `scripts/core/` altında; tanımlayıcılar İngilizce, yorumlar Türkçe.
- Kayıt şeması sürümü değişmez (3). Eksik alanlar varsayılanla dolar.
- Testler sıralı çalışır: aynı anda tek `godot` süreci (`pgrep -ix godot` boş olmalı).
- Odaklı test komutu: `godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gselect=<dosya>.gd -gexit`

## Review Focus

1. Eski kayıt (`usage` içinde `profiles` yok, `settings` içinde `limit_chosen` yok) açılınca hata çıkmaz; alanlar varsayılanla dolar. → Task 1 ve Task 3 testleri.
2. Gün değişince çocuk başı saniyeler de sıfırlanır; "günü sıfırla" gelecekteki günün çocuk saniyelerini de temizler. → Task 1.
3. Çocuk veli kapısında "Geri"ye basarsa kurulum atlanır, çocuk haritaya geçer ve sınır bugünkü gibi kapalı kalır; kurulum ekranına kapısız girilemez. → Task 3.
4. Bugün hiçbir ders oynanmamışsa ya da çocuğun sınıfında öneri yoksa "Bugün" kartı boş ya da bozuk görünmez. → Task 2 ve Task 4.
5. Profil silinince ya da tek profil varken çocuk başı satır yanlış ad ya da yinelenen bilgi göstermez. → Task 4.

---

### Task 1: Çocuk başı günlük süre

**Files:**
- Modify: `scripts/core/save_schema.gd` (`new_usage`, `_normalize`)
- Modify: `autoload/session_timer.gd`
- Modify: `scripts/core/day_reset.gd`
- Modify: `autoload/app_state.gd` (`select_profile`)
- Test: `tests/unit/test_session_timer.gd`, `tests/unit/test_save_schema.gd`, `tests/unit/test_day_reset.gd`

**Interfaces:**
- Produces: `SaveSchema.new_usage() -> {"day": 0, "seconds": 0, "unlocked_day": -1, "profiles": {}}`; `profiles` = profil kimliği -> o gün oynanan saniye (int).
- Produces: `SessionTimer.start(profile_id: String = "") -> void` (sayaç o profile yazar; "" ise yalnızca toplam), `SessionTimer.used_seconds_of(profile_id: String) -> int` (bugün; yoksa 0).
- Produces: `AppState.select_profile(id)` sayacı `session_timer.start(id)` ile başlatır.

- [ ] **Step 1: Başarısız testleri yaz**

`test_session_timer.gd` içine:
```gdscript
func test_seconds_counted_per_profile() -> void:
	_t.start("p1")
	_t.tick(90.0)
	_t.stop()
	_t.start("p2")
	_t.tick(30.0)
	assert_eq(_t.used_seconds_of("p1"), 90)
	assert_eq(_t.used_seconds_of("p2"), 30)
	assert_eq(_t.used_seconds(), 120)
	assert_eq(_t.used_seconds_of("p9"), 0)

func test_per_profile_seconds_reset_on_new_day() -> void:
	_t.start("p1")
	_t.tick(90.0)
	_t.clock.fixed_day = 101
	assert_eq(_t.used_seconds_of("p1"), 0)
	assert_eq(_t.used_seconds(), 0)

func test_start_without_profile_counts_total_only() -> void:
	_t.start()
	_t.tick(10.0)
	assert_eq(_t.used_seconds(), 10)
	assert_eq((_save.data["usage"]["profiles"] as Dictionary).size(), 0)
```
`test_save_schema.gd` içine: eski biçimli `usage` (`{"day": 5, "seconds": 7.0, "unlocked_day": -1}`) göç edince `profiles == {}` olur; `{"profiles": {"p1": 12.0}}` JSON'dan gelince `typeof(... ["p1"]) == TYPE_INT`.
`test_day_reset.gd` içine: `usage.day` bugünden ilerideyse `usage.profiles` boşalır.

- [ ] **Step 2: Testleri çalıştır, başarısız olduklarını gör**

Run: odaklı komut, `-gselect=test_session_timer.gd`, sonra `test_save_schema.gd`, `test_day_reset.gd`.
Expected: FAIL (`used_seconds_of` yok, `profiles` anahtarı yok).

- [ ] **Step 3: Uygula**

`tick` toplamla aynı tam saniyeyi `usage.profiles[profile_id]`'ye ekler (toplam = profillerin toplamı, profil verildiyse). `_usage()` yeni günde `profiles`'ı da boşaltır ve eksikse ekler. `_normalize` `usage.profiles` değerlerini int yapar. `DayReset.apply` gelecekteki günün `seconds`'ıyla birlikte `profiles`'ı da boşaltır. Mevcut `start()` çağrıları bozulmaz (varsayılan parametre).

- [ ] **Step 4: Testleri çalıştır, geçtiklerini gör**

Expected: üç dosya PASS; `test_profile_flow.gd` ve `test_parent_flow.gd` de PASS.

- [ ] **Step 5: Commit**

```bash
git add scripts/core/save_schema.gd autoload/session_timer.gd scripts/core/day_reset.gd autoload/app_state.gd tests/unit/test_session_timer.gd tests/unit/test_save_schema.gd tests/unit/test_day_reset.gd
git commit -m "feat(sure): çocuk başı günlük saniye (sınır cihaz başına kalır)"
```

### Task 2: Süre önerisi ve evde önerisi seçimi (saf mantık)

**Files:**
- Modify: `scripts/core/parent_summary.gd`
- Modify: `scripts/core/motivation_config.gd`
- Test: `tests/unit/test_parent_summary.gd`

**Interfaces:**
- Produces: `MotivationConfig.SUGGESTED_LIMIT_G1 = 15`, `MotivationConfig.SUGGESTED_LIMIT_G23 = 20`, `MotivationConfig.SETUP_LIMITS: Array[int] = [10, 15, 20, 30, 0]` (0 = Sınırsız, en sonda).
- Produces: `ParentSummary.suggested_limit(grades: Array[int]) -> int` — en küçük sınıf 1 ise 15, aksi halde 20; liste boşsa 15.
- Produces: `ParentSummary.pick_home_activity(rows: Array[Dictionary], subjects_today: PackedStringArray, day: int) -> Dictionary` — `rows` `HomeActivities.rows_for_grade` çıktısı. Bugün oynanan derslerin ilki sırayla denenir; o dersin satırları varsa onlardan, yoksa sonraki dersten, hiçbirinde yoksa bütün satırlardan seçilir. Seçim `day % aday_sayısı` (aynı gün hep aynı öneri, günler arasında değişir; şans yok). `rows` boşsa `{}`.

- [ ] **Step 1: Başarısız testleri yaz**

```gdscript
func test_suggested_limit_by_youngest_grade() -> void:
	assert_eq(ParentSummary.suggested_limit([1]), 15)
	assert_eq(ParentSummary.suggested_limit([3, 1, 2]), 15)
	assert_eq(ParentSummary.suggested_limit([2, 3]), 20)
	assert_eq(ParentSummary.suggested_limit([]), 15)

func test_pick_home_activity_prefers_subject_played_today() -> void:
	var rows: Array[Dictionary] = [
		{"code": "MAT.1", "subject": "matematik", "text": "m1"},
		{"code": "T.1", "subject": "turkce", "text": "t1"},
		{"code": "T.2", "subject": "turkce", "text": "t2"},
	]
	assert_eq(str(ParentSummary.pick_home_activity(rows, PackedStringArray(["turkce"]), 10)["text"]), "t1")
	assert_eq(str(ParentSummary.pick_home_activity(rows, PackedStringArray(["turkce"]), 11)["text"]), "t2")
	assert_eq(str(ParentSummary.pick_home_activity(rows, PackedStringArray(["fen", "matematik"]), 7)["text"]), "m1")

func test_pick_home_activity_falls_back_and_handles_empty() -> void:
	var rows: Array[Dictionary] = [{"code": "MAT.1", "subject": "matematik", "text": "m1"}]
	assert_eq(str(ParentSummary.pick_home_activity(rows, PackedStringArray(), 3)["text"]), "m1")
	assert_eq(ParentSummary.pick_home_activity([] as Array[Dictionary], PackedStringArray(["turkce"]), 3), {})
```

- [ ] **Step 2: Çalıştır, FAIL gör** (`-gselect=test_parent_summary.gd`).

- [ ] **Step 3: İki fonksiyonu ve sabitleri ekle.**

- [ ] **Step 4: Çalıştır, PASS gör.**

- [ ] **Step 5: Commit**

```bash
git add scripts/core/parent_summary.gd scripts/core/motivation_config.gd tests/unit/test_parent_summary.gd
git commit -m "feat(veli): süre önerisi ve günün evde önerisi seçimi"
```

### Task 3: İlk kurulum ekranı

**Files:**
- Create: `scenes/ui/first_setup.gd`, `scenes/ui/first_setup.tscn`
- Modify: `scripts/core/save_schema.gd` (`default_settings`: `"limit_chosen": false`)
- Modify: `autoload/app_state.gd` (`SCENES` içine `"first_setup"`)
- Modify: `scenes/ui/profile_create.gd` (`confirm`)
- Modify: `content/strings.tr.json`
- Test: `tests/integration/test_first_setup.gd` (yeni), `tests/integration/test_profile_flow.gd`

**Interfaces:**
- Consumes: `ParentSummary.suggested_limit`, `MotivationConfig.SETUP_LIMITS` (Task 2).
- Produces: `settings.limit_chosen: bool` — veli kurulumu bir kez tamamlayınca true.
- Produces: `first_setup` sahnesi: `choose_limit(minutes: int) -> void`, `set_subtitles(on: bool) -> void`, `confirm() -> void`, `done_button() -> Button`, `selected_limit() -> int` (-1 = seçilmedi), `suggested_minutes() -> int`.

**Akış:** `profile_create.confirm()` profili oluşturup seçtikten sonra `settings.limit_chosen` false ise `app.goto("parent_gate", {"next": {"scene": "first_setup", "args": {}}, "back": "world_map"})`; true ise bugünkü gibi `app.enter_after_profile()`. Kapıda "Geri" → `world_map` (kilitliyse AppState zaten `session_end`'e çevirir). Kurulum atlanırsa `limit_chosen` false kalır; bir sonraki profil oluşturmada yeniden sorulur, başka yerde sorulmaz.

**Ekran (yetişkin, seslendirilmez; veli paneliyle aynı kart ve yazı ölçeği):**
- Başlık: `setup.title` = "Kısa bir ayar".
- Süre kartı: `setup.limit_question` = "Günlük oyun süresi ne kadar olsun?"; düğmeler `SETUP_LIMITS` sırasıyla, metinleri mevcut `parent.limit_min` / `parent.limit_off`; hiçbiri basılı başlamaz (tek seçimli grup, `allow_unpress` yok). Önerilen düğmenin altında küçük `setup.suggested` = "Önerimiz" etiketi; kartta `setup.limit_shared` = "Süre bütün çocuklar için ortaktır. Daha sonra Veli Paneli'ndeki Süre bölümünden değiştirebilirsiniz."
- Altyazı kartı: `setup.subtitles` = "İşitme desteği için altyazıyı her zaman göster" (CheckButton, kapalı başlar; `settings.show_text_g1`'e yazılır — 2. ve 3. sınıfta altyazı zaten görünür, bu seçenek 1. sınıfı da açar).
- `setup.done` = "Tamam" düğmesi süre seçilene kadar pasif.
- `confirm()`: `daily_limit_min`, `show_text_g1`, `limit_chosen = true` yazılır, kaydedilir, `app.enter_after_profile()`.
- Önerilen süre `suggested_limit(bütün profillerin sınıfları)`.

- [ ] **Step 1: Başarısız testleri yaz** (`test_first_setup.gd`; `test_profile_flow.gd`'deki kurulum düzeni örnek alınır)

Test adları ve iddiaları:
- `test_no_limit_preselected_and_done_disabled`: açılışta `selected_limit() == -1`, `done_button().disabled == true`, süre düğmelerinin hiçbiri `button_pressed` değil.
- `test_suggestion_follows_youngest_grade`: profiller 2. ve 3. sınıf → `suggested_minutes() == 20`; 1. sınıf eklenince yeni sahnede 15.
- `test_confirm_saves_choices_and_enters_game`: `choose_limit(20)`, `set_subtitles(true)`, `confirm()` → `settings.daily_limit_min == 20`, `show_text_g1 == true`, `limit_chosen == true`, sahne `world_map`.
- `test_unlimited_is_a_plain_choice`: `choose_limit(0)` → `done_button().disabled == false`; confirm sonrası `daily_limit_min == 0`, `limit_chosen == true`.
- `test_profile_create_routes_through_gate_once`: `limit_chosen` false iken profil oluşturma `parent_gate`'e gider, kapının `args.next.scene == "first_setup"` ve `args.back == "world_map"`; `limit_chosen` true iken doğrudan `world_map`.
- `test_old_save_gets_limit_chosen_false`: `settings` içinde anahtar yoksa göç sonrası `limit_chosen == false`.
- Metin taraması: `setup.*` değerlerinde "önemle", "zararlı", "dikkat" gibi suçlayıcı sözcük yok (sınırsız seçeneği suçluluk vermez).

- [ ] **Step 2: Çalıştır, FAIL gör** (`-gselect=test_first_setup.gd`).

- [ ] **Step 3: Sahneyi, akışı, ayarı ve metinleri ekle.**

- [ ] **Step 4: Çalıştır, PASS gör** (`test_first_setup.gd`, `test_profile_flow.gd`, `test_save_schema.gd`, `test_a11y_screens.gd`).

- [ ] **Step 5: Commit**

```bash
git add scenes/ui/first_setup.gd scenes/ui/first_setup.tscn scenes/ui/first_setup.gd.uid scripts/core/save_schema.gd autoload/app_state.gd scenes/ui/profile_create.gd content/strings.tr.json tests/integration/test_first_setup.gd tests/integration/test_first_setup.gd.uid tests/integration/test_profile_flow.gd
git commit -m "feat(veli): ilk kurulumda günlük süre ve altyazı sorusu"
```

### Task 4: Veli paneli — çocuk başı dakika ve "Bugün" kartı

**Files:**
- Modify: `scenes/ui/parent_panel.gd` (Süre bölümü)
- Modify: `scenes/ui/session_end.gd` (`open_parent_gate`)
- Modify: `content/strings.tr.json`
- Modify: `docs/qa-checklist.md`
- Test: `tests/integration/test_parent_flow.gd`, `tests/integration/test_session_end.gd`

**Interfaces:**
- Consumes: `SessionTimer.used_seconds_of` (Task 1), `ParentSummary.pick_home_activity` (Task 2), `Progress.subjects_on_day(profile_id, day)`.
- Produces: `parent_panel.enter({"tab": "time", "today": true})` Süre bölümünün en üstüne "Bugün" kartını koyar (yalnızca bu girişte; panel içinde başka bölüme geçip dönünce kart kalkar). Sorgular: `today_card_visible() -> bool`, `today_text() -> String`, `today_home_text() -> String` ("" = öneri yok), `child_minutes_text() -> String` ("" = tek profil).
- Produces: `session_end.open_parent_gate()` → `{"next": {"scene": "parent_panel", "args": {"tab": "time", "today": true}}, "back": "profile_select"}`.

**Bugün kartı** (oturum sonundaki çocuk, yani `app.profile_id`):
- `parent.today_title` = "Bugün".
- Ders varsa `parent.today_subjects` = "{name} bugün {subjects} çalıştı." — dersler `subject.*` adlarıyla, iki ders "A ve B", üç ve üstü "A, B ve C" (`parent.and` = "ve").
- Ders yoksa `parent.today_none` = "{name} bugün henüz bir durak bitirmedi." 
- Öneri varsa `parent.today_home` = "Evde birlikte deneyebilirsiniz:" ve altında öneri metni. Öneri `ParentSummary.pick_home_activity(home_activity_rows() (o çocuğun sınıfı), subjects_on_day, bugün)`. Yoksa bu iki satır hiç eklenmez.
- Kart sırası: Bugün kartı → süre kartı (kullanım satırı ve "Bugünlük süreyi aç" burada, aşağıda kalır) → günü sıfırla kartı. Bölüm 1920×1080'de taşarsa içerik kendi kaydırma kutusunda kayar; sayfa kaymaz kuralı korunur.

**Çocuk başı dakika** (süre kartında, kullanım satırının altında, yalnızca 2+ profil varsa): `parent.usage_by_child` = "{name}: {min} dk" öğeleri profil sırasıyla " · " ile birleşir; dakika aşağı yuvarlanır (`ParentSummary.usage` ile aynı). Vurgu, sıralama ya da renk farkı yok.

**Metin düzeltmeleri:** `subject.fen` = "Fen Bilimleri" (ders adı kuralı). `parent.show_text_g1` = "Altyazıyı her zaman göster (1. sınıf dahil)" — ilk kurulumdaki seçenekle aynı anlam. `subject.fen`'in kullanıldığı düğme ve etiketlerin taşmadığı `test_a11y_screens.gd` ve ekran görüntüsüyle doğrulanır.

- [ ] **Step 1: Başarısız testleri yaz** (`test_parent_flow.gd`, `test_session_end.gd`)

- `test_session_end_opens_panel_today`: oturum sonu düğmesi kapıya `next.args == {"tab": "time", "today": true}` verir.
- `test_today_card_names_subjects`: profil `p1` (takma ad "Ece", 1. sınıf), bugün `MAT.` ve `T.` önekli birer çıktı `last_day` = bugün → `today_text() == "Ece bugün Matematik ve Türkçe çalıştı."`; `today_home_text()` boş değil.
- `test_today_card_without_play`: bugün çıktı yok → `today_text()` `parent.today_none` metni; kart görünür.
- `test_today_card_only_from_session_end`: `enter({"tab": "time"})` → `today_card_visible() == false`; `today: true` ile girip `select_tab("sound")` ve `select_tab("time")` → kart yok.
- `test_unlock_stays_below_today_card`: kart görünürken `unlock_button()`'ın global y'si kartın alt kenarından büyük.
- `test_child_minutes_listed_for_two_profiles`: iki profil, `usage.profiles = {"p1": 600, "p2": 125}` → `child_minutes_text()` "Ece: 10 dk · <ikinci ad>: 2 dk"; tek profilde "".
- `test_fen_subject_full_name`: `Strings.t("subject.fen") == "Fen Bilimleri"`.

- [ ] **Step 2: Çalıştır, FAIL gör.**

- [ ] **Step 3: Paneli, oturum sonu geçişini ve metinleri uygula.** `docs/qa-checklist.md`'ye "Motivasyon M1b — veli tarafı (Emrah, cihazda)" başlığıyla 5 adım ekle: ilk kurulumda seçili seçenek yok ve öneri görünüyor; kapıda Geri kurulumu atlar; iki çocukla dakikalar ayrı; oturum sonundan gelince Bugün kartı üstte ve "Bugünlük süreyi aç" altta; Fen Bilimleri adı panelde taşmıyor.

- [ ] **Step 4: Çalıştır, PASS gör** (`test_parent_flow.gd`, `test_session_end.gd`, `test_a11y_screens.gd`, `test_contrast.gd`, `test_motivation_guards.gd`).

- [ ] **Step 5: Commit**

```bash
git add scenes/ui/parent_panel.gd scenes/ui/session_end.gd content/strings.tr.json docs/qa-checklist.md tests/integration/test_parent_flow.gd tests/integration/test_session_end.gd
git commit -m "feat(veli): çocuk başı dakika ve oturum sonundan gelen veliye Bugün kartı"
```

---

## Kapsam dışı (karar)

- **Bilge'nin deneme turları aç/kapa ayarı** (spec Katman 1b son madde) M3'e bırakılır: ayarlayacağı özellik M3'te gelir; şimdi eklenen anahtar hiçbir şeyi değiştirmezdi. M3 planı bu ayarı içerir.
- Yeni ses satırı gerekmez: kurulum yetişkin ekranıdır; çocuk kapıda mevcut `vo.genel.veli_cagir` satırını duyar.
