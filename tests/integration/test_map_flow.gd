extends GutTest
## Harita akışı: dünya haritası, patika, ders -> sonuç -> devam, çıkartma albümü.

const FakeServices: GDScript = preload("res://tests/helpers/fake_services.gd")
const ROOT: String = "res://tests/fixtures/lesson"
const STICKERS: String = "res://tests/fixtures/stickers.json"
const SAVE_DIR: String = "user://map_flow_test"
const N1: String = "g1.matematik.u01.n01"
const N2: String = "g1.matematik.u01.n02"

var _fake: Node = null
var _save: Node = null
var _db: Node = null
var _progress: Node = null
var _timer: Node = null
var _app: Node = null
var _root: Node = null

func before_each() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	_fake = FakeServices.new()
	add_child_autofree(_fake)
	_save = load("res://autoload/save_service.gd").new()
	_save.set_base_dir(SAVE_DIR)
	_save.load_or_create()
	_db = load("res://autoload/content_db.gd").new()
	_db.outcomes_path = "res://tests/fixtures/outcomes.json"
	_db.has_string = func(_k: String) -> bool: return true
	_db.has_voice = func(_k: String) -> bool: return true
	_db.load_all(ROOT)
	_progress = load("res://autoload/progress.gd").new()
	_progress.save = _save
	_progress.content = _db
	_timer = load("res://autoload/session_timer.gd").new()
	_timer.save = _save
	add_child_autofree(_timer)
	_root = Node.new()
	add_child_autofree(_root)
	_app = load("res://autoload/app_state.gd").new()
	_app.progress = _progress
	_app.session_timer = _timer
	_app.narrator = _fake
	_app.audio = _fake
	_app.save = _save
	_app.content = _db
	_app.scene_root = _root
	_app.stickers_path = STICKERS
	_app.anim_scale = 0.0

func after_each() -> void:
	for f: String in DirAccess.get_files_at(SAVE_DIR):
		DirAccess.remove_absolute(SAVE_DIR.path_join(f))
	_app.free()
	_progress.free()
	_db.free()
	_save.free()

func _screen() -> Node:
	return _app.current_scene()

func _login(grade: int) -> String:
	var id: String = _progress.create_profile("avatar.kedi", "T", grade)
	_app.select_profile(id)
	return id

func _win_lesson() -> void:
	var ok: bool = await wait_until(func() -> bool: return _screen().current_game() != null, 6.0)
	assert_true(ok, "oyun açılmalı")
	for i: int in 3:
		var idx: int = _screen().current_round_index()
		_screen().current_game().call("_debug_choose", 1)
		await wait_until(func() -> bool: return _app.current_scene_name() != "lesson" or _screen().current_round_index() != idx, 6.0)
		if _app.current_scene_name() != "lesson":
			return
		await wait_until(func() -> bool: return _screen().current_game() != null, 6.0)

func test_fen_hidden_for_grade_1_shown_for_grade_3() -> void:
	_login(1)
	_app.goto("world_map")
	assert_true(_screen().region_hidden("fen"))
	assert_false(_screen().region_hidden("matematik"))
	assert_true(_fake.said.has("vo.genel.harita_giris"))
	assert_true(_fake.music.has("music.menu"))

func test_fen_hidden_for_grade_2() -> void:
	_login(2)
	_app.goto("world_map")
	assert_true(_screen().region_hidden("fen"))
	assert_null(_screen().region_button("fen"), "1–2. sınıfta laboratuvar rozeti hiç yok")
	assert_null(_screen().region_zone("fen"), "dokunma alanı da yok")
	assert_eq(_screen().visible_subjects(), ["matematik", "turkce", "hayat_bilgisi"] as Array[String])

func test_fen_shown_for_grade_3() -> void:
	_login(3)
	_app.goto("world_map")
	assert_false(_screen().region_hidden("fen"))
	assert_not_null(_screen().region_button("fen"))
	assert_not_null(_screen().region_zone("fen"))

func test_hidden_lab_tap_is_ignored() -> void:
	_login(1)
	_app.goto("world_map")
	await _screen().tap_region("fen")
	assert_false(_fake.said.has("vo.bolge.kilitli_lab"))
	assert_eq(_app.current_scene_name(), "world_map")

func test_region_tap_says_name_then_opens_path() -> void:
	_login(1)
	_app.goto("world_map")
	await _screen().tap_region("matematik")
	assert_true(_fake.said.has("vo.bolge.sayi_ormani"))
	assert_eq(_app.current_scene_name(), "region_path")
	assert_eq(_screen().subject, "matematik")

func test_tree_house_tap_opens_tree_house() -> void:
	_login(1)
	_app.goto("world_map")
	await _screen().tap_tree_house()
	assert_true(_fake.said.has("vo.bolge.agac_ev"))
	assert_eq(_app.current_scene_name(), "tree_house")
	assert_true(_fake.said.has("vo.genel.agac_ev_sakin"), "süs yokken sakin oda satırı")
	assert_false(_fake.said.has("vo.genel.agac_ev_bos"))
	assert_false("yıldız" in Strings.t("vo.genel.agac_ev_sakin").to_lower(), "yıldız vaadi yok")

