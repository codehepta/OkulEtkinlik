extends Node
## Profil ilerlemesi: profiller, durak kilitleri, yıldız, ustalık, Leitner, çıkartma.
## Saf hesaplar Mastery/Leitner/Stars sınıflarındadır; burası kayıt verisini günceller.

const MAX_PROFILES: int = 4
const ReviewPicker: GDScript = preload("res://scripts/core/review_picker.gd")
## Tekrar Bulutu'nun giriş satırı.
const REVIEW_INTRO_VOICE: String = "vo.genel.tekrar_giris"

var clock: DayClock = DayClock.new()
## Testlerde değiştirilebilir; boşsa _ready'de autoload'lar bağlanır.
var save: Node = null
var content: Node = null
## Ağaç evi kataloğu; testlerde değiştirilebilir.
var decor_path: String = TreeHouseRules.DEFAULT_PATH

var _decor_items: PackedStringArray = PackedStringArray()
var _decor_loaded: bool = false

func _ready() -> void:
	if save == null:
		save = get_node("/root/SaveService")
	if content == null:
		content = get_node("/root/ContentDB")

func create_profile(avatar: String, nickname: String, grade: int) -> String:
	var list: Array = _profiles()
	if list.size() >= MAX_PROFILES:
		return ""
	var n: int = 1
	while _find("p%d" % n) >= 0:
		n += 1
	var id: String = "p%d" % n
	var p: Dictionary = SaveSchema.new_profile(id, avatar, nickname, grade)
	p["created_day"] = clock.today()
	list.append(p)
	save.save()
	return id

func delete_profile(id: String) -> void:
	var i: int = _find(id)
	if i >= 0:
		_profiles().remove_at(i)
		# Aynı kimlik yeniden kullanılırsa silinen çocuğun dakikaları devralınmasın. Cihaz
		# toplamına (usage.seconds) dokunulmaz: silmek sınırı aşmanın yolu olmamalı.
		var usage: Variant = save.data.get("usage")
		if usage is Dictionary and (usage as Dictionary).get("profiles") is Dictionary:
			((usage as Dictionary)["profiles"] as Dictionary).erase(id)
		save.save()

func profiles() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for p: Variant in _profiles():
		out.append(p)
	return out

func set_grade(id: String, grade: int) -> void:
	var p: Dictionary = _profile(id)
	if p.is_empty():
		return
	p["grade"] = grade
	save.save()

## "locked" | "open" | "done". Bir dersin ilk durağı açıktır.
func node_state(profile_id: String, node_id: String) -> String:
	var p: Dictionary = _profile(profile_id)
	var parts: PackedStringArray = node_id.split(".")
	if p.is_empty() or parts.size() < 4 or content.node(node_id).is_empty():
		return "locked"
	if node_done(profile_id, node_id):
		return "done"
	var seq: Array[String] = _sequence(parts[0], parts[1])
	var i: int = seq.find(node_id)
	if i < 0:
		return "locked"
	if i == 0 or node_done(profile_id, seq[i - 1]):
		return "open"
	return "locked"

## Düğüm tamamlandı mı (en az bir yıldız).
func node_done(profile_id: String, node_id: String) -> bool:
	return best_stars(profile_id, node_id) > 0

func best_stars(profile_id: String, node_id: String) -> int:
	var nodes: Dictionary = _profile(profile_id).get("nodes", {})
	var e: Variant = nodes.get(node_id)
	return int((e as Dictionary).get("best_stars", 0)) if e is Dictionary else 0

## Profilin kazandığı çıkartma anahtarları (kazanma sırasıyla).
func stickers(profile_id: String) -> PackedStringArray:
	return PackedStringArray(_profile(profile_id).get("stickers", []))

## O gün kazanılan çıkartmalar (kazanma sırasıyla).
func stickers_on_day(profile_id: String, day: int) -> PackedStringArray:
	var res: PackedStringArray = PackedStringArray()
	var p: Dictionary = _profile(profile_id)
	var days: Variant = p.get("sticker_days")
	if p.is_empty() or not (days is Dictionary):
		return res
	for s: Variant in p.get("stickers", []):
		if int((days as Dictionary).get(s, -1)) == day:
			res.append(str(s))
	return res

