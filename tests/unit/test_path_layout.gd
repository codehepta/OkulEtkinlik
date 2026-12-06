extends GutTest
## Patika yerleşim matematiği: bölüm aralıkları.

const IDS: PackedStringArray = ["a", "b", "c", "d", "e"]

func test_stop_x_without_gaps_is_old_formula() -> void:
	for i: int in 6:
		assert_eq(PathLayout.stop_x(i, 0), 260.0 + i * 380.0)

func test_stop_x_shifts_by_gap_per_segment() -> void:
	var gap: float = float(MotivationConfig.LANDMARK_GAP_PX)
	assert_eq(PathLayout.stop_x(3, 2), 260.0 + 3 * 380.0 + 2.0 * gap)

func test_gaps_before_counts_ends_before_stop() -> void:
	var g: PackedInt32Array = PathLayout.gaps_before(IDS, PackedStringArray(["b", "d"]))
	assert_eq(Array(g), [0, 0, 1, 1, 2])

func test_gaps_before_without_ends_is_zero() -> void:
	var g: PackedInt32Array = PathLayout.gaps_before(IDS, PackedStringArray())
	assert_eq(Array(g), [0, 0, 0, 0, 0])

func test_gap_after_segment_end_is_exactly_gap_px() -> void:
	var g: PackedInt32Array = PathLayout.gaps_before(IDS, PackedStringArray(["b"]))
	var step_plain: float = PathLayout.stop_x(2, g[2]) - PathLayout.stop_x(1, g[1])
	assert_eq(step_plain, 380.0 + float(MotivationConfig.LANDMARK_GAP_PX))

func test_landmark_x_is_middle_of_gap() -> void:
	var g: PackedInt32Array = PathLayout.gaps_before(IDS, PackedStringArray(["b"]))
	var x: float = PathLayout.landmark_x(1, g[1])
	var mid: float = (PathLayout.stop_x(1, g[1]) + PathLayout.stop_x(2, g[2])) / 2.0
	assert_eq(x, mid)

func test_path_y_is_sine_wave_around_base() -> void:
	assert_eq(PathLayout.path_y(0.0), PathLayout.BASE_Y)
	for f: float in [0.5, 1.0, 2.25, 7.0]:
		assert_almost_eq(PathLayout.path_y(f), PathLayout.BASE_Y + sin(f * PathLayout.WAVE) * PathLayout.AMPLITUDE, 0.0001)
		assert_between(PathLayout.path_y(f), PathLayout.BASE_Y - PathLayout.AMPLITUDE, PathLayout.BASE_Y + PathLayout.AMPLITUDE)

func test_stop_center_uses_gaps_and_wave() -> void:
	var g: PackedInt32Array = PathLayout.gaps_before(IDS, PackedStringArray(["b"]))
	for i: int in IDS.size():
		var c: Vector2 = PathLayout.stop_center(i, g)
		assert_eq(c, Vector2(PathLayout.stop_x(i, g[i]), PathLayout.path_y(float(i))))
	assert_eq(PathLayout.stop_center(2, g).x, 260.0 + 2 * 380.0 + float(MotivationConfig.LANDMARK_GAP_PX))
