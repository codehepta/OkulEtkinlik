extends GutTest
## M3 Görev 6: LessonRunner'da Bilge'nin deneme turu. Uygun durağın son uygun turunda Bilge dener,
## tipik bir hata yapar, çocuk düzeltir. Yanlışlarda "tekrar dene" yok, sona yeniden ekleme yok,
## tur yıldıza girmez; ustalık normal işlenir.

const FakeServices: GDScript = preload("res://tests/helpers/fake_services.gd")
const RUNNER_SCENE: String = "res://scenes/ui/lesson_runner.tscn"
const ROOT: String = "res://tests/fixtures/bilge_lesson"
const SAVE_DIR: String = "user://bilge_turn_flow_test"
## fnv1a % 3 == 0: seçilen durak.
const NODE: String = "g2.matematik.u03.n03"
const DAY: int = 30
const BILGE_VOICE: String = "fx.vo.bilge.r4"
const BEN: String = "vo.bilge.deneme.ben_deneyeyim"
const SENCE: String = "vo.bilge.deneme.sence"
const BAKALIM: String = "vo.bilge.deneme.birlikte_bakalim"

var _fake: Node = null
var _save: Node = null
var _db: Node = null
var _progress: Node = null
var _timer: Node = null
var _runner: Control = null
var _pid: String = ""
var _done_summary: Dictionary = {}
var _homes: int = 0
var _saved_reduce: bool = false

func before_each() -> void:
	_done_summary = {}
	_homes = 0
	_saved_reduce = ClayStyle.reduce_motion()
	_set_reduce(true)
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	_fake = FakeServices.new()
	add_child_autofree(_fake)
	_save = load("res://autoload/save_service.gd").new()
	_save.set_base_dir(SAVE_DIR)
	_save.load_or_create()
	_db = load("res://autoload/content_db.gd").new()
	_db.outcomes_path = "res://tests/fixtures/outcomes.json"
	_db.has_string = func(_k: String) -> bool: return true
	_db.has_voice = func(_k: String) -> bool: return true
	_db.load_all(ROOT)
	_progress = load("res://autoload/progress.gd").new()
	_progress.save = _save
	_progress.content = _db
	_progress.clock.fixed_day = DAY
	_pid = _progress.create_profile("av.kedi", "Test", 2)
	_timer = load("res://autoload/session_timer.gd").new()
	_timer.save = _save
	_timer.clock.fixed_day = DAY
	add_child_autofree(_timer)
	_set_mastery(0.97, 10)

func after_each() -> void:
	_set_reduce(_saved_reduce)
	for f: String in DirAccess.get_files_at(SAVE_DIR):
		DirAccess.remove_absolute(SAVE_DIR.path_join(f))
	_progress.free()
	_db.free()
	_save.free()

func _set_reduce(on: bool) -> void:
	if not SaveService.data.has("settings") or not (SaveService.data["settings"] is Dictionary):
		SaveService.data["settings"] = {}
	(SaveService.data["settings"] as Dictionary)["reduce_motion"] = on

func _set_mastery(m: float, n: int) -> void:
	var p: Dictionary = _progress._profile(_pid)
	(p["outcomes"] as Dictionary)["TEST.1"] = {"mastery": m, "box": 3, "due": DAY + 5, "n": n, "adj": 0}

func _start(review: bool = false) -> void:
	assert_eq(_db.errors.size(), 0, "fixture geçerli olmalı: %s" % str(_db.errors))
	var scene: PackedScene = load(RUNNER_SCENE) as PackedScene
	_runner = scene.instantiate() as Control
	_runner.narrator = _fake
	_runner.audio = _fake
	_runner.progress = _progress
	_runner.content = _db
	_runner.session_timer = _timer
	_runner.step_delay = 0.0
	_runner.lesson_completed.connect(func(s: Dictionary) -> void: _done_summary = s)
	_runner.home_requested.connect(func() -> void: _homes += 1)
	add_child_autofree(_runner)
	if review:
		_runner.start_review(_pid, "matematik", 7)
	else:
		_runner.start(_pid, NODE, 7)
	await wait_until(func() -> bool: return _runner.current_game() != null or _done_summary.size() > 0, 6.0)

