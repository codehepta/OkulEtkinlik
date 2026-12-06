extends GutTest
## M3 Görev 3: MiniGame Bilge kipi kancaları, Bilge işareti ve BilgeCorner deneme görünümü.

const FakeServices: GDScript = preload("res://tests/helpers/fake_services.gd")

## Tek doğru düğmeli yalancı şablon.
class FakeGame:
	extends MiniGame
	var btn: Button = null
	var proposed: int = 0
	var explained: int = 0

	func _ready() -> void:
		btn = Button.new()
		btn.size = Vector2(200, 120)
		add_child(btn)

	func start(c: RoundContext) -> void:
		_init_round(1, c)

	func tap_correct() -> void:
		_submit_answer(true, true)

	func tap_wrong() -> void:
		_submit_answer(false, true)

	func supports_bilge() -> bool:
		return true

	func bilge_propose() -> void:
		proposed += 1

	func bilge_explain() -> void:
		explained += 1

var _fake: Node = null
var _save_reduce: Variant = null

func before_each() -> void:
	_fake = FakeServices.new()
	add_child_autofree(_fake)
	var s: Variant = SaveService.data.get("settings", {})
	_save_reduce = (s as Dictionary).get("reduce_motion", false) if s is Dictionary else false

func after_each() -> void:
	_set_reduce(bool(_save_reduce))

func _set_reduce(on: bool) -> void:
	if not SaveService.data.has("settings") or not (SaveService.data["settings"] is Dictionary):
		SaveService.data["settings"] = {}
	(SaveService.data["settings"] as Dictionary)["reduce_motion"] = on

func _game() -> FakeGame:
	var g: FakeGame = FakeGame.new()
	g.narrator = _fake
	g.audio = _fake
	add_child_autofree(g)
	g.start(RoundContext.new())
	return g

func test_defaults_are_inert() -> void:
	var g: MiniGame = MiniGame.new()
	add_child_autofree(g)
	assert_false(g.bilge_mode)
	assert_false(g.supports_bilge())
	await g.bilge_propose()
	await g.bilge_explain()
	assert_eq(g.attempts, 0)

func test_bilge_mode_correct_no_praise_no_auto_finished() -> void:
	var g: FakeGame = _game()
	g.bilge_mode = true
	watch_signals(g)
	g.tap_correct()
	await wait_seconds(1.1)
	assert_eq(g.last_praise_id, "")
	assert_signal_not_emitted(g, "finished")
	assert_signal_emitted(g, "answered")
	assert_false(_fake.said.any(func(s: String) -> bool: return s.begins_with("praise")))

func test_bilge_finish_emits_once() -> void:
	var g: FakeGame = _game()
	g.bilge_mode = true
	watch_signals(g)
	g.tap_correct()
	await wait_seconds(1.0)
	g.bilge_finish()
	g.bilge_finish()
	assert_signal_emit_count(g, "finished", 1)

func test_normal_mode_unchanged() -> void:
	var g: FakeGame = _game()
	watch_signals(g)
	g.tap_correct()
	await wait_seconds(1.1)
	assert_signal_emit_count(g, "finished", 1)
	assert_eq(g.attempts, 1)
	assert_eq(g.wrong_count, 0)

func test_bilge_mode_wrong_path_unchanged() -> void:
	var g: FakeGame = _game()
	g.bilge_mode = true
	g.tap_wrong()
	assert_eq(g.wrong_count, 1)
	assert_true(g.input_locked)
	await wait_seconds(0.8)
	assert_false(g.input_locked)

func test_bilge_mark_added_and_ignores_mouse() -> void:
	_set_reduce(true)
	var g: FakeGame = _game()
	var mark: Control = g._bilge_mark(g.btn)
	assert_not_null(mark)
	assert_eq(mark.get_parent(), g.btn)
	assert_eq(mark.mouse_filter, Control.MOUSE_FILTER_IGNORE)
	assert_eq(mark.position, Vector2.ZERO, "hareket azaltılmışken anında yerinde")

func test_bilge_mark_animates_to_rest() -> void:
	_set_reduce(false)
	var g: FakeGame = _game()
	var mark: Control = g._bilge_mark(g.btn)
	assert_lt(mark.position.y, 0.0, "yukarıdan başlar")
	var peak: float = 0.0
	var t: float = 0.0
	while t < MotivationConfig.BILGE_SLOW_STEP_S + 0.6:
		await wait_process_frames(1)
		t += get_process_delta_time()
		peak = minf(peak, mark.position.y)
		if t < MotivationConfig.BILGE_SLOW_STEP_S * 0.5:
			assert_lt(mark.position.y, 0.0)
	assert_lt(peak, -5.0, "zıplama oynar")
	assert_almost_eq(mark.position.y, 0.0, 1.0)

func test_bilge_mark_null_safe() -> void:
	var g: FakeGame = _game()
	assert_null(g._bilge_mark(null))

func _corner() -> Control:
	var holder: Control = Control.new()
	holder.size = Vector2(1920, 1080)
	add_child_autofree(holder)
	var c: Control = load("res://scenes/components/bilge_corner.gd").new()
	c.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	c.anchor_top = 1.0
	c.offset_left = 16.0
	c.offset_top = -356.0
	c.offset_right = 266.0
	c.offset_bottom = -12.0
	holder.add_child(c)
	return c

func test_trial_reduced_motion_instant() -> void:
	_set_reduce(true)
	var c: Control = _corner()
	await wait_process_frames(1)
	var start_pos: Vector2 = c.global_position
	c.set_trial(true)
	assert_true(c.is_trial())
	assert_true(c.has_node("BilgeBoard"))
	assert_true((c.get_node("BilgeBoard") as Control).visible)
	assert_eq(c.current_pose(), "thinking")
	assert_ne(c.global_position, start_pos)
	assert_between(c.global_position.x, 24.0, 300.0)
	assert_almost_eq(c.global_position.y + c.size.y / 2.0, 540.0, 2.0)
	var b: Control = c.get_node("BilgeBoard")
	assert_lte(b.size.x, 220.0)
	assert_lte(b.size.y, 160.0)
	assert_lte(b.get_global_rect().end.x, 300.0)
	assert_gte(b.get_global_rect().position.x, 24.0)
	c.set_trial(false)
	assert_false(c.is_trial())
	assert_false(c.has_node("BilgeBoard"))
	assert_eq(c.current_pose(), "")
	assert_eq(c.global_position, start_pos)

func test_trial_animated_reaches_target() -> void:
	_set_reduce(false)
	var c: Control = _corner()
	await wait_process_frames(1)
	c.set_trial(true)
	await wait_seconds(1.0)
	assert_almost_eq(c.global_position.y + c.size.y / 2.0, 540.0, 2.0)
	c.set_trial(false)
	await wait_seconds(1.0)
	assert_almost_eq(c.global_position.y, 1080.0 - 356.0, 2.0)
