extends SceneTree
# Geliştirici aracı: bütün ekranların ekran görüntüsünü build/screens/ altına alır.
# Görüntü için sanal ekran gerekir:
#   xvfb-run -s "-screen 0 1920x1080x24" godot --path . --rendering-method gl_compatibility \
#     --rendering-driver opengl3 --resolution 1920x1080 -s res://tools/ui_screenshots.gd
# Gerçek kayıt dosyasına dokunmaz (user://ui_shots kullanır).

const OUT_DIR: String = "res://build/screens"

var _app: Node
var _shots: int = 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	# build/ altındaki PNG'ler Godot'ya içe aktarılmasın (import önbelleği şişmesin).
	var ignore: String = ProjectSettings.globalize_path("res://build/.gdignore")
	if not FileAccess.file_exists(ignore):
		FileAccess.open(ignore, FileAccess.WRITE).close()
	var save: Node = root.get_node("SaveService")
	save.set_base_dir("user://ui_shots")
	for f: String in ["save_v1.json", "save_v1.bak.json", "save_v1.tmp.json"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://ui_shots/" + f))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://ui_shots"))
	save.load_or_create()
	_app = root.get_node("AppState")
	var narrator: Node = root.get_node("Narrator")
	narrator.tts_voice_lookup = func() -> Array: return []
	narrator.duration_scale = 0.05

	await _show("splash", {})
	await _frames(120)  # giriş animasyonu bitsin (düğme ve Bilge tam görünür)
	await _shot("01_splash")
	await _show("profile_create", {})
	await _shot("02_profile_create_avatar")
	await _shot_with_subtitle("02b_profile_create_subtitle", "vo.genel.avatar_sec")
	var pc: Node = _app.current_scene()
	if pc.has_method("pick_avatar"):
		pc.pick_avatar("avatar.tavsan")
		await _frames(10)
		await _shot("03_profile_create_grade")
		pc.pick_grade(1)
		await _frames(10)
		await _shot("04_profile_create_nickname")
	var progress: Node = root.get_node("Progress")
	if progress.profiles().is_empty():
		progress.create_profile("avatar.tavsan", "", 1)
	progress.create_profile("avatar.kedi", "Ece", 2)
	var pid: String = str(progress.profiles()[0]["id"])
	await _show("profile_select", {})
	await _shot("05_profile_select")
	await _shot_with_subtitle("05b_profile_select_subtitle", "vo.genel.profil_sec")
	_app.select_profile(pid)
	await _show("world_map", {})
	await _shot("06_world_map")
	await _shot_with_subtitle("06b_world_map_subtitle", "vo.genel.harita_giris")
	await _show("region_path", {"subject": "matematik"})
	await _shot("07_region_path")
	await _show("lesson", {"node_id": "g1.matematik.u02.n01"})
	await _frames(240)
	await _shot("08_lesson_count_choose")
	await _show("lesson", {"node_id": "g1.matematik.u02.n02"})
	await _frames(240)
	await _shot("09_lesson_drag_match")
	await _show("lesson", {"node_id": "g1.matematik.u02.n03"})
	await _frames(300)
	await _shot("10_lesson_listen_find")
	await _show("result", {"node_id": "g1.matematik.u02.n01", "stars": 3, "new_sticker": "st.matematik.elma", "unlocked": "g1.matematik.u02.n02", "subject": "matematik"})
	await _frames(240)
	await _shot("11_result")
	await _shot_with_subtitle("11b_result_subtitle", "vo.genel.cikartma")
	await _show("album", {})
	await _shot("12_album")
	await _show("parent_gate", {"next": {"scene": "parent_panel", "args": {}}})
	await _shot("13_parent_gate")
	await _shot_with_subtitle("13b_parent_gate_subtitle", "vo.genel.veli_cagir")
	_fake_outcomes(pid)
	await _show("parent_panel", {})
	await _shot("14_parent_panel")
	await _shot_with_subtitle("14b_parent_panel_no_subtitle", "vo.genel.veli_cagir")
	# Veli paneli bölümleri: her bölüm kendi karesinde (sayfa kaymaz).
	var panel: Node = _app.current_scene()
	for t: Array in [["home", "14c_parent_panel_home"], ["time", "14d_parent_panel_time"],
			["sound", "14f_parent_panel_sound"], ["profile", "14g_parent_panel_profile"]]:
		panel.select_tab(str(t[0]))
		await _frames(10)
		await _shot(str(t[1]))
	panel.request_delete()
	await _frames(10)
	await _shot("14e_parent_panel_delete_dialog")
	panel.cancel_delete()
	# Kayıt uyarısı şeridiyle en uzun bölüm (taşma denetimi).
	root.get_node("SaveService").last_load_status = "reset"
	panel.select_tab("sound")
	await _frames(10)
	await _shot("14h_parent_panel_warning_sound")
	panel.select_tab("progress")
	await _frames(10)
	await _shot("14i_parent_panel_warning_progress")
	root.get_node("SaveService").last_load_status = "loaded"
	# İlk kurulum ekranı (iki profil: öneri 15 dk) ve oturum sonundan gelen "Bugün" kartı.
	await _show("first_setup", {})
	await _shot("16_first_setup")
	await _today_card_shot(pid)
	await _show("session_end", {})
	await _shot("15_session_end")

	# --- Ek kareler: açılış (animasyon bitmiş), kazanılmış çıkartmalı albüm ---
	await _show("splash", {})
	await _frames(150)
	await _shot("16_splash_settled")
	for p: Variant in root.get_node("SaveService").data["profiles"]:
		if str((p as Dictionary)["id"]) == pid:
			(p as Dictionary)["stickers"] = ["st.matematik.elma", "st.matematik.balon"]
	await _show("album", {})
	await _shot("17_album_earned")
	# --- Ek kareler sonu ---

	# --- Harita ve patika ek kareleri (1. ve 3. sınıf haritası, ilk durak bitince patika) ---
	_app.select_profile(pid)
	await _show("world_map", {})
	await _shot("18_world_map_grade1")
	var g3: String = progress.create_profile("avatar.kedi", "Ali", 3)
	_app.select_profile(g3)
	await _show("world_map", {})
	await _shot("19_world_map_grade3")
	_app.select_profile(pid)
	var no_results: Array[RoundResult] = []
	progress.record_node(pid, "g1.matematik.u02.n01", no_results)
	await _show("region_path", {"subject": "matematik", "highlight": "g1.matematik.u02.n02"})
	await _frames(30)
	await _shot("20_region_path_after_n01")
	var path_scene: Node = _app.current_scene()
	var path_scroll: ScrollContainer = null
	for c: Node in path_scene.get_children():
		if c is ScrollContainer:
			path_scroll = c as ScrollContainer
	if path_scroll != null:
		path_scroll.scroll_horizontal = 100000
		await _frames(30)
		await _shot("21_region_path_scrolled_end")
	# --- ek kareler sonu ---

	# --- Faz 7a: Ağaç Evi (raf + odaya yerleştirilmiş süs) ve veli panelindeki öneriler ---
	await _tree_house_shots(pid)
	# --- Motivasyon M2a: ada yapıları (patika), inşa ortası, 30 süslü raf ---
	await _landmark_shots(pid)
	await _full_shelf_shot(pid)
	# --- Motivasyon M3: Bilge'nin deneme turu ve haritadaki isteği ---
	await _bilge_shots(pid)

	# --- Ders ekranları: ek kareler (yanlış cevap + ipucu 1, kalabalık sayma, eşleşme ortası) ---
	await _lesson_extras()
	# --- Faz 3 şablonları (runner'ın oyun alanına doğrudan kurulur) ---
	await _faz3_templates()
	# --- Faz 4a Türkçe şablonları ---
	await _faz4a_templates()
	# --- Veli paneli: dört profil ve uzun takma adla üst şerit ---
	progress.create_profile("avatar.kedi", "Mehmetcan123", 2)
	await _show("parent_panel", {})
	await _shot("14j_parent_panel_four_profiles")
	# --- Motivasyon M2b: ek parça (2. sınıf) ve haritada süsler (profil sınırı için en sonda) ---
	await _m2b_shots()
	print("ui_screenshots: %d görüntü -> %s" % [_shots, ProjectSettings.globalize_path(OUT_DIR)])
	var missing: PackedStringArray = []
	for k: String in root.get_node("AssetRegistry").missing_keys():
		if not k.begins_with("vo.") and not k.begins_with("sfx.") and not k.begins_with("music."):
			missing.append(k)
	missing.sort()
	print("ui_screenshots: eksik görsel %d: %s" % [missing.size(), ", ".join(missing)])
	quit(0)

## Ağaç evi: 30 yıldızla üç süs açık, biri odada; sıradaki süsün kilidi rafta.
func _tree_house_shots(pid: String) -> void:
	var progress: Node = root.get_node("Progress")
	for p: Variant in root.get_node("SaveService").data["profiles"]:
		if str((p as Dictionary)["id"]) == pid:
			var nodes: Dictionary = (p as Dictionary)["nodes"]
			for i: int in 10:
				nodes["g1.ornek.u99.n%02d" % i] = {"best_stars": 3, "plays": 1}
	_app.select_profile(pid)
	await _show("tree_house", {})
	await _shot("70_tree_house_shelf")
	var items: PackedStringArray = progress.decor_unlocked(pid)
	if not items.is_empty():
		progress.place_decor(pid, items[0], Vector2(0.3, 0.6))
	await _show("tree_house", {})
	await _shot("71_tree_house_placed")

## 1. sınıf Türkçe: ilk üç bölüm bitmiş, yapıları kurulmuş (üçüncüsü saygılı bayrak direği;
## yapım alanı dördüncü bölümde, avatar açık durakta); sonra dördüncü bölüm (posta kutusu,
## dokunarak kurulan) bitirilip inşası ortada (3 dokunuştan 2'si) yakalanır.
func _landmark_shots(pid: String) -> void:
	var progress: Node = root.get_node("Progress")
	var segs: Array[Dictionary] = progress.landmark_segments(1, "turkce")
	if segs.size() < 4:
		print("ui_screenshots: Türkçe 1. sınıf için en az 4 bölüm gerekir; yapı kareleri atlandı")
		return
	var prof: Dictionary = _profile_of(pid)
	var nodes: Dictionary = prof["nodes"]
	var shown: Array = []
	for i: int in 3:
		for n: String in segs[i]["nodes"]:
			nodes[n] = {"best_stars": 3, "plays": 1}
		shown.append(str(segs[i]["id"]))
	prof["landmarks_shown"] = shown
	_app.select_profile(pid)
	await _show("region_path", {"subject": "turkce"})
	await _frames(60)
	await _shot("17_region_path_landmarks")
	# Dördüncü bölümü bitir (segs[2] saygılı bayrak, dokunuşsuz): inşası bekliyor; yapım alanı
	# yerine dokunarak inşa oynar, ortada yakalanır.
	for n: String in segs[3]["nodes"]:
		nodes[n] = {"best_stars": 3, "plays": 1}
	await _show("region_path", {"subject": "turkce"})
	var scene: Node = _app.current_scene()
	for i: int in 240:
		var plot: Control = scene.call("build_plot") as Control
		if plot != null and plot.call("started"):
			break
		await process_frame
	var bp: Control = scene.call("build_plot") as Control
	if bp != null and not bool(bp.call("is_complete")):
		bp.call("tap")
		await create_timer(0.4).timeout
		bp.call("tap")
		await _frames(30)
	await _shot("17b_region_path_build")

## 30 süs açık Ağaç Evi rafı: ilk 24'ü görülmüş, son 6 yeni (yıldız rozeti).
func _full_shelf_shot(pid: String) -> void:
	var prof: Dictionary = _profile_of(pid)
	prof["decor_count"] = 30
	prof["decor_seen"] = 24
	_app.select_profile(pid)
	await _show("tree_house", {})
	await _shot("18_tree_house_full_shelf")

## Bilge'nin deneme turu (2. sınıf, seçilen durak) ve haritada Bilge'nin sözsüz isteği.
## Profil geçici olarak 2. sınıf yapılır; sonunda eski sınıfa ve oturum durumuna döner.
func _bilge_shots(pid: String) -> void:
	var progress: Node = root.get_node("Progress")
	var node_id: String = "g2.matematik.u03.n03"
	var node: Dictionary = root.get_node("ContentDB").node(node_id)
	if node.is_empty():
		print("ui_screenshots: %s bulunamadı; Bilge kareleri atlandı" % node_id)
		return
	var prof: Dictionary = _profile_of(pid)
	var old_grade: int = int(prof["grade"])
	progress.set_grade(pid, 2)
	var today: int = int(root.get_node("Progress").clock.today())
	for code: Variant in node.get("outcomes", []):
		prof["outcomes"][str(code)] = {"mastery": 0.97, "box": 3, "due": today + 5, "n": 10, "adj": 0}
	_app.select_profile(pid)
	await _show("lesson", {"node_id": node_id})
	# Önceki turları hatasız oyna; Bilge turunda Bilge'nin işareti belirince (deneme görünümü
	# hâlâ açıkken: Bilge ortada, yanında tahta) görüntü alınır.
	var trial: bool = false
	for i: int in 12:
		# Gerçek giriş sesi uzun sürebilir (sanal süre ölçeği yalnızca sessiz satırlara uygulanır).
		var t0: int = Time.get_ticks_msec()
		var g: Node = _runner_game()
		while Time.get_ticks_msec() - t0 < 60000:
			g = _runner_game()
			if g != null and (bool(g.get("bilge_mode")) or bool(g.call("_can_input"))):
				break
			await process_frame
		if g == null:
			break
		if bool(g.get("bilge_mode")):
			var bilge: Node = _app.current_scene().get_node("Bilge")
			while Time.get_ticks_msec() - t0 < 60000 and not (bool(bilge.call("is_trial")) and g.find_child("BilgeMark", true, false) != null):
				await process_frame
			await create_timer(0.45).timeout
			trial = bool(bilge.call("is_trial"))
			await _shot("19_bilge_trial")
			break
		await _frames(20)
		g.call("_debug_choose", int(g.call("_debug_correct_index")))
		await _frames(60)
	if not trial:
		print("ui_screenshots: Bilge turu oluşmadı; 19_bilge_trial atlandı")
	# Haritada balon: oturum başına bir kez; bayrak sıfırlanır.
	_app.wish_shown = false
	await _show("world_map", {})
	# Balon giriş satırı bitince belirir; gerçek ses uzun sürebilir.
	var t1: int = Time.get_ticks_msec()
	while _app.current_scene().call("wish_view") == null and Time.get_ticks_msec() - t1 < 60000:
		await process_frame
	await _frames(60)
	if _app.current_scene().call("wish_view") == null:
		print("ui_screenshots: balon belirmedi; 20_wish_balloon_map boş harita")
	await _shot("20_wish_balloon_map")
	progress.set_grade(pid, old_grade)
	_app.select_profile(pid)
	_app.wish_shown = false

## Profilin `count` bölümünü bitirir ve yapılarını kurulmuş (gösterilmiş) sayar.
func _finish_segments(pid: String, grade: int, subject: String, count: int) -> void:
	var progress: Node = root.get_node("Progress")
	var prof: Dictionary = _profile_of(pid)
	var nodes: Dictionary = prof["nodes"]
	var shown: Array = prof.get("landmarks_shown", []) if prof.get("landmarks_shown") is Array else []
	var segs: Array[Dictionary] = progress.landmark_segments(grade, subject)
	for i: int in mini(count, segs.size()):
		for n: String in segs[i]["nodes"]:
			nodes[n] = {"best_stars": 3, "plays": 1}
		shown.append(str(segs[i]["id"]))
	prof["landmarks_shown"] = shown

## Motivasyon M2b: 2. sınıf Türkçe patikasında ek parçalı yapı ve birkaç yapılı harita.
func _m2b_shots() -> void:
	var progress: Node = root.get_node("Progress")
	# Profil sınırı (4) için öncekiler silinir; bu kare en sonda alınır.
	var ids: Array[String] = []
	for p: Variant in root.get_node("SaveService").data["profiles"]:
		ids.append(str((p as Dictionary)["id"]))
	for id: String in ids:
		progress.delete_profile(id)
	# 21: 1. sınıfta kurulan çöp kutusu, 2. sınıfta aynı temanın ünitesi bitince ek parça (flama) alır.
	var p2: String = progress.create_profile("avatar.kedi", "Zeynep", 2)
	_finish_segments(p2, 1, "turkce", 2)
	_finish_segments(p2, 2, "turkce", 1)
	_app.select_profile(p2)
	await _show("region_path", {"subject": "turkce"})
	await _frames(60)
	await _shot("21_region_path_addon")
	# 22: 1. sınıf profili, üç dersten kurulmuş birkaç yapı haritada süs olarak.
	var p1: String = progress.create_profile("avatar.tavsan", "Deniz", 1)
	_finish_segments(p1, 1, "turkce", 6)
	_finish_segments(p1, 1, "matematik", 6)
	_finish_segments(p1, 1, "hayat_bilgisi", 4)
	_app.select_profile(p1)
	await _show("world_map", {})
	await _frames(30)
	await _shot("22_world_map_landmarks")

func _profile_of(pid: String) -> Dictionary:
	for p: Variant in root.get_node("SaveService").data["profiles"]:
		if str((p as Dictionary)["id"]) == pid:
			return p as Dictionary
	return {}

## Uzun süren bir satırla altyazı balonu ekrandayken görüntü alır, sonra anlatımı keser.
func _shot_with_subtitle(name: String, line_id: String) -> void:
	var narrator: Node = root.get_node("Narrator")
	var scale: float = float(narrator.get("duration_scale"))
	narrator.set("duration_scale", 5.0)
	narrator.say(line_id)
	await _frames(30)
	await _shot(name)
	narrator.stop()
	narrator.set("duration_scale", scale)
	await _frames(2)

## Veli paneli İlerleme karesi için 1. sınıf Matematik çıktılarına örnek ustalık yazar.
func _fake_outcomes(pid: String) -> void:
	var content: Node = root.get_node("ContentDB")
	var codes: Array[String] = []
	for u: Dictionary in content.units(1, "matematik"):
		for n: Dictionary in u["nodes"]:
			for code: Variant in n.get("outcomes", []):
				if not codes.has(str(code)):
					codes.append(str(code))
	var today: int = int(root.get_node("Progress").clock.today())
	for p: Variant in root.get_node("SaveService").data["profiles"]:
		if str((p as Dictionary)["id"]) != pid:
			continue
		var outs: Dictionary = (p as Dictionary)["outcomes"]
		for i: int in mini(codes.size(), 8):
			outs[codes[i]] = {"mastery": 0.25 + 0.09 * i, "box": 2, "due": today + 1, "last_day": today - i}

## Süre bölümü, oturum sonundan gelişle: bugün iki ders (MAT. ve T. kodu) ve iki çocuğun dakikaları.
func _today_card_shot(pid: String) -> void:
	var today: int = int(root.get_node("Progress").clock.today())
	var data: Dictionary = root.get_node("SaveService").data
	for p: Variant in data["profiles"]:
		if str((p as Dictionary)["id"]) != pid:
			continue
		for code: String in ["MAT.1.1.1", "T.D.1.1"]:
			(p as Dictionary)["outcomes"][code] = {"mastery": 0.5, "box": 2, "due": today + 1, "last_day": today}
	var per: Dictionary = {}
	var minutes: int = 12
	for p: Dictionary in root.get_node("Progress").profiles():
		per[str(p["id"])] = minutes * 60
		minutes -= 5
	data["usage"] = {"day": int(root.get_node("SessionTimer").effective_day()), "seconds": 1020,
		"unlocked_day": -1, "profiles": per}
	await _show("parent_panel", {"tab": "time", "today": true})
	await _shot("14k_parent_panel_today")

## Ders şablonlarının ara durumları. Yanlış cevaplar runner'ın gerçek geri bildirim akışından geçer.
func _lesson_extras() -> void:
	# count_choose: iki yanlış -> ipucu 1 (nesneler sırayla zıplar).
	await _show("lesson", {"node_id": "g1.matematik.u02.n01"})
	await _wait_game()
	await _wrong_twice()
	await _frames(20)
	await _shot("22_lesson_count_choose_hint1")
	# Kalabalık sayma: 6 ve 11 nesne.
	await _show("lesson", {"node_id": "g1.matematik.u02.n04"})
	await _wait_game()
	await _shot("23_lesson_count_choose_6")
	await _show("lesson", {"node_id": "g1.matematik.u02.n05"})
	await _wait_game()
	await _shot("24_lesson_count_choose_11")
	# 20 nesne: şablon doğrudan runner'ın oyun alanına kurulur (yalnızca görüntü için).
	var runner: Node = _app.current_scene()
	var area: Control = runner.get_node("Host/GameArea") as Control
	for c: Node in area.get_children():
		c.queue_free()
	var cc: Control = (load("res://scenes/games/count_choose/count_choose.tscn") as PackedScene).instantiate() as Control
	area.add_child(cc)
	var ctx: RoundContext = RoundContext.new()
	ctx.rng.seed = 3
	cc.call("setup", {"item": "item.oyuncak.top", "count": 20, "choices": [18, 19, 20]}, 1, ctx)
	await _frames(20)
	await _shot("25_lesson_count_choose_20")
	# 4 çiftli drag_match, bir çift yerleşmiş (yalnızca görüntü için doğrudan kurulur).
	cc.queue_free()
	var dm4: Control = (load("res://scenes/games/drag_match/drag_match.tscn") as PackedScene).instantiate() as Control
	area.add_child(dm4)
	var pairs: Array = []
	for v: int in [2, 3, 4, 5]:
		pairs.append({"left": {"type": "text", "value": "label.cetele.%d" % v}, "right": {"type": "number", "value": v}})
	dm4.call("setup", {"pairs": pairs}, 1, ctx)
	await _frames(5)
	var s4: Array = dm4.call("_debug_right_slots")
	dm4.call("_debug_drop", 1, s4.find(1))
	await _frames(30)
	await _shot("26_lesson_drag_match_4_pairs")
	# drag_match: bir eşleşme yapılmış, sonra iki yanlış -> ipucu 1 (doğru yuva parlar).
	await _show("lesson", {"node_id": "g1.matematik.u02.n02"})
	await _wait_game()
	var dm: Node = _runner_game()
	var slots: Array = dm.call("_debug_right_slots")
	await _frames(10)
	if slots.size() >= 3:
		dm.call("_debug_drop", 2, slots.find(2))
		await _frames(30)
	await _wrong_twice()
	await _frames(20)
	await _shot("27_lesson_drag_match_hint1")
	# listen_find: iki yanlış -> ipucu 1 (bir yanlış seçenek soluklaşır).
	await _show("lesson", {"node_id": "g1.matematik.u02.n03"})
	await _wait_game()
	await _wrong_twice()
	await _frames(30)
	await _shot("28_lesson_listen_find_hint1")

## Faz 3 şablonları: her biri bir ders ekranının oyun alanında, bazıları ipucu 1 ile.
## [ad, şablon, params, zorluk, ipucu]
const FAZ3_SHOTS: Array = [
	["29_sequence_numbers", "sequence", {"items": [{"type": "number", "value": 2}, {"type": "number", "value": 4}, {"type": "number", "value": 6}, {"type": "number", "value": 8}, {"type": "number", "value": 10}]}, 1, 0],
	["30_balloon_pop", "balloon_pop", {"a": 7, "op": "+", "b": 5, "choices": [12, 11, 13, 14]}, 2, 0],
	["31_balloon_pop_hint1", "balloon_pop", {"a": 9, "op": "-", "b": 4, "choices": [5, 6, 4]}, 1, 1],
	["32_pattern_shapes", "pattern", {"kind": "repeat", "length": 9, "unit": [{"shape": "circle", "color": "red"}, {"shape": "triangle", "color": "blue"}, {"shape": "star", "color": "yellow"}]}, 2, 0],
	["33_pattern_numbers_hint1", "pattern", {"kind": "number", "start": 5, "step": 5, "length": 7}, 1, 1],
	["34_balance_compare_items", "balance", {"mode": "scale", "ask": "compare", "left": [4], "right": [6], "item": "item.meyve.elma"}, 1, 0],
	["35_balance_missing_hint1", "balance", {"mode": "scale", "ask": "missing", "left": [3, 4], "right": [5, null], "choices": [1, 2, 3]}, 1, 1],
	["36_number_line_place", "balance", {"mode": "number_line", "ask": "place", "min": 0, "max": 100, "tick": 10, "value": 70}, 2, 0],
	["37_clock_read", "clock_money", {"mode": "clock", "ask": "read", "hour": 3, "minute": 30, "choices": [{"hour": 3, "minute": 30}, {"hour": 6, "minute": 15}, {"hour": 6, "minute": 0}]}, 1, 0],
	["38_clock_set_hint1", "clock_money", {"mode": "clock", "ask": "set", "hour": 2, "minute": 15}, 2, 1],
	["39_money_count_hint1", "clock_money", {"mode": "money", "ask": "count", "unit": "tl", "items": ["tl_5", "tl_10", "tl_1", "tl_1"], "choices": [16, 17, 18]}, 3, 1],
	["40_money_pay", "clock_money", {"mode": "money", "ask": "pay", "unit": "kr", "amount": 75, "wallet": ["kr_50", "kr_25", "kr_10", "kr_5"]}, 1, 0],
	["41_pizza_split", "fraction_pizza", {"ask": "split", "parts": 4}, 3, 0],
	["42_pizza_select", "fraction_pizza", {"ask": "select", "parts": 8, "take": 3}, 1, 0],
	# Faz 5a şablonları
	["60_sort_bins_two", "sort_bins", {"bins": [{"label": {"type": "item", "value": "item.simge.canli"}, "shape": "heart", "color": "green"}, {"label": {"type": "item", "value": "item.simge.cansiz"}, "shape": "square", "color": "blue"}], "items": [{"token": {"type": "item", "value": "item.hayvan.kedi"}, "bin": 0}, {"token": {"type": "item", "value": "item.oyuncak.top"}, "bin": 1}, {"token": {"type": "item", "value": "item.doga.cicek"}, "bin": 0}, {"token": {"type": "item", "value": "item.esya.firca"}, "bin": 1}, {"token": {"type": "item", "value": "item.hayvan.kus"}, "bin": 0}, {"token": {"type": "item", "value": "item.esya.kasik"}, "bin": 1}]}, 1, 0],
	["61_sort_bins_three_hint1", "sort_bins", {"bins": [{"label": {"type": "number", "value": 1}, "shape": "circle"}, {"label": {"type": "number", "value": 2}, "shape": "triangle"}, {"label": {"type": "number", "value": 3}, "shape": "star"}], "items": [{"token": {"type": "text", "value": "|"}, "bin": 0}, {"token": {"type": "text", "value": "||"}, "bin": 1}, {"token": {"type": "text", "value": "|||"}, "bin": 2}, {"token": {"type": "number", "value": 1}, "bin": 0}, {"token": {"type": "number", "value": 2}, "bin": 1}, {"token": {"type": "number", "value": 3}, "bin": 2}, {"token": {"type": "item", "value": "item.meyve.elma"}, "bin": 0}, {"token": {"type": "item", "value": "item.meyve.armut"}, "bin": 1}, {"token": {"type": "item", "value": "item.meyve.muz"}, "bin": 2}]}, 3, 1],
	["62_scenario", "scenario", {"scene": "item.trafik.yaya_gecidi", "choices": [{"token": {"type": "item", "value": "item.trafik.kaldirimda_bekle"}, "correct": true}, {"token": {"type": "item", "value": "item.trafik.kosarak_gec"}, "correct": false}, {"token": {"type": "item", "value": "item.trafik.top_pesinden"}, "correct": false}]}, 2, 0],
	["63_scenario_hint1", "scenario", {"scene": "item.trafik.yaya_gecidi", "choices": [{"token": {"type": "item", "value": "item.trafik.kaldirimda_bekle"}, "correct": true}, {"token": {"type": "item", "value": "item.trafik.kosarak_gec"}, "correct": false}, {"token": {"type": "item", "value": "item.trafik.top_pesinden"}, "correct": false}]}, 3, 1],
]

## Faz 3b kareleri (80+; 44–55 Faz 4a, 60–63 Faz 5a, 70–71 Faz 7a): [ad, şablon, params, zorluk, ipucu, sınıf, eylemler ([metot, argümanlar])].
const FAZ3B_SHOTS: Array = [
	["80_balance_compare_words_g1", "balance", {"mode": "scale", "ask": "compare", "left": [6], "right": [4], "item": "item.meyve.elma"}, 1, 0, 1, []],
	["81_balance_compare_pairs_hint1", "balance", {"mode": "scale", "ask": "compare", "left": [6], "right": [4], "item": "item.meyve.elma"}, 1, 1, 1, []],
	["82_count_estimate", "count_choose", {"item": "item.meyve.elma", "count": 12, "estimates": [5, 10, 20]}, 1, 0, 1, []],
	["83_count_estimate_counting", "count_choose", {"item": "item.meyve.elma", "count": 12, "estimates": [5, 10, 20]}, 1, 0, 1,
		[["_debug_estimate", [1]], ["_debug_tap_item", [0]], ["_debug_tap_item", [1]], ["_debug_tap_item", [2]]]],
	["84_count_estimate_judge_hint1", "count_choose", {"item": "item.meyve.elma", "count": 7, "estimates": [3, 6, 12]}, 1, 1, 1,
		[["_debug_estimate", [1]], ["_fast_forward", []]]],
	["85_balance_estimate_weigh", "balance", {"mode": "scale", "ask": "estimate", "item": "item.oyuncak.ayicik", "value": 7, "estimates": [3, 6, 12]}, 1, 0, 1,
		[["_debug_estimate", [1]], ["_debug_add_unit", []], ["_debug_add_unit", []], ["_debug_add_unit", []]]],
	["86_balance_estimate_calc", "balance", {"mode": "scale", "ask": "estimate", "left": [28, 31], "right": [null], "estimates": [40, 60, 80], "choices": [58, 59, 60]}, 1, 0, 2,
		[["_debug_estimate", [1]]]],
	["87_listen_find_digits", "listen_find", {"answer": "digits", "target": {"type": "number", "value": 305, "voice": "vo.sayi.3"}}, 1, 0, 2,
		[["_debug_key", [3]], ["_debug_key", [0]]]],
	["88_clock_read_g1_voice", "clock_money", {"mode": "clock", "ask": "read", "hour": 3, "minute": 30, "choices": [{"hour": 3, "minute": 30}, {"hour": 6, "minute": 0}, {"hour": 9, "minute": 30}]}, 1, 0, 1,
		[["_debug_choose", [1]]]],
]
const FAZ3B_FIXTURES: Array[String] = ["res://tests/fixtures/faz3b/grid.json", "res://tests/fixtures/faz3b/chart_build.json"]

func _faz3b_templates(area: Control, scenes: Dictionary) -> void:
	var shots: Array = FAZ3B_SHOTS.duplicate(true)
	var n: int = 89
	for path: String in FAZ3B_FIXTURES:
		if not FileAccess.file_exists(path):
			continue
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
		for key: String in data:
			var e: Dictionary = data[key]
			shots.append(["%d_%s" % [n, key], e["template"], e["params"], 1, 0, 2, []])
			n += 1
	for shot: Array in shots:
		if not scenes.has(shot[1]):
			continue
		for c: Node in area.get_children():
			c.queue_free()
		await _frames(2)
		var g: Control = (load(scenes[shot[1]]) as PackedScene).instantiate() as Control
		area.add_child(g)
		var ctx: RoundContext = RoundContext.new()
		ctx.rng.seed = 3
		ctx.grade = int(shot[5])
		g.call("setup", shot[2], int(shot[3]), ctx)
		await _frames(20)
		for action: Array in shot[6]:
			g.callv(str(action[0]), action[1])
			await _frames(10)
		if int(shot[4]) > 0:
			g.call("show_hint", int(shot[4]))
			await _frames(60)
		await _shot(str(shot[0]))

func _faz3_templates() -> void:
	var scenes: Dictionary = load("res://scripts/core/template_registry.gd").get("SCENES")
	await _show("lesson", {"node_id": "g1.matematik.u02.n01"})
	await _wait_game()
	var runner: Node = _app.current_scene()
	var area: Control = runner.get_node("Host/GameArea") as Control
	for shot: Array in FAZ3_SHOTS:
		for c: Node in area.get_children():
			c.queue_free()
		await _frames(2)
		var g: Control = (load(scenes[shot[1]]) as PackedScene).instantiate() as Control
		area.add_child(g)
		var ctx: RoundContext = RoundContext.new()
		ctx.rng.seed = 3
		g.call("setup", shot[2], int(shot[3]), ctx)
		await _frames(20)
		if int(shot[4]) > 0:
			g.call("show_hint", int(shot[4]))
			await _frames(60)
		await _shot(str(shot[0]))
		# Pizza seçimi: iki dilim seçilmiş hali.
		if str(shot[0]) == "42_pizza_select":
			g.call("_debug_toggle", 0)
			g.call("_debug_toggle", 1)
			await _frames(10)
			await _shot("43_pizza_select_two")
	await _faz3b_templates(area, scenes)

## Faz 4a şablonları: [ad, örnek params adı (tests/fixtures/faz4a/params.json), zorluk, ipucu,
## ek adım ("": yok, "trace": bir vuruş izle, "choose": doğru karo, "question": soruya geç)].
const FAZ4A_FIXTURE: String = "res://tests/fixtures/faz4a/params.json"
const FAZ4A_SHOTS: Array = [
	["44_trace_lower_e", "trace_lower", 1, 0, ""],
	["45_trace_upper_s_cedilla", "trace_upper", 2, 0, ""],
	["46_trace_digit_5_progress", "trace_digit", 3, 0, "trace"],
	["47_trace_word_ela", "trace_word", 1, 0, ""],
	["48_trace_hint1_demo", "trace_lower", 2, 1, ""],
	["49_syllable_build", "syllable_word", 3, 0, ""],
	["50_syllable_build_half", "syllable_word", 3, 0, "choose"],
	["51_syllable_letters_hint1", "syllable_letters", 2, 1, ""],
	["52_story_page", "story_listen", 1, 0, ""],
	["53_story_question_text", "story_listen", 1, 0, "question"],
	["54_story_silent_question_items", "story_silent", 1, 0, "question"],
	["55_drag_match_silent", "match_silent", 1, 0, ""],
]

func _faz4a_templates() -> void:
	var scenes: Dictionary = load("res://scripts/core/template_registry.gd").get("SCENES")
	var fixtures: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FAZ4A_FIXTURE))
	await _show("lesson", {"node_id": "g1.matematik.u02.n01"})
	await _wait_game()
	var runner: Node = _app.current_scene()
	var area: Control = runner.get_node("Host/GameArea") as Control
	for shot: Array in FAZ4A_SHOTS:
		for c: Node in area.get_children():
			c.queue_free()
		await _frames(2)
		var entry: Dictionary = fixtures[shot[1]]
		var g: Control = (load(scenes[entry["template"]]) as PackedScene).instantiate() as Control
		area.add_child(g)
		var ctx: RoundContext = RoundContext.new()
		ctx.rng.seed = 3
		g.call("setup", entry["params"], int(shot[2]), ctx)
		await _frames(20)
		match str(shot[4]):
			"trace":
				g.call("_debug_trace")
			"choose":
				g.call("_debug_choose", int(g.call("_debug_correct_index")))
			"question":
				while str(g.call("phase")) == "read":
					g.call("_debug_next")
		if str(shot[4]) != "":
			await _frames(40)
		if int(shot[3]) > 0:
			g.call("show_hint", int(shot[3]))
			# İz ipucunda kalem yolun ortasındayken.
			await _frames(12 if entry["template"] == "trace" else 40)
		await _shot(str(shot[0]))

