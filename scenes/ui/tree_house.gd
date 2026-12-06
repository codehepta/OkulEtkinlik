extends Control
## Bilge'nin Ağaç Evi (spec §3.5): ünite bitince açılan süs eşyaları alttaki kaydırılabilir
## rafta durur; çocuk onları sürükleyip odaya yerleştirir, odadan rafa geri sürükleyebilir.
## Konumlar profilde 0–1 oranıyla saklanır. Sayaç, kilit ve gelecek süs gösterilmez.
## Kısa dokunuş (< 12 px, < 0,4 sn) süsün oyuncak adımını oynatır, süs yerinden oynamaz.
## Yeni açılan süs rafta tek seferlik küçük bir yıldız rozetiyle görünür.

const BreakNotice: GDScript = preload("res://scripts/ui/break_notice.gd")
const ITEM_SIZE: Vector2 = Vector2(TreeHouseRules.ITEM_SIZE, TreeHouseRules.ITEM_SIZE)
const SHELF_HEIGHT: float = TreeHouseRules.SHELF_HEIGHT
const SHELF_GAP: float = 24.0
const SHELF_PAD: float = 36.0
const SHELF_COLOR: Color = ClayStyle.CARAMEL
const SHELF_EDGE: Color = ClayStyle.COCOA
const DRAG_SCALE: float = 1.1
const LANDMARK_TOY: PackedScene = preload("res://scenes/components/landmark_toy.tscn")
## Basış ile bırakış arasında bundan az hareket ve bundan kısa süre = dokunma.
const TAP_MAX_MOVE: float = 12.0
const TAP_MAX_MS: int = 400
const SCROLL_RATIO: float = 1.5
const BADGE_SIZE: float = 48.0
const BADGE_SHIMMER_SECONDS: float = 1.2

var app: Node = AppState

var _pid: String = ""
var _layer: Control = null
var _shelf: Panel = null
var _shelf_scroll: ScrollContainer = null
var _shelf_content: Control = null
var _items: Dictionary = {}
var _new_keys: PackedStringArray = PackedStringArray()
## Basılı süs: anahtar, parmakla süsün sol üstü arasındaki fark (ekran koordinatı), basış
## zamanı, toplam hareket ve kip ("" = henüz karar yok, "drag", "scroll").
var _drag_key: String = ""
var _drag_offset: Vector2 = Vector2.ZERO
var _press_ms: int = 0
var _travel: Vector2 = Vector2.ZERO
var _mode: String = ""
## Raf kaydırmasının tam piksele yuvarlanmamış kısmı (ölçekli ekranda yavaş sürükleme kaybolmasın).
var _scroll_rem: float = 0.0