## Bugün (last_day == day) oynanan dersler, kod önekinden: MAT. matematik, T. turkce,
## HB. hayat_bilgisi, FB. fen. Gün içi sıra kayıtlı olmadığından sabit sıra: matematik, turkce,
## hayat_bilgisi, fen.
func subjects_on_day(profile_id: String, day: int) -> PackedStringArray:
	var found: Dictionary = {}
	var outs: Variant = _profile(profile_id).get("outcomes")
	if outs is Dictionary:
		for code: Variant in (outs as Dictionary):
			var e: Variant = (outs as Dictionary)[code]
			if not (e is Dictionary) or int((e as Dictionary).get("last_day", 0)) != day:
				continue
			var prefix: String = str(code).get_slice(".", 0)
			match prefix:
				"MAT": found["matematik"] = true
				"T": found["turkce"] = true
				"HB": found["hayat_bilgisi"] = true
				"FB": found["fen"] = true
	var res: PackedStringArray = PackedStringArray()
	for subject: String in ["matematik", "turkce", "hayat_bilgisi", "fen"]:
		if found.has(subject):
			res.append(subject)
	return res

## Genel satırın dinlendiğini kaydeder ve söylenecek kimliği döner (tekrarlarda "<id>.kisa").
## Profil yoksa ya da satır kısaltılabilir değilse kimlik olduğu gibi döner, kayıt yapılmaz.
func general_line(profile_id: String, id: String) -> String:
	var p: Dictionary = _profile(profile_id)
	if p.is_empty() or not MotivationConfig.SHORTENABLE.has(id):
		return id
	if not (p.get("heard") is Dictionary):
		p["heard"] = {}
	var heard: Dictionary = p["heard"]
	var entry: Dictionary = heard.get(id, {}) if heard.get(id) is Dictionary else {}
	var today: int = clock.today()
	var chosen: String = NarrationPolicy.choose(id, entry, today)
	heard[id] = NarrationPolicy.record(entry, today)
	save.save()
	return chosen

func outcome_mastery(profile_id: String, code: String) -> float:
	var outs: Dictionary = _profile(profile_id).get("outcomes", {})
	var e: Variant = outs.get(code)
	return float((e as Dictionary).get("mastery", 0.0)) if e is Dictionary else 0.0

## Çıktının ustalık kaydının kopyası ({"mastery", "n", "adj", ...}); hiç oynanmadıysa {}.
## LessonRunner durak içinde zorluğu bu kopya üzerinde canlı günceller.
func outcome_record(profile_id: String, code: String) -> Dictionary:
	var outs: Dictionary = _profile(profile_id).get("outcomes", {})
	var e: Variant = outs.get(code)
	return (e as Dictionary).duplicate() if e is Dictionary else {}

