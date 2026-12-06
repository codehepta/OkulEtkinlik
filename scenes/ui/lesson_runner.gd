extends Control
## Bir durağın (düğümün) turlarını sırayla oynatır; hata akışını (tekrar dinle, ipucu,
## çözüm, sona yeniden ekleme) yönetir ve bitişte ilerlemeyi kaydeder (spec §4, §6).

## `Progress.record_node` (tekrarda `record_review`) dönüşü + node_id + time_up + review +
## partial (süre dolduğu için kuyruk bitmeden duruldu) + saved (partial ve en az bir tur
## gerçekten oynandı: oturum sonu "saklandı" der) + last_stop (durak süre uyarısıyla başladı).
signal lesson_completed(summary: Dictionary)
## Ev düğmesi: onaysız çıkış. Oynanan turların ustalığı kaydedilir (yıldız, çıkartma, kilit açma yok).
signal home_requested

const RETRY_VOICE_COUNT: int = 3
const WRONG_FOR_HINT_1: int = 2
const WRONG_FOR_SOLUTION: int = 3
## Bir anlatım satırını beklerken en fazla bu kadar sn beklenir (takılmayı önler).
const SAY_TIMEOUT_SECONDS: float = 10.0
## Kurulumda kendi sesini (hedef sesi, hikâye sayfası) okuyan şablonlar: yönerge önce okunur,
## sonra kurulur.
const SPEAKS_ON_SETUP: Array[String] = ["listen_find", "story"]
## Bilge'nin deneme turu satırları (spec B1).
const BILGE_LINE_TRY: String = "vo.bilge.deneme.ben_deneyeyim"
const BILGE_LINE_ASK: String = "vo.bilge.deneme.sence"
const BILGE_LINE_THANKS: String = "vo.bilge.deneme.hay_aksi.%d"
const BILGE_THANKS_COUNT: int = 3
const BILGE_LINE_LOOK: String = "vo.bilge.deneme.birlikte_bakalim"
## Bilge turunda 2. yanlış çözümü gösterir (normal akıştaki 3. yanlışın yerine).
const BILGE_WRONG_FOR_SOLUTION: int = 2

## Testlerde sahte düğümle değiştirilir.
var narrator: Node = Narrator
var audio: Node = AudioDirector
var progress: Node = Progress
var content: Node = ContentDB
var session_timer: Node = SessionTimer
## AppState.goto enjekte eder; enter() servisleri buradan alır.
var app: Node = AppState
## Intro ve turlar arası bekleme (sn); testlerde 0.
var step_delay: float = 0.8

var _profile_id: String = ""
var _node_id: String = ""
## Düğümün ya da Tekrar Bulutu'nun dersi (övgü anahtarı için).
var _subject: String = ""
## Tekrar Bulutu oturumu: turlar vadesi gelen çıktılardan seçilir, düğüm kaydı yapılmaz.
var _review: bool = false
## Tekrar dinle için en son ayarlanan satır (çıkışta yalnızca bu temizlenir).
var _replay_id: String = ""
var _node: Dictionary = {}
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
## Her öğe: {"index": özgün tur sırası, "round": Dictionary, "retry": bool}
var _queue: Array[Dictionary] = []
var _pos: int = -1
var _requeued: Dictionary = {}
var _results: Array[RoundResult] = []
## Atlanan (şablonu yüklenemeyen) turların _results içindeki sıraları.
var _skipped: Dictionary = {}
## Durak içi canlı ustalık kayıtları (çıktı kodu -> kayıt kopyası). Zorluk her turdan sonra
## bunlarla güncellenir; kalıcı kayıt durak sonunda Progress'e aynı hesapla işlenir.
var _live: Dictionary = {}
var _game: MiniGame = null
var _round_wrong: int = 0
var _round_helped: bool = false
var _last_answer_frame: int = -1
var _time_up: bool = false
var _active: bool = false
var _gen: int = 0
var _feedback_busy: bool = false
var _pending_later: bool = false
## İlk yanlıştan sonra (2.–3. sınıf) girdi açıkken okunan, kesilebilir yönerge; "" = yok (R1).
var _interruptible_voice: String = ""
## Durak başlarken kalan süre bu durağa yetmiyordu: "önce bu durak" denildi, son durak (R6).
var _warned: bool = false
## "Son soru" bu durakta söylendi mi? (Sona yeniden eklenen turda tekrarlanmaz.)
var _last_round_said: bool = false
## Bu durakta Bilge'nin deneme turu olabilecek özgün tur sırası; -1 = yok (BilgeTurn.bilge_index).
var _bilge_index: int = -1
## Oynanan tur Bilge turu mu? (Şablon destekliyorsa; `_load_round`'da kararlaştırılır.)
var _bilge_round: bool = false
## Bilge'nin teşekkür satırının sırası (1–3), sayaç işlendiğinde hesaplanır.
var _bilge_thanks: int = 1

