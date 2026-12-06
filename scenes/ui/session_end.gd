extends Control
## Oturum sonu: gündüz zemininde (ağaç ev) el sallayan Bilge, bugün kazanılan çıkartmalar,
## sırayla okunan kapanış satırları; tek düğme "Bir büyüğünü çağır" (veli kapısı -> panel).
## Çocuğu bir yetişkine yönlendirir. Ceza ya da "yarın" baskısı yok.
## Oyun ekranı değildir; AppState kilit koruması burayı yönlendirmez.

const NarrationWait: GDScript = preload("res://scripts/ui/narration_wait.gd")
const DAY_KEY: String = "region.agac_ev.bg"
const VEIL_COLOR: Color = Color(ClayStyle.CREAM, 0.35)
const CALL_ICON_KEY: String = "ui.call_grownup"
const BILGE_KEY: String = "char.bilge.wave"
const BILGE_FALLBACK_KEY: String = "char.bilge.sleepy"
const STICKER_SIZE: float = 160.0
const MAX_STICKERS: int = 6
## wave.png 750×836: yükseklik 660 px, en 592 px (en-boy oranı korunur).
const BILGE_SIZE: Vector2 = Vector2(592, 660)
const BUTTON_SIZE: Vector2 = Vector2(760, 200)
const BUTTON_COLOR: Color = ClayStyle.BUTTER
const BUTTON_TEXT_COLOR: Color = ClayStyle.INK
const BUTTON_FONT_SIZE: int = 52
const BREATH_SECONDS: float = 2.6

var app: Node = AppState
var args: Dictionary = {}

var _parent_button: Button = null
var _bilge: Control = null
var _backdrop: Control = null
var _breath_tween: Tween = null
var _leaving: bool = false
## Tekrar dinle düğmesinin çaldığı satır: söylenen ilk satır.
var _replay_id: String = ""

func _ready() -> void:
	_backdrop = _make_backdrop()
	add_child(_backdrop)
	var veil: ColorRect = ColorRect.new()
	veil.name = "Veil"
	veil.color = VEIL_COLOR
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)

	var row: HBoxContainer = HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 120.0
	row.offset_right = -120.0
	row.offset_top = 80.0
	row.offset_bottom = -80.0
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 96)
	add_child(row)

	_bilge = (load("res://scenes/components/asset_image.tscn") as PackedScene).instantiate() as Control
	_bilge.name = "Bilge"
	_bilge.set("key", BILGE_KEY if AssetRegistry.texture(BILGE_KEY) != null else BILGE_FALLBACK_KEY)
	row.add_child(_bilge)
	_bilge.custom_minimum_size = BILGE_SIZE
	_bilge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bilge.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var column: VBoxContainer = VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 48)
	row.add_child(column)
	var stickers: Control = _make_stickers_row()
	if stickers != null:
		column.add_child(stickers)
	var holder: CenterContainer = CenterContainer.new()
	column.add_child(holder)
	_parent_button = _make_call_button()
	holder.add_child(_parent_button)

	# Her yönerge tekrar dinlenebilir: sol üstte "tekrar dinle".
	var replay: Button = (load("res://scenes/components/replay_voice_button.tscn") as PackedScene).instantiate() as Button
	replay.set("narrator", app.narrator)
	replay.position = Vector2(24, 24)
	add_child(replay)

	_start_breathing.call_deferred()

## args: "soft" (süre bitmeden, son durağın ardından yumuşak kapanış; sayaç kilitli değil),
## "saved" (süre durak ortasında doldu, oynanan turlar kaydedildi). İkisi de yoksa süre doldu.
func enter(a: Dictionary) -> void:
	args = a
	_narrate()

## Satırlar sırayla okunur; tekrar dinle düğmesi kapanışın ilk satırını yineler.
## Özet her profile günde en çok bir kez söylenir; sonraki girişlerde dinlenme (ve saklandı).
func _narrate() -> void:
	var timer: Node = app.session_timer
	var lines: PackedStringArray = DaySummary.lines(_subjects_today(), bool(args.get("saved", false)),
		bool(args.get("soft", false)), timer.summary_said_today(app.profile_id))
	timer.mark_summary_said(app.profile_id)
	_replay_id = lines[0]
	app.narrator.set_replay_line(_replay_id)
	for id: String in lines:
		if _leaving or not is_inside_tree():
			return
		await NarrationWait.say(self, app.narrator, id)

func _exit_tree() -> void:
	_leaving = true
	if app != null and is_instance_valid(app.narrator) and app.narrator.has_method("clear_replay_line"):
		app.narrator.clear_replay_line(_replay_id)

func _today() -> int:
	return app.progress.clock.today()

func _subjects_today() -> PackedStringArray:
	return app.progress.subjects_on_day(app.profile_id, _today())

func is_breathing() -> bool:
	return _breath_tween != null and _breath_tween.is_valid()