func test_world_map_limit_goes_to_session_end() -> void:
	_login(1)
	_app.goto("world_map")
	_timer.limit_reached.emit()
	assert_eq(_app.current_scene_name(), "session_end")

func test_region_path_first_open_others_locked() -> void:
	_login(1)
	_app.goto("region_path", {"subject": "matematik"})
	assert_eq(_screen().stop_ids(), [N1, N2] as Array[String])
	assert_eq(_screen().stop_state(N1), "open")
	assert_eq(_screen().stop_state(N2), "locked")
	assert_true(_fake.said.has("vo.genel.durak_sec"))
	assert_true(_fake.music.has("music.sayi_ormani"))

func test_locked_stop_does_not_start_lesson() -> void:
	_login(1)
	_app.goto("region_path", {"subject": "matematik"})
	_screen().tap_stop(N2)
	assert_eq(_app.current_scene_name(), "region_path")

func test_empty_subject_says_soon_and_returns_to_map() -> void:
	_login(1)
	_app.goto("region_path", {"subject": "turkce"})
	await wait_until(func() -> bool: return _app.current_scene_name() == "world_map", 6.0)
	assert_true(_fake.said.has("vo.genel.yakinda"))
	assert_eq(_app.current_scene_name(), "world_map")

func test_lesson_result_continue_opens_second_stop() -> void:
	var pid: String = _login(1)
	_app.goto("region_path", {"subject": "matematik"})
	_screen().tap_stop(N1)
	assert_eq(_app.current_scene_name(), "lesson")
	await _win_lesson()
	var ok: bool = await wait_until(func() -> bool: return _app.current_scene_name() == "result", 6.0)
	assert_true(ok, "ders bitince sonuç ekranı")
	await wait_until(func() -> bool: return _screen().is_sequence_done(), 6.0)
	assert_eq(_progress.best_stars(pid, N1), 3)
	assert_eq(_fake.sfx.count("sfx.star"), 3)
	assert_true(_fake.said.has("vo.genel.yildizlar_3"))
	assert_true(_fake.said.any(func(l: String) -> bool: return l.begins_with("vo.genel.cikartma_")), "yeni çıkartma sesi")
	assert_true(_fake.sfx.has("sfx.sticker"))
	_screen().continue_button().pressed.emit()
	assert_eq(_app.current_scene_name(), "region_path")
	assert_eq(_screen().stop_state(N1), "done")
	assert_eq(_screen().stop_state(N2), "open")
	assert_eq(_screen().highlighted(), N2)

func test_result_replay_starts_same_node() -> void:
	_login(1)
	_app.goto("result", {"stars": 2, "new_sticker": "", "unlocked": N2, "node_id": N1, "time_up": false, "subject": "matematik"})
	await wait_until(func() -> bool: return _screen().is_sequence_done(), 6.0)
	assert_true(_fake.said.has("vo.genel.yildizlar_2"))
	assert_false(_fake.said.any(func(l: String) -> bool: return l.begins_with("vo.genel.cikartma")))
	_screen().replay_button().pressed.emit()
	assert_eq(_app.current_scene_name(), "lesson")

func test_result_time_up_goes_to_session_end() -> void:
	_login(1)
	_app.goto("result", {"stars": 0, "new_sticker": "", "unlocked": "", "node_id": N1, "time_up": true, "subject": "matematik"})
	assert_eq(_app.current_scene_name(), "session_end")

func test_home_from_lesson_returns_to_region_path() -> void:
	_login(1)
	_app.goto("lesson", {"node_id": N1})
	_screen().home_requested.emit()
	assert_eq(_app.current_scene_name(), "region_path")
	assert_eq(_screen().subject, "matematik")

func test_album_shows_earned_sticker_filled() -> void:
	var pid: String = _login(1)
	(_save.data["profiles"][0]["stickers"] as Array).append("st.matematik.elma")
	_app.goto("album")
	assert_eq(_screen().tab_subjects(), PackedStringArray(["matematik", "turkce", "hayat_bilgisi"]))
	assert_eq(_screen().slot_keys(), PackedStringArray(["st.matematik.elma", "st.matematik.armut"]))
	assert_true(_screen().slot_earned("st.matematik.elma"))
	assert_false(_screen().slot_earned("st.matematik.armut"))
	assert_eq(_screen().slot_image_key("st.matematik.elma"), "st.matematik.elma")
	assert_eq(_screen().slot_image_key("st.matematik.armut"), "ui.sticker_frame")
	assert_not_null(pid)
	_screen().back_button().pressed.emit()
	assert_eq(_app.current_scene_name(), "world_map")