func record_node(profile_id: String, node_id: String, results: Array[RoundResult]) -> Dictionary:
	var out: Dictionary = {"stars": 0, "new_sticker": "", "unlocked": "", "new_decor": "", "unit_done": false}
	var p: Dictionary = _profile(profile_id)
	if p.is_empty():
		return out
	var stars: int = _stars_of(results)
	out["stars"] = stars
	var unlocked_before: int = decor_unlocked(profile_id).size()
	var unit: Dictionary = _unit_of(node_id)
	var was_done: bool = unit.is_empty() or UnitRules.unit_done(unit, done_checker(profile_id))
	var nodes: Dictionary = p["nodes"]
	var entry: Dictionary = nodes.get(node_id, {"best_stars": 0, "plays": 0})
	var first_time: bool = int(entry.get("plays", 0)) == 0
	entry["best_stars"] = maxi(int(entry.get("best_stars", 0)), stars)
	entry["plays"] = int(entry.get("plays", 0)) + 1
	nodes[node_id] = entry
	_apply_outcomes(p, results, stars, true)

	if first_time:
		var sticker: String = str(content.node(node_id).get("sticker", ""))
		var owned: Array = p["stickers"]
		if not sticker.is_empty() and not owned.has(sticker):
			owned.append(sticker)
			out["new_sticker"] = sticker
			if not (p.get("sticker_days") is Dictionary):
				p["sticker_days"] = {}
			(p["sticker_days"] as Dictionary)[sticker] = clock.today()
	# Ünitenin son düğümü ilk kez bitince bir süs açılır (yıldız eşiği yok).
	var unit_done: bool = not was_done and UnitRules.unit_done(unit, done_checker(profile_id))
	out["unit_done"] = unit_done
	if unit_done:
		# Katalog okunamadıysa (boş) üst sınır uygulanmaz; yoksa açılmış süsler silinirdi.
		var count: int = int(p.get("decor_count", 0)) + 1
		var catalog: int = decor_items().size()
		p["decor_count"] = mini(count, catalog) if catalog > 0 else count
	var unlocked_now: PackedStringArray = decor_unlocked(profile_id)
	if unlocked_now.size() > unlocked_before:
		out["new_decor"] = unlocked_now[unlocked_now.size() - 1]
	out["unlocked"] = content.next_node_id(node_id)
	save.save()
	return out

## Süre dolduğunda yarım kalan ders: yalnızca oynanan turların ustalığı işlenir.
## Yıldız, oynama sayısı, çıkartma, kilit ve Leitner'e dokunulmaz.
func record_partial(profile_id: String, node_id: String, results: Array[RoundResult]) -> void:
	var p: Dictionary = _profile(profile_id)
	if p.is_empty() or content.node(node_id).is_empty():
		return
	_apply_outcomes(p, results, 0, false)
	save.save()

## Tekrar Bulutu sonucu: ustalık ve Leitner duraktaki kuralla işlenir (≥2 yıldız bir kutu
## ilerletir, yardımlı tur 1. kutuya döndürür, aksi halde vade korunur). Düğüm yıldızı,
## çıkartma ve kilit yoktur; yıldız yalnızca sonuç ekranı içindir. partial: süre doldu,
## yalnızca ustalık işlenir.
func record_review(profile_id: String, results: Array[RoundResult], partial: bool = false) -> Dictionary:
	var out: Dictionary = {"stars": 0, "new_sticker": "", "unlocked": "", "new_decor": ""}
	var p: Dictionary = _profile(profile_id)
	if p.is_empty() or results.is_empty():
		return out
	var stars: int = 0 if partial else _stars_of(results)
	out["stars"] = stars
	_apply_outcomes(p, results, stars, not partial)
	save.save()
	return out

func due_outcomes(profile_id: String) -> PackedStringArray:
	var res: PackedStringArray = PackedStringArray()
	var outs: Dictionary = _profile(profile_id).get("outcomes", {})
	var today: int = clock.today()
	for code: String in outs:
		if Leitner.is_due(int((outs[code] as Dictionary).get("due", 0)), today):
			res.append(code)
	return res

## Dersin (profilin sınıfında) tamamlanmış duraklarında geçen, vadesi gelmiş çıktılar;
## vadesi en eski önce. Boşsa patikada Tekrar Bulutu görünmez.
func review_codes(profile_id: String, subject: String) -> PackedStringArray:
	var p: Dictionary = _profile(profile_id)
	var res: PackedStringArray = PackedStringArray()
	if p.is_empty():
		return res
	var in_subject: Dictionary = {}
	for n: Dictionary in _review_nodes(profile_id, subject):
		for code: Variant in n.get("outcomes", []):
			in_subject[str(code)] = true
	var outs: Dictionary = p["outcomes"]
	var due: Array[String] = []
	for code: String in due_outcomes(profile_id):
		if in_subject.has(code):
			due.append(code)
	due.sort_custom(func(a: String, b: String) -> bool:
		var da: int = int((outs[a] as Dictionary).get("due", 0))
		var db: int = int((outs[b] as Dictionary).get("due", 0))
		return da < db if da != db else a < b)
	res.append_array(due)
	return res

