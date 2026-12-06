extends GutTest
## Bilge köşesi: poz değişimi (hareket azaltılmışken de), süre sonunda varsayılana dönüş.

const CORNER: GDScript = preload("res://scenes/components/bilge_corner.gd")

var _saved_reduce: Variant = false

func before_each() -> void:
	var s: Variant = SaveService.data.get("settings", {})
	_saved_reduce = (s as Dictionary).get("reduce_motion", false) if s is Dictionary else false

func after_each() -> void:
	_set_reduce(bool(_saved_reduce))

func _set_reduce(on: bool) -> void:
	if not SaveService.data.has("settings") or not (SaveService.data["settings"] is Dictionary):
		SaveService.data["settings"] = {}
	(SaveService.data["settings"] as Dictionary)["reduce_motion"] = on

func _corner() -> Control:
	var c: Control = CORNER.new() as Control
	c.custom_minimum_size = Vector2(200, 300)
	add_child_autofree(c)
	return c

func _tex(c: Control) -> Texture2D:
	return (c.get_child(1) as TextureRect).texture

func test_set_pose_changes_texture_even_reduce_motion() -> void:
	_set_reduce(true)
	var c: Control = _corner()
	var before: Texture2D = _tex(c)
	c.call("set_pose", "thinking", 5.0)
	assert_eq(c.call("current_pose"), "thinking")
	assert_ne(_tex(c), before, "doku değişmeli")
	assert_eq(_tex(c), AssetRegistry.texture("char.bilge.thinking"))

func test_pose_returns_to_default() -> void:
	var c: Control = _corner()
	var before: Texture2D = _tex(c)
	c.call("set_pose", "wave", 0.1)
	assert_eq(c.call("current_pose"), "wave")
	await wait_seconds(0.3)
	assert_eq(c.call("current_pose"), "")
	assert_eq(_tex(c), before)

func test_overlapping_poses_do_not_revert_early() -> void:
	var c: Control = _corner()
	c.call("set_pose", "wave", 0.2)
	await wait_seconds(0.1)
	c.call("set_pose", "happy", 0.5)
	await wait_seconds(0.25)
	assert_eq(c.call("current_pose"), "happy", "ilk çağrının süresi ikinciyi bozmamalı")
	await wait_seconds(0.4)
	assert_eq(c.call("current_pose"), "")

func test_missing_pose_keeps_texture() -> void:
	var c: Control = _corner()
	var before: Texture2D = _tex(c)
	c.call("set_pose", "yok_boyle_poz", 1.0)
	assert_eq(_tex(c), before)
	assert_eq(c.call("current_pose"), "")
