class_name MapDecor
extends RefCounted
## Haritadaki yapı süslerinin yerleşim kuralı (saf, sahnesiz): bölge alanında deterministik
## ızgara. `avoid` alanlarıyla kesişen hücreler atlanır; sığmayan süs gösterilmez (sayaç ya da
## "+N" yok).

const CELL: float = 56.0
const GAP: float = 10.0
const MARGIN: float = 4.0
const MIN_CELL: float = 44.0
const MIN_GAP: float = 6.0
## Kaçınılan alanların çevresinde bırakılan pay: hücre düğmeye bitişik durmaz.
const AVOID_PAD: float = 6.0

## Ada ölçeğine göre hücre boyu (en az MIN_CELL).
static func cell_for(scale: float) -> float:
	return maxf(MIN_CELL, CELL * minf(scale, 1.0))

static func gap_for(scale: float) -> float:
	return maxf(MIN_GAP, GAP * minf(scale, 1.0))

## `rect` dört köşesiyle `surface` dikdörtgenine çizili elipsin içinde mi (elips dışbükey: köşeler yeter).
## `surface` boşsa (size 0) kısıt yoktur.
static func inside_ellipse(rect: Rect2, surface: Rect2) -> bool:
	if surface.size.x <= 0.0 or surface.size.y <= 0.0:
		return true
	var c: Vector2 = surface.get_center()
	var r: Vector2 = surface.size / 2.0
	for p: Vector2 in [rect.position, Vector2(rect.end.x, rect.position.y), Vector2(rect.position.x, rect.end.y), rect.end]:
		var d: Vector2 = (p - c) / r
		if d.x * d.x + d.y * d.y > 1.0:
			return false
	return true

## Belirli (rastgelesiz) küçük sapma: -1..1, indeksten ve tuzdan türer.
static func _jitter(row: int, col: int, salt: int) -> float:
	var h: int = (row * 73856093) ^ (col * 19349663) ^ (salt * 83492791)
	h = (h ^ (h >> 13)) & 0x7fffffff
	h = (h * 1274126177) & 0x7fffffff
	return float(h % 2001) / 1000.0 - 1.0

## En çok `count` süs: altıgen (satırları kaydırılmış) ızgara + indekse bağlı küçük sapma; yalnız
## `surface` elipsinin içinde ve `avoid` alanlarının dışında kalan adaylar arasından eşit aralıkla
## seçilir (üst üste yığılmaz). Sığmayan gösterilmez (sayaç ya da "+N" yok).
static func slots(count: int, zone: Rect2, avoid: Array[Rect2], scale: float = 1.0, surface: Rect2 = Rect2()) -> Array[Rect2]:
	var res: Array[Rect2] = []
	if count <= 0:
		return res
	var cell_size: float = cell_for(scale)
	var gap: float = gap_for(scale)
	var inner: Rect2 = zone.grow(-MARGIN)
	if inner.size.x < cell_size or inner.size.y < cell_size:
		return res
	var step_x: float = cell_size + gap
	var step_y: float = step_x * 0.87
	var jit: float = gap * 0.3
	# Izgaranın dört kayma evresinden en çok aday vereni seçilir (rozet ve ağaç evi boşlukları
	# ızgarayla çakışınca kapasite düşmesin); eşitlikte ilk evre kalır, rastgelelik yok.
	var cands: Array[Rect2] = []
	for phase: Vector2 in [Vector2(0, 0), Vector2(0.5, 0), Vector2(0, 0.5), Vector2(0.5, 0.5), Vector2(0.25, 0.25), Vector2(0.75, 0.75)]:
		var found: Array[Rect2] = _candidates(inner, cell_size, step_x, step_y, jit, phase, avoid, surface)
		if found.size() > cands.size():
			cands = found
	if cands.size() <= count:
		return _non_overlapping(cands, count, res)
	# Eşit aralıklı seçim; çakışanlar atlanır, eksik kalırsa kalan adaylardan tamamlanır.
	var picked: Array[Rect2] = []
	for i: int in count:
		picked.append(cands[int(float(i) * float(cands.size()) / float(count))])
	res = _non_overlapping(picked, count, res)
	if res.size() < count:
		res = _non_overlapping(cands, count, res)
	return res

static func _non_overlapping(cands: Array[Rect2], count: int, into: Array[Rect2]) -> Array[Rect2]:
	var res: Array[Rect2] = into
	for c: Rect2 in cands:
		if res.size() >= count:
			break
		var ok: bool = true
		for r: Rect2 in res:
			if r.intersects(c):
				ok = false
				break
		if ok:
			res.append(c)
	return res

static func _candidates(inner: Rect2, cell_size: float, step_x: float, step_y: float, jit: float, phase: Vector2, avoid: Array[Rect2], surface: Rect2) -> Array[Rect2]:
	var cands: Array[Rect2] = []
	var rows: int = int(floorf((inner.size.y - cell_size) / step_y)) + 1
	var cols: int = int(floorf((inner.size.x - cell_size) / step_x)) + 1
	var origin: Vector2 = inner.position + Vector2(phase.x * step_x, phase.y * step_y)
	for row: int in rows + 1:
		var shift: float = step_x / 2.0 if row % 2 == 1 else 0.0
		for col: int in cols + 1:
			var pos: Vector2 = origin + Vector2(col * step_x + shift, row * step_y)
			pos += Vector2(_jitter(row, col, 1), _jitter(row, col, 2)) * jit
			var cell: Rect2 = Rect2(pos, Vector2(cell_size, cell_size))
			if not inner.encloses(cell) or not inside_ellipse(cell, surface):
				continue
			var blocked: bool = false
			for a: Rect2 in avoid:
				if a.grow(AVOID_PAD).intersects(cell):
					blocked = true
					break
			if not blocked:
				cands.append(cell)
	return cands
