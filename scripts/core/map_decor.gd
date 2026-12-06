class_name MapDecor
extends RefCounted
## Haritadaki yapı süslerinin yerleşim kuralı (saf, sahnesiz): bölge alanında deterministik
## ızgara. `avoid` alanlarıyla kesişen hücreler atlanır; sığmayan süs gösterilmez (sayaç ya da
## "+N" yok).

const CELL: float = 72.0
const GAP: float = 14.0
const MARGIN: float = 12.0

## En çok `count` hücre; satır satır (yukarıdan aşağı, soldan sağa) taranır.
static func slots(count: int, zone: Rect2, avoid: Array[Rect2]) -> Array[Rect2]:
	var res: Array[Rect2] = []
	if count <= 0:
		return res
	var inner: Rect2 = zone.grow(-MARGIN)
	if inner.size.x < CELL or inner.size.y < CELL:
		return res
	var step: float = CELL + GAP
	var cols: int = int(floorf((inner.size.x + GAP) / step))
	var rows: int = int(floorf((inner.size.y + GAP) / step))
	# Izgara bölgede ortalanır.
	var used: Vector2 = Vector2(cols * step - GAP, rows * step - GAP)
	var origin: Vector2 = inner.position + (inner.size - used) / 2.0
	for row: int in rows:
		for col: int in cols:
			if res.size() >= count:
				return res
			var cell: Rect2 = Rect2(origin + Vector2(col, row) * step, Vector2(CELL, CELL))
			var blocked: bool = false
			for a: Rect2 in avoid:
				if a.intersects(cell):
					blocked = true
					break
			if not blocked:
				res.append(cell)
	return res