## Bugün kazanılan çıkartmalar: küçük resimler, en çok 6, sayı yok, dokunulmaz.
func _make_stickers_row() -> Control:
	var keys: PackedStringArray = app.progress.stickers_on_day(app.profile_id, _today())
	if keys.is_empty():
		return null
	var row: HBoxContainer = HBoxContainer.new()
	row.name = "TodayStickers"
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i: int in mini(keys.size(), MAX_STICKERS):
		var img: Control = (load("res://scenes/components/asset_image.tscn") as PackedScene).instantiate() as Control
		img.set("key", keys[i])
		img.set("min_side", 0.0)
		img.custom_minimum_size = Vector2(STICKER_SIZE, STICKER_SIZE)
		img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(img)
	return row

func parent_button() -> Button:
	return _parent_button

func bilge_view() -> Control:
	return _bilge

func open_parent_gate() -> void:
	_leaving = true
	app.goto("parent_gate", {"next": {"scene": "parent_panel", "args": {"tab": "time", "today": true}}, "back": "profile_select"})

## Büyük kil düğme: solda "büyüğünü çağır" simgesi, sağda strings'ten gelen metin.
func _make_call_button() -> Button:
	var btn: Button = (load("res://scenes/components/big_button.tscn") as PackedScene).instantiate() as Button
	btn.name = "CallGrownupButton"
	btn.set("clay_color", BUTTON_COLOR)
	btn.custom_minimum_size = BUTTON_SIZE
	btn.tooltip_text = ""
	btn.pressed.connect(open_parent_gate)
	var box: HBoxContainer = HBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 28.0
	box.offset_right = -36.0
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 24)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(box)
	var icon_tex: Texture2D = AssetRegistry.texture(CALL_ICON_KEY)
	var icon: Control
	if icon_tex != null:
		var rect: TextureRect = TextureRect.new()
		rect.texture = icon_tex
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon = rect
	else:
		icon = GrownupIcon.new()
	icon.name = "CallIcon"
	icon.custom_minimum_size = Vector2(150, 150)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(icon)
	var label: Label = Label.new()
	label.name = "CallLabel"
	label.text = Strings.t("session_end.call_grownup")
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	label.add_theme_font_size_override("font_size", BUTTON_FONT_SIZE)
	label.add_theme_color_override("font_color", BUTTON_TEXT_COLOR)
	ClayStyle.use_bold(label)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(label)
	return btn

## Gündüz zemini: ağaç ev görseli, ekranı kaplar; görsel yoksa sıcak düz zemin.
func _make_backdrop() -> Control:
	var tex: Texture2D = AssetRegistry.texture(DAY_KEY)
	if tex != null:
		var rect: TextureRect = TextureRect.new()
		rect.texture = tex
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rect.name = "DayBackdrop"
		return rect
	var flat: ColorRect = ColorRect.new()
	flat.name = "DayBackdrop"
	flat.color = ClayStyle.WARM_TOP
	flat.set_anchors_preset(Control.PRESET_FULL_RECT)
	flat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return flat

## Bilge yavaşça nefes alır; "hareketi azalt" açıkken durağan.
func _start_breathing() -> void:
	if not is_inside_tree() or app.reduce_motion():
		return
	_bilge.pivot_offset = Vector2(_bilge.size.x / 2.0, _bilge.size.y)
	var tw: Tween = create_tween().set_loops()
	_breath_tween = tw
	tw.tween_property(_bilge, "scale", Vector2(1.015, 1.03), BREATH_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_bilge, "scale", Vector2.ONE, BREATH_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

## Yer tutucu "büyüğünü çağır" simgesi (ui.call_grownup gelene kadar): el ele büyük ve küçük figür.
class GrownupIcon:
	extends Control
	const ADULT: Color = Color(0.36, 0.55, 0.85)
	const CHILD: Color = Color(0.98, 0.55, 0.42)
	const SKIN: Color = Color(0.98, 0.8, 0.62)
	const OUTLINE: Color = Color(0.3, 0.17, 0.08, 0.35)

	func _draw() -> void:
		var s: float = minf(size.x, size.y) / 150.0
		var o: Vector2 = (size - Vector2(150, 150) * s) / 2.0
		# Büyük figür (solda).
		_body(o + Vector2(20, 64) * s, Vector2(56, 82) * s, ADULT)
		_head(o + Vector2(48, 38) * s, 24.0 * s)
		# Küçük figür (sağda).
		_body(o + Vector2(92, 96) * s, Vector2(40, 52) * s, CHILD)
		_head(o + Vector2(112, 76) * s, 18.0 * s)
		# El ele: iki gövde arasında kalın yuvarlak kol.
		draw_line(o + Vector2(72, 104) * s, o + Vector2(96, 112) * s, SKIN, 10.0 * s, true)
		draw_circle(o + Vector2(84, 108) * s, 7.0 * s, SKIN)

	func _body(pos: Vector2, sz: Vector2, color: Color) -> void:
		var box: StyleBoxFlat = ClayStyle.plaque_box(color, color.darkened(0.25), int(sz.x / 2.0), 3, 0, 0, 0.0, 0.0)
		draw_style_box(box, Rect2(pos, sz))

	func _head(center: Vector2, r: float) -> void:
		draw_circle(center, r + 3.0, OUTLINE)
		draw_circle(center, r, SKIN)