func _correct_index(g: MiniGame) -> int:
	return int(g.call("_debug_correct_index"))

func _wrong_index(g: MiniGame) -> int:
	return (_correct_index(g) + 1) % 3

## Şablon dokunmayı kabul edene kadar (kilit, runner tutması, ipucu) bekler, sonra dokunur.
func _tap(g: MiniGame, index: int) -> void:
	var ok: bool = await wait_until(func() -> bool: return bool(g.call("_can_input")) and not _runner.is_feedback_busy(), 8.0)
	assert_true(ok, "girdi açılmalı")
	g.call("_debug_choose", index)

func _until_round_after(idx: int) -> void:
	var ok: bool = await wait_until(func() -> bool: return _runner.current_round_index() != idx or _done_summary.size() > 0, 8.0)
	assert_true(ok, "tur ilerlemeli")

## Tur yönergesi okununca (girdi açılınca) doğru seçeneğe dokunur.
func _win_round() -> void:
	var g: MiniGame = _runner.current_game()
	var idx: int = _runner.current_round_index()
	await _tap(g, _correct_index(g))
	await _until_round_after(idx)

func _feedback_done() -> void:
	var ok: bool = await wait_until(func() -> bool: return not _runner.is_feedback_busy(), 8.0)
	assert_true(ok, "geri bildirim bitmeli")

## Bilge'nin hamlesi bitip girdi bırakılana kadar bekler.
func _until_child_turn(g: MiniGame) -> void:
	var ok: bool = await wait_until(func() -> bool: return _fake.said.has(SENCE) and not g.runner_hold, 10.0)
	assert_true(ok, "Bilge'nin hamlesinden sonra girdi bırakılmalı")
	await wait_process_frames(2)

func _until_done() -> void:
	var ok: bool = await wait_until(func() -> bool: return _done_summary.size() > 0, 12.0)
	assert_true(ok, "ders bitmeli")

func _bilge_lines() -> Array[String]:
	var out: Array[String] = []
	for id: String in _fake.said:
		if id.begins_with("vo.bilge.deneme."):
			out.append(id)
	return out

## İlk üç turu hatasız oynar; Bilge turunun oyununu döner.
func _play_to_bilge_round() -> MiniGame:
	await _start()
	for i: int in 3:
		await _win_round()
	var ok: bool = await wait_until(func() -> bool: return _runner.current_round_index() == 3 and _runner.current_game() != null, 6.0)
	assert_true(ok, "son tura gelinmeli")
	return _runner.current_game()

func _bilge_turns() -> Dictionary:
	return _progress._profile(_pid).get("bilge_turns", {})

# ---------- testler ----------

func test_fixture_node_is_selected() -> void:
	assert_true(BilgeTurn.selected(NODE), "fikstür düğümü seçilmiş olmalı")

func test_bilge_turn_happens_and_result_is_bilge() -> void:
	var g: MiniGame = await _play_to_bilge_round()
	assert_true(g.bilge_mode, "son tur Bilge turu")
	await _until_child_turn(g)
	assert_eq(_fake.replay_line, SENCE, "tekrar dinle 'sence' satırını çalar")
	assert_eq(int(_bilge_turns().get("count", 0)), 1, "günlük sayaç arttı")
	assert_eq(int(_bilge_turns().get("day", -1)), DAY)
	var bilge_voice_at: int = _fake.said.find(BILGE_VOICE)
	assert_gt(bilge_voice_at, -1, "turun yönergesi okunur")
	assert_lt(bilge_voice_at, _fake.said.find(BEN), "yönerge 'ben deneyeyim'den önce")
	g.call("_debug_choose", _correct_index(g))
	await _until_done()
	assert_eq(_bilge_lines(), [BEN, SENCE, "vo.bilge.deneme.hay_aksi.1"] as Array[String])
	var results: Array = _runner.get("_results")
	assert_eq(results.size(), 4)
	assert_true((results[3] as RoundResult).bilge, "Bilge turunun sonucu işaretli")
	assert_false((results[2] as RoundResult).bilge)
	assert_eq(int(_done_summary.get("stars", 0)), 3)
	assert_false(bool(_runner.get_node("Bilge").call("is_trial")), "deneme görünümü kapandı")

