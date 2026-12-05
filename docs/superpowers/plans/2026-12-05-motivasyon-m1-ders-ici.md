# Motivasyon M1 — Dersin içi: ritim ve geri bildirim — Uygulama Planı

> **Ajanlar için:** GEREKLİ ALT SKILL: Görevleri tek tek uygulamak için superpowers:subagent-driven-development kullanılır. Adımlar onay kutusuyla (`- [ ]`) izlenir.

**Amaç:** Spec Katman 1'i (R1–R8, R11) uygulamak. Çocuk beklemeden oynar, ne yaptığını söyleyen övgüyü duyar, Bilge tepki verir, süre dolmadan uyarılır ve oturum sakin biter.

**Mimari:** Kararlar `scripts/core/` altında saf ve test edilebilir yardımcılarda verilir: övgü seçimi, kesme kuralı, genel satırın kısalması, mola kararı, gün özeti. Sahneler bu yardımcıları çağırır. Eşiklerin hepsi `motivation_config.gd`'de durur. Yeni ses satırları `content/voice_lines.tr.json`'a girer. Ses dosyası gelene kadar `Narrator` TTS'e düşer.

**Teknoloji:** Godot 4.7.2, GDScript (statik tipli), GUT 9.7.

**Spec:** `docs/superpowers/specs/2026-12-05-motivasyon-ve-merak-design.md` (§2 Katman 1, §3, §4, §8). Karar günlüğü: `docs/reviews/2026-12-05-motivasyon-uzman-istisaresi.md`.

**Dal:** `feat/motivasyon-m1`, `main`'den açılır. PR: Emrah birleştirir.

## Global Kısıtlar
- Ağ isteği, analitik, reklam ve satın alma yok. Yeni izin eklenmez.
- Kullanıcıya görünen bütün metinler `content/strings.tr.json` ya da `content/voice_lines.tr.json` içinde durur. Kodda sabit metin olmaz. Bütün yönergeler seslendirilir.
- Seri, geri sayım, "az kaldı", "bir durak daha", "bir tur daha", "yarın" sözleri yok. Bilge satırlarında özlem, bekleme ya da üzüntü yok.
- Ses ve parıltı, art arda gelen doğrularla yükselmez.
- Hiçbir değişiklik `SessionTimer` sayacını durdurmaz ve süre sınırını uzatmaz.
- GDScript statik tipli yazılır. `class_name` yalnızca paylaşılan tiplerde kullanılır. Dosya adları `snake_case`. Yorumlar Türkçe, tanımlayıcılar İngilizce.
- Ders adları tam ve büyük harfle yazılır: Matematik, Türkçe, Hayat Bilgisi, Fen Bilimleri.
- Yeni öğrenme çıktısı kodu yazılmaz.
- Görsel ya da ses üretimi yapılmaz. Yeni satırlar asset partisine (Görev 11) yazılır.
- Testler sıralı çalışır: aynı anda tek `godot` süreci (`pgrep -ix godot` boş olmalı).
- Her commit'ten önce ilgili test dosyası, PR'dan önce tam paket:
  `godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gexit`
- Commit mesajlarına atıf satırı eklenmez.

## Review Focus
1. **Hızlı tekrar dokunuş.** Yanlıştan hemen sonra gelen dokunuşlar ikinci yanlış sayılmamalı ve ipucu adımı atlanmamalı. Görev 4 testi.
2. **Sesi kapalı ve hareketi azaltılmış cihaz.** Doğru cevapta yine bir görsel onay olmalı (poz değişimi). Görev 6 testi.
3. **Süre son turda dolar.** Sonuç ekranı görünmeli, sonra oturum sonu gelmeli. Görev 8 testi.
4. **Uyarılan durak bitince süre hâlâ var (S12-A).** Oturum yumuşak kapanmalı. Uygulama yeniden açılınca kilit olmamalı. Görev 8 testi.
5. **Eski kayıt (sürüm 2).** Göç `heard` ve `sticker_days` alanlarını eklemeli, mevcut veri korunmalı. Görev 5 testi.

## Spec'ten bilinçli sapma
R1 "cevap parmak kalkınca işlenir" der. Bu, 16 şablonun girdi düzenini değiştirir. M1'de cevap bugünkü gibi basışta işlenir. Kaza dokunuşlarına karşı korumayı 1 sn'lik serbest bırakma gecikmesi sağlar. Parmak kalkınca işleme spec'e Katman 4 adayı olarak eklenir (Görev 11).

---

### Görev 1: `motivation_config.gd` ve `praise_picker.gd`

**Dosyalar:**
- Oluştur: `scripts/core/motivation_config.gd`, `scripts/core/praise_picker.gd`
- Test: `tests/unit/test_praise_picker.gd`