func _runner_game() -> Node:
	var runner: Node = _app.current_scene()
	return runner.call("current_game") if runner != null and runner.has_method("current_game") else null

## Turun oyunu kurulup girdiye açılana kadar bekler.
func _wait_game() -> void:
	for i: int in 600:
		var g: Node = _runner_game()
		if g != null and g.has_method("_can_input") and bool(g.call("_can_input")):
			break
		await process_frame
	await _frames(20)

## Şimdiki oyunda iki kez yanlış cevap verir; her seferinde runner'ın geri bildirimini bekler.
func _wrong_twice() -> void:
	for k: int in 2:
		var g: Node = _runner_game()
		if g == null:
			return
		if g.has_method("_debug_correct_index"):
			var right: int = int(g.call("_debug_correct_index"))
			g.call("_debug_choose", 0 if right != 0 else 1)
		elif g.has_method("_debug_right_slots"):
			var slots: Array = g.call("_debug_right_slots")
			var left: int = (g.get("_matched") as Array).find(false)
			var wrong_slot: int = 0 if int(slots[0]) != left else 1
			g.call("_debug_drop", left, wrong_slot)
		await _frames(5)
		await _wait_game()

func _show(scene: String, args: Dictionary) -> void:
	_app.goto(scene, args)
	await _frames(45)

func _frames(n: int) -> void:
	for i: int in n:
		await process_frame

func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = root.get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path(OUT_DIR + "/" + name + ".png"))
	_shots += 1
