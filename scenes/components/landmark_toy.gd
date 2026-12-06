extends Control
## Bir yapının ya da süsün dokunma tepkilerini oynatan oyuncak bileşeni. Her dokunuş sıradaki
## adımı oynatır (ToySteps). Adım sürerken gelen dokunuş yok sayılır. Hareket azaltılınca dönme,
## sallanma ve gezen konuk yerine kısa renk vurgusu verilir; hiçbir adım saniyede 3'ten fazla
## parlamaz (her adım en çok bir parlama ve en az ~0,25 sn meşgul).

signal tapped

const BUSY_SECONDS: float = 0.8
const SOUND_BUSY_SECONDS: float = 0.25
const LIGHT_BUSY_SECONDS: float = 0.35
const SOUND_WINDOW_SECONDS: float = 0.8
const ACCENT_SECONDS: float = 0.4
const VISITOR_SECONDS: float = 0.8
const VISITOR_STILL_SECONDS: float = 0.6
const VISITOR_SIZE: float = 96.0
const ASSET_IMAGE: PackedScene = preload("res://scenes/components/asset_image.tscn")
const LANDMARK_ADDON: GDScript = preload("res://scenes/components/landmark_addon.gd")
const LIT_COLOR: Color = Color(1.3, 1.25, 1.0)
const ACCENT_COLOR: Color = Color(1.3, 1.3, 1.1)

var app: Node = AppState
var audio: Node = AudioDirector
## Süre çarpanı (1 = normal); testlerde kısaltılır.
var time_scale: float = 1.0
## false ise dokunuşu bileşen kendisi dinlemez; sahip (ör. Ağaç Evi: dokun/sürükle ayrımı)
## tap() çağırır.
var auto_tap: bool = true

var _steps: Array = []
var _index: int = 0
var _lit: bool = false
var _busy_until_ms: int = 0
var _visitors: PackedStringArray = PackedStringArray()
var _visitor_index: int = 0
var _sfx_last_ms: Dictionary = {}
var _spin_key: String = ""
var _image: Control = null
var _spin_image: Control = null
var _tween: Tween = null
var _visitor_node: Control = null
## Ek parça katmanları (sınıf sırasıyla), onları taşıyan kap ve sınıfları.
var _addons: Array[Control] = []
var _addon_host: Control = null
var _addon_grades: Array[int] = []

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var min_side: float = float(MotivationConfig.TOY_MIN_TARGET)
	custom_minimum_size = custom_minimum_size.max(Vector2(min_side, min_side))
	_image = $Image as Control
	_image.resized.connect(_center_pivot)
	resized.connect(_center_pivot)
	_center_pivot()
	gui_input.connect(_on_gui_input)

func setup(image_key: String, steps: Array, spin_key: String = "", visitors: PackedStringArray = PackedStringArray()) -> void:
	_steps = steps.duplicate()
	_spin_key = spin_key
	_visitors = visitors
	_index = 0
	_lit = false
	_visitor_index = 0
	_busy_until_ms = 0
	_kill_tween()
	mouse_filter = Control.MOUSE_FILTER_STOP if not _steps.is_empty() else Control.MOUSE_FILTER_IGNORE
	if _image == null:
		_image = $Image as Control
	_image.set("key", image_key)
	_set_tint(Color.WHITE)
	_set_sway(0.0)
	if _spin_image != null:
		_spin_image.queue_free()
		_spin_image = null
	# Dönen katman yalnızca görseli varken kurulur: yer tutucusu yapının yer tutucusunu örtüp
	# onun üstünde dönmesin. Görsel yokken dönme adımı yapının kendisini döndürür.
	if spin_key != "" and AssetRegistry.texture(spin_key) != null:
		_spin_image = ASSET_IMAGE.instantiate() as Control
		_spin_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_spin_image.set("key", spin_key)
		_spin_image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_spin_image.resized.connect(_center_pivot)
		add_child(_spin_image)
		_raise_addons()
		_center_pivot()

