extends GutTest
## Bilgilendirici övgünün turlara bağlanması (Motivasyon M1, R3).

const FakeServices: GDScript = preload("res://tests/helpers/fake_services.gd")
const VOICE_PATH: String = "res://content/voice_lines.tr.json"

var _fake: Node = null

func before_each() -> void:
	_fake = FakeServices.new()
	add_child_autofree(_fake)
	MiniGame._last_praise = ""

func _game(template_id: String, round_index: int) -> MiniGame:
	var g: MiniGame = MiniGame.new()
	g.narrator = _fake
	g.audio = _fake
	add_child_autofree(g)
	var ctx: RoundContext = RoundContext.new()
	ctx.rng.seed = 7
	ctx.template_id = template_id
	ctx.subject = "matematik"
	ctx.round_index = round_index
	g._init_round(1, ctx)
	return g

func test_helped_round_says_birlikte() -> void:
	var g: MiniGame = _game("trace", 0)
	g.helped = true
	g._submit_answer(true)
	assert_eq(_fake.said.back(), "vo.ovgu.birlikte")
	assert_false(_fake.said.any(func(id: String) -> bool: return id.contains("aferin")))

func test_first_try_trace_praise() -> void:
	var g: MiniGame = _game("trace", 0)
	g._submit_answer(true)
	assert_true(_fake.said.back().begins_with("vo.ovgu.trace."))

func test_silent_round_has_no_voice_but_sfx() -> void:
	var g: MiniGame = _game("trace", 2)
	g._submit_answer(true)
	assert_eq(_fake.said.size(), 0)
	assert_true(_fake.sfx.has("sfx.correct"))

func test_all_praise_lines_exist() -> void:
	var lines: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(VOICE_PATH))
	var ids: Array[String] = ["vo.ovgu.birlikte"]
	var keys: Array[String] = ["ses", "saat", "para"]
	keys.append_array(PraisePicker.NAMED_TEMPLATES)
	for k: String in keys:
		for n: int in range(1, MotivationConfig.PRAISE_VARIANTS + 1):
			ids.append("vo.ovgu.%s.%d" % [k, n])
	for n: int in range(1, MotivationConfig.PRAISE_VARIANTS + 1):
		ids.append("vo.ovgu.surec.%d" % n)
	for n: int in range(1, PraisePicker.GENEL_VARIANTS + 1):
		ids.append("vo.genel.aferin_%d" % n)
	for id: String in ids:
		assert_true(lines.has(id), "eksik satır: %s" % id)
