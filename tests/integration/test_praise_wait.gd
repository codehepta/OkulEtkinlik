extends GutTest
## R3: Bilgilendirici övgü kesilmez. Runner sonraki satırı (sonraki turun yönergesi ya da
## "sonra tekrar") övgü bitene kadar bekletir; bekleme MotivationConfig.PRAISE_WAIT_MAX_S ile
## sınırlıdır. Sözsüz turda beklenmez.

const RUNNER_SCENE: String = "res://scenes/ui/lesson_runner.tscn"
const ROOT: String = "res://tests/fixtures/lesson"
const SAVE_DIR: String = "user://praise_wait_test"
const N1: String = "g1.matematik.u01.n01"
const PRAISE_S: float = 2.5

## Gerçek anlatıcı gibi davranan sahte (test_first_wrong_flow.gd'deki desen): satırlar verilen
## sürede biter, yeni satır öncekini sessizce keser (kesilen `cut`a yazılır), interrupt()
## kesilen satır için line_finished yayar. Süre satır kimliğine ya da önekine göre verilir.
class TimedFake:
	extends "res://tests/helpers/fake_services.gd"
	var delays: Dictionary = {}
	## Önek -> süre (sn); kimliği `delays`ta olmayan satırlar için.
	var prefix_delays: Dictionary = {}
	## Bitmeden başka satırla kesilen satırlar.
	var cut: Array[String] = []
	## Satır kimliği -> başlama anı (ms).
	var started_ms: Dictionary = {}
	var _speaking: String = ""
	var _token: int = 0

	func _delay(id: String) -> float:
		if delays.has(id):
			return float(delays[id])
		for p: String in prefix_delays:
			if id.begins_with(p):
				return float(prefix_delays[p])
		return 0.0

	func say(id: String) -> void:
		if _speaking != "":
			cut.append(_speaking)
		said.append(id)
		started_ms[id] = Time.get_ticks_msec()
		_token += 1
		var token: int = _token
		_speaking = id
		var d: float = _delay(id)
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

func _start() -> MiniGame:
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
	_runner.start(_pid, N1, 7)
	await wait_until(func() -> bool: return _runner.current_game() != null, 6.0)
	await wait_until(func() -> bool: return _fake.said.has("fx.vo.n01.r01") and not _fake.is_speaking("fx.vo.n01.r01"), 3.0)
	await wait_process_frames(2)
	return _runner.current_game()

func _praise_lines() -> Array[String]:
	var out: Array[String] = []
	for l: String in _fake.said:
		if l.begins_with("vo.ovgu.") or l.begins_with("vo.genel.aferin_"):
			out.append(l)
	return out

func _correct(g: MiniGame) -> void:
	g.call("_debug_choose", int(g.call("_debug_correct_index")))

func test_next_instruction_waits_for_praise() -> void:
	_fake.prefix_delays["vo.ovgu."] = PRAISE_S
	var g: MiniGame = await _start()
	_correct(g)
	var praise: Array[String] = _praise_lines()
	assert_eq(praise.size(), 1, "ilk turda övgü söylenir: %s" % str(_fake.said))
	var ok: bool = await wait_until(func() -> bool: return _fake.said.has("fx.vo.n01.r02"), 8.0)
	assert_true(ok, "sonraki tur başlar")
	var gap_ms: int = int(_fake.started_ms["fx.vo.n01.r02"]) - int(_fake.started_ms[praise[0]])
	assert_gte(gap_ms, int(PRAISE_S * 1000.0) - 50, "yönerge övgü bitince başlar (%d ms)" % gap_ms)
	assert_false(_fake.cut.has(praise[0]), "övgü kesilmez")
	assert_eq(_fake.interrupts, 0)

func test_praise_wait_is_capped() -> void:
	_fake.prefix_delays["vo.ovgu."] = MotivationConfig.PRAISE_WAIT_MAX_S + 4.0
	var g: MiniGame = await _start()
	_correct(g)
	var praise: Array[String] = _praise_lines()
	var ok: bool = await wait_until(func() -> bool: return _fake.said.has("fx.vo.n01.r02"), MotivationConfig.PRAISE_WAIT_MAX_S + 3.0)
	assert_true(ok, "üst sınırdan sonra yine devam edilir")
	var gap_ms: int = int(_fake.started_ms["fx.vo.n01.r02"]) - int(_fake.started_ms[praise[0]])
	assert_lt(gap_ms, int((MotivationConfig.PRAISE_WAIT_MAX_S + 2.0) * 1000.0), "en çok üst sınır kadar beklenir")

func test_silent_round_does_not_wait() -> void:
	_fake.prefix_delays["vo.ovgu."] = 0.3
	var g: MiniGame = await _start()
	_correct(g)
	await wait_until(func() -> bool: return _fake.said.has("fx.vo.n01.r02") and not _fake.is_speaking("fx.vo.n01.r02"), 6.0)
	await wait_process_frames(2)
	g = _runner.current_game()
	_correct(g)
	await wait_until(func() -> bool: return _fake.said.has("fx.vo.n01.r03") and not _fake.is_speaking("fx.vo.n01.r03"), 6.0)
	await wait_process_frames(2)
	# Üçüncü tur sözsüz (SILENT_PRAISE_EVERY): övgü yok, bitiş hemen gelir.
	g = _runner.current_game()
	var before: int = _praise_lines().size()
	var t0: int = Time.get_ticks_msec()
	_correct(g)
	var ok: bool = await wait_until(func() -> bool: return _done_summary.size() > 0, 6.0)
	assert_true(ok)
	assert_eq(_praise_lines().size(), before, "sözsüz tur")
	assert_lt(Time.get_ticks_msec() - t0, 2000, "övgü yokken beklenmez")

func test_birlikte_bulduk_not_cut_by_sonra_tekrar() -> void:
	_fake.prefix_delays["vo.ovgu."] = PRAISE_S
	var g: MiniGame = await _start()
	# Şablonun yanlış kilidi beklenmeden üç yanlış (test_break_flow.gd'deki gibi).
	for i: int in 3:
		g.answered.emit(false)
		await wait_process_frames(1)
		await wait_until(func() -> bool: return not _runner.is_feedback_busy(), 6.0)
	var ok: bool = await wait_until(func() -> bool: return _fake.said.has("vo.genel.sonra_tekrar"), 8.0)
	assert_true(ok, "sonra tekrar satırı gelir: %s" % str(_fake.said))
	assert_true(_fake.said.has("vo.ovgu.birlikte"), "yardımlı tur: Birlikte bulduk")
	assert_lt(_fake.said.find("vo.ovgu.birlikte"), _fake.said.find("vo.genel.sonra_tekrar"))
	assert_false(_fake.cut.has("vo.ovgu.birlikte"), "Birlikte bulduk kesilmez")
	var gap_ms: int = int(_fake.started_ms["vo.genel.sonra_tekrar"]) - int(_fake.started_ms["vo.ovgu.birlikte"])
	assert_gte(gap_ms, int(PRAISE_S * 1000.0) - 50, "sonra tekrar övgü bitince başlar (%d ms)" % gap_ms)