func test_second_turn_of_day_uses_second_thanks_line() -> void:
	_progress._profile(_pid)["bilge_turns"] = {"day": DAY, "count": 1}
	var g: MiniGame = await _play_to_bilge_round()
	await _until_child_turn(g)
	assert_eq(int(_bilge_turns().get("count", 0)), 2, "sayaç 2'ye çıktı")
	g.call("_debug_choose", _correct_index(g))
	await _until_done()
	assert_eq(_bilge_lines(), [BEN, SENCE, "vo.bilge.deneme.hay_aksi.2"] as Array[String])

func test_explain_counts_after_thanks() -> void:
	var g: MiniGame = await _play_to_bilge_round()
	await _until_child_turn(g)
	var mark: int = _fake.said.size()
	g.call("_debug_choose", _correct_index(g))
	await _until_done()
	var tail: Array[String] = _fake.said.slice(mark)
	var thanks: int = tail.find("vo.bilge.deneme.hay_aksi.1")
	assert_gt(thanks, -1)
	assert_true(tail.slice(thanks).has("vo.sayi.3"), "teşekkürden sonra nesneler sayılır")
	for id: String in tail:
		assert_false(id.begins_with("vo.ovgu"), "Bilge turunda övgü yok: %s" % id)

func test_trial_on_during_propose() -> void:
	await _start()
	for i: int in 3:
		await _win_round()
	var corner: Control = _runner.get_node("Bilge") as Control
	var ok: bool = await wait_until(func() -> bool: return _fake.said.has(BEN), 6.0)
	assert_true(ok)
	assert_true(bool(corner.call("is_trial")), "hamle sırasında deneme görünümü açık")
	assert_true(_runner.current_game().runner_hold, "hamle sırasında girdi tutulur")

func test_no_bilge_when_earlier_round_had_two_wrongs() -> void:
	await _start()
	var g: MiniGame = _runner.current_game()
	await _tap(g, _wrong_index(g))
	await _feedback_done()
	await _tap(g, _wrong_index(g))
	await _feedback_done()
	await _tap(g, _correct_index(g))
	await _until_round_after(0)
	for i: int in 3:
		await _win_round()
	await _until_done()
	assert_eq(_bilge_lines().size(), 0, "Bilge turu yok")
	assert_eq(int(_bilge_turns().get("count", 0)), 0, "sayaç artmaz")

func test_no_bilge_when_setting_off() -> void:
	(_save.data["settings"] as Dictionary)["bilge_turns_enabled"] = false
	await _start()
	for i: int in 4:
		await _win_round()
	await _until_done()
	assert_eq(_bilge_lines().size(), 0)

func test_no_bilge_after_daily_cap() -> void:
	_progress._profile(_pid)["bilge_turns"] = {"day": DAY, "count": 2}
	await _start()
	for i: int in 4:
		await _win_round()
	await _until_done()
	assert_eq(_bilge_lines().size(), 0, "aynı gün üçüncü durakta yok")
	assert_eq(int(_bilge_turns().get("count", 0)), 2)

func test_no_bilge_when_mastery_low() -> void:
	_set_mastery(0.5, 10)
	await _start()
	for i: int in 4:
		await _win_round()
	await _until_done()
	assert_eq(_bilge_lines().size(), 0)

func test_no_bilge_in_review() -> void:
	var p: Dictionary = _progress._profile(_pid)
	(p["nodes"] as Dictionary)[NODE] = {"best_stars": 3, "plays": 1}
	(p["outcomes"] as Dictionary)["TEST.1"] = {"mastery": 0.97, "box": 1, "due": 0, "n": 10, "adj": 0}
	await _start(true)
	assert_true(_runner.is_review())
	assert_eq(int(_runner.get("_bilge_index")), -1, "tekrarda Bilge turu seçilmez")
	for i: int in _runner.round_count():
		await _win_round()
	await _until_done()
	assert_eq(_bilge_lines().size(), 0)

