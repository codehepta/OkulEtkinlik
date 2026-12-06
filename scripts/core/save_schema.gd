class_name SaveSchema
## Kayıt dosyası şeması, varsayılanlar ve sürüm göçü. Saf mantık, sahnesiz.
## v2: günlük süre kullanımı profilden cihaza (kök "usage") taşındı; profile "decor" eklendi.
## v3: Ağaç Evi odası ekranın en üstünden başlıyor; süslerin dikey oranı yeni odaya çevrildi.
## v3'e profile "heard" (genel satır dinleme sayacı) ve "sticker_days" (çıkartma -> kazanılan gün)
## eklendi; eksik alanlar new_profile varsayılanlarıyla dolar, mevcut veriye dokunulmaz.
## v3'e profile "decor_count" (ünite bitince açılan süs sayısı), "decor_seen" (Ağaç Evi'nde
## görülmüş süs sayısı) ve "landmarks_shown" (inşası gösterilmiş bölümler) eklendi; eski kayıtta
## decor_count toplam yıldızdan hesaplanır, önceden açılmış süsler kilitlenmez.

const VERSION: int = 3

## Üst düzey tamsayı alanlar.
const _ROOT_INTS: Array[String] = ["schema_version", "last_day_seen"]
## Ayarlardaki tamsayı alanlar.
const _SETTINGS_INTS: Array[String] = ["daily_limit_min"]
## Profildeki tamsayı alanlar.
const _PROFILE_INTS: Array[String] = ["grade", "created_day", "decor_count", "decor_seen"]
const _NODE_INTS: Array[String] = ["best_stars", "plays"]
const _OUTCOME_INTS: Array[String] = ["box", "due", "last_day", "n", "adj"]
const _BILGE_INTS: Array[String] = ["day", "count"]
const _HEARD_INTS: Array[String] = ["n", "day"]
const _USAGE_INTS: Array[String] = ["day", "seconds", "unlocked_day"]

static func default_settings() -> Dictionary:
	return {
		"daily_limit_min": 0,
		"vol_voice": 1.0,
		"vol_music": 0.6,
		"vol_sfx": 0.8,
		"show_text_g1": false,
		"reduce_motion": false,
		## Veli ilk kurulumda günlük süreyi seçti mi (profil oluşturunca bir kez sorulur).
		"limit_chosen": false,
		## Bilge'nin deneme turu açık mı (veli kapatabilir).
		"bilge_turns_enabled": true,
	}

static func new_save() -> Dictionary:
	return {
		"schema_version": VERSION,
		"last_day_seen": 0,
		"settings": default_settings(),
		"usage": new_usage(),
		"profiles": [],
	}

## Cihaz başına günlük kullanım (bütün profillerin toplamı). "profiles": profil kimliği ->
## o gün oynanan saniye (int); sınır yine cihaz toplamına uygulanır.
static func new_usage() -> Dictionary:
	return {"day": 0, "seconds": 0, "unlocked_day": -1, "profiles": {}}

static func new_profile(id: String, avatar: String, nickname: String, grade: int) -> Dictionary:
	return {
		"id": id,
		"avatar": avatar,
		"nickname": nickname,
		"grade": grade,
		"created_day": 0,
		"nodes": {},
		"outcomes": {},
		"stickers": [],
		## Ağaç Evi: yerleştirilen süs anahtarı -> [x, y] (oda içinde 0–1 oranı).
		"decor": {},
		## Genel satır kimliği -> {"n": dinleme sayısı, "day": son gün} (NarrationPolicy).
		"heard": {},
		## Çıkartma anahtarı -> kazanıldığı gün.
		"sticker_days": {},
		## Ünite bitince açılan süs sayısı (katalogun ilk n öğesi).
		"decor_count": 0,
		## Ağaç Evi'nde görülmüş süs sayısı; fazlası "yeni" parıltısı alır.
		"decor_seen": 0,
		## İnşası gösterilmiş bölüm kimlikleri; null = henüz tohumlanmadı.
		"landmarks_shown": null,
		## Bilge'nin deneme turu günlük sayacı (BilgeTurn).
		"bilge_turns": {"day": -1, "count": 0},
	}

## Veriyi güncel sürüme taşır. Gelecek sürüm (> VERSION) olduğu gibi döner.
static func migrate(data: Dictionary) -> Dictionary:
	var out: Dictionary = data.duplicate(true)
	_to_int(out, _ROOT_INTS)
	var version: int = int(out.get("schema_version", 0))
	if version > VERSION:
		return out
	# Sürüm adımları: 0 -> 1 yalnızca eksik alanları doldurur; 1 -> 2 kullanımı cihaza taşır;
	# 2 -> 3 Ağaç Evi süslerinin dikey oranını yeni odaya çevirir.
	while version < VERSION:
		version += 1
		if version == 2:
			_usage_to_device(out)
		elif version == 3:
			_decor_to_full_room(out)
	out["schema_version"] = VERSION
	_fill_defaults(out)
	_normalize(out)
	return out

