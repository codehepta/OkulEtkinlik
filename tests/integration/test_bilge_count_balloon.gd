extends GutTest
## M3 Görev 4: say-seç ve balon şablonlarında Bilge kipi (deneme + düzeltme).

const FakeServices: GDScript = preload("res://tests/helpers/fake_services.gd")

var _fake: Node = null
var _answers: Array[bool] = []
var _results: Array[RoundResult] = []
var _save_reduce: Variant = null

func before_each() -> void:
	_answers = []
	_results = []
	_fake = FakeServices.new()
	add_child_autofree(_fake)
	var s: Variant = SaveService.data.get("settings", {})
	_save_reduce = (s as Dictionary).get("reduce_motion", false) if s is Dictionary else false
	_set_reduce(true)

func after_each() -> void:
	_set_reduce(bool(_save_reduce))

func _set_reduce(on: bool) -> void:
	if not SaveService.data.has("settings") or not (SaveService.data["settings"] is Dictionary):
		SaveService.data["settings"] = {}
	(SaveService.data["settings"] as Dictionary)["reduce_motion"] = on

func _make(id: String, params: Dictionary, diff: int = 1, bilge: bool = true) -> MiniGame:
	var scene: PackedScene = load(TemplateRegistry.SCENES[id]) as PackedScene
	var game: MiniGame = scene.instantiate() as MiniGame
	game.narrator = _fake
	game.audio = _fake
	game.bilge_mode = bilge
	add_child_autofree(game)
	var ctx: RoundContext = RoundContext.new()
	ctx.rng.seed = 7
	ctx.voice_id = "vo.test"
	ctx.outcomes = PackedStringArray(["TEST.1"])
	game.answered.connect(func(c: bool) -> void: _answers.append(c))
	game.finished.connect(func(r: RoundResult) -> void: _results.append(r))
	game.setup(params, diff, ctx)
	return game

func _count_params() -> Dictionary:
	return {"item": "item.elma", "count": 7, "choices": [6, 7, 8]}

func _marked(c: Control) -> bool:
	return c.has_node("BilgeMark")

# ---------- count_choose ----------

func test_count_supports_bilge_only_in_normal_phase() -> void:
	var g: MiniGame = _make("count_choose", _count_params())
	assert_true(g.supports_bilge())
	var e: MiniGame = _make("count_choose", {"item": "item.elma", "count": 7, "estimates": [3, 7, 20, 40]})
	assert_false(e.supports_bilge())

func test_count_propose_marks_expected_mistake_without_answer() -> void:
	var g: MiniGame = _make("count_choose", _count_params())
	await g.bilge_propose()
	var tiles: Array[Control] = g.touch_targets()
	assert_true(_marked(tiles[0]), "6 işaretli")
	assert_false(_marked(tiles[1]))
	assert_false(_marked(tiles[2]))
	assert_eq(g.attempts, 0)
	assert_eq(g.wrong_count, 0)
	assert_eq(_answers.size(), 0)
	assert_eq(_fake.said, ["vo.sayi.1", "vo.sayi.2", "vo.sayi.3", "vo.sayi.4", "vo.sayi.5", "vo.sayi.6"])
	assert_eq(_fake.sfx.size(), 0)

func test_count_propose_overcount_repeats_last() -> void:
	var g: MiniGame = _make("count_choose", {"item": "item.elma", "count": 7, "choices": [7, 8, 12]})
	await g.bilge_propose()
	assert_true(_marked(g.touch_targets()[1]), "8 işaretli")
	assert_eq(_fake.said.size(), 8)
	assert_eq(_fake.said[7], "vo.sayi.8")

func test_count_propose_no_voice_above_max() -> void:
	var g: MiniGame = _make("count_choose", {"item": "item.elma", "count": 20, "choices": [19, 20, 22]})
	await g.bilge_propose()
	assert_true(_marked(g.touch_targets()[0]))
	assert_eq(_fake.said.size(), 19)

func test_count_propose_reduced_motion_under_3s() -> void:
	var g: MiniGame = _make("count_choose", _count_params())
	var t0: int = Time.get_ticks_msec()
	await g.bilge_propose()
	assert_lt(Time.get_ticks_msec() - t0, 3000)