func test_retry_entry_never_bilge() -> void:
	var g: MiniGame = await _play_to_bilge_round()
	await _until_child_turn(g)
	var rd: Dictionary = (_db.node(NODE)["rounds"] as Array)[3]
	assert_true(bool(_runner.call("_bilge_eligible", {"index": 3, "round": rd, "retry": false})), "özgün tur uygun")
	assert_false(bool(_runner.call("_bilge_eligible", {"index": 3, "round": rd, "retry": true})), "yeniden sorulan tur uygun değil")

func test_one_wrong_no_retry_line_then_hint() -> void:
	var g: MiniGame = await _play_to_bilge_round()
	await _until_child_turn(g)
	var mark: int = _fake.said.size()
	var sfx_mark: int = _fake.sfx.size()
	g.call("_debug_choose", _wrong_index(g))
	assert_eq(_runner.wrong_count(), 1)
	await _feedback_done()
	var tail: Array[String] = _fake.said.slice(mark)
	assert_true(tail.has(BAKALIM), "'Birlikte bakalım' çalar: %s" % str(tail))
	for id: String in tail:
		assert_false(id.begins_with("vo.genel.tekrar_dene"), "'tekrar dene' çalmaz")
	assert_false(_fake.sfx.slice(sfx_mark).has("sfx.wrong"), "yanlış sesi yok")
	assert_false(g.runner_hold, "ipucundan sonra girdi bırakılır")
	await _tap(g, _correct_index(g))
	await _until_done()
	assert_eq(int(_done_summary.get("stars", 0)), 3, "Bilge turundaki yanlış yıldızdan düşmez")
	var results: Array = _runner.get("_results")
	assert_eq((results[3] as RoundResult).wrong, 1)
	assert_true((results[3] as RoundResult).bilge)
	assert_true(_bilge_lines().has("vo.bilge.deneme.hay_aksi.1"), "yardımsız düzeltmede teşekkür")

func test_two_wrongs_solve_without_requeue() -> void:
	var g: MiniGame = await _play_to_bilge_round()
	await _until_child_turn(g)
	var before: int = _runner.round_count()
	g.call("_debug_choose", _wrong_index(g))
	await _feedback_done()
	await _tap(g, _wrong_index(g))
	assert_eq(_runner.wrong_count(), 2)
	await _until_done()
	assert_true(_fake.said.has("vo.genel.cozum"), "çözüm satırı")
	assert_eq(_runner.round_count(), before, "kuyruk uzamaz")
	assert_false(_fake.said.has("vo.genel.sonra_tekrar"))
	for id: String in _bilge_lines():
		assert_false(id.begins_with("vo.bilge.deneme.hay_aksi"), "yardımlı turda teşekkür yok")
	assert_eq(int(_done_summary.get("stars", 0)), 3, "diğer turlar hatasız: 3 yıldız")
	var results: Array = _runner.get("_results")
	assert_eq(results.size(), 4)
	var r: RoundResult = results[3] as RoundResult
	assert_true(r.bilge)
	assert_true(r.helped)
	assert_eq(r.wrong, 2)

func test_home_during_propose_saves_mastery_and_ends_trial() -> void:
	await _start()
	for i: int in 3:
		await _win_round()
	var corner: Control = _runner.get_node("Bilge") as Control
	var ok: bool = await wait_until(func() -> bool: return bool(corner.call("is_trial")), 6.0)
	assert_true(ok, "hamle başladı")
	var before: Dictionary = _progress.outcome_record(_pid, "TEST.1")
	_runner.get_node("TopBar/HomeButton").emit_signal("pressed")
	assert_eq(_homes, 1)
	assert_false(bool(corner.call("is_trial")), "deneme görünümü kapanır")
	var after: Dictionary = _progress.outcome_record(_pid, "TEST.1")
	assert_eq(int(after.get("n", 0)), int(before.get("n", 0)) + 3, "oynanan üç tur ustalığa işlenir")
	await wait_seconds(2.0)
	assert_eq(_done_summary.size(), 0, "ders bitmiş sayılmaz")
	assert_false(bool(corner.call("is_trial")))