**Arayüzler:**
- Üretir:
  - `MotivationConfig` sabitleri (bu görevde kullanılanlar): `PRAISE_VARIANTS: int = 3`, `SILENT_PRAISE_EVERY: int = 3`.
  - `PraisePicker.praise_key(template_id: String, mode: String, subject: String) -> String`. Tabloya göre: `listen_find` + `turkce` → `"ses"`; `clock_money` + `"clock"` → `"saat"`, `"money"` → `"para"`; adı tabloda olan şablon → şablon adı (`trace`, `syllable_build`, `count_choose`, `sort_bins`, `drag_match`, `sequence`, `pattern`, `balance`, `fraction_pizza`, `grid`, `chart_build`, `balloon_pop`, `story`); geri kalan → `"genel"`.
  - `PraisePicker.pick(key: String, wrong: int, helped: bool, round_index: int, last_id: String, rng: RandomNumberGenerator) -> String`. Dönüş, söylenecek satır kimliği; `""` ise yalnızca poz ve efekt.
    - `helped` true ise `"vo.ovgu.birlikte"`.
    - `wrong > 0` ise `"vo.ovgu.surec.%d"`.
    - Değilse `"vo.ovgu.%s.%d" % [key, n]`. `key == "genel"` olduğunda `"vo.genel.aferin_%d"` (1–5) kullanılır.
    - n, 1..`PRAISE_VARIANTS` aralığındadır ve `last_id` ile aynı olmaz.
    - `round_index % SILENT_PRAISE_EVERY == SILENT_PRAISE_EVERY - 1` ve `helped == false` ise `""` döner.

- [ ] **Adım 1: Başarısız testi yaz.** Testler:
  - `test_listen_find_turkce_is_ses`: `praise_key("listen_find","","turkce") == "ses"`.
  - `test_listen_find_matematik_is_genel`: `== "genel"`.
  - `test_clock_money_modes`: `"clock"` → `"saat"`, `"money"` → `"para"`.
  - `test_helped_says_birlikte`: `pick("trace",0,true,2,"",rng) == "vo.ovgu.birlikte"`.
  - `test_retry_success_is_process_praise`: `pick("trace",1,false,0,"",rng).begins_with("vo.ovgu.surec.")`.
  - `test_first_try_uses_key`: `pick("trace",0,false,0,"",rng).begins_with("vo.ovgu.trace.")`.
  - `test_no_immediate_repeat`: 50 tekrarda `pick(..., last)` sonucu `last` olmaz.
  - `test_every_third_round_is_silent`: round_index 2 → `""`; helped iken round_index 2 → `"vo.ovgu.birlikte"`.
  - `test_genel_falls_back_to_aferin`: `pick("genel",0,false,0,"",rng).begins_with("vo.genel.aferin_")`.
- [ ] **Adım 2:** `godot --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_praise_picker.gd -gexit` çalıştır. Beklenen: FAIL (sınıf yok).
- [ ] **Adım 3:** İki dosyayı yaz. Saf `RefCounted`/`class_name`, sahnesiz.
- [ ] **Adım 4:** Testi çalıştır. Beklenen: PASS.
- [ ] **Adım 5:** Commit: `feat(motivasyon): övgü seçici ve motivasyon ayarları`.

### Görev 2: Bilgilendirici övgünün turlara bağlanması (R3)

**Dosyalar:**
- Değiştir:
  - `scripts/core/round_context.gd`: `template_id: String`, `subject: String` alanları.
  - `scenes/ui/lesson_runner.gd` `_load_round`: `ctx.template_id`, `ctx.subject` doldurulur; turun kuyruktaki sırası `ctx.round_index: int` olarak verilir.
  - `scenes/games/mini_game.gd`: `PRAISE_COUNT` yerine `PraisePicker`; yeni sanal `_praise_mode() -> String` (varsayılan `""`); `static var _last_praise: String`.
  - `scenes/games/clock_money/clock_money.gd`: `_praise_mode()` → `_mode`.
  - `content/voice_lines.tr.json`: yeni satırlar (aşağıda).
- Test: `tests/unit/test_mini_game_praise.gd` (`tests/helpers/template_harness.gd` ve `fake_services.gd` ile).

**Arayüzler:**
- Tüketir: Görev 1 `PraisePicker`.
- Üretir: `RoundContext.template_id`, `RoundContext.subject`, `RoundContext.round_index`; `MiniGame._praise_mode()`.

