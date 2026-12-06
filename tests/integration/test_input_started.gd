extends "res://tests/helpers/template_harness.gd"
## R1: sürükleme ya da izleme başlayınca şablon input_started yayar (runner yönergeyi keser).
## Yalnızca fare hareketi (üzerinden geçme) ve kilitli girdi yaymaz.

var _starts: int = 0

func _watch(g: MiniGame) -> MiniGame:
	_starts = 0
	g.input_started.connect(func() -> void: _starts += 1)
	return g

func _press() -> InputEventMouseButton:
	var e: InputEventMouseButton = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	return e

func _first_open(g: MiniGame) -> int:
	var placed: Array = g.get("_placed") as Array
	for i: int in placed.size():
		if not bool(placed[i]):
			return i
	return -1

func test_drag_match_drag_start() -> void:
	var g: MiniGame = _watch(make("drag_match", {"pairs": [
		{"left": {"type": "item", "value": "item.elma"}, "right": {"type": "number", "value": 1}},
		{"left": {"type": "item", "value": "item.armut"}, "right": {"type": "number", "value": 2}}]}))
	g.call("_on_left_input", InputEventMouseMotion.new(), 0)
	assert_eq(_starts, 0, "üzerinden geçmek başlangıç değildir")
	g.call("_on_left_input", _press(), 0)
	assert_eq(_starts, 1)

func test_sort_bins_drag_start() -> void:
	var items: Array = []
	for i: int in 4:
		items.append({"token": {"type": "number", "value": i + 1}, "bin": i % 2})
	var g: MiniGame = _watch(make("sort_bins", {"bins": [
		{"label": {"type": "item", "value": "item.simge.tek"}, "shape": "circle", "color": "red"},
		{"label": {"type": "item", "value": "item.simge.cift"}, "shape": "square", "color": "blue"}],
		"items": items}, 3))
	var i: int = _first_open(g)
	g.call("_on_item_input", InputEventMouseMotion.new(), i)
	assert_eq(_starts, 0)
	g.call("_on_item_input", _press(), i)
	assert_eq(_starts, 1)

func test_sequence_drag_start() -> void:
	var g: MiniGame = _watch(make("sequence", {"items": [
		{"type": "number", "value": 2}, {"type": "number", "value": 4}, {"type": "number", "value": 6}]}, 3))
	g.call("_on_card_input", _press(), _first_open(g))
	assert_eq(_starts, 1)

func test_chart_build_drag_start() -> void:
	var g: MiniGame = _watch(make("chart_build", {"kind": "dot", "categories": ["item.meyve.elma", "item.meyve.armut"],
		"counts": [2, 1], "questions": [{"ask": "most", "voice": "vo.test.q1"}]}))
	g.call("_on_item_input", _press(), _first_open(g))
	assert_eq(_starts, 1)

func test_trace_stroke_start_not_press_away() -> void:
	var g: MiniGame = _watch(make("trace", {"chars": "l"}, 1))
	g.call("_debug_press_away")
	assert_eq(_starts, 0, "başlangıç noktasından uzağa basış izleme değildir")
	g.call("_debug_trace")
	assert_eq(_starts, 1)

func test_locked_input_does_not_start() -> void:
	var g: MiniGame = _watch(make("sequence", {"items": [
		{"type": "number", "value": 2}, {"type": "number", "value": 4}, {"type": "number", "value": 6}]}, 3))
	g.runner_hold = true
	g.call("_on_card_input", _press(), _first_open(g))
	assert_eq(_starts, 0, "runner tutarken sürükleme başlamaz")
