extends TestCase
## Stage 1: data emits events, the humanoid reshapes and recolors from them.

var data: CharacterData
var ch: HumanoidCharacter


func before_each() -> void:
	data = CharacterData.new()
	ch = HumanoidCharacter.new()
	add_child(ch)
	ch.bind(data)


func test_every_param_has_valid_range() -> void:
	for k in CharacterData.PARAMS:
		var s: Array = CharacterData.PARAMS[k]
		assert_true(s[2] < s[3] and s[4] >= s[2] and s[4] <= s[3], "bad range for " + k)


func test_set_param_emits_once_and_clamps() -> void:
	var got := []
	data.param_changed.connect(func(k, v): got.append([k, v]))
	data.set_param(&"height", 5.0)
	data.set_param(&"height", 5.0)
	assert_eq(got.size(), 1, "emits once for same value")
	assert_almost(data.get_param(&"height"), 1.2, 0.0001, "clamped")


func test_feet_on_ground_at_default() -> void:
	var aabb := _world_aabb(ch.get_part(&"foot_l"))
	assert_almost(aabb.position.y, 0.0, 0.01, "foot bottom")


func test_longer_legs_raise_pelvis() -> void:
	var before := ch.get_joint(&"pelvis").position.y
	data.set_param(&"thigh_length", 1.3)
	assert_true(ch.get_joint(&"pelvis").position.y > before, "pelvis goes up")
	assert_almost(_world_aabb(ch.get_part(&"foot_l")).position.y, 0.0, 0.01, "feet still on ground")


func test_head_size_scales_head_part() -> void:
	var before := ch.get_part(&"head").scale
	data.set_param(&"head_size", 1.5)
	assert_almost(ch.get_part(&"head").scale.y, before.y * 1.5, 0.001, "head height")


func test_color_event_paints_only_its_slot() -> void:
	data.set_color(&"top", Color.RED)
	assert_eq(ch.get_part(&"chest").get_color(), Color.RED, "chest is top")
	assert_eq(ch.get_part(&"upper_arm_l").get_color(), Color.RED, "sleeve is top")
	assert_ne(ch.get_part(&"head").get_color(), Color.RED, "head is skin")


func test_hair_volume_zero_hides_hair() -> void:
	data.set_param(&"hair_volume", 0.0)
	assert_false(ch.get_part(&"hair").visible, "hair hidden")
	data.set_param(&"hair_volume", 1.0)
	assert_true(ch.get_part(&"hair").visible, "hair back")


func test_reset_and_dict_round_trip() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	data.randomize_all(rng)
	var d := data.to_dict()
	var copy := CharacterData.new()
	copy.from_dict(JSON.parse_string(JSON.stringify(d)))
	for k in CharacterData.PARAMS:
		assert_almost(copy.get_param(k), data.get_param(k), 0.0001, String(k))
	assert_eq(copy.get_color(&"skin").to_html(), data.get_color(&"skin").to_html(), "skin color")
	data.reset()
	assert_almost(ch.get_joint(&"pelvis").position.y, 0.94, 0.001, "reset reshapes character")


func test_joints_exist_for_posing() -> void:
	for j in [&"pelvis", &"spine", &"chest", &"neck", &"head", &"shoulder_l", &"elbow_r", &"wrist_l", &"hip_r", &"knee_l", &"ankle_r"]:
		assert_not_null(ch.get_joint(j), "missing joint " + j)


func _world_aabb(mi: MeshInstance3D) -> AABB:
	return mi.global_transform * mi.mesh.get_aabb()
