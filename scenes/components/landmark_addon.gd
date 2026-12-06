extends Control
## Yapının ek parça katmanı: aynı temanın daha büyük sınıftaki bölümü bitince yapıya gelen küçük,
## kodla çizilmiş süs. Durgundur (tween, döngü ya da yanıp sönme yok), yazı içermez, dokunuş almaz.
## 2. sınıf: yapının üstünden sarkan flama dizisi. 3. sınıf: önünden sarkan renkli ışık dizisi
## (ışıklar sabit yanar). Saygılı yapı: flama ya da ışık yerine dipte çiçek öbeği (2. sınıf solda,
## 3. sınıf sağda). Çizim 240×240 tasarlanır ve boya göre ölçeklenir; bulunduğu kutuyu doldurur.

## Çizimin tasarlandığı kenar (px).
const BASE: float = 240.0
const FLAG_COUNT: int = 5
const BULB_COUNT: int = 7
const FLAG_COLORS: Array[Color] = [ClayStyle.EMBER, ClayStyle.TEAL, ClayStyle.HONEY, ClayStyle.ROSE, ClayStyle.MEADOW]
const BULB_COLORS: Array[Color] = [ClayStyle.HONEY, ClayStyle.TEAL, ClayStyle.ROSE, ClayStyle.MINT, ClayStyle.TANGERINE, ClayStyle.SKY, ClayStyle.BUTTER]
const PETAL_COLORS: Array[Color] = [ClayStyle.ROSE, ClayStyle.IVORY, ClayStyle.ROSE]
## Kil kenarı: dolgunun bu oranda koyusu.
const EDGE_DARKEN: float = 0.35
## Çiçek öbeğinin büyüklüğü (telefonda okunur kalsın diye temel çizimin 1,35 katı).
const FLOWER_SCALE: float = 1.35

var _grade: int = 0
var _respectful: bool = false
var _kind: String = ""

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)

func setup(grade: int, respectful: bool) -> void:
	_grade = grade
	_respectful = respectful
	if respectful:
		_kind = "flowers"
	elif grade >= 3:
		_kind = "lights"
	else:
		_kind = "flags"
	queue_redraw()

## "flags" | "lights" | "flowers" ("" setup'tan önce).
func kind() -> String:
	return _kind

func grade() -> int:
	return _grade

func _draw() -> void:
	match _kind:
		"flags":
			_draw_flags()
		"lights":
			_draw_lights()
		"flowers":
			_draw_flowers(Vector2(0.2, 0.86) if _grade < 3 else Vector2(0.8, 0.86))

## Ölçek (240 px'e göre).
func _k() -> float:
	return minf(size.x, size.y) / BASE

## a'dan b'ye sarkan ip üzerindeki nokta (t 0–1; ortada sag kadar aşağıda).
func _rope(a: Vector2, b: Vector2, sag: float, t: float) -> Vector2:
	return a.lerp(b, t) + Vector2(0.0, sag * 4.0 * t * (1.0 - t))

func _rope_points(a: Vector2, b: Vector2, sag: float) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 25:
		pts.append(_rope(a, b, sag, float(i) / 24.0))
	return pts

func _edge(c: Color) -> Color:
	return c.darkened(EDGE_DARKEN)

## Gölgeli, kenarlı kil çokgeni.
func _clay_poly(pts: PackedVector2Array, fill: Color) -> void:
	var k: float = _k()
	var shadow: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in pts:
		shadow.append(p + Vector2(2.0, 3.0) * k)
	draw_colored_polygon(shadow, ClayStyle.SHADOW)
	draw_colored_polygon(pts, fill)
	var outline: PackedVector2Array = pts.duplicate()
	outline.append(pts[0])
	draw_polyline(outline, _edge(fill), 2.5 * k, true)

func _clay_circle(c: Vector2, r: float, fill: Color) -> void:
	draw_circle(c, r, fill)
	draw_arc(c, r, 0.0, TAU, 24, _edge(fill), maxf(1.5 * _k(), 1.0), true)