**Satırlar (BILGE, sahibin onayına kadar TTS):**
- Spec §8'deki örnek satırlar her anahtarın 1. ve 2. satırı olur. Örnek: `vo.ovgu.trace.1` "Harfi doğru yönden yazdın!", `vo.ovgu.trace.2` "Rakamı yazdın!".
- Spec'te tek satırı olan anahtarlar için 2. ve 3. satır aynı ton ve uzunlukta yazılır. Bunlar öğretmen gözden geçirmesi için Görev 11 partisinde işaretlenir.
- Süreç satırları: `vo.ovgu.surec.1` "Bir daha baktın ve buldun!", `.2` "Vazgeçmedin, buldun!", `.3` "Dikkatle baktın, buldun!".
- Yardım satırı: `vo.ovgu.birlikte` "Birlikte bulduk!".
- Kaçınılacak dil spec §8'dedir.

- [ ] **Adım 1: Başarısız testi yaz.**
  - `test_helped_round_says_birlikte`: harness'ta `helped = true` ile `_submit_answer(true)` çağrılır; sahte narrator `said` dizisinin son elemanı `"vo.ovgu.birlikte"` olur ve `aferin` geçmez.
  - `test_first_try_trace_praise`: `ctx.template_id = "trace"`, round_index 0 → `said` dizisinin son elemanı `vo.ovgu.trace.` ile başlar.
  - `test_silent_round_has_no_voice_but_sfx`: round_index 2 → `said` boş kalır, `sfx` içinde `sfx.correct` var.
  - `test_all_praise_lines_exist`: `PraisePicker`'ın üretebileceği her kimlik `voice_lines.tr.json`'da var.
- [ ] **Adım 2:** Testi çalıştır. Beklenen: FAIL.
- [ ] **Adım 3:** `_submit_answer` içinde `finishing` ise `PraisePicker.pick(PraisePicker.praise_key(ctx.template_id, _praise_mode(), ctx.subject), wrong_count, helped, ctx.round_index, _last_praise, ctx.rng)` çağrılır. Sonuç boş değilse söylenir ve `_last_praise` güncellenir.
- [ ] **Adım 4:** Test dosyası ve `tests/integration/test_lesson_runner.gd` çalıştırılır. Beklenen: PASS. `aferin` satırı bekleyen eski testler yeni davranışa göre güncellenir.
- [ ] **Adım 5:** Commit: `feat(motivasyon): ne yapıldığını söyleyen övgü, yardımlı turda övgü yok`.

### Görev 3: `Narrator` kesme ve tekrar dinleme satırı

**Dosyalar:**
- Değiştir: `autoload/narrator.gd`, `scenes/components/subtitle_bubble.gd` (değişiklik gerekmeyebilir; testle doğrulanır), `tests/helpers/fake_services.gd` (sahteye `interrupt()` ve `set_replay_line()`).
- Test: `tests/unit/test_narrator_interrupt.gd`

**Arayüzler:**
- Üretir:
  - `Narrator.interrupt() -> void`: Sesi ve TTS'i keser. Kesilen satır için `line_finished(id)` yayar; bekleyen `_say` hemen döner. `line_stopped` yaymaz, böylece altyazı `linger` süresince görünür kalır.
  - `Narrator.is_speaking(id: String) -> bool`.
  - `Narrator.set_replay_line(id: String) -> void`: `replay_last()` bu satırı çalar. `""` verilirse son satıra dönülür.
  - `voice_lines` girdisinde isteğe bağlı `"subtitle"` alanı: varsa altyazıda o metin gösterilir. Görev 5 kullanır.

- [ ] **Adım 1: Başarısız testi yaz.**
  - `test_interrupt_emits_finished_once`
  - `test_interrupt_keeps_subtitle_visible`: altyazı balonu `visible` kalır.
  - `test_replay_plays_replay_line_not_last`: `set_replay_line("a")`, ardından `say("b")`, ardından `replay_last()` → `"a"` çalar.
  - `test_subtitle_field_overrides_text`
- [ ] **Adım 2–4:** Testi çalıştır (FAIL), kodu yaz, testi çalıştır (PASS). `tests/unit/test_narrator*.gd` ve `tests/integration/test_subtitle_mount.gd` de geçmeli.
- [ ] **Adım 5:** Commit: `feat(anlatici): satırı kesme, tekrar dinleme satırı, altyazı alanı`.

### Görev 4: İlk yanlış akışı (R1)

**Dosyalar:**
- Oluştur: `scripts/core/interrupt_policy.gd`
- Değiştir:
  - `scenes/ui/lesson_runner.gd` `_on_answered`, `_load_round`.
  - `scenes/games/mini_game.gd`: `signal input_started`, `func _notify_input_started() -> void`, sanal `func replay_stimulus() -> void` (varsayılan anında döner).
  - `scenes/games/listen_find/listen_find.gd`: `replay_stimulus()` hedef sesi söyler ve bitmesini bekler.
  - Sürükleme başlatan şablonlar: `drag_match`, `sort_bins`, `sequence`, `syllable_build`, `chart_build`, ayrıca sürükleme başlangıcı olan diğerleri. `grep -n "drag" scenes/games/*/*.gd` ile bulunur. Sürükleme başlarken `_notify_input_started()` çağrılır.
  - `motivation_config.gd`: `INTERRUPT_AFTER_S: float = 1.0`.
