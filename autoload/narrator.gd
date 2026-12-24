extends Node
## Anlatıcı: ses dosyası varsa çalar, yoksa cihazın Türkçe TTS'ini kullanır, o da yoksa sessiz geçer.
## Her durumda subtitle_requested ve sonunda line_finished yayılır.

signal subtitle_requested(text: String)
signal line_finished(id: String)
## stop() ile anlatım kesildi (line_finished yayılmaz); altyazı balonu gizlenir.
signal line_stopped

const LINES_PATH: String = "res://content/voice_lines.tr.json"
const SECONDS_PER_CHAR: float = 0.07
const MIN_SECONDS: float = 1.0
## TTS bitiş olayları varken tahmini süre yalnızca yedektir: tahmin × çarpan + pay.
const TTS_FALLBACK_FACTOR: float = 3.0
const TTS_FALLBACK_PAD_S: float = 2.0
## Olay hiç gelmeyen cihazda (en az bir kaçırma sonrası) daha kısa yedek: tahmin × çarpan + pay.
const TTS_BLIND_FACTOR: float = 1.5
const TTS_BLIND_PAD_S: float = 1.0

## (text: String, voice_id: String) -> void. Varsayılan: önceki konuşmayı keserek okur
## (interrupt = true), utterance kimliği = current_utterance_id().
var tts_backend: Callable = func(text: String, voice_id: String) -> void:
	DisplayServer.tts_speak(text, voice_id, _tts_volume, 1.0, 1.0, _token, true)
## () -> float; "Konuşma sesi" ayarı (0–1). Yoksa ya da sayı değilse 1.0.
var tts_volume_lookup: Callable = func() -> float:
	var settings: Variant = SaveService.data.get("settings", {})
	if settings is Dictionary:
		var value: Variant = (settings as Dictionary).get("vol_voice", 1.0)
		if value is float or value is int:
			return float(value)
	return 1.0
## () -> void
var tts_stop_backend: Callable = func() -> void:
	DisplayServer.tts_stop()
## () -> bool; TTS bitiş/iptal olaylarını kaydeder, kaydedebildiyse true. Testlerde değiştirilir.
var tts_events_register: Callable = func() -> bool:
	if not DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		return false
	DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_ENDED, _on_tts_utterance_event_deferred)
	DisplayServer.tts_set_utterance_callback(DisplayServer.TTS_UTTERANCE_CANCELED, _on_tts_utterance_event_deferred)
	return true
## Cihaz TTS bitiş olaylarını bildiriyor mu? (_ready'de belirlenir)
var tts_events_available: bool = false
## Müzik kısma için ses yöneticisi; testlerde sahte düğümle değiştirilir.
var audio: Node = AudioDirector
## () -> PackedStringArray
var tts_voice_lookup: Callable = func() -> PackedStringArray:
	return DisplayServer.tts_get_voices_for_language("tr")
## (key: String) -> AudioStream
var audio_lookup: Callable = func(key: String) -> AudioStream:
	return AssetRegistry.audio(key)
## Tahmini süre çarpanı (testlerde kısaltmak için).
var duration_scale: float = 1.0
## Son satır sessiz yolda (ses dosyası yok; TTS de yok ya da Konuşma sesi 0) mı geçti? Altyazı bunu okur.
var last_line_silent: bool = false

var _lines: Dictionary = {}
var _loaded: bool = false
var _last_id: String = ""
var _token: int = 0
var _player: AudioStreamPlayer
## TTS/sessiz yolda bitmesi beklenen satırın kimliği.
var _pending_id: String = ""
## Bir TTS satırı başlatıldı ve henüz stop() ile kesilmedi: konuşuyor olabilir.
var _tts_may_speak: bool = false
## Son say() için hesaplanan cihaz sesi düzeyi (0–100).
var _tts_volume: int = 100
## Cihazdan en az bir kez bitiş olayı geldi mi?
var _tts_event_seen: bool = false
## Olay beklenirken yedek süre dolan (olay gelmeyen) TTS satırı sayısı.
var _tts_event_misses: int = 0
## Mevcut satır cihaz TTS'iyle başlatıldı mı?
var _line_via_tts: bool = false
## line_finished yayılmış son satırın jetonu (bir satıra tek bitiş).
var _finished_token: int = -1
## Başlamış ve henüz bitmemiş/kesilmemiş satırın kimliği ("" = konuşan yok).
var _active_id: String = ""
## Boş değilse replay_last() son satır yerine bunu çalar.
var _replay_id: String = ""

func _ready() -> void:
	_ensure_player()
	tts_events_available = bool(tts_events_register.call())