@onready var _area: Control = $Host/GameArea as Control
@onready var _home: Button = $TopBar/HomeButton as Button
@onready var _background: TextureRect = $Background as TextureRect
@onready var _dots: Control = $TopBar/RoundDots as Control
@onready var _bilge: Control = $Bilge as Control
@onready var _replay: Button = $TopBar/ReplayButton as Button
## Bilge'nin konuşma hareketi için dinlenen anlatıcı.
var _talk_source: Node = null

func _ready() -> void:
	_home.pressed.connect(_on_home_pressed)
	if not session_timer.limit_reached.is_connected(_on_limit_reached):
		session_timer.limit_reached.connect(_on_limit_reached)

func _exit_tree() -> void:
	if session_timer != null and session_timer.limit_reached.is_connected(_on_limit_reached):
		session_timer.limit_reached.disconnect(_on_limit_reached)
	_listen_narrator(null)
	_clear_replay_line()

## AppState.goto("lesson", {"node_id": id}) giriş noktası: servisleri uygulamadan alır,
## bitişte sonuç ekranına, ev düğmesinde patikaya geçer.
func enter(args: Dictionary) -> void:
	narrator = app.narrator
	audio = app.audio
	progress = app.progress
	content = app.content
	if session_timer != app.session_timer:
		if session_timer.limit_reached.is_connected(_on_limit_reached):
			session_timer.limit_reached.disconnect(_on_limit_reached)
		session_timer = app.session_timer
		session_timer.limit_reached.connect(_on_limit_reached)
	step_delay = 0.8 * float(app.anim_scale)
	var node_id: String = str(args.get("node_id", ""))
	var review_subject: String = str(args.get("review", ""))
	var subject: String = review_subject if review_subject != "" else node_id.get_slice(".", 1)
	lesson_completed.connect(func(summary: Dictionary) -> void:
		var result: Dictionary = summary.duplicate()
		result["subject"] = subject
		app.goto("result", result))
	home_requested.connect(func() -> void: app.goto("region_path", {"subject": subject}))
	if review_subject != "":
		start_review(app.profile_id, review_subject)
	else:
		start(app.profile_id, node_id)

func start(profile_id: String, node_id: String, rng_seed: int = -1) -> void:
	_seed(rng_seed)
	_review = false
	_begin(profile_id, node_id, content.node(node_id), node_id.get_slice(".", 1))

## Tekrar Bulutu: dersin vadesi gelen çıktılarından karışık turlar (spec §3.4).
## Oynanacak tur yoksa hemen yıldızsız biter.
func start_review(profile_id: String, subject: String, rng_seed: int = -1) -> void:
	_seed(rng_seed)
	_review = true
	_begin(profile_id, "", progress.review_node(profile_id, subject, _rng), subject)

func is_review() -> bool:
	return _review

func _seed(rng_seed: int) -> void:
	if rng_seed >= 0:
		_rng.seed = rng_seed
	else:
		_rng.randomize()

