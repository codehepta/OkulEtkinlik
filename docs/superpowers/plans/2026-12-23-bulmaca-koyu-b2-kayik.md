# Bulmaca Koyu B2: altyapı, koy ekranı ve Kayık Yolu (B2 + B2g) Uygulama Planı

> **Ajan çalışanlar için:** GEREKLİ ALT BECERİ: bu planı görev görev uygulamak için superpowers:subagent-driven-development (önerilen) ya da superpowers:executing-plans kullan. Adımlar izleme için onay kutusu (`- [ ]`) sözdizimini kullanır.

**Goal:** Bulmaca Koyu'nun ortak altyapısını (çekirdek kurallar, kayıt, tur çalıştırıcı, koy ekranı, haritadaki fener) ve ilk oyunu Kayık Yolu'nu, yer tutucu görsellerle ve yalnızca geliştirme derlemesinde görünür biçimde kurmak; sonunda iki çocukla 10 dakikalık B2g ara denemesini yapıp KAPI-2 kararını vermek.

**Architecture:** Saf kurallar `scripts/core/` altında sahnesiz durur (`PuzzleConfig`, `PuzzleLadder`, `PuzzleHelp`, `SlideBoat`, `PuzzleValidator`). `LessonRunner` davranışı değişmeden 12 genişleme noktasına ayrılır; `PuzzleRunner` onu genişletir ve yıldız, ustalık, çıkartma, `nodes` yazmaz. Oyun sahnesi `PuzzleGame` (yeni ortak taban, `MiniGame`'i genişletir) sözleşmesine uyar. İçerik `content/puzzles/slide_boat.json`'dadır; sabit tohumlu üretici `tools/puzzles/` altındadır. Görünürlük tek kapıdan geçer: `PuzzleConfig.visible(app.content.debug_build)`.

**Tech Stack:** Godot 4.7.2, statik tipli GDScript, GUT. Yeni bağımlılık yok.

**Spec:** `docs/superpowers/specs/2026-12-22-bulmaca-koyu-design.md` (revizyon 4): §4 (koy, ziyaret, gösterim), §5.1 (Kayık Yolu), §6 (basamak), §8.1–§8.5, §8.8, §9 (B2, B2g).

**Bu dizinin dört planı:** 1) `2026-12-23-bulmaca-koyu-b1-kagit.md` (B0–B1, KAPI-1), 2) bu plan, 3) `b3a-kilim` (Eksik Kilim), 4) `b3b-evler-veli` (Kim Nerede?, veli paneli, görsel partisi 110, pilot). Görsel üretimi bu planda yoktur: bütün yeni görseller yer tutucudur; **görsel partisi `asset-requests/110-bulmaca-koyu.md` 4. planda, B2g'den sonra yazılır.** Bu planın gerektirdiği anahtarlar "Asset anahtarları" bölümündedir.

---

## Başlama koşulu ve PR sırası

