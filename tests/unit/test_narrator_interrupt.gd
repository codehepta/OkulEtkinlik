extends GutTest
## Narrator.interrupt(), set_replay_line(), is_speaking() ve "subtitle" alanı.

const NARRATOR_SCRIPT: String = "res://autoload/narrator.gd"
const BUBBLE_SCENE: String = "res://scenes/components/subtitle_bubble.tscn"
const LINE_ID: String = "vo.genel.aferin_1"

var _n: Node = null
var _tts_calls: Array = []
var _subtitles: Array[String] = []
var _finished: Array[String] = []
var _stopped: int = 0

func before_each() -> void:
	_tts_calls = []
	_subtitles = []
	_finished = []
	_stopped = 0
	_n = load(NARRATOR_SCRIPT).new()
	add_child_autofree(_n)
	_n.tts_backend = func(text: String, voice_id: String) -> void: _tts_calls.append([text, voice_id])
	_n.tts_stop_backend = func() -> void: pass
	_n.tts_voice_lookup = func() -> PackedStringArray: return PackedStringArray(["tr-voice"])
	_n.audio_lookup = func(_key: String) -> AudioStream: return null
	_n.duration_scale = 0.05
	_n.subtitle_requested.connect(func(t: String) -> void: _subtitles.append(t))
	_n.line_finished.connect(func(id: String) -> void: _finished.append(id))
	_n.line_stopped.connect(func() -> void: _stopped += 1)

func test_interrupt_emits_finished_once() -> void:
	_n.say(LINE_ID)
	assert_true(_n.is_speaking(LINE_ID))
	_stopped = 0
	_n.interrupt()
	assert_eq(_finished, [LINE_ID] as Array[String])
	assert_eq(_stopped, 0, "line_stopped yayılmaz")
	assert_false(_n.is_speaking(LINE_ID))
	await wait_seconds(0.4)
	assert_eq(_finished.size(), 1, "eski zamanlayıcı ikinci kez bitirmez")

func test_interrupt_without_line_emits_nothing() -> void:
	_n.interrupt()
	assert_eq(_finished.size(), 0)

func test_interrupt_stops_tts() -> void:
	var stops: Array[int] = []
	_n.tts_stop_backend = func() -> void: stops.append(1)
	_n.say(LINE_ID)
	_n.interrupt()
	assert_eq(stops.size(), 1)

func test_interrupt_keeps_subtitle_visible() -> void:
	var bubble: Control = (load(BUBBLE_SCENE) as PackedScene).instantiate() as Control
	bubble.set("narrator", _n)
	bubble.set("grade_provider", func() -> int: return 2)
	bubble.set("linger_seconds", 0.3)
	add_child_autofree(bubble)
	_n.say(LINE_ID)
	assert_true(bubble.visible)
	_n.interrupt()
	assert_true(bubble.visible, "kesilince altyazı linger süresince görünür kalır")
	await wait_seconds(0.6)
	assert_false(bubble.visible, "linger sonunda gizlenir")

func test_replay_plays_replay_line_not_last() -> void:
	_n.say("vo.genel.aferin_1")
	_n.set_replay_line("vo.genel.aferin_2")
	_n.say("vo.genel.aferin_1")
	_tts_calls.clear()
	_n.replay_last()
	assert_eq(_tts_calls.size(), 1)
	_n._ensure_loaded()
	assert_eq(_tts_calls[0][0], str((_n._lines["vo.genel.aferin_2"] as Dictionary)["text"]))
	_n.set_replay_line("")
	_n.say("vo.genel.aferin_1")
	_tts_calls.clear()
	_n.replay_last()
	assert_eq(_tts_calls[0][0], str((_n._lines["vo.genel.aferin_1"] as Dictionary)["text"]))
	_n.stop()

func test_subtitle_field_overrides_text() -> void:
	_n._ensure_loaded()
	_n._lines["vo.test.alt"] = {"text": "Uzun okunan metin", "subtitle": "Kısa"}
	_n.say("vo.test.alt")
	assert_eq(_subtitles, ["Kısa"] as Array[String])
	assert_eq(_tts_calls[0][0], "Uzun okunan metin", "TTS kendi metnini okur")
	_n.stop()

func test_subtitle_field_overrides_text_with_audio_stream() -> void:
	var stream: AudioStreamWAV = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_8_BITS
	stream.mix_rate = 8000
	stream.data = PackedByteArray([128, 128, 128, 128])
	_n.audio_lookup = func(_key: String) -> AudioStream: return stream
	_n._ensure_loaded()
	_n._lines["vo.test.alt"] = {"text": "Uzun okunan metin", "subtitle": "Kısa"}
	_n.say("vo.test.alt")
	assert_eq(_subtitles, ["Kısa"] as Array[String])
	assert_eq(_tts_calls.size(), 0)
	_n.stop()

func test_late_tts_event_after_interrupt_does_not_finish_again() -> void:
	_n.tts_events_available = true
	_n.say(LINE_ID)
	var old_token: int = _n.current_utterance_id()
	_n.interrupt()
	_n._on_tts_utterance_event(old_token)
	assert_eq(_finished, [LINE_ID] as Array[String])

func test_clear_replay_line_only_clears_own_id() -> void:
	_n.set_replay_line("vo.genel.aferin_2")
	_n.clear_replay_line("vo.genel.aferin_1")
	assert_eq(_n._replay_id, "vo.genel.aferin_2", "başka satırın kimliği ile temizlenmez")
	_n.clear_replay_line("vo.genel.aferin_2")
	assert_eq(_n._replay_id, "", "kendi kimliği ile temizlenir")