## Tekrar Bulutu için LessonRunner'ın oynatacağı sanal düğüm; tur yoksa {}.
func review_node(profile_id: String, subject: String, rng: RandomNumberGenerator) -> Dictionary:
	var rounds: Array[Dictionary] = ReviewPicker.pick(review_codes(profile_id, subject), _review_nodes(profile_id, subject), rng)
	if rounds.is_empty():
		return {}
	return {"id": "", "intro_voice": REVIEW_INTRO_VOICE, "outcomes": [], "rounds": rounds}

# --- Bilge'nin Ağaç Evi ---

## Profilin bütün duraklarındaki en yüksek yıldızların toplamı (bütün sınıf ve dersler).
func total_stars(profile_id: String) -> int:
	var total: int = 0
	var nodes: Dictionary = _profile(profile_id).get("nodes", {})
	for e: Variant in nodes.values():
		if e is Dictionary:
			total += int((e as Dictionary).get("best_stars", 0))
	return total

## Ağaç evi kataloğu (açılma sırasıyla).
func decor_items() -> PackedStringArray:
	if not _decor_loaded:
		_decor_loaded = true
		_decor_items = TreeHouseRules.load_items(decor_path)
	return _decor_items

## Profilin açtığı süs eşyaları (açılma sırasıyla): katalogun ilk decor_count öğesi.
func decor_unlocked(profile_id: String) -> PackedStringArray:
	var items: PackedStringArray = decor_items()
	var n: int = clampi(int(_profile(profile_id).get("decor_count", 0)), 0, items.size())
	return items.slice(0, n)

## Açık olup Ağaç Evi'nde henüz görülmemiş süsler ("yeni" parıltısı için).
func decor_new_keys(profile_id: String) -> PackedStringArray:
	var seen: int = maxi(int(_profile(profile_id).get("decor_seen", 0)), 0)
	var items: PackedStringArray = decor_unlocked(profile_id)
	return items.slice(mini(seen, items.size()))

## Açık bütün süsleri görülmüş sayar.
func mark_decor_seen(profile_id: String) -> void:
	var p: Dictionary = _profile(profile_id)
	if p.is_empty():
		return
	p["decor_seen"] = decor_unlocked(profile_id).size()
	save.save()

# --- Bilge'nin deneme turu ---

## Ayar açık ve günlük sınırın altında mı? Gün çağırandan gelir (SessionTimer.effective_day).
func bilge_turn_allowed(profile_id: String, day: int) -> bool:
	var p: Dictionary = _profile(profile_id)
	if p.is_empty():
		return false
	var settings: Variant = save.data.get("settings")
	if settings is Dictionary and not bool((settings as Dictionary).get("bilge_turns_enabled", true)):
		return false
	var rec: Variant = p.get("bilge_turns")
	return BilgeTurn.under_daily_cap(rec if rec is Dictionary else {}, day)

## Bir deneme turu yapıldığını kaydeder; o günkü yeni tur sayısını döner (bilinmeyen profil: 0).
func note_bilge_turn(profile_id: String, day: int) -> int:
	var p: Dictionary = _profile(profile_id)
	if p.is_empty():
		return 0
	var rec: Variant = p.get("bilge_turns")
	var noted: Dictionary = BilgeTurn.noted(rec if rec is Dictionary else {}, day)
	p["bilge_turns"] = noted
	save.save()
	return int(noted.get("count", 0))

# --- Ada yapıları ---

## Dersin (sınıf, ders) bölümleri.
func landmark_segments(grade: int, subject: String) -> Array[Dictionary]:
	return UnitRules.segments_for(content.units(grade, subject), content.landmarks())