- Test: `tests/unit/test_interrupt_policy.gd`, `tests/integration/test_first_wrong_flow.gd`

**Arayüzler:**
- Tüketir: Görev 3 `interrupt()`, `is_speaking()`, `set_replay_line()`.
- Üretir:
  - `InterruptPolicy.replays_stimulus(grade: int) -> bool` (yalnızca 1. sınıfta true).
  - `InterruptPolicy.release_delay(grade: int) -> float`: 1. sınıfta `-1.0` (bütün satırlar bitince bırakılır), diğerlerinde `INTERRUPT_AFTER_S`.

**Akış (ilk yanlış):**
- `sfx.wrong` çalar. Ardından `tekrar_dene_N` satırı **beklenir**; bu satır kesilmez.
- **1. sınıf:** Önce yönerge, sonra `replay_stimulus()` beklenir, sonra bırakılır.
- **2. ve 3. sınıf:** Yönerge başlatılır (beklenmeden), `release_delay` sonra `_release(game)` çağrılır. Yönerge çalarken gelen `answered(...)` ya da `input_started`, `narrator.interrupt()` çağırır.
- Her turun başında ve her geri bildirimden sonra `narrator.set_replay_line(round_voice)` çağrılır.

- [ ] **Adım 1: Başarısız testleri yaz.**
  - `test_grade1_replays_stimulus`
  - `test_grade2_release_after_one_second`
  - `test_answer_during_instruction_interrupts` (sahte narrator `interrupts` sayacı)
  - `test_drag_start_interrupts`
  - `test_rapid_taps_do_not_skip_hint`: ilk yanlıştan sonraki 0,5 sn içinde 5 yanlış dokunuş gelir; `wrong_count() == 1` kalır ve `vo.genel.ipucu` söylenmez.
  - `test_replay_button_plays_round_voice_after_feedback`
- [ ] **Adım 2–4:** Testi çalıştır (FAIL), kodu yaz, testi çalıştır (PASS). Ayrıca `tests/integration/test_lesson_runner.gd`, `test_drag_match_hint.gd` ve `test_templates_play.gd` geçmeli.
- [ ] **Adım 5:** Commit: `feat(ders): yanlıştan sonra kesilebilen yönerge, 1. sınıfta hedef ses yeniden`.

### Görev 5: Kayıt sürüm 3 ve kısalan genel satırlar (R2)

**Dosyalar:**
- Oluştur: `scripts/core/narration_policy.gd`
- Değiştir:
  - `scripts/core/save_schema.gd`: `VERSION = 3`; profile `heard: {}` ve `sticker_days: {}` eklenir; göç adımı yalnızca eksik alanları doldurur.
  - `autoload/progress.gd`:
    - `general_line(profile_id: String, id: String) -> String`: dinlemeyi kaydeder ve söylenecek kimliği döner.
    - `record_node`: yeni çıktı için `sticker_days[sticker] = today`.
    - `stickers_on_day(profile_id: String, day: int) -> PackedStringArray`.
  - `scenes/ui/region_path.gd`: `vo.genel.durak_sec` ve `vo.genel.tekrar_bulutu` `general_line` üzerinden söylenir. Hareket azaltılınca açık durağa hareketsiz kalın halka (`stop_pulsing` yerine `stop_marked(node_id) -> bool`).
  - `scenes/ui/lesson_runner.gd`: `vo.genel.ipucu`, `vo.genel.cozum`, `vo.genel.sonra_tekrar` `general_line` üzerinden söylenir. Tekrar dinleme her zaman tam satırı çalar (`set_replay_line` tam kimlikle).
  - `motivation_config.gd`:
    - `SHORTEN_AFTER_PLAYS: int = 3`
    - `SHORTEN_RESET_DAYS: int = 7`
    - `SHORTENABLE: PackedStringArray = ["vo.genel.durak_sec", "vo.genel.tekrar_bulutu", "vo.genel.ipucu", "vo.genel.cozum", "vo.genel.sonra_tekrar"]`
  - `content/voice_lines.tr.json`: her biri için `<id>.kisa`, `"subtitle"` alanında tam metin:
    - `durak_sec.kisa` "Hadi başlayalım!"
    - `tekrar_bulutu.kisa` "Tekrar Bulutu geldi!"
    - `ipucu.kisa` "Parlayan yere bak!"
    - `cozum.kisa` "Birlikte bakalım."
    - `sonra_tekrar.kisa` "Bunu birazdan yine soracağım."