func _ready() -> void:
	_pid = app.profile_id
	var bg: Control = _image("region.agac_ev.bg")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.set("stretch_mode", TextureRect.STRETCH_KEEP_ASPECT_COVERED)

	_shelf = Panel.new()
	_shelf.name = "Shelf"
	_shelf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shelf.add_theme_stylebox_override("panel", ClayStyle.plaque_box(SHELF_COLOR, SHELF_EDGE, 40))
	add_child(_shelf)

	_shelf_scroll = ScrollContainer.new()
	_shelf_scroll.name = "ShelfScroll"
	_shelf_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_shelf_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_shelf_scroll)
	_shelf_content = Control.new()
	_shelf_content.name = "ShelfContent"
	_shelf_content.mouse_filter = Control.MOUSE_FILTER_PASS
	_shelf_scroll.add_child(_shelf_content)

	_layer = Control.new()
	_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_layer)
	_new_keys = app.progress.decor_new_keys(_pid)
	var toys: Dictionary = TreeHouseRules.load_toys(app.progress.decor_path)
	for key: String in app.progress.decor_unlocked(_pid):
		var item: Control = LANDMARK_TOY.instantiate() as Control
		item.name = "Decor_" + key.get_slice(".", 1)
		item.set("app", app)
		item.set("audio", app.audio)
		item.set("auto_tap", false)
		item.custom_minimum_size = ITEM_SIZE
		item.size = ITEM_SIZE
		item.pivot_offset = ITEM_SIZE / 2.0
		_layer.add_child(item)
		item.call("setup", key, toys.get(key, []))
		# Oyuncak adımı olmasa da süs sürüklenebilir.
		item.mouse_filter = Control.MOUSE_FILTER_STOP
		item.gui_input.connect(_on_item_input.bind(key))
		_items[key] = item
		if _new_keys.has(key):
			_add_badge(item)

	var replay: Button = (load("res://scenes/components/replay_voice_button.tscn") as PackedScene).instantiate() as Button
	replay.position = Vector2(24, 24)
	add_child(replay)
	var home: Button = (load("res://scenes/components/big_button.tscn") as PackedScene).instantiate() as Button
	home.set("icon_key", "ui.home")
	home.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	home.offset_left = -152.0
	home.offset_top = 24.0
	home.offset_right = -24.0
	home.offset_bottom = 152.0
	home.pressed.connect(func() -> void: app.goto("world_map"))
	add_child(home)

	resized.connect(_layout)
	_layout()
	_layout.call_deferred()

	app.session_timer.limit_reached.connect(_on_limit_reached)
	app.audio.play_music("music.agac_ev")
	BreakNotice.intro(self, app, "vo.genel.agac_ev_giris" if not _items.is_empty() else "vo.genel.agac_ev_sakin")

func _exit_tree() -> void:
	# Görülen süsler bir daha "yeni" sayılmaz.
	if app != null and app.progress != null and _pid != "":
		app.progress.mark_decor_seen(_pid)
	if app != null and app.session_timer.limit_reached.is_connected(_on_limit_reached):
		app.session_timer.limit_reached.disconnect(_on_limit_reached)

## Altyazı balonu üstte: raf ve sürükleme alanı altta.
func subtitle_placement() -> String:
	return "top"

# --- Sorgular (testler) ---

func unlocked_items() -> PackedStringArray:
	return PackedStringArray(_items.keys())

## Odaya yerleştirilmiş süsler.
func placed_items() -> PackedStringArray:
	return PackedStringArray(app.progress.decor_layout(_pid).keys())

## Rafta bekleyen süsler (açılma sırasıyla).
func shelf_items() -> PackedStringArray:
	var layout: Dictionary = app.progress.decor_layout(_pid)
	var res: PackedStringArray = PackedStringArray()
	for key: String in app.progress.decor_unlocked(_pid):
		if not layout.has(key):
			res.append(key)
	return res

func item_control(key: String) -> Control:
	return _items.get(key, null) as Control

## Rafta tek seferlik "yeni" rozeti taşıyan süsler.
func new_badge_keys() -> PackedStringArray:
	return _new_keys

## Süsün oyuncağında sıradaki adımın indeksi (kaç adım oynandı).
func item_toy_index(key: String) -> int:
	var item: Control = _items.get(key, null) as Control
	return int(item.call("step_index")) if item != null else 0

func shelf_scroll() -> ScrollContainer:
	return _shelf_scroll

## Süslerin yerleştirilebildiği oda (ekran koordinatı, rafın üstü). Ekranın en üstüne
## kadar uzanır; köşedeki düğmeler süslerin üstünde çizilir.
func room_rect() -> Rect2:
	var view: Vector2 = _view_size()
	var top: float = TreeHouseRules.ROOM_TOP
	return Rect2(Vector2(0, top), Vector2(view.x, view.y - SHELF_HEIGHT - top))

func shelf_rect() -> Rect2:
	var view: Vector2 = _view_size()
	return Rect2(Vector2(0, view.y - SHELF_HEIGHT), Vector2(view.x, SHELF_HEIGHT))

# --- Eylemler ---

