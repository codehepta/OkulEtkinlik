extends GutTest
## R1 ilk yanlış akışı: "tekrar dene" kesilmez; 1. sınıfta yönerge + hedef uyaran yeniden çalar,
## sonra bırakılır; 2.–3. sınıfta yönerge başlar, 1 sn sonra bırakılır ve cevap ya da sürükleme
## başlangıcı yönergeyi keser. Tekrar dinle her zaman turun yönergesini çalar.

const FakeServices: GDScript = preload("res://tests/helpers/fake_services.gd")
const RUNNER_SCENE: String = "res://scenes/ui/lesson_runner.tscn"
const ROOT: String = "res://tests/fixtures/lesson_first_wrong"
const SAVE_DIR: String = "user://first_wrong_flow_test"
const G1_LISTEN: String = "g1.matematik.u01.n01"
const G2_COUNT: String = "g2.matematik.u01.n01"
const G2_DRAG: String = "g2.matematik.u01.n02"
const G1_VOICE: String = "fx.vo.g1.listen"
const G1_TARGET: String = "fx.vo.word.elma"
const G2_VOICE: String = "fx.vo.g2.count"
const G2_DRAG_VOICE: String = "fx.vo.g2.drag"
## Uzun okunan yönerge: bırakma anında hâlâ çalıyor olsun.
const LONG_LINE_S: float = 4.0

## Gerçek anlatıcı gibi davranan sahte: satırlar verilen sürede biter, yeni satır öncekini
## sessizce keser (line_finished yayılmaz), interrupt() kesilen satır için line_finished yayar.
class TimedFake:
	extends "res://tests/helpers/fake_services.gd"
	## Satır kimliği -> süre (sn); listede olmayan satır bir sonraki karede biter.
	var delays: Dictionary = {}
	var _speaking: String = ""
	var _token: int = 0

	func say(id: String) -> void:
		said.append(id)
		_token += 1
		var token: int = _token
		_speaking = id
		var d: float = float(delays.get(id, 0.0))
		if d <= 0.0 or not is_inside_tree():
			_finish.call_deferred(id, token)
			return
		await get_tree().create_timer(d).timeout
		_finish(id, token)

	func _finish(id: String, token: int) -> void:
		if token != _token:
			return
		_speaking = ""
		line_finished.emit(id)

	func interrupt() -> void:
		interrupts += 1
		if _speaking == "":
			return
		var id: String = _speaking
		_speaking = ""
		_token += 1
		line_finished.emit(id)

	func is_speaking(id: String) -> bool:
		return _speaking != "" and _speaking == id

var _fake: TimedFake = null
var _save: Node = null
var _db: Node = null
var _progress: Node = null
var _timer: Node = null
var _runner: Control = null
var _pid: String = ""
var _done_summary: Dictionary = {}

func before_each() -> void:
	_done_summary = {}
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	_fake = TimedFake.new()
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
	_pid = _progress.create_profile("av.kedi", "Test", 1)
	_timer = load("res://autoload/session_timer.gd").new()
	_timer.save = _save
	add_child_autofree(_timer)

func after_each() -> void:
	for f: String in DirAccess.get_files_at(SAVE_DIR):
		DirAccess.remove_absolute(SAVE_DIR.path_join(f))
	_progress.free()
	_db.free()
	_save.free()

## Dersi (node_id boşsa matematik Tekrar Bulutu'nu) başlatır ve turun ilk yönergesi bitene
## kadar bekler.
func _start(node_id: String, voice: String) -> MiniGame:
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
	add_child_autofree(_runner)
	if node_id == "":
		_runner.start_review(_pid, "matematik", 7)
	else:
		_runner.start(_pid, node_id, 7)
	await wait_until(func() -> bool: return _runner.current_game() != null, 6.0)
	await wait_until(func() -> bool: return _fake.said.has(voice) and not _fake.is_speaking(voice), 3.0)
	await wait_process_frames(2)
	return _runner.current_game()

func _wrong_index(g: MiniGame) -> int:
	return (int(g.call("_debug_correct_index")) + 1) % 3

func _feedback_done() -> void:
	var ok: bool = await wait_until(func() -> bool: return not _runner.is_feedback_busy(), 6.0)
	assert_true(ok, "geri bildirim bitmeli")

