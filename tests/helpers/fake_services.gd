extends Node
## Testler için sahte Narrator/AudioDirector: çağrıları kaydeder, hiçbir ses çalmaz.

signal line_finished(id: String)

var said: Array[String] = []
var sfx: Array[String] = []
var music: Array[String] = []

func play_music(key: String) -> void:
	music.append(key)

## true iken satır kendiliğinden bitmez (yalnızca interrupt ile); sürüp giden anlatımı taklit eder.
var hold_lines: bool = false

func say(id: String) -> void:
	said.append(id)
	if not hold_lines:
		line_finished.emit.call_deferred(id)

var sfx_pitches: Array[float] = []

func play_sfx(key: String, pitch: float = 1.0) -> void:
	sfx.append(key)
	sfx_pitches.append(pitch)

var replays: int = 0

func replay_last() -> void:
	replays += 1

var interrupts: int = 0
var replay_line: String = ""

func interrupt() -> void:
	interrupts += 1
	if not said.is_empty():
		line_finished.emit.call_deferred(said[said.size() - 1])

func is_speaking(_id: String) -> bool:
	return false

func set_replay_line(id: String) -> void:
	replay_line = id

func clear_replay_line(id: String) -> void:
	if replay_line == id:
		replay_line = ""

var volumes: Array[Dictionary] = []

func apply_volumes(settings: Dictionary) -> void:
	volumes.append(settings.duplicate())
