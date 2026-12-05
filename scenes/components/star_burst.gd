extends HBoxContainer
## Sonuç yıldızları: yalnızca kazanılan yıldızlar tek tek gelir, boş yuva yoktur (sfx.star + hafif "pop").

signal finished

const MAX_STARS: int = 3
const STAR_SIZE: Vector2 = Vector2(192, 192)
const POP_SECONDS: float = 0.25

## Testlerde sahte AudioDirector verilir.
var audio: Node = AudioDirector
var reduce_motion: bool = false
## Yıldızlar arası bekleme (sn); testlerde 0.
var step_seconds: float = 0.5

var _slots: Array[Control] = []
var _shown: int = 0
var _target: int = 0
var _skip: bool = false
var _tweens: Array[Tween] = []

func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 32)

## Dolu yıldız sayısı (testler için).
func shown_count() -> int:
	return _shown

## Bekleyen yıldızların hepsini hemen gösterir (hızlandırma); finished yine yayılır.
func skip() -> void:
	_skip = true
	# Süren pop animasyonları bitirilir: yıldızlar temiz biçimde tam boyuta atlar.
	for tw: Tween in _tweens:
		tw.kill()
	_tweens.clear()
	for sl: Control in _slots:
		sl.scale = Vector2.ONE
	var first: int = _shown
	for i: int in range(first, _target):
		_add_star(i, false, i == first)

## Yalnızca kazanılan yıldızlar yuva olarak eklenir; boş yuva hiç görünmez.
func _add_star(i: int, animate: bool, with_sfx: bool = true) -> void:
	if i < _shown:
		return
	var slot: Control = (load("res://scenes/components/asset_image.tscn") as PackedScene).instantiate() as Control
	slot.set("key", "ui.star")
	add_child(slot)
	slot.custom_minimum_size = STAR_SIZE
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slots.append(slot)
	_shown = i + 1
	if with_sfx:
		audio.play_sfx("sfx.star")
	if animate and not reduce_motion:
		slot.pivot_offset = STAR_SIZE / 2.0
		slot.scale = Vector2(0.2, 0.2)
		var tw: Tween = create_tween()
		tw.tween_property(slot, "scale", Vector2.ONE, POP_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_tweens.append(tw)

## stars (0–3) yıldızı sırayla gösterir; bitince finished yayılır.
func play(stars: int) -> void:
	_target = clampi(stars, 0, MAX_STARS)
	for i: int in _target:
		if not _skip and step_seconds > 0.0 and is_inside_tree():
			await get_tree().create_timer(step_seconds).timeout
		if not is_inside_tree():
			return
		_add_star(i, not _skip)
	finished.emit()