func say(id: String) -> void:
	_ensure_loaded()
	if not _lines.has(id):
		# Bekleyen ekranlar takılmasın: satır yoksa da bitti sinyali gelir.
		push_warning("Narrator: bilinmeyen ses satırı: " + id)
		line_finished.emit.call_deferred(id)
		return
	stop()
	_last_id = id
	var entry: Dictionary = _lines[id] as Dictionary
	var text: String = str(entry.get("text", ""))
	# İsteğe bağlı "subtitle": altyazıda bu gösterilir, ses/TTS kendi metnini kullanır.
	var subtitle: String = str(entry.get("subtitle", text))
	_active_id = id
	_token += 1
	var token: int = _token
	var stream: AudioStream = audio_lookup.call(id) as AudioStream
	if stream != null:
		last_line_silent = false
		subtitle_requested.emit(subtitle)
		_ensure_player()
		_player.stream = stream
		_player.play()
		audio.set_ducked(true)
		_player.finished.connect(_on_player_finished.bind(id, token), CONNECT_ONE_SHOT)
		return
	var voices: PackedStringArray = tts_voice_lookup.call() as PackedStringArray
	var seconds: float = estimate_duration(text) * duration_scale
	_tts_volume = clampi(roundi(float(tts_volume_lookup.call()) * 100.0), 0, 100)
	_line_via_tts = false
	if voices.is_empty() or _tts_volume == 0:
		last_line_silent = true
	else:
		last_line_silent = false
		_line_via_tts = true
		_tts_may_speak = true
		audio.set_ducked(true)
		tts_backend.call(text, voices[0])
		seconds = tts_wait_seconds(text)
	subtitle_requested.emit(subtitle)
	_wait_then_finish(id, token, seconds)

func replay_last() -> void:
	var id: String = _replay_id if _replay_id != "" else _last_id
	if id != "":
		say(id)

## replay_last() için çalınacak satırı belirler; "" verilirse son satıra dönülür.
func set_replay_line(id: String) -> void:
	_replay_id = id

## Tekrar satırını yalnızca hâlâ `id` ise temizler (çıkan sahne, yeni sahnenin satırını silmesin).
func clear_replay_line(id: String) -> void:
	if _replay_id == id:
		_replay_id = ""

## Bu satır başladı ve henüz bitmedi/kesilmedi mi?
func is_speaking(id: String) -> bool:
	return _active_id != "" and _active_id == id

## Sesi ve TTS'i keser ama line_stopped yaymaz: kesilen satır için line_finished yayılır
## (bekleyenler döner, altyazı linger süresince görünür kalır). Satır yoksa hiçbir şey yapmaz.
func interrupt() -> void:
	if _active_id == "":
		return
	var id: String = _active_id
	_active_id = ""
	_token += 1
	_halt_output()
	audio.set_ducked(false)
	_finished_token = _token
	line_finished.emit(id)

## Sürmekte olan anlatımı keser (line_finished yayılmaz, line_stopped yayılır).
func stop() -> void:
	_active_id = ""
	_token += 1
	_halt_output()
	audio.set_ducked(false)
	line_stopped.emit()

## Son say() çağrısının TTS utterance kimliği.
func current_utterance_id() -> int:
	return _token

## TTS/sessiz yolda tahmini süre (sn).
func estimate_duration(text: String) -> float:
	return maxf(MIN_SECONDS, text.length() * SECONDS_PER_CHAR)

## Son say() için hesaplanan cihaz sesi düzeyi (0–100).
func tts_volume() -> int:
	return _tts_volume

## TTS yolunda bitiş beklemesi (sn, duration_scale uygulanmış).
func tts_wait_seconds(text: String) -> float:
	var est: float = estimate_duration(text) * duration_scale
	if not tts_events_available:
		return est
	if _tts_event_seen or _tts_event_misses == 0:
		return est * TTS_FALLBACK_FACTOR + TTS_FALLBACK_PAD_S
	return est * TTS_BLIND_FACTOR + TTS_BLIND_PAD_S

## Oynatıcıyı ve TTS'i keser (stop ve interrupt ortak). Tahmini süre dolmuş olsa da
## cihaz hâlâ okuyor olabilir: TTS başlatıldıysa her zaman kesilir.
func _halt_output() -> void:
	if _player != null:
		for c: Dictionary in _player.finished.get_connections():
			_player.finished.disconnect(c["callable"] as Callable)
		_player.stop()
	if _tts_may_speak:
		_tts_may_speak = false
		tts_stop_backend.call()

func _wait_then_finish(id: String, token: int, seconds: float) -> void:
	_pending_id = id
	await get_tree().create_timer(seconds).timeout
	if token == _token and _finished_token != token and _line_via_tts and tts_events_available:
		_tts_event_misses += 1
	_finish_line(id, token)

## Satırı bir kez bitirir (TTS olayı, tahmini süre ya da dosya bitişi; hangisi önce gelirse).
func _finish_line(id: String, token: int) -> void:
	if token != _token or _finished_token == token:
		return
	_finished_token = token
	_active_id = ""
	audio.set_ducked(false)
	line_finished.emit(id)

## DisplayServer TTS bitiş/iptal olayı (ana iş parçacığına ertelenir).
func _on_tts_utterance_event_deferred(utterance_id: int) -> void:
	_on_tts_utterance_event.call_deferred(utterance_id)

func _on_tts_utterance_event(utterance_id: int) -> void:
	if utterance_id != _token:
		return
	_tts_event_seen = true
	_finish_line(_pending_id, utterance_id)

func _on_player_finished(id: String, token: int) -> void:
	_finish_line(id, token)

func _ensure_player() -> void:
	if _player != null:
		return
	_player = AudioStreamPlayer.new()
	_player.bus = &"Voice"
	add_child(_player)

func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(LINES_PATH))
	if parsed is Dictionary:
		_lines = parsed
	else:
		push_error("voice_lines.tr.json okunamadı: " + LINES_PATH)