func test_album_has_fen_tab_for_grade_3() -> void:
	_login(3)
	_app.goto("album")
	assert_true(_screen().tab_subjects().has("fen"))

func _lock(id: String) -> void:
	_save.data["settings"]["daily_limit_min"] = 10
	# Süre sınırı cihaz başınadır; profil kimliği yalnızca çağrıyı okunur kılmak için.
	assert_ne(id, "")
	_save.data["usage"]["seconds"] = 9999
	_save.data["usage"]["day"] = _timer._effective_day()

func test_locked_profile_cannot_enter_play_scenes() -> void:
	var pid: String = _login(1)
	_lock(pid)
	for scene: String in ["world_map", "region_path", "lesson", "result", "album"]:
		_app.goto(scene, {"subject": "matematik", "node_id": N1})
		assert_eq(_app.current_scene_name(), "session_end", scene)

func test_limit_on_result_then_continue_goes_to_session_end() -> void:
	var pid: String = _login(1)
	_app.goto("result", {"stars": 3, "new_sticker": "", "unlocked": N2, "node_id": N1, "time_up": false, "subject": "matematik"})
	await wait_until(func() -> bool: return _screen().is_sequence_done(), 6.0)
	_lock(pid)
	_timer.limit_reached.emit()
	assert_eq(_app.current_scene_name(), "session_end")

func test_limit_during_result_animation_finishes_then_session_end() -> void:
	var pid: String = _login(1)
	_app.goto("result", {"stars": 2, "new_sticker": "", "unlocked": N2, "node_id": N1, "time_up": false, "subject": "matematik"})
	_lock(pid)
	_timer.limit_reached.emit()
	await wait_until(func() -> bool: return _app.current_scene_name() == "session_end", 6.0)
	assert_eq(_app.current_scene_name(), "session_end")

func test_continue_after_lock_goes_to_session_end() -> void:
	var pid: String = _login(1)
	_app.goto("result", {"stars": 1, "new_sticker": "", "unlocked": N2, "node_id": N1, "time_up": false, "subject": "matematik"})
	await wait_until(func() -> bool: return _screen().is_sequence_done(), 6.0)
	var scr: Node = _screen()
	_lock(pid)
	scr.continue_button().pressed.emit()
	assert_eq(_app.current_scene_name(), "session_end")

func test_album_limit_goes_to_session_end() -> void:
	_login(1)
	_app.goto("album")
	_timer.limit_reached.emit()
	assert_eq(_app.current_scene_name(), "session_end")

func test_album_selected_tab_has_shape_cue() -> void:
	_login(1)
	_app.goto("album")
	assert_true(_screen().tab_selected("matematik"))
	assert_false(_screen().tab_selected("turkce"))
	_screen().select_subject("turkce")
	assert_true(_screen().tab_selected("turkce"))
	assert_false(_screen().tab_selected("matematik"))
	assert_true(_screen().tab_scale("turkce") > _screen().tab_scale("matematik"))

func test_album_has_title_plaque_and_large_centered_grid() -> void:
	_login(1)
	(_save.data["profiles"][0]["stickers"] as Array).append("st.matematik.elma")
	_app.goto("album")
	assert_not_null(_screen().title_plaque(), "başlık plaketi olmalı")
	assert_eq(_screen().title_text(), Strings.t("album.title"))
	assert_eq(_screen().grid_columns(), 3, "büyük yuvalar 3 sütunlu ızgarada")
	var earned: Control = _screen().slot_image("st.matematik.elma")
	var empty: Control = _screen().slot_image("st.matematik.armut")
	assert_gte((earned.get_parent() as Control).custom_minimum_size.x, 240.0, "yuvalar büyük")
	assert_eq(earned.modulate.a, 1.0, "kazanılan çıkartma tam görünür")
	assert_lt(empty.modulate.a, 1.0, "boş yuva soluk")

func test_album_selected_tab_scale_survives_layout() -> void:
	_login(1)
	_app.goto("album")
	await wait_physics_frames(3)
	assert_gt(_screen().tab_scale("matematik"), 1.0, "kap sıralaması seçili sekme büyütmesini silmemeli")
	assert_eq(_screen().tab_scale("turkce"), 1.0)

func test_result_buttons_have_icons() -> void:
	_login(1)
	_app.goto("result", {"stars": 1, "new_sticker": "", "unlocked": "", "node_id": N1, "time_up": false, "subject": "matematik"})
	assert_ne(str(_screen().continue_button().get("icon_key")), "")
	assert_ne(str(_screen().replay_button().get("icon_key")), "")

