extends Control
## Tur göstergesi: her tur bir kil boncuk. Biten: dolu + parlak; şimdiki: büyük, kalın halkalı;
## gelecek: küçük, soluk ve içi boş. Anlam yalnızca renkle değil boyut ve dolulukla da verilir.
## Dinlenme simgesi açıksa son nokta küçük, hareketsiz bir hilal ayla çizilir (R6): bu duraktan
## sonra dinlenilecek.

const DONE_COLOR: Color = ClayStyle.TANGERINE
const CURRENT_RING: Color = ClayStyle.EMBER
const FUTURE_COLOR: Color = Color(1.0, 0.97, 0.9, 0.75)
const BASE_RADIUS: float = 20.0
const CURRENT_RADIUS: float = 28.0
const GAP: float = 26.0
const PLAQUE_ALPHA: float = 0.85
const MOON_FILL: Color = ClayStyle.HONEY
const MOON_EDGE: Color = ClayStyle.COCOA
## Hilalin iç kenarının yatay basıklığı (0 = yarım ay, 1'e yaklaştıkça incelir).
const MOON_INNER: float = 0.12
const MOON_SEGMENTS: int = 16

var _done: int = 0
var _current: int = -1
var _total: int = 0
var _rest_marker: bool = false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

## done: tamamlanan tur sayısı; current: şimdiki turun sırası (-1 yok); total: toplam tur.
func set_progress(done: int, current: int, total: int) -> void:
	_done = done
	_current = current
	_total = total
	queue_redraw()

## Son noktada dinlenme simgesi (hilal ay) gösterilsin mi?
func set_rest_marker(on: bool) -> void:
	_rest_marker = on
	queue_redraw()

func has_rest_marker() -> bool:
	return _rest_marker

## Simgenin çizildiği noktanın sırası (-1 = simge yok).
func rest_marker_index() -> int:
	return _total - 1 if _rest_marker and _total > 0 else -1

func done_count() -> int:
	return _done

func total_count() -> int:
	return _total

func _draw() -> void:
	if _total <= 0:
		return
	var step: float = CURRENT_RADIUS * 2.0 + GAP
	var width: float = (_total - 1) * step
	var cy: float = size.y / 2.0
	var x0: float = (size.x - width) / 2.0
	# Kil plaket.
	var pad: float = CURRENT_RADIUS + 22.0
	var plaque: StyleBoxFlat = ClayStyle.tray_box(PLAQUE_ALPHA, int(pad))
	plaque.set_border_width_all(4)
	plaque.shadow_size = 10
	plaque.shadow_offset = Vector2(0, 5)
	draw_style_box(plaque, Rect2(x0 - pad, cy - pad, width + pad * 2.0, pad * 2.0))
	var moon_at: int = rest_marker_index()
	for i: int in _total:
		var c: Vector2 = Vector2(x0 + i * step, cy)
		if i < _done:
			_bead(c, BASE_RADIUS + 2.0, DONE_COLOR)
		elif i == _current:
			draw_circle(c + Vector2(0, 4), CURRENT_RADIUS, Color(0.2, 0.1, 0.03, 0.2), true, -1.0, true)
			draw_circle(c, CURRENT_RADIUS, Color(1, 1, 1), true, -1.0, true)
			draw_circle(c, CURRENT_RADIUS - 4.0, CURRENT_RING, false, 8.0, true)
			if i == moon_at:
				_moon(c, 12.0)
			else:
				draw_circle(c, 8.0, CURRENT_RING, true, -1.0, true)
		elif i == moon_at:
			_moon(c, BASE_RADIUS)
		else:
			draw_circle(c, BASE_RADIUS - 4.0, FUTURE_COLOR, true, -1.0, true)
			draw_circle(c, BASE_RADIUS - 4.0, Color(0.7, 0.55, 0.4, 0.8), false, 4.0, true)

## Hilal ay: dış yay solda tam yarım daire, iç yay basık elips; sabit, yanıp sönmez.
func _moon(c: Vector2, r: float) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for k: int in MOON_SEGMENTS + 1:
		var a: float = lerpf(-PI / 2.0, PI / 2.0, float(k) / float(MOON_SEGMENTS))
		pts.append(c + Vector2(-r * cos(a), r * sin(a)))
	for k: int in range(MOON_SEGMENTS - 1, 0, -1):
		var a: float = lerpf(-PI / 2.0, PI / 2.0, float(k) / float(MOON_SEGMENTS))
		pts.append(c + Vector2(-r * MOON_INNER * cos(a), r * sin(a)))
	# Hilal sağa açık dursun diye biraz sağa kaydırılır (görsel ağırlık noktanın ortasında).
	var shift: Vector2 = Vector2(r * 0.4, 0.0)
	for k: int in pts.size():
		pts[k] += shift
	var shadow: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in pts:
		shadow.append(p + Vector2(0, 3))
	draw_colored_polygon(shadow, Color(0.2, 0.1, 0.03, 0.2))
	draw_colored_polygon(pts, MOON_FILL)
	var outline: PackedVector2Array = pts.duplicate()
	outline.append(pts[0])
	draw_polyline(outline, MOON_EDGE, 3.0, true)

## Dolu kil boncuk: gölge, gövde, alt koyuluk, ışık noktası.
func _bead(c: Vector2, r: float, col: Color) -> void:
	draw_circle(c + Vector2(0, 4), r, Color(0.2, 0.1, 0.03, 0.22), true, -1.0, true)
	draw_circle(c, r, col.darkened(0.18), true, -1.0, true)
	draw_circle(c + Vector2(0, -2), r - 3.0, col, true, -1.0, true)
	draw_circle(c + Vector2(-r * 0.35, -r * 0.4), r * 0.28, col.lightened(0.55), true, -1.0, true)