## Ek parça katmanlarını kurar (sınıf sırasıyla); öncekiler kalkar. Katmanlar görselle aynı yerde
## ve boyda, ayrı bir kapta durur: dönen katmanın da üstünde çizilir, görselle aynı renk vurgusunu
## alır ama dönme ya da sallanmayla hareket etmez; dokunuş almaz. Kap ilk ek parçada kurulur.
func set_addons(grades: Array[int], respectful: bool) -> void:
	for a: Control in _addons:
		if is_instance_valid(a):
			a.queue_free()
	_addons.clear()
	_addon_grades = grades.duplicate()
	if grades.is_empty():
		return
	if _addon_host == null:
		_addon_host = Control.new()
		_addon_host.name = "Addons"
		_addon_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_addon_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_addon_host.resized.connect(_center_pivot)
		add_child(_addon_host)
		_center_pivot()
	_raise_addons()
	_addon_host.modulate = _image.modulate if _image != null else Color.WHITE
	for g: int in grades:
		var layer: Control = LANDMARK_ADDON.new() as Control
		_addon_host.add_child(layer)
		layer.call("setup", g, respectful)
		_addons.append(layer)

## Ek parça kabı en üstte çizilir (sonradan kurulan dönen katmanın da üstünde).
func _raise_addons() -> void:
	if _addon_host != null:
		move_child(_addon_host, -1)

## Görselin ve ek parçaların ortak rengi (vurgu, ışık).
func _set_tint(c: Color) -> void:
	_image.modulate = c
	if _addon_host != null:
		_addon_host.modulate = c

## Yapıdaki ek parçaların sınıfları (temel hariç).
func addon_grades() -> Array[int]:
	return _addon_grades.duplicate()

func step_index() -> int:
	return _index

func is_lit() -> bool:
	return _lit

func is_busy() -> bool:
	return Time.get_ticks_msec() < _busy_until_ms

## Sıradaki adımı oynatır; meşgulken ya da adım yokken (respectful) hiçbir şey yapmaz.
func tap() -> void:
	if _steps.is_empty() or is_busy():
		return
	_kill_tween()
	var step: String = str(_steps[_index % _steps.size()])
	_index = ToySteps.next_index(_index, _steps.size())
	var parsed: Dictionary = ToySteps.parse(step)
	_play(str(parsed["kind"]), str(parsed["sfx"]))
	tapped.emit()

func _on_gui_input(event: InputEvent) -> void:
	if not auto_tap:
		return
	# Dokunma + taklit fare çift sayılmasın: projenin ortak yardımcısı.
	if MiniGame.is_press(event):
		accept_event()
		tap()

func _kill_tween() -> void:
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = null
	# Yarım kalan durum bırakma: konuğu sil, renk ve dönmeyi kalıcı hâle döndür.
	if _visitor_node != null and is_instance_valid(_visitor_node):
		_visitor_node.queue_free()
	_visitor_node = null
	if _image != null:
		_set_tint(_base_color())
		_set_sway(0.0)
	if _spin_image != null:
		_spin_image.rotation = 0.0

## Yeni bir tween başlatır; öncekini keser.
func _new_tween() -> Tween:
	_kill_tween()
	_tween = create_tween()
	return _tween

func _center_pivot() -> void:
	if _image != null:
		_image.pivot_offset = _image.size / 2.0
	if _spin_image != null:
		_spin_image.pivot_offset = _spin_image.size / 2.0
	if _addon_host != null:
		_addon_host.pivot_offset = _addon_host.size / 2.0
	pivot_offset = size / 2.0

func _reduce() -> bool:
	return app.reduce_motion()

func _secs(base: float) -> float:
	return base * time_scale

func _hold(seconds: float) -> void:
	_busy_until_ms = Time.get_ticks_msec() + int(_secs(seconds) * 1000.0)

func _base_color() -> Color:
	return LIT_COLOR if _lit else Color.WHITE

func _play(kind: String, sfx: String) -> void:
	match kind:
		"glow":
			_lit = true
			_hold(LIGHT_BUSY_SECONDS)
			_tween_color(_base_color(), 0.25)
		"dim":
			_lit = false
			_hold(LIGHT_BUSY_SECONDS)
			_tween_color(_base_color(), 0.25)
		"wobble":
			_rotate(_image, [0.12, -0.12, 0.08, 0.0], 0.5)
		"swing":
			_rotate(_image, [0.3, -0.3, 0.15, 0.0], 0.7)
		"spin":
			_spin()
		"sparkle":
			_sparkle()
		"visitor":
			_visitor()
		"sound":
			_sound(sfx)
		_:
			pass

