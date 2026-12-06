extends GutTest
## M3 Görev 5: terazi, sayı doğrusu ve kutulara ayırma şablonlarında Bilge kipi.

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
	ctx.grade = 2
	ctx.voice_id = "vo.test"
	ctx.outcomes = PackedStringArray(["TEST.1"])
	game.answered.connect(func(c: bool) -> void: _answers.append(c))
	game.finished.connect(func(r: RoundResult) -> void: _results.append(r))
	game.setup(params, diff, ctx)
	return game

func _marked(c: Control) -> bool:
	return c.has_node("BilgeMark")

func _marked_indices(views: Array[Control]) -> Array[int]:
	var res: Array[int] = []
	for i: int in views.size():
		if _marked(views[i]):
			res.append(i)
	return res

# ---------- balance: terazi ----------

func _p_compare(l: int, r: int) -> Dictionary:
	return {"mode": "scale", "ask": "compare", "left": [l], "right": [r]}

func _p_missing() -> Dictionary:
	return {"mode": "scale", "ask": "missing", "left": [3, null], "right": [10], "choices": [6, 7, 9]}

func test_balance_supports_bilge_per_ask() -> void:
	assert_true(_make("balance", _p_compare(3, 5)).supports_bilge())
	assert_true(_make("balance", _p_missing()).supports_bilge())
	assert_true(_make("balance", {"mode": "number_line", "ask": "find", "min": 0, "max": 10, "tick": 1, "value": 4, "choices": [3, 4, 6]}).supports_bilge())
	assert_true(_make("balance", {"mode": "number_line", "ask": "place", "min": 0, "max": 10, "tick": 1, "value": 4}).supports_bilge())
	var calc: MiniGame = _make("balance", {"mode": "scale", "ask": "estimate", "left": [59], "right": [28, null], "estimates": [10, 30, 50], "choices": [30, 31, 41]})
	assert_false(calc.supports_bilge(), "tahmin kipi (işlem)")
	var weigh: MiniGame = _make("balance", {"mode": "scale", "ask": "estimate", "item": "item.meyve.elma", "value": 6, "estimates": [2, 6, 12]})
	assert_false(weigh.supports_bilge(), "tahmin kipi (tartma)")
	await weigh.bilge_propose()
	assert_eq(_marked_indices(weigh.touch_targets()), [] as Array[int], "tahmin kipinde işaret konmaz")

func test_balance_compare_less_marks_greater_card() -> void:
	var g: MiniGame = _make("balance", _p_compare(3, 5))
	await g.bilge_propose()
	assert_eq(g.call("choice_labels"), ["<", "=", ">"] as Array[String])
	assert_eq(_marked_indices(g.touch_targets()), [2] as Array[int], "3 < 5 → Bilge > der")
	assert_almost_eq(float(g.call("beam_angle")), 0.0, 0.001, "terazi eğilmez")
	assert_eq(g.attempts, 0)
	assert_eq(g.wrong_count, 0)
	assert_eq(_answers.size(), 0)
	assert_eq(_fake.sfx.size(), 0)

func test_balance_compare_equal_marks_greater_card() -> void:
	var g: MiniGame = _make("balance", _p_compare(4, 4))
	await g.bilge_propose()
	assert_eq(_marked_indices(g.touch_targets()), [2] as Array[int], "= → >")

func test_balance_compare_greater_marks_less_card() -> void:
	var g: MiniGame = _make("balance", _p_compare(6, 2))
	await g.bilge_propose()
	assert_eq(_marked_indices(g.touch_targets()), [0] as Array[int], "> → <")

func test_balance_missing_marks_near_mistake() -> void:
	var g: MiniGame = _make("balance", _p_missing())
	await g.bilge_propose()
	assert_eq(_marked_indices(g.touch_targets()), [0] as Array[int], "doğru 7, seçenekler [6, 7, 9] → 6")
	assert_eq(g.attempts, 0)
	assert_eq(_answers.size(), 0)

func test_balance_compare_numbers_explain_is_empty_but_finishes() -> void:
	var g: MiniGame = _make("balance", _p_compare(3, 5))
	await g.bilge_propose()
	g.call("_debug_choose", 0)
	await wait_seconds(1.1)
	assert_eq(_answers, [true] as Array[bool])
	assert_eq(_results.size(), 0, "Bilge kipinde finished runner'ı bekler")
	await g.bilge_explain()
	assert_eq(int(g.call("pair_count")), 0, "sayılarda eşleme çizgisi yok")
	g.bilge_finish()
	assert_eq(_results.size(), 1)