## 2. sınıfta ilk yanlış: uzun yönerge başlar; bırakılana kadar beklenir.
func _first_wrong_g2(g: MiniGame, voice: String) -> void:
	_fake.delays[voice] = LONG_LINE_S
	g.call("_debug_choose", _wrong_index(g))
	assert_eq(_runner.wrong_count(), 1)
	await _feedback_done()

func test_grade1_replays_stimulus() -> void:
	var g: MiniGame = await _start(G1_LISTEN, G1_VOICE)
	assert_eq(_fake.said.count(G1_TARGET), 1, "kurulumda hedef ses bir kez")
	_fake.delays[G1_TARGET] = 0.6
	var mark: int = _fake.said.size()
	g.call("_debug_choose", _wrong_index(g))
	assert_true(_fake.sfx.has("sfx.wrong"))
	var replayed: bool = await wait_until(func() -> bool: return _fake.said.count(G1_TARGET) == 2, 3.0)
	assert_true(replayed, "hedef ses yeniden çalar")
	assert_true(_runner.is_feedback_busy(), "hedef ses bitene kadar tutulur")
	assert_true(g.runner_hold)
	await _feedback_done()
	assert_false(g.runner_hold, "bütün satırlar bitince bırakılır")
	var tail: Array[String] = _fake.said.slice(mark)
	assert_eq(tail.size(), 3, str(tail))
	assert_true(tail[0].begins_with("vo.genel.tekrar_dene_"), "önce tekrar dene")
	assert_eq(tail[1], G1_VOICE, "sonra yönerge")
	assert_eq(tail[2], G1_TARGET, "sonra hedef uyaran")
	assert_eq(_fake.interrupts, 0, "1. sınıfta hiçbir satır kesilmez")

func test_grade2_release_after_one_second() -> void:
	var g: MiniGame = await _start(G2_COUNT, G2_VOICE)
	_fake.delays[G2_VOICE] = LONG_LINE_S
	g.call("_debug_choose", _wrong_index(g))
	var t0: int = Time.get_ticks_msec()
	await wait_seconds(0.5)
	assert_true(_runner.is_feedback_busy(), "0,5 sn'de hâlâ tutulur")
	assert_true(g.runner_hold)
	assert_true(_fake.is_speaking(G2_VOICE), "yönerge başladı")
	await _feedback_done()
	var elapsed: float = float(Time.get_ticks_msec() - t0) / 1000.0
	assert_gte(elapsed, 0.9, "yaklaşık 1 sn sonra bırakılır")
	assert_lt(elapsed, 2.5, "yönergenin bitmesi beklenmez")
	assert_false(g.runner_hold)
	assert_true(_fake.is_speaking(G2_VOICE), "bırakıldığında yönerge sürüyor")
	assert_eq(_fake.interrupts, 0, "kendiliğinden kesilmez")

func test_answer_during_instruction_interrupts() -> void:
	var g: MiniGame = await _start(G2_COUNT, G2_VOICE)
	await _first_wrong_g2(g, G2_VOICE)
	assert_true(_fake.is_speaking(G2_VOICE))
	g.call("_debug_choose", _wrong_index(g))
	assert_eq(_fake.interrupts, 1, "yanlış dokunuş yönergeyi keser")
	assert_eq(_runner.wrong_count(), 2, "kesen dokunuş cevap sayılır")
	var hinted: bool = await wait_until(func() -> bool: return _fake.said.has("vo.genel.ipucu"), 3.0)
	assert_true(hinted, "ikinci yanlış ipucunu getirir")

func test_correct_answer_during_instruction_interrupts_and_finishes() -> void:
	var g: MiniGame = await _start(G2_COUNT, G2_VOICE)
	await _first_wrong_g2(g, G2_VOICE)
	g.call("_debug_choose", int(g.call("_debug_correct_index")))
	assert_eq(_fake.interrupts, 1, "doğru dokunuş da yönergeyi keser")
	var done: bool = await wait_until(func() -> bool: return _done_summary.size() > 0, 6.0)
	assert_true(done, "doğru cevap normal işlenir, tur biter")