func _tween_color(to: Color, seconds: float) -> void:
	var tw: Tween = _new_tween()
	tw.tween_method(_set_tint, _image.modulate, to, _secs(seconds))

## Kısa renk vurgusu (0,4 sn): parlar, sonra kalıcı duruma döner. Tek parlama.
func _accent() -> void:
	_hold(ACCENT_SECONDS)
	var tw: Tween = _new_tween()
	tw.tween_method(_set_tint, _image.modulate, ACCENT_COLOR, _secs(ACCENT_SECONDS) * 0.4)
	tw.tween_method(_set_tint, ACCENT_COLOR, _base_color(), _secs(ACCENT_SECONDS) * 0.6)

func _rotate(node: Control, angles: Array, seconds: float) -> void:
	if _reduce() or node == null:
		_accent()
		return
	_hold(seconds)
	var tw: Tween = _new_tween()
	var each: float = _secs(seconds) / float(angles.size())
	var from: float = node.rotation
	for a: Variant in angles:
		if node == _image:
			tw.tween_method(_set_sway, from, float(a), each)
		else:
			tw.tween_property(node, "rotation", float(a), each)
		from = float(a)

## Sallanma açısı: görsel ve ek parça kabı birlikte (aynı pivot). Dönme adımı bunu kullanmaz;
## ek parçalar dönmez.
func _set_sway(angle: float) -> void:
	_image.rotation = angle
	if _addon_host != null:
		_addon_host.rotation = angle

func _spin() -> void:
	if _reduce():
		_accent()
		return
	var node: Control = _spin_image if _spin_image != null else _image
	_hold(BUSY_SECONDS)
	node.rotation = 0.0
	var tw: Tween = _new_tween()
	tw.tween_property(node, "rotation", TAU, _secs(BUSY_SECONDS)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func() -> void: node.rotation = 0.0)

func _sparkle() -> void:
	if _reduce():
		_accent()
		return
	_hold(0.5)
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
	p.position = size / 2.0
	add_child(p)
	get_tree().create_timer(p.lifetime + 0.1).timeout.connect(p.queue_free)

func _visitor() -> void:
	if _visitors.is_empty():
		_accent()
		return
	var key: String = _visitors[_visitor_index % _visitors.size()]
	_visitor_index = (_visitor_index + 1) % _visitors.size()
	var v: Control = ASSET_IMAGE.instantiate() as Control
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.set("key", key)
	v.set("min_side", VISITOR_SIZE)
	v.custom_minimum_size = Vector2(VISITOR_SIZE, VISITOR_SIZE)
	v.size = Vector2(VISITOR_SIZE, VISITOR_SIZE)
	var y: float = maxf(size.y - VISITOR_SIZE, 0.0)
	add_child(v)
	var tw: Tween = _new_tween()
	_visitor_node = v
	if _reduce():
		# Hareketsiz eşdeğer: yanında 0,6 sn görünür, kaybolur.
		v.position = Vector2(size.x - VISITOR_SIZE * 0.5, y)
		_hold(VISITOR_STILL_SECONDS)
		tw.tween_interval(_secs(VISITOR_STILL_SECONDS))
	else:
		v.position = Vector2(-VISITOR_SIZE, y)
		_hold(VISITOR_SECONDS)
		tw.tween_property(v, "position:x", size.x, _secs(VISITOR_SECONDS))
	tw.tween_callback(func() -> void:
		v.queue_free()
		if _visitor_node == v:
			_visitor_node = null)

func _sound(sfx: String) -> void:
	_hold(SOUND_BUSY_SECONDS)
	var now: int = Time.get_ticks_msec()
	var last: int = int(_sfx_last_ms.get(sfx, -1000000))
	if now - last < int(_secs(SOUND_WINDOW_SECONDS) * 1000.0):
		return
	_sfx_last_ms[sfx] = now
	audio.play_sfx(sfx)
