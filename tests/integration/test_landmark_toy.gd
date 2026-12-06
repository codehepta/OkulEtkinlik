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
	t.set("time_scale", 0.2)
	t.call("tap")
	await wait_seconds(0.06)
	assert_false(t.call("is_busy"))
	t.call("tap")
	assert_eq(fake.sfx.size(), 1)
	await wait_seconds(0.25)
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
	assert_eq(t.mouse_filter, Control.MOUSE_FILTER_IGNORE)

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
	await wait_seconds(0.7)
	assert_false(is_instance_valid(ps[0]))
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
	await wait_process_frames(2)
	assert_true(t.size.x >= 128.0 and t.size.y >= 128.0)

func test_spin_image_pivot_follows_size() -> void:
	var t: Control = TOY_SCENE.instantiate() as Control
	t.set("audio", fake)
	add_child_autofree(t)
	# Dönen katman yalnızca görseli varken kurulur; burada var olan bir görsel kullanılır.
	t.call("setup", "landmark.test", ["spin"], "ui.home")
	await wait_process_frames(3)
	var sp: Control = null
	for c: Node in t.get_children():
		if c is Control and c.name != "Image":
			sp = c as Control
	assert_not_null(sp)
	assert_eq(sp.pivot_offset, sp.size / 2.0)

func test_flash_rate_at_most_three_per_second() -> void:
	var t: Control = TOY_SCENE.instantiate() as Control
	t.set("audio", fake)
	add_child_autofree(t)
	t.call("setup", "landmark.test", ["glow", "dim", "sparkle"])
	var count: Array[int] = [0]
	t.connect("tapped", func() -> void: count[0] += 1)
	var start: int = Time.get_ticks_msec()
	var taps: int = 0
	while true:
		t.call("tap")
		taps += 1
		await wait_process_frames(1)
		if Time.get_ticks_msec() - start >= 1000:
			break
	assert_true(count[0] <= 3, "adım sayısı: %d" % count[0])

func test_free_mid_step_no_orphans() -> void:
	var t: Control = TOY_SCENE.instantiate() as Control
	t.set("audio", fake)
	add_child(t)
	t.call("setup", "landmark.test", ["visitor", "sparkle"], "", PackedStringArray(["avatar.a"]))
	t.call("tap")
	t.free()
	await wait_process_frames(2)
	assert_no_new_orphans()

func test_setup_rerun_kills_old_tween() -> void:
	var t: Control = _toy(["wobble"])
	t.set("time_scale", 1.0)
	t.call("tap")
	t.call("setup", "landmark.test", ["glow"])
	await wait_seconds(0.2)
	assert_eq((t.get_node("Image") as Control).rotation, 0.0)
	assert_false(t.call("is_busy"))

func test_setup_mid_visitor_removes_visitor() -> void:
	var t: Control = _toy(["visitor"], PackedStringArray(["avatar.a"]))
	t.set("time_scale", 1.0)
	var before: int = t.get_child_count()
	t.call("tap")
	assert_eq(t.get_child_count(), before + 1)
	t.call("setup", "landmark.test", ["glow"])
	await wait_process_frames(2)
	assert_eq(t.get_child_count(), before)

func _extra_layers(t: Control) -> int:
	var n: int = 0
	for c: Node in t.get_children():
		if c is Control and c.name != "Image":
			n += 1
	return n

## Kanat görseli yokken dönen katman kurulmaz: yer tutucu, yapının yer tutucusunu örtmez
## ve onun üstünde dönmez.
func test_spin_layer_only_when_texture_exists() -> void:
	var t: Control = TOY_SCENE.instantiate() as Control
	t.set("audio", fake)
	add_child_autofree(t)
	t.call("setup", "landmark.test", ["spin"], "landmark.test.yok_parca")
	assert_eq(_extra_layers(t), 0, "görsel yok: katman yok")
	t.call("setup", "landmark.test", ["spin"], "ui.home")
	assert_eq(_extra_layers(t), 1, "görsel var: katman var")