func _begin(profile_id: String, node_id: String, node: Dictionary, subject: String) -> void:
	_profile_id = profile_id
	_node_id = node_id
	_subject = subject
	_node = node
	_queue.clear()
	_requeued.clear()
	_results.clear()
	_skipped.clear()
	_live.clear()
	_pos = -1
	_time_up = false
	_active = true
	_gen += 1
	var gen: int = _gen
	var rounds: Array = _node.get("rounds", [])
	# Tekrar Bulutu'nda Bilge turu yok.
	_bilge_index = -1 if _review else BilgeTurn.bilge_index(node_id, rounds)
	_bilge_round = false
	for i: int in rounds.size():
		_queue.append({"index": i, "round": rounds[i], "retry": false})
	# Uyarı durak başında bir kez kararlaştırılır; tur sayısına yeniden eklenenler girmez (R6).
	_warned = BreakAdvisor.should_warn(int(session_timer.remaining_seconds()), rounds.size())
	_last_round_said = false
	_apply_region(subject)
	_listen_narrator(narrator)
	_replay.set("narrator", narrator)
	_update_dots()
	if _dots != null:
		_dots.call("set_rest_marker", _warned)
	_bilge_pose("wave")
	if _warned:
		await _say("vo.mola.once_bu_durak")
		if _stale(gen):
			return
	await _say(str(_node.get("intro_voice", "")))
	if _stale(gen):
		return
	await _pause()
	if _stale(gen):
		return
	_advance()

## Altyazı balonu üstte: cevap seçenekleri ve sürükleme yuvaları alt yarıdadır.
func subtitle_placement() -> String:
	return "top"

func current_round_index() -> int:
	return _pos

func round_count() -> int:
	return _queue.size()

func current_game() -> MiniGame:
	return _game

## Dersin bölge arka planı anahtarı (konudan); konu tanımsızsa boş.
static func region_bg_key(subject: String) -> String:
	if not ContentDB.SUBJECT_REGION.has(subject):
		return ""
	return "region.%s.bg" % ContentDB.SUBJECT_REGION[subject]

## Arka plan bölge görseli; görsel yoksa sahnenin sıcak düz zemini kalır.
func _apply_region(subject: String) -> void:
	var key: String = region_bg_key(subject)
	_background.texture = AssetRegistry.texture(key) if key != "" else null

func _update_dots() -> void:
	if _dots == null:
		return
	var current: int = _pos if _pos >= 0 and _pos < _queue.size() else -1
	_dots.call("set_progress", clampi(_pos, 0, _queue.size()), current, _queue.size())

## Bilge, anlatıcı bir satır okurken sallanır.
func _listen_narrator(n: Node) -> void:
	var old: Node = _talk_source
	if old != null and is_instance_valid(old):
		if old.has_signal("subtitle_requested") and old.is_connected("subtitle_requested", _on_talk_start):
			old.disconnect("subtitle_requested", _on_talk_start)
		if old.has_signal("line_finished") and old.is_connected("line_finished", _on_talk_end):
			old.disconnect("line_finished", _on_talk_end)
		if old.has_signal("line_stopped") and old.is_connected("line_stopped", _on_talk_stop):
			old.disconnect("line_stopped", _on_talk_stop)
	_talk_source = n
	if n == null:
		return
	if n.has_signal("subtitle_requested"):
		n.connect("subtitle_requested", _on_talk_start)
	if n.has_signal("line_finished"):
		n.connect("line_finished", _on_talk_end)
	if n.has_signal("line_stopped"):
		n.connect("line_stopped", _on_talk_stop)

func _on_talk_start(_text: String) -> void:
	_set_talking(true)

func _on_talk_end(_id: String) -> void:
	_set_talking(false)

func _on_talk_stop() -> void:
	_set_talking(false)

func _set_talking(on: bool) -> void:
	if _bilge != null and is_instance_valid(_bilge):
		_bilge.call("set_talking", on)

## Çalışma zamanı sayacı (test için): bu turdaki yanlış sayısı.
func wrong_count() -> int:
	return _round_wrong

## Runner geri bildirim satırlarını okurken true (cevaplar yok sayılır).
func is_feedback_busy() -> bool:
	return _feedback_busy

func _stale(gen: int) -> bool:
	return gen != _gen or not _active