## v2 -> v3: yerleştirilmiş süsler ekranda aynı yerde kalacak biçimde yeni odaya taşınır.
static func _decor_to_full_room(d: Dictionary) -> void:
	var profiles: Variant = d.get("profiles")
	if not (profiles is Array):
		return
	for p: Variant in profiles:
		if not (p is Dictionary) or not ((p as Dictionary).get("decor") is Dictionary):
			continue
		var decor: Dictionary = (p as Dictionary)["decor"]
		for key: Variant in decor.keys():
			var pos: Variant = decor[key]
			if pos is Array and (pos as Array).size() == 2:
				decor[key] = [float(pos[0]), TreeHouseRules.migrate_legacy_y(float(pos[1]))]

## v1 -> v2: profillerin kullanım kayıtları tek cihaz kaydında birleşir. En son günün
## saniyeleri toplanır; o gün açılmış bir profil varsa cihaz da o gün açık sayılır.
static func _usage_to_device(d: Dictionary) -> void:
	var usage: Dictionary = new_usage()
	var profiles: Variant = d.get("profiles")
	if profiles is Array:
		for p: Variant in profiles:
			if not (p is Dictionary):
				continue
			var u: Variant = (p as Dictionary).get("usage")
			(p as Dictionary).erase("usage")
			if not (u is Dictionary):
				continue
			var day: int = int((u as Dictionary).get("day", 0))
			var secs: int = int((u as Dictionary).get("seconds", 0))
			if day > int(usage["day"]):
				usage["day"] = day
				usage["seconds"] = secs
			elif day == int(usage["day"]):
				usage["seconds"] = int(usage["seconds"]) + secs
			usage["unlocked_day"] = maxi(int(usage["unlocked_day"]), int((u as Dictionary).get("unlocked_day", -1)))
	if not (d.get("usage") is Dictionary):
		d["usage"] = usage

static func _fill_defaults(d: Dictionary) -> void:
	if not d.has("last_day_seen"):
		d["last_day_seen"] = 0
	var usage: Dictionary = new_usage()
	if d.get("usage") is Dictionary:
		usage.merge(d["usage"], true)
	d["usage"] = usage
	var settings: Dictionary = default_settings()
	var existing: Variant = d.get("settings")
	if existing is Dictionary:
		settings.merge(existing, true)
		# Eski kayıt: sıfırdan büyük süre ancak velinin seçimi olabilir; ilk kurulum sorulmaz.
		if not (existing as Dictionary).has("limit_chosen") and int(settings.get("daily_limit_min", 0)) > 0:
			settings["limit_chosen"] = true
	d["settings"] = settings
	if not (d.get("profiles") is Array):
		d["profiles"] = []
	var fixed: Array = []
	for p: Variant in d["profiles"]:
		if p is Dictionary:
			var base: Dictionary = new_profile(str(p.get("id", "")), "", "", 1)
			var had_count: bool = (p as Dictionary).has("decor_count")
			var had_seen: bool = (p as Dictionary).has("decor_seen")
			base.merge(p, true)
			if not (base["bilge_turns"] is Dictionary):
				base["bilge_turns"] = {"day": -1, "count": 0}
			# Yalnızca anahtar yoksa hesaplanır; kayıtlı 0 olduğu gibi kalır.
			if not had_count:
				base["decor_count"] = TreeHouseRules.unlocked_count(_total_stars(base), TreeHouseRules.LEGACY_CATALOG)
			if not had_seen:
				base["decor_seen"] = base["decor_count"]
			fixed.append(base)
	d["profiles"] = fixed

static func _total_stars(profile: Dictionary) -> int:
	var total: int = 0
	var nodes: Variant = profile.get("nodes")
	if nodes is Dictionary:
		for e: Variant in (nodes as Dictionary).values():
			if e is Dictionary:
				total += int((e as Dictionary).get("best_stars", 0))
	return total

## JSON'dan float gelen bilinen tamsayı alanlarını int yapar.
static func _normalize(d: Dictionary) -> void:
	_to_int(d, _ROOT_INTS)
	_to_int(d["settings"], _SETTINGS_INTS)
	_to_int(d["usage"], _USAGE_INTS)
	if d["usage"].get("profiles") is Dictionary:
		var per: Dictionary = d["usage"]["profiles"]
		for k: Variant in per.keys():
			if per[k] is float:
				per[k] = int(per[k])
	for p: Dictionary in d["profiles"]:
		_to_int(p, _PROFILE_INTS)
		_to_int(p["bilge_turns"], _BILGE_INTS)
		if p["nodes"] is Dictionary:
			for n: Variant in p["nodes"].values():
				if n is Dictionary:
					_to_int(n, _NODE_INTS)
		if p["heard"] is Dictionary:
			for h: Variant in p["heard"].values():
				if h is Dictionary:
					_to_int(h, _HEARD_INTS)
		if p["sticker_days"] is Dictionary:
			var days: Dictionary = p["sticker_days"]
			for k: Variant in days.keys():
				if days[k] is float:
					days[k] = int(days[k])
		if p["outcomes"] is Dictionary:
			for o: Variant in p["outcomes"].values():
				if o is Dictionary:
					_to_int(o, _OUTCOME_INTS)

static func _to_int(d: Dictionary, keys: Array[String]) -> void:
	for k: String in keys:
		if d.has(k) and d[k] is float:
			d[k] = int(d[k])