func test_balance_compare_items_explain_shows_pairs() -> void:
	var g: MiniGame = _make("balance", {"mode": "scale", "ask": "compare", "left": [3], "right": [5], "item": "item.meyve.elma"})
	await g.bilge_propose()
	g.call("_debug_choose", 0)
	await wait_seconds(1.1)
	await g.bilge_explain()
	assert_eq(int(g.call("pair_count")), 3, "bire bir eşleme çizgileri")

func test_balance_missing_explain_shows_full_pan_total() -> void:
	var g: MiniGame = _make("balance", _p_missing())
	await g.bilge_propose()
	g.call("_debug_choose", 1)
	await wait_seconds(1.1)
	assert_eq(_answers, [true] as Array[bool])
	await g.bilge_explain()
	assert_eq(int(g.call("hint_total")), 10, "dolu kefenin toplam kartı")
	g.bilge_finish()
	assert_eq(_results.size(), 1)

func test_balance_tapping_marked_is_normal_wrong() -> void:
	var g: MiniGame = _make("balance", _p_missing())
	await g.bilge_propose()
	g.call("_debug_choose", 0)
	assert_eq(_answers, [false] as Array[bool])
	assert_eq(g.wrong_count, 1)
	assert_true(_marked(g.touch_targets()[0]), "işaret yerinde kalır")

# ---------- balance: sayı doğrusu ----------

func test_line_find_marks_near_mistake() -> void:
	var g: MiniGame = _make("balance", {"mode": "number_line", "ask": "find", "min": 0, "max": 10, "tick": 1, "value": 4, "choices": [3, 4, 6]})
	await g.bilge_propose()
	assert_eq(_marked_indices(g.touch_targets()), [0] as Array[int], "4 → 3")
	assert_eq(_answers.size(), 0)

func test_line_place_marks_left_neighbour() -> void:
	var g: MiniGame = _make("balance", {"mode": "number_line", "ask": "place", "min": 0, "max": 100, "tick": 10, "value": 70})
	await g.bilge_propose()
	assert_eq(_marked_indices(g.touch_targets()), [6] as Array[int], "doğru çentik 7 → sol komşu 6")
	assert_eq(g.attempts, 0)
	assert_eq(_answers.size(), 0)

func test_line_place_marks_right_neighbour_without_left() -> void:
	var g: MiniGame = _make("balance", {"mode": "number_line", "ask": "place", "min": 0, "max": 10, "tick": 1, "value": 0})
	await g.bilge_propose()
	assert_eq(_marked_indices(g.touch_targets()), [1] as Array[int], "doğru çentik 0 → 1. çentik")

func test_line_place_correct_then_explain_shows_neighbour_labels() -> void:
	var g: MiniGame = _make("balance", {"mode": "number_line", "ask": "place", "min": 0, "max": 100, "tick": 10, "value": 70}, 3)
	await g.bilge_propose()
	assert_eq(g.call("labeled_ticks"), [0, 100] as Array[int])
	g.call("_debug_choose", 7)
	await wait_seconds(1.1)
	assert_eq(_answers, [true] as Array[bool])
	await g.bilge_explain()
	assert_eq(g.call("labeled_ticks"), [0, 60, 70, 80, 100] as Array[int], "komşu çentik etiketleri")
	g.bilge_finish()
	assert_eq(_results.size(), 1)

func test_balance_propose_reduced_motion_under_3s() -> void:
	var g: MiniGame = _make("balance", _p_compare(3, 5))
	var t0: int = Time.get_ticks_msec()
	await g.bilge_propose()
	assert_lt(Time.get_ticks_msec() - t0, 3000)

# ---------- sort_bins ----------

func _bin(value: String, voice: String, shape: String) -> Dictionary:
	return {"label": {"type": "item", "value": value, "voice": voice}, "shape": shape}

func _odd_even(n: int) -> Dictionary:
	var items: Array = []
	for i: int in n:
		items.append({"token": {"type": "number", "value": i + 1}, "bin": i % 2})
	return {"bins": [_bin("item.simge.tek", "vo.test.tek", "circle"), _bin("item.simge.cift", "vo.test.cift", "square")],
		"items": items}

func _three_bins() -> Dictionary:
	var items: Array = []
	for i: int in 6:
		items.append({"token": {"type": "number", "value": i + 1}, "bin": i % 3})
	return {"bins": [_bin("item.simge.a", "vo.test.a", "circle"), _bin("item.simge.b", "vo.test.b", "square"),
		_bin("item.simge.c", "vo.test.c", "triangle")], "items": items}

func _open(g: MiniGame) -> Array[int]:
	return g.call("open_items") as Array[int]

func _bin_of(g: MiniGame, item: int) -> int:
	return int(g.call("_debug_bin_of", item))