func _pause() -> void:
	if step_delay > 0.0 and is_inside_tree():
		await get_tree().create_timer(step_delay).timeout

## Satırı okutur ve bitmesini bekler; satır_bitti gelmezse zaman aşımında devam eder.
## Ardışık satırlar böylece birbirini kesmez.
func _say(id: String) -> void:
	if id == "":
		return
	var gen: int = _gen
	var state: Dictionary = {"done": false}
	var cb: Callable = func(finished_id: String) -> void:
		if finished_id == id:
			state["done"] = true
	narrator.line_finished.connect(cb)
	_set_talking(true)
	narrator.say(id)
	var waited: float = 0.0
	while not bool(state["done"]) and waited < SAY_TIMEOUT_SECONDS and gen == _gen and is_inside_tree():
		await get_tree().process_frame
		waited += get_process_delta_time()
	if is_instance_valid(narrator) and narrator.line_finished.is_connected(cb):
		narrator.line_finished.disconnect(cb)
	_set_talking(false)

func _advance() -> void:
	if not _active:
		return
	_pos += 1
	_update_dots()
	if _pos >= _queue.size():
		_complete(_time_up, false)
		return
	if _time_up:
		_complete(true, true)
		return
	if _warned and not _last_round_said and _pos == _queue.size() - 1:
		_last_round_said = true
		var gen: int = _gen
		await _say("vo.mola.son_soru")
		if _stale(gen):
			return
	_load_round(_queue[_pos])

func _load_round(entry: Dictionary) -> void:
	_round_wrong = 0
	_round_helped = false
	_last_answer_frame = -1
	_feedback_busy = false
	_pending_later = false
	_interruptible_voice = ""
	_bilge_round = false
	var gen: int = _gen
	var rd: Dictionary = entry["round"]
	var template_id: String = str(rd.get("template", ""))
	var game: MiniGame = _instantiate(template_id)
	if game == null:
		_skip_round()
		return
	game.narrator = narrator
	game.audio = audio
	# Tekrar turları kendi düğümlerinin çıktılarını taşır.
	var outcomes: PackedStringArray = PackedStringArray(rd.get("outcomes", _node.get("outcomes", [])))
	var adj: int = Mastery.Config.COLD_ADJUST
	if not outcomes.is_empty():
		adj = int(_live_record(outcomes[0]).get("adj", Mastery.Config.COLD_ADJUST))
	var diff: int = Mastery.played_difficulty(int(rd.get("difficulty", 1)), adj)
	var ctx: RoundContext = RoundContext.new()
	ctx.rng.seed = _rng.randi()
	ctx.voice_id = str(rd.get("voice", ""))
	ctx.outcomes = outcomes
	ctx.grade = _lesson_grade()
	ctx.template_id = template_id
	ctx.subject = _subject
	ctx.round_index = _pos
	_area.add_child(game)
	_game = game
	game.answered.connect(_on_answered)
	game.finished.connect(_on_finished)
	game.input_started.connect(_on_input_started)
	# Tekrar dinle her zaman turun yönergesini çalar (son satırı değil).
	_set_replay(ctx.voice_id)
	if SPEAKS_ON_SETUP.has(template_id):
		game.input_locked = true
		await _say(ctx.voice_id)
		if _stale(gen) or _game != game:
			return
		game.setup(rd.get("params", {}), diff, ctx)
	else:
		# Bilge kipi setup'tan önce atanır; şablon hatayı gösteremiyorsa tur normal oynar ve
		# günlük sayaç artmaz. Kurulumda kendi sesini okuyan şablonlar Bilge'ye uygun değildir.
		game.bilge_mode = _bilge_eligible(entry)
		if game.bilge_mode:
			game.runner_hold = true
		game.setup(rd.get("params", {}), diff, ctx)
		if game.bilge_mode and not game.supports_bilge():
			game.bilge_mode = false
			game.runner_hold = false
		_bilge_round = game.bilge_mode
		if _bilge_round:
			await _start_bilge_turn(game, ctx.voice_id, gen)
		else:
			await _say(ctx.voice_id)

