extends Control
## Patikadaki yapım alanı ve dokunarak inşa (240×240).
## Alan kipi ("plot"): kazıklar ve küçük malzeme yığını; dokununca çekiç sesi ve küçük toz bulutu
## (hareket azaltılınca toz yok), "Burada bir şey yapılacak." profile bir kez söylenir. Yığın
## büyümez, yapının görseli ya da silüeti hiç gösterilmez.
## İnşa kipi ("build"): her dokunuşta yapı aşağıdan yukarı bir parça daha görünür (kırpma).
## 0,25 sn'den hızlı dokunuş yok sayılır; dokunulmazsa BUILD_AUTO_S sonra kendiliğinden biter.
## respectful yapıda dokunuş beklenmez: yapı 1 sn içinde sessizce belirir, kutlama sesi yoktur.
## Ek parça kipi ("addon"): alan mevcut yapının üstüne konur (kazık ve yığın görünmez); tek dokunuşla
## ya da BUILD_AUTO_S sonra ek parça katmanı ortasından büyür (hareket azaltılınca anında), sonra
## kutlama sesi. respectful yapıda ek parça (çiçekler) dokunuşsuz ve sessizce belirir.

signal completed

const SIZE: float = 240.0
const PLOT_KEY: String = "map.yapim_alani"
const PLOT_LINE: String = "vo.yapi.alan"
## Çekiç sesi bu süre içinde baştan başlatılmaz (ses çalarken yeni dokunuş).
const HAMMER_WINDOW_S: float = 0.6
## Bir parçanın görünme süresi (hareket azaltılınca anında).
const REVEAL_S: float = 0.2
## Kendiliğinden tamamlanınca kalan parçaların hızlı görünme süresi.
const AUTO_REVEAL_S: float = 0.5
## Ek parçanın büyüme süresi (tek sefer; hareket azaltılınca anında).
const ADDON_GROW_S: float = 0.35
const LANDMARK_ADDON: GDScript = preload("res://scenes/components/landmark_addon.gd")
## respectful yapının belirme süresi (1 sn'den kısa).
const RESPECTFUL_APPEAR_S: float = 0.8
const DUST_SECONDS: float = 0.5
const DUST_PUFFS: int = 4
const DUST_SIZE: float = 44.0

var app: Node = AppState
## Süre çarpanı (1 = normal): kendiliğinden tamamlanma ve belirme süreleri; testlerde kısaltılır.
## Hızlı dokunuş sınırı gerçek zamandır, çarpandan etkilenmez.
var time_scale: float = 1.0
## "plot" (yapım alanı) | "build" (inşa) | "addon" (ek parça). setup'tan önce verilir.
var mode: String = "plot"

var _image_key: String = ""
var _respectful: bool = false
var _reduce: bool = false
var _started: bool = false
var _complete: bool = false
var _taps: int = 0
var _needed: int = MotivationConfig.BUILD_TAPS
var _target: float = 0.0
var _shown: float = 0.0
var _last_tap_ms: int = -1000000
var _last_hammer_ms: int = -1000000
var _idle_s: float = 0.0
var _appear_s: float = 0.0
var _dust: int = 0
var _plot_image: Control = null
var _clip: Control = null
var _building: Control = null
var _addon: Control = null
var _tween: Tween = null

func _ready() -> void:
	custom_minimum_size = Vector2(SIZE, SIZE)
	size = Vector2(SIZE, SIZE)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_plot_image = $Plot as Control
	_plot_image.set("key", PLOT_KEY)
	_clip = $Clip as Control
	_building = $Clip/Building as Control
	_building.visible = false
	# Ek parça mevcut yapının üstünde büyür: kazık ve yığın yapıyı örtmez.
	_plot_image.visible = mode != "addon"
	_apply_reveal()
	gui_input.connect(_on_gui_input)

## Alanı ya da inşayı başlatır. Alan kipinde image_key kullanılmaz (gelecekteki yapı görünmez).
func setup(image_key: String, respectful: bool, reduce_motion: bool) -> void:
	_respectful = respectful
	_reduce = reduce_motion
	_needed = MotivationConfig.BUILD_TAPS_REDUCED if reduce_motion else MotivationConfig.BUILD_TAPS
	_taps = 0
	_idle_s = 0.0
	_appear_s = 0.0
	_complete = false
	_target = 0.0
	_shown = 0.0
	if mode == "build":
		_image_key = image_key
		_building.set("key", image_key)
		_building.visible = true
		_building.modulate.a = 0.0 if respectful and not reduce_motion else 1.0
		mouse_filter = Control.MOUSE_FILTER_IGNORE if respectful else Control.MOUSE_FILTER_STOP
	else:
		_image_key = ""
		_building.visible = false
	_apply_reveal()
	_started = true

## Ek parça inşasını başlatır: sınıfın ek parça katmanı (LandmarkAddon) tek dokunuşla büyür.
func setup_addon(grade: int, respectful: bool, reduce_motion: bool) -> void:
	mode = "addon"
	_plot_image.visible = false
	if _addon == null:
		_addon = LANDMARK_ADDON.new() as Control
		add_child(_addon)
	_addon.call("setup", grade, respectful)
	_addon.pivot_offset = Vector2(SIZE, SIZE) / 2.0
	_addon.modulate.a = 0.0 if respectful and not reduce_motion else 1.0
	setup("", respectful, reduce_motion)
	_needed = 1
	mouse_filter = Control.MOUSE_FILTER_IGNORE if respectful else Control.MOUSE_FILTER_STOP