func _view_bin(g: MiniGame, item: int) -> int:
	var v: Control = (g.call("item_views") as Array[Control])[item]
	var center: Vector2 = v.get_global_rect().get_center()
	var bins: Array[Control] = g.call("bin_views") as Array[Control]
	for b: int in bins.size():
		if bins[b].get_global_rect().has_point(center):
			return b
	return -1

func test_sort_supports_bilge() -> void:
	assert_true(_make("sort_bins", _odd_even(4), 3).supports_bilge())
	assert_true(_make("sort_bins", _odd_even(6), 1).supports_bilge())

func test_sort_propose_places_all_but_one() -> void:
	var g: MiniGame = _make("sort_bins", _odd_even(4), 3)
	var tray: Array[int] = g.get("_tray_order") as Array[int]
	var last: int = tray[tray.size() - 1]
	await g.bilge_propose()
	assert_eq(_open(g), [last] as Array[int], "yalnızca Bilge'nin yanlış koyduğu öğe açık")
	var wrong: int = (_bin_of(g, last) + 1) % 2
	assert_eq(_view_bin(g, last), wrong, "öğe görünürde yanlış kutunun içinde")
	assert_true(_marked((g.call("item_views") as Array[Control])[last]), "öğe işaretli")
	var placed: int = 0
	for i: int in 4:
		if i == last:
			continue
		assert_true((g.call("bin_contents", _bin_of(g, i)) as Array[int]).has(i), "doğru kutuda: %d" % i)
		assert_eq(_view_bin(g, i), _bin_of(g, i))
		placed += 1
	assert_eq(placed, 3)
	assert_false((g.call("bin_contents", wrong) as Array[int]).has(last), "mantıkta yerleşmemiş")
	assert_eq(g.attempts, 0, "öneri cevap sayılmaz")
	assert_eq(g.wrong_count, 0)
	assert_eq(_answers.size(), 0)
	assert_false(_fake.sfx.has("sfx.wrong"))
	assert_eq(g.touch_targets(), [(g.call("item_views") as Array[Control])[last]] as Array[Control], "sürüklenebilir")
	assert_eq((g.call("item_views") as Array[Control])[last].mouse_filter, Control.MOUSE_FILTER_STOP)

func test_sort_propose_with_examples_uses_open_items_only() -> void:
	var g: MiniGame = _make("sort_bins", _odd_even(6), 1)
	await g.bilge_propose()
	assert_eq(_open(g).size(), 1)
	assert_eq(g.call("bin_contents", 0).size() + g.call("bin_contents", 1).size(), 5)

func test_sort_correct_drop_answers_true_and_waits_runner() -> void:
	var g: MiniGame = _make("sort_bins", _odd_even(4), 3)
	await g.bilge_propose()
	var item: int = _open(g)[0]
	g.call("_debug_drop", item, _bin_of(g, item))
	assert_eq(_answers, [true] as Array[bool])
	assert_eq(g.attempts, 1)
	assert_eq(_open(g), [] as Array[int])
	assert_eq(_view_bin(g, item), _bin_of(g, item), "öğe doğru kutuya geçti")
	assert_false(_marked((g.call("item_views") as Array[Control])[item]), "düzeltilince Bilge işareti kalkar")
	await wait_seconds(1.1)
	assert_eq(_results.size(), 0, "finished runner'ı bekler")
	_fake.said.clear()
	await g.bilge_explain()
	var item_view: Control = (g.call("item_views") as Array[Control])[item]
	var bin_view: Control = (g.call("bin_views") as Array[Control])[_bin_of(g, item)]
	assert_gt(item_view.modulate.r, 1.0, "öğe parlar")
	assert_gt(bin_view.modulate.r, 1.0, "kutusu parlar")
	var voice: String = "vo.test.tek" if _bin_of(g, item) == 0 else "vo.test.cift"
	assert_eq(_fake.said, [voice] as Array[String], "kutunun etiketi okunur")
	g.bilge_finish()
	assert_eq(_results.size(), 1)
	assert_eq(_results[0].attempts, 1)

