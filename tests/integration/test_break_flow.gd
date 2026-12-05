extends GutTest
## Süre ön uyarısı ve yumuşak kapanış (R6, S12-A): uyarılan durak, son soru, dinlenme simgesi,
## sonuçtan yumuşak oturum sonu, son turda dolan süre, harita/albüm/ağaç ev satırı.

const FakeServices: GDScript = preload("res://tests/helpers/fake_services.gd")
const RUNNER_SCENE: String = "res://scenes/ui/lesson_runner.tscn"
const ROOT: String = "res://tests/fixtures/lesson"
const STICKERS: String = "res://tests/fixtures/stickers.json"
const SAVE_DIR: String = "user://break_flow_test"
const N1: String = "g1.matematik.u01.n01"
const N2: String = "g1.matematik.u01.n02"
const LIMIT_MIN: int = 10

var _fake: Node = null
var _save: Node = null
var _db: Node = null
var _progress: Node = null
var _timer: Node = null
var _app: Node = null
var _root: Node = null
var _runner: Control = null
var _pid: String = ""
var _done_summary: Dictionary = {}

func before_each() -> void:
	_done_summary = {}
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
	_timer = load("res://autoload/session_timer.gd").new()
	_timer.save = _save
	add_child_autofree(_timer)
	# Gerçek zamanla sayılmasın: süre testte elle ayarlanır.
	_timer.set_process(false)
	_root = Node.new()
	add_child_autofree(_root)
	_app = load("res://autoload/app_state.gd").new()
	_app.progress = _progress
	_app.session_timer = _timer
	_app.narrator = _fake
	_app.audio = _fake
	_app.save = _save
	_app.content = _db
	_app.scene_root = _root
	_app.stickers_path = STICKERS
	_app.anim_scale = 0.0

func after_each() -> void:
	for f: String in DirAccess.get_files_at(SAVE_DIR):
		DirAccess.remove_absolute(SAVE_DIR.path_join(f))
	_app.free()
	_progress.free()
	_db.free()
	_save.free()

## Günlük sınır 10 dk; kalan süre `remaining` sn olacak şekilde kullanım yazılır.
func _set_remaining(remaining: int) -> void:
	_save.data["settings"]["daily_limit_min"] = LIMIT_MIN
	var usage: Dictionary = _save.data["usage"]
	usage["day"] = _timer.effective_day()
	usage["seconds"] = LIMIT_MIN * 60 - remaining

func _screen() -> Node:
	return _app.current_scene()

func _login(grade: int = 1) -> String:
	_pid = _progress.create_profile("avatar.kedi", "T", grade)
	_app.select_profile(_pid)
	_timer.set_process(false)
	return _pid

## Runner'ı uygulamadan bağımsız başlatır (node_id boşsa matematik Tekrar Bulutu).
func _start(node_id: String = N1) -> void:
	if _pid == "":
		_pid = _progress.create_profile("av.kedi", "Test", 1)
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
	await wait_until(func() -> bool: return _runner.current_game() != null or _done_summary.size() > 0, 6.0)

func _win_round() -> void:
	var g: MiniGame = _runner.current_game()
	var idx: int = _runner.current_round_index()
	g.call("_debug_choose", 1)
	var ok: bool = await wait_until(func() -> bool: return _runner.current_round_index() != idx or _done_summary.size() > 0, 6.0)
	assert_true(ok, "tur ilerlemeli")
	await wait_until(func() -> bool: return _runner.current_game() != null or _done_summary.size() > 0, 6.0)

func _wrong_answers(n: int) -> void:
	var g: MiniGame = _runner.current_game()
	for i: int in n:
		g.answered.emit(false)
		await wait_process_frames(1)
		await wait_until(func() -> bool: return not _runner.is_feedback_busy(), 6.0)

func _dots() -> Control:
	return _runner.get_node("TopBar/RoundDots") as Control

func _mola_lines() -> Array[String]:
	var out: Array[String] = []
	for l: String in _fake.said:
		if l.begins_with("vo.mola."):
			out.append(l)
	return out