## Süsü merkezi `center` (ekran koordinatı) olacak biçimde bırakır: rafa bırakılırsa
## odadan kalkar, odaya bırakılırsa konumu kaydedilir.
func drop_item(key: String, center: Vector2) -> void:
	if not _items.has(key):
		return
	if shelf_rect().has_point(center) or center.y > room_rect().end.y:
		app.progress.store_decor(_pid, key)
	else:
		var room: Rect2 = room_rect()
		var span: Vector2 = (room.size - ITEM_SIZE).max(Vector2.ONE)
		app.progress.place_decor(_pid, key, (center - room.position - ITEM_SIZE / 2.0) / span)
	app.audio.play_sfx("sfx.drop")
	_layout()

## Süse dokunmuş gibi oyuncak adımını oynatır.
func tap_item(key: String) -> void:
	var item: Control = _items.get(key, null) as Control
	if item != null:
		item.call("tap")

func _on_limit_reached() -> void:
	app.goto("session_end")

# --- Dokunma ve sürükleme ---

## Süse basış. Hareket ve bırakış sahne düzeyinde (_input) izlenir: süs raftan odaya
## geçerken ebeveyni değişse de sürükleme kesilmez.
func _on_item_input(event: InputEvent, key: String) -> void:
	if not (event is InputEventMouseButton):
		return
	var mb: InputEventMouseButton = event as InputEventMouseButton
	if mb.button_index != MOUSE_BUTTON_LEFT or not mb.pressed:
		return
	var item: Control = _items[key] as Control
	_drag_key = key
	_mode = ""
	_travel = Vector2.ZERO
	_scroll_rem = 0.0
	_press_ms = Time.get_ticks_msec()
	_drag_offset = mb.position
	item.accept_event()

func _input(event: InputEvent) -> void:
	if _drag_key == "":
		return
	if event is InputEventMouseMotion:
		_on_motion(event as InputEventMouseMotion)
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
			_on_release(mb)

func _on_motion(mm: InputEventMouseMotion) -> void:
	if mm.button_mask & MOUSE_BUTTON_MASK_LEFT == 0:
		_cancel_drag()
		return
	var item: Control = _items[_drag_key] as Control
	if _mode == "":
		_travel += mm.relative
		if _travel.length() < TAP_MAX_MOVE:
			return
		if _on_shelf(_drag_key) and _shelf_overflows() and absf(_travel.x) > SCROLL_RATIO * absf(_travel.y):
			_mode = "scroll"
		else:
			_begin_drag(item, mm.position - _travel)
		if _mode == "scroll":
			_scroll_shelf(_travel.x)
		return
	if _mode == "scroll":
		_scroll_shelf(mm.relative.x)
	elif _mode == "drag":
		item.position = mm.position - _drag_offset

## Rafı parmakla birlikte kaydırır; tam piksele ulaşmayan kesir sonraki harekete taşınır.
func _scroll_shelf(dx: float) -> void:
	_scroll_rem -= dx
	var step: int = int(_scroll_rem)
	if step != 0:
		_shelf_scroll.scroll_horizontal += step
		_scroll_rem -= float(step)

func _begin_drag(item: Control, origin: Vector2) -> void:
	_mode = "drag"
	# Süs ilk sürüklendiğinde "yeni" rozeti kalkar.
	var badge: Node = item.find_child("NewBadge", true, false)
	if badge != null:
		badge.queue_free()
		_new_keys.remove_at(_new_keys.find(_drag_key))
	app.audio.play_sfx("sfx.pickup")
	# Süs, raftan çıkıp odaya sürüklenebilsin diye üst katmana alınır.
	if item.get_parent() != _layer:
		item.reparent(_layer)
	item.move_to_front()
	if not app.reduce_motion():
		item.scale = Vector2(DRAG_SCALE, DRAG_SCALE)
	# Basış anındaki yer ile şimdiki yer arasındaki fark kadar süs de gelsin.
	item.position = origin + _travel - _drag_offset

