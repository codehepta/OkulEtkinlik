extends GutTest
## Oyuncak bileşeni: adım döngüsü, ışık, meşgul penceresi, ses penceresi, hareket azaltma.

const FakeServices: GDScript = preload("res://tests/helpers/fake_services.gd")
const TOY_SCENE: PackedScene = preload("res://scenes/components/landmark_toy.tscn")

var fake: Node = null

func before_each() -> void:
	fake = FakeServices.new()
	add_child_autofree(fake)

func after_each() -> void:
	SaveService.data["settings"]["reduce_motion"] = false

func _toy(steps: Array, visitors: PackedStringArray = PackedStringArray()) -> Control:
	var t: Control = TOY_SCENE.instantiate() as Control
	t.set("audio", fake)
	t.set("time_scale", 0.05)
	add_child_autofree(t)
	t.call("setup", "landmark.test", steps, "", visitors)
	return t

func test_tap_cycles_steps() -> void:
	var t: Control = _toy(["glow", "dim", "sparkle"])
	for i: int in 4:
		t.call("tap")
		await wait_seconds(0.12)
	assert_eq(t.call("step_index"), 1)

func test_glow_then_dim_toggles_lit() -> void:
	var t: Control = _toy(["glow", "dim"])
	t.call("tap")
	assert_true(t.call("is_lit"))
	await wait_seconds(0.12)
	t.call("tap")
	assert_false(t.call("is_lit"))

func test_tap_while_busy_ignored() -> void:
	var t: Control = _toy(["wobble", "glow"])
	t.call("tap")
	assert_true(t.call("is_busy"))
	t.call("tap")
	assert_eq(t.call("step_index"), 1)
	await wait_seconds(0.12)
	assert_false(t.call("is_busy"))

func test_sound_step_plays_once_per_window() -> void:
	var t: Control = _toy(["sound:sfx.x"])
	t.call("tap")
	await wait_seconds(0.025)
	t.call("tap")
	assert_eq(fake.sfx.size(), 1)
	await wait_seconds(0.12)
	t.call("tap")
	assert_eq(fake.sfx.size(), 2)

func test_respectful_tap_does_nothing() -> void:
	var t: Control = _toy([])
	var seen: Array[int] = [0]
	t.connect("tapped", func() -> void: seen[0] += 1)
	t.call("tap")
	assert_eq(t.call("step_index"), 0)
	assert_false(t.call("is_busy"))
	assert_eq(seen[0], 0)

func test_reduce_motion_no_rotation() -> void:
	SaveService.data["settings"]["reduce_motion"] = true
	var t: Control = _toy(["wobble", "swing", "spin"])
	for i: int in 3:
		t.call("tap")
		await wait_seconds(0.01)
		assert_eq(t.rotation, 0.0)
		for c: Node in t.get_children():
			if c is Control:
				assert_eq((c as Control).rotation, 0.0)
		await wait_seconds(0.1)

func test_motion_on_wobble_rotates_image() -> void:
	var t: Control = _toy(["wobble"])
	t.set("time_scale", 1.0)
	t.call("tap")
	await wait_seconds(0.1)
	var rotated: bool = false
	for c: Node in t.get_children():
		if c is Control and absf((c as Control).rotation) > 0.0001:
			rotated = true
	assert_true(rotated)

func test_sparkle_one_shot_particles_and_none_when_reduced() -> void:
	var t: Control = _toy(["sparkle"])
	t.call("tap")
	var ps: Array = t.get_children().filter(func(n: Node) -> bool: return n is CPUParticles2D)
	assert_eq(ps.size(), 1)
	assert_true((ps[0] as CPUParticles2D).one_shot)
	SaveService.data["settings"]["reduce_motion"] = true
	var t2: Control = _toy(["sparkle"])
	t2.call("tap")
	assert_eq(t2.get_children().filter(func(n: Node) -> bool: return n is CPUParticles2D).size(), 0)

func test_visitor_shows_and_cleans_up() -> void:
	var t: Control = _toy(["visitor"], PackedStringArray(["avatar.a", "avatar.b"]))
	var before: int = t.get_child_count()
	t.call("tap")
	assert_eq(t.get_child_count(), before + 1)
	await wait_seconds(0.2)
	assert_eq(t.get_child_count(), before)

func test_min_target_size() -> void:
	var t: Control = _toy(["glow"])
	assert_true(t.custom_minimum_size.x >= float(MotivationConfig.TOY_MIN_TARGET))
	assert_true(t.custom_minimum_size.y >= float(MotivationConfig.TOY_MIN_TARGET))