func test_drag_start_interrupts() -> void:
	var g: MiniGame = await _start(G2_DRAG, G2_DRAG_VOICE)
	_fake.delays[G2_DRAG_VOICE] = LONG_LINE_S
	var right: int = int(g.call("_slot_of", 0))
	g.call("_drop", 0, (right + 1) % 2)
	assert_eq(_runner.wrong_count(), 1)
	await _feedback_done()
	assert_true(_fake.is_speaking(G2_DRAG_VOICE))
	var press: InputEventMouseButton = InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	g.call("_on_left_input", press, 1)
	assert_eq(_fake.interrupts, 1, "sürükleme başlangıcı yönergeyi keser")
	assert_eq(_runner.wrong_count(), 1, "sürükleme başlangıcı cevap değildir")

func test_no_interrupt_after_instruction_finished() -> void:
	var g: MiniGame = await _start(G2_COUNT, G2_VOICE)
	_fake.delays[G2_VOICE] = 0.3
	g.call("_debug_choose", _wrong_index(g))
	await _feedback_done()
	assert_false(_fake.is_speaking(G2_VOICE))
	g.call("_debug_choose", _wrong_index(g))
	assert_eq(_fake.interrupts, 0, "biten yönerge için kesme çağrılmaz")

func test_rapid_taps_do_not_skip_hint() -> void:
	var g: MiniGame = await _start(G2_COUNT, G2_VOICE)
	_fake.delays[G2_VOICE] = LONG_LINE_S
	var wrong: int = _wrong_index(g)
	g.call("_debug_choose", wrong)
	for i: int in 5:
		await wait_seconds(0.08)
		g.call("_debug_choose", wrong)
		g.answered.emit(false)
	assert_eq(_runner.wrong_count(), 1, "hızlı dokunuşlar ikinci yanlış sayılmaz")
	assert_false(_fake.said.has("vo.genel.ipucu"), "ipucu adımı atlanmaz")
	assert_eq(_fake.interrupts, 0, "tutma sırasında yönerge kesilmez")

func test_replay_button_plays_round_voice_after_feedback() -> void:
	var g: MiniGame = await _start(G1_LISTEN, G1_VOICE)
	assert_eq(_fake.replay_line, G1_VOICE, "tur başında tekrar dinle yönergeyi çalar")
	g.call("_debug_choose", _wrong_index(g))
	await _feedback_done()
	assert_eq(_fake.said[_fake.said.size() - 1], G1_TARGET, "son satır hedef ses")
	assert_eq(_fake.replay_line, G1_VOICE, "geri bildirimden sonra da yönerge")
	var before: int = _fake.replays
	(_runner.get_node("TopBar/ReplayButton") as Button).pressed.emit()
	assert_eq(_fake.replays, before + 1, "düğme dersin anlatıcısına gider")

## Tekrar Bulutu'nda düğüm kimliği yok: sınıf profilden gelir (2. sınıf akışı).
func test_review_uses_profile_grade() -> void:
	_pid = _progress.create_profile("av.kedi", "Test2", 2)
	var p: Dictionary = _progress._profile(_pid)
	(p["nodes"] as Dictionary)[G2_COUNT] = {"best_stars": 3}
	(p["outcomes"] as Dictionary)["TEST.1"] = {"mastery": 0.5, "box": 1, "due": 0, "n": 1, "adj": 0}
	var g: MiniGame = await _start("", G2_VOICE)
	assert_true(_runner.is_review())
	assert_eq(g.ctx.grade, 2, "tur bağlamı profilin sınıfını taşır")
	_fake.delays[G2_VOICE] = LONG_LINE_S
	g.call("_debug_choose", _wrong_index(g))
	var t0: int = Time.get_ticks_msec()
	await _feedback_done()
	var elapsed: float = float(Time.get_ticks_msec() - t0) / 1000.0
	assert_lt(elapsed, 2.5, "yönerge bitmeden yaklaşık 1 sn sonra bırakılır")
	assert_true(_fake.is_speaking(G2_VOICE), "bırakıldığında yönerge sürüyor")
	g.call("_debug_choose", _wrong_index(g))
	assert_eq(_fake.interrupts, 1, "yönerge kesilebilir")