## Tur Bilge'nin deneme turu olabilir mi? Özgün (yeniden sorulmayan) Bilge sırası, çocuk bu
## durakta rahat gidiyor ve ayar açık + günlük sınırın altında olmalı (spec B1).
func _bilge_eligible(entry: Dictionary) -> bool:
	if _review or _bilge_index < 0 or bool(entry.get("retry", false)):
		return false
	if int(entry.get("index", -1)) != _bilge_index:
		return false
	var rd: Dictionary = entry["round"]
	var records: Array[Dictionary] = []
	for code: Variant in rd.get("outcomes", _node.get("outcomes", [])):
		records.append(_live_record(str(code)))
	if not BilgeTurn.round_ready(_played_results(), records):
		return false
	return progress.bilge_turn_allowed(_profile_id, session_timer.effective_day())

## Bilge turunun girişi: girdi tutulurken yönerge okunur, sayaç işlenir, Bilge deneme görünümünde
## hatalı cevabını gösterir, anlatıcı çocuğa sorar; sonra girdi bırakılır.
func _start_bilge_turn(game: MiniGame, round_voice: String, gen: int) -> void:
	await _say(round_voice)
	if _stale(gen) or _game != game:
		return
	var day: int = session_timer.effective_day()
	progress.note_bilge_turn(_profile_id, day)
	# Satır sırası güne ve o günkü tur sayısına bağlıdır; rastgele değil.
	_bilge_thanks = ((day + _bilge_turns_today(day) - 1) % BILGE_THANKS_COUNT) + 1
	_set_trial(true)
	await _say(BILGE_LINE_TRY)
	if _stale(gen) or _game != game:
		return
	# bilge_propose _busy'yi açmaz; dokunmaları runner_hold tutar.
	await game.bilge_propose()
	# Deneme görünümü her durumda kapanır (ev düğmesi ve bitiş de ayrıca kapatır).
	_set_trial(false)
	if _stale(gen) or _game != game:
		return
	_set_replay(BILGE_LINE_ASK)
	await _say(BILGE_LINE_ASK)
	if _stale(gen) or _game != game:
		return
	_release(game)

## Profilin bugünkü Bilge turu sayısı (kayıt başka güne aitse 0).
func _bilge_turns_today(day: int) -> int:
	for p: Dictionary in progress.profiles():
		if str(p.get("id", "")) != _profile_id:
			continue
		var rec: Variant = p.get("bilge_turns")
		if rec is Dictionary and int((rec as Dictionary).get("day", -1)) == day:
			return int((rec as Dictionary).get("count", 0))
	return 0

## Bilge'nin deneme görünümü (köşedeki Bilge ortaya gelir, `thinking` pozunu tutar).
func _set_trial(on: bool) -> void:
	if _bilge != null and is_instance_valid(_bilge) and _bilge.has_method("set_trial"):
		_bilge.call("set_trial", on)

func _in_trial() -> bool:
	return _bilge != null and is_instance_valid(_bilge) and _bilge.has_method("is_trial") \
		and bool(_bilge.call("is_trial"))

func _live_record(code: String) -> Dictionary:
	if not _live.has(code):
		_live[code] = progress.outcome_record(_profile_id, code)
	return _live[code]

## Düğüm kimliğindeki sınıf (g<N>.…); tanınmazsa 1.
static func grade_of(node_id: String) -> int:
	var head: String = node_id.get_slice(".", 0)
	if head.length() >= 2 and head.begins_with("g") and head.substr(1).is_valid_int():
		return clampi(int(head.substr(1)), 1, 3)
	return 1

## Dersin sınıfı: düğüm kimliğinden; Tekrar Bulutu'nda (düğüm kimliği yok) profilin sınıfı.
## Bulunamazsa 1.
func _lesson_grade() -> int:
	if _node_id != "":
		return grade_of(_node_id)
	for p: Dictionary in progress.profiles():
		if str(p.get("id", "")) == _profile_id:
			return clampi(int(p.get("grade", 1)), 1, 3)
	return 1