func test_count_correct_no_finished_then_explain_then_finish() -> void:
	var g: MiniGame = _make("count_choose", _count_params())
	await g.bilge_propose()
	_fake.said.clear()
	g._debug_choose(1)
	await wait_seconds(1.1)
	assert_eq(_answers, [true])
	assert_eq(_results.size(), 0)
	await g.bilge_explain()
	assert_eq(_fake.said.size(), 7, "bütün nesneler sayıldı")
	assert_eq(_fake.said[6], "vo.sayi.7")
	g.bilge_finish()
	assert_eq(_results.size(), 1)

func test_count_tapping_marked_is_normal_wrong() -> void:
	var g: MiniGame = _make("count_choose", _count_params())
	await g.bilge_propose()
	g._debug_choose(0)
	assert_eq(_answers, [false])
	assert_eq(g.wrong_count, 1)
	assert_true(_marked(g.touch_targets()[0]), "işaret yerinde kalır")

# ---------- balloon_pop ----------

func _balloon_params() -> Dictionary:
	return {"a": 27, "op": "+", "b": 15, "choices": [42, 32, 41, 52, 43, 37]}

func _idx_of(g: MiniGame, v: int) -> int:
	return (g.call("balloon_values") as Array[int]).find(v)

func test_balloon_supports_bilge() -> void:
	var g: MiniGame = _make("balloon_pop", _balloon_params(), 3)
	assert_true(g.supports_bilge())

func test_balloon_propose_marks_carry_mistake() -> void:
	var g: MiniGame = _make("balloon_pop", _balloon_params(), 3)
	await g.bilge_propose()
	var balloons: Array[Control] = g.touch_targets()
	var wrong_i: int = _idx_of(g, 32)
	assert_true(_marked(balloons[wrong_i]))
	var marks: int = 0
	for b: Control in balloons:
		if _marked(b):
			marks += 1
	assert_eq(marks, 1)
	assert_eq(g.attempts, 0)
	assert_eq(_answers.size(), 0)
	assert_eq(_fake.sfx.size(), 0)
	assert_true(g.is_balloon_visible(_idx_of(g, 42)), "patlamadı")

func test_balloon_correct_then_explain_then_finish() -> void:
	var g: MiniGame = _make("balloon_pop", {"a": 7, "op": "+", "b": 5, "choices": [12, 11, 13]}, 1)
	await g.bilge_propose()
	g._debug_answer(true)
	await wait_seconds(1.1)
	assert_eq(_results.size(), 0)
	await g.bilge_explain()
	assert_true(g.is_model_shown())
	g.bilge_finish()
	assert_eq(_results.size(), 1)

func test_balloon_explain_empty_for_big_numbers_and_mul() -> void:
	var g: MiniGame = _make("balloon_pop", _balloon_params(), 3)
	g._debug_answer(true)
	await wait_seconds(1.1)
	await g.bilge_explain()
	assert_false(g.is_model_shown())
	var m: MiniGame = _make("balloon_pop", {"a": 3, "op": "×", "b": 4, "choices": [12, 7, 11]}, 1)
	m._debug_answer(true)
	await wait_seconds(1.1)
	await m.bilge_explain()
	assert_false(m.is_model_shown())

func test_balloon_tapping_marked_is_normal_wrong() -> void:
	var g: MiniGame = _make("balloon_pop", _balloon_params(), 3)
	await g.bilge_propose()
	g._debug_choose(_idx_of(g, 32))
	assert_eq(_answers, [false])
	assert_eq(g.wrong_count, 1)
	assert_true(_marked(g.touch_targets()[_idx_of(g, 32)]))

func test_balloon_propose_reduced_motion_under_3s() -> void:
	var g: MiniGame = _make("balloon_pop", _balloon_params(), 3)
	var t0: int = Time.get_ticks_msec()
	await g.bilge_propose()
	assert_lt(Time.get_ticks_msec() - t0, 3000)

func test_count_not_supported_when_mistake_unmarkable() -> void:
	var g: MiniGame = _make("count_choose", {"item": "item.elma", "count": 7, "choices": [7]})
	assert_false(g.supports_bilge())
	await g.bilge_propose()
	assert_eq(_fake.said.size(), 0, "saymadan döner")

func test_balloon_not_supported_when_no_wrong_balloon_visible() -> void:
	var g: MiniGame = _make("balloon_pop", {"a": 27, "op": "+", "b": 15, "choices": [42]})
	assert_false(g.supports_bilge())
	await g.bilge_propose()
	assert_eq(g.touch_targets().size(), 1)
	assert_false(_marked(g.touch_targets()[0]))