## Alan dokunuşa hazır mı (inşa kipinde setup'tan sonra).
func started() -> bool:
	return _started

func taps_done() -> int:
	return _taps

func is_complete() -> bool:
	return _complete

## Yapının görünen oranı (0–1, hedef değer; parça tweeni sürse de son değer).
func reveal() -> float:
	return _target

## Bu alanda çıkan toz bulutu sayısı (hareket azaltılınca hep 0).
func dust_count() -> int:
	return _dust

func tap() -> void:
	if not _started or _complete:
		return
	if mode == "plot":
		_tap_plot()
		return
	if _respectful:
		return
	var now: int = Time.get_ticks_msec()
	if now - _last_tap_ms < int(MotivationConfig.BUILD_TAP_GAP_S * 1000.0):
		return
	_last_tap_ms = now
	_taps += 1
	_idle_s = 0.0
	if mode == "addon":
		_reveal_to(1.0, ADDON_GROW_S)
	else:
		app.audio.play_sfx("sfx.build_step")
		_reveal_to(float(_taps) / float(_needed))
	if _taps >= _needed:
		_finish()

func _on_gui_input(event: InputEvent) -> void:
	# Dokunma + taklit fare çift sayılmasın: projenin ortak yardımcısı.
	if MiniGame.is_press(event):
		accept_event()
		tap()

func _process(delta: float) -> void:
	if not _started or _complete or mode == "plot":
		return
	if _respectful:
		_appear_s += delta
		var dur: float = 0.0 if _reduce else RESPECTFUL_APPEAR_S * time_scale
		var f: float = 1.0 if dur <= 0.0 else clampf(_appear_s / dur, 0.0, 1.0)
		(_addon if mode == "addon" else _building).modulate.a = f
		_target = f
		_shown = 1.0
		_apply_reveal()
		if f >= 1.0:
			_finish()
		return
	_idle_s += delta
	if _idle_s >= MotivationConfig.BUILD_AUTO_S * time_scale:
		_reveal_to(1.0, AUTO_REVEAL_S)
		_finish()

## Alan kipi: çekiç sesi (çalarken baştan başlamaz), küçük toz bulutu, ilk kez "alan" satırı.
func _tap_plot() -> void:
	var now: int = Time.get_ticks_msec()
	if now - _last_hammer_ms < int(HAMMER_WINDOW_S * 1000.0):
		return
	_last_hammer_ms = now
	app.audio.play_sfx("sfx.hammer")
	if not _reduce:
		_puff()
	if app.progress.say_once(app.profile_id, PLOT_LINE):
		app.narrator.say(PLOT_LINE)

## Dokunuş alınmaz olur; son parça görünür görünmez kutlama sesi ve `completed`
## (hareket azaltılınca beklemeden).
func _finish() -> void:
	_complete = true
	if _tween != null and _tween.is_valid() and _tween.is_running():
		await _tween.finished
		if not is_inside_tree():
			return
	if not _respectful:
		app.audio.play_sfx("sfx.build_done")
	completed.emit()

## Görünen oranı hedefe taşır; hareket azaltılınca ya da süre 0 ise anında.
func _reveal_to(f: float, base_secs: float = REVEAL_S) -> void:
	_target = clampf(f, 0.0, 1.0)
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var secs: float = base_secs * time_scale
	if _reduce or secs <= 0.0 or not is_inside_tree():
		_shown = _target
		_apply_reveal()
		return
	_tween = create_tween()
	_tween.tween_method(func(v: float) -> void:
		_shown = v
		_apply_reveal(), _shown, _target, secs)

## Kırpma kutusu alttan _shown kadar yükselir; yapı görseli altta sabit kalır. Ek parça kipinde
## katman _shown ölçeğinde (ortasından) büyür.
func _apply_reveal() -> void:
	if _addon != null:
		_addon.visible = _shown > 0.0
		_addon.scale = Vector2.ONE * maxf(_shown, 0.01)
	if _clip == null:
		return
	var h: float = SIZE * _shown
	_clip.position = Vector2(0.0, SIZE - h)
	_clip.size = Vector2(SIZE, h)
	_building.position = Vector2(0.0, -(SIZE - h))
	_building.size = Vector2(SIZE, SIZE)

## Küçük toz bulutu: birkaç yumuşak kil topağı dışa açılıp söner (tek sefer, parlama yok).
func _puff() -> void:
	_dust += 1
	var base: Vector2 = Vector2(SIZE / 2.0, SIZE * 0.78)
	for i: int in DUST_PUFFS:
		var p: Panel = Panel.new()
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.size = Vector2(DUST_SIZE, DUST_SIZE)
		p.position = base - p.size / 2.0
		p.add_theme_stylebox_override("panel", ClayStyle.soft_box(Color(ClayStyle.SAND, 0.85), int(DUST_SIZE / 2.0)))
		add_child(p)
		var ang: float = PI + PI * (float(i) + 0.5) / float(DUST_PUFFS)
		var to: Vector2 = p.position + Vector2(cos(ang), sin(ang)) * SIZE * 0.25
		var tw: Tween = p.create_tween().set_parallel()
		tw.tween_property(p, "position", to, DUST_SECONDS)
		tw.tween_property(p, "modulate:a", 0.0, DUST_SECONDS)
		tw.chain().tween_callback(p.queue_free)