func test_region_labels_fit_inside_cards() -> void:
	_login(1)
	_app.goto("world_map")
	await wait_process_frames(3)
	var cards: Array[Button] = []
	for subject: String in _screen().visible_subjects():
		cards.append(_screen().region_button(subject))
	for card: Button in cards:
		var rect: Rect2 = card.get_global_rect()
		for label: Node in card.find_children("*", "Label", true, false):
			var l: Label = label as Label
			if not l.is_visible_in_tree():
				continue
			var lr: Rect2 = l.get_global_rect()
			assert_true(rect.grow(1.0).encloses(lr), "yazı kartın içinde: %s" % l.text)
			var font: Font = l.get_theme_font("font")
			var widest: float = 0.0
			for word: String in l.text.split(" "):
				widest = maxf(widest, font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x)
			assert_lte(widest, lr.size.x, "en uzun kelime satıra sığar: %s" % l.text)

func test_map_badges_sit_inside_island_without_overlap() -> void:
	_login(1)
	_app.goto("world_map")
	var island: Rect2 = _screen().island_rect()
	var rects: Array[Rect2] = []
	for s: String in _screen().visible_subjects():
		rects.append(_screen().region_button(s).get_rect())
	rects.append(_screen().tree_button().get_rect())
	for i: int in rects.size():
		assert_true(island.encloses(rects[i]), "rozet %d ada içinde" % i)
		assert_true(rects[i].size.y >= 128.0, "rozet %d dokunma hedefi" % i)
		for j: int in range(i + 1, rects.size()):
			assert_false(rects[i].intersects(rects[j]), "rozet %d ve %d çakışmamalı" % [i, j])

func test_map_has_one_island_over_plain_sea() -> void:
	# 16:9 dışındaki ekranlarda (iPad 4:3, 20:9 telefonlar) arkada ikinci, büyütülmüş bir ada
	# görünmemeli: arka katman düz deniz rengi, ada kenarları ona erir.
	_login(1)
	_app.goto("world_map")
	await wait_process_frames(2)
	var islands: int = 0
	for n: Node in _screen().find_children("*", "TextureRect", true, false):
		if str(n.get("key")) == "map.island":
			islands += 1
			assert_not_null((n as CanvasItem).material, "ada kenarı denize erir")
	assert_eq(islands, 1, "haritada tek ada")
	var sea: ColorRect = _screen().get_node_or_null("Sea") as ColorRect
	assert_not_null(sea, "düz deniz katmanı")
	if sea != null:
		assert_eq(sea.size, _screen().size, "deniz ekranı doldurur")

func test_path_stops_numbered_and_open_stop_pulses() -> void:
	_login(1)
	_app.goto("region_path", {"subject": "matematik"})
	assert_eq(_screen().stop_number(N1), 1)
	assert_eq(_screen().stop_number(N2), 2)
	assert_true(_screen().stop_pulsing(N1))
	assert_true(_screen().stop_marked(N1))
	assert_false(_screen().stop_pulsing(N2))
	assert_false(_screen().stop_marked(N2))

func test_open_stop_does_not_pulse_with_reduce_motion() -> void:
	_login(1)
	_save.data["settings"]["reduce_motion"] = true
	_app.goto("region_path", {"subject": "matematik"})
	assert_false(_screen().stop_pulsing(N1))
	assert_true(_screen().stop_marked(N1), "hareketsiz kalın halka")
	assert_false(_screen().stop_marked(N2))

const REPLAY_SCRIPT: String = "res://scenes/components/replay_voice_button.gd"

func _replay_buttons(n: Node) -> Array[Button]:
	var out: Array[Button] = []
	for c: Node in n.find_children("*", "Button", true, false):
		var s: Script = c.get_script() as Script
		if s != null and s.resource_path == REPLAY_SCRIPT:
			out.append(c as Button)
	return out

func test_replay_button_looks_the_same_on_every_screen() -> void:
	var id: String = _login(1)
	var screens: Array = [["world_map", {}], ["region_path", {"subject": "matematik"}],
		["lesson", {"node_id": N1}], ["album", {}], ["session_end", {}]]
	for entry: Array in screens:
		_app.goto(str(entry[0]), entry[1] as Dictionary)
		await wait_process_frames(3)
		var buttons: Array[Button] = _replay_buttons(_screen())
		assert_eq(buttons.size(), 1, "%s: tek tekrar dinle düğmesi" % entry[0])
		if buttons.is_empty():
			continue
		var b: Button = buttons[0]
		assert_eq(b.size, Vector2(128, 128), "%s: 128 px" % entry[0])
		var box: StyleBoxFlat = b.get_theme_stylebox("normal") as StyleBoxFlat
		assert_not_null(box, "%s: kil kutusu" % entry[0])
		if box != null:
			assert_eq(box.bg_color, ClayStyle.CREAM, "%s: bej kil zemin" % entry[0])
			assert_gte(box.corner_radius_top_left, 64, "%s: yuvarlak" % entry[0])
		var icon: Control = b.get_node("Icon") as Control
		assert_true(Rect2(Vector2.ZERO, b.size).encloses(Rect2(icon.position, icon.size)),
			"%s: simge düğmenin içinde (zemin görünür)" % entry[0])
	assert_ne(id, "")

