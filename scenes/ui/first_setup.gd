extends Control
## İlk kurulum (yetişkin ekranı, seslendirilmez): profil oluşturulunca veli kapısından sonra
## gelir; günlük süre (hiçbiri seçili başlamaz) ve altyazı seçeneği sorulur. Süre cihaz
## geneli ortaktır, Veli Paneli'nin Süre bölümünden sonra da değişir.

const ParentSummary: GDScript = preload("res://scripts/core/parent_summary.gd")
const IslandBackdrop: GDScript = preload("res://scripts/ui/island_backdrop.gd")

const FONT_TITLE: int = 56
const FONT_BODY: int = 40
const FONT_SMALL: int = 32
const MIN_TOUCH: float = 128.0
const MARGIN_X: int = 64
const MARGIN_Y: int = 24
const GAP: int = 20
const CARD_COLOR: Color = ClayStyle.IVORY
const DONE_W: float = 360.0

var app: Node = AppState
var args: Dictionary = {}

var _selected: int = -1
var _subtitles: bool = false
var _navigating: bool = false
var _suggested: int = 0
var _done: Button = null
var _check: CheckButton = null
var _limit_buttons: Dictionary = {}

func _ready() -> void:
	var grades: Array[int] = []
	for p: Dictionary in app.progress.profiles():
		grades.append(int(p.get("grade", 1)))
	_suggested = ParentSummary.suggested_limit(grades)
	# Altyazı seçeneği mevcut ayardan başlar (yeniden kurulumda veli tercihi silinmesin).
	_subtitles = bool(app.save.data["settings"].get("show_text_g1", false))
	_build()
	_refresh()

func enter(a: Dictionary) -> void:
	args = a

## Yetişkin ekranı: çocuk altyazı balonu burada gösterilmez.
func subtitle_placement() -> String:
	return "hidden"

# --- Sorgular ve eylemler (testler ve arayüz) ---

func done_button() -> Button:
	return _done

## Seçilen süre (dakika; 0 = Sınırsız); -1 = henüz seçilmedi.
func selected_limit() -> int:
	return _selected

func suggested_minutes() -> int:
	return _suggested

func choose_limit(minutes: int) -> void:
	if not MotivationConfig.SETUP_LIMITS.has(minutes):
		return
	_selected = minutes
	if _limit_buttons.has(minutes):
		# ButtonGroup öncekini bırakır; yalnızca "pressed" bağlı olduğundan döngü olmaz.
		(_limit_buttons[minutes] as Button).button_pressed = true
	_refresh()

func set_subtitles(on: bool) -> void:
	_subtitles = on
	if _check != null:
		_check.set_pressed_no_signal(on)

## Seçimleri yazar ve oyuna geçer; süre seçilmediyse ya da ikinci dokunuşta hiçbir şey yapmaz.
func confirm() -> void:
	if _selected < 0 or _navigating:
		return
	_navigating = true
	var st: Dictionary = app.save.data["settings"]
	st["daily_limit_min"] = _selected
	st["show_text_g1"] = _subtitles
	st["limit_chosen"] = true
	app.save.save()
	app.enter_after_profile()

# --- Yerleşim ---

func _refresh() -> void:
	if _done != null:
		_done.disabled = _selected < 0

func _build() -> void:
	IslandBackdrop.add_to(self)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", MARGIN_X)
	margin.add_theme_constant_override("margin_right", MARGIN_X)
	margin.add_theme_constant_override("margin_top", MARGIN_Y)
	margin.add_theme_constant_override("margin_bottom", MARGIN_Y)
	add_child(margin)
	var col: VBoxContainer = VBoxContainer.new()
	col.add_theme_constant_override("separation", GAP)
	margin.add_child(col)

	var plaque: PanelContainer = PanelContainer.new()
	plaque.name = "TitlePlaque"
	plaque.add_theme_stylebox_override("panel", ClayStyle.plaque_box(ClayStyle.BUTTER, ClayStyle.CARAMEL, 40, 8, 6, 12, 40.0, 4.0))
	plaque.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title: Label = _label(Strings.t("setup.title"), FONT_TITLE)
	title.add_theme_color_override("font_color", ClayStyle.TITLE_INK)
	ClayStyle.use_bold(title)
	plaque.add_child(title)
	col.add_child(plaque)

	var limit_card: VBoxContainer = _card(col)
	var q: Label = _label(Strings.t("setup.limit_question"), FONT_BODY)
	ClayStyle.use_bold(q)
	limit_card.add_child(q)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var group: ButtonGroup = ButtonGroup.new()
	for m: int in MotivationConfig.SETUP_LIMITS:
		var cell: VBoxContainer = VBoxContainer.new()
		cell.add_theme_constant_override("separation", 4)
		var b: Button = _button(Strings.t("parent.limit_off") if m == 0 else Strings.t("parent.limit_min", {"n": m}))
		b.name = "Limit_%d" % m
		b.custom_minimum_size = Vector2(190, MIN_TOUCH)
		ClayStyle.make_choice(b)
		b.button_group = group
		b.pressed.connect(choose_limit.bind(m))
		cell.add_child(b)
		if m == _suggested:
			var hint: Label = _label(Strings.t("setup.suggested"), FONT_SMALL, ClayStyle.INK_SOFT)
			hint.name = "SuggestedLabel"
			hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cell.add_child(hint)
		_limit_buttons[m] = b
		row.add_child(cell)
	limit_card.add_child(row)
	var note: Label = _label(Strings.t("setup.limit_shared"), FONT_SMALL, ClayStyle.INK_SOFT)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	limit_card.add_child(note)

	var sub_card: VBoxContainer = _card(col)
	_check = CheckButton.new()
	_check.text = Strings.t("setup.subtitles")
	_check.add_theme_font_size_override("font_size", FONT_BODY)
	_check.custom_minimum_size = Vector2(0, MIN_TOUCH)
	_check.focus_mode = Control.FOCUS_NONE
	_check.button_pressed = _subtitles
	_check.toggled.connect(set_subtitles)
	sub_card.add_child(_check)

	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spacer)
	var bottom: HBoxContainer = HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_END
	_done = _button(Strings.t("setup.done"))
	_done.name = "DoneButton"
	_done.custom_minimum_size = Vector2(DONE_W, MIN_TOUCH)
	ClayStyle.style_button(_done, ClayStyle.MINT)
	_done.pressed.connect(confirm)
	bottom.add_child(_done)
	col.add_child(bottom)

func _card(parent: Control) -> VBoxContainer:
	var card: PanelContainer = PanelContainer.new()
	card.add_theme_stylebox_override("panel", ClayStyle.plaque_box(CARD_COLOR, ClayStyle.SAND.darkened(0.15), 32, 4, 6, 10, 28.0, 20.0))
	parent.add_child(card)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	card.add_child(box)
	return box

func _label(text: String, font_size: int, color: Color = ClayStyle.INK) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	return l

func _button(text: String) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(MIN_TOUCH, MIN_TOUCH)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", FONT_BODY)
	return b