func _instantiate(template_id: String) -> MiniGame:
	if not TemplateRegistry.has(template_id):
		return null
	var path: String = TemplateRegistry.SCENES[template_id]
	if not ResourceLoader.exists(path):
		return null
	var scene: PackedScene = load(path) as PackedScene
	return scene.instantiate() as MiniGame if scene != null else null

## Şablon yüklenemedi: tur atlanır. Çıktı kodu verilmediği için ustalık ve yıldız etkilenmez.
func _skip_round() -> void:
	var r: RoundResult = RoundResult.new()
	r.helped = true
	_skipped[_results.size()] = true
	_results.append(r)
	_game = null
	_after_round()

## Bilge'ye geçici poz verir (süre MotivationConfig.POSE_SECONDS). Deneme görünümünde tutulan
## `thinking` pozu bozulmasın diye geçici poz verilmez.
func _bilge_pose(pose: String) -> void:
	if _in_trial():
		return
	if _bilge != null and is_instance_valid(_bilge) and _bilge.has_method("set_pose"):
		_bilge.call("set_pose", pose, MotivationConfig.POSE_SECONDS)

func _on_answered(correct: bool) -> void:
	if _active and _bilge_round:
		_on_bilge_answered(correct)
		return
	if _active and correct and _bilge != null:
		_bilge.call("cheer")
		# Tur sırasına göre sırayla cheer / happy (rastgele değil, deterministik).
		_bilge_pose("cheer" if _pos % 2 == 0 else "happy")
	# Kesen dokunuş cevap olarak da işlenir (R1).
	_interrupt_instruction()
	if not _active or correct or _feedback_busy:
		return
	var frame: int = Engine.get_process_frames()
	if frame == _last_answer_frame or _round_wrong >= WRONG_FOR_SOLUTION:
		return
	_last_answer_frame = frame
	_round_wrong += 1
	_feedback_busy = true
	var gen: int = _gen
	var game: MiniGame = _game
	var round_voice: String = str((_queue[_pos]["round"] as Dictionary).get("voice", ""))
	# Şablon yanlış cevaptan 0.6 sn sonra kendi kilidini açar; geri bildirim satırları
	# bitene kadar dokunmaları runner tutar (ipucu adımları atlanmasın).
	game.runner_hold = true
	if _round_wrong == 1:
		await _first_wrong(game, round_voice, gen)
	elif _round_wrong == WRONG_FOR_HINT_1:
		_bilge_pose("point_right")
		await _say(progress.general_line(_profile_id, "vo.genel.ipucu"))
		if _stale(gen) or _game != game:
			return
		game.show_hint(1)
		_set_replay(round_voice)
		_release(game)
	else:
		_round_helped = true
		var entry: Dictionary = _queue[_pos]
		var idx: int = int(entry["index"])
		if not bool(entry["retry"]) and not _requeued.has(idx):
			_requeued[idx] = true
			_queue.append({"index": idx, "round": entry["round"], "retry": true})
			_pending_later = true
			_update_dots()
		await _say(progress.general_line(_profile_id, "vo.genel.cozum"))
		if _stale(gen) or _game != game:
			return
		# Çözümü şablon kendisi gösterip turu bitirir; tutma bırakılmaz.
		game.show_hint(2)
		_feedback_busy = false

## Bilge turunda cevap: doğruyla tur bittiyse Bilge teşekkür eder; yanlışta "tekrar dene" ve
## yanlış sesi yok, 1. yanlışta "birlikte bakalım" + ipucu, 2. yanlışta çözüm (sona ekleme yok).
func _on_bilge_answered(correct: bool) -> void:
	var game: MiniGame = _game
	if game == null:
		return
	if correct:
		if game.is_done():
			_bilge_resolve(game)
		return
	if _feedback_busy:
		return
	var frame: int = Engine.get_process_frames()
	if frame == _last_answer_frame or _round_wrong >= BILGE_WRONG_FOR_SOLUTION:
		return
	_last_answer_frame = frame
	_round_wrong += 1
	_feedback_busy = true
	var gen: int = _gen
	game.runner_hold = true
	if _round_wrong < BILGE_WRONG_FOR_SOLUTION:
		_bilge_pose("point_right")
		await _say(BILGE_LINE_LOOK)
		if _stale(gen) or _game != game:
			return
		game.show_hint(1)
		_release(game)
	else:
		_round_helped = true
		await _say(progress.general_line(_profile_id, "vo.genel.cozum"))
		if _stale(gen) or _game != game:
			return
		# Çözüm şablonun doğru cevabıyla gelir; tur yine _bilge_resolve ile biter.
		game.show_hint(2)
		_feedback_busy = false