- Test: `tests/unit/test_narration_policy.gd`, `tests/unit/test_save_schema.gd` (mevcut dosyaya eklenir), `tests/unit/test_progress*.gd` (ilgili dosya).

**Arayüzler:**
- Üretir:
  - `NarrationPolicy.choose(id: String, entry: Dictionary, today: int) -> String`. `entry` biçimi `{"n": int, "day": int}`. Satır kısaltılabilir listede değilse ya da `n < SHORTEN_AFTER_PLAYS` ise ya da `today - day >= SHORTEN_RESET_DAYS` ise `id` döner, aksi hâlde `id + ".kisa"`.
  - `NarrationPolicy.record(entry: Dictionary, today: int) -> Dictionary`. 7 günden uzun aradan sonra `n` 1'den başlar.

- [ ] **Adım 1: Başarısız testleri yaz.**
  - `test_full_until_three_plays`
  - `test_short_after_three`
  - `test_full_again_after_seven_days`
  - `test_unlisted_never_short`
  - `test_migrate_v2_adds_heard_and_sticker_days_keeps_nodes`
  - `test_general_line_records_and_saves`
  - `test_stickers_on_day`
  - `test_short_line_has_subtitle_of_full`: her `.kisa` satırının `subtitle` alanı, tam satırın metnine eşit.
- [ ] **Adım 2–4:** Testi çalıştır (FAIL), kodu yaz, testi çalıştır (PASS). Kayıt ve göç testleri de geçmeli.
- [ ] **Adım 5:** Commit: `feat(motivasyon): kayıt sürüm 3, tekrar duyulan genel satırlar kısalır`.

### Görev 6: Bilge'nin canlı tepkileri (R11)

**Dosyalar:**
- Değiştir:
  - `scenes/components/bilge_corner.gd`: `set_pose(pose: String, seconds: float) -> void` ve `current_pose() -> String`. Doku `char.bilge.<pose>` olur; süre dolunca varsayılan poza döner. Hareket azaltılmışken de doku değişir.
  - `scenes/ui/lesson_runner.gd`:
    - Doğru cevapta `cheer` ya da `happy` (tur sırasına göre değişir).
    - İlk yanlışta `thinking`.
    - İpucunda `point_right`.
    - Giriş satırında `wave`.
  - `scenes/games/mini_game.gd`: `func _mark_correct(c: Control) -> void` hareketsiz bir onay işareti ekler (`ui.check` simgesi, en az 96 px, köşede). Hareket azaltılmamışsa küçük bir `CPUParticles2D` kıvılcımı (bir kez, en çok 0,4 sn) gelir. `_submit_answer` doğru sesi için `audio.play_sfx("sfx.correct", pitch)` çağırır; `pitch` değeri `[1.0, 1.06, 0.95][ctx.round_index % 3]`.
  - `autoload/audio_director.gd`: `play_sfx(key: String, pitch: float = 1.0)`.
  - `fake_services.gd` imzası güncellenir.
  - Doğru öğesini bilen şablonlar `_submit_answer(true)` öncesinde `_mark_correct(node)` çağırır. Siteler `grep -n "_submit_answer(true" scenes/games` ile bulunur. Hedef öğe açık değilse çağrılmaz.
- Test: `tests/unit/test_bilge_corner.gd`, `tests/integration/test_bilge_reactions.gd`

**Arayüzler:**
- Üretir: `BilgeCorner.set_pose(pose: String, seconds: float)`, `current_pose()`, `MiniGame._mark_correct(c: Control)`.

- [ ] **Adım 1: Başarısız testleri yaz.**
  - `test_set_pose_changes_texture_even_reduce_motion`
  - `test_pose_returns_to_default`
  - `test_correct_answer_sets_cheer_or_happy`
  - `test_wrong_sets_thinking`
  - `test_mark_correct_adds_static_check`
  - `test_pitch_not_rising_with_streak`: 6 doğru üst üste gelir; pitch dizisi tur sırasına bağlıdır ve tekdüze artmaz.
- [ ] **Adım 2–4:** Testi çalıştır (FAIL), kodu yaz, testi çalıştır (PASS). `tests/integration/test_templates_play.gd` geçmeli.
- [ ] **Adım 5:** Commit: `feat(ders): Bilge poz tepkileri ve hareketsiz doğru işareti`.

### Görev 7: Sonuç ekranı ve yıldız sunumu (R4, R5)