func _on_release(mb: InputEventMouseButton) -> void:
	var key: String = _drag_key
	var item: Control = _items[key] as Control
	var mode: String = _mode
	var held_ms: int = Time.get_ticks_msec() - _press_ms
	_drag_key = ""
	_mode = ""
	item.scale = Vector2.ONE
	if mode == "drag":
		drop_item(key, item.position + ITEM_SIZE / 2.0)
	elif mode == "" and held_ms < TAP_MAX_MS:
		tap_item(key)

func _shelf_overflows() -> bool:
	return _shelf_content.custom_minimum_size.x > _shelf_scroll.size.x

## Odak kaybı ya da tuşsuz hareket: takılı kalan basışı bırakır.
func _cancel_drag() -> void:
	if _drag_key == "":
		return
	var key: String = _drag_key
	var item: Control = _items[key] as Control
	var mode: String = _mode
	_drag_key = ""
	_mode = ""
	item.scale = Vector2.ONE
	if mode == "drag":
		drop_item(key, item.position + ITEM_SIZE / 2.0)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_cancel_drag()

func _on_shelf(key: String) -> bool:
	return not app.progress.decor_layout(_pid).has(key)

# --- Yerleşim ---

func _layout() -> void:
	var shelf: Rect2 = shelf_rect()
	_shelf.position = shelf.position + Vector2(SHELF_GAP, 0)
	_shelf.size = shelf.size - Vector2(SHELF_GAP * 2.0, SHELF_GAP)
	_shelf_scroll.position = _shelf.position
	_shelf_scroll.size = _shelf.size
	var room: Rect2 = room_rect()
	var span: Vector2 = (room.size - ITEM_SIZE).max(Vector2.ZERO)
	var layout: Dictionary = app.progress.decor_layout(_pid)
	var x: float = SHELF_PAD
	var y: float = (_shelf.size.y - ITEM_SIZE.y) / 2.0
	# Yeni süsler rafın başında: rozet hep ilk ekranda görünür.
	var order: PackedStringArray = PackedStringArray(_new_keys)
	for k: String in app.progress.decor_unlocked(_pid):
		if not order.has(k):
			order.append(k)
	for key: String in order:
		var item: Control = _items[key] as Control
		if key == _drag_key and _mode == "drag":
			continue
		if layout.has(key):
			if item.get_parent() != _layer:
				item.reparent(_layer)
			item.position = room.position + (layout[key] as Vector2) * span
		else:
			if item.get_parent() != _shelf_content:
				item.reparent(_shelf_content)
			item.position = Vector2(x, y)
			x += ITEM_SIZE.x + SHELF_GAP
	_shelf_content.custom_minimum_size = Vector2(x + SHELF_PAD - SHELF_GAP, _shelf.size.y - 16.0)

func _view_size() -> Vector2:
	return size if size.x > 0.0 and size.y > 0.0 else get_viewport_rect().size

## Yeni açılan süsün sağ üst köşesine hareketsiz küçük yıldız rozeti; hareket azaltılmamışsa
## bir kez yumuşakça belirip söner (saniyede 1 parlamadan az).
func _add_badge(item: Control) -> void:
	var badge: Control = _image("ui.star")
	badge.name = "NewBadge"
	badge.set("min_side", 0.0)
	badge.custom_minimum_size = Vector2(BADGE_SIZE, BADGE_SIZE)
	badge.size = Vector2(BADGE_SIZE, BADGE_SIZE)
	badge.position = Vector2(ITEM_SIZE.x - BADGE_SIZE - 4.0, 4.0)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	item.add_child(badge)
	if app.reduce_motion():
		return
	var tw: Tween = badge.create_tween()
	var t: float = BADGE_SHIMMER_SECONDS * float(app.anim_scale)
	tw.tween_property(badge, "modulate:a", 0.55, t * 0.5)
	tw.tween_property(badge, "modulate:a", 1.0, t * 0.5)

func _image(key: String) -> Control:
	var img: Control = (load("res://scenes/components/asset_image.tscn") as PackedScene).instantiate() as Control
	img.set("key", key)
	return img
