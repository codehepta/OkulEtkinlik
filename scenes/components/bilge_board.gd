extends Control
## Bilge'nin deneme görünümündeki küçük tahtası: kodla çizilir, yazı/rakam içermez.
## 1920×1080 tabanda en çok 220×160 px.

const BOARD_SIZE: Vector2 = Vector2(220.0, 160.0)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = BOARD_SIZE
	size = BOARD_SIZE

func _draw() -> void:
	var frame: Rect2 = Rect2(Vector2.ZERO, size)
	draw_style_box(ClayStyle.panel_box(ClayStyle.CARAMEL, 24), frame)
	var inner: Rect2 = frame.grow(-12.0)
	draw_style_box(ClayStyle.panel_box(ClayStyle.MEADOW, 16), inner)
	# Tebeşir izi: üç yuvarlak ve iki çizgi (anlamsız, yalnızca tahta havası).
	var chalk: Color = Color(ClayStyle.IVORY, 0.9)
	for i: int in 3:
		draw_circle(Vector2(52.0 + 44.0 * i, 56.0), 12.0, chalk)
	draw_line(Vector2(36.0, 104.0), Vector2(184.0, 104.0), chalk, 5.0, true)
	draw_line(Vector2(36.0, 126.0), Vector2(120.0, 126.0), Color(chalk, 0.6), 5.0, true)