**Dosyalar:**
- Değiştir:
  - `scenes/components/star_burst.gd`: yalnızca kazanılan yıldızlar gösterilir, boş yuva yok. `shown_count()` korunur.
  - `scenes/ui/region_path.gd` `_star_row`: boş yuva yok.
  - `scenes/ui/result.gd`:
    - Yıldızlar ve çıkartma birlikte gelir.
    - Yıldız satırı `vo.genel.yildizlar_%d` olur.
    - Çıkartma satırı `vo.genel.cikartma_%d` (1–5) arasından, art arda tekrarsız seçilir.
    - Düğmelerin dışına dokunmak sırayı hızlandırır: bekleyen satır `interrupt` edilir ve animasyon sonuna atlanır.
    - `_replay.disabled` ve `_continue.disabled`, `sequence_finished` gelene kadar true.
    - Süs duyurusu (`vo.genel.hediye`) M2a'ya kadar kalır.
  - `content/voice_lines.tr.json`:
    - `vo.genel.yildizlar_1` "Durağı bitirdin, bir yıldız senin!"
    - `vo.genel.yildizlar_2` "Durağı bitirdin, iki yıldız senin!"
    - `vo.genel.yildizlar_3` "Durağı bitirdin, üç yıldız senin!"
    - `vo.genel.cikartma_1` mevcut `vo.genel.cikartma` metni; `cikartma_2..5` aynı tonda yeni satırlar.
    - Eski `yildiz_*` anahtarları ses partisi gelene kadar kalır, kodda kullanılmaz.
- Test: `tests/unit/test_star_burst.gd` (varsa güncelle), `tests/integration/test_result_screen.gd`

- [ ] **Adım 1: Başarısız testleri yaz.**
  - `test_one_star_shows_one_node_no_empty_slot`
  - `test_path_star_row_has_no_empty_slots`
  - `test_star_lines_have_equal_shape`: üç metin aynı kalıptadır ve "hepsi" sözünü içermez.
  - `test_sticker_line_not_repeated_twice`
  - `test_replay_disabled_until_sequence_done`
  - `test_tap_outside_buttons_speeds_up`
- [ ] **Adım 2–4:** Testi çalıştır (FAIL), kodu yaz, testi çalıştır (PASS). Ayrıca `tests/integration/test_map_flow.gd` ve `test_e2e_vertical_slice.gd` geçmeli.
- [ ] **Adım 5:** Commit: `feat(sonuc): yalnızca kazanılan yıldızlar, eşit sıcaklıkta satırlar, hızlandırma`.

### Görev 8: Süre ön uyarısı ve yumuşak kapanış (R6, S12-A)

**Dosyalar:**
- Oluştur: `scripts/core/break_advisor.gd`
- Değiştir:
  - `motivation_config.gd`: `SECONDS_PER_ROUND_EST: int = 45`, `WARN_MARGIN_S: int = 90`.
  - `scenes/ui/lesson_runner.gd`:
    - Girişte `BreakAdvisor.should_warn(...)` true ise önce `vo.mola.once_bu_durak` söylenir.
    - Son tur başlarken `vo.mola.son_soru` söylenir.
    - Tur noktalarında dinlenme simgesi gösterilir: `RoundDots.set_rest_marker(on: bool)`.
    - Uyarılan durağın özetine `summary["last_stop"] = true` eklenir.
    - `_after_round`, süre son turda dolarsa `partial == false` ile tamamlar (bugünkü davranış). `result.gd` artık `time_up` olsa da sırayı oynatır, sonra `session_end`'e geçer.
  - `scenes/components/round_dots.gd`: `set_rest_marker(on: bool)` son noktayı küçük, hareketsiz bir ay simgesiyle çizer. Simge kodla çizilir, asset gerekmez.
  - `scenes/ui/result.gd`:
    - `time_up` olduğunda sıra oynar, sonra `session_end`'e geçilir.
    - `last_stop` ise "Devam" `session_end`'e `{"soft": true}` ile gider. Önce `vo.mola.burada_duralim` söylenir.
    - `time_up` ve `partial` ise doğrudan `session_end`'e `{"saved": true}` ile gidilir (bugünkü atlama korunur).
  - `scenes/ui/world_map.gd`, `sticker_album.gd`, `tree_house.gd`: Girişte `BreakAdvisor.near_end(remaining)` ve bu oturumda henüz söylenmemişse `vo.mola.birazdan` söylenir. Bayrak `SessionTimer`'da tutulur: `var near_end_said_day: int`.
  - `content/voice_lines.tr.json`:
    - `vo.mola.once_bu_durak` "Önce bu durak, sonra dinleniyoruz."
    - `vo.mola.son_soru` "Son soru, sonra dinleniyoruz."
    - `vo.mola.birazdan` "Birazdan dinlenme zamanı."
    - `vo.mola.burada_duralim` "Bugünlük burada duralım."
- Test: `tests/unit/test_break_advisor.gd`, `tests/integration/test_break_flow.gd`