# --- Ders: uyarılan durak ---

func test_warned_node_says_once_bu_durak_and_son_soru() -> void:
	_set_remaining(200)
	await _start()
	assert_eq(_fake.said[0], "vo.mola.once_bu_durak", "uyarı giriş satırından önce")
	assert_eq(_fake.said[1], "fx.vo.n01.intro")
	assert_true(bool(_dots().call("has_rest_marker")), "son noktada dinlenme simgesi")
	assert_false(_fake.said.has("vo.mola.son_soru"), "ilk turda son soru yok")
	await _win_round()
	await _win_round()
	await wait_until(func() -> bool: return _fake.said.has("fx.vo.n01.r03"), 3.0)
	var i_son: int = _fake.said.find("vo.mola.son_soru")
	assert_gt(i_son, _fake.said.find("fx.vo.n01.r02"), "son tur başlarken")
	assert_lt(i_son, _fake.said.find("fx.vo.n01.r03"), "son turun yönergesinden önce")
	await _win_round()
	assert_eq(_fake.said.count("vo.mola.son_soru"), 1)
	assert_eq(_fake.said.count("vo.mola.once_bu_durak"), 1)
	assert_true(bool(_done_summary.get("last_stop", false)), "özet son durak olarak işaretli")
	assert_false(bool(_done_summary.get("partial", true)))
	assert_eq(int(_done_summary.get("stars", 0)), 3, "durak normal kaydedilir")

func test_unwarned_node_has_no_mola_lines() -> void:
	_set_remaining(300)
	await _start()
	assert_eq(_fake.said[0], "fx.vo.n01.intro")
	assert_false(bool(_dots().call("has_rest_marker")))
	for i: int in 3:
		await _win_round()
	assert_eq(_mola_lines().size(), 0)
	assert_false(bool(_done_summary.get("last_stop", true)))

func test_unlimited_has_no_mola_lines() -> void:
	await _start()
	for i: int in 3:
		await _win_round()
	assert_eq(_mola_lines().size(), 0)
	assert_false(bool(_done_summary.get("last_stop", true)))

func test_son_soru_not_repeated_after_retry() -> void:
	_set_remaining(200)
	await _start()
	await _win_round()
	await _win_round()
	await wait_until(func() -> bool: return _fake.said.has("vo.mola.son_soru"), 3.0)
	await _wrong_answers(3)
	assert_eq(_runner.round_count(), 4, "son tur sona yeniden eklendi")
	await wait_until(func() -> bool: return _runner.current_round_index() == 3, 6.0)
	await wait_until(func() -> bool: return _runner.current_game() != null, 6.0)
	assert_true(bool(_dots().call("has_rest_marker")))
	assert_eq(int(_dots().call("rest_marker_index")), 3, "simge yeni son noktaya geçer")
	await _win_round()
	assert_true(_done_summary.size() > 0)
	assert_eq(_fake.said.count("vo.mola.son_soru"), 1, "yeniden eklenen turda tekrarlanmaz")

func test_review_session_is_warned_too() -> void:
	_pid = _progress.create_profile("av.kedi", "Test", 1)
	var p: Dictionary = _progress._profile(_pid)
	(p["nodes"] as Dictionary)[N1] = {"best_stars": 3}
	(p["outcomes"] as Dictionary)["TEST.1"] = {"mastery": 0.5, "box": 1, "due": 0, "n": 1, "adj": 0}
	_set_remaining(60)
	await _start("")
	assert_true(_runner.is_review())
	assert_true(_runner.round_count() > 0, "tekrar turları var")
	assert_eq(_fake.said[0], "vo.mola.once_bu_durak")

# --- Sonuç ekranı ---