## Bilge turu doğru cevapla bitti: yardımsızsa Bilge şaşırır, teşekkür eder, sevinir ve doğru
## cevabı ipucu düzeneğiyle anlatır; yardımlıysa doğrudan biter.
func _bilge_resolve(game: MiniGame) -> void:
	if _round_helped or game.helped:
		game.bilge_finish()
		return
	var gen: int = _gen
	_bilge_pose("surprised")
	await _say(BILGE_LINE_THANKS % _bilge_thanks)
	if _stale(gen) or _game != game:
		return
	if _bilge != null and is_instance_valid(_bilge):
		_bilge.call("cheer")
	_bilge_pose("cheer")
	await game.bilge_explain()
	if _stale(gen) or _game != game:
		return
	game.bilge_finish()

## R1 ilk yanlış: "tekrar dene" kesilmez ve beklenir. 1. sınıfta yönerge ve hedef uyaran
## bitince bırakılır; 2.–3. sınıfta yönerge başlar, release_delay sonra bırakılır ve yönerge
## sürerken gelen cevap ya da sürükleme başlangıcı onu keser.
func _first_wrong(game: MiniGame, round_voice: String, gen: int) -> void:
	_bilge_pose("thinking")
	audio.play_sfx("sfx.wrong")
	await _say("vo.genel.tekrar_dene_%d" % _rng.randi_range(1, RETRY_VOICE_COUNT))
	if _stale(gen) or _game != game:
		return
	var grade: int = _lesson_grade()
	var delay: float = InterruptPolicy.release_delay(grade)
	if delay < 0.0:
		await _say(round_voice)
		if _stale(gen) or _game != game:
			return
		if InterruptPolicy.replays_stimulus(grade):
			await game.replay_stimulus()
			if _stale(gen) or _game != game:
				return
	elif round_voice != "":
		# Yönerge bitince de dolu kalır: tekrar dinle ile yeniden çalınan yönergeyi de sonraki
		# cevap keser (R1'e uygun); is_speaking yalnızca gerçekten çalan satırı kestirir.
		_interruptible_voice = round_voice
		_set_talking(true)
		narrator.say(round_voice)
		if is_inside_tree():
			await get_tree().create_timer(delay).timeout
		if _stale(gen) or _game != game:
			return
	_set_replay(round_voice)
	_release(game)

## Şablon sürükleme ya da izleme başlattı: süren yönerge kesilir (R1).
func _on_input_started() -> void:
	_interrupt_instruction()

## Kesilebilir yönerge hâlâ okunuyorsa keser. Girdi tutulurken (geri bildirim sürerken) hiçbir
## satır kesilmez; yönerge kendiliğinden bitmiş ya da başka satırla değişmişse dokunulmaz.
func _interrupt_instruction() -> void:
	if not _active or _feedback_busy or _interruptible_voice == "":
		return
	var id: String = _interruptible_voice
	_interruptible_voice = ""
	if narrator.is_speaking(id):
		narrator.interrupt()

## Dersten çıkınca tekrar dinle yeniden son satırı çalar (diğer ekranlar kendi satırını).
## Yalnızca bu sahnenin ayarladığı satır temizlenir; yeni sahne kendi satırını koymuş olabilir.
func _clear_replay_line() -> void:
	if narrator != null and is_instance_valid(narrator) and narrator.has_method("clear_replay_line"):
		narrator.clear_replay_line(_replay_id)
	_replay_id = ""

func _set_replay(id: String) -> void:
	_replay_id = id
	narrator.set_replay_line(id)

