class_name PathLayout
extends RefCounted
## Bölge patikasının yatay yerleşim matematiği (saf mantık). Eşlenmiş ünitelerde her bölümün
## son durağından sonra `LANDMARK_GAP_PX` kadar ek boşluk açılır; boşluksuzken eski formüldür.

const MARGIN: float = 260.0
const SPACING: float = 380.0
## Kıvrımlı patikanın dikey sinüsü: orta çizgi, genlik ve durak başına dalga adımı.
const BASE_Y: float = 520.0
const AMPLITUDE: float = 200.0
const WAVE: float = 1.1

## i. durağın merkez x'i; gap_slots_before = ondan önce biten bölüm sayısı.
static func stop_x(i: int, gap_slots_before: int) -> float:
	return MARGIN + i * SPACING + gap_slots_before * float(MotivationConfig.LANDMARK_GAP_PX)

## Patika eğrisinin y'si; f durak sırasıdır, kesirli olabilir (durak arası, yapı aralığı).
static func path_y(f: float) -> float:
	return BASE_Y + sin(f * WAVE) * AMPLITUDE

## i. durağın merkezi; gaps = gaps_before sonucu.
static func stop_center(i: int, gaps: PackedInt32Array) -> Vector2:
	return Vector2(stop_x(i, gaps[i]), path_y(float(i)))

## Her durak için kendinden ÖNCE biten bölüm sayısı (bir durak kendi bölümünün sonuysa
## boşluk ondan sonraki durağa yansır).
static func gaps_before(ids: PackedStringArray, segment_ends: PackedStringArray) -> PackedInt32Array:
	var res: PackedInt32Array = PackedInt32Array()
	var count: int = 0
	for i: int in ids.size():
		res.append(count)
		if segment_ends.has(ids[i]):
			count += 1
	return res

## Bölümün son durağından (end_index) sonraki aralığın ortasının x'i.
static func landmark_x(end_index: int, gaps_before_end: int) -> float:
	return (stop_x(end_index, gaps_before_end) + stop_x(end_index + 1, gaps_before_end + 1)) / 2.0