func test_last_stop_continue_goes_soft_session_end() -> void:
	_login()
	_set_remaining(120)
	_app.goto("result", {"stars": 2, "new_sticker": "", "unlocked": N2, "node_id": N1, "time_up": false, "partial": false, "last_stop": true, "subject": "matematik"})
	await wait_until(func() -> bool: return _screen().is_sequence_done(), 6.0)
	assert_false(_screen().replay_button().visible, "son durakta tekrar oyna yok")
	assert_eq(_app.current_scene_name(), "result", "devam beklenir")
	_screen().continue_button().pressed.emit()
	var ok: bool = await wait_until(func() -> bool: return _app.current_scene_name() == "session_end", 6.0)
	assert_true(ok)
	assert_true(_fake.said.has("vo.mola.burada_duralim"))
	assert_true(bool(_screen().args.get("soft", false)), "yumuşak kapanış")

func test_soft_end_does_not_lock_timer() -> void:
	_login()
	_set_remaining(120)
	var used: int = _timer.used_seconds()
	_app.goto("result", {"stars": 1, "new_sticker": "", "unlocked": "", "node_id": N1, "time_up": false, "partial": false, "last_stop": true, "subject": "matematik"})
	await wait_until(func() -> bool: return _screen().is_sequence_done(), 6.0)
	_screen().continue_button().pressed.emit()
	await wait_until(func() -> bool: return _app.current_scene_name() == "session_end", 6.0)
	assert_eq(_app.current_scene_name(), "session_end")
	assert_false(_timer.is_locked(), "yumuşak kapanış kilitlemez")
	assert_eq(_timer.used_seconds(), used, "kullanılan süre değişmez")
	assert_eq(_timer.remaining_seconds(), 120)

func test_time_up_on_last_round_shows_result_then_session_end() -> void:
	_login()
	_set_remaining(500)
	_app.goto("lesson", {"node_id": N1})
	_runner = _screen() as Control
	await wait_until(func() -> bool: return _runner.current_game() != null, 6.0)
	for i: int in 2:
		var idx: int = _runner.current_round_index()
		_runner.current_game().call("_debug_choose", 1)
		await wait_until(func() -> bool: return _runner.current_round_index() != idx, 6.0)
		await wait_until(func() -> bool: return _runner.current_game() != null, 6.0)
	# Süre son turda dolar.
	_set_remaining(0)
	assert_true(_timer.is_locked())
	_timer.limit_reached.emit()
	_runner.current_game().call("_debug_choose", 1)
	var ok: bool = await wait_until(func() -> bool: return _app.current_scene_name() == "session_end", 6.0)
	assert_true(ok, "sonra oturum sonu")
	assert_true(_fake.said.has("vo.genel.yildizlar_3"), "sonuç sırası oynadı")
	assert_false(bool(_screen().args.get("soft", false)))
	assert_false(bool(_screen().args.get("saved", false)))
	assert_eq(_progress.best_stars(_pid, N1), 3)

func test_time_up_partial_goes_straight_to_saved_session_end() -> void:
	_login()
	_app.goto("result", {"stars": 0, "new_sticker": "", "unlocked": "", "node_id": N1, "time_up": true, "partial": true, "saved": true, "subject": "matematik"})
	assert_eq(_app.current_scene_name(), "session_end")
	assert_true(bool(_screen().args.get("saved", false)))
	await wait_process_frames(2)
	assert_false(_fake.said.any(func(l: String) -> bool: return l.begins_with("vo.genel.yildizlar")))

func test_time_up_partial_without_played_round_not_saved() -> void:
	_login()
	_app.goto("result", {"stars": 0, "new_sticker": "", "unlocked": "", "node_id": N1, "time_up": true, "partial": true, "saved": false, "subject": "matematik"})
	assert_eq(_app.current_scene_name(), "session_end")
	assert_false(bool(_screen().args.get("saved", true)))