**KAPI-1 (1. planın Görev 5'i) geçilmeden PR 2–8'in hiçbiri başlamaz.** PR 1 dersin mevcut bir hatasını düzeltir, oyun kodu değildir ve KAPI-1'i beklemez. KAPI-1 kararı "Bekle" ise bu plan durur; "Emrah'a soru" ise yanıt gelene kadar PR 2'ye başlanmaz.

| PR | Dal | Görevler | İçerik | Ön koşul |
|---|---|---|---|---|
| 1 | `fix/tts-konusma-sesi` | 1 | Cihaz sesi "Konuşma sesi" ayarına uyar | yok |
| 2 | `chore/tur-calistirici` | 2 | `LessonRunner` genişleme noktaları (davranış aynı) | KAPI-1 |
| 3 | `feat/bulmaca-koyu-cekirdek` | 3, 4, 5 | Saf çekirdek ve kayıt | PR 2 |
| 4 | `content/bulmaca-koyu-kayik` | 6, 7, 8 | Üretici, 36 tahta, doğrulayıcı, `tts_only` satırlar | PR 3 |
| 5 | `feat/bulmaca-koyu-kayik` | 9, 10, 11 | Kayık Yolu sahnesi | PR 4 |
| 6 | `feat/bulmaca-koyu-calistirici` | 12, 13, 14 | Bulmaca çalıştırıcı, mandal ipi, kapanış | PR 5 |
| 7 | `feat/bulmaca-koyu-koy` | 15, 16 | Koy ekranı ve haritadaki fener | PR 6 |
| 8 | `docs/bulmaca-koyu-b2g` | 17, 18 | B2g hazırlığı, deneme, KAPI-2 | PR 7 |

Her PR `main`'den açılır, bir önceki birleştikten sonra başlar. PR'ları Emrah birleştirir. `refactor/` öneki `CONTRIBUTING.md`'de yoktur; PR 2 bu yüzden `chore/` kullanır.

### KAPI-1 bulgusuna bağlı işler

1. planın B1 bulgu tablosundaki satır numaralarıyla:

| B1 satırı | Bulgu | Bu planda değişen |
|---|---|---|
| 2 | Kayık kuralı çoğunlukla "hayır" | Oyun kalır. Görev 17 formuna 7. soru eklenir (aşağıda yazılı). |
| 4 | Çocukların çoğu önce parayı tuttu ya da limana, tahtaya dokundu | Görev 6 Step 6: gösterim verisine `"trial": "right"` eklenir; Görev 11'in "deneme itişi" bölümü uygulanır. Spec §4.5'e not PR 4'te düşülür. |
| 5 | Çoğunluk "2. gösterim" istedi | Satır 4 ile aynı değişiklik; ayrıca Emrah'a "Kayık yönergesi B4'ten önce kaydedilsin mi?" sorusu sorulur (karar bu planı durdurmaz). |
| 9, 10 | 3. sınıf başlangıç basamağı 2 kalsın / 1'e insin | Görev 3: `START_STEP[3]` değeri ve `test_start_step_by_grade`. |
| 11 | 1. sınıf çocuğu ilk bulmacayı yardımsız bitiremedi (Emrah onayladıysa) | Görev 6 Step 6: gösterim verisine `"pre_start": [0, 1]` eklenir; Görev 11'in "tek itişlik ön adım" bölümü uygulanır. |
| 4 ve 11 birlikte | | İkisi birlikte izleme bölümünü 15,6 sn yapar, 15 sn sınırını aşar. Yalnızca satır 4 uygulanır, satır 11 B2g'de yeniden sorulur. |

Bulgu yoksa bu satırların işaret ettiği "KAPI-1'e bağlı" adımlar atlanır ve kutuları "uygulanmadı (bulgu yok)" notuyla işaretlenir.

---

## Global Constraints

- **Oyun kodu KAPI-1'den önce yazılmaz** (yukarıdaki tablo).
- **Yeni konuşma kaydı yok.** Yeni satırların hepsi `"tts_only": true` taşır ve cihaz sesiyle okunur; bu planda 5 satır eklenir (toplam bütçe 10, tavan 12).
- **Görsel ve ses üretimi yok.** Eksik görsel `AssetRegistry` yer tutucusuyla, oyun tahtası kodla çizilen biçimlerle görünür. Yeni efekt dosyası yok; yalnızca mevcut `sfx.toy_water`, `sfx.toy_wood`, `sfx.toy_bell`, `sfx.tap`, `sfx.correct`.
- **Mağaza derlemesinde iz yok.** `PuzzleConfig.PILOT_READY = false` kalır; fener, koy, bulmaca sahnesi, "ilk görüş" satırı yalnızca `app.content.debug_build == true` iken vardır. `tools/missing_assets.gd`'deki `REGIONS` listesine koy **eklenmez**, `music.bulmaca_koyu` anahtarı hiçbir yerde yazılmaz (koy, haritanın müziğini sürdürür). Mağaza ekran görüntüleri pilot açılana kadar yenilenmez (araç editör ikilisiyle çalışır, fener görünür).
- **Ders ilerlemesi etkilenmez.** Bulmaca kodu `nodes`, `outcomes`, `stickers`, `sticker_days`, `decor*`, `bilge_turns` alanlarına yazmaz; `record_node`, `record_partial`, `record_review` çağırmaz. Kayıt şeması `VERSION = 3` kalır.
- **Çocuk UX'i:** ceza, can, geri sayım, seri yok. Hamle sayısı ekranda gösterilmez. Uzun basma yok. Her sesin görsel ikizi vardır; anlam yalnız renkle taşınmaz.
- **Sayılar bu planda yazdığı gibidir;** değiştirmek gerekiyorsa dur ve sor.
- Statik tipli GDScript; tanımlayıcılar İngilizce, yorumlar Türkçe; çocuğa ve veliye görünen metin `content/*.json`'da. `tools/*` çıktısı Türkçe sabit metin içerebilir.
- Uygulama ağ isteği yapmaz. Commit ve PR'da atıf satırı (`Co-Authored-By`, "Generated with…") yok.
- **Testler:** tek dosya `godot --headless --path . -s addons/gut/gut_cmdln.gd -gdir=res://tests -ginclude_subdirs -gselect=<dosya_adı> -gexit`. Her PR'dan önce tam paket (yaklaşık 17 dk) bir kez, sonucu PR açıklamasına. Aynı anda tek `godot` süreci: önce `pgrep godot`.
- Yeni `.gd` dosyalarının `.uid` dosyaları ve yeni sahnelerin içe aktarma çıktıları commit'e girer (`godot --headless --path . --import`).
- Arayüz PR'larında (5, 6, 7) `tools/ui_screenshots.gd`'ye ilgili ekranın çekimi eklenir ve PR'a önce/sonra görüntüsü konur.

## Review Focus

Beş hata kipi; her birinin testi sahibi olan görevde yazılır.

1. **Ders davranışı kayması.** Ayırma ya da ses düzeltmesi dersin söylediği satırları, sırasını, kaydını değiştirir. Test: `test_default_hooks_keep_said_sequence`, `test_hooks_called_in_order` (Görev 2); `test_tts_volume_follows_voice_setting`, `test_missed_tts_event_shortens_next_wait` (Görev 1); mevcut paket değişmeden geçer.
2. **İlerleme ve ödül sızıntısı.** Bulmaca yıldız, ustalık, çıkartma ya da `nodes` yazar; yarım bulmaca "görüldü" olur; süreyle zorlanan çözüm basamağı düşürür. Test: `test_puzzle_set_leaves_lesson_progress_untouched` (Görev 13), `test_forced_solution_not_recorded`, `test_home_mid_puzzle_writes_nothing` (Görev 14), `test_note_puzzle_writes_once` (Görev 5).
3. **Mağaza sızıntısı.** `PILOT_READY` kapalıyken yayın derlemesinde fener, satır ya da sahne görünür. Test: `test_pilot_ready_is_false` (Görev 3), `test_cove_enter_redirects_when_hidden` (Görev 15), `test_no_cove_trace_in_release` (Görev 16), `test_tts_only_lines_not_counted_missing` (Görev 8).
4. **Süre sınırı deliği.** Süre dolduktan sonra yeni bulmaca açılır, ek süre büyük karede bir anda biter ya da hiç bitmez, uyarılı set kapanmaz. Test: `test_limit_during_last_round_line_does_not_load_puzzle`, `test_grace_ignores_huge_frame`, `test_grace_solution_preempts_hint_line`, `test_warned_set_ends_soft` (Görev 14), `test_cove_limit_reached_goes_session_end` (Görev 15).
5. **Çözülemeyen ya da çıkmazlı tahta, kayan üretici.** Dosyadaki bir tahta çözümsüzdür, çıkmaz içerir, ayna ikizi vardır ya da üretici başka tahta üretmeye başlamıştır. Test: `test_generator_matches_reference` (Görev 6); `test_all_boards_pass_deep_validation`, `test_no_mirror_twins_across_file`, `test_release_load_skips_solver` (Görev 7).

---

## Dosya yapısı

| Dosya | Sorumluluk | PR |
|---|---|---|
| `autoload/narrator.gd` (değişir) | TTS sesi ayara uyar; olay gelmezse kısa bekleme; `tts_only` | 1, 4 |
| `scenes/ui/lesson_runner.gd` (değişir) | 12 genişleme noktası | 2 |
| `scenes/games/mini_game.gd` (değişir) | `signal step_done`, `_praise_line()` | 2 |
| `scripts/core/puzzle_config.gd` | Sabitler, görünürlük kapısı | 3 |
| `scripts/core/puzzle_ladder.gd` | Basamak kuralı, bulmaca seçimi, kayıt temizliği | 3 |
| `scripts/core/puzzle_help.gd` | Tek yardım seviyesi kuralı | 3 |
| `scripts/core/slide_boat.gd` | Kayma, çözücü, çözümleyici, doğrulama, ayna | 3 |
| `scripts/core/save_schema.gd`, `day_reset.gd`, `progress_export.gd`, `autoload/progress.gd` (değişir) | `puzzles` kaydı, `settings.puzzles_enabled` | 3 |
| `scripts/core/puzzle_validator.gd` | Bulmaca dosyası doğrulaması | 4 |
| `autoload/content_db.gd`, `scripts/core/content_validator.gd` (değişir) | Bulmaca yükleme; ders turunda bulmaca oyunu hatası | 4 |
| `tools/puzzles/slide_boat_gen.gd`, `make_slide_boat.gd`, `render_slide_boat.gd` | Sabit tohumlu üretici, dosya yazıcı, tek sayfa görsel | 4 |
| `content/puzzles/slide_boat.json` | 36 tahta + gösterim tahtası | 4 |
| `docs/reviews/bulmaca-koyu-kayik-tahtalari.png` | Bütün tahtalar çözümleriyle, tek sayfa | 4 |
| `content/voice_lines.tr.json`, `content/strings.tr.json` (değişir) | 5 `tts_only` satır; `err.puzzle.*`, `region.bulmaca_koyu` | 4, 7 |
| `scripts/core/missing_assets_scan.gd`, `tools/missing_assets.gd` (değişir) | `tts_only` satırları ayrı gösterir | 4 |
| `scenes/games/puzzle_game.gd` | Bulmaca oyunlarının ortak tabanı (`class_name PuzzleGame`) | 5 |
| `scenes/games/slide_boat/slide_boat.gd`, `.tscn` | Kayık Yolu | 5 |
| `scripts/core/template_registry.gd` (değişir) | `slide_boat` kaydı | 5 |
| `scenes/components/peg_line.gd` | Üç mandallı ziyaret çizgisi | 6 |
| `scenes/ui/puzzle_outro.gd` | Ziyaret kapanış sahnesi | 6 |
| `scenes/ui/puzzle_runner.gd`, `.tscn` | Bulmaca çalıştırıcı | 6 |
| `scripts/core/day_summary.gd`, `scenes/ui/session_end.gd`, `autoload/app_state.gd` (değişir) | Yalnız bulmaca oynanan gün; sahne kayıtları | 6, 7 |
| `scenes/ui/puzzle_cove.gd`, `.tscn` | Koy ekranı | 7 |
| `scenes/ui/world_map.gd` (değişir) | Fener, "ilk görüş" satırı | 7 |
| `docs/reviews/bulmaca-koyu-b2g-formu.md`, `docs/qa-checklist.md` | B2g formu, elle kontrol adımları | 8 |

Testler: `tests/unit/test_narrator.gd` (eklenir), `test_puzzle_ladder.gd`, `test_puzzle_help.gd`, `test_slide_boat.gd`, `test_progress_puzzles.gd`, `test_puzzle_content.gd`, `test_slide_boat_gen.gd`, `test_missing_assets_scan.gd` (eklenir); `tests/integration/test_runner_hooks.gd`, `test_play_slide_boat.gd`, `test_puzzle_runner.gd`, `test_puzzle_limit.gd`, `test_puzzle_cove.gd`, `test_map_cove.gd`. Yardımcı: `tests/helpers/hook_probe_runner.gd`.

## Asset anahtarları (hepsi bu planda yer tutucu; parti 110 4. planda)

| Anahtar | Ne | Yer tutucu |
|---|---|---|
| `region.bulmaca_koyu.bg` | Koy ekranı zemini | `ClayStyle.vertical_gradient(DAY_TOP, DAY_BOTTOM)` |
| `region.bulmaca_koyu.icon` | Haritadaki fener | Kodla çizilen kırmızı-beyaz çizgili fener (Görev 16) |
| `item.bulmaca.koy_kayik` | Haritada sallanan kayık; koyda Kayık Yolu yuvasının figürü | Kodla çizilen tekne ve yelken (Görev 15) |
| `item.bulmaca.kayik` | Tahtadaki kayık (üstten) | Kodla çizilen tekne biçimi |
| `item.bulmaca.kaya` | Kaya | Kodla çizilen yedigen |
| `item.bulmaca.iskele` | Liman iskelesi | Kodla çizilen üç tahta |
| `ui.undo` | Geri al düğmesi (ayak izi) | Kodla çizilen iki ayak izi |

Mevcut olup kullanılanlar: `ui.hint`, `ui.home`, `ui.check`, `item.hayvan.ordek`, `item.hayvan.kedi`, `item.hayvan.tavsan`. `tools/missing_assets.gd` bu 7 anahtarı parti 110'a kadar "eksik görsel" olarak listeler; bu beklenen durumdur ve PR 5, 6, 7 açıklamalarına yazılır.

---

## Görev 1: Cihaz sesi "Konuşma sesi" ayarına uyar (PR 1)

**Dal:** `fix/tts-konusma-sesi`

**Files:**
- Modify: `autoload/narrator.gd` (satır 13–21 sabitler ve `tts_backend`; satır 93–105 `say` içindeki TTS dalı; satır 165–168 `_wait_then_finish`; satır 183–186 `_on_tts_utterance_event`)
- Test: `tests/unit/test_narrator.gd`

**Interfaces:**
- Consumes: `SaveService.data["settings"]["vol_voice"]` (0–1).
- Produces:
  - `var tts_volume_lookup: Callable` — `() -> float`; varsayılan `SaveService.data` ayarından `vol_voice` (yoksa 1.0).
  - `func tts_volume() -> int` — son `say()` için hesaplanan 0–100 değer.
  - `func tts_wait_seconds(text: String) -> float` — TTS yolunda bitiş beklemesi (ölçek uygulanmış).
  - `const TTS_BLIND_FACTOR: float = 1.5`, `const TTS_BLIND_PAD_S: float = 1.0`.

**Kurallar:**
- `tts_backend` imzası `(text, voice_id)` kalır (mevcut testler iki parametreli lambda atıyor); varsayılan lambda `TTS_VOLUME` yerine `_tts_volume` üyesini okur. `const TTS_VOLUME` silinir.
- `say()` TTS dalında: `_tts_volume = clampi(roundi(float(tts_volume_lookup.call()) * 100.0), 0, 100)`. `voices.is_empty() or _tts_volume == 0` ise **sessiz yol**: `tts_backend` çağrılmaz, müzik kısılmaz, `last_line_silent = true`, bekleme `estimate_duration(text) * duration_scale`.
- Bitiş olayı güveni: `_tts_event_seen: bool = false`, `_tts_event_misses: int = 0`. `_on_tts_utterance_event` eşleşen jetonda `_tts_event_seen = true` yapar. `_wait_then_finish` zamanlayıcısı dolduğunda satır hâlâ bitmemişse (jeton güncel, `_finished_token != token`) ve satır TTS ile başlatıldıysa `_tts_event_misses += 1`.
- `tts_wait_seconds(text)`: `est = estimate_duration(text) * duration_scale`. `tts_events_available == false` → `est` (bugünkü gibi). Olay var ve (`_tts_event_seen` ya da `_tts_event_misses == 0`) → `est * 3.0 + 2.0` (bugünkü gibi). Olay var sanılıyor ama hiç gelmedi ve en az bir kaçırma var → `est * 1.5 + 1.0`.
- Ses dosyası olan satırlar değişmez (Voice kanalı zaten ayara uyuyor).

- [ ] **Step 1: Testleri yaz** (`tests/unit/test_narrator.gd` sonuna)

```gdscript
func test_tts_volume_follows_voice_setting() -> void:
	_n.tts_volume_lookup = func() -> float: return 0.4
	_n.say(LINE_ID)
	assert_eq(_n.tts_volume(), 40)
	assert_eq(_tts_calls.size(), 1)
	_n.stop()

func test_tts_volume_zero_takes_silent_path() -> void:
	_n.tts_volume_lookup = func() -> float: return 0.0
	_n.say(LINE_ID)
	assert_eq(_tts_calls.size(), 0, "ses 0 iken cihaz sesi çağrılmaz")
	assert_true(_n.last_line_silent)
	assert_eq(_subtitles, [LINE_TEXT] as Array[String])
	await wait_for_signal(_n.line_finished, 3.0)
	assert_eq(_finished, [LINE_ID] as Array[String])

func test_missed_tts_event_shortens_next_wait() -> void:
	_n.tts_events_available = true
	var est: float = _n.estimate_duration(LINE_TEXT) * _n.duration_scale
	assert_almost_eq(_n.tts_wait_seconds(LINE_TEXT), est * 3.0 + 2.0, 0.001)
	_n.say(LINE_ID)
	await wait_for_signal(_n.line_finished, 4.0)  # olay gelmedi, yedek süre doldu
	assert_almost_eq(_n.tts_wait_seconds(LINE_TEXT), est * 1.5 + 1.0, 0.001)
	_n.say(LINE_ID)
	_n._on_tts_utterance_event(_n.current_utterance_id())
	assert_almost_eq(_n.tts_wait_seconds(LINE_TEXT), est * 3.0 + 2.0, 0.001, "olay bir kez geldiyse güvenilir")
```

- [ ] **Step 2: Çalıştır** (`-gselect=test_narrator`) → 3 yeni test FAIL (`tts_volume_lookup` yok).
- [ ] **Step 3: Uygula** (Kurallar'daki gibi; `say()` içinde `seconds` hesabı `tts_wait_seconds(text)` çağrısına iner).
- [ ] **Step 4: Çalıştır** → `test_narrator` ve `test_narrator_interrupt` PASS.
- [ ] **Step 5: Tam paket, sonra commit** — `fix(narrator): cihaz sesi Konuşma sesi ayarına uyar, bitiş olayı gelmeyen cihazda kısa bekler`
- [ ] **Step 6: PR aç.** Açıklamaya: dersin de etkilendiği (ses 0'da kaydı olmayan satır artık okunmaz, altyazı çıkar), tam paket sonucu, elle kontrol (bir Android cihazda Konuşma sesi 0 ve %50).

---

## Görev 2: `LessonRunner` genişleme noktaları (PR 2, davranış aynı)

**Dal:** `chore/tur-calistirici`

**Files:**
- Modify: `scenes/ui/lesson_runner.gd`, `scenes/games/mini_game.gd`
- Create: `tests/helpers/hook_probe_runner.gd`, `tests/integration/test_runner_hooks.gd`

**Interfaces (Produces):** `LessonRunner` içinde, hepsi korumalı adla ve varsayılan gövdesi bugünkü davranış:

| İmza | Çağrıldığı yer (bugünkü satır) | Varsayılan gövde |
|---|---|---|
| `func _bind_app() -> void` | `enter` başı | bugünkü satır 105–114 (servisler, `limit_reached` bağlantısı, `step_delay`) |
| `func _should_warn(round_count: int) -> bool` | `_begin` satır 171 | `BreakAdvisor.should_warn(int(session_timer.remaining_seconds()), round_count)` |
| `func _warn_voice() -> String` | `_begin` satır 181 | `"vo.mola.once_bu_durak"` |
| `func _last_round_voice() -> String` | `_advance` satır 305 | `"vo.mola.son_soru"` |
| `func _prepare_round(pos: int) -> bool` | `_advance`, satır 308'in hemen önü: `if not _prepare_round(_pos): return` | `return true` |
| `func _introduce_round(game: MiniGame, entry: Dictionary, voice_id: String, gen: int) -> void` | `_load_round` satır 368 (else dalı) | `await _say(voice_id)` |
| `func _on_solution_shown(entry: Dictionary) -> void` | `_on_answered` satır 504–510'un yerine | sona yeniden ekleme bloğu (`_requeued`, `_queue.append`, `_pending_later = true`, `_update_dots()`) |
| `func _on_round_recorded(result: RoundResult) -> void` | `_on_finished`, satır 647 ile 648 arası | boş |
| `func _reset_step() -> void` | `_load_round`'da `game.step_done.connect(_reset_step)` | boş |
| `func _can_leave() -> bool` | `_on_home_pressed` satır 691: `if not _can_leave(): return` | `return _active` |
| `func _save_on_exit() -> void` | `_on_home_pressed`, **`_remove_game()` çağrısından önce** | bugünkü satır 699–703 |
| `func _finish_session(time_up: bool, partial: bool) -> void` | `_complete` | bugünkü satır 711–725 ve 727 (`lesson_completed.emit`); `_clear_replay_line()` `_complete`'te kalır ve `_finish_session`'dan önce çağrılır |

Alt sınıfın ezebileceği, kanca sayılmayan mevcut işlevler (sözleşmeye yorum olarak yazılır): `_first_wrong`, `_update_dots`, `_on_limit_reached`, `_apply_region`, `_on_answered`. Motor geri çağrılarını (`_ready`, `_exit_tree`, `_process`) ezen alt sınıf `super` çağırır.

`MiniGame` içinde:
- `signal step_done` — çok adımlı bulmacada bir adım bitti; yardım seviyesi sıfırlanır. Ders şablonları yaymaz.
- `func _praise_line() -> String` — bugünkü satır 272–273'ün gövdesi (`PraisePicker.praise_key` + `pick`); `_submit_answer` bunu çağırır.

**Kurallar:**
- `_save_on_exit()` `_remove_game()`'den öne alınır: gövde `_game`'e bakmıyor, sıra değişikliği kaydı etkilemez; bulmaca tarafı çıkışta oyunun durumunu okuyabilsin diye.
- `_clear_replay_line()` ile `lesson_completed.emit` arasındaki bugünkü sıra korunur (önce temizle, sonra yay).
- Başka hiçbir satır değişmez; yeni üye değişken eklenmez.

- [ ] **Step 1: Özellik testi (bugünkü kodda da geçer).** `tests/integration/test_runner_hooks.gd`; kurulum `tests/integration/test_lesson_runner.gd`'deki `before_each`, `after_each`, `_start`, `_win_round`, `_wrong_answers` ile aynıdır (kopyala; `SAVE_DIR = "user://runner_hooks_test"`), `_start(node_id, script_path := "")` verilen betiği `add_child_autofree`'den önce `_runner.set_script(load(script_path))` ile takar.

```gdscript
# Kancalar varsayılan gövdeleriyle dersin söylediği satırları değiştirmez.
func test_default_hooks_keep_said_sequence() -> void:
	await _start(N1)
	await wait_process_frames(3)
	await _wrong_answers(3)          # 1. yanlış, ipucu, çözüm + sona ekleme
	await _until_round_after(0)
	for i: int in 3:
		await _win_round()
	var fixed: Array[String] = []
	for id: String in _fake.said:
		if id.begins_with("fx.vo.") or id.begins_with("vo.genel.ipucu") or id.begins_with("vo.genel.cozum") \
				or id.begins_with("vo.genel.sonra_tekrar") or id.begins_with("vo.mola."):
			fixed.append(id)
	assert_eq(fixed, EXPECTED_SAID)
	assert_eq(int(_done_summary.get("stars", -1)), EXPECTED_STARS)
```

`EXPECTED_SAID` ve `EXPECTED_STARS` bu adımda, **ayırmadan önce** testi bir kez çalıştırıp çıkan değerlerle sabitlenir (dosyada `const` olarak durur; başında yorum: "ayırmadan önceki koddan alındı, elle değiştirme").

- [ ] **Step 2: Sıra testi (başarısız).** `tests/helpers/hook_probe_runner.gd`: `extends "res://scenes/ui/lesson_runner.gd"`, `var calls: Array[String] = []`; 12 kancanın her biri adını `calls`'a ekler ve `super`'i çağırır (dönüş değeri olanlar `super`'in değerini döndürür, `_introduce_round` `await super(...)`).

```gdscript
func test_hooks_called_in_order() -> void:
	await _start(N1, "res://tests/helpers/hook_probe_runner.gd")
	for i: int in 3:
		await _win_round()
	var c: Array[String] = _runner.calls
	assert_eq(c.slice(0, 5), ["_should_warn", "_prepare_round", "_introduce_round", "_on_round_recorded", "_prepare_round"] as Array[String])
	assert_eq(c[c.size() - 1], "_finish_session")
	assert_eq(c.count("_introduce_round"), 3)
	assert_false(c.has("_on_solution_shown"))

func test_solution_hook_requeues_by_default() -> void:
	await _start(N1, "res://tests/helpers/hook_probe_runner.gd")
	await wait_process_frames(3)
	await _wrong_answers(3)
	assert_eq(_runner.calls.count("_on_solution_shown"), 1)
	assert_eq(_runner.get_node("TopBar/RoundDots").call("total_count"), 4, "tur sona eklendi")

func test_home_calls_save_before_leaving() -> void:
	await _start(N1, "res://tests/helpers/hook_probe_runner.gd")
	await _win_round()
	_runner.get_node("TopBar/HomeButton").pressed.emit()
	assert_eq(_runner.calls.slice(-2), ["_can_leave", "_save_on_exit"] as Array[String])
	assert_almost_eq(_progress.outcome_mastery(_pid, "TEST.1"), 0.3, 0.001, "oynanan tur yine saklanır")

func test_step_done_reaches_reset_step() -> void:
	await _start(N1, "res://tests/helpers/hook_probe_runner.gd")
	_runner.current_game().step_done.emit()
	assert_eq(_runner.calls.count("_reset_step"), 1)
```

`_start` doğrudan `start()` çağırdığı için `_bind_app` listede yoktur.

- [ ] **Step 3: Çalıştır** (`-gselect=test_runner_hooks`) → Step 1 PASS, Step 2 testleri FAIL (kancalar yok, `calls` boş; `step_done` sinyali yok).
- [ ] **Step 4: Uygula.** Tablodaki 12 kanca ve `MiniGame`'in iki eklemesi. Her taşıma kes-yapıştırdır; koşul ve sıra aynı kalır.
- [ ] **Step 5: Çalıştır** → `test_runner_hooks`, `test_lesson_runner`, `test_break_flow`, `test_first_wrong_flow`, `test_praise_wait`, `test_mini_game_praise` PASS; hiçbir mevcut test dosyası değişmedi (`git diff --stat tests/` yalnızca iki yeni dosyayı gösterir).
- [ ] **Step 6: Tam paket, commit, PR** — `chore(runner): LessonRunner genişleme noktalarına ayrıldı (davranış aynı)`. PR açıklamasına kanca tablosu ve "mevcut testler değişmeden geçti" satırı.

---

## Görev 3: `PuzzleConfig`, `PuzzleLadder`, `PuzzleHelp` (PR 3)

**Dal:** `feat/bulmaca-koyu-cekirdek`

**Files:**
- Create: `scripts/core/puzzle_config.gd`, `scripts/core/puzzle_ladder.gd`, `scripts/core/puzzle_help.gd`
- Test: `tests/unit/test_puzzle_ladder.gd`, `tests/unit/test_puzzle_help.gd`

**Interfaces (Produces):**

```gdscript
class_name PuzzleConfig
const GAMES: PackedStringArray = ["slide_boat"]       # 3. ve 4. plan ekler
const VARIANTS: Dictionary = {"slide_boat": 4}        # oyun -> eş biçim sayısı
const PILOT_READY: bool = false
const STEPS: int = 6
const PER_STEP: int = 6
const SET_SIZE: int = 3
const CLEAN_FOR_UP: int = 3
const WINDOW: int = 3
const UNCLEAN_FOR_DOWN: int = 2
const START_STEP: Dictionary = {1: 1, 2: 1, 3: 2}     # sınıf -> basamak (KAPI-1 satır 9/10'a bağlı)
const EXTRA_PUSHES: int = 2                           # temiz: itiş <= en kısa + 2
const NUDGE_PUSH_FACTOR: int = 3                      # itiş > 3 x en kısa -> dürtme
const NUDGE_IDLE_S: float = 20.0
const LIMIT_GRACE_S: float = 60.0
const SET_ESTIMATE_S: int = 150                       # 3 bulmaca x 50 sn
const SEEN_CAP: int = 216                             # 6 basamak x 6 bulmaca x en çok 6 eş biçim
const DEMO_BASE: String = "base"
static func visible(debug_build: bool) -> bool        # PILOT_READY or debug_build
static func start_step(grade: int) -> int             # START_STEP, bilinmeyen sınıf -> 1
static func should_warn(remaining_s: int) -> bool     # remaining_s >= 0 and remaining_s < SET_ESTIMATE_S + MotivationConfig.WARN_MARGIN_S  (= 240)

class_name PuzzleLadder
static func after(step: int, recent: Array, clean: bool, solution_shown: bool) -> Dictionary   # {"step": int, "recent": Array[int]}
static func pick(step: int, ids: PackedStringArray, variants: int, seen: Array) -> String       # "s2.p03#1"
static func note_seen(seen: Array, key: String) -> Array                                        # yeni liste
static func new_record(grade: int) -> Dictionary
static func sanitize(record: Variant, grade: int) -> Dictionary
static func short_id(puzzle_id: String) -> String     # "bulmaca.slide_boat.s2.p03" -> "s2.p03"

class_name PuzzleHelp
const MAX_LEVEL: int = 3                              # 1, 2: ipucu; 3: çözüm
static func after_button(level: int) -> int           # mini(level + 1, 3)
static func after_wrong(level: int, wrong: int) -> int   # wrong == 2 -> maxi(level, 1); wrong >= 3 -> 3; yoksa level
```

**Kurallar (gövdeyi belirleyenler):**
- `after`: `recent`'e `1` (temiz) ya da `0` eklenir, son `WINDOW` öğe tutulur. Sırayla: `solution_shown` → basamak `maxi(1, step - 1)`, `recent = []`. Değilse `recent.size() == 3` ve hepsi `1` → `mini(6, step + 1)`, `recent = []`. Değilse `recent`'teki `0` sayısı `>= 2` → `maxi(1, step - 1)`, `recent = []`. Değilse basamak aynı. Uçta (1'de inme, 6'da çıkma) basamak değişmez ama `recent` yine boşalır.
- `pick`: `ids` basamağın kısa kimlikleri, dosya sırasıyla (`"s2.p01"`…`"s2.p06"`). (1) `id + "#0"` görülmemiş ilk kimlik. (2) Yoksa `v = 1 .. variants - 1` dışta, `ids` içte: görülmemiş ilk `id#v`. (3) Hepsi görüldüyse `seen` baştan (en eski) taranır; `"s<step>."` ile başlayan, kimliği `ids`'te olan ve eş biçimi `< variants` olan ilk anahtar. (4) O da yoksa `ids[0] + "#0"`. `ids` boşsa `""`.
- `note_seen`: anahtar listede varsa çıkarılır, sona eklenir; boyut `SEEN_CAP`'i aşarsa baştan atılır.
- `new_record(grade)`: `{"step": PuzzleConfig.start_step(grade), "recent": [], "last_day": 0, "demo": [], "seen": []}`.
- `sanitize`: sözlük değilse `new_record(grade)`. `step` sayı değilse başlangıç basamağı, sayıysa `clampi(1, 6)`. `recent` → yalnız `0`/`1`, son 3. `last_day` → `maxi(0, int)`. `demo`: `true` → `["base"]`; dizi → yalnız metinler, tekrarsız; başka → `[]`. `seen` → yalnız `^s[1-6]\.p\d\d#\d$` kalıbına uyan metinler, tekrarsız, son `SEEN_CAP`. Bilinmeyen alanlar korunur.

- [ ] **Step 1: Testleri yaz**

```gdscript
# tests/unit/test_puzzle_ladder.gd
extends GutTest

func test_pilot_ready_is_false() -> void:
	assert_false(PuzzleConfig.PILOT_READY, "pilot açılana kadar mağaza derlemesinde görünmez")
	assert_false(PuzzleConfig.visible(false))
	assert_true(PuzzleConfig.visible(true))

func test_start_step_by_grade() -> void:
	assert_eq([PuzzleConfig.start_step(1), PuzzleConfig.start_step(2), PuzzleConfig.start_step(3), PuzzleConfig.start_step(9)], [1, 1, 2, 1])

func test_should_warn_threshold() -> void:
	assert_true(PuzzleConfig.should_warn(239))
	assert_false(PuzzleConfig.should_warn(240))
	assert_false(PuzzleConfig.should_warn(-1), "sınırsız günde uyarı yok")

func test_three_clean_in_a_row_goes_up() -> void:
	var r: Dictionary = PuzzleLadder.after(2, [1, 1], true, false)
	assert_eq(r, {"step": 3, "recent": []})

func test_two_unclean_of_last_three_goes_down() -> void:
	assert_eq(PuzzleLadder.after(3, [0, 1], false, false), {"step": 2, "recent": []})
	assert_eq(PuzzleLadder.after(3, [1], false, false), {"step": 3, "recent": [1, 0]})

func test_solution_goes_down_at_once() -> void:
	assert_eq(PuzzleLadder.after(4, [1, 1], false, true), {"step": 3, "recent": []})

func test_edges_hold_and_clear() -> void:
	assert_eq(PuzzleLadder.after(6, [1, 1], true, false), {"step": 6, "recent": []})
	assert_eq(PuzzleLadder.after(1, [0], false, false), {"step": 1, "recent": []})

func _ids(step: int) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for i: int in range(1, 7):
		out.append("s%d.p%02d" % [step, i])
	return out

func test_pick_order_unseen_base_then_variants_then_oldest() -> void:
	assert_eq(PuzzleLadder.pick(2, _ids(2), 4, []), "s2.p01#0")
	assert_eq(PuzzleLadder.pick(2, _ids(2), 4, ["s2.p01#0", "s2.p02#0"]), "s2.p03#0")
	var seen: Array = []
	for id: String in _ids(2):
		seen.append(id + "#0")
	assert_eq(PuzzleLadder.pick(2, _ids(2), 4, seen), "s2.p01#1")
	seen = ["s3.p01#0", "s2.p04#2"]
	for v: int in 4:
		for id: String in _ids(2):
			if not seen.has("%s#%d" % [id, v]):
				seen.append("%s#%d" % [id, v])
	assert_eq(PuzzleLadder.pick(2, _ids(2), 4, seen), "s2.p04#2", "hepsi görüldüyse o basamağın en eskisi")

func test_pick_ignores_stale_seen_keys() -> void:
	var seen: Array = ["s2.p09#0", "s2.p01#7"]
	for v: int in 4:
		for id: String in _ids(2):
			seen.append("%s#%d" % [id, v])
	assert_eq(PuzzleLadder.pick(2, _ids(2), 4, seen), "s2.p01#0")

func test_note_seen_moves_to_end_and_caps() -> void:
	assert_eq(PuzzleLadder.note_seen(["a", "b"], "a"), ["b", "a"])
	var many: Array = []
	for i: int in PuzzleConfig.SEEN_CAP:
		many.append("k%d" % i)
	var out: Array = PuzzleLadder.note_seen(many, "s1.p01#0")
	assert_eq(out.size(), PuzzleConfig.SEEN_CAP)
	assert_eq(out[0], "k1")

func test_sanitize_repairs_record() -> void:
	var r: Dictionary = PuzzleLadder.sanitize({"step": 9, "recent": [1, "x", 0, 1, 1], "last_day": -4, "demo": true, "seen": ["s1.p01#0", 5, "bozuk"], "extra": 1}, 3)
	assert_eq(r["step"], 6)
	assert_eq(r["recent"], [0, 1, 1])
	assert_eq(r["last_day"], 0)
	assert_eq(r["demo"], ["base"])
	assert_eq(r["seen"], ["s1.p01#0"])
	assert_eq(r["extra"], 1)
	assert_eq(PuzzleLadder.sanitize("x", 3), PuzzleLadder.new_record(3))
	assert_eq(PuzzleLadder.new_record(3), {"step": 2, "recent": [], "last_day": 0, "demo": [], "seen": []})

func test_short_id() -> void:
	assert_eq(PuzzleLadder.short_id("bulmaca.slide_boat.s2.p03"), "s2.p03")
```

```gdscript
# tests/unit/test_puzzle_help.gd
extends GutTest

func test_button_raises_one_level_up_to_solution() -> void:
	assert_eq([PuzzleHelp.after_button(0), PuzzleHelp.after_button(1), PuzzleHelp.after_button(2), PuzzleHelp.after_button(3)], [1, 2, 3, 3])

func test_wrong_answers_raise_floor() -> void:
	assert_eq(PuzzleHelp.after_wrong(0, 1), 0)
	assert_eq(PuzzleHelp.after_wrong(0, 2), 1)
	assert_eq(PuzzleHelp.after_wrong(2, 2), 2, "düğmeyle gelinen seviye düşmez")
	assert_eq(PuzzleHelp.after_wrong(1, 3), 3)
```

- [ ] **Step 2: Çalıştır** (`-gselect=test_puzzle_ladder`, sonra `-gselect=test_puzzle_help`) → FAIL (sınıflar yok).
- [ ] **Step 3: Uygula.** **KAPI-1'e bağlı:** B1 satır 10 kararı "1'e insin" ise `START_STEP = {1: 1, 2: 1, 3: 1}` ve `test_start_step_by_grade` ile `test_sanitize_repairs_record`'un son satırı buna göre yazılır.
- [ ] **Step 4: Çalıştır** → PASS.
- [ ] **Step 5: Commit** — `feat(bulmaca): PuzzleConfig, basamak kuralı ve tek yardım seviyesi`

---

## Görev 4: `SlideBoat` çekirdeği (PR 3)

**Files:**
- Create: `scripts/core/slide_boat.gd`
- Test: `tests/unit/test_slide_boat.gd`

**Tahta biçimi:** `{"size": 4, "rocks": [[0, 0]], "start": [0, 3], "harbor": {"side": "right", "row": 1}}`. Koordinat `[x, y]`, `y` aşağı doğru artar. Liman, `row` satırında `side` kıyısının **dışındaki** çentiktir; tahtanın içinde hücre kaplamaz.

**Interfaces (Produces):**

```gdscript
class_name SlideBoat
const HARBOR: Vector2i = Vector2i(-9, -9)            # kayığın limana girdiği durum
const DIRS: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]
const DIR_NAMES: PackedStringArray = ["right", "left", "down", "up"]
const SIZES: Array[int] = [4, 4, 5, 5, 6, 6]         # basamak 1..6
const ROCK_RANGE: Dictionary = {4: Vector2i(2, 4), 5: Vector2i(3, 6), 6: Vector2i(5, 8)}
static func start_of(board: Dictionary) -> Vector2i
static func rock_set(board: Dictionary) -> Dictionary               # Vector2i -> true
static func slide(board: Dictionary, pos: Vector2i, dir: Vector2i) -> Vector2i
static func path_cells(board: Dictionary, pos: Vector2i, dir: Vector2i) -> Array[Vector2i]   # geçilen hücreler, başlangıç hariç
static func distances(board: Dictionary) -> Dictionary              # Vector2i -> limana en az itiş; başlangıçtan ulaşılan her durum
static func solve(board: Dictionary, from: Vector2i) -> Array[Vector2i]   # en kısa yön dizisi; yoksa []
static func analyze(board: Dictionary) -> Dictionary   # {"moves","states","dead_ends","idle_rocks","branches","solution": Array[Vector2i]}; çözüm yoksa {"moves": -1}
static func validate_structure(board: Dictionary) -> Array[String]  # hata kodları
static func validate(board: Dictionary, step: int) -> Array[String] # yapı + çözücü kuralları
static func validate_demo(board: Dictionary) -> Array[String]
static func variant(board: Dictionary, v: int) -> Dictionary        # bit 0: yatay ayna, bit 1: dikey ayna
static func canonical(board: Dictionary) -> String
```

**Kurallar (gövdeyi belirleyenler):**
- `slide`: her adımda önce liman denetlenir: `dir` yataysa, liman yönündeyse (`right` → `RIGHT`), `pos.y == row` ve `pos.x` kıyı sütunundaysa (`right` → `size - 1`, `left` → `0`) sonuç `HARBOR`. Değilse sıradaki hücre tahta dışı ya da kayaysa durur; yoksa ilerler. Dikey kayma limana girmez. Hiç ilerlemeyen kayma `pos`'u döndürür.
- `distances`: başlangıçtan `DIRS` sırasıyla genişlik öncelikli arama ile ulaşılan bütün durumlar; her birinin limana uzaklığı. Limana ulaşamayan durum sözlükte yoktur.
- `solve`: bulunduğu durumdan, her adımda `DIRS` sırasında uzaklığı tam 1 azaltan **ilk** yön.
- `analyze`: `moves = distances[start]`; `states` = ulaşılan durum sayısı (liman hariç); `dead_ends` = ulaşılıp limana varamayan durum sayısı; `idle_rocks` = hiçbir ulaşılan durumdan hiçbir yönde, **en az bir hücre ilerlemiş** bir kaymayı durdurmayan kaya sayısı (durduran kaya, durulan hücrenin kayma yönündeki komşusudur); `branches` = `solve(board, start)` yolu üzerindeki her durum `p` için, dört kaymanın **farklı** hedefleri arasında `t != p`, `t != önceki durum`, `t != HARBOR` ve `distances[t] >= distances[p]` olanların sayısı, yol boyunca toplam. (Bir önceki konuma geri dönen hamle dal sayılmaz.)
- `validate_structure` kodları: `bad_size` (4–6 değil), `bad_cell` (kaya ya da başlangıç tahta dışı, yinelenen kaya, başlangıç kayada), `bad_harbor` (`side` `left`/`right` değil, `row` `1 .. size - 2` dışında, liman ağzı hücresi kaya ya da başlangıç).
- `validate(board, step)` ek kodları: `size` (`size != SIZES[step - 1]`), `rock_count` (`ROCK_RANGE` dışında), `no_solution`, `moves` (`moves != step + 1`), `dead_end`, `idle_rock`, `twin_variants` (dört eş biçimin `canonical` öncesi anahtarları ikişer ikişer farklı değil).
- `validate_demo`: yapı + `no_solution`, `moves` (tam 2 değil), `dead_end`, `demo_short` (iki itişten biri 2 hücreden kısa).
- `variant`: yatay aynada `x -> size - 1 - x` ve `side` değişir; dikey aynada `y -> size - 1 - y` ve `row -> size - 1 - row`. Kayalar `(x, y)` sırasına dizilir.
- Anahtar (tek eş biçim için): rakam dizgisi `size` + sıralı kayaların `x y` çiftleri + başlangıç `x y` + kıyı (`left` = 0, `right` = 1) + `row`. `canonical` = dört eş biçimin anahtarlarının dizgi sırasıyla en küçüğü. (Bütün değerler tek hanelidir; dizgi sırası sayı sırasıyla aynıdır.)

- [ ] **Step 1: Testleri yaz**

```gdscript
extends GutTest

const G: Dictionary = {"size": 4, "rocks": [[0, 0]], "start": [0, 3], "harbor": {"side": "right", "row": 1}}
const S1: Dictionary = {"size": 4, "rocks": [[0, 0], [0, 3], [1, 1], [2, 1]], "start": [2, 3], "harbor": {"side": "right", "row": 2}}
const S6: Dictionary = {"size": 6, "rocks": [[0, 4], [2, 1], [3, 4], [4, 0], [5, 3]], "start": [5, 1], "harbor": {"side": "right", "row": 4}}

func test_slide_stops_before_rock_and_shore() -> void:
	assert_eq(SlideBoat.slide(G, Vector2i(0, 3), Vector2i.UP), Vector2i(0, 1))
	assert_eq(SlideBoat.slide(G, Vector2i(0, 3), Vector2i.RIGHT), Vector2i(3, 3))
	assert_eq(SlideBoat.slide(G, Vector2i(0, 3), Vector2i.LEFT), Vector2i(0, 3), "ilerleyemeyen kayma yerinde kalır")

func test_slide_enters_harbor_only_along_its_row() -> void:
	assert_eq(SlideBoat.slide(G, Vector2i(0, 1), Vector2i.RIGHT), SlideBoat.HARBOR)
	assert_eq(SlideBoat.slide(G, Vector2i(3, 3), Vector2i.UP), Vector2i(3, 0), "dikey geçiş limana girmez")
	assert_eq(SlideBoat.slide(G, Vector2i(3, 1), Vector2i.RIGHT), SlideBoat.HARBOR)

func test_path_cells() -> void:
	assert_eq(SlideBoat.path_cells(G, Vector2i(0, 3), Vector2i.UP), [Vector2i(0, 2), Vector2i(0, 1)] as Array[Vector2i])

func test_solve_demo_board() -> void:
	assert_eq(SlideBoat.solve(G, Vector2i(0, 3)), [Vector2i.UP, Vector2i.RIGHT] as Array[Vector2i])
	assert_eq(SlideBoat.solve(G, Vector2i(0, 1)), [Vector2i.RIGHT] as Array[Vector2i])

func test_analyze_demo_board() -> void:
	var a: Dictionary = SlideBoat.analyze(G)
	assert_eq([a["moves"], a["states"], a["dead_ends"], a["idle_rocks"]], [2, 6, 0, 0])

func test_analyze_reference_boards() -> void:
	var a: Dictionary = SlideBoat.analyze(S1)
	assert_eq([a["moves"], a["branches"], a["dead_ends"], a["idle_rocks"]], [2, 3, 0, 0])
	assert_eq(a["solution"], [Vector2i.UP, Vector2i.RIGHT] as Array[Vector2i])
	a = SlideBoat.analyze(S6)
	assert_eq([a["moves"], a["branches"], a["states"]], [7, 11, 16])
	assert_eq(a["solution"], [Vector2i.LEFT, Vector2i.DOWN, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.RIGHT, Vector2i.UP, Vector2i.RIGHT] as Array[Vector2i])

func test_validate_accepts_reference_boards() -> void:
	assert_eq(SlideBoat.validate(S1, 1), [] as Array[String])
	assert_eq(SlideBoat.validate(S6, 6), [] as Array[String])
	assert_eq(SlideBoat.validate_demo(G), [] as Array[String])

func test_validate_rejects_wrong_step_dead_end_and_unsolvable() -> void:
	assert_true(SlideBoat.validate(S1, 2).has("moves"))
	# Çözümü 2 itiş (aşağı, sağ) ama ulaşılan iki durumdan limana dönülemiyor.
	var dead: Dictionary = {"size": 4, "rocks": [[0, 2], [2, 0], [3, 2]], "start": [3, 0], "harbor": {"side": "right", "row": 1}}
	assert_eq(int(SlideBoat.analyze(dead)["dead_ends"]), 2)
	assert_true(SlideBoat.validate(dead, 1).has("dead_end"))
	var unsolvable: Dictionary = {"size": 4, "rocks": [[1, 1], [1, 2]], "start": [3, 3], "harbor": {"side": "left", "row": 1}}
	assert_eq(SlideBoat.validate_structure(unsolvable), [] as Array[String])
	assert_true(SlideBoat.validate(unsolvable, 1).has("no_solution"))

func test_structure_errors() -> void:
	assert_true(SlideBoat.validate_structure({"size": 7, "rocks": [], "start": [0, 0], "harbor": {"side": "left", "row": 1}}).has("bad_size"))
	assert_true(SlideBoat.validate_structure({"size": 4, "rocks": [[4, 0]], "start": [0, 0], "harbor": {"side": "left", "row": 1}}).has("bad_cell"))
	assert_true(SlideBoat.validate_structure({"size": 4, "rocks": [[0, 0]], "start": [0, 0], "harbor": {"side": "left", "row": 1}}).has("bad_cell"))
	assert_true(SlideBoat.validate_structure({"size": 4, "rocks": [], "start": [1, 1], "harbor": {"side": "up", "row": 1}}).has("bad_harbor"))
	assert_true(SlideBoat.validate_structure({"size": 4, "rocks": [], "start": [1, 1], "harbor": {"side": "left", "row": 0}}).has("bad_harbor"))
	assert_true(SlideBoat.validate_structure({"size": 4, "rocks": [[3, 1]], "start": [1, 1], "harbor": {"side": "right", "row": 1}}).has("bad_harbor"))

func test_variants_keep_solution_length_and_differ() -> void:
	var keys: Dictionary = {}
	for v: int in 4:
		var b: Dictionary = SlideBoat.variant(S6, v)
		assert_eq(int(SlideBoat.analyze(b)["moves"]), 7)
		keys[JSON.stringify(b)] = true
		assert_eq(SlideBoat.canonical(b), SlideBoat.canonical(S6))
	assert_eq(keys.size(), 4)
	assert_eq(SlideBoat.variant(G, 1)["harbor"], {"side": "left", "row": 1})
	assert_eq(SlideBoat.variant(G, 2)["harbor"], {"side": "right", "row": 2})
	assert_eq(SlideBoat.variant(G, 2)["start"], [0, 0])
```

- [ ] **Step 2: Çalıştır** (`-gselect=test_slide_boat`) → FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → PASS.
- [ ] **Step 5: Commit** — `feat(bulmaca): SlideBoat çözücü, çözümleyici ve doğrulama`

---

## Görev 5: Kayıt: `puzzles`, `settings.puzzles_enabled`, gün sıfırlama, içe aktarma (PR 3)

**Files:**
- Modify: `scripts/core/save_schema.gd` (`default_settings`, `new_profile`, `_fill_defaults`, `_normalize`), `scripts/core/day_reset.gd`, `scripts/core/progress_export.gd` (`prepare_import`), `autoload/progress.gd`
- Test: `tests/unit/test_progress_puzzles.gd`

**Kayıt biçimi (profil içinde):** `"puzzles": {"slide_boat": {"step": 2, "recent": [1, 0], "last_day": 0, "demo": ["base"], "seen": ["s2.p02#1"]}}`. Ayar: `settings.puzzles_enabled` (varsayılan `true`; panel anahtarı 4. planda). `SaveSchema.VERSION` 3 kalır.

**Interfaces (Produces, `Progress`):**

```gdscript
func puzzles_enabled() -> bool                                        # bool değilse true
func puzzle_record(profile_id: String, game: String) -> Dictionary    # kopya; kayıt yoksa new_record(sınıf). Yazmaz.
func next_puzzle(profile_id: String, game: String) -> Dictionary      # {"key","id","step","variant","voice","params"}; içerik yoksa {}
func note_puzzle(profile_id: String, game: String, key: String, clean: bool, solution_shown: bool) -> void
func mark_puzzle_demo(profile_id: String, game: String, mode: String) -> void
func puzzle_demo_seen(profile_id: String, game: String, mode: String) -> bool
func puzzles_on_day(profile_id: String, day: int) -> PackedStringArray
```

`next_puzzle` içeriği Görev 7'nin `content.puzzles(game)` ve `content.puzzle_core(game)` işlevlerinden okur; `params` seçilen eş biçime çevrilmiş tahtadır (`core.variant(params, variant)`). Bu görevde testler `content` yerine aynı iki işlevi taşıyan küçük bir sahte düğüm kullanır (aşağıda).

**Kurallar:**
- `note_puzzle`: kayıt yoksa `new_record` ile açılır; `PuzzleLadder.after` ile `step` ve `recent`, `note_seen` ile `seen` güncellenir; `last_day = clock.today()`; **tek** `save.save()` çağrısı. Bilinmeyen profil ya da `PuzzleConfig.GAMES`'te olmayan oyun → hiçbir şey yazmaz.
- `mark_puzzle_demo`: `demo` listesinde yoksa ekler, tek kayıt.
- `SaveSchema._fill_defaults`: `settings.puzzles_enabled` bool değilse `true` yapılır (`merge` mevcut `null`'ı koruduğu için ayrıca denetlenir); profilde `puzzles` sözlük değilse `{}`.
- `SaveSchema._normalize`: `puzzles` altındaki **her** sözlük kaydında (bilinmeyen oyun adları dâhil) `step`, `last_day` ve `recent` öğeleri tamsayıya çevrilir; kayıt silinmez, başka alanına dokunulmaz.
- `DayReset.apply`: `outcomes` denetimindeki `continue`'dan **önce**, profilin `puzzles` sözlüğündeki her kayıt için `last_day > today` ise `today`.
- `ProgressExport.prepare_import`: göçten sonra her profilde `puzzles` sözlük değilse ya da içindeki bir değer sözlük değilse `bad`; `PuzzleConfig.GAMES`'teki oyunların kayıtları `PuzzleLadder.sanitize(kayıt, sınıf)` ile değiştirilir; bilinmeyen oyun kayıtları olduğu gibi kalır.

- [ ] **Step 1: Testleri yaz** (`tests/unit/test_progress_puzzles.gd`; kurulum `tests/unit/test_progress.gd`'deki gibi: `SaveService` örneği `user://progress_puzzles_test`, `_p.clock.fixed_day = 100`)

```gdscript
# content yerine geçen sahte: Görev 7'deki iki işlevin imzası.
class FakeContent:
	extends Node
	func puzzles(_game: String) -> Array:
		var out: Array = []
		for s: int in range(1, 7):
			for i: int in range(1, 7):
				out.append({"id": "bulmaca.slide_boat.s%d.p%02d" % [s, i], "step": s, "voice": "vo.x",
					"params": {"size": 4, "rocks": [[0, 0]], "start": [0, 3], "harbor": {"side": "right", "row": 1}}})
		return out
	func puzzle_core(_game: String) -> GDScript:
		return load("res://scripts/core/slide_boat.gd") as GDScript
	func node(_id: String) -> Dictionary:
		return {}

func test_new_profile_and_settings_defaults() -> void:
	assert_eq(SaveSchema.new_profile("a", "av", "n", 1)["puzzles"], {})
	assert_true(bool(SaveSchema.default_settings()["puzzles_enabled"]))

func test_puzzles_enabled_non_bool_defaults_true() -> void:
	var d: Dictionary = SaveSchema.new_save()
	d["settings"]["puzzles_enabled"] = null
	assert_true(SaveSchema.migrate(d)["settings"]["puzzles_enabled"] == true)
	d["settings"]["puzzles_enabled"] = false
	assert_true(SaveSchema.migrate(d)["settings"]["puzzles_enabled"] == false)

func test_unknown_game_record_survives_migrate() -> void:
	var d: Dictionary = SaveSchema.new_save()
	var p: Dictionary = SaveSchema.new_profile("a", "av", "n", 2)
	p["puzzles"] = {"gelecek_oyun": {"step": 3.0, "x": [1]}, "slide_boat": {"step": 2.0, "recent": [1.0], "last_day": 7.0, "demo": [], "seen": []}}
	d["profiles"].append(p)
	var out: Dictionary = SaveSchema.migrate(d)["profiles"][0]["puzzles"]
	assert_eq(out["gelecek_oyun"], {"step": 3, "x": [1]})
	assert_eq(typeof(out["slide_boat"]["step"]), TYPE_INT)
	assert_eq(out["slide_boat"]["recent"], [1])

func test_record_default_step_follows_grade_and_does_not_write() -> void:
	assert_eq(int(_p.puzzle_record(_pid3, "slide_boat")["step"]), 2)
	assert_eq(int(_p.puzzle_record(_pid1, "slide_boat")["step"]), 1)
	assert_eq(_profile(_pid1)["puzzles"], {}, "okuma kayıt açmaz")

func test_next_puzzle_then_note_marks_seen_and_day() -> void:
	var n: Dictionary = _p.next_puzzle(_pid1, "slide_boat")
	assert_eq([n["key"], n["id"], n["step"], n["variant"]], ["s1.p01#0", "bulmaca.slide_boat.s1.p01", 1, 0])
	_p.note_puzzle(_pid1, "slide_boat", str(n["key"]), true, false)
	var r: Dictionary = _p.puzzle_record(_pid1, "slide_boat")
	assert_eq([r["seen"], r["recent"], r["last_day"]], [["s1.p01#0"], [1], 100])
	assert_eq(_p.next_puzzle(_pid1, "slide_boat")["key"], "s1.p02#0")

func test_next_puzzle_applies_variant() -> void:
	var seen: Array = []
	for i: int in range(1, 7):
		seen.append("s1.p%02d#0" % i)
	_profile(_pid1)["puzzles"] = {"slide_boat": {"step": 1, "recent": [], "last_day": 0, "demo": [], "seen": seen}}
	var n: Dictionary = _p.next_puzzle(_pid1, "slide_boat")
	assert_eq(n["key"], "s1.p01#1")
	assert_eq(n["params"]["harbor"], {"side": "left", "row": 1}, "eş biçim 1: yatay ayna")

func test_three_clean_raise_step() -> void:
	for i: int in 3:
		_p.note_puzzle(_pid1, "slide_boat", "s1.p0%d#0" % (i + 1), true, false)
	assert_eq(int(_p.puzzle_record(_pid1, "slide_boat")["step"]), 2)

func test_note_puzzle_writes_once() -> void:
	var before: int = _save_count()
	_p.note_puzzle(_pid1, "slide_boat", "s1.p01#0", false, true)
	assert_eq(_save_count() - before, 1)

func test_note_puzzle_touches_only_puzzles() -> void:
	var before: Dictionary = _profile(_pid1).duplicate(true)
	_p.note_puzzle(_pid1, "slide_boat", "s1.p01#0", true, false)
	var after: Dictionary = _profile(_pid1).duplicate(true)
	before.erase("puzzles")
	after.erase("puzzles")
	assert_eq(after, before, "ders ilerlemesi, yıldız, çıkartma değişmez")

func test_unknown_game_is_ignored() -> void:
	_p.note_puzzle(_pid1, "yok_oyun", "s1.p01#0", true, false)
	assert_eq(_profile(_pid1)["puzzles"], {})

func test_demo_mark_and_query() -> void:
	assert_false(_p.puzzle_demo_seen(_pid1, "slide_boat", "base"))
	_p.mark_puzzle_demo(_pid1, "slide_boat", "base")
	_p.mark_puzzle_demo(_pid1, "slide_boat", "base")
	assert_eq(_p.puzzle_record(_pid1, "slide_boat")["demo"], ["base"])
	assert_true(_p.puzzle_demo_seen(_pid1, "slide_boat", "base"))

func test_puzzles_on_day_matches_summary_day_when_clock_set_back() -> void:
	_p.note_puzzle(_pid1, "slide_boat", "s1.p01#0", true, false)
	assert_eq(_p.puzzles_on_day(_pid1, 100), PackedStringArray(["slide_boat"]))
	_p.clock.fixed_day = 99
	load("res://scripts/core/day_reset.gd").apply(_save.data, 99)
	assert_eq(_p.puzzles_on_day(_pid1, _p.clock.today()), PackedStringArray(["slide_boat"]))

func test_day_reset_clamps_puzzle_last_day() -> void:
	var data: Dictionary = {"profiles": [{"outcomes": "bozuk", "puzzles": {"slide_boat": {"last_day": 120}}}]}
	load("res://scripts/core/day_reset.gd").apply(data, 100)
	assert_eq(int(data["profiles"][0]["puzzles"]["slide_boat"]["last_day"]), 100, "outcomes bozuk olsa da çekilir")

func test_import_sanitizes_known_and_keeps_unknown() -> void:
	var d: Dictionary = SaveSchema.new_save()
	var p: Dictionary = SaveSchema.new_profile("a", "av", "n", 3)
	p["puzzles"] = {"slide_boat": {"step": 40, "recent": "x", "seen": [1]}, "gelecek_oyun": {"k": 1}}
	d["profiles"].append(p)
	var res: Dictionary = ProgressExport.prepare_import(ProgressExport.to_json(d))
	assert_eq(str(res["error"]), "")
	var out: Dictionary = res["data"]["profiles"][0]["puzzles"]
	assert_eq([out["slide_boat"]["step"], out["slide_boat"]["recent"], out["slide_boat"]["seen"]], [6, [], []])
	assert_eq(out["gelecek_oyun"], {"k": 1})

func test_import_rejects_non_dictionary_record() -> void:
	var d: Dictionary = SaveSchema.new_save()
	var p: Dictionary = SaveSchema.new_profile("a", "av", "n", 3)
	p["puzzles"] = {"slide_boat": 5}
	d["profiles"].append(p)
	assert_eq(str(ProgressExport.prepare_import(ProgressExport.to_json(d))["error"]), "parent.import_bad")
```

Yardımcılar: `_pid1`, `_pid3` (1. ve 3. sınıf profilleri), `_profile(id)` (kayıttaki profil sözlüğü), `_save_count()` (`_save` yerine `save()` çağrılarını sayan, `SaveService`'i genişleten iç sınıf: `var saves: int` ve `func save() -> void: saves += 1; super()`).

- [ ] **Step 2: Çalıştır** (`-gselect=test_progress_puzzles`) → FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → `test_progress_puzzles`, `test_save_schema`, `test_day_reset`, `test_progress_export`, `test_progress` PASS.
- [ ] **Step 5: Tam paket, commit, PR** — `feat(bulmaca): bulmaca kaydı, ayar anahtarı, gün sıfırlama ve içe aktarma doğrulaması`. PR 3 açıklamasına: şema sürümü değişmedi; eski kayıtlar eksik alanla açılır.

---

## Görev 6: Üretici, 36 tahta, gösterim tahtası, tek sayfa görsel (PR 4)

**Dal:** `content/bulmaca-koyu-kayik`

**Files:**
- Create: `tools/puzzles/slide_boat_gen.gd`, `tools/puzzles/make_slide_boat.gd`, `tools/puzzles/render_slide_boat.gd`, `content/puzzles/slide_boat.json`, `docs/reviews/.gdignore` (boş), `docs/reviews/bulmaca-koyu-kayik-tahtalari.png`
- Test: `tests/unit/test_slide_boat_gen.gd`

**Interfaces:**
- Consumes: `SlideBoat` (Görev 4).
- Produces:

```gdscript
# tools/puzzles/slide_boat_gen.gd  (sahnesiz, statik; class_name yok, preload ile kullanılır)
const SEED: int = 20261223
const TRIES: int = 20000
const DEMO: Dictionary = {"size": 4, "rocks": [[0, 0]], "start": [0, 3], "harbor": {"side": "right", "row": 1}}
const VOICE: String = "vo.bulmaca.slide_boat.yonerge"
static func lcg_next(state: Array[int], n: int) -> int     # state[0] yerinde güncellenir
static func pool(step: int, tries: int) -> Array[Dictionary]   # her öğe {"board", "branches", "order"}
static func pick(pool_items: Array[Dictionary]) -> Array[Dictionary]   # 6 tahta, p01..p06 sırasıyla
static func build(tries: int) -> Dictionary                 # dosyanın tamamı
```

**Dosya biçimi** (`voice` spec §8.1'e uyarak her bulmacada durur):

```json
{
  "game": "slide_boat",
  "demo": {"voice": "vo.bulmaca.slide_boat.yonerge", "params": {"size": 4, "rocks": [[0, 0]], "start": [0, 3], "harbor": {"side": "right", "row": 1}}},
  "puzzles": [
    {"id": "bulmaca.slide_boat.s1.p01", "step": 1, "voice": "vo.bulmaca.slide_boat.yonerge", "params": {"size": 4, "rocks": [[0, 0], [0, 3], [1, 1], [2, 1]], "start": [2, 3], "harbor": {"side": "right", "row": 2}}}
  ]
}
```

Bulmacalar basamak, sonra `pNN` sırasıyla yazılır. `outcomes` alanı yoktur.

### Üreticinin kuralı (gövdeyi belirler; aynen uygulanır)

Rastgelelik Godot'nun üretecinden **gelmez**; sonuç her makinede aynı olsun diye:

```gdscript
static func lcg_next(state: Array[int], n: int) -> int:
	state[0] = (state[0] * 1103515245 + 12345) & 0x7fffffff
	return (state[0] >> 8) % n
```

`pool(step, tries)`: `n = SlideBoat.SIZES[step - 1]`, `state = [(SEED + step) & 0x7fffffff]`, kaya aralığı `r = SlideBoat.ROCK_RANGE[n]`. Görülen kanonik anahtarlar kümesi `canonical(DEMO)` ile başlar. `tries` kez:

1. `k = r.x + lcg_next(state, r.y - r.x + 1)`.
2. `cells = [0, 1, …, n*n - 1]`; `a = 0 .. k` için `j = a + lcg_next(state, n*n - a)`, `cells[a]` ile `cells[j]` yer değiştirir (toplam `k + 1` çekiliş).
3. `side = "left"` eğer `lcg_next(state, 2) == 0`, değilse `"right"`; `row = 1 + lcg_next(state, n - 2)`.
4. Kayalar `cells[0 .. k-1]`, başlangıç `cells[k]`; hücre `c` → `[c % n, c / n]`. Kayalar `(x, y)` sırasına dizilir.
5. Dört çekilişin hepsi yapıldıktan **sonra** elenir: `SlideBoat.validate(board, step)` boş değilse at (liman ağzı kaya ya da başlangıç, çözümsüz, hamle sayısı `step + 1` değil, çıkmaz var, boşta kaya var, eş biçimler farklı değil).
6. `canonical(board)` görülmüşse at; değilse kümeye ekle ve `{"board": board, "branches": analyze(board)["branches"], "order": havuzdaki sıra}` olarak havuza koy.

`pick(pool_items)`: (`branches` azalan, `order` artan) sırala; `top` = ilk `size / 3` öğe (tam sayı bölme): **en çok gerçek yol ayrımı olan üçte bir**. Altı seçim, üçte birin içine eşit aralıkla yayılır:

```gdscript
var chosen: Array[Dictionary] = []
var keys: PackedStringArray = PackedStringArray()
var j: int = 0
for i: int in 6:
	j = maxi(j, i * top.size() / 6)
	while j < top.size():
		var c: String = SlideBoat.canonical(top[j]["board"])
		j += 1
		if _conflicts(c, keys):
			continue
		keys.append(c)
		chosen.append(top[j - 1])
		break
```

`_conflicts(c, keys)`: `c`'nin **kaya bölümü** (ilk rakamdan sonraki `2 * kaya sayısı` rakam) ya da **son dört rakamı** (başlangıç `x y`, kıyı, satır) listedeki bir anahtarınkiyle aynıysa `true`. Böylece aynı kaya dizilişi ya da aynı başlangıç-liman çifti iki kez seçilmez (aynaya göre değişmez). Seçilenler son olarak (`branches` artan, `order` artan) sıralanır ve `p01`…`p06` adını alır. `chosen.size() < 6` ise `build` `push_error` ile durur.

### Hesap: kural her basamakta 6 tahta veriyor

Aynı kural Python'da bire bir uygulanarak çalıştırıldı (`SEED = 20261223`, `TRIES = 20000`):

| Basamak | Tahta | Hamle | Havuz | Üst üçte bir | Dal eşiği | Seçilen | Seçilenlerin dal sayıları | Ulaşılan durum sayıları |
|---|---|---|---|---|---|---|---|---|
| 1 | 4×4 | 2 | 450 | 150 | ≥ 3 | 6 | 3, 4, 4, 4, 5, 5 | 9–12 |
| 2 | 4×4 | 3 | 545 | 181 | ≥ 4 | 6 | 4, 5, 5, 6, 6, 7 | 10–11 |
| 3 | 5×5 | 4 | 604 | 201 | ≥ 5 | 6 | 6, 6, 6, 7, 7, 9 | 11–17 |
| 4 | 5×5 | 5 | 272 | 90 | ≥ 5 | 6 | 6, 6, 6, 7, 8, 11 | 10–17 |
| 5 | 6×6 | 6 | 158 | 52 | ≥ 8 | 6 | 8, 8, 9, 9, 10, 11 | 15–22 |
| 6 | 6×6 | 7 | 107 | 35 | ≥ 7 | 6 | 8, 8, 9, 9, 10, 11 | 16–20 |

Payın genişliği: aynı kural 6 farklı tohumla 20.000 denemede en dar basamakta (6) 76–107 tahtalık havuz ve 25–35 tahtalık üst üçte bir verdi; 10.000 denemede bile (havuz 35–48, üst üçte bir 11–16) her tohumda 6 seçim çıktı. `make_slide_boat.gd`'nin yazdığı havuz sütunu bu tablodaki sayılarla **aynı** olmalıdır; değilse üretici kuraldan sapmıştır.

- [ ] **Step 1: Testleri yaz** (`tests/unit/test_slide_boat_gen.gd`)

```gdscript
extends GutTest

const Gen: GDScript = preload("res://tools/puzzles/slide_boat_gen.gd")

func test_lcg_sequence_is_fixed() -> void:
	var state: Array[int] = [20261224]
	var got: Array[int] = []
	for i: int in 8:
		got.append(Gen.lcg_next(state, 10))
	assert_eq(got, [1, 6, 0, 6, 0, 8, 6, 9] as Array[int])

func test_generator_matches_reference() -> void:
	var p1: Array[Dictionary] = Gen.pool(1, 2000)
	assert_eq(p1.size(), 65)
	assert_eq(p1[0]["board"], {"size": 4, "rocks": [[0, 2], [0, 3], [2, 0], [3, 0]], "start": [2, 3], "harbor": {"side": "right", "row": 1}})
	assert_eq(int(p1[0]["branches"]), 3)
	assert_eq(Gen.pool(6, 2000).size(), 9)

func test_pool_boards_are_valid_and_unique() -> void:
	var seen: Dictionary = {}
	for item: Dictionary in Gen.pool(3, 2000):
		assert_eq(SlideBoat.validate(item["board"], 3), [] as Array[String])
		seen[SlideBoat.canonical(item["board"])] = true
	assert_eq(seen.size(), Gen.pool(3, 2000).size(), "ayna ikizi yok")
	assert_false(seen.has(SlideBoat.canonical(Gen.DEMO)))

func test_pick_returns_six_distinct_from_top_third() -> void:
	var items: Array[Dictionary] = Gen.pool(2, 2000)
	var chosen: Array[Dictionary] = Gen.pick(items)
	assert_eq(chosen.size(), 6)
	var all: Array[int] = []
	for it: Dictionary in items:
		all.append(int(it["branches"]))
	all.sort()
	var threshold: int = all[all.size() - all.size() / 3]
	var rocks: Dictionary = {}
	for i: int in chosen.size():
		assert_true(int(chosen[i]["branches"]) >= threshold, "üst üçte birden")
		if i > 0:
			assert_true(int(chosen[i]["branches"]) >= int(chosen[i - 1]["branches"]), "dal sayısı artan sırada")
		rocks[JSON.stringify(SlideBoat.variant(chosen[i]["board"], 0)["rocks"])] = true
	assert_eq(rocks.size(), 6)

func test_demo_board_is_valid() -> void:
	assert_eq(SlideBoat.validate_demo(Gen.DEMO), [] as Array[String])
```

Bu test dosyası 6.000 tahta çözümler; birkaç saniye sürmesi beklenir.

- [ ] **Step 2: Çalıştır** (`-gselect=test_slide_boat_gen`) → FAIL.
- [ ] **Step 3: `slide_boat_gen.gd`'yi uygula** → PASS.
- [ ] **Step 4: `make_slide_boat.gd`** (`extends SceneTree`): `Gen.build(Gen.TRIES)` sonucunu `content/puzzles/slide_boat.json`'a girintili (`"\t"`) yazar; her basamak için `basamak N: havuz=… üst=… seçilen=6 dallar=[…]` satırı basar; `quit(0)`. Çalıştır: `godot --headless --path . -s res://tools/puzzles/make_slide_boat.gd` (120.000 tahta çözümlenir; birkaç dakika sürebilir). **Çıktıdaki havuz ve dal sütunlarını yukarıdaki tabloyla karşılaştır; biri bile farklıysa dur.** Ayrıca dosyada `s1.p01` = `{"size": 4, "rocks": [[0, 0], [0, 3], [1, 1], [2, 1]], "start": [2, 3], "harbor": {"side": "right", "row": 2}}` ve `s6.p06` = `{"size": 6, "rocks": [[0, 4], [2, 1], [3, 4], [4, 0], [5, 3]], "start": [5, 1], "harbor": {"side": "right", "row": 4}}` olmalıdır.
- [ ] **Step 5: `render_slide_boat.gd`** (`extends SceneTree`): dosyayı okur, 880×1020 piksellik tek `Image`'a çizer ve `docs/reviews/bulmaca-koyu-kayik-tahtalari.png` olarak kaydeder. Izgara: üst satır yalnız gösterim tahtası, altında 6 satır (basamak 1–6) × 6 sütun (`p01`–`p06`); her karo 140×140, hücre 16 px, kenar boşluğu 20. Çizim yalnız `Image.fill_rect` ile: su `Color8(190, 228, 235)`, kaya `Color8(90, 90, 100)`, başlangıç `Color8(240, 150, 40)`, liman kıyının dışında 16×16 `Color8(60, 160, 90)`. Çözüm (`SlideBoat.solve`) her itiş için geçilen hücrelerin ortasına 6×6, durulan hücreye 10×10 kare; renk itiş sırasıyla koyudan açığa (`Color8(40, 40, 160)` → `Color8(170, 170, 255)`). Yazı yoktur; satır ve sütun konumu kimliği verir. `docs/reviews/.gdignore` yoksa oluşturur (PNG içe aktarılmasın, pakete girmesin). Çalıştır ve görseli **aç, bak**: 37 tahta, her birinde çözüm limanda bitiyor.
- [ ] **Step 6 (KAPI-1'e bağlı): gösterim verisi.** Bulgu yoksa `demo` yukarıdaki gibidir. B1 satır 4 ya da 5 bulgusu varsa `demo`'ya `"trial": "right"` eklenir (Bilge önce sağa iter, kıyıya kadar kayar, geri alır). Yalnız satır 11 bulgusu varsa (ve Emrah onayladıysa) `"pre_start": [0, 1]` eklenir (Bilge önce limanın tek itiş uzağından başlar). İkisi birlikte eklenmez. Ekleme `Gen.build`'in sabiti `DEMO_EXTRA: Dictionary`'ye yazılır ki dosya yeniden üretildiğinde kaybolmasın.
- [ ] **Step 7: Commit** — `content(bulmaca): Kayık Yolu üreticisi, 36 tahta ve gösterim tahtası`

---

## Görev 7: `PuzzleValidator`, `ContentDB` yüklemesi, ders turunda bulmaca oyunu hatası (PR 4)

**Files:**
- Create: `scripts/core/puzzle_validator.gd`
- Modify: `autoload/content_db.gd` (`load_all` sonuna `load_puzzles(root.path_join("puzzles"))`), `scripts/core/content_validator.gd` (`_validate_node`, satır 104'teki `TemplateRegistry.has` denetiminin hemen önü), `content/strings.tr.json`
- Test: `tests/unit/test_puzzle_content.gd`, `tests/unit/test_content_validator.gd` (bir test eklenir)

**Interfaces:**
- Consumes: `SlideBoat`, `PuzzleConfig`, `ContentValidator.msg(code, args)`.
- Produces:

```gdscript
class_name PuzzleValidator
const CORES: Dictionary = {"slide_boat": preload("res://scripts/core/slide_boat.gd")}
static func core(game: String) -> GDScript                # yoksa null
static func validate_file(data: Dictionary, has_voice: Callable, deep: bool) -> Array[String]

# ContentDB
func load_puzzles(dir: String) -> void                    # dir/<oyun>.json; hatalar errors'a eklenir
func puzzles(game: String) -> Array                       # dosya sırasıyla; yüklenmediyse []
func puzzle_demo(game: String) -> Dictionary              # {"voice","params"} (+ "trial", "pre_start")
func puzzle_core(game: String) -> GDScript
func puzzle_games() -> PackedStringArray                  # hatasız yüklenen oyunlar
```

**Çekirdek sözleşmesi** (`CORES`'a giren her betik bu statik işlevleri taşır; 3. ve 4. plan kendi çekirdeğini aynı imzalarla ekler): `validate_structure(params) -> Array[String]`, `validate(params, step) -> Array[String]`, `validate_demo(params) -> Array[String]`, `variant(params, v) -> Dictionary`, `canonical(params) -> String`.

**Kurallar (`validate_file`):**
- `game` `PuzzleConfig.GAMES`'te değilse `err.puzzle.unknown_game` ve dön.
- Her bulmaca: `id` `^bulmaca\.<game>\.s([1-6])\.p(0[1-6])$` kalıbına uymalı ve `step` kimlikteki basamakla aynı olmalı (`err.puzzle.bad_id`); yinelenen kimlik `err.puzzle.dup_id`; `outcomes` anahtarı varsa `err.puzzle.outcomes`; `voice` boşsa ya da `has_voice` `false` dönerse `err.puzzle.missing_voice`; `core.validate_structure(params)` kodlarının her biri için `err.puzzle.params`.
- Her basamakta tam `PER_STEP` bulmaca (`err.puzzle.count`).
- `demo`: `voice` denetimi aynı; `validate_structure` ve (derinse) `validate_demo` kodları `err.puzzle.demo`. `trial` varsa `SlideBoat.DIR_NAMES`'te olmalı; `pre_start` varsa tahta içinde, kayada değil ve `solve(params, pre_start).size() == 1` (derinse) olmalı; aykırısı `err.puzzle.demo`.
- `deep == true` iken ek: `core.validate(params, step)` kodları `err.puzzle.params`; `canonical` değeri başka bir bulmacanınkiyle ya da gösterim tahtasınınkiyle aynıysa `err.puzzle.twin`.
- `deep` yalnız `ContentDB.debug_build` iken `true`'dur (test ve geliştirme derlemesi). Yayın derlemesinde yalnız yapı denetlenir; hatalı dosyanın oyunu yüklenmez (`puzzles(game)` boş döner, koy o yuvayı göstermez).

**Kural (`ContentValidator._validate_node`):** bir ders turunun `template` değeri `PuzzleConfig.GAMES`'teyse o tur için **yalnız** `err.content.puzzle_template` eklenir ve turun öbür şablon denetimleri (kayıtlı mı, parametreler) atlanır; şablonun `TemplateRegistry`'de kayıtlı olup olmaması sonucu değiştirmez.

**Yeni metinler (`content/strings.tr.json`):**

| Anahtar | Metin |
|---|---|
| `err.puzzle.unknown_game` | `{game}: bilinmeyen bulmaca oyunu` |
| `err.puzzle.bad_id` | `{id}: bulmaca kimliği ya da basamağı hatalı` |
| `err.puzzle.dup_id` | `{id}: yinelenen bulmaca kimliği` |
| `err.puzzle.count` | `{game}: basamak {step} için {count} bulmaca var, 6 olmalı` |
| `err.puzzle.outcomes` | `{id}: bulmacada öğrenme çıktısı alanı olamaz` |
| `err.puzzle.missing_voice` | `{id}: ses satırı anahtarı bulunamadı: {key}` |
| `err.puzzle.params` | `{id}: tahta hatası: {detail}` |
| `err.puzzle.twin` | `{id}: başka bir bulmacanın ayna ikizi: {other}` |
| `err.puzzle.demo` | `{game}: gösterim tahtası hatası: {detail}` |
| `err.content.puzzle_template` | `{id}: tur {round}: bulmaca oyunu ders turunda kullanılamaz: {template}` |

- [ ] **Step 1: Testleri yaz** (`tests/unit/test_puzzle_content.gd`)

```gdscript
extends GutTest

const PATH: String = "res://content/puzzles/slide_boat.json"
const UNSOLVABLE: Dictionary = {"size": 4, "rocks": [[1, 1], [1, 2]], "start": [3, 3], "harbor": {"side": "left", "row": 1}}

func _data() -> Dictionary:
	return (JSON.parse_string(FileAccess.get_file_as_string(PATH)) as Dictionary).duplicate(true)

func _yes(_k: String) -> bool:
	return true

func _errs(data: Dictionary, deep: bool = true) -> Array[String]:
	return PuzzleValidator.validate_file(data, _yes, deep)

func test_all_boards_pass_deep_validation() -> void:
	assert_eq(_errs(_data()), [] as Array[String])
	assert_eq((_data()["puzzles"] as Array).size(), 36)

func test_no_mirror_twins_across_file() -> void:
	var d: Dictionary = _data()
	d["puzzles"][7]["params"] = SlideBoat.variant(d["puzzles"][6]["params"], 3)
	assert_true(_errs(d).size() >= 1, "ayna ikizi yakalanır")
	assert_eq(_errs(d, false), [] as Array[String], "yapı denetimi ikizi aramaz")

func test_unsolvable_board_caught_only_when_deep() -> void:
	var d: Dictionary = _data()
	d["puzzles"][0]["params"] = UNSOLVABLE
	assert_true(_errs(d, true).size() >= 1)
	assert_eq(_errs(d, false), [] as Array[String])

func test_outcomes_field_is_forbidden() -> void:
	var d: Dictionary = _data()
	d["puzzles"][0]["outcomes"] = ["MAT.1.1.1"]
	assert_eq(_errs(d).size(), 1)

func test_id_step_count_and_voice_rules() -> void:
	var d: Dictionary = _data()
	d["puzzles"][0]["step"] = 2
	assert_true(_errs(d, false).size() >= 1, "kimlikteki basamakla uyuşmuyor")
	d = _data()
	d["puzzles"][1]["id"] = d["puzzles"][0]["id"]
	assert_true(_errs(d, false).size() >= 1, "yinelenen kimlik")
	d = _data()
	(d["puzzles"] as Array).remove_at(35)
	assert_eq(_errs(d, false).size(), 1, "basamak 6'da 5 bulmaca")
	d = _data()
	assert_eq(PuzzleValidator.validate_file(d, func(_k: String) -> bool: return false, false).size(), 37, "36 bulmaca + gösterim")

func test_unknown_game_rejected() -> void:
	var d: Dictionary = _data()
	d["game"] = "yok_oyun"
	assert_eq(_errs(d, false).size(), 1)

func test_demo_extras_validated() -> void:
	var d: Dictionary = _data()
	d["demo"]["trial"] = "sideways"
	assert_eq(_errs(d).size(), 1)
	d = _data()
	d["demo"]["pre_start"] = [0, 1]
	assert_eq(_errs(d), [] as Array[String])
	d["demo"]["pre_start"] = [3, 3]
	assert_eq(_errs(d).size(), 1, "tek itişte limana varmıyor")

func _db(debug: bool) -> Node:
	var db: Node = load("res://autoload/content_db.gd").new()
	autofree(db)
	db.has_voice = _yes
	db.debug_build = debug
	return db

func test_content_db_loads_puzzles() -> void:
	var db: Node = _db(true)
	db.load_puzzles("res://content/puzzles")
	assert_eq(db.errors, [] as Array[String])
	assert_eq(db.puzzles("slide_boat").size(), 36)
	assert_eq(db.puzzle_demo("slide_boat")["params"]["start"], [0, 3])
	assert_eq(db.puzzle_games(), PackedStringArray(["slide_boat"]))
	assert_eq(db.puzzle_core("slide_boat"), PuzzleValidator.core("slide_boat"))
	assert_eq(db.puzzles("yok"), [])

func test_release_load_skips_solver() -> void:
	var dir: String = "user://puzzle_content_test"
	DirAccess.make_dir_recursive_absolute(dir)
	var d: Dictionary = _data()
	d["puzzles"][0]["params"] = UNSOLVABLE
	var f: FileAccess = FileAccess.open(dir.path_join("slide_boat.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	var release: Node = _db(false)
	release.load_puzzles(dir)
	assert_eq(release.errors, [] as Array[String], "yayın derlemesi çözücüyü çalıştırmaz")
	assert_eq(release.puzzles("slide_boat").size(), 36)
	var debug: Node = _db(true)
	debug.load_puzzles(dir)
	assert_true(debug.errors.size() >= 1)
	DirAccess.remove_absolute(dir.path_join("slide_boat.json"))

func test_release_drops_structurally_broken_game() -> void:
	var dir: String = "user://puzzle_content_test"
	DirAccess.make_dir_recursive_absolute(dir)
	var d: Dictionary = _data()
	d["puzzles"][0]["params"]["size"] = 9
	var f: FileAccess = FileAccess.open(dir.path_join("slide_boat.json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	var release: Node = _db(false)
	release.load_puzzles(dir)
	assert_eq(release.puzzles("slide_boat"), [])
	assert_eq(release.puzzle_games(), PackedStringArray())
	DirAccess.remove_absolute(dir.path_join("slide_boat.json"))
```

```gdscript
# tests/unit/test_content_validator.gd  (dosyadaki _unit, _first_round, _validate yardımcılarıyla)
func test_puzzle_game_in_lesson_round_is_error() -> void:
	var u: Dictionary = _unit()
	_first_round(u)["template"] = "slide_boat"
	_first_round(u)["params"] = {"size": 4, "rocks": [[0, 0]], "start": [0, 3], "harbor": {"side": "right", "row": 1}}
	var errs: Array[String] = _validate(u)
	assert_eq(errs.size(), 1)
	assert_true(errs[0].contains("err.content.puzzle_template") or errs[0].contains("bulmaca oyunu"))
```

- [ ] **Step 2: Çalıştır** (`-gselect=test_puzzle_content`) → FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → `test_puzzle_content`, `test_content_validator` PASS; `test_strings` PASS.
- [ ] **Step 5: Commit** — `feat(bulmaca): bulmaca dosyası doğrulayıcısı ve ContentDB yüklemesi`

---

## Görev 8: `tts_only` satırlar ve eksik asset raporunda ayrı gösterim (PR 4)

**Files:**
- Modify: `content/voice_lines.tr.json`, `autoload/narrator.gd` (`say`), `scripts/core/missing_assets_scan.gd`, `tools/missing_assets.gd` (adım 2, "Bütün ses satırları" döngüsü ve rapor çıktısı)
- Test: `tests/unit/test_narrator.gd`, `tests/unit/test_missing_assets_scan.gd`, `tests/unit/test_puzzle_content.gd`

**Yeni satırlar** (hepsi `"speaker": "ANLATICI", "tts_only": true`):

| Anahtar | Metin |
|---|---|
| `vo.bolge.bulmaca_koyu` | `Bulmaca Koyu` |
| `vo.bulmaca.koy_ilk` | `Denizde bir bulmaca koyu var.` |
| `vo.bulmaca.koy_giris` | `Hangi oyunu oynayalım?` |
| `vo.bulmaca.slide_boat.ad` | `Kayık Yolu` |
| `vo.bulmaca.slide_boat.yonerge` | `Kayığı limana götür. Kayık, önüne bir şey çıkana kadar kayar.` |

Kalan bütçe: 3. ve 4. planlar için 5 satır (`vo.bulmaca.matrix_rug.ad`, `.yonerge`, `vo.bulmaca.memory_homes.ad`, `.yonerge`, `.soru`); tavan 12.

**Interfaces (Produces):**
- `Narrator`: `const TTS_ONLY_SILENT_MAX_S: float = 1.0`; `func is_tts_only(id: String) -> bool`.
- `MissingAssetsScan`: `static func tts_only_keys(voice_lines: Dictionary) -> PackedStringArray` (sıralı); `static func tts_only_text(keys: PackedStringArray) -> String` → ilk satırı `Bilerek kayıtsız (cihaz sesi): N`, ardından her anahtar bir satır.

**Kurallar:**
- `Narrator.say`: satır `tts_only` ise `audio_lookup` yine denenir (ileride kayıt gelirse çalar). TTS yolunda bekleme: olaylar güvenilirken de `est * 1.5 + 1.0` (Görev 1'in `tts_wait_seconds`'ına `tts_only: bool = false` parametresi eklenir; `true` iken `3.0 / 2.0` çifti hiç kullanılmaz). Sessiz yolda (Türkçe ses yok ya da ses 0) bekleme `minf(est, TTS_ONLY_SILENT_MAX_S * duration_scale)`: okuyamayan çocuk boş yere beklemez.
- `tools/missing_assets.gd`: adım 2'de `tts_only` satırların anahtarı `keys`'e **eklenmez**; raporun sonunda (`TOPLAM eksik` satırından sonra) `Scan.tts_only_text(...)` basılır. `build/missing_assets.md` ses tablosuna da girmezler.

- [ ] **Step 1: Testleri yaz**

```gdscript
# tests/unit/test_narrator.gd
func test_tts_only_line_uses_short_wait() -> void:
	_n._ensure_loaded()
	_n._lines["vo.test.tts"] = {"text": LINE_TEXT, "speaker": "ANLATICI", "tts_only": true}
	_n.tts_events_available = true
	var est: float = _n.estimate_duration(LINE_TEXT) * _n.duration_scale
	assert_true(_n.is_tts_only("vo.test.tts"))
	assert_false(_n.is_tts_only(LINE_ID))
	assert_almost_eq(_n.tts_wait_seconds(LINE_TEXT, true), est * 1.5 + 1.0, 0.001)

func test_tts_only_silent_wait_is_capped() -> void:
	_n._ensure_loaded()
	_n._lines["vo.test.tts"] = {"text": "a".repeat(200), "speaker": "ANLATICI", "tts_only": true}
	_n.duration_scale = 1.0
	_n.tts_voice_lookup = func() -> PackedStringArray: return PackedStringArray()
	_n.say("vo.test.tts")
	assert_true(_n.last_line_silent)
	await wait_for_signal(_n.line_finished, 1.5)
	assert_eq(_finished, ["vo.test.tts"] as Array[String], "14 sn yerine en çok 1 sn")
```

```gdscript
# tests/unit/test_missing_assets_scan.gd
func test_tts_only_lines_not_counted_missing() -> void:
	var lines: Dictionary = {"vo.a.b": {"text": "x"}, "vo.c.d": {"text": "y", "tts_only": true}, "vo.e.f": {"text": "z", "tts_only": false}}
	assert_eq(Scan.tts_only_keys(lines), PackedStringArray(["vo.c.d"]))
	var text: String = Scan.tts_only_text(PackedStringArray(["vo.c.d"]))
	assert_true(text.begins_with("Bilerek kayıtsız (cihaz sesi): 1"))
	assert_true(text.contains("vo.c.d"))

# tests/unit/test_puzzle_content.gd
func test_puzzle_voice_lines_are_tts_only_and_within_budget() -> void:
	var lines: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://content/voice_lines.tr.json"))
	var count: int = 0
	for k: String in lines:
		if bool((lines[k] as Dictionary).get("tts_only", false)):
			count += 1
			assert_true(k.begins_with("vo.bulmaca.") or k == "vo.bolge.bulmaca_koyu", k)
	assert_eq(count, 5)
	assert_true(count <= 12, "yeni kayıtsız satır tavanı")
	for id: String in ["vo.bolge.bulmaca_koyu", "vo.bulmaca.koy_ilk", "vo.bulmaca.koy_giris", "vo.bulmaca.slide_boat.ad", "vo.bulmaca.slide_boat.yonerge"]:
		assert_true(lines.has(id), id)

func test_real_file_has_no_errors_with_real_voice_lines() -> void:
	var db: Node = load("res://autoload/content_db.gd").new()
	autofree(db)
	db.debug_build = true
	db.load_puzzles("res://content/puzzles")
	assert_eq(db.errors, [] as Array[String])
```

3. ve 4. planlar satır ekledikçe `assert_eq(count, 5)` sayısını günceller; tavan denetimi kalır.

- [ ] **Step 2: Çalıştır** → FAIL.
- [ ] **Step 3: Uygula.** Satırlar eklenir; araçta ve `Narrator`'da Kurallar.
- [ ] **Step 4: Çalıştır** → `test_narrator`, `test_missing_assets_scan`, `test_puzzle_content` PASS. Sonra `godot --headless --path . -s res://tools/missing_assets.gd`: `TOPLAM eksik` sayısı bu PR'dan öncekiyle aynı; altında `Bilerek kayıtsız (cihaz sesi): 5`.
- [ ] **Step 5: Tam paket, commit, PR** — `content(bulmaca): cihaz sesiyle okunan 5 satır ve eksik raporunda ayrı gösterim`. PR 4 açıklamasına: tek sayfa tahta görseli, üretici çıktısı (havuz tablosu), `ContentValidator` hatasız, eksik asset raporunun son iki satırı. **KAPI-1 satır 4, 5 ya da 11 uygulandıysa** spec §4.5'e bir satırlık not ("gösterime deneme itişi / tek itişlik ön adım eklendi, B1 bulgusu") aynı PR'da düşülür.

---

## Görev 9: `PuzzleGame` tabanı ve Kayık Yolu: tahta, girdi, geri al (PR 5)

**Dal:** `feat/bulmaca-koyu-kayik`

**Files:**
- Create: `scenes/games/puzzle_game.gd`, `scenes/games/slide_boat/slide_boat.gd`, `scenes/games/slide_boat/slide_boat.tscn` (kök `Control`, betik bağlı, 1920×1080, başka düğüm yok)
- Modify: `scripts/core/template_registry.gd` (`SCENES`'e `"slide_boat": "res://scenes/games/slide_boat/slide_boat.tscn"`)
- Test: `tests/integration/test_play_slide_boat.gd` (`extends "res://tests/helpers/template_harness.gd"`)

**Interfaces (Produces):**

```gdscript
class_name PuzzleGame
extends MiniGame
signal nudge_requested                       # bulmaca başına en çok bir kez
var help_used: bool = false                  # herhangi bir yardım seviyesi gösterildi
var demo_turn: bool = false                  # çocuğun gösterim sırası (runner setup'tan sonra, girdiyi açmadan önce atar)
func show_help(level: int) -> void           # 1, 2: ipucu; 3: çözüm (oyunu bitirir). Alt sınıf ezer, super çağırır.
func show_hint(level: int) -> void           # MiniGame sözleşmesi: 1 -> show_help(1), 2 -> show_help(3)
func puzzle_clean() -> bool                  # varsayılan: not help_used and wrong_count == 0
func solves_per_step() -> bool               # varsayılan false; true ise çözüm yalnız geçerli adımı çözer
func praise_clean_id() -> String             # varsayılan "vo.ovgu.surec.3"
func watch_seconds(demo: Dictionary) -> float            # izleme bölümünün süresi (hız çarpanı 1 iken)
func play_demo(demo: Dictionary, time_scale: float) -> void   # await edilir; izleme bölümünü oynatır
func skip_demo() -> void                     # süren play_demo hemen biter
func cancel_gesture() -> void                # yarım kalmış kaydırma / basılı tutma bırakılır
func _praise_line() -> String                # helped -> "vo.ovgu.birlikte"; puzzle_clean() -> praise_clean_id(); yoksa "vo.ovgu.surec.3"
```

`PuzzleGame.show_help(level)`: `help_used = true`; `level >= 3` ise `helped = true`. Övgüde sessiz tur kuralı yoktur (ziyaret 3 bulmaca; her biri bir satır alır).

`slide_boat.gd` (`extends PuzzleGame`):

```gdscript
const CELL: float = 130.0
const BOARD_BOX: Rect2 = Rect2(440, 222, 780, 780)        # 6 x 130; küçük tahta kutuda ortalanır
const HARBOR_SIZE: Vector2 = Vector2(130, 114)            # kıyının dışında; y = satır üstü + 8
const ARROW_SIZE: float = 160.0
const ARROW_POS: Dictionary = {"up": Vector2(1560, 630), "left": Vector2(1376, 814), "down": Vector2(1560, 814), "right": Vector2(1744, 814)}
const UNDO_RECT: Rect2 = Rect2(1565, 210, 150, 150)
const SLIDE_S_PER_CELL: float = 0.25
const SLIDE_MAX_S: float = 0.8
const SWIPE_MIN: float = 60.0
const BUMP_PX: float = 12.0
const BUMP_S: float = 0.12
const UNDO_S: float = 0.2
const DEMO_GLOW_IDLE_S: float = 10.0
const DEMO_GLOW_PUSHES: int = 4
func push(dir: Vector2i) -> void             # ok düğmesi ve kaydırmanın ortak yolu
func undo() -> void
func boat_cell() -> Vector2i                 # limandaysa SlideBoat.HARBOR
func push_count() -> int
func shortest() -> int
func board_origin() -> Vector2
func touch_targets() -> Array[Control]       # dört ok + geri al
func _debug_push(dir_name: String) -> void   # girdi kilidini beklemeden push
func _debug_solve() -> void                  # kalan en kısa yolu sırayla iter
static func validate_params(p: Dictionary) -> Array[String]   # SlideBoat.validate_structure
```

**Kurallar:**
- **Tahta:** `origin = BOARD_BOX.position + (BOARD_BOX.size - Vector2(n, n) * CELL) / 2`. Hücreler `ClayStyle.IVORY` kil kareler (aralık 5 px); kaya, kayık, iskele için doku varsa (`AssetRegistry.texture(key) != null`) doku, yoksa kodla biçim: kaya `ClayStyle.COCOA` yedigen, kayık `ClayStyle.EMBER` tekne (sivri burun kayma yönüne döner), iskele `ClayStyle.CARAMEL` üç tahta. Liman çentiğinde `item.hayvan.ordek` (96×96) durur. Hücreler dokunulmazdır.
- **Girdi:** dört ok düğmesi (kil düğme, `ClayStyle.BUTTER`, ok kodla çizilir), `is_press(event)` ile; tahta üstünde kaydırma: basış tahta kutusunun içinde başlar, bırakışta ya da sürüklemede yer değiştirme `>= SWIPE_MIN` olunca baskın eksen yönüne **bir** `push`; kayığın üstünde başlayan kaydırma da aynıdır. Tahtaya yalnız dokunmak (yer değiştirme `< SWIPE_MIN`) dört oku bir kez büyütür (ölçek 1,12, 0,3 sn; hareket azaltılmışsa 0,3 sn aydınlanma). Uzun basma yoktur. İlk geçerli girdide `input_started` yayılır.
- **`push(dir)`:** `_can_input()` değilse ya da kayma sürüyorsa yok sayılır (aynı karede gelen dokunma + öykünülmüş fare ikinci kez itmez). Hedef `SlideBoat.slide`. Hedef = bulunduğu hücre ise **itiş sayılmaz**: kayık `BUMP_PX` kadar o yöne gidip `BUMP_S`'de döner, `sfx.toy_wood`, engelin kenarı 0,3 sn kalın çizgiyle belirir. Değilse `push_count += 1`, önceki hücre geri al yığınına girer, `sfx.toy_water`, kayık `minf(hücre sayısı * SLIDE_S_PER_CELL, SLIDE_MAX_S)` sürede kayar (limana giren kaymada çentik de bir hücre sayılır); geçtiği her hücreye iz noktası (çap 18 px, `ClayStyle.TEAL` %35) konur. Kaya ya da kıyıda durunca `sfx.toy_wood`, kayık ve engel 0,12 sn hafif ezilir, engelin önünde iki kısa yay belirir ve bir sonraki itişe kadar kalır. Limana girince `sfx.toy_bell`, ördek bir kez zıplar, `_mark_correct(liman)`, sonra `_submit_answer(true)`.
- **Uzaklık azaldıysa** (`distances[yeni] < distances[eski]`) kayma bitince `step_done` yayılır (yardım seviyesi sıfırlanır).
- **`undo()`:** yığın boşsa hiçbir şey; değilse kayık `UNDO_S`'de önceki hücreye döner, son itişin izleri ve yayları silinir. `push_count` **azalmaz** (geri alınan itiş de sayılır), geri alma itiş sayılmaz. Düğme hep görünür; yığın boşken `modulate.a = 0.5`.
- **`puzzle_clean()`:** `not help_used and push_count <= shortest() + PuzzleConfig.EXTRA_PUSHES`. `praise_clean_id()` → `"vo.ovgu.grid.1"` ("Yolu planladın!").
- **Hamle sayısı, kalan itiş, süre ekranda yoktur.**
- **Hareketi azalt:** kayma canlandırılmaz; iz noktaları hücre hücre 0,1 sn arayla belirir, kayık son hücrede görünür; ezilme ve zıplama yok, yaylar ve onay işareti aynen görünür.
- `cancel_gesture()`: süren kaydırma takibi sıfırlanır. `_notification(NOTIFICATION_APPLICATION_FOCUS_OUT)` ve `NOTIFICATION_WM_WINDOW_FOCUS_OUT` bunu çağırır.

- [ ] **Step 1: Testleri yaz**

```gdscript
extends "res://tests/helpers/template_harness.gd"

const G: Dictionary = {"size": 4, "rocks": [[0, 0]], "start": [0, 3], "harbor": {"side": "right", "row": 1}}

func _boat(params: Dictionary = G) -> PuzzleGame:
	return make("slide_boat", params) as PuzzleGame

func _settled(g: PuzzleGame) -> void:
	await wait_until(func() -> bool: return g._can_input() or g.is_done(), 3.0)

func test_registered_and_validates_structure() -> void:
	assert_true(TemplateRegistry.has("slide_boat"))
	assert_eq(TemplateRegistry.validate("slide_boat", G), [] as Array[String])
	assert_true(TemplateRegistry.validate("slide_boat", {"size": 9}).size() >= 1)

func test_touch_targets_are_large() -> void:
	var g: PuzzleGame = _boat()
	assert_touch_targets(g)
	assert_eq(g.call("touch_targets").size(), 5)

func test_push_slides_until_rock() -> void:
	var g: PuzzleGame = _boat()
	g.push(Vector2i.UP)
	await _settled(g)
	assert_eq(g.boat_cell(), Vector2i(0, 1))
	assert_eq(g.push_count(), 1)
	assert_true(fake.sfx.has("sfx.toy_water") and fake.sfx.has("sfx.toy_wood"))

func test_blocked_push_does_not_count() -> void:
	var g: PuzzleGame = _boat()
	g.push(Vector2i.LEFT)
	await _settled(g)
	assert_eq([g.boat_cell(), g.push_count()], [Vector2i(0, 3), 0])

func test_reaching_harbor_finishes_clean() -> void:
	var g: PuzzleGame = _boat()
	g.push(Vector2i.UP)
	await _settled(g)
	g.push(Vector2i.RIGHT)
	await wait_until(func() -> bool: return results.size() == 1, 4.0)
	assert_eq(g.boat_cell(), SlideBoat.HARBOR)
	assert_true(g.puzzle_clean())
	assert_eq(g.last_praise_id, "vo.ovgu.grid.1")
	assert_true(fake.sfx.has("sfx.toy_bell"))

func test_too_many_pushes_is_not_clean() -> void:
	var g: PuzzleGame = _boat()
	for d: Vector2i in [Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
		g.push(d)
		await _settled(g)
	g.push(Vector2i.RIGHT)
	await wait_until(func() -> bool: return results.size() == 1, 4.0)
	assert_eq(g.push_count(), 6, "en kısa 2 + pay 2 = 4'ü aştı")
	assert_false(g.puzzle_clean())
	assert_eq(g.last_praise_id, "vo.ovgu.surec.3")

func test_undo_restores_cell_but_keeps_count() -> void:
	var g: PuzzleGame = _boat()
	g.push(Vector2i.RIGHT)
	await _settled(g)
	g.undo()
	await _settled(g)
	assert_eq([g.boat_cell(), g.push_count()], [Vector2i(0, 3), 1])
	g.undo()
	assert_eq(g.boat_cell(), Vector2i(0, 3), "boş yığında geri al bir şey yapmaz")

func test_step_done_only_when_distance_drops() -> void:
	var g: PuzzleGame = _boat()
	var steps: Array[int] = [0]
	g.step_done.connect(func() -> void: steps[0] += 1)
	g.push(Vector2i.RIGHT)        # (3,3): limana uzaklık 2 -> 3
	await _settled(g)
	assert_eq(steps[0], 0)
	g.push(Vector2i.LEFT)         # (0,3): 3 -> 2
	await _settled(g)
	assert_eq(steps[0], 1)
	g.undo()                      # geri alma sinyal yaymaz
	await _settled(g)
	assert_eq(steps[0], 1)
	g.push(Vector2i.LEFT)
	await _settled(g)
	g.push(Vector2i.UP)           # (0,1): 2 -> 1
	await _settled(g)
	assert_eq(steps[0], 3)

func test_touch_and_emulated_mouse_push_once() -> void:
	var g: PuzzleGame = _boat()
	g.push(Vector2i.UP)
	g.push(Vector2i.UP)            # aynı karede ikinci olay
	await _settled(g)
	assert_eq(g.push_count(), 1)

func test_swipe_on_board_pushes_once_and_tap_does_not() -> void:
	var g: PuzzleGame = _boat()
	var from: Vector2 = g.board_origin() + Vector2(65, 65)
	g.call("_swipe_begin", from)
	g.call("_swipe_move", from + Vector2(20, 5))
	assert_eq(g.push_count(), 0, "60 px altı kaydırma itmez")
	g.call("_swipe_end", from + Vector2(20, 5))
	assert_eq(g.push_count(), 0)
	g.call("_swipe_begin", from)
	g.call("_swipe_move", from + Vector2(70, 10))
	g.call("_swipe_move", from + Vector2(140, 10))
	await _settled(g)
	assert_eq([g.push_count(), g.boat_cell()], [1, Vector2i(3, 3)])

func test_focus_out_cancels_hold_and_swipe() -> void:
	var g: PuzzleGame = _boat()
	var from: Vector2 = g.board_origin() + Vector2(65, 65)
	g.call("_swipe_begin", from)
	g.notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.call("_swipe_move", from + Vector2(200, 0))
	assert_eq(g.push_count(), 0)

func test_runner_hold_blocks_push() -> void:
	var g: PuzzleGame = _boat()
	g.runner_hold = true
	g.push(Vector2i.UP)
	assert_eq(g.push_count(), 0)

func test_no_counter_or_timer_label() -> void:
	var g: PuzzleGame = _boat()
	var shown: Array = g.find_children("*", "Label", true, false).filter(func(l: Label) -> bool:
		return l.name != "PlaceholderLabel" and l.is_visible_in_tree() and l.text != "")
	assert_eq(shown.size(), 0, "ekranda sayı ya da yazı yok")
```

`_swipe_begin`, `_swipe_move`, `_swipe_end` oyun alanı koordinatı alan iç işlevlerdir; `_gui_input` olayları bunlara çevirir.

- [ ] **Step 2: Çalıştır** (`-gselect=test_play_slide_boat`) → FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → PASS; `test_template_params`, `test_templates_play` PASS.
- [ ] **Step 5: Commit** — `feat(bulmaca): PuzzleGame tabanı ve Kayık Yolu tahtası, girdi, geri al`

---

## Görev 10: Kayık Yolu: ipuçları, çözüm, dürtme, görsel ikizler (PR 5)

**Files:**
- Modify: `scenes/games/slide_boat/slide_boat.gd`
- Test: `tests/integration/test_play_slide_boat.gd`

**Interfaces (Produces):** `func hint_arrow() -> String` (parlayan okun adı, yoksa `""`), `func hint_cell() -> Vector2i` (işaretli durak hücresi; yoksa `Vector2i(-1, -1)`; liman ise `SlideBoat.HARBOR`).

**Kurallar:**
- **Yardım kayığın bulunduğu yere göredir.** `show_help(1)`: `SlideBoat.solve(board, boat_cell())[0]` yönündeki ok `_glow` alır ve çevresine 8 px kalın halka çizilir (biçim ipucu; yalnız renk değil). `show_help(2)`: aynı ok + kayığın o itişte **duracağı hücre** kesik çizgili yuvarlak köşeli çerçeveyle (`ClayStyle.draw_dashed_round_rect`, 6 px) işaretlenir; durak limansa çerçeve liman çentiğine çizilir. İşaretler bir sonraki itişte ya da geri almada silinir.
- `show_help(3)`: girdi kapanır, kalan en kısa yol sırayla oynatılır (her kayma normal süresinde, aralarında 0,4 sn), sonra `_submit_answer(true)`; `helped == true` olduğundan övgü `vo.ovgu.birlikte`.
- **Dürtme:** bulmaca başına bir kez `nudge_requested` yayılır: `push_count > PuzzleConfig.NUDGE_PUSH_FACTOR * shortest()` olduğunda ya da `_can_input()` doğruyken girdisiz geçen süre `PuzzleConfig.NUDGE_IDLE_S`'ye ulaştığında. Süre `_process`'te `minf(delta, 1.0)` ile birikir, her geçerli girdide sıfırlanır. Dürtme yardım sayılmaz (`help_used` değişmez).
- **Çocuğun gösterim sırası (`demo_turn == true`):** dürtme yerine, `DEMO_GLOW_IDLE_S` girdisizlik ya da limana varmadan `DEMO_GLOW_PUSHES` itiş olunca doğru ok **bir kez** `show_help(1)` görseliyle parlar; `help_used` değişmez, `nudge_requested` yayılmaz.
- **Her sesin görsel ikizi:** kayma sesi ↔ iz noktaları; çarpma sesi ↔ ezilme ve iki yay; zil ↔ onay işareti ve ördeğin zıplaması; yanlış sesi yoktur.

- [ ] **Step 1: Testleri yaz**

```gdscript
func test_hint_one_glows_next_correct_arrow_from_current_cell() -> void:
	var g: PuzzleGame = _boat()
	g.push(Vector2i.RIGHT)             # (3,3): buradan en kısa yol yukarı değil; çözücü ne diyorsa o
	await _settled(g)
	g.show_help(1)
	var expect: Vector2i = SlideBoat.solve(G, Vector2i(3, 3))[0]
	assert_eq(g.call("hint_arrow"), SlideBoat.DIR_NAMES[SlideBoat.DIRS.find(expect)])
	assert_true(g.help_used)
	assert_false(g.helped, "ipucu çözüm değildir")

func test_hint_two_marks_stop_cell() -> void:
	var g: PuzzleGame = _boat()
	g.show_help(2)
	assert_eq(g.call("hint_arrow"), "up")
	assert_eq(g.call("hint_cell"), Vector2i(0, 1))
	g.push(Vector2i.UP)
	await _settled(g)
	assert_eq(g.call("hint_arrow"), "", "itişle ipucu silinir")
	g.show_help(2)
	assert_eq(g.call("hint_cell"), SlideBoat.HARBOR)

func test_helped_puzzle_is_not_clean() -> void:
	var g: PuzzleGame = _boat()
	g.show_help(1)
	g.call("_debug_solve")
	await wait_until(func() -> bool: return results.size() == 1, 5.0)
	assert_false(g.puzzle_clean())
	assert_eq(g.last_praise_id, "vo.ovgu.surec.3")

func test_solution_plays_rest_and_praises_together() -> void:
	var g: PuzzleGame = _boat()
	g.push(Vector2i.RIGHT)
	await _settled(g)
	g.show_hint(2)                     # MiniGame sözleşmesi: çözüm
	await wait_until(func() -> bool: return results.size() == 1, 8.0)
	assert_eq(g.boat_cell(), SlideBoat.HARBOR)
	assert_true(results[0].helped)
	assert_eq(g.last_praise_id, "vo.ovgu.birlikte")

func test_nudge_once_after_three_times_shortest() -> void:
	var g: PuzzleGame = _boat()
	var n: Array[int] = [0]
	g.nudge_requested.connect(func() -> void: n[0] += 1)
	for i: int in 4:
		for d: Vector2i in [Vector2i.RIGHT, Vector2i.LEFT]:
			g.push(d)
			await _settled(g)
	assert_eq(g.push_count(), 8)
	assert_eq(n[0], 1, "7. itişte bir kez (3 x 2 = 6'yı aşınca)")
	assert_false(g.help_used)

func test_nudge_after_idle_and_huge_frame_ignored() -> void:
	var g: PuzzleGame = _boat()
	var n: Array[int] = [0]
	g.nudge_requested.connect(func() -> void: n[0] += 1)
	g._process(500.0)
	assert_eq(n[0], 0, "tek büyük kare en çok 1 sn sayılır")
	for i: int in 20:
		g._process(1.0)
	assert_eq(n[0], 1)

func test_demo_turn_glows_instead_of_nudging() -> void:
	var g: PuzzleGame = _boat()
	g.demo_turn = true
	var n: Array[int] = [0]
	g.nudge_requested.connect(func() -> void: n[0] += 1)
	for i: int in 10:
		g._process(1.0)
	assert_eq(g.call("hint_arrow"), "up")
	assert_eq(n[0], 0)
	assert_false(g.help_used)

func test_reduce_motion_push_lands_without_tween() -> void:
	SaveService.data["settings"]["reduce_motion"] = true
	var g: PuzzleGame = _boat()
	g.push(Vector2i.UP)
	await _settled(g)
	assert_eq(g.boat_cell(), Vector2i(0, 1))
	assert_eq(g.call("trail_count"), 2, "iz noktaları yine belirir")
	SaveService.data["settings"]["reduce_motion"] = false
```

`trail_count() -> int` ekrandaki iz noktası sayısını döndüren test yardımcısıdır.

- [ ] **Step 2: Çalıştır** → yeni testler FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → PASS.
- [ ] **Step 5: Commit** — `feat(bulmaca): Kayık Yolu ipuçları, çözüm ve dürtme`

---

## Görev 11: Kayık Yolu: Bilge'nin gösterimi (PR 5) — bir bölümü KAPI-1'e bağlı

**Files:**
- Modify: `scenes/games/slide_boat/slide_boat.gd`
- Test: `tests/integration/test_play_slide_boat.gd`

**Interfaces:** `PuzzleGame.play_demo(demo, time_scale)`, `watch_seconds(demo)`, `skip_demo()` (Görev 9'da imzalandı). `demo` = dosyadaki `demo` sözlüğü (`params`, isteğe bağlı `trial`, `pre_start`). `play_demo` çağrıldığında oyun `demo["params"]` ile kurulmuş olmalıdır; girdi baştan sona kapalıdır ve hiçbir adım sese bağlı değildir (yalnız zamanlayıcı).

**Zaman çizelgesi** (saniye; `time_scale` ile çarpılır, testte 0):

| Sabit | Değer | Ne |
|---|---|---|
| `DEMO_LEAD_S` | 1.5 | Tahta görünür, ördek el sallar, oklar soluk (`modulate.a = 0.45`) |
| `DEMO_MARK_S` | 0.8 | Bilge'nin işareti (`_bilge_mark`) oka süzülür; ok tam renge döner |
| `DEMO_PRESS_S` | 0.1 | Ok basılı görünür |
| kayma | `minf(hücre * 0.25, 0.8)` | Kayık kayar, iz noktaları kalır (limana girişte çentik bir hücre sayılır: `G`'nin ikinci itişi 4 hücre = 0,8 sn) |
| `DEMO_RESULT_S` | 1.2 | Durak: ezilme, iki yay; duraklama (≥ 1 sn) |
| `DEMO_FINAL_S` | 1.5 | Liman: ördek zıplar, onay işareti; duraklama |
| `DEMO_RESET_S` | 0.7 | Kayık solarak başlangıca döner, izler silinir, işaret kalkar, oklar tam renk |

Temel gösterim (`G`, çözüm yukarı sonra sağ): `1.5 + (0.8 + 0.1 + 0.5 + 1.2) + (0.8 + 0.1 + 0.8 + 1.5) + 0.7 = 8.0` sn. Ardından çalıştırıcı "Hazır mısın? Başlıyoruz!" der (en çok 3 sn bekler) ve girdi açılır: toplam en çok 11 sn (sınır 15).

- **Deneme itişi (`trial`, KAPI-1 satır 4 ya da 5):** baştaki beklemenin ardından Bilge önce `trial` yönüne iter (`0.8 + 0.1 + kayma + 1.0`), sonra işaret geri al düğmesine gider ve basar (`0.8 + 0.1 + 0.45`); kayık geri döner. `G` için `+4.0` sn → 12.0 sn, girişle en çok 15.0.
- **Tek itişlik ön adım (`pre_start`, KAPI-1 satır 11):** kayık önce `pre_start` hücresinde görünür; Bilge tek itişle limana sokar (`0.8 + 0.1 + kayma + 1.2`), kayık `DEMO_RESET_S`'de asıl başlangıca geçer, sonra temel gösterim oynar. `G` için `0.8 + 0.1 + 0.8 + 1.2 + 0.7 = +3.6` sn → 11.6 sn, girişle en çok 14.6.
- **Hareketi azalt:** işaret süzülmeden belirir; kayma yerine iz noktaları 0,1 sn arayla belirir, kayık son hücrede görünür; yaylar ve onay işareti aynıdır. Süreler değişmez.
- `skip_demo()`: süren bekleme hemen biter, tahta başlangıç durumuna döner, `play_demo` döner.

- [ ] **Step 1: Testleri yaz**

```gdscript
const DEMO: Dictionary = {"voice": "vo.bulmaca.slide_boat.yonerge", "params": G}

func test_watch_seconds_base_and_limit() -> void:
	var g: PuzzleGame = _boat()
	assert_almost_eq(g.watch_seconds(DEMO), 8.0, 0.001)
	assert_true(g.watch_seconds(DEMO) + 3.0 <= 15.0)

func test_demo_runs_without_sound_and_restores_board() -> void:
	var g: PuzzleGame = _boat()
	fake.hold_lines = true                      # hiçbir satır bitmez
	await g.play_demo(DEMO, 0.0)
	assert_eq(g.boat_cell(), Vector2i(0, 3), "çocuk temiz tahtayla başlar")
	assert_eq([g.push_count(), g.call("trail_count"), g.help_used], [0, 0, false])
	assert_eq(results.size(), 0, "gösterim turu bitirmez")
	assert_false(fake.sfx.has("sfx.correct"))

func test_demo_blocks_input_and_skip_ends_it() -> void:
	var g: PuzzleGame = _boat()
	g.play_demo(DEMO, 1.0)
	await wait_process_frames(2)
	g.push(Vector2i.RIGHT)
	assert_eq(g.push_count(), 0)
	g.skip_demo()
	await wait_process_frames(2)
	assert_eq(g.boat_cell(), Vector2i(0, 3))
	assert_true(g._can_input())
```

**KAPI-1'e bağlı testler** (ilgili bulgu varsa eklenir):

```gdscript
func test_watch_seconds_with_trial() -> void:          # satır 4 / 5
	var d: Dictionary = DEMO.duplicate(true)
	d["trial"] = "right"
	assert_almost_eq(_boat().watch_seconds(d), 12.0, 0.001)

func test_watch_seconds_with_pre_start() -> void:      # satır 11
	var d: Dictionary = DEMO.duplicate(true)
	d["pre_start"] = [0, 1]
	assert_almost_eq(_boat().watch_seconds(d), 11.6, 0.001)
```

- [ ] **Step 2: Çalıştır** → FAIL.
- [ ] **Step 3: Uygula.** Temel gösterim her durumda; `trial` ve `pre_start` dalları yalnız ilgili KAPI-1 bulgusu varsa yazılır (yoksa `play_demo` bu alanları yok sayar ve iki koşullu test eklenmez).
- [ ] **Step 4: Çalıştır** → PASS.
- [ ] **Step 5: `tools/ui_screenshots.gd`'ye çekim ekle:** oyun `G` tahtasıyla tek başına bir `Control` içinde, biri başlangıçta, biri `show_help(2)` sonrasında (`20_slide_boat`, `20b_slide_boat_hint`).
- [ ] **Step 6: Tam paket, commit, PR** — `feat(bulmaca): Kayık Yolu gösterimi`. PR 5 açıklamasına: iki ekran görüntüsü, eksik görsel listesi (yer tutucu olduğu notuyla), KAPI-1'den hangi satırın uygulandığı.

---

## Görev 12: Mandal ipi ve ziyaret kapanışı (PR 6)

**Dal:** `feat/bulmaca-koyu-calistirici`

**Files:**
- Create: `scenes/components/peg_line.gd`, `scenes/ui/puzzle_outro.gd`
- Test: `tests/integration/test_puzzle_runner.gd` (bu görevde açılır)

**Interfaces (Produces):**

```gdscript
# scenes/components/peg_line.gd   (extends Control; RoundDots ile aynı çağrılar)
const SIZE: Vector2 = Vector2(420, 100)
const PEG_X: Array[float] = [70.0, 210.0, 350.0]     # halat y = 70
func set_progress(done: int, current: int, total: int) -> void
func set_rest_marker(on: bool) -> void
func has_rest_marker() -> bool
func rest_marker_index() -> int        # işaret yoksa -1, varsa total - 1
func done_count() -> int
func total_count() -> int

# scenes/ui/puzzle_outro.gd   (extends Control; tam ekran, kodla kurulur)
signal finished
const BOAT_SLIDE_S: float = 0.8        # kayıklar 0.0, 0.8, 1.6. saniyede yola çıkar
const WAVE_AT_S: float = 2.4
const OUTRO_S: float = 3.5
const REST_S: float = 2.0
var audio: Node = AudioDirector
func play(time_scale: float, reduce_motion: bool) -> void   # await edilir; sonunda finished yayılır
func is_playing() -> bool
func replay_count() -> int
func tap() -> void                     # ekrana dokunma (girdi olayı da bunu çağırır)
```

**Kurallar:**
- **Mandal ipi:** halat (`ClayStyle.COCOA`, 6 px) üç mandalı (20×56, `ClayStyle.CARAMEL`) bağlar. Biten bulmaca: mandala bağlı küçük kayık biçimi (tekne + üçgen yelken, `ClayStyle.EMBER`). Şimdiki: mandalın çevresinde 6 px `ClayStyle.TEAL` halka. Gelecek: boş mandal. Dinlenme işareti: son mandalın üstünde `RoundDots`'taki hilalle aynı renklerde (`ClayStyle.HONEY` dolgu, `ClayStyle.COCOA` kenar) 36 px hilal. Sayı ve yazı yok; anlam biçimle taşınır. Girdi yakalamaz.
- **Kapanış:** 1920×1080 ortalanmış sahne. İskele `Rect2(660, 620, 600, 60)`; üç kayık (160×120) `x = -200`'den `x = 700, 880, 1060`, `y = 500`'e `BOAT_SLIDE_S`'de kayar, her varışta `sfx.toy_wood` ve iskeleye bir halat çizgisi; üç hayvan (128×128; `item.hayvan.ordek`, `item.hayvan.kedi`, `item.hayvan.tavsan`) `(716, 372)`, `(896, 372)`, `(1076, 372)`'de durur ve `WAVE_AT_S`'de `sfx.toy_bell` ile ±8° iki kez sallanır (1,1 sn). Kayık ve iskele dokuları yoksa Görev 9'daki kod biçimleri.
- Oynarken dokunma yok sayılır. `OUTRO_S` dolunca `REST_S` dinlenme başlar; dinlenmede **ilk** dokunma sahneyi baştan bir kez daha oynatır (ardından yine `REST_S`, artık dokunma yok sayılır); dinlenme bitince `finished`.
- Hareketi azalt: bitmiş hâl hemen görünür (üç kayık bağlı, hayvanlar yerinde), `sfx.toy_bell` bir kez, `REST_S` beklenir, dokunma yok sayılır.

- [ ] **Step 1: Testleri yaz**

```gdscript
func test_peg_line_mirrors_round_dots_calls() -> void:
	var peg: Control = load("res://scenes/components/peg_line.gd").new()
	add_child_autofree(peg)
	peg.call("set_progress", 1, 1, 3)
	assert_eq([peg.call("done_count"), peg.call("total_count"), peg.call("has_rest_marker"), peg.call("rest_marker_index")], [1, 3, false, -1])
	peg.call("set_rest_marker", true)
	assert_eq(peg.call("rest_marker_index"), 2)
	assert_eq(peg.mouse_filter, Control.MOUSE_FILTER_IGNORE)

func _outro() -> Control:
	var o: Control = load("res://scenes/ui/puzzle_outro.gd").new()
	o.set("audio", _fake)
	add_child_autofree(o)
	return o

func test_outro_ignores_touch_while_playing_and_replays_once_in_rest() -> void:
	var o: Control = _outro()
	var done: Array[int] = [0]
	o.connect("finished", func() -> void: done[0] += 1)
	o.call("play", 0.05, false)
	o.call("tap")
	assert_eq(o.call("replay_count"), 0, "oynarken dokunma yok sayılır")
	await wait_until(func() -> bool: return not o.call("is_playing"), 2.0)
	o.call("tap")
	assert_eq(o.call("replay_count"), 1)
	await wait_until(func() -> bool: return not o.call("is_playing"), 2.0)
	o.call("tap")
	assert_eq(o.call("replay_count"), 1, "yalnız bir kez")
	await wait_until(func() -> bool: return done[0] == 1, 2.0)
	assert_eq(done[0], 1)

func test_outro_reduce_motion_is_static() -> void:
	var o: Control = _outro()
	o.call("play", 0.05, true)
	assert_false(o.call("is_playing"))
	o.call("tap")
	assert_eq(o.call("replay_count"), 0)
	assert_eq(_fake.sfx.count("sfx.toy_bell"), 1)
```

- [ ] **Step 2: Çalıştır** (`-gselect=test_puzzle_runner`) → FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → PASS.
- [ ] **Step 5: Commit** — `feat(bulmaca): mandal ipi ve ziyaret kapanışı`

---

## Görev 13: `PuzzleRunner`: ziyaret akışı, gösterim, yeniden izleme, ipucu düğmesi (PR 6)

**Files:**
- Create: `scenes/ui/puzzle_runner.gd`, `scenes/ui/puzzle_runner.tscn`
- Modify: `autoload/app_state.gd` (`var puzzle_intro_said: Dictionary = {}`: oyun → bu açılışta yönerge kendiliğinden okundu; kalıcı değil)
- Test: `tests/integration/test_puzzle_runner.gd`

`puzzle_runner.tscn` kalıtımlı sahnedir:

```
[gd_scene load_steps=3 format=3]
[ext_resource type="PackedScene" path="res://scenes/ui/lesson_runner.tscn" id="1"]
[ext_resource type="Script" path="res://scenes/ui/puzzle_runner.gd" id="2"]
[node name="PuzzleRunner" instance=ExtResource("1")]
script = ExtResource("2")
```

**Interfaces:**
- Consumes: Görev 2 kancaları; `Progress.next_puzzle`, `note_puzzle`, `mark_puzzle_demo`, `puzzle_demo_seen`, `general_line`; `ContentDB.puzzle_demo`; `PuzzleGame`; `PegLine`; `PuzzleOutro`; `PuzzleHelp`; `PuzzleConfig`.
- Produces:

```gdscript
extends "res://scenes/ui/lesson_runner.gd"
signal puzzles_finished(summary: Dictionary)     # {"game": String, "time_up": bool, "soft": bool, "played": int}
enum Phase { OFF, INTRO, DEMO_WATCH, DEMO_TURN, PLAYING, FEEDBACK, SOLUTION, ROUND_END, OUTRO, EXITING }
const HINT_SIZE: float = 128.0                   # sol alta çapalı: offset_left 77, offset_right 205, offset_top -495, offset_bottom -367
const READY_WAIT_MAX_S: float = 3.0
const NUDGE_SWELL_S: float = 0.6
const READY_VOICE: String = "vo.genel.hazir_misin"
const OUTRO_VOICE: String = "vo.bilge.istek.oldu"
var demo_time_scale: float = 1.0                 # enter: app.anim_scale; testte 0
var outro_time_scale: float = 1.0
func start_puzzles(profile_id: String, game_id: String, rng_seed: int = -1) -> void
func phase() -> int
func help_level() -> int
func played_count() -> int
func hint_button() -> Button
func peg_line() -> Control
func rewatch() -> void                           # tekrar dinle düğmesi de bunu çağırır
func is_watching() -> bool
```

**Durum makinesi** (Ev, ipucu ve süre davranışı; ek süre Görev 14'te):

| Durum | Ne zaman | Ev düğmesi | İpucu düğmesi | Tekrar dinle |
|---|---|---|---|---|
| `INTRO` | `start_puzzles` → ilk tur kurulana kadar | çıkar | gizli | satırı okur |
| `DEMO_WATCH` | Bilge'nin gösterimi | çıkar; gösterim "görüldü" yazılmaz | gizli | kapalı |
| `DEMO_TURN` | çocuğun gösterim tahtası | çıkar; yazılmaz | gizli | yeniden izletir |
| `PLAYING` | bulmaca, girdi açık | çıkar; yarım bulmaca "görüldü" olmaz | seviye +1 | yeniden izletir |
| `FEEDBACK` | ipucu ya da geri bildirim satırı okunuyor | çıkar | yok sayılır | kapalı |
| `SOLUTION` | çözüm gösteriliyor | çıkar | yok sayılır | kapalı |
| `ROUND_END` | tur kaydedildi, sıradaki bekleniyor | çıkar (kayıt yazılmış) | yok sayılır | kapalı |
| `OUTRO` | kapanış sahnesi | çıkar, **bir kez** | gizli | kapalı |
| `EXITING` | çıkış başladı | yok sayılır | yok sayılır | kapalı |

Değişmezler: `note_puzzle` yalnız `ROUND_END`'e geçerken ve tur süreyle zorlanmadıysa çağrılır; süre işareti kalktıktan sonra yeni bulmaca kurulmaz; `EXITING`'den sonra hiçbir şey durumu ya da kaydı değiştirmez; yıldız, ustalık, çıkartma, süs, `nodes` yazılmaz.

**Kurallar:**
- **`start_puzzles`:** `_game_id` saklanır; `_seed(rng_seed)`; `_review = true` (Bilge'nin deneme turu seçilmez, sınıf profilden okunur; kayıt kancaları zaten ezilmiştir). Turlar: gösterim görülmediyse (`not progress.puzzle_demo_seen(pid, game, PuzzleConfig.DEMO_BASE)`) başa `{"template": game, "demo": true, "voice": demo.voice, "params": demo.params}`; ardından `PuzzleConfig.SET_SIZE` adet `{"template": game, "voice": "", "params": {}}`. Sonra `_begin(profile_id, "", {"rounds": turlar, "intro_voice": ""}, "")`.
- **`_should_warn(_n)`:** `PuzzleConfig.should_warn(int(session_timer.remaining_seconds()))`.
- **`_warn_voice()`:** bugün "birazdan" satırı söylendiyse (`session_timer.near_end_said_day == session_timer.effective_day()`) `""`; değilse `session_timer.mark_near_end_said()` çağrılır ve `"vo.mola.birazdan"` döner (koy ekranıyla ortak sayaç; günde bir kez).
- **`_last_round_voice()`:** `"vo.mola.son_soru"`.
- **`_apply_region(_s)`:** zemin `region.bulmaca_koyu.bg`; yoksa `ClayStyle.vertical_gradient(ClayStyle.DAY_TOP, ClayStyle.DAY_BOTTOM)`.
- **`_prepare_round(pos)`:** `_time_up` ise `_complete(true, true)` ve `false`. Gösterim turu ise `true`. Değilse `progress.next_puzzle(...)`; boşsa `_complete(false, true)` ve `false`; doluysa turun `params` ve `voice` alanları doldurulur, `_current_key` saklanır, `_help = 0`, `_forced_by_limit = false`, `true`.
- **`_update_dots()`:** mandal ipi yalnız bulmacaları sayar: `d` = kuyruğun başında gösterim varsa 1; `done = clampi(_pos - d, 0, 3)`, `current = _pos - d` (aralık dışıysa -1), `total = 3`. `_pos < d` iken çizgi gizlidir (gösterim çizgide görünmez; çizgi gösterimden sonra belirir).
- **`_ready()`:** `super` çağrılır; `$TopBar/RoundDots` gizlenir, aynı yere `PegLine` eklenir ve `_dots` ona atanır; ipucu düğmesi (`ui.hint`, 128×128, sol alt çapa, Bilge'nin tam üstünde) eklenir ve `pressed` → `_on_hint_pressed`; `_replay.pressed` → `rewatch`.
- **`_introduce_round`** (oyun `runner_hold = true` ile başlar; `nudge_requested` → `_on_nudge`):
  - Gösterim turu: `DEMO_WATCH`; `app.puzzle_intro_said[game] = true`; yönerge `narrator.say(voice)` ile **beklenmeden** başlatılır; `await _watch(gen)`; süre dolduysa `_remove_game()`, `_complete(true, true)`. Değilse `DEMO_TURN`, `game.demo_turn = true`, Bilge `point_right`, `READY_VOICE` okunur ve bitmesi en çok `READY_WAIT_MAX_S` beklenir, `runner_hold = false`.
  - Bulmaca turu: `PLAYING`; bu açılışta bu oyunun yönergesi okunmadıysa işaretlenir ve `narrator.say(voice)` (beklenmez); `runner_hold = false`.
- **`_watch(gen)`:** aynı oyun sahnesinden **geçici** bir örnek `_area`'ya eklenir, gösterim tahtasıyla kurulur (`narrator`, `audio` atanır, `runner_hold = true`), asıl oyun `visible = false` olur; `await watcher.play_demo(demo, demo_time_scale)`; geçici örnek silinir, asıl oyun görünür olur. Çocuğun tahtasına dokunulmaz. İzleme sırasında ekrana dokunma `watcher.skip_demo()` çağırır.
- **`rewatch()`:** yalnız `DEMO_TURN` ve `PLAYING`'de, `_feedback_busy` değilken ve izleme sürmüyorken çalışır: oyun `runner_hold = true`, yönerge okunur (tekrar dinle düğmesinin kendi `replay_last` çağrısı), `await _watch(gen)`; `_stale(gen)` ya da `_game != game` ise dönülür (tutma bırakılmaz); değilse `runner_hold = false`. Yardım sayılmaz.
- **`_on_hint_pressed()`:** `PLAYING` değilse, `_feedback_busy` ise, oyun `_can_input()` değilse ya da aynı karede ikinci kez geldiyse yok sayılır. `_help = PuzzleHelp.after_button(_help)`; `FEEDBACK`, `_feedback_busy = true`, `runner_hold = true`, Bilge `point_right`; `_help < 3` iken `await _say(progress.general_line(pid, "vo.genel.ipucu"))`, `game.show_help(_help)`, `_release(game)`, `PLAYING`. `_help == 3` iken `SOLUTION`, `await _say(progress.general_line(pid, "vo.genel.cozum"))`, `game.show_help(3)`, `_feedback_busy = false` (tutma bırakılmaz; oyun kendini bitirir). Her `await`'ten sonra `_stale(gen) or _game != game` ise dönülür (Görev 14'teki zorla çözüm `_gen`'i artırır; bekleyen her adım böylece bayatlar).
- **`_on_answered(correct)`:** `var before: int = _round_wrong`; `super(correct)`; `_round_wrong != before` ise `_help = PuzzleHelp.after_wrong(_help, _round_wrong)`. (Kayık yanlış cevap üretmez; kural 3. ve 4. planın oyunları için burada durur.)
- **`_on_solution_shown(entry)`:** sona ekleme yok; `SOLUTION`, `_help = 3`.
- **`_reset_step()`:** `_phase == Phase.SOLUTION` ise hiçbir şey (çözüm oynarken kayığın kendi itişleri `step_done` yayar); değilse `_help = 0`.
- **`_first_wrong(game, round_voice, gen)`** taban gövdesi yerine geçer (spec §4.4: koyda ilk yanlışta yönerge yeniden okunmaz): `_bilge_pose("thinking")`, `sfx.wrong`, `await _say("vo.genel.tekrar_dene_%d")`, bayat değilse `_set_replay(round_voice)` ve `_release(game)`.
- **Tekrar dinle düğmesi** `DEMO_WATCH`, `FEEDBACK`, `SOLUTION`, `ROUND_END`, `OUTRO`, `EXITING` durumlarında ve izleme sürerken `disabled = true`'dur (görünümü soluklaşmaz). Düğme `Narrator.replay_last()`'ı kendisi çağırır; açık bırakılırsa okunan ipucu satırını `line_finished` olmadan keser ve `_say` 10 sn bekler. Durum değiştiren tek işlev `_set_phase(p)`'dir ve düğmeyi o ayarlar; `_feedback_busy`'yi taban sınıf değiştirdiği için `_process` de aynı koşulu yeniler.
- **`_on_nudge()`:** ipucu düğmesi bir kez büyür (ölçek 1,0 → 1,15 → 1,0, `NUDGE_SWELL_S`; hareket azaltılmışsa aynı sürede aydınlanıp döner). Ses yok.
- **`_on_round_recorded(result)`:** `ROUND_END`. Gösterim turu: `_forced_by_limit` değilse `progress.mark_puzzle_demo(pid, game, "base")`. Bulmaca turu: `_forced_by_limit` değilse `progress.note_puzzle(pid, game, _current_key, (_game as PuzzleGame).puzzle_clean() and _round_wrong == 0, result.helped)` ve `_played += 1`.
- **`_finish_session(time_up, partial)`:** `time_up` ise `puzzles_finished({"time_up": true, "soft": false, …})`. `partial` ise (içerik bitti) `{"time_up": false, "soft": false}`. Tam set: `OUTRO`; kapanış sahnesi eklenir, `OUTRO_VOICE` beklenmeden okunur, `await outro.play(outro_time_scale, app.reduce_motion())`; çıkış başladıysa dön; bu arada süre dolduysa `time_up: true`; `_warned` ise `await _say("vo.mola.burada_duralim")` ve `soft: true`; değilse `soft: false`. Bu işlevde her `await`'ten sonra `_phase == Phase.EXITING` ise dönülür (ev düğmesi kapanışta ve "burada duralım" satırında da çalışır).
- **`_can_leave()`:** `_active or _phase == Phase.OUTRO`. **`_save_on_exit()`:** hiçbir şey yazmaz; `EXITING`, kapanış sahnesi ve izleyici silinir.
- **`enter(args)`:** `_bind_app()`; `demo_time_scale = outro_time_scale = float(app.anim_scale)`; `PuzzleConfig.visible(app.content.debug_build)` değilse, `app.progress.puzzles_enabled()` değilse ya da `args["game"]` `app.content.puzzle_games()`'te yoksa `app.goto("world_map")` ve dön. `home_requested` → `app.goto(_cove_scene())`; `puzzles_finished` → `time_up` ise `app.goto("session_end", {})`, `soft` ise `app.goto("session_end", {"soft": true})`, değilse `app.goto(_cove_scene())`. `_cove_scene()`: `app.scenes.has("puzzle_cove")` ise `"puzzle_cove"`, değilse `"world_map"` (PR 7 birleşene kadar). `lesson_completed` hiç bağlanmaz ve yayılmaz.
- `phase()`: `_phase == PLAYING` (ya da `DEMO_TURN`) iken `_feedback_busy` doğruysa `FEEDBACK` döner; böylece taban sınıfın yanlış cevap geri bildirimi de aynı durumda görünür.
- `subtitle_placement()` `"top"` kalır.
- **KAPI-1'e bağlı:** `START_STEP[3]` 1'e indiyse `test_grade_three_starts_at_step_two` adı ve beklenen anahtarı (`s1.p01#0`) buna göre yazılır.

- [ ] **Step 1: Testleri yaz.** Kurulum `test_lesson_runner.gd`'deki gibi, farklar: `SAVE_DIR = "user://puzzle_runner_test"`; `_db.load_all(ROOT)` ardından `_db.load_puzzles("res://content/puzzles")`; `AppState.puzzle_intro_said.clear()`; `_timer.set_process(false)`.

```gdscript
const RUNNER_SCENE: String = "res://scenes/ui/puzzle_runner.tscn"
const INSTR: String = "vo.bulmaca.slide_boat.yonerge"
var _summary: Dictionary = {}

func _start(grade: int = 1, demo_seen: bool = true) -> void:
	_pid = _progress.create_profile("av.kedi", "Test", grade)
	if demo_seen:
		_progress.mark_puzzle_demo(_pid, "slide_boat", "base")
	_runner = (load(RUNNER_SCENE) as PackedScene).instantiate() as Control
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
	_runner.start_puzzles(_pid, "slide_boat", 7)
	await wait_until(func() -> bool: return _playable() or _summary.size() > 0, 8.0)

func _playable() -> bool:
	return _runner.current_game() != null and _runner.current_game()._can_input()

func _solve() -> void:
	var idx: int = _runner.current_round_index()
	_runner.current_game().call("_debug_solve")
	await wait_until(func() -> bool: return (_runner.current_round_index() != idx and _playable()) or _summary.size() > 0, 10.0)

func test_first_visit_shows_demo_then_three_puzzles() -> void:
	await _start(1, false)
	assert_eq(_runner.phase(), _runner.Phase.DEMO_TURN)
	assert_eq(_fake.said.count(INSTR), 1, "yönerge gösterimle birlikte okundu")
	assert_true(_fake.said.has("vo.genel.hazir_misin"))
	assert_eq(_runner.round_count(), 4)
	assert_eq(_runner.current_game().call("boat_cell"), Vector2i(0, 3), "çocuk gösterim tahtasını temiz bulur")
	await _solve()
	assert_true(_progress.puzzle_demo_seen(_pid, "slide_boat", "base"))
	assert_eq(_progress.puzzle_record(_pid, "slide_boat")["seen"], [], "gösterim turu sayılmaz")
	for i: int in 3:
		await _solve()
	assert_eq(_summary, {"game": "slide_boat", "time_up": false, "soft": false, "played": 3})
	assert_eq(_fake.said.count(INSTR), 1, "aynı açılışta yeniden okunmaz")

func test_demo_round_not_on_peg_line() -> void:
	await _start(1, false)
	assert_false(_runner.peg_line().visible)
	assert_false(_runner.hint_button().visible)
	await _solve()
	assert_true(_runner.peg_line().visible)
	assert_eq([_runner.peg_line().call("done_count"), _runner.peg_line().call("total_count")], [0, 3])
	await _solve()
	assert_eq(_runner.peg_line().call("done_count"), 1)

func test_demo_starts_within_estimate_when_tts_event_missing() -> void:
	_fake.hold_lines = true                     # hiçbir satır bitiş bildirmez
	await _start(1, false)
	assert_true(_playable(), "gösterim sese bağlı değil; en çok 3 sn bekleyip açılır")
	assert_eq(_runner.phase(), _runner.Phase.DEMO_TURN)

func test_second_visit_skips_demo_and_reads_instruction_once_per_launch() -> void:
	await _start(1, true)
	assert_eq(_runner.round_count(), 3)
	assert_eq(_runner.phase(), _runner.Phase.PLAYING)
	assert_eq(_fake.said.count(INSTR), 1)
	assert_eq(_fake.replay_line, INSTR)
	_runner.queue_free()
	await wait_process_frames(2)
	_fake.said.clear()
	await _start(1, true)
	assert_eq(_fake.said.count(INSTR), 0, "bu açılışta bir kez okundu; tekrar dinle düğmesinde durur")

func test_three_clean_puzzles_record_and_raise_step() -> void:
	await _start(1)
	for i: int in 3:
		await _solve()
	var r: Dictionary = _progress.puzzle_record(_pid, "slide_boat")
	assert_eq(r["seen"], ["s1.p01#0", "s1.p02#0", "s1.p03#0"])
	assert_eq(int(r["step"]), 2)
	assert_eq(int(r["last_day"]), _progress.clock.today())

func test_grade_three_starts_at_step_two() -> void:
	await _start(3)
	await _solve()
	assert_eq(_progress.puzzle_record(_pid, "slide_boat")["seen"], ["s2.p01#0"])

func test_puzzle_set_leaves_lesson_progress_untouched() -> void:
	await _start(1)
	var before: Dictionary = (_save.data["profiles"][0] as Dictionary).duplicate(true)
	for i: int in 3:
		await _solve()
	var after: Dictionary = (_save.data["profiles"][0] as Dictionary).duplicate(true)
	for k: String in ["nodes", "outcomes", "stickers", "sticker_days", "decor", "decor_count", "bilge_turns"]:
		assert_eq(after[k], before[k], k)
	assert_eq(_progress.subjects_on_day(_pid, _progress.clock.today()), PackedStringArray())

func test_hint_button_raises_level_and_speaks() -> void:
	await _start(1)
	_runner.hint_button().pressed.emit()
	await wait_until(func() -> bool: return not _runner.is_feedback_busy(), 4.0)
	assert_eq(_runner.help_level(), 1)
	assert_true(_fake.said.has("vo.genel.ipucu") or _fake.said.has("vo.genel.ipucu.kisa"))
	assert_ne(_runner.current_game().call("hint_arrow"), "")
	assert_true(_playable())

func test_hint_double_press_counts_once() -> void:
	await _start(1)
	_runner.hint_button().pressed.emit()
	_runner.hint_button().pressed.emit()
	await wait_until(func() -> bool: return not _runner.is_feedback_busy(), 4.0)
	assert_eq(_runner.help_level(), 1)

func test_hint_solution_holds_input() -> void:
	await _start(1)
	_fake.hold_lines = true
	_runner.hint_button().pressed.emit()
	await wait_process_frames(2)
	assert_eq(_runner.phase(), _runner.Phase.FEEDBACK)
	_runner.current_game().call("push", Vector2i.UP)
	assert_eq(_runner.current_game().call("push_count"), 0, "satır okunurken itiş yok")
	_fake.hold_lines = false
	_fake.interrupt()
	await wait_until(func() -> bool: return not _runner.is_feedback_busy(), 4.0)
	for i: int in 2:
		_runner.hint_button().pressed.emit()
		await wait_until(func() -> bool: return not _runner.is_feedback_busy(), 4.0)
	assert_eq(_runner.help_level(), 3)
	assert_true(_fake.said.has("vo.genel.cozum") or _fake.said.has("vo.genel.cozum.kisa"))
	assert_false(_runner.current_game()._can_input(), "çözüm oynarken girdi kapalı")

func test_help_resets_after_progress_push() -> void:
	await _start(1)
	_runner.hint_button().pressed.emit()
	await wait_until(func() -> bool: return not _runner.is_feedback_busy(), 4.0)
	var g: MiniGame = _runner.current_game()
	g.call("push", SlideBoat.solve(_db.puzzles("slide_boat")[0]["params"], g.call("boat_cell"))[0])
	await wait_until(func() -> bool: return g._can_input() or g.is_done(), 4.0)
	assert_eq(_runner.help_level(), 0)

func test_helped_puzzle_recorded_unclean() -> void:
	await _start(1)
	_runner.hint_button().pressed.emit()
	await wait_until(func() -> bool: return not _runner.is_feedback_busy(), 4.0)
	await _solve()
	assert_eq(_progress.puzzle_record(_pid, "slide_boat")["recent"], [0])

func test_wrong_answers_raise_help_level() -> void:
	await _start(1)
	var g: MiniGame = _runner.current_game()
	for i: int in 2:
		g.answered.emit(false)
		await wait_process_frames(1)
		await wait_until(func() -> bool: return not _runner.is_feedback_busy(), 6.0)
	assert_eq(_runner.help_level(), 1)

func test_replay_disabled_during_hint_line() -> void:
	await _start(1)
	_fake.hold_lines = true
	_runner.hint_button().pressed.emit()
	await wait_process_frames(2)
	_runner.rewatch()
	assert_false(_runner.is_watching(), "geri bildirim satırı okunurken yeniden izleme açılmaz")
	assert_true((_runner.get_node("TopBar/ReplayButton") as Button).disabled)

func test_first_wrong_does_not_reread_instruction() -> void:
	await _start(1)
	var before: int = _fake.said.count(INSTR)
	_runner.current_game().answered.emit(false)
	await wait_process_frames(1)
	await wait_until(func() -> bool: return not _runner.is_feedback_busy(), 6.0)
	assert_eq(_fake.said.count(INSTR), before, "koyda ilk yanlışta yönerge yinelenmez")
	assert_eq(_fake.replay_line, INSTR)

func test_rewatch_keeps_child_board() -> void:
	await _start(1)
	var g: MiniGame = _runner.current_game()
	g.call("_debug_push", "up")
	await wait_until(func() -> bool: return g._can_input(), 3.0)
	var cell: Vector2i = g.call("boat_cell")
	var pushes: int = g.call("push_count")
	await _runner.rewatch()
	assert_eq([g.call("boat_cell"), g.call("push_count")], [cell, pushes])
	assert_eq(_runner.help_level(), 0, "yeniden izleme yardım sayılmaz")
	assert_true(g.visible and g._can_input())

func test_nudge_swells_hint_button_once() -> void:
	await _start(1)
	_runner.current_game().nudge_requested.emit()
	assert_eq(_runner.call("nudge_swells"), 1)
	assert_eq(_fake.sfx.count("sfx.tap"), 0, "dürtme sessizdir")

func test_hint_button_above_bilge_all_ratios() -> void:
	await _start(1)
	for view: Vector2 in [Vector2(1920, 1080), Vector2(2400, 1080), Vector2(1920, 1440)]:
		_runner.size = view
		await wait_process_frames(2)
		var hint: Rect2 = _runner.hint_button().get_global_rect()
		var bilge: Rect2 = (_runner.get_node("Bilge") as Control).get_global_rect()
		assert_true(hint.end.y <= bilge.position.y, "düğme Bilge'nin üstünde: %s" % view)
		assert_true(hint.position.x >= bilge.position.x and hint.end.x <= bilge.end.x, "yatayda Bilge'nin içinde")
		assert_eq(hint.size, Vector2(128, 128))
		var board: Rect2 = Rect2((_runner.get_node("Host/GameArea") as Control).get_global_rect().position + Vector2(440, 222), Vector2(780, 780))
		assert_false(hint.intersects(board), "tahtanın üstüne binmez")
```

(`nudge_swells() -> int` büyüme sayısını döndüren test yardımcısıdır. Kısaltılmış satır kimlikleri `Progress.general_line`'dan gelir; bu yüzden iki biçim de kabul edilir.)

- [ ] **Step 2: Çalıştır** → FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → `test_puzzle_runner` PASS; `test_lesson_runner`, `test_runner_hooks` PASS.
- [ ] **Step 5: Commit** — `feat(bulmaca): PuzzleRunner ziyaret akışı, gösterim ve ipucu düğmesi`

---

## Görev 14: Süre sınırı, 60 sn ek süre, uyarılı set, ev düğmesi, oturum sonu (PR 6)

**Files:**
- Modify: `scenes/ui/puzzle_runner.gd`, `scripts/core/day_summary.gd`, `scenes/ui/session_end.gd` (`_narrate`), `autoload/app_state.gd` (`SCENES["puzzle"] = "res://scenes/ui/puzzle_runner.tscn"`; `PLAY_SCENES`'e `"puzzle"`)
- Test: `tests/integration/test_puzzle_limit.gd`, `tests/unit/test_day_summary.gd` (iki test eklenir)

**Interfaces (Produces):**
- `PuzzleRunner`: `func grace_left() -> float`; `func _tick_grace(delta: float) -> void` (`_process` bunu çağırır; test doğrudan çağırır).
- `DaySummary.lines(subjects_today, saved_partial, soft = false, already_said = false, puzzles_only = false) -> PackedStringArray`.

**Kurallar:**
- **`_on_limit_reached()`:** `super` (`_time_up = true`). Duruma göre: `DEMO_WATCH` → izleyici `skip_demo()` (Görev 13'teki dal seti kapatır). `DEMO_TURN`, `PLAYING`, `FEEDBACK` → `_grace_left = PuzzleConfig.LIMIT_GRACE_S`; `_feedback_busy` değilse ve `_last_round_said` yanlışsa `_last_round_said = true` ve `narrator.say("vo.mola.son_soru")` (beklenmez, girdi kapanmaz); mandal ipine dinlenme işareti konur. Diğer durumlarda yalnız işaret kalkar; sürmekte olan iş (çözüm, tur sonu, kapanış) biter ve `puzzles_finished` `time_up: true` ile yayılır.
- **Ek süre:** `_tick_grace(delta)`: `_grace_left > 0` ve durum `DEMO_TURN`, `PLAYING` ya da `FEEDBACK` iken `_grace_left -= minf(delta, 1.0)`. Sıfıra inince **zorla çözüm:** `_forced_by_limit = true`; yeniden izleme sürüyorsa izleyici `skip_demo()` ile kapatılıp silinir ve asıl oyun görünür yapılır; `_gen += 1` (bekleyen ipucu, ilk yanlış ve izleme adımlarının hepsi bayatlar; sonraki `await`'ler yeni `_gen`'i kullanır), `narrator.interrupt()`, `_feedback_busy = false`, `SOLUTION`, oyun `runner_hold = true`, `await _say(progress.general_line(pid, "vo.genel.cozum"))`, `game.show_help(3)`. Zorlanan tur `note_puzzle`'a ve gösterim işaretine **yazılmaz** (basamağı düşürmez, "görüldü" olmaz).
- Çocuk ek süre içinde kendisi bitirirse tur normal kaydedilir; ardından `_after_round` `_time_up` gördüğü için set kapanır.
- **Uyarılı set son settir:** `_warned` iken mandal ipinde dinlenme işareti baştan görünür, son bulmacadan önce "Son soru, sonra dinleniyoruz." okunur (taban sınıfın `_advance`'ı), kapanıştan sonra "Bugünlük burada duralım." ve `soft: true`.
- **Ev düğmesi:** her durumda `home_requested` bir kez yayılır (`EXITING` hariç); hiçbir şey yazılmaz; yarım ziyaretin mandalları sahneyle birlikte silinir.
- **`_exit_tree`:** taban sınıfınki `limit_reached` bağlantısını koparır; ezilmez.
- **`DaySummary.lines(..., puzzles_only)`:** `puzzles_only` doğruyken (o gün ders yok, bulmaca var) `ogrendin` yerine `vo.oturum.genel` söylenir ve **`vo.oturum.anlat` eklenmez**. Diğer dallar aynı.
- **`session_end._narrate`:** `puzzles_only = _subjects_today().is_empty() and not app.progress.puzzles_on_day(app.profile_id, _today()).is_empty()`.

- [ ] **Step 1: Testleri yaz** (`tests/integration/test_puzzle_limit.gd`; kurulum `test_puzzle_runner.gd` ile aynı, ek olarak `test_break_flow.gd`'deki `_set_remaining(remaining)` yardımcısı ve uygulama testleri için `test_map_flow.gd`'deki `_app` kurulumu)

```gdscript
func test_limit_starts_grace_and_says_last_question_once() -> void:
	await _start(1)
	_timer.limit_reached.emit()
	assert_almost_eq(_runner.grace_left(), 60.0, 0.001)
	assert_eq(_fake.said.count("vo.mola.son_soru"), 1)
	assert_true(_playable(), "ek sürede çocuk oynamayı sürdürür")
	assert_true(_runner.peg_line().call("has_rest_marker"))

func test_grace_ignores_huge_frame() -> void:
	await _start(1)
	_timer.limit_reached.emit()
	_runner._tick_grace(30.0)
	_runner._tick_grace(30.0)
	assert_almost_eq(_runner.grace_left(), 58.0, 0.001, "tek kare en çok 1 sn sayılır")

func test_forced_solution_not_recorded() -> void:
	await _start(1)
	_timer.limit_reached.emit()
	for i: int in 60:
		_runner._tick_grace(1.0)
	await wait_until(func() -> bool: return _summary.size() > 0, 12.0)
	assert_eq(_summary, {"game": "slide_boat", "time_up": true, "soft": false, "played": 0})
	assert_true(_fake.said.has("vo.genel.cozum") or _fake.said.has("vo.genel.cozum.kisa"))
	var r: Dictionary = _progress.puzzle_record(_pid, "slide_boat")
	assert_eq([r["seen"], r["recent"], int(r["step"]), int(r["last_day"])], [[], [], 1, 0], "zorlanan çözüm kayda geçmez")

func test_finishing_inside_grace_records_and_ends() -> void:
	await _start(1)
	_timer.limit_reached.emit()
	await _solve()
	assert_eq(_summary, {"game": "slide_boat", "time_up": true, "soft": false, "played": 1})
	assert_eq(_progress.puzzle_record(_pid, "slide_boat")["seen"], ["s1.p01#0"])

func test_grace_solution_preempts_hint_line() -> void:
	await _start(1)
	_fake.hold_lines = true
	_runner.hint_button().pressed.emit()
	await wait_process_frames(2)
	_fake.hold_lines = false                 # ipucu satırı asılı kalır; sonraki satırlar biter
	_timer.limit_reached.emit()
	assert_eq(_fake.said.count("vo.mola.son_soru"), 0, "ipucu satırı okunurken araya girilmez")
	for i: int in 60:
		_runner._tick_grace(1.0)
	await wait_until(func() -> bool: return _summary.size() > 0, 12.0)
	assert_eq(_runner.current_game(), null)
	assert_eq(int(_summary["played"]), 0)
	assert_eq(_runner.help_level(), 1, "bekleyen ipucu adımı seviyeyi yeniden değiştirmedi")

func test_limit_during_last_round_line_does_not_load_puzzle() -> void:
	_set_remaining(200)                      # 240'ın altında: uyarılı set
	await _start(1)
	await _solve()
	_fake.hold_lines = true                  # "son soru" satırı bitmeden
	_runner.current_game().call("_debug_solve")
	await wait_until(func() -> bool: return _fake.said.has("vo.mola.son_soru"), 6.0)
	_timer.limit_reached.emit()
	_fake.hold_lines = false
	_fake.interrupt()
	await wait_until(func() -> bool: return _summary.size() > 0, 6.0)
	assert_eq(_runner.current_game(), null, "süre dolduktan sonra yeni bulmaca kurulmaz")
	assert_eq(_summary, {"game": "slide_boat", "time_up": true, "soft": false, "played": 2})

func test_warned_set_ends_soft() -> void:
	_set_remaining(200)
	await _start(1)
	assert_true(_runner.peg_line().call("has_rest_marker"))
	assert_eq(_fake.said.count("vo.mola.birazdan"), 1)
	for i: int in 3:
		await _solve()
	assert_eq(_fake.said.count("vo.mola.son_soru"), 1)
	assert_true(_fake.said.has("vo.mola.burada_duralim"))
	assert_eq(_summary, {"game": "slide_boat", "time_up": false, "soft": true, "played": 3})

func test_unwarned_and_unlimited_sets_say_no_break_lines() -> void:
	await _start(1)
	for i: int in 3:
		await _solve()
	for id: String in _fake.said:
		assert_false(id.begins_with("vo.mola."), id)

func test_home_mid_puzzle_writes_nothing() -> void:
	await _start(1)
	var homes: Array[int] = [0]
	_runner.home_requested.connect(func() -> void: homes[0] += 1)
	_runner.current_game().call("_debug_push", "up")
	_runner.get_node("TopBar/HomeButton").pressed.emit()
	_runner.get_node("TopBar/HomeButton").pressed.emit()
	assert_eq(homes[0], 1)
	var r: Dictionary = _progress.puzzle_record(_pid, "slide_boat")
	assert_eq([r["seen"], r["recent"], int(r["last_day"])], [[], [], 0], "yarım bulmaca görüldü sayılmaz")
	assert_eq(_runner.phase(), _runner.Phase.EXITING)

func test_home_right_after_solve_marks_seen() -> void:
	await _start(1)
	_runner.current_game().call("_debug_solve")
	await wait_until(func() -> bool: return _runner.phase() == _runner.Phase.ROUND_END, 6.0)
	_runner.get_node("TopBar/HomeButton").pressed.emit()
	assert_eq(_progress.puzzle_record(_pid, "slide_boat")["seen"], ["s1.p01#0"])

func test_home_during_demo_keeps_demo_unseen() -> void:
	await _start(1, false)
	_runner.get_node("TopBar/HomeButton").pressed.emit()
	assert_false(_progress.puzzle_demo_seen(_pid, "slide_boat", "base"))

func test_home_during_outro_goes_cove_once() -> void:
	await _start(1)
	_runner.outro_time_scale = 1.0
	var homes: Array[int] = [0]
	_runner.home_requested.connect(func() -> void: homes[0] += 1)
	for i: int in 2:
		await _solve()
	_runner.current_game().call("_debug_solve")
	await wait_until(func() -> bool: return _runner.phase() == _runner.Phase.OUTRO, 6.0)
	_runner.get_node("TopBar/HomeButton").pressed.emit()
	_runner.get_node("TopBar/HomeButton").pressed.emit()
	await wait_process_frames(5)
	assert_eq(homes[0], 1)
	assert_eq(_summary.size(), 0, "çıkıştan sonra bitiş sinyali yayılmaz")
	assert_eq(int(_progress.puzzle_record(_pid, "slide_boat")["seen"].size()), 3, "üç bulmaca kayıtlı")

func test_puzzle_runner_disconnects_limit_on_exit() -> void:
	await _start(1)
	var cb: Callable = Callable(_runner, "_on_limit_reached")
	assert_true(_timer.limit_reached.is_connected(cb))
	_runner.get_parent().remove_child(_runner)
	assert_false(_timer.limit_reached.is_connected(cb))
	_runner.free()

# --- Uygulama üzerinden (AppState kurulumu test_map_flow.gd'deki gibi; _db.load_puzzles ekli) ---

func test_puzzle_enter_does_not_route_to_result() -> void:
	_login(1)
	_progress.mark_puzzle_demo(_app.profile_id, "slide_boat", "base")
	_app.goto("puzzle", {"game": "slide_boat"})
	assert_eq(_app.current_scene_name(), "puzzle")
	var r: Control = _screen() as Control
	await wait_until(func() -> bool: return r.current_game() != null and r.current_game()._can_input(), 8.0)
	for i: int in 3:
		var idx: int = r.current_round_index()
		r.current_game().call("_debug_solve")
		await wait_until(func() -> bool: return _app.current_scene_name() != "puzzle" or (r.current_round_index() != idx and r.current_game() != null and r.current_game()._can_input()), 10.0)
	await wait_until(func() -> bool: return _app.current_scene_name() != "puzzle", 8.0)
	assert_ne(_app.current_scene_name(), "result")
	assert_true(["puzzle_cove", "world_map"].has(_app.current_scene_name()))

func test_puzzle_enter_redirects_when_hidden_or_disabled() -> void:
	_login(1)
	_db.debug_build = false
	_app.goto("puzzle", {"game": "slide_boat"})
	assert_eq(_app.current_scene_name(), "world_map")
	_db.debug_build = true
	_save.data["settings"]["puzzles_enabled"] = false
	_app.goto("puzzle", {"game": "slide_boat"})
	assert_eq(_app.current_scene_name(), "world_map")
	_save.data["settings"]["puzzles_enabled"] = true
	_app.goto("puzzle", {"game": "yok_oyun"})
	assert_eq(_app.current_scene_name(), "world_map")

func test_locked_timer_blocks_puzzle_scene() -> void:
	_login(1)
	_set_remaining(0)
	_app.goto("puzzle", {"game": "slide_boat"})
	assert_eq(_app.current_scene_name(), "session_end")
```

```gdscript
# tests/unit/test_day_summary.gd
func test_puzzles_only_day_skips_tell_line() -> void:
	assert_eq(DaySummary.lines(PackedStringArray(), false, false, false, true), PackedStringArray(["vo.oturum.dinlenme", "vo.oturum.genel"]))
	assert_eq(DaySummary.lines(PackedStringArray(), false, true, false, true), PackedStringArray(["vo.oturum.genel"]))

func test_lesson_day_summary_unchanged() -> void:
	assert_eq(DaySummary.lines(PackedStringArray(["matematik"]), false, false, false, false),
		PackedStringArray(["vo.oturum.dinlenme", "vo.oturum.ogrendin.matematik", "vo.oturum.anlat"]))
	assert_eq(DaySummary.lines(PackedStringArray(), false), PackedStringArray(["vo.oturum.dinlenme", "vo.oturum.genel", "vo.oturum.anlat"]))
```

```gdscript
# tests/integration/test_puzzle_limit.gd (devam): bekleyen adım, zorla çözümde tutmayı bırakmamalı
func test_forced_solution_beats_pending_first_wrong() -> void:
	await _start(1)
	_fake.hold_lines = true
	_runner.current_game().answered.emit(false)   # "tekrar dene" satırı asılı
	await wait_process_frames(2)
	_timer.limit_reached.emit()
	for i: int in 60:
		_runner._tick_grace(1.0)
	await wait_process_frames(2)
	assert_eq(_runner.phase(), _runner.Phase.SOLUTION)
	assert_true(_runner.current_game().runner_hold, "ilk yanlış akışı tutmayı bırakmadı")

func test_forced_solution_closes_rewatch() -> void:
	await _start(1)
	_runner.demo_time_scale = 1.0
	_runner.rewatch()
	await wait_process_frames(2)
	assert_true(_runner.is_watching())
	_timer.limit_reached.emit()
	for i: int in 60:
		_runner._tick_grace(1.0)
	await wait_process_frames(2)
	assert_false(_runner.is_watching())
	assert_true(_runner.current_game() == null or _runner.current_game().visible)
	await wait_until(func() -> bool: return _summary.size() > 0, 15.0)
	assert_eq(int(_summary["played"]), 0)
```

- [ ] **Step 2: Çalıştır** (`-gselect=test_puzzle_limit`) → FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → `test_puzzle_limit`, `test_puzzle_runner`, `test_break_flow`, `test_session_end`, `test_map_flow` PASS.
- [ ] **Step 5: `tools/ui_screenshots.gd`'ye çekim ekle** (`21_puzzle_runner`: ikinci bulmaca, mandal ipi ve ipucu düğmesi görünür; `21b_puzzle_outro`).
- [ ] **Step 6: Tam paket, commit, PR** — `feat(bulmaca): süre sınırı, ek süre, uyarılı set ve oturum sonu`. PR 6 açıklamasına durum tablosu, iki ekran görüntüsü, eksik görsel notu.

---

## Görev 15: Koy ekranı (PR 7)

**Dal:** `feat/bulmaca-koyu-koy`

**Files:**
- Create: `scenes/ui/puzzle_cove.gd`, `scenes/ui/puzzle_cove.tscn` (kök `Control`, tam ekran, betik bağlı)
- Modify: `autoload/app_state.gd` (`SCENES["puzzle_cove"]`, `PLAY_SCENES`'e `"puzzle_cove"`, `var cove_intro_said: bool = false`)
- Test: `tests/integration/test_puzzle_cove.gd`

**Interfaces (Produces):**

```gdscript
const SLOT_SIZE: Vector2 = Vector2(420, 380)
const SLOT_COLS: Array[float] = [310.0, 770.0, 1230.0]
const SLOT_ROWS: Array[float] = [190.0, 630.0]
const SLOTS: Dictionary = {"slide_boat": Vector2(1230, 190)}   # pilot: memory_homes (310, 190), matrix_rug (770, 630) sonraki planlarda eklenir
const SLOT_FIGURE: Dictionary = {"slide_boat": "item.bulmaca.koy_kayik"}
const INTRO_LINE: String = "vo.bulmaca.koy_giris"
var app: Node = AppState
func enter(args: Dictionary) -> void
func slot_button(game: String) -> Button        # yoksa null
func tap_game(game: String) -> void
func subtitle_placement() -> String             # "top"
```

**Kurallar:**
- **`enter`:** `PuzzleConfig.visible(app.content.debug_build)` değilse ya da `app.progress.puzzles_enabled()` değilse `app.goto("world_map")` ve dön (bu durumda `cove_intro_said` değişmez). `limit_reached` → `app.goto("session_end")`. Müzik çağrısı yoktur (harita müziği sürer).
- **Yerleşim:** zemin `region.bulmaca_koyu.bg` (yoksa `DAY_TOP`→`DAY_BOTTOM` geçişi) tam ekran; yuvalar ekranın ortasına sabitlenmiş 1920×1080'lik kutunun içindedir (`CenterContainer` + sabit boyutlu `Control`), böylece her en-boy oranında birbirine göre aynı yerde kalır. Yalnız `app.content.puzzle_games()`'te olan oyunların yuvası kurulur.
- **Yuva:** 420×380 düz `Button`; altta kil yuvarlak taban (elips 360×90, `ClayStyle.SAND` dolgu, 6 px `ClayStyle.CLAY_EDGE` kenar: dokunulabilir olanın işareti), üstünde figür (300×260): doku varsa `AssetImage`, yoksa Görev 9'un tekne biçimi + üçgen yelken (`ClayStyle.EMBER`, `ClayStyle.IVORY`). `AssetImage`'ın anahtar adını yazan yer tutucusu burada **kullanılmaz**; B2g'de çocuk teknik yazı görmemeli. **Etiket, ad yazısı, kilit, sayı yoktur.**
- **`tap_game`:** `_busy` ise yok say; `_busy = true`; `await NarrationWait.say(self, app.narrator, "vo.bulmaca.%s.ad" % game)`; sahne hâlâ ağaçtaysa `app.goto("puzzle", {"game": game})`.
- **Giriş satırı:** uygulama açılışı başına bir kez. `app.cove_intro_said` yanlışsa `true` yapılır ve `BreakNotice.intro(self, app, INTRO_LINE)` çağrılır (süre azaldıysa ardından günde bir kez "Birazdan dinlenme zamanı."). Doğruysa yalnız `app.session_timer.near_end_due()` iken `mark_near_end_said()` ve `app.narrator.say(BreakNotice.LINE)`.
- **Düğmeler:** ev düğmesi sağ üstte (128×128; `offset_left -152`, `offset_right -24`, `offset_top 24`, `offset_bottom 152`; `ui.home`) → `app.goto("world_map")`. Tekrar dinle düğmesi `(24, 24)`.

- [ ] **Step 1: Testleri yaz** (kurulum `test_map_flow.gd`'deki `_app` kurulumu + `_db.load_puzzles("res://content/puzzles")`; `_timer.set_process(false)`)

```gdscript
func _open(grade: int = 1) -> Control:
	_login(grade)
	_app.goto("puzzle_cove")
	return _screen() as Control

func test_cove_shows_only_loaded_games_without_labels() -> void:
	var cove: Control = _open()
	assert_eq(_app.current_scene_name(), "puzzle_cove")
	assert_not_null(cove.slot_button("slide_boat"))
	assert_eq(cove.slot_button("matrix_rug"), null)
	var shown: Array = cove.find_children("*", "Label", true, false).filter(func(l: Label) -> bool:
		return l.name != "PlaceholderLabel" and l.is_visible_in_tree() and l.text != "")
	assert_eq(shown.size(), 0, "etiket yok (geliştirici yer tutucusunun yazısı sayılmaz)")

func test_cove_says_intro_once_per_launch() -> void:
	_open()
	assert_eq(_fake.said.count("vo.bulmaca.koy_giris"), 1)
	_app.goto("world_map")
	_app.goto("puzzle_cove")
	assert_eq(_fake.said.count("vo.bulmaca.koy_giris"), 1)

func test_cove_first_line_not_consumed_when_busy() -> void:
	_login(1)
	_db.debug_build = false                 # koy açılamaz
	_app.goto("puzzle_cove")
	assert_false(_app.cove_intro_said, "söylenmeyen satır harcanmaz")
	_db.debug_build = true
	_app.goto("puzzle_cove")
	assert_eq(_fake.said.count("vo.bulmaca.koy_giris"), 1)

func test_cove_enter_redirects_when_hidden() -> void:
	_login(1)
	_db.debug_build = false
	_app.goto("puzzle_cove")
	assert_eq(_app.current_scene_name(), "world_map")
	_db.debug_build = true
	_save.data["settings"]["puzzles_enabled"] = false
	_app.goto("puzzle_cove")
	assert_eq(_app.current_scene_name(), "world_map")

func test_tap_game_says_name_then_opens_puzzle() -> void:
	var cove: Control = _open()
	cove.tap_game("slide_boat")
	cove.tap_game("slide_boat")
	await wait_until(func() -> bool: return _app.current_scene_name() == "puzzle", 4.0)
	assert_eq(_fake.said.count("vo.bulmaca.slide_boat.ad"), 1)

func test_cove_limit_reached_goes_session_end() -> void:
	_open()
	_timer.limit_reached.emit()
	assert_eq(_app.current_scene_name(), "session_end")

func test_near_end_line_once_across_cove_and_runner() -> void:
	_login(1)
	_progress.mark_puzzle_demo(_app.profile_id, "slide_boat", "base")
	_set_remaining(200)
	_app.goto("puzzle_cove")
	await wait_until(func() -> bool: return _fake.said.has("vo.mola.birazdan"), 4.0)
	(_screen() as Control).tap_game("slide_boat")
	await wait_until(func() -> bool: return _app.current_scene_name() == "puzzle", 4.0)
	await wait_until(func() -> bool: return (_screen() as Control).current_game() != null, 6.0)
	assert_eq(_fake.said.count("vo.mola.birazdan"), 1, "koyda söylendi; çalıştırıcı yinelemez")

func test_cove_home_returns_to_map() -> void:
	var cove: Control = _open()
	(cove.get_node("HomeButton") as Button).pressed.emit()
	assert_eq(_app.current_scene_name(), "world_map")

func test_cove_slots_inside_view_all_ratios() -> void:
	var cove: Control = _open()
	for view: Vector2 in [Vector2(1920, 1080), Vector2(2400, 1080), Vector2(1920, 1440)]:
		cove.size = view
		await wait_process_frames(2)
		var slot: Rect2 = cove.slot_button("slide_boat").get_global_rect()
		assert_true(Rect2(Vector2.ZERO, view).encloses(slot), "yuva ekranda: %s" % view)
		assert_eq(slot.size, Vector2(420, 380))
		assert_false(slot.intersects((cove.get_node("HomeButton") as Control).get_global_rect()))
		assert_false(slot.intersects(Rect2(24, 24, 128, 128)), "tekrar dinle düğmesine binmez")

func test_runner_home_goes_to_cove() -> void:
	_login(1)
	_progress.mark_puzzle_demo(_app.profile_id, "slide_boat", "base")
	_app.goto("puzzle", {"game": "slide_boat"})
	await wait_until(func() -> bool: return (_screen() as Control).current_game() != null, 6.0)
	((_screen() as Control).get_node("TopBar/HomeButton") as Button).pressed.emit()
	assert_eq(_app.current_scene_name(), "puzzle_cove")
```

- [ ] **Step 2: Çalıştır** (`-gselect=test_puzzle_cove`) → FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → PASS; `test_puzzle_limit` PASS (artık `puzzle_cove`'a döner).
- [ ] **Step 5: Commit** — `feat(bulmaca): koy ekranı`

---

## Görev 16: Haritada fener ve "ilk görüş" satırı (PR 7)

**Files:**
- Modify: `scenes/ui/world_map.gd` (`_ready`'de köşe düğmelerinden önce fenerin kurulması; `_layout`; `_place_decor` kaçınma listesi; `_intro_then_wish`), `autoload/progress.gd` (`has_heard`), `content/strings.tr.json` (`region.bulmaca_koyu` = `Bulmaca Koyu`)
- Test: `tests/integration/test_map_cove.gd`

**Interfaces (Produces):**

```gdscript
# world_map.gd
const COVE_SIZE: Vector2 = Vector2(220, 330)       # fener 220x202 + levha 220x128
const COVE_MARGIN_RIGHT: float = 24.0
const COVE_TOP_REL: float = 0.40                   # ada dikdörtgeninin yüksekliğine oranla üst kenar
const COVE_FIRST_LINE: String = "vo.bulmaca.koy_ilk"
const COVE_BOAT_SIZE: Vector2 = Vector2(96, 72)
func cove_button() -> Button                       # görünmüyorsa null
func tap_cove() -> void
func cove_boat_swaying() -> bool

# progress.gd
func has_heard(profile_id: String, line_id: String) -> bool    # yazmaz
```

**Kurallar:**
- Fener düğümünün adı `CoveButton`, kayığınki `CoveBoat`'tır.
- **Görünürlük:** fener yalnız `PuzzleConfig.visible(app.content.debug_build) and app.progress.puzzles_enabled() and not app.content.puzzle_games().is_empty()` iken kurulur; değilse düğüm **hiç yoktur** (gizli düğüm de yok), "ilk görüş" satırı söylenmez.
- **Yerleşim (`_layout`):** `r = island_rect()`, `s = minf(1.0, r.size.x / ISLAND_SIZE.x)`, `size = COVE_SIZE * s`, `position = Vector2(view.x - COVE_MARGIN_RIGHT - size.x, r.position.y + COVE_TOP_REL * r.size.y)`. 1920×1080'de fener `x = 1685–1896`, `y = 433–750`; 2400×1080'de adanın sağındaki denizde durur.
- **Düğüm sırası:** fener bölge dokunma alanlarından ve süslerden **sonra**, köşe düğmelerinden önce eklenir; dokunma alanı Keşif Laboratuvarı'nınkinin üstündedir. `_place_decor` kaçınma listesine `cove_button().get_rect().grow(8.0)` eklenir.
- **İçerik:** üstte fener: doku varsa `AssetImage` (`region.bulmaca_koyu.icon`), yoksa kodla çizilen fener (yukarı daralan gövde, `ClayStyle.IVORY` üstüne üç `ClayStyle.EMBER` kuşak, üstte `ClayStyle.HONEY` camlı küçük oda ve sivri çatı; B2g'nin 1. sorusu "feneri buldu mu" ancak böyle anlamlıdır), altta levha (`ClayStyle.plaque_box(ClayStyle.SKY, ClayStyle.CLAY_EDGE)`), içinde `Strings.t("region.bulmaca_koyu")` (yazı 30 px, kalın, iki satıra sarar, levhadan taşmaz). Fenerin sol altında `item.bulmaca.koy_kayik` (96×72) ±4° ile 2,4 sn'de bir sallanır; hareket azaltılmışsa durur.
- **`tap_cove`:** `_busy` ise yok say; `_busy = true`; `await NarrationWait.say(self, app.narrator, "vo.bolge.bulmaca_koyu")`; `app.goto("puzzle_cove")`.
- **"İlk görüş" satırı:** profil başına bir kez, haritanın giriş satırından sonra, Bilge'nin istek balonundan önce. `_cove_first_due()`: fener var, `not app.session_timer.near_end_due()`, `not app.progress.has_heard(app.profile_id, COVE_FIRST_LINE)`. `_intro_then_wish` şöyle olur:

```gdscript
func _intro_then_wish() -> void:
	var first: bool = _cove_first_due()
	if not _wish_allowed() and not first:
		BreakNotice.intro(self, app, INTRO_LINE)
		return
	await BreakNotice.intro(self, app, INTRO_LINE, true, WISH_INTRO_TIMEOUT_S)
	if first and is_inside_tree() and not _busy and app.progress.say_once(app.profile_id, COVE_FIRST_LINE):
		_swell_cove()
		await NarrationWait.say(self, app.narrator, COVE_FIRST_LINE)
	if is_inside_tree() and not _busy and _wish_allowed():
		_show_wish(BilgeWish.pick_map(app.session_timer.effective_day(), _wish_regions()))
```

`_swell_cove()`: fener bir kez 1,1 ölçeğe büyüyüp döner (0,6 sn); hareket azaltılmışsa yapılmaz. Çocuk o arada bir yere dokunduysa (`_busy`) satır harcanmaz, sonraki girişte söylenir.
- Bilge'nin isteği koya göndermez: `_wish_regions()` değişmez.

- [ ] **Step 1: Testleri yaz** (kurulum `test_puzzle_cove.gd` ile aynı)

```gdscript
func _map(grade: int = 1) -> Control:
	_login(grade)
	_app.goto("world_map")
	return _screen() as Control

func test_lighthouse_visible_in_debug_for_every_grade() -> void:
	for grade: int in [1, 3]:
		var map: Control = _map(grade)
		assert_not_null(map.cove_button(), "sınıf %d" % grade)

func test_no_cove_trace_in_release() -> void:
	_db.debug_build = false
	var map: Control = _map(3)
	await wait_process_frames(3)
	assert_eq(map.cove_button(), null)
	assert_eq(map.find_children("*Cove*", "", true, false).size(), 0, "gizli düğüm de yok")
	assert_false(_fake.said.has("vo.bulmaca.koy_ilk"))
	assert_false(_progress.has_heard(_app.profile_id, "vo.bulmaca.koy_ilk"))
	_app.goto("puzzle_cove")
	assert_eq(_app.current_scene_name(), "world_map")

func test_no_lighthouse_when_parent_disabled() -> void:
	_save.data["settings"]["puzzles_enabled"] = false
	assert_eq(_map(1).cove_button(), null)

func test_lighthouse_size_and_margin_all_ratios() -> void:
	var map: Control = _map(3)
	for view: Vector2 in [Vector2(1920, 1080), Vector2(1920, 1200), Vector2(2400, 1080), Vector2(1920, 1440)]:
		map.size = view
		await wait_process_frames(2)
		var r: Rect2 = map.cove_button().get_rect()
		assert_true(r.size.x <= 220.0 and r.size.y <= 330.0, "en çok 220x330: %s" % view)
		assert_almost_eq(view.x - r.end.x, 24.0, 0.5)
		assert_true(r.size.x >= 128.0 and r.size.y >= 128.0)
		assert_false(r.intersects(Rect2(view.x - 320.0, 0.0, 320.0, 176.0)), "köşe düğmelerine binmez")
		assert_false(r.intersects(map.region_button("fen").get_rect()), "Fen rozetine binmez")

func test_lighthouse_touch_sits_above_lab_zone() -> void:
	var map: Control = _map(3)
	assert_true(map.cove_button().get_index() > map.region_zone("fen").get_index())

func test_tap_cove_says_name_then_opens_cove() -> void:
	var map: Control = _map(1)
	map.tap_cove()
	map.tap_cove()
	await wait_until(func() -> bool: return _app.current_scene_name() == "puzzle_cove", 4.0)
	assert_eq(_fake.said.count("vo.bolge.bulmaca_koyu"), 1)

func test_first_seen_line_once_per_profile() -> void:
	_map(1)
	await wait_until(func() -> bool: return _fake.said.has("vo.bulmaca.koy_ilk"), 4.0)
	var at: int = _fake.said.find("vo.bulmaca.koy_ilk")
	assert_true(at > _fake.said.find("vo.genel.harita_giris"), "giriş satırından sonra")
	_app.goto("album")
	_app.goto("world_map")
	await wait_process_frames(10)
	assert_eq(_fake.said.count("vo.bulmaca.koy_ilk"), 1)

func test_first_seen_line_kept_when_child_taps_first() -> void:
	_fake.hold_lines = true
	var map: Control = _map(1)
	map.tap_region("matematik")
	_fake.hold_lines = false
	_fake.interrupt()
	await wait_process_frames(10)
	assert_false(_progress.has_heard(_app.profile_id, "vo.bulmaca.koy_ilk"), "söylenmedi, harcanmadı")

func test_wish_never_points_to_cove() -> void:
	var map: Control = _map(1)
	for region: String in map.call("_wish_regions"):
		assert_ne(region, "bulmaca_koyu")

func test_cove_boat_stops_with_reduce_motion() -> void:
	_save.data["settings"]["reduce_motion"] = true
	assert_false(_map(1).cove_boat_swaying())
	_save.data["settings"]["reduce_motion"] = false
	assert_true(_map(1).cove_boat_swaying())

func test_decor_avoids_lighthouse() -> void:
	var map: Control = _map(3)
	var cove: Rect2 = map.cove_button().get_rect()
	for d: Control in (map.get_node("Decor") as Control).get_children():
		assert_false(d.get_rect().intersects(cove))
```

- [ ] **Step 2: Çalıştır** (`-gselect=test_map_cove`) → FAIL.
- [ ] **Step 3: Uygula.**
- [ ] **Step 4: Çalıştır** → `test_map_cove`, `test_map_flow`, `test_map_landmarks`, `test_wish_balloon`, `test_break_flow`, `test_a11y_screens` PASS.
- [ ] **Step 5: `tools/ui_screenshots.gd`'ye çekim ekle** (`22_world_map_cove`, `23_puzzle_cove`). Eksik asset raporunu çalıştır: 7 yeni görsel anahtarı listede, `TOPLAM eksik` yalnız bu kadar artmış, `music.bulmaca_koyu` **yok**.
- [ ] **Step 6: Tam paket, commit, PR** — `feat(bulmaca): haritada fener ve koy ekranı (yalnız geliştirme derlemesi)`. PR 7 açıklamasına: önce/sonra harita görüntüsü, "mağaza derlemesinde iz yok" testlerinin adı, mağaza ekran görüntülerinin pilot açılana kadar yenilenmeyeceği notu.

---

## Görev 17: B2g hazırlığı: form, elle kontrol listesi, derlemeler (PR 8)

**Dal:** `docs/bulmaca-koyu-b2g`

**Files:**
- Create: `docs/reviews/bulmaca-koyu-b2g-formu.md`
- Modify: `docs/qa-checklist.md` ("Bulmaca Koyu (geliştirme derlemesi)" başlığı)

Bu görevde çocukla çalışılmaz; Emrah'ın işi iki cihaza derleme kurmaktır.

- [ ] **Step 1: Formu yaz.** Tek sayfa, yazdırılabilir, çocuk başına bir sütun (Ç1, Ç2; ad yazılmaz). İçeriği:

**Kurulum (deneme öncesi, yetişkin):** veli panelinde günlük süre 15 dk; Konuşma sesi tam; yeni profil (Ç1 için 1. sınıf, Ç2 için 2. ya da 3. sınıf). Ç1 **Android** cihazda, Ç2 **iPhone**'da oynar. Çocuğa yalnız şu söylenir: "Haritada yeni bir yer var, bakmak ister misin?" Kural anlatılmaz, düğme gösterilmez. Süre 10 dakika; çocuk bırakmak isterse bırakılır.

| # | Bakılan | Ç1 (Android) | Ç2 (iPhone) |
|---|---|---|---|
| 1 | Feneri kendisi bulup dokundu mu? | E / H | E / H |
| 2 | Gösterimden sonra ilk itişi yetişkin sözü olmadan kendisi yaptı mı? | E / H | E / H |
| 3 | İlk bulmacayı ipucu düğmesine basmadan bitirdi mi? | E / H | E / H |
| 4 | İkinci bulmacada "kayık bir şeye çarpana kadar kayar" kuralını kullandığı görüldü mü (limana varmadan en çok 2 fazla itiş)? | E / H | E / H |
| 5 | Cihaz sesi anlaşılır mıydı (yönerge, oyun adı)? | E / H | E / H |
| 6 | 10 dakika dolunca ya da set bitince kolay bıraktı mı? | E / H | E / H |
| 7 | (Yalnız B1 satır 2 "belirsiz" ise) Gösterimi ikinci kez izlemek istedi mi ya da tekrar dinle düğmesine bastı mı? | E / H | E / H |

Serbest not (en çok üç satır): nerede takıldı, neye güldü, ne sordu. Ad, okul, fotoğraf, ses kaydı yok.

**Yetişkinin tek başına bakacağı iki şey (çocuksuz, 2 dakika):** Konuşma sesi 0 iken hiçbir satır okunmuyor ve altyazı çıkıyor mu (iki cihazda); Hareketi azalt açıkken kayık kaymadan yerine geçiyor ve iz noktaları görünüyor mu.

- [ ] **Step 2: `docs/qa-checklist.md`'ye elle kontrol adımlarını ekle:** fenerin üç en-boy oranında görünmesi; koy → Kayık Yolu → gösterim → üç bulmaca → kapanış → koy; ev düğmesiyle koya ve haritaya dönüş; süre 1 dakikaya ayarlıyken ek sürenin ve oturum sonunun gelmesi; ses 0 ve Hareketi azalt denetimleri; **yayın derlemesinde fenerin görünmediği** (dışa aktarılmış release APK ile).
- [ ] **Step 3: Derlemeler.** Android: `godot --headless --path . --export-debug "Android" build/android/bilgi-adasi-debug.apk`. iPhone: mevcut iOS dışa aktarma ön ayarının hata ayıklama derlemesi Xcode'dan cihaza kurulur. İki derleme de `main`'in PR 7 sonrası hâlinden alınır. Sürüm numarası değişmez, mağazaya hiçbir şey yüklenmez.
- [ ] **Step 4: Commit ve PR** — `docs(bulmaca): B2g ara deneme formu ve elle kontrol adımları`.

---

## Görev 18: B2g ara denemesi ve KAPI-2

**Dal:** `docs/bulmaca-koyu-b2g-sonuc`

**Files:**
- Create: `docs/reviews/<tarih>-bulmaca-koyu-b2g.md`

Emrah'ın işi: iki çocukla onar dakika, form başına bir dakika; toplam yaklaşık yarım saat. Onam ve rıza `docs/gozlem-protokolu.md`'deki gibi alınır.

- [ ] **Step 1: Deneme (Emrah).** Form doldurulur; iki yetişkin denetimi yapılır.
- [ ] **Step 2: Sonuç dosyasını yaz** (Emrah'ın notlarından): iki çocuğun 6 (ya da 7) yanıtı, serbest notlar, iki yetişkin denetiminin sonucu, aşağıdaki tablodan çıkan karar. Kişisel bilgi yok.
- [ ] **Step 3: KAPI-2 kararı.**

| Bulgu | Karar |
|---|---|
| İki çocukta da 2 ve 3 "E"; 4 en az birinde "E" | **KAPI-2 geçti.** Görsel partisi 110 (4. plan) yazılabilir; 3. plan (`b3a-kilim`) başlar. |
| 2 bir çocukta "H" (ilk itişi kendisi yapmadı) | Gösterim güçlendirilir: gösterim verisine `"trial": "right"` eklenir (Görev 6 Step 6 ve Görev 11'in deneme itişi bölümü; henüz uygulanmadıysa şimdi uygulanır), B2g **bir çocukla** yinelenir. |
| 3 iki çocukta da "H" ve çocuklardan biri 1. sınıf | Emrah'a soru: gösterime tek itişlik ön adım (`"pre_start": [0, 1]`) eklensin mi; 1. sınıfın ilk üç tahtası gözden geçirilsin mi. Yanıta kadar 3. plan başlamaz. |
| 2 ve 4 iki çocukta da "H" | **Dur.** Kural ekranda anlaşılmıyor. Emrah'a soru: Kayık Yolu yeniden mi tasarlansın, pilottan mı çıksın. Görsel üretimi ve B3 bekler. |
| 5 bir cihazda "H" | KAPI-2'yi durdurmaz. 4. plana not: o platform için yönerge kaydı kararı B4'ten önce verilir. |
| Ses 0'da satır okundu ya da altyazı çıkmadı | Hata: `fix/` dalında düzeltilir, ilgili denetim yinelenir; KAPI-2 düzeltmeden sonra verilir. |
| 1 iki çocukta da "H" | KAPI-2'yi durdurmaz. 4. plana not: fenerin görseli ve "ilk görüş" anı parti 110'da öne alınır. |
| 6 bir çocukta "H" | KAPI-2'yi durdurmaz; serbest notla birlikte spec §9 açık sorularına eklenir. |

- [ ] **Step 4: Commit ve PR** — `docs(bulmaca): B2g ara deneme sonucu ve KAPI-2 kararı`. PR birleşmeden 3. plana başlanmaz.

---

## Sonraki planlara verilenler

3. plan (`b3a-kilim`) ve 4. plan (`b3b-evler-veli`) aşağıdakileri **değiştirmeden** kullanır; ekleme yapacakları yerler ayrıca belirtildi.

**Sabitler ve kurallar (`scripts/core/`):**

```gdscript
# PuzzleConfig  — yeni oyun: GAMES'e ad, VARIANTS'a eş biçim sayısı (matrix_rug 6, memory_homes 6) eklenir
const GAMES: PackedStringArray; const VARIANTS: Dictionary; const PILOT_READY: bool
const STEPS: int = 6; const PER_STEP: int = 6; const SET_SIZE: int = 3
const LIMIT_GRACE_S: float = 60.0; const NUDGE_IDLE_S: float = 20.0; const SEEN_CAP: int = 216; const DEMO_BASE: String = "base"
static func visible(debug_build: bool) -> bool
static func start_step(grade: int) -> int
static func should_warn(remaining_s: int) -> bool

# PuzzleLadder
static func after(step: int, recent: Array, clean: bool, solution_shown: bool) -> Dictionary
static func pick(step: int, ids: PackedStringArray, variants: int, seen: Array) -> String
static func note_seen(seen: Array, key: String) -> Array
static func new_record(grade: int) -> Dictionary
static func sanitize(record: Variant, grade: int) -> Dictionary
static func short_id(puzzle_id: String) -> String

# PuzzleHelp
static func after_button(level: int) -> int
static func after_wrong(level: int, wrong: int) -> int

# PuzzleValidator  — yeni oyun: CORES'a çekirdek betiği eklenir
const CORES: Dictionary
static func core(game: String) -> GDScript
static func validate_file(data: Dictionary, has_voice: Callable, deep: bool) -> Array[String]
```

**Çekirdek betiği sözleşmesi** (her oyunun `scripts/core/<oyun>.gd` dosyası, statik):

```gdscript
static func validate_structure(params: Dictionary) -> Array[String]
static func validate(params: Dictionary, step: int) -> Array[String]
static func validate_demo(params: Dictionary) -> Array[String]
static func variant(params: Dictionary, v: int) -> Dictionary
static func canonical(params: Dictionary) -> String
```

**İçerik:** `content/puzzles/<oyun>.json` = `{"game", "demo": {"voice", "params"}, "puzzles": [{"id": "bulmaca.<oyun>.s<1-6>.p<01-06>", "step", "voice", "params"}]}`; `outcomes` yasak; üretici `tools/puzzles/` altında, kendi sabit tohumu ve `lcg_next(state: Array[int], n: int) -> int` ile.

```gdscript
# ContentDB
func load_puzzles(dir: String) -> void
func puzzles(game: String) -> Array
func puzzle_demo(game: String) -> Dictionary
func puzzle_core(game: String) -> GDScript
func puzzle_games() -> PackedStringArray
```

**Kayıt (`Progress`):**

```gdscript
func puzzles_enabled() -> bool                     # settings.puzzles_enabled; panel anahtarı 4. planda
func puzzle_record(profile_id: String, game: String) -> Dictionary
func next_puzzle(profile_id: String, game: String) -> Dictionary     # {"key","id","step","variant","voice","params"}
func note_puzzle(profile_id: String, game: String, key: String, clean: bool, solution_shown: bool) -> void
func mark_puzzle_demo(profile_id: String, game: String, mode: String) -> void     # 3. plan kilimin ikinci kipi için kendi mode adını kullanır
func puzzle_demo_seen(profile_id: String, game: String, mode: String) -> bool
func puzzles_on_day(profile_id: String, day: int) -> PackedStringArray            # 4. plan veli panelinin "Bugün" satırı için
func has_heard(profile_id: String, line_id: String) -> bool
```

**Oyun tabanı (`scenes/games/puzzle_game.gd`, `class_name PuzzleGame extends MiniGame`):**

```gdscript
signal nudge_requested
# MiniGame'den: signal step_done; func _praise_line() -> String
var help_used: bool
var demo_turn: bool
func show_help(level: int) -> void
func show_hint(level: int) -> void
func puzzle_clean() -> bool
func solves_per_step() -> bool
func praise_clean_id() -> String
func watch_seconds(demo: Dictionary) -> float
func play_demo(demo: Dictionary, time_scale: float) -> void
func skip_demo() -> void
func cancel_gesture() -> void
```

Yeni oyun: sahnesini `TemplateRegistry.SCENES`'e ekler; `setup(params, difficulty, ctx)`, `validate_params`, `touch_targets()`, `_debug_solve()` taşır; `watch_seconds(demo) + 3.0 <= 15.0` olmalıdır. `solves_per_step()` `true` dönen oyunda (Kim Nerede?'nin soruları) `PuzzleRunner`'ın çözüm adımı bu planın kapsamında **değildir**; 4. plan `_on_hint_pressed` ve zorla çözümde `show_help(3)`'ten sonra turun bitmediği durumu ekler ve testini yazar.

**Çalıştırıcı (`scenes/ui/puzzle_runner.gd`):** `start_puzzles(profile_id, game_id, rng_seed = -1)`, `signal puzzles_finished(summary)`, `enum Phase`, `phase()`, `help_level()`, `played_count()`, `hint_button()`, `peg_line()`, `rewatch()`, `grace_left()`. `LessonRunner` kancaları (Görev 2 tablosu) 12 tanedir; `_reset_step()` `MiniGame.step_done`'a bağlıdır. Gösterim kipi adı bugün yalnız `"base"`'tir; `start_puzzles` içindeki "gösterim görüldü mü" denetimi 3. planda kilimin ikinci kipi için kipe göre genişletilir.

**Ekranlar:** `AppState.SCENES["puzzle"]`, `["puzzle_cove"]`; `app.puzzle_intro_said: Dictionary`, `app.cove_intro_said: bool`. Koy yuvaları: `puzzle_cove.gd` içinde `SLOTS` ve `SLOT_FIGURE` sözlüklerine eklenir (`memory_homes` → `Vector2(310, 190)`, `matrix_rug` → `Vector2(770, 630)`).

**Ses:** `tts_only` satır bütçesinden 5 kullanıldı; `test_puzzle_voice_lines_are_tts_only_and_within_budget` içindeki sayı güncellenir, tavan 12'dir. Mevcut kayıtlardan kullanılanlar: `vo.genel.ipucu`, `vo.genel.cozum`, `vo.genel.hazir_misin`, `vo.bilge.istek.oldu`, `vo.ovgu.grid.1`, `vo.ovgu.surec.3`, `vo.ovgu.birlikte`, `vo.mola.birazdan`, `vo.mola.son_soru`, `vo.mola.burada_duralim`.

**Asset:** yedi yer tutucu anahtar ("Asset anahtarları" tablosu) parti 110'a girer; `tools/missing_assets.gd`'nin `REGIONS` listesine koy eklenmez.

**4. plana bırakılanlar:** veli panelinde `puzzles_enabled` anahtarı ve "Bugün" satırı; gizlilik metni; `PILOT_READY = true` ve mağaza metinleri; parti 110; Kayık yönergesinin kaydı kararı (B1 satır 5 ve B2g 5. soru).

---

## Self-Review (yazım sonrası denetim)

1. **Spec kapsamı:** §4 (fener, koy, ziyaret, kapanış, ev düğmesi, gösterim ve yeniden izleme) → Görev 11–16; §5.1 → Görev 9–11; §6 → Görev 3, 5; §8.1–§8.2 → Görev 6, 7; §8.3 → Görev 2, 13; §8.4 → Görev 5; §8.5 → Görev 14; §8.8 → Görev 1, 8; §9 B2g → Görev 17, 18. Bu planda **olmayan** ve 4. plana bırakılanlar "Sonraki planlara verilenler"in son maddesindedir.
2. **Yer tutucu taraması:** "sonra belirlenir", "uygun biçimde" türü adım yok. Bilerek açık bırakılan tek değerler Görev 2'deki `EXPECTED_SAID` ve `EXPECTED_STARS`'tır; ayırmadan önceki koddan ölçülerek sabitlenir (adımı yazılı).
3. **Ad ve imza tutarlılığı:** `tts_wait_seconds(text, tts_only = false)` Görev 1'de tek, Görev 8'de iki parametrelidir (genişletme Görev 8'de yazılı). `PuzzleGame.show_help` / `show_hint`, `SlideBoat.variant` / `canonical`, `Progress.next_puzzle` alanları (`key`, `id`, `step`, `variant`, `voice`, `params`) bütün görevlerde aynı adla geçer.
4. **Consumes / Produces zinciri:** Görev 5 `content.puzzles` ve `content.puzzle_core`'u Görev 7'den önce sahteyle kullanır (aynı imza); Görev 7 testleri Görev 6'nın ürettiği dosyayı okur; Görev 13, `puzzle_cove` sahnesi yokken `world_map`'e döner (PR 7'ye kadar) ve Görev 15'in son testi dönüşün koya olduğunu doğrular.
5. **Review Focus testleri:** beş hata kipinin testleri sahibi olan görevlerde adıyla yazılıdır (Görev 1, 2, 3, 5, 6, 7, 8, 13, 14, 15, 16).
