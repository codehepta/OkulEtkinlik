extends "res://tests/helpers/template_harness.gd"
## Bilge'nin canlı tepkileri, hareketsiz doğru işareti ve doğru sesinin perdesi (R11).

func _plain_game(round_index: int) -> MiniGame:
	var g: MiniGame = MiniGame.new()
	g.narrator = fake
	g.audio = fake
	add_child_autofree(g)
	var ctx: RoundContext = RoundContext.new()
	ctx.rng.seed = 7
	ctx.template_id = "trace"
	ctx.subject = "matematik"
	ctx.round_index = round_index
	g._init_round(1, ctx)
	return g

func test_mark_correct_adds_static_check() -> void:
	var g: MiniGame = _plain_game(0)
	var tile: Control = Control.new()
	tile.custom_minimum_size = Vector2(150, 150)
	tile.size = Vector2(150, 150)
	g.add_child(tile)
	g._mark_correct(tile)
	var marks: Array[Node] = tile.get_children().filter(func(n: Node) -> bool: return n is TextureRect)
	assert_eq(marks.size(), 1)
	var m: TextureRect = marks[0] as TextureRect
	assert_true(m.custom_minimum_size.x >= 96.0 and m.custom_minimum_size.y >= 96.0)
	assert_eq(m.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_eq(m.texture, AssetRegistry.texture("ui.check"))

func test_mark_correct_reduce_motion_has_no_particles() -> void:
	SaveService.data["settings"]["reduce_motion"] = true
	var g: MiniGame = _plain_game(0)
	var tile: Control = Control.new()
	g.add_child(tile)
	g._mark_correct(tile)
	SaveService.data["settings"]["reduce_motion"] = false
	assert_eq(tile.get_children().filter(func(n: Node) -> bool: return n is CPUParticles2D).size(), 0)

func test_mark_correct_particles_one_shot_when_motion_on() -> void:
	SaveService.data["settings"]["reduce_motion"] = false
	var g: MiniGame = _plain_game(0)
	var tile: Control = Control.new()
	g.add_child(tile)
	g._mark_correct(tile)
	var ps: Array = tile.get_children().filter(func(n: Node) -> bool: return n is CPUParticles2D)
	assert_eq(ps.size(), 1)
	var p: CPUParticles2D = ps[0] as CPUParticles2D
	assert_true(p.one_shot)
	assert_true(p.lifetime <= 0.4)

func test_pitch_not_rising_with_streak() -> void:
	var pitches: Array[float] = []
	for i: int in 6:
		var g: MiniGame = _plain_game(i)
		g._submit_answer(true)
	pitches = fake.sfx_pitches
	assert_eq(pitches.size(), 6)
	assert_eq(pitches, [1.0, 1.06, 0.95, 1.0, 1.06, 0.95] as Array[float])

# --- Ders ekranı: Bilge pozları ---

const RUNNER_SCENE: String = "res://scenes/ui/lesson_runner.tscn"
const ROOT: String = "res://tests/fixtures/lesson"
const SAVE_DIR: String = "user://bilge_reactions_test"
const N1: String = "g1.matematik.u01.n01"

## Bilge yerine geçen casus: poz çağrılarını kaydeder.
class SpyBilge:
	extends Control
	var poses: Array[String] = []
	var cheers: int = 0
	func set_pose(pose: String, _seconds: float) -> void:
		poses.append(pose)
	func cheer() -> void:
		cheers += 1
	func set_talking(_on: bool) -> void:
		pass
	func has_figure() -> bool:
		return true
	func is_talking() -> bool:
		return false

var _save: Node = null
var _db: Node = null
var _progress: Node = null
var _timer: Node = null
var _runner: Control = null
var _spy: SpyBilge = null
var _pid: String = ""

func _lesson_setup() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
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

func _lesson_cleanup() -> void:
	for f: String in DirAccess.get_files_at(SAVE_DIR):
		DirAccess.remove_absolute(SAVE_DIR.path_join(f))
	_progress.free()
	_db.free()
	_save.free()

func _start() -> void:
	_lesson_setup()
	var scene: PackedScene = load(RUNNER_SCENE) as PackedScene
	_runner = scene.instantiate() as Control
	_runner.narrator = fake
	_runner.audio = fake
	_runner.progress = _progress
	_runner.content = _db
	_runner.session_timer = _timer
	_runner.step_delay = 0.0
	add_child_autofree(_runner)
	_spy = SpyBilge.new()
	_runner.add_child(_spy)
	_runner._bilge = _spy
	_runner.start(_pid, N1, 7)
	await wait_until(func() -> bool: return _runner.current_game() != null, 6.0)

func _feedback_done() -> void:
	await wait_until(func() -> bool: return not _runner.is_feedback_busy(), 6.0)

func test_intro_waves() -> void:
	await _start()
	assert_eq(_spy.poses[0], "wave")
	_lesson_cleanup()

func test_correct_answer_sets_cheer_or_happy() -> void:
	await _start()
	var idx: int = _runner.current_round_index()
	_runner.current_game().call("_debug_choose", 1)
	await wait_until(func() -> bool: return _runner.current_round_index() != idx, 6.0)
	assert_eq(_spy.cheers, 1, "cheer() korunur")
	assert_eq(_spy.poses.back(), "cheer", "tur 0 çift: cheer")
	idx = _runner.current_round_index()
	_runner.current_game().call("_debug_choose", 1)
	await wait_until(func() -> bool: return _runner.current_round_index() != idx, 6.0)
	assert_eq(_spy.poses.back(), "happy", "tur 1 tek: happy")
	_lesson_cleanup()

func test_wrong_sets_thinking_then_hint_points() -> void:
	await _start()
	await wait_process_frames(3)
	_runner.current_game().answered.emit(false)
	await wait_process_frames(1)
	await _feedback_done()
	assert_true(_spy.poses.has("thinking"))
	assert_false(_spy.poses.has("point_right"))
	_runner.current_game().answered.emit(false)
	await wait_process_frames(1)
	await _feedback_done()
	assert_true(_spy.poses.has("point_right"))
	_lesson_cleanup()