## Yapının tepesinden sarkan flama dizisi; iki ucunda kil topuzu.
func _draw_flags() -> void:
	var k: float = _k()
	var a: Vector2 = Vector2(0.08, 0.1) * size
	var b: Vector2 = Vector2(0.92, 0.1) * size
	var sag: float = 0.12 * size.y
	var half_t: float = 0.055
	for i: int in FLAG_COUNT:
		var t: float = float(i + 1) / float(FLAG_COUNT + 1)
		var p0: Vector2 = _rope(a, b, sag, t - half_t)
		var p1: Vector2 = _rope(a, b, sag, t + half_t)
		var dir: Vector2 = (p1 - p0).normalized()
		var down: Vector2 = Vector2(-dir.y, dir.x)
		if down.y < 0.0:
			down = -down
		var apex: Vector2 = (p0 + p1) / 2.0 + down * 0.12 * size.y
		_clay_poly(PackedVector2Array([p0, p1, apex]), FLAG_COLORS[i % FLAG_COLORS.size()])
	draw_polyline(_rope_points(a, b, sag), ClayStyle.COCOA, 4.0 * k, true)
	_clay_circle(a, 7.0 * k, ClayStyle.CARAMEL)
	_clay_circle(b, 7.0 * k, ClayStyle.CARAMEL)

## Yapının önünden sarkan ışık dizisi: her ampulün etrafında sabit, yumuşak bir hale (yanıp sönmez).
func _draw_lights() -> void:
	var k: float = _k()
	var a: Vector2 = Vector2(0.06, 0.72) * size
	var b: Vector2 = Vector2(0.94, 0.72) * size
	var sag: float = 0.13 * size.y
	draw_polyline(_rope_points(a, b, sag), ClayStyle.INK_SOFT, 3.0 * k, true)
	for i: int in BULB_COUNT:
		var t: float = (float(i) + 0.5) / float(BULB_COUNT)
		var p: Vector2 = _rope(a, b, sag, t)
		var col: Color = BULB_COLORS[i % BULB_COLORS.size()]
		var bulb: Vector2 = p + Vector2(0.0, 11.0 * k)
		draw_circle(bulb, 17.0 * k, Color(col, 0.25))
		draw_rect(Rect2(p - Vector2(4.0, 1.0) * k, Vector2(8.0, 6.0) * k), ClayStyle.INK)
		_clay_circle(bulb, 8.5 * k, col)
		draw_circle(bulb + Vector2(-2.5, -3.0) * k, 2.5 * k, Color(1.0, 1.0, 1.0, 0.7))
	_clay_circle(a, 5.0 * k, ClayStyle.INK_SOFT)
	_clay_circle(b, 5.0 * k, ClayStyle.INK_SOFT)

## Dipte küçük çiçek öbeği: gölge, yapraklar, saplar ve üç çiçek (kırmızı-beyaz, sakin).
func _draw_flowers(at: Vector2) -> void:
	var k: float = _k() * FLOWER_SCALE
	var c: Vector2 = at * size
	_ellipse(c + Vector2(0.0, 8.0) * k, Vector2(34.0, 10.0) * k, ClayStyle.SHADOW)
	_clay_poly(_leaf(c + Vector2(-12.0, 0.0) * k, -0.6, k), ClayStyle.MEADOW)
	_clay_poly(_leaf(c + Vector2(12.0, 0.0) * k, 0.6, k), ClayStyle.MEADOW)
	var heads: Array[Vector2] = [Vector2(-15.0, -14.0), Vector2(14.0, -10.0), Vector2(0.0, -30.0)]
	var radii: Array[float] = [11.0, 10.0, 12.0]
	for i: int in heads.size():
		draw_line(c + Vector2(0.0, 6.0) * k, c + heads[i] * k, ClayStyle.MEADOW.darkened(0.15), 3.0 * k, true)
	for i: int in heads.size():
		_flower(c + heads[i] * k, radii[i] * k, PETAL_COLORS[i % PETAL_COLORS.size()])

func _flower(center: Vector2, r: float, petal: Color) -> void:
	for j: int in 5:
		var ang: float = -PI / 2.0 + TAU * float(j) / 5.0
		_clay_circle(center + Vector2(cos(ang), sin(ang)) * r * 0.62, r * 0.5, petal)
	_clay_circle(center, r * 0.4, ClayStyle.HONEY)

## Yaprak: ucu yukarı-dışa bakan sivri bir elips (açı radyan).
func _leaf(base: Vector2, angle: float, k: float) -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 12:
		var t: float = TAU * float(i) / 12.0
		var p: Vector2 = Vector2(sin(t) * 7.0, -cos(t) * 16.0 - 12.0) * k
		pts.append(base + p.rotated(angle))
	return pts

func _ellipse(c: Vector2, radii: Vector2, col: Color) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in 20:
		var t: float = TAU * float(i) / 20.0
		pts.append(c + Vector2(cos(t) * radii.x, sin(t) * radii.y))
	draw_colored_polygon(pts, col)