func test_path_stars_never_overlap_neighbour_stops() -> void:
	var id: String = _login(1)
	var no_results: Array[RoundResult] = []
	_progress.record_node(id, N1, no_results)
	_app.goto("region_path", {"subject": "matematik", "highlight": N2})
	await wait_process_frames(2)
	var ids: Array[String] = _screen().stop_ids()
	for i: int in ids.size():
		var stars: Array[Rect2] = _screen().star_rects(ids[i])
		for j: int in ids.size():
			if j == i:
				continue
			var other: Rect2 = _screen().stop_footprint(ids[j])
			for r: Rect2 in stars:
				assert_false(r.intersects(other), "durak %d yıldızı durak %d ile çakışmamalı" % [i + 1, j + 1])
	assert_eq(_screen().star_rects(N1).size(), 3)

func test_every_label_uses_andika() -> void:
	_login(1)
	for scene: String in ["world_map", "album", "session_end"]:
		_app.goto(scene)
		await wait_process_frames(2)
		for c: Node in _screen().find_children("*", "", true, false):
			if c is Label or c is Button:
				var f: Font = (c as Control).get_theme_font("font")
				assert_eq(f.get_font_name(), "Andika", "%s: %s Andika" % [scene, c.name])
	_app.goto("lesson", {"node_id": N1})
	var ok: bool = await wait_until(func() -> bool: return _screen().current_game() != null, 6.0)
	assert_true(ok)
	for c: Node in _screen().find_children("*", "Label", true, false):
		assert_eq((c as Label).get_theme_font("font").get_font_name(), "Andika", "ders: %s" % c.get_path())

## Ünite süsü kuralı: açık süs sayısı decor_count ile kurulur (yıldız eşiği yok).
func _decor_profile(count: int) -> String:
	var pid: String = _login(1)
	_progress.decor_path = "res://tests/fixtures/tree_house.json"
	_save.data["profiles"][0]["decor_count"] = count
	return pid

func test_tree_house_shelf_drag_place_and_store() -> void:
	var pid: String = _decor_profile(2)
	_app.goto("tree_house")
	var th: Node = _screen()
	assert_eq(th.unlocked_items(), PackedStringArray(["decor.test_a", "decor.test_b"]))
	assert_eq(th.shelf_items(), PackedStringArray(["decor.test_a", "decor.test_b"]))
	assert_true(_fake.said.has("vo.genel.agac_ev_giris"))
	var room: Rect2 = th.room_rect()
	th.drop_item("decor.test_a", room.get_center())
	assert_eq(th.placed_items(), PackedStringArray(["decor.test_a"]))
	var pos: Vector2 = _progress.decor_layout(pid)["decor.test_a"]
	assert_almost_eq(pos.x, 0.5, 0.01)
	assert_almost_eq(pos.y, 0.5, 0.01)
	assert_true(room.has_point((th.item_control("decor.test_a") as Control).position + Vector2(100, 100)))
	th.drop_item("decor.test_a", th.shelf_rect().get_center())
	assert_eq(th.placed_items(), PackedStringArray())
	assert_eq(th.shelf_items().size(), 2)

## Üst raflar ekranın üst kısmında: süs ekranın en üstüne kadar çıkabilmeli.
func test_tree_house_item_reaches_top_shelf() -> void:
	var pid: String = _decor_profile(1)
	_app.goto("tree_house")
	var th: Node = _screen()
	th.drop_item("decor.test_a", Vector2(600, 100))
	assert_almost_eq((th.item_control("decor.test_a") as Control).position.y, 0.0, 1.0)
	assert_almost_eq((_progress.decor_layout(pid)["decor.test_a"] as Vector2).y, 0.0, 0.01)

func test_tree_house_layout_survives_reopen() -> void:
	_decor_profile(1)
	_app.goto("tree_house")
	_screen().drop_item("decor.test_a", _screen().room_rect().position + Vector2(10, 10))
	_app.goto("world_map")
	_app.goto("tree_house")
	assert_eq(_screen().placed_items(), PackedStringArray(["decor.test_a"]))
	assert_eq(_screen().shelf_items(), PackedStringArray())

## Yıldız sayacı ve kilit yuvası yok; sıradaki süsün silüeti ya da yeri gösterilmez.
func test_tree_house_no_counter_or_lock_slot() -> void:
	_decor_profile(0)
	_app.goto("tree_house")
	assert_eq(_screen().unlocked_items(), PackedStringArray())
	assert_false(_screen().has_method("counter_text"))
	assert_false(_screen().has_method("lock_slot"))
	assert_null(_screen().find_child("LockSlot", true, false))
	for l: Label in _screen().find_children("*", "Label", true, false):
		for ch: String in l.text:
			assert_false(ch >= "0" and ch <= "9", "rakamlı etiket: " + l.text)
	_app.goto("world_map")
	_decor_profile(2)
	_app.goto("tree_house")
	assert_null(_screen().find_child("LockSlot", true, false))
	assert_false(_fake.said.has("vo.genel.agac_ev_kilitli"))

