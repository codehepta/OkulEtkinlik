class_name TreeHouseRules
## Bilge'nin Ağaç Evi kuralları (spec §3.5): toplam yıldız eşiklerinde süs eşyası açılır.
## Eşikler 5, 15, 30, sonra 20'şer artar. Saf mantık, sahnesiz.

const FIRST_THRESHOLDS: Array[int] = [5, 15, 30]
const STEP_AFTER: int = 20
## Eski kayıtların süs sayısını yıldızdan hesaplarken kullanılan katalog boyu (eski eşik kuralı).
const LEGACY_CATALOG: int = 12
const DEFAULT_PATH: String = "res://content/tree_house.json"
## Süslerin yerleştirildiği oda ekranın en üstünden başlar: arka plandaki üst raflar
## telefonda ekranın üst çeyreğinde, 200 px'lik süs ancak böyle üst rafa oturur.
const ROOM_TOP: float = 0.0
## v2 kayıtlarında oda 176 px aşağıdan başlıyordu (üst raflara süs konamıyordu).
const LEGACY_ROOM_TOP: float = 176.0
## Göçte kullanılan başvuru ekranı yüksekliği (yatay telefonlarda görünüm hep 1080).
const REF_VIEW_HEIGHT: float = 1080.0
const SHELF_HEIGHT: float = 272.0
const ITEM_SIZE: float = 200.0

## i. (0'dan) süs eşyasının açıldığı toplam yıldız.
static func threshold(i: int) -> int:
	if i < FIRST_THRESHOLDS.size():
		return FIRST_THRESHOLDS[maxi(i, 0)]
	return FIRST_THRESHOLDS[-1] + (i - FIRST_THRESHOLDS.size() + 1) * STEP_AFTER

## Bu kadar yıldızla açılmış süs sayısı (katalog boyutuyla sınırlı).
static func unlocked_count(stars: int, item_count: int) -> int:
	var n: int = 0
	while n < item_count and stars >= threshold(n):
		n += 1
	return n

## content/tree_house.json içindeki süs anahtarları, açılma sırasıyla.
static func load_items(path: String = DEFAULT_PATH) -> PackedStringArray:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary and (parsed as Dictionary).get("items") is Array:
		return PackedStringArray((parsed as Dictionary)["items"])
	push_error("Ağaç evi kataloğu okunamadı: " + path)
	return PackedStringArray()

## v2 -> v3: eski odadaki dikey oran, süs başvuru ekranında aynı yerde kalacak biçimde
## yeni odaya çevrilir.
static func migrate_legacy_y(y: float) -> float:
	var old_span: float = REF_VIEW_HEIGHT - SHELF_HEIGHT - LEGACY_ROOM_TOP - ITEM_SIZE
	var new_span: float = REF_VIEW_HEIGHT - SHELF_HEIGHT - ROOM_TOP - ITEM_SIZE
	return clampf((LEGACY_ROOM_TOP + y * old_span - ROOM_TOP) / new_span, 0.0, 1.0)

## Oda içindeki konumu 0–1 aralığına sıkıştırır.
static func clamp_pos(pos: Vector2) -> Vector2:
	return Vector2(clampf(pos.x, 0.0, 1.0), clampf(pos.y, 0.0, 1.0))