func _release(game: MiniGame) -> void:
	_feedback_busy = false
	game.runner_hold = false

func _on_finished(result: RoundResult) -> void:
	if not _active:
		return
	var r: RoundResult = RoundResult.new()
	r.attempts = result.attempts
	r.wrong = _round_wrong
	r.helped = _round_helped or result.helped
	r.outcomes = result.outcomes
	r.multi_step = result.multi_step
	r.bilge = _bilge_round
	_results.append(r)
	var value: float = Mastery.result_value(r.wrong + 1, r.helped)
	for code: String in r.outcomes:
		Mastery.apply_result(_live_record(code), value)
	_after_round(_game.last_praise_id if _game != null else "")

## praise_id: turun övgü satırı; bitmesi (en çok PRAISE_WAIT_MAX_S) beklenir, sonraki satır
## onu kesmez (R3). Sözsüz turda ("") beklenmez.
func _after_round(praise_id: String = "") -> void:
	var gen: int = _gen
	await _wait_praise(praise_id)
	if _stale(gen):
		return
	if _time_up:
		_remove_game()
		_complete(true, _pos + 1 < _queue.size())
		return
	if _pending_later:
		_pending_later = false
		await _say(progress.general_line(_profile_id, "vo.genel.sonra_tekrar"))
		if _stale(gen):
			return
	await _pause()
	if _stale(gen):
		return
	_remove_game()
	_advance()

## Övgü satırı hâlâ okunuyorsa bitmesini bekler (üst sınır MotivationConfig.PRAISE_WAIT_MAX_S).
func _wait_praise(id: String) -> void:
	if id == "" or not is_inside_tree():
		return
	var gen: int = _gen
	var waited: float = 0.0
	while narrator.is_speaking(id) and waited < MotivationConfig.PRAISE_WAIT_MAX_S and gen == _gen and is_inside_tree():
		await get_tree().process_frame
		waited += get_process_delta_time()

func _remove_game() -> void:
	if _game != null and is_instance_valid(_game):
		_game.queue_free()
	_game = null

func _on_limit_reached() -> void:
	_time_up = true

func _on_home_pressed() -> void:
	if not _active:
		return
	_active = false
	_gen += 1
	_set_trial(false)
	_remove_game()
	_clear_replay_line()
	# Oynanan turların ustalığı kaybolmaz; yıldız ve ödül yalnızca tam derste verilir (R8).
	if _any_played():
		if _review:
			progress.record_review(_profile_id, _played_results(), true)
		else:
			progress.record_partial(_profile_id, _node_id, _played_results())
	home_requested.emit()

## partial: süre dolduğu için kuyruk bitmeden duruldu; yalnızca ustalık kaydedilir.
func _complete(time_up: bool, partial: bool) -> void:
	_active = false
	_gen += 1
	_set_trial(false)
	var summary: Dictionary = {"stars": 0, "new_sticker": "", "unlocked": "", "new_decor": ""}
	if _review:
		if _any_played():
			summary = progress.record_review(_profile_id, _played_results(), partial)
	elif partial:
		if not _results.is_empty():
			progress.record_partial(_profile_id, _node_id, _results)
	elif _any_played():
		summary = progress.record_node(_profile_id, _node_id, _results)
	summary["node_id"] = _node_id
	summary["time_up"] = time_up
	summary["partial"] = partial
	summary["saved"] = partial and _any_played()
	summary["review"] = _review
	summary["last_stop"] = _warned
	_clear_replay_line()
	lesson_completed.emit(summary)

## En az bir tur gerçekten oynandı mı? (Hepsi atlandıysa yıldız/çıkartma/kilit açma yok.)
func _any_played() -> bool:
	for i: int in _results.size():
		if not _skipped.has(i):
			return true
	return false

## Atlanan turlar hariç sonuçlar (tekrar kaydı için).
func _played_results() -> Array[RoundResult]:
	var out: Array[RoundResult] = []
	for i: int in _results.size():
		if not _skipped.has(i):
			out.append(_results[i])
	return out
