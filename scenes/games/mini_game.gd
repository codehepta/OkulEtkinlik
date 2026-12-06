class_name MiniGame
extends Control
## Bütün mini oyun şablonlarının ortak tabanı (spec §4.4).
## Ortak davranış: cevap sonrası kilit, doğru cevap geri bildirimi, RoundResult üretimi.

## Her deneme sonrası.
signal answered(correct: bool)
## Tur bitti.
signal finished(result: RoundResult)
## Çocuk bir cevap girdisine başladı (sürükleme ya da izleme başladı); cevap değildir.
## Runner bununla süren yönergeyi keser (R1).
signal input_started

const BASE_SIZE: Vector2 = Vector2(1920, 1080)
const CORRECT_LOCK_SECONDS: float = 0.8
const WRONG_LOCK_SECONDS: float = 0.6
const REDUCED_LOCK_SECONDS: float = 0.3
const POP_SECONDS: float = 0.1
## Doğru sesinin perdesi tur sırasına göre döner (R11); seriyle yükselmez.
const CORRECT_PITCHES: Array[float] = [1.0, 1.06, 0.95]
const CHECK_MARK_SIZE: float = 96.0
## Bilge işareti: öğenin üstüne gelen halka ve tüy.
const BILGE_MARK_DROP: float = 140.0
const BILGE_MARK_BOUNCE: float = 14.0

## Girdi kilitliyken şablon dokunmaları yok saymalıdır.
var input_locked: bool = false
## Dersi yöneten (LessonRunner) geri bildirim satırlarını okurken tutar; şablonun kendi
## kilit zamanlayıcısı bunu açamaz. Yalnızca runner değiştirir.
var runner_hold: bool = false
## Anlatıcı ve ses yöneticisi; testlerde sahte düğümle değiştirilir.
var narrator: Node = Narrator
var audio: Node = AudioDirector

var difficulty: int = 1
var ctx: RoundContext = RoundContext.new()
var attempts: int = 0
var wrong_count: int = 0
var helped: bool = false

## Bu turda söylenen övgü satırı ("" = söylenmedi, sözsüz tur); runner sonraki satırı bunun
## bitmesine kadar bekletir (R3).
var last_praise_id: String = ""

## Bilge kipi: Bilge hatalı bir cevap önerir, çocuk düzeltir. Runner `setup`'tan ÖNCE atar.
## Açıkken tur biterken övgü söylenmez ve `finished` kendiliğinden yayılmaz (bilge_finish).
var bilge_mode: bool = false

var _done: bool = false
var _busy: bool = false
var _lock_gen: int = 0
var _bilge_finished: bool = false
## Son söylenen övgü satırı (art arda aynısı gelmesin diye turlar arası paylaşılır).
static var _last_praise: String = ""

func setup(_params: Dictionary, _difficulty: int, _ctx: RoundContext) -> void:
	pass

## 1: ipucu, 2: çözümü göster.
func show_hint(_level: int) -> void:
	pass

static func validate_params(_p: Dictionary) -> Array[String]:
	return []

## İlk yanlıştan sonra hedef uyaranı (ses, sözcük) yeniden çalar ve bitmesini bekler (R1,
## 1. sınıf). Varsayılan: uyaran yok, hemen döner. Çağıran her zaman `await` eder.
func replay_stimulus() -> void:
	pass

## Bu şablon Bilge kipini destekler mi? `setup`'tan sonra çağrılır. Varsayılan: hayır.
func supports_bilge() -> bool:
	return false

## Bilge'nin hatalı cevabını şablonun içinde yavaşça gösterir (`await` edilir). Cevap sayılmaz:
## `answered` yaymaz, sayaçları değiştirmez, yanlış sesi çalmaz. Varsayılan: boş.
func bilge_propose() -> void:
	pass

## Doğru cevaptan sonra (`_done` iken de) ipucu-1 görselini oynatır (`await` edilir). Varsayılan: boş.
func bilge_explain() -> void:
	pass

## Tur doğru cevapla bitti mi? (Bilge kipinde `answered(true)` çok adımlı şablonlarda ara
## adımlarda da gelir; runner turun bittiğini bununla ayırır.)
func is_done() -> bool:
	return _done

## Bilge kipinde turu bitirir; `finished` tur başına yalnızca bir kez yayılır.
func bilge_finish() -> void:
	if _bilge_finished:
		return
	_bilge_finished = true
	finished.emit(_make_result())