## İnşası henüz gösterilmemiş, bitmiş bölüm kimlikleri. Önce katalog büyümesi sessizce tohumlanır:
## `landmarks_known`da olmayan (yeni) bölümlerden o anda bitmiş olanlar gösterilmiş sayılır; böylece
## eski kayıtta ve içerik güncellemesinde inşa seli olmaz. `landmarks_shown` null ise hiçbir bölüm
## bilinmiyor sayılır (M2a tohumlaması aynı sonucu verir).
func pending_builds(profile_id: String, grade: int, subject: String) -> PackedStringArray:
	var p: Dictionary = _profile(profile_id)
	if p.is_empty():
		return PackedStringArray()
	var done: Callable = done_checker(profile_id)
	var all_ids: PackedStringArray = PackedStringArray()
	var finished: Dictionary = {}
	for g: int in [1, 2, 3]:
		for subj: String in content.subjects_for_grade(g):
			for s: Dictionary in landmark_segments(g, subj):
				all_ids.append(str(s["id"]))
				finished[str(s["id"])] = UnitRules.is_done(s, done)
	var seg_done: Callable = func(seg_id: String) -> bool: return bool(finished.get(seg_id, false))
	var shown_v: Variant = p.get("landmarks_shown")
	var known_v: Variant = p.get("landmarks_known")
	var seeded: Dictionary = UnitRules.silent_seed(all_ids, known_v if shown_v is Array else null, shown_v if shown_v is Array else [], seg_done)
	if not (shown_v is Array) or not (known_v is Array) or seeded["shown"] != shown_v or seeded["known"] != known_v:
		p["landmarks_shown"] = seeded["shown"]
		p["landmarks_known"] = seeded["known"]
		save.save()
	return UnitRules.pending_builds(landmark_segments(grade, subject), done, p["landmarks_shown"])

## İnşası gösterilmiş bölüm kimlikleri (henüz tohumlanmadıysa boş).
func landmarks_shown(profile_id: String) -> PackedStringArray:
	var res: PackedStringArray = PackedStringArray()
	var shown: Variant = _profile(profile_id).get("landmarks_shown")
	if shown is Array:
		for id: Variant in shown:
			res.append(str(id))
	return res

## Bölümün inşası gösterildi olarak kaydedilir.
func mark_build_shown(profile_id: String, segment_id: String) -> void:
	var p: Dictionary = _profile(profile_id)
	if p.is_empty():
		return
	if not (p.get("landmarks_shown") is Array):
		p["landmarks_shown"] = []
	var shown: Array = p["landmarks_shown"]
	if not shown.has(segment_id):
		shown.append(segment_id)
		save.save()

## Satırı bu profile ilk kez söylüyorsa true döner ve "heard"e kaydeder; daha önce söylendiyse false.
## general_line'ın kısaltma sayacından bağımsızdır (yalnızca kendi kimliğine dokunur).
func say_once(profile_id: String, line_id: String) -> bool:
	var p: Dictionary = _profile(profile_id)
	if p.is_empty():
		return false
	if MotivationConfig.SHORTENABLE.has(line_id):
		push_warning("say_once: %s general_line sayacına aittir" % line_id)
		return false
	if not (p.get("heard") is Dictionary):
		p["heard"] = {}
	var heard: Dictionary = p["heard"]
	if heard.has(line_id):
		return false
	heard[line_id] = {"n": 1, "day": clock.today()}
	save.save()
	return true

## Odaya yerleştirilmiş süsler: anahtar -> Vector2 (0–1 oranı).
func decor_layout(profile_id: String) -> Dictionary:
	var res: Dictionary = {}
	var placed: Variant = _profile(profile_id).get("decor", {})
	if not (placed is Dictionary):
		return res
	for key: String in placed:
		var v: Variant = placed[key]
		if v is Array and (v as Array).size() == 2:
			res[key] = Vector2(float(v[0]), float(v[1]))
	return res

## Açılmış bir süsü odada pos (0–1 oranı) konumuna koyar.
func place_decor(profile_id: String, key: String, pos: Vector2) -> void:
	var p: Dictionary = _profile(profile_id)
	if p.is_empty() or not decor_unlocked(profile_id).has(key):
		return
	if not (p.get("decor") is Dictionary):
		p["decor"] = {}
	var c: Vector2 = TreeHouseRules.clamp_pos(pos)
	(p["decor"] as Dictionary)[key] = [c.x, c.y]
	save.save()