## Sabitlenen davranış: Bilge'nin öğesi Bilge'nin kendi kutusuna bırakılırsa (dokunup bırakmak da
## öğe o kutunun içinde durduğu için böyle sonuçlanır) kutu dışına bırakmak gibidir: geri döner,
## cevap sayılmaz. Başka bir yanlış kutuya bırakılırsa normal yanlıştır ve mevcut geri sekmede
## olduğu gibi sürüklemenin başladığı yere, Bilge'nin kutusuna geri seker. Oradan yine
## sürüklenebilir; doğru kutuya bırakılınca tur biter.
func test_sort_other_wrong_bin_bounces_back_to_bilge_bin() -> void:
	var g: MiniGame = _make("sort_bins", _three_bins(), 3)
	await g.bilge_propose()
	var item: int = _open(g)[0]
	var right: int = _bin_of(g, item)
	var bilge_bin: int = (right + 1) % 3
	var other: int = (right + 2) % 3
	var view: Control = (g.call("item_views") as Array[Control])[item]
	var home: Vector2 = view.position
	g.call("_debug_drop", item, bilge_bin)
	assert_eq(_answers.size(), 0, "Bilge'nin kutusuna geri bırakmak cevap sayılmaz")
	assert_eq(g.wrong_count, 0)
	assert_eq(view.position, home)
	g.call("_debug_drop", item, other)
	assert_eq(_answers, [false] as Array[bool], "başka yanlış kutu normal yanlıştır")
	assert_eq(g.wrong_count, 1)
	assert_eq(_open(g), [item] as Array[int])
	assert_eq(view.position, home, "Bilge'nin kutusuna geri seker")
	assert_eq(_view_bin(g, item), bilge_bin)
	assert_true(_marked(view), "işaret yerinde kalır")
	await wait_seconds(0.5)
	g.call("_debug_drop", item, -1)
	assert_eq(_answers.size(), 1, "kutu dışına bırakmak cevap sayılmaz")
	assert_eq(view.position, home)
	g.call("_debug_drop", item, right)
	assert_eq(_answers, [false, true] as Array[bool])
	assert_eq(_open(g), [] as Array[int])

## Dokunup bırakmak: bırakma noktası öğenin durduğu Bilge kutusudur; cevap sayılmaz (2 kutuda
## "başka yanlış kutu" yoktur, Bilge'nin kutusu tek yanlış kutudur).
func test_sort_tap_or_drop_on_bilge_bin_is_not_an_answer() -> void:
	var g: MiniGame = _make("sort_bins", _odd_even(4), 3)
	await g.bilge_propose()
	var item: int = _open(g)[0]
	var bilge_bin: int = _view_bin(g, item)
	assert_eq(bilge_bin, (_bin_of(g, item) + 1) % 2)
	var view: Control = (g.call("item_views") as Array[Control])[item]
	var home: Vector2 = view.position
	for k: int in 3:
		g.call("_debug_drop", item, bilge_bin)
	assert_eq(_answers.size(), 0)
	assert_eq(g.attempts, 0)
	assert_eq(g.wrong_count, 0)
	assert_eq(_open(g), [item] as Array[int])
	assert_eq(view.position, home)
	assert_true(_marked(view))
	g.call("_debug_drop", item, _bin_of(g, item))
	assert_eq(_answers, [true] as Array[bool])

## Kutudaki küçük öğe parlarken zıplamaz ve büyümez (ipucu 1 ve Bilge açıklaması, hareket açık).
func test_sort_glow_keeps_thumb_scale_and_position() -> void:
	_set_reduce(false)
	var g: MiniGame = _make("sort_bins", _odd_even(4), 3)
	await g.bilge_propose()
	await wait_seconds(0.4)
	var item: int = _open(g)[0]
	var view: Control = (g.call("item_views") as Array[Control])[item]
	var k: float = view.scale.x
	assert_lt(k, 1.0, "öğe kutuda küçük")
	var pos: Vector2 = view.global_position
	g.show_hint(1)
	await wait_seconds(0.6)
	assert_gt(view.modulate.r, 1.0, "ipucu 1: öğe parlar")
	assert_lte(view.scale.x, k * 1.1)
	assert_almost_eq(view.global_position, pos, Vector2(1, 1), "ipucu 1: öğe zıplamaz")
	g.call("_debug_drop", item, _bin_of(g, item))
	await wait_seconds(1.1)
	pos = view.global_position
	await g.bilge_explain()
	await wait_seconds(0.2)
	assert_lte(view.scale.x, k * 1.1, "açıklama: öğe büyümez")
	assert_almost_eq(view.global_position, pos, Vector2(1, 1), "açıklama: öğe zıplamaz")

func test_sort_hint_targets_bilge_item() -> void:
	var g: MiniGame = _make("sort_bins", _odd_even(4), 3)
	await g.bilge_propose()
	assert_eq(int(g.call("_debug_next_item")), _open(g)[0], "ipucu Bilge'nin öğesini gösterir")

func test_sort_propose_reduced_motion_under_3s() -> void:
	var g: MiniGame = _make("sort_bins", _odd_even(9), 3)
	var t0: int = Time.get_ticks_msec()
	await g.bilge_propose()
	assert_lt(Time.get_ticks_msec() - t0, 3000)