## Sürükleme ya da izleme başladığında şablonlar çağırır.
func _notify_input_started() -> void:
	input_started.emit()

## Övgü anahtarını etkileyen şablon kipi (ör. saat/para); varsayılan boş.
func _praise_mode() -> String:
	return ""

## Çok adımlı şablonlar (her doğru adım answered(true) yayar) true döner.
func _is_multi_step() -> bool:
	return false

## Girdiyi verilen süre boyunca kilitler, sonra açar.
func _lock_input(seconds: float) -> void:
	input_locked = true
	if not is_inside_tree():
		input_locked = false
		return
	_lock_gen += 1
	var gen: int = _lock_gen
	await get_tree().create_timer(seconds).timeout
	if gen == _lock_gen and not _done:
		input_locked = false

## Ortak başlangıç: parametre dışı durumu saklar.
func _init_round(difficulty_value: int, context: RoundContext) -> void:
	difficulty = difficulty_value
	ctx = context
	attempts = 0
	wrong_count = 0
	helped = false
	_done = false
	_busy = false
	_bilge_finished = false
	input_locked = false

## Dokunma kabul edilebilir mi?
func _can_input() -> bool:
	return not (input_locked or runner_hold or _busy or _done)

func _reduce_motion() -> bool:
	var settings: Variant = SaveService.data.get("settings", {})
	return settings is Dictionary and bool((settings as Dictionary).get("reduce_motion", false))

## Sol tık ya da dokunma basışı mı?
## Basış: sol fare tuşu ya da dokunma. Telefonda bir dokunuş, dokunma olayının yanında taklit bir
## fare olayı da üretir (emulate_mouse_from_touch); ikisini birden saymamak için taklit açıkken
## dokunma olayı yok sayılır, basış fare olayından gelir.
static func is_press(event: InputEvent) -> bool:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		return mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		return not bool(ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch", true))
	return false

## Dokunma geri bildirimi: ses + 0.1 sn ölçek "pop".
func _tap_feedback(c: Control) -> void:
	audio.play_sfx("sfx.tap")
	if _reduce_motion():
		return
	c.pivot_offset = c.size / 2.0
	var tw: Tween = c.create_tween()
	tw.tween_property(c, "scale", Vector2(1.1, 1.1), POP_SECONDS / 2.0)
	tw.tween_property(c, "scale", Vector2.ONE, POP_SECONDS / 2.0)

## Yumuşak parlama (yanıp sönme yok): hafif büyüme + aydınlanma.
func _glow(c: Control) -> void:
	c.pivot_offset = c.size / 2.0
	var tw: Tween = c.create_tween().set_parallel(true)
	tw.tween_property(c, "modulate", Color(1.25, 1.25, 0.9), 0.4)
	if not _reduce_motion():
		tw.tween_property(c, "scale", Vector2(1.08, 1.08), 0.4)

## Doğru cevabın yanına hareketsiz onay işareti koyar (tur bitince c ile birlikte silinir).
## Hareket azaltılmamışsa bir kez küçük, sıcak renkli bir kıvılcım patlar.
func _mark_correct(c: Control) -> void:
	if c == null or not is_instance_valid(c):
		return
	var mark: TextureRect = TextureRect.new()
	mark.texture = AssetRegistry.texture("ui.check")
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mark.custom_minimum_size = Vector2(CHECK_MARK_SIZE, CHECK_MARK_SIZE)
	mark.size = mark.custom_minimum_size
	mark.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	mark.offset_left = -CHECK_MARK_SIZE
	mark.offset_bottom = CHECK_MARK_SIZE
	mark.offset_right = 0.0
	mark.offset_top = 0.0
	c.add_child(mark)
	if _reduce_motion():
		return
	var p: CPUParticles2D = CPUParticles2D.new()
	p.one_shot = true
	p.emitting = true
	p.amount = 10
	p.lifetime = 0.4
	p.explosiveness = 1.0
	p.direction = Vector2.UP
	p.spread = 180.0
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 120.0
	p.gravity = Vector2.ZERO
	p.scale_amount_min = 3.0
	p.scale_amount_max = 6.0
	p.color = Color("f2b95c")
	p.position = Vector2(c.size.x - CHECK_MARK_SIZE / 2.0, CHECK_MARK_SIZE / 2.0)
	c.add_child(p)
	if p.is_inside_tree():
		get_tree().create_timer(p.lifetime + 0.1).timeout.connect(p.queue_free)

## Bilge'nin seçtiği öğenin üstüne kodla çizilmiş, yazısız bir işaret koyar (Bilge renginde halka
## ve küçük tüy). Hareket azaltılmamışsa BILGE_SLOW_STEP_S sürede yukarıdan süzülüp oturur ve
## hafifçe zıplar; azaltılmışsa anında belirir. Dokunmayı yutmaz, öğeyle birlikte silinir.
func _bilge_mark(c: Control) -> Control:
	if c == null or not is_instance_valid(c):
		return null
	var mark: Control = Control.new()
	mark.name = "BilgeMark"
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark.size = Vector2(maxf(c.size.x, 96.0), maxf(c.size.y, 96.0))
	mark.draw.connect(_draw_bilge_mark.bind(mark))
	c.add_child(mark)
	mark.queue_redraw()
	if _reduce_motion():
		return mark
	mark.position = Vector2(0.0, -BILGE_MARK_DROP)
	mark.modulate.a = 0.0
	var tw: Tween = mark.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mark, "modulate:a", 1.0, MotivationConfig.BILGE_SLOW_STEP_S * 0.4)
	tw.tween_property(mark, "position:y", 0.0, MotivationConfig.BILGE_SLOW_STEP_S) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	# Süzülme + solma paralel; zıplama bunlardan sonra, kendi aralarında sırayla.
	tw.chain().set_parallel(false)
	tw.tween_property(mark, "position:y", -BILGE_MARK_BOUNCE, 0.12) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(mark, "position:y", 0.0, 0.18) \
		.set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	return mark

