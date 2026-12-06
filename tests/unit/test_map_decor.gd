extends GutTest
## Harita süsü yerleşim kuralı: deterministik, bölgede, kaçınılan alanlarla kesişmez.

const ZONE: Rect2 = Rect2(100, 100, 600, 400)

func test_deterministic() -> void:
	var avoid: Array[Rect2] = [Rect2(300, 200, 200, 120)]
	assert_eq(MapDecor.slots(8, ZONE, avoid), MapDecor.slots(8, ZONE, avoid))

func test_inside_zone_and_size() -> void:
	for r: Rect2 in MapDecor.slots(40, ZONE, [] as Array[Rect2]):
		assert_true(ZONE.encloses(r))
		assert_eq(r.size, Vector2(MapDecor.CELL, MapDecor.CELL))

func test_avoids_rects_and_no_overlap_between_slots() -> void:
	var avoid: Array[Rect2] = [Rect2(300, 200, 200, 120), Rect2(100, 100, 150, 150)]
	var out: Array[Rect2] = MapDecor.slots(40, ZONE, avoid)
	assert_gt(out.size(), 0)
	for i: int in out.size():
		for a: Rect2 in avoid:
			assert_false(a.grow(MapDecor.AVOID_PAD).intersects(out[i]), "düğmeye bitişik değil")
		for j: int in range(i + 1, out.size()):
			assert_false(out[i].intersects(out[j]))

func test_count_limit_and_overflow_dropped() -> void:
	assert_eq(MapDecor.slots(3, ZONE, [] as Array[Rect2]).size(), 3)
	assert_eq(MapDecor.slots(0, ZONE, [] as Array[Rect2]).size(), 0)
	var all: Array[Rect2] = MapDecor.slots(1000, ZONE, [] as Array[Rect2])
	assert_lt(all.size(), 1000)

func test_tiny_zone_gives_nothing() -> void:
	assert_eq(MapDecor.slots(5, Rect2(0, 0, 60, 60), [] as Array[Rect2]).size(), 0)

func test_cells_scale_with_island_with_floor() -> void:
	assert_eq(MapDecor.cell_for(1.0), MapDecor.CELL)
	assert_almost_eq(MapDecor.cell_for(0.9), MapDecor.CELL * 0.9, 0.01)
	assert_eq(MapDecor.cell_for(0.72), MapDecor.MIN_CELL)
	assert_eq(MapDecor.cell_for(0.3), MapDecor.MIN_CELL)
	var small: Array[Rect2] = MapDecor.slots(100, ZONE, [] as Array[Rect2], 0.72)
	assert_gt(small.size(), MapDecor.slots(100, ZONE, [] as Array[Rect2]).size())

func test_surface_ellipse_respected_and_scattered() -> void:
	var surface: Rect2 = Rect2(150, 120, 500, 360)
	var a: Array[Rect2] = MapDecor.slots(10, ZONE, [] as Array[Rect2], 1.0, surface)
	assert_eq(a, MapDecor.slots(10, ZONE, [] as Array[Rect2], 1.0, surface), "deterministik")
	assert_gt(a.size(), 0)
	var xs: Dictionary = {}
	for r: Rect2 in a:
		assert_true(MapDecor.inside_ellipse(r, surface))
		xs[snappedf(r.position.x, 0.01)] = true
	assert_gt(xs.size(), 3, "ızgara hizası yok, dağınık")