## Süsü odadan kaldırıp rafa geri koyar.
func store_decor(profile_id: String, key: String) -> void:
	var p: Dictionary = _profile(profile_id)
	if p.get("decor") is Dictionary and (p["decor"] as Dictionary).has(key):
		(p["decor"] as Dictionary).erase(key)
		save.save()

func _stars_of(results: Array[RoundResult]) -> int:
	var total_wrong: int = 0
	for r: RoundResult in results:
		if r.bilge:
			continue
		total_wrong += Stars.round_wrong(r.wrong, r.multi_step)
	return Stars.compute(total_wrong)

## Turların ustalığını işler. leitner: kutu ve vade de güncellenir. Kutu değişmiyorsa
## (yardımsız ve 2 yıldızın altında) mevcut vade korunur, tekrar tarihi ileri itilmez.
func _apply_outcomes(p: Dictionary, results: Array[RoundResult], stars: int, leitner: bool) -> void:
	var outs: Dictionary = p["outcomes"]
	var helped_codes: Dictionary = {}
	var touched: Array[String] = []
	var known: Dictionary = {}
	for r: RoundResult in results:
		for code: String in r.outcomes:
			if not touched.has(code):
				touched.append(code)
				known[code] = outs.has(code)
			var o: Dictionary = outs.get(code, {"mastery": 0.0, "box": 1, "due": 0})
			Mastery.apply_result(o, Mastery.result_value(r.wrong + 1, r.helped))
			outs[code] = o
			if r.helped:
				helped_codes[code] = true
	var today: int = clock.today()
	for code: String in touched:
		var o: Dictionary = outs[code]
		o["last_day"] = today
		if not leitner:
			continue
		var box: int = clampi(int(o.get("box", 1)), 1, 5)
		if helped_codes.has(code):
			box = Leitner.reset()
		elif stars >= 2:
			box = Leitner.promote(box)
		elif bool(known[code]):
			o["box"] = box
			continue
		o["box"] = box
		o["due"] = Leitner.due_day(box, today)

## Tekrar turlarının alınabileceği düğümler: profilin sınıfında, dersin tamamlanmış durakları.
func _review_nodes(profile_id: String, subject: String) -> Array[Dictionary]:
	var res: Array[Dictionary] = []
	var p: Dictionary = _profile(profile_id)
	if p.is_empty():
		return res
	for u: Dictionary in content.units(int(p.get("grade", 1)), subject):
		for n: Dictionary in u["nodes"]:
			if n.has("id") and node_done(profile_id, str(n["id"])):
				res.append(n)
	return res

## Düğümün ait olduğu ünite ("g1.matematik.u01.n02" -> g1.matematik.u01); bulunamazsa {}.
func _unit_of(node_id: String) -> Dictionary:
	var parts: PackedStringArray = node_id.split(".")
	if parts.size() < 4 or content.node(node_id).is_empty():
		return {}
	var unit_id: String = ".".join(parts.slice(0, 3))
	for u: Dictionary in content.units(int(parts[0].trim_prefix("g")), parts[1]):
		if str(u.get("id", "")) == unit_id:
			return u
	return {}

## node_id -> bool: düğüm tamamlandı mı (UnitRules için; patika da kullanır).
func done_checker(profile_id: String) -> Callable:
	return func(node_id: String) -> bool: return node_done(profile_id, node_id)

func _profiles() -> Array:
	return save.data["profiles"]

func _find(id: String) -> int:
	var list: Array = _profiles()
	for i: int in list.size():
		if str((list[i] as Dictionary).get("id", "")) == id:
			return i
	return -1

func _profile(id: String) -> Dictionary:
	var i: int = _find(id)
	return _profiles()[i] if i >= 0 else {}

## "g1","matematik" için düğüm kimlikleri, içerik sırasıyla.
func _sequence(grade_key: String, subject: String) -> Array[String]:
	var seq: Array[String] = []
	var grade: int = int(grade_key.trim_prefix("g"))
	for u: Dictionary in content.units(grade, subject):
		for n: Dictionary in u["nodes"]:
			if n.has("id"):
				seq.append(str(n["id"]))
	return seq