func _draw_bilge_mark(mark: Control) -> void:
	var center: Vector2 = mark.size / 2.0
	var radius: float = minf(mark.size.x, mark.size.y) / 2.0 - 4.0
	mark.draw_arc(center, radius, 0.0, TAU, 48, Color(ClayStyle.TEAL, 0.95), 8.0, true)
	# Sağ üstte küçük tüy: iki yaprak biçimli çokgen ve gövde çizgisi.
	var base: Vector2 = center + Vector2(radius * 0.7, -radius * 0.7)
	var feather: PackedVector2Array = PackedVector2Array([
		base, base + Vector2(10.0, -26.0), base + Vector2(34.0, -44.0),
		base + Vector2(30.0, -16.0), base + Vector2(14.0, -2.0)])
	mark.draw_colored_polygon(feather, ClayStyle.TEAL)
	mark.draw_line(base, base + Vector2(30.0, -40.0), ClayStyle.IVORY, 3.0, true)

## Bir cevabı işler: sayaçlar, sinyal, kilit ve (tur bittiyse) övgü + finished.
func _submit_answer(correct: bool, round_done: bool = true) -> void:
	if _done:
		return
	attempts += 1
	if not correct:
		wrong_count += 1
	var finishing: bool = correct and round_done
	if finishing:
		_done = true
	input_locked = true
	_lock_gen += 1
	var gen: int = _lock_gen
	answered.emit(correct)
	if correct:
		# Perde tur sırasına bağlıdır, seri uzadıkça yükselmez (baskı yok).
		audio.play_sfx("sfx.correct", CORRECT_PITCHES[ctx.round_index % CORRECT_PITCHES.size()])
	if finishing and bilge_mode:
		# Bilge kipinde övgü söylenmez; tur bilge_finish ile biter.
		last_praise_id = ""
	elif finishing:
		var key: String = PraisePicker.praise_key(ctx.template_id, _praise_mode(), ctx.subject)
		var line: String = PraisePicker.pick(key, wrong_count, helped, ctx.round_index, _last_praise, ctx.rng)
		if line != "":
			_last_praise = line
			last_praise_id = line
			narrator.say(line)
	var seconds: float = CORRECT_LOCK_SECONDS
	if not correct:
		seconds = REDUCED_LOCK_SECONDS if _reduce_motion() else WRONG_LOCK_SECONDS
	await _wait(seconds)
	if finishing and not bilge_mode:
		finished.emit(_make_result())
	elif not finishing and gen == _lock_gen:
		input_locked = false

func _make_result() -> RoundResult:
	var r: RoundResult = RoundResult.new()
	r.attempts = attempts
	r.wrong = wrong_count
	r.helped = helped
	r.outcomes = ctx.outcomes
	r.multi_step = _is_multi_step()
	return r

func _wait(seconds: float) -> void:
	if is_inside_tree():
		await get_tree().create_timer(seconds).timeout