func _mouse(pressed: bool, pos: Vector2) -> InputEventMouseButton:
	var e: InputEventMouseButton = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.position = pos
	e.global_position = pos
	return e

func _motion(pos: Vector2, rel: Vector2) -> InputEventMouseMotion:
	var e: InputEventMouseMotion = InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	e.relative = rel
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	return e

## Süse basar (süsün içinde `local` noktasına); ekran koordinatını döndürür.
func _press_item(th: Node, key: String, local: Vector2 = Vector2(100, 100)) -> Vector2:
	var item: Control = th.item_control(key) as Control
	var at: Vector2 = item.global_position + local
	item.gui_input.emit(_mouse(true, local))
	return at

func test_tree_house_new_badge_once_then_cleared() -> void:
	var pid: String = _decor_profile(2)
	_app.goto("tree_house")
	assert_eq(_screen().new_badge_keys(), PackedStringArray(["decor.test_a", "decor.test_b"]))
	var badge: Node = (_screen().item_control("decor.test_a") as Control).find_child("NewBadge", true, false)
	assert_not_null(badge)
	assert_eq((badge as Control).custom_minimum_size, Vector2(48, 48))
	assert_eq(_progress.decor_new_keys(pid).size(), 2, "sahnedeyken hâlâ yeni")
	_app.goto("world_map")
	await wait_process_frames(2)
	assert_eq(_progress.decor_new_keys(pid).size(), 0, "çıkınca görüldü sayılır")
	_app.goto("tree_house")
	await wait_process_frames(2)
	assert_eq(_screen().new_badge_keys(), PackedStringArray())
	assert_null((_screen().item_control("decor.test_a") as Control).find_child("NewBadge", true, false))
	# Yeni açılan süs yine bir kez rozetle gelir.
	_app.goto("world_map")
	await wait_process_frames(2)
	_save.data["profiles"][0]["decor_count"] = 3
	_app.goto("tree_house")
	await wait_process_frames(2)
	assert_eq(_screen().new_badge_keys(), PackedStringArray(["decor.test_c"]))

func test_tree_house_new_items_first_on_shelf() -> void:
	_decor_profile(3)
	_save.data["profiles"][0]["decor_seen"] = 1
	_app.goto("tree_house")
	await wait_process_frames(2)
	var th: Node = _screen()
	assert_eq(th.new_badge_keys(), PackedStringArray(["decor.test_b", "decor.test_c"]))
	var xa: float = (th.item_control("decor.test_a") as Control).position.x
	var xb: float = (th.item_control("decor.test_b") as Control).position.x
	var xc: float = (th.item_control("decor.test_c") as Control).position.x
	assert_lt(xb, xc)
	assert_lt(xc, xa, "eski süs yenilerden sonra")

func test_tree_house_badge_removed_on_first_drag() -> void:
	_decor_profile(1)
	_app.goto("tree_house")
	var th: Node = _screen()
	var item: Control = th.item_control("decor.test_a") as Control
	assert_not_null(item.find_child("NewBadge", true, false))
	var at: Vector2 = _press_item(th, "decor.test_a")
	th._input(_motion(at + Vector2(0, -60), Vector2(0, -60)))
	th._input(_mouse(false, at + Vector2(0, -60)))
	await wait_process_frames(2)
	assert_null(item.find_child("NewBadge", true, false))
	assert_eq(th.new_badge_keys(), PackedStringArray())

func test_tree_house_horizontal_drag_scrolls_shelf() -> void:
	_login(1)
	_save.data["profiles"][0]["decor_count"] = 30
	_app.goto("tree_house")
	await wait_process_frames(3)
	var th: Node = _screen()
	var key: String = th.shelf_items()[3]
	var item: Control = th.item_control(key) as Control
	var at: Vector2 = _press_item(th, key)
	th._input(_motion(at + Vector2(-60, 5), Vector2(-60, 5)))
	th._input(_motion(at + Vector2(-260, 5), Vector2(-200, 0)))
	th._input(_mouse(false, at + Vector2(-260, 5)))
	assert_gt(th.shelf_scroll().scroll_horizontal, 100, "raf kaydı")
	assert_eq(th.item_toy_index(key), 0, "oyuncak oynamadı")
	assert_eq(th.placed_items().size(), 0)
	assert_eq(item.get_parent(), th.shelf_scroll().get_child(0), "süs raftan kalkmadı")