**Arayüzler:**
- Üretir:
  - `BreakAdvisor.should_warn(remaining_s: int, rounds: int) -> bool`: `remaining_s >= 0 and remaining_s < rounds * SECONDS_PER_ROUND_EST + WARN_MARGIN_S`. `-1` (sınır yok ya da açılmış) her zaman false döner.
  - `BreakAdvisor.near_end(remaining_s: int) -> bool`: `0 <= remaining_s < WARN_MARGIN_S + 3 * SECONDS_PER_ROUND_EST`.
  - `session_end.enter(args)` şu anahtarları okur: `soft: bool`, `saved: bool` (Görev 9 kullanır).

- [ ] **Adım 1: Başarısız testleri yaz.**
  - `test_no_warn_when_unlimited`
  - `test_warn_threshold`
  - `test_warned_node_says_once_bu_durak_and_son_soru`
  - `test_last_stop_continue_goes_soft_session_end`
  - `test_soft_end_does_not_lock_timer`: `SessionTimer.is_locked() == false` ve `used_seconds` değişmez.
  - `test_time_up_on_last_round_shows_result_then_session_end`
  - `test_map_near_end_said_once`
  - `test_no_bir_durak_daha_phrases`: yeni `vo.mola.*` metinlerinde "daha", "az kaldı" ve "yarın" geçmez.
- [ ] **Adım 2–4:** Testi çalıştır (FAIL), kodu yaz, testi çalıştır (PASS). Ayrıca `tests/integration/test_parent_flow.gd` ve `test_lesson_runner.gd` geçmeli.
- [ ] **Adım 5:** Commit: `feat(sure): durak öncesi uyarı, son soru, yumuşak kapanış`.

### Görev 9: Oturum sonu (R7)

**Dosyalar:**
- Oluştur: `scripts/core/day_summary.gd`
- Değiştir:
  - `scenes/ui/session_end.gd`:
    - Zemin `region.agac_ev.bg` olur, üstünde açık bir perde; gece zemini kalkar.
    - Bilge `char.bilge.wave` pozuyla gelir.
    - Bugün kazanılan çıkartmalar küçük resimlerle sıralanır (`Progress.stickers_on_day`, en çok 6, sayı yazılmaz).
    - Satır sırası: `DaySummary.lines(...)`.
    - Hareket azaltılınca nefes animasyonu yok.
    - Düğme ve veli kapısı aynı kalır.
  - `content/voice_lines.tr.json` (BILGE):
    - `vo.oturum.dinlenme` "Bugünlük bu kadar! Şimdi dinlenme zamanı."
    - `vo.oturum.saklandi` "Yaptıkların saklandı."
    - `vo.oturum.ogrendin.matematik` "Bugün Matematik'te yeni şeyler öğrendin!"
    - `vo.oturum.ogrendin.turkce` "Bugün Türkçe'de yeni şeyler öğrendin!"
    - `vo.oturum.ogrendin.hayat_bilgisi` "Bugün Hayat Bilgisi'nde yeni şeyler öğrendin!"
    - `vo.oturum.ogrendin.fen` "Bugün Fen Bilimleri'nde yeni şeyler öğrendin!"
    - `vo.oturum.genel` "Bugün birlikte oynadık, çok keyifliydi!"
    - `vo.oturum.anlat` "Bugün öğrendiklerini bir büyüğüne anlatabilirsin."
  - `content/strings.tr.json`: gerekiyorsa ekran metni.
  - `vo.genel.uyku_zamani` kodda kullanılmaz; ses partisi gelene kadar dosyada kalır.
- Test: `tests/unit/test_day_summary.gd`, `tests/integration/test_session_end.gd`

**Arayüzler:**
- Üretir: `DaySummary.lines(subjects_today: PackedStringArray, saved_partial: bool) -> PackedStringArray`.
  - Sıra: `vo.oturum.dinlenme`, (saved ise) `vo.oturum.saklandi`, en çok bir `vo.oturum.ogrendin.<ders>` (bugün en son oynanan ders), yoksa `vo.oturum.genel`, en sonda `vo.oturum.anlat`.
  - Bugünkü dersler, `Progress`'teki çıktıların `last_day == today` olanlarından, kod önekiyle bulunur: `MAT.` matematik, `T.` turkce, `HB.` hayat_bilgisi, `FB.` fen. Bunun için `Progress.subjects_on_day(profile_id, day) -> PackedStringArray` eklenir.

- [ ] **Adım 1: Başarısız testleri yaz.**
  - `test_lines_order_with_subject`
  - `test_fallback_line_when_nothing_today`
  - `test_saved_line_first_after_dinlenme`
  - `test_no_yarin_in_session_end_lines`: bütün `vo.oturum.*` metinlerinde "yarın" yok.
  - `test_session_end_shows_today_stickers_without_numbers`
  - `test_breathing_off_with_reduce_motion`