## Süre durağın ortasında dolar, sayaç gerçekten kilitli: oturum sonu "Yaptıkların saklandı" der.
func test_time_up_mid_stop_with_locked_timer_says_saklandi() -> void:
	_login()
	_set_remaining(500)
	_app.goto("lesson", {"node_id": N1})
	_runner = _screen() as Control
	await wait_until(func() -> bool: return _runner.current_game() != null, 6.0)
	var idx: int = _runner.current_round_index()
	_runner.current_game().call("_debug_choose", 1)
	await wait_until(func() -> bool: return _runner.current_round_index() != idx, 6.0)
	await wait_until(func() -> bool: return _runner.current_game() != null, 6.0)
	# Süre ikinci turda (son tur değil) dolar.
	_set_remaining(0)
	assert_true(_timer.is_locked())
	_timer.limit_reached.emit()
	_runner.current_game().call("_debug_choose", 1)
	var ok: bool = await wait_until(func() -> bool: return _app.current_scene_name() == "session_end", 6.0)
	assert_true(ok, "oturum sonuna geçilir")
	assert_true(bool(_screen().args.get("saved", false)), "saved oturum sonuna ulaşır")
	ok = await wait_until(func() -> bool: return _fake.said.has("vo.oturum.anlat"), 6.0)
	assert_true(ok)
	assert_true(_fake.said.has("vo.oturum.saklandi"), "Yaptıkların saklandı")
	assert_false(_fake.said.any(func(l: String) -> bool: return l.begins_with("vo.genel.yildizlar")), "yarım durakta sonuç sırası yok")
	assert_eq(_progress.best_stars(_pid, N1), 0, "yıldız yok")

## Süre giriş sırasında dolar, hiç tur oynanmadı: "saklandı" denmez.
func test_time_up_before_any_round_does_not_say_saklandi() -> void:
	_login()
	_set_remaining(500)
	_app.goto("lesson", {"node_id": N1})
	_set_remaining(0)
	assert_true(_timer.is_locked())
	_timer.limit_reached.emit()
	var ok: bool = await wait_until(func() -> bool: return _app.current_scene_name() == "session_end", 6.0)
	assert_true(ok, "oturum sonuna geçilir")
	assert_false(bool(_screen().args.get("saved", true)))
	ok = await wait_until(func() -> bool: return _fake.said.has("vo.oturum.anlat"), 6.0)
	assert_true(ok)
	assert_false(_fake.said.has("vo.oturum.saklandi"), "oynanan tur yokken saklandı denmez")

func test_locked_result_without_final_round_still_redirected() -> void:
	_login()
	_set_remaining(0)
	_app.goto("result", {"stars": 2, "node_id": N1, "time_up": false, "subject": "matematik"})
	assert_eq(_app.current_scene_name(), "session_end")

# --- Harita, albüm, ağaç ev ---

func test_map_near_end_said_once() -> void:
	_login()
	_set_remaining(200)
	_app.goto("world_map")
	var ok: bool = await wait_until(func() -> bool: return _fake.said.has("vo.mola.birazdan"), 3.0)
	assert_true(ok)
	assert_gt(_fake.said.find("vo.mola.birazdan"), _fake.said.find("vo.genel.harita_giris"), "giriş satırından sonra")
	assert_eq(_timer.near_end_said_day, _timer.effective_day())
	_app.goto("album")
	await wait_process_frames(5)
	_app.goto("tree_house")
	await wait_process_frames(5)
	_app.goto("world_map")
	await wait_process_frames(5)
	assert_eq(_fake.said.count("vo.mola.birazdan"), 1, "gün içinde bir kez")

func test_album_and_tree_house_say_near_end() -> void:
	_login()
	_set_remaining(100)
	_app.goto("album")
	var ok: bool = await wait_until(func() -> bool: return _fake.said.has("vo.mola.birazdan"), 3.0)
	assert_true(ok, "albüm")
	_timer.near_end_said_day = -1
	_fake.said.clear()
	_app.goto("tree_house")
	ok = await wait_until(func() -> bool: return _fake.said.has("vo.mola.birazdan"), 3.0)
	assert_true(ok, "ağaç ev")

func test_map_no_near_end_with_time_left_or_unlimited() -> void:
	_login()
	_set_remaining(400)
	_app.goto("world_map")
	await wait_process_frames(5)
	_save.data["settings"]["daily_limit_min"] = 0
	_app.goto("album")
	await wait_process_frames(5)
	assert_false(_fake.said.has("vo.mola.birazdan"))