## Ölçeklenmiş ekranda yavaş sürükleme 1 px'den küçük adımlar verir; kesir kaybolmaz, raf kayar.
func test_tree_house_slow_shelf_drag_accumulates() -> void:
	_login(1)
	_save.data["profiles"][0]["decor_count"] = 30
	_app.goto("tree_house")
	await wait_process_frames(3)
	var th: Node = _screen()
	var key: String = th.shelf_items()[3]
	var at: Vector2 = _press_item(th, key)
	th._input(_motion(at + Vector2(-60, 0), Vector2(-60, 0)))
	var start: int = th.shelf_scroll().scroll_horizontal
	var pos: Vector2 = at + Vector2(-60, 0)
	for i: int in 10:
		pos += Vector2(-0.4, 0)
		th._input(_motion(pos, Vector2(-0.4, 0)))
	th._input(_mouse(false, pos))
	assert_almost_eq(th.shelf_scroll().scroll_horizontal - start, 4, 1, "on 0,4 px adım ~4 px kaydırır")

func test_tree_house_diagonal_pull_lifts_item() -> void:
	_login(1)
	_save.data["profiles"][0]["decor_count"] = 30
	_app.goto("tree_house")
	await wait_process_frames(3)
	var th: Node = _screen()
	var key: String = th.shelf_items()[0]
	var at: Vector2 = _press_item(th, key)
	th._input(_motion(at + Vector2(-40, -40), Vector2(-40, -40)))
	assert_eq(th.shelf_scroll().scroll_horizontal, 0)
	th._input(_motion(at + Vector2(-40, -500), Vector2(0, -460)))
	th._input(_mouse(false, at + Vector2(-40, -500)))
	assert_eq(th.placed_items(), PackedStringArray([key]))

func test_tree_house_motion_without_button_clears_drag() -> void:
	_decor_profile(1)
	_app.goto("tree_house")
	var th: Node = _screen()
	var at: Vector2 = _press_item(th, "decor.test_a")
	var m: InputEventMouseMotion = _motion(at + Vector2(0, -50), Vector2(0, -50))
	m.button_mask = 0
	th._input(m)
	th._input(_mouse(false, at))
	assert_eq(th.item_toy_index("decor.test_a"), 0, "takılı basış temizlendi, dokunma sayılmadı")
	th._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)

func test_tree_house_tap_plays_toy_not_drag() -> void:
	_decor_profile(1)
	_app.goto("tree_house")
	var th: Node = _screen()
	th.drop_item("decor.test_a", th.room_rect().get_center())
	var item: Control = th.item_control("decor.test_a") as Control
	var before: Vector2 = item.position
	var at: Vector2 = _press_item(th, "decor.test_a")
	assert_eq(th.item_toy_index("decor.test_a"), 0)
	# 5 px'lik titreme hâlâ dokunmadır.
	th._input(_motion(at + Vector2(3, 4), Vector2(3, 4)))
	th._input(_mouse(false, at + Vector2(3, 4)))
	assert_eq(th.item_toy_index("decor.test_a"), 1, "oyuncak adımı oynadı")
	assert_eq(item.position, before, "süs yerinden oynamadı")
	assert_eq(th.placed_items(), PackedStringArray(["decor.test_a"]))

func test_tree_house_tap_on_shelf_plays_toy() -> void:
	_decor_profile(1)
	_app.goto("tree_house")
	var th: Node = _screen()
	assert_eq(th.shelf_items(), PackedStringArray(["decor.test_a"]))
	var at: Vector2 = _press_item(th, "decor.test_a")
	th._input(_mouse(false, at))
	assert_eq(th.item_toy_index("decor.test_a"), 1)
	assert_eq(th.shelf_items(), PackedStringArray(["decor.test_a"]), "raftan kalkmadı")

func test_tree_house_tap_function_plays_toy() -> void:
	_decor_profile(1)
	_app.goto("tree_house")
	_screen().tap_item("decor.test_a")
	assert_eq(_screen().item_toy_index("decor.test_a"), 1)

func test_tree_house_drag_does_not_play_toy() -> void:
	var pid: String = _decor_profile(1)
	_app.goto("tree_house")
	var th: Node = _screen()
	var room: Rect2 = th.room_rect()
	th.drop_item("decor.test_a", room.get_center())
	var item: Control = th.item_control("decor.test_a") as Control
	var before: Vector2 = item.position
	var at: Vector2 = _press_item(th, "decor.test_a")
	th._input(_motion(at + Vector2(40, 0), Vector2(40, 0)))
	th._input(_motion(at + Vector2(80, 0), Vector2(40, 0)))
	th._input(_mouse(false, at + Vector2(80, 0)))
	assert_eq(th.item_toy_index("decor.test_a"), 0, "sürükleme oyuncağı oynatmaz")
	assert_almost_eq(item.position.x, before.x + 80.0, 1.0)
	assert_almost_eq((_progress.decor_layout(pid)["decor.test_a"] as Vector2).x * (room.size.x - 200.0) + room.position.x, before.x + 80.0, 2.0)

func test_tree_house_long_press_is_not_a_tap() -> void:
	_decor_profile(1)
	_app.goto("tree_house")
	var th: Node = _screen()
	th.drop_item("decor.test_a", th.room_rect().get_center())
	var at: Vector2 = _press_item(th, "decor.test_a")
	await wait_seconds(0.5)
	th._input(_mouse(false, at))
	assert_eq(th.item_toy_index("decor.test_a"), 0, "0,4 sn'den uzun basış dokunma sayılmaz")