- [ ] **Adım 2–4:** Testi çalıştır (FAIL), kodu yaz, testi çalıştır (PASS). `tests/integration/test_a11y_screens.gd` geçmeli.
- [ ] **Adım 5:** Commit: `feat(oturum): gündüz dinlenme ekranı, öğrenileni anan kapanış`.

### Görev 10: Ev düğmesinde kayıt (R8) ve yasak deseni taraması

**Dosyalar:**
- Değiştir:
  - `scenes/ui/lesson_runner.gd` `_on_home_pressed`: oynanan tur varsa `progress.record_partial(_profile_id, _node_id, _results)`. Tekrar Bulutunda `record_review(..., true)` çağrılır. Sinyal yorumu güncellenir.
  - `scenes/ui/lesson_runner.tscn`: Ev düğmesi ile oyun alanı arasında en az 24 px boşluk olduğu doğrulanır, gerekirse düzeltilir.
- Oluştur: `tests/unit/test_motivation_guards.gd`
- Test: `tests/integration/test_lesson_runner.gd` (`home_requested_without_saving` testi yeni davranışa göre değişir).

- [ ] **Adım 1: Başarısız testleri yaz.**
  - `test_home_saves_mastery_not_stars`
  - `test_home_review_saves_mastery_only`
  - `test_no_forbidden_phrases_in_content`: `voice_lines.tr.json` ve `strings.tr.json`'da "az kaldı", "bir durak daha", "bir tur daha" ve "seri" yok. Yeni `vo.ovgu.*`, `vo.mola.*` ve `vo.oturum.*` satırlarında "yarın" yok. BILGE satırlarında `özled|bekliyorum|üzüldüm` yok.
  - `test_no_streak_or_countdown_in_code`: `scripts`, `scenes` ve `autoload` altında `streak` ve `countdown` tanımlayıcısı yok.
- [ ] **Adım 2–4:** Testi çalıştır (FAIL), kodu yaz, testi çalıştır (PASS).
- [ ] **Adım 5:** Commit: `feat(ders): ev düğmesi ustalığı kaydeder; yasak deseni testleri`.

### Görev 11: Asset partisi, spec notu ve QA listesi

**Dosyalar:**
- Oluştur: `asset-requests/101-motivasyon-seslendirme.md`. Biçim mevcut seslendirme partileriyle aynıdır (örnek: `asset-requests/096-fen-seslendirme-2.md`). İçerik:
  - Bu planda eklenen bütün yeni satırlar (kimlik, konuşmacı, metin, üslup). Öğretmen gözden geçirmesi gereken övgü satırları işaretlenir.
  - R10 için iki giriş metni kısaltılır:
    - `vo.g3.fen.u02.n01.intro` ve `vo.g3.fen.u03.n02.intro` için en çok 14 sözcüklük yeni metin.
    - İçerik dosyası ses dosyasıyla birlikte, ses onayından sonra değişir.
  - Kaldırılacak eski anahtarlar: `vo.genel.yildiz_1..3`, `vo.genel.uyku_zamani`, `vo.genel.aferin_*`. Bunlar ses onayından sonra kaldırılır; `aferin` genel yedek olarak kalabilir.
  - Harf Vadisi müziği için en az 90 sn'lik CC0 aday arama notu (R9). Seçim sahibindir.
- Değiştir:
  - `asset-requests/README.md` durum tablosu.
  - `docs/superpowers/specs/2026-12-05-motivasyon-ve-merak-design.md` R1 ve Katman 4: "M1'de cevap basışta işlenir; parmak kalkınca işleme Katman 4 adayı."
  - `docs/qa-checklist.md`: "Motivasyon M1" bölümü. Cihazda denenecek adımlar:
    - yanlış sonrası kesme;
    - hareket azalt açıkken doğru tepkisi;
    - 10 dk sınırla uyarı ve yumuşak kapanış;
    - oturum sonu ekranı;
    - ev düğmesi.

- [ ] **Adım 1:** Dosyaları yaz.
- [ ] **Adım 2:** `godot --headless --path . -s res://tools/missing_assets.gd` çalıştır. Raporda yalnızca bu partideki yeni ses satırları eksik görünmeli.
- [ ] **Adım 3:** Commit: `docs(motivasyon): M1 seslendirme partisi, QA adımları`.

### Görev 12: Tam paket ve PR

- [ ] **Adım 1:** `pgrep -ix godot` boş olmalı. Ardından `godot --headless --path . --import` çalıştır.
- [ ] **Adım 2:** Tam GUT paketini çalıştır. Beklenen: bütün testler geçer. Sayılar PR açıklamasına yazılır.
- [ ] **Adım 3:** `git push -u origin feat/motivasyon-m1`. `.github/pull_request_template.md` ile PR aç. Açıklamada atıf satırı olmaz. Açık sorular ve ses partisi belirtilir.
