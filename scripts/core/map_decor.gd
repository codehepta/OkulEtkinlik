class_name MapDecor
extends RefCounted
## Haritadaki yapı süslerinin yerleşim kuralı (saf, sahnesiz): bölge alanında deterministik
## ızgara. `avoid` alanlarıyla kesişen hücreler atlanır; sığmayan süs gösterilmez (sayaç ya da
## "+N" yok).

const CELL: float = 72.0
const GAP: float = 14.0
const MARGIN: float = 12.0
const MIN_CELL: float = 48.0
const MIN_GAP: float = 8.0
## Kaçınılan alanların çevresinde bırakılan pay: hücre düğmeye bitişik durmaz.
const AVOID_PAD: float = 6.0

## Ada ölçeğine göre hücre boyu (en az MIN_CELL).
static func cell_for(scale: float) -> float:
	return maxf(MIN_CELL, CELL * minf(scale, 1.0))

static func gap_for(scale: float) -> float:
	return maxf(MIN_GAP, GAP * minf(scale, 1.0))

## En çok `count` hücre; satır satır (yukarıdan aşağı, soldan sağa) taranır.
static func slots(count: int, zone: Rect2, avoid: Array[Rect2], scale: float = 1.0) -> Array[Rect2]:
	var res: Array[Rect2] = []
	if count <= 0:
		return res
	var cell_size: float = cell_for(scale)
	var gap: float = gap_for(scale)
	var inner: Rect2 = zone.grow(-MARGIN)
	if inner.size.x < cell_size or inner.size.y < cell_size:
		return res
	var step: float = cell_size + gap
	var cols: int = int(floorf((inner.size.x + gap) / step))
	var rows: int = int(floorf((inner.size.y + gap) / step))
	# Izgara yatayda ortalanır, dikeyde üste yaslanır (rozet bandının üstündeki satırlar boşa gitmesin).
	var used_w: float = cols * step - gap
	var x0: float = inner.position.x + (inner.size.x - used_w) / 2.0
	# İki geçiş: önce üste yaslı ızgara, sığmayanlar için alta yaslı ızgara (rozet bandının altı).
	var y_starts: Array[float] = [inner.position.y, inner.end.y - (rows * step - gap)]
	for y0: float in y_starts:
		for row: int in rows:
			for col: int in cols:
				if res.size() >= count:
					return res
				var cell: Rect2 = Rect2(Vector2(x0 + col * step, y0 + row * step), Vector2(cell_size, cell_size))
				var blocked: bool = false
				for a: Rect2 in avoid:
					if a.grow(AVOID_PAD).intersects(cell):
						blocked = true
						break
				if not blocked:
					for r: Rect2 in res:
						if r.intersects(cell):
							blocked = true
							break
				if not blocked:
					res.append(cell)
	return res