func test_tree_house_pull_from_shelf_places_item() -> void:
	_decor_profile(1)
	_app.goto("tree_house")
	var th: Node = _screen()
	var at: Vector2 = _press_item(th, "decor.test_a")
	th._input(_motion(at + Vector2(0, -60), Vector2(0, -60)))
	th._input(_motion(at + Vector2(0, -400), Vector2(0, -340)))
	th._input(_mouse(false, at + Vector2(0, -400)))
	assert_eq(th.placed_items(), PackedStringArray(["decor.test_a"]))
	assert_eq(th.item_toy_index("decor.test_a"), 0)

## 30 açık süs: rafta yatay kaydırılır, hiçbiri ekran dışına taşmaz.
func test_tree_house_shelf_scrolls_with_30_items() -> void:
	_login(1)
	_save.data["profiles"][0]["decor_count"] = 30
	_app.goto("tree_house")
	await wait_process_frames(3)
	var th: Node = _screen()
	assert_eq(th.shelf_items().size(), 30)
	var scroll: ScrollContainer = th.shelf_scroll()
	assert_not_null(scroll)
	var view: Rect2 = Rect2(Vector2.ZERO, th.size)
	var first: Control = th.item_control(th.shelf_items()[0]) as Control
	assert_eq(first.size, Vector2(200, 200), "süs boyu değişmedi")
	assert_true(view.encloses(first.get_global_rect()))
	var bar: HScrollBar = scroll.get_h_scroll_bar()
	assert_gt(bar.max_value - bar.page, 1000.0, "kaydırılacak yer var")
	scroll.scroll_horizontal = int(bar.max_value - bar.page)
	await wait_process_frames(2)
	var last: Control = th.item_control(th.shelf_items()[29]) as Control
	assert_true(scroll.get_global_rect().encloses(last.get_global_rect()), "son süs rafta görünür")
	assert_true(view.encloses(last.get_global_rect()), "son süs ekran dışında değil")
	for k: String in th.shelf_items():
		var r: Rect2 = (th.item_control(k) as Control).get_global_rect()
		assert_true(r.size.x >= 128.0 and r.size.y >= 128.0)

func test_tree_house_limit_goes_to_session_end() -> void:
	_login(1)
	_app.goto("tree_house")
	_timer.limit_reached.emit()
	assert_eq(_app.current_scene_name(), "session_end")

## Sonuç ekranı artık yeni süsü göstermez ve duyurmaz (süs Ağaç Evi'nde "yeni" rozetiyle gelir).
func test_result_does_not_announce_decor() -> void:
	_login(1)
	_app.goto("result", {"stars": 3, "new_sticker": "", "new_decor": "decor.test_a", "unlocked": "", "node_id": N1, "time_up": false, "subject": "matematik"})
	await wait_until(func() -> bool: return _screen().is_sequence_done(), 6.0)
	assert_false(_screen().has_method("shown_decor"))
	assert_false(_fake.said.has("vo.genel.hediye"))

func test_review_cloud_appears_when_due_and_runs_review() -> void:
	var pid: String = _login(1)
	_app.goto("region_path", {"subject": "matematik"})
	assert_null(_screen().review_button(), "vadesi gelen çıktı yokken bulut yok")
	var results: Array[RoundResult] = []
	var r: RoundResult = RoundResult.new()
	r.wrong = 5
	r.outcomes = PackedStringArray(["TEST.1"])
	results.append(r)
	_progress.record_node(pid, N1, results)
	_app.goto("region_path", {"subject": "matematik"})
	assert_not_null(_screen().review_button(), "1 yıldız: kutu 1, vade bugün")
	assert_true(_fake.said.has("vo.genel.tekrar_bulutu"))
	_screen().tap_review()
	assert_eq(_app.current_scene_name(), "lesson")
	assert_true(_screen().is_review())
	assert_eq(_screen().round_count(), 3)
	await _win_lesson()
	var ok: bool = await wait_until(func() -> bool: return _app.current_scene_name() == "result", 6.0)
	assert_true(ok, "tekrar bitince sonuç ekranı")
	assert_false(_screen().replay_button().visible, "tekrar sonucunda tekrar oyna yok")
	assert_eq(_progress.best_stars(pid, N1), 1, "tekrar düğüm yıldızını değiştirmez")
	assert_eq(int(_save.data["profiles"][0]["outcomes"]["TEST.1"]["box"]), 2)
	await wait_until(func() -> bool: return _screen().is_sequence_done(), 6.0)
	_screen().continue_button().pressed.emit()
	assert_eq(_app.current_scene_name(), "region_path")
	assert_null(_screen().review_button(), "tekrardan sonra vade yarına geçti")
