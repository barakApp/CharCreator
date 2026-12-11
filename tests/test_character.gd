extends TestCase
## Skinny Egg base: data emits events, the rig reshapes and recolors from them.

var data: CharacterData
var ch: SkinnyEggCharacter


func before_each() -> void:
	data = CharacterData.new()
	ch = SkinnyEggCharacter.new()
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


func test_model_loaded_with_rig() -> void:
	assert_true(ch.skeleton.get_bone_count() > 30, "skeleton bones")
	assert_true(ch.joint_names().has("L_Forearm"), "joint names for posing")


func test_model_faces_forward() -> void:
	var hand := ch.skeleton.global_transform * ch.skeleton.get_bone_global_pose(ch.bone_index("L_Hand")).origin
	assert_true(hand.x > 0.0, "left hand on +X")
	var head := ch.skeleton.global_transform * ch.skeleton.get_bone_global_pose(ch.bone_index("Head")).origin
	assert_almost(head.z, 0.0, 0.1, "head centered")


func test_longer_thigh_moves_knee_but_not_thickness_of_shin() -> void:
	var knee := _bone_pos("L_Calf")
	var hip := _bone_pos("L_Thigh")
	data.set_param(&"thigh_length", 1.3)
	assert_almost(hip.distance_to(knee) * 1.3, _bone_pos("L_Thigh").distance_to(_bone_pos("L_Calf")), 0.01, "thigh 30% longer")
	assert_eq(ch.bone_size("L_Calf"), Vector3.ONE, "shin unaffected")


func test_feet_stay_on_ground() -> void:
	var before := _bone_pos("L_Foot").y
	data.set_param(&"thigh_length", 1.3)
	data.set_param(&"shin_length", 1.3)
	assert_almost(_bone_pos("L_Foot").y, before, 0.01, "ankle height")


func test_thick_upper_arm_does_not_leak_into_hand() -> void:
	data.set_param(&"upper_arm_thickness", 1.8)
	var i := ch.bone_index("L_Hand")
	var g := ch.skeleton.get_bone_global_pose(i).basis.get_scale()
	var r := ch.skeleton.get_bone_global_rest(i).basis.get_scale()
	assert_true((g - r).length() < 0.15, "hand scale %s vs rest %s" % [g, r])


func test_head_size_scales_head_bone() -> void:
	data.set_param(&"head_size", 1.5)
	assert_almost(ch.bone_size("Head").y, 1.5, 0.001, "head")


func test_color_event_sets_region_color() -> void:
	data.set_color(&"top", Color.RED)
	assert_eq(ch.get_color(&"top"), Color.RED, "top")
	assert_ne(ch.get_color(&"skin"), Color.RED, "skin untouched")


func test_regions_baked_into_vertex_data() -> void:
	var arr := ch.mesh_instance.mesh.surface_get_arrays(0)
	var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	var extra: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM0]
	var seen := []
	seen.resize(8)
	seen.fill(0)
	for v in cols.size():
		var c := cols[v]
		var w := [c.r, c.g, c.b, c.a, extra[v * 4], extra[v * 4 + 1], extra[v * 4 + 2], extra[v * 4 + 3]]
		seen[w.find(w.max())] += 1
	for k in 8:
		assert_true(seen[k] > 30, "region %s has vertices (%s)" % [RiggedCharacter.BODY_REGIONS[k], seen])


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
	assert_almost(ch.bone_size("L_Thigh").y, 1.0, 0.0001, "reset reshapes character")


func _bone_pos(n: String) -> Vector3:
	return ch.skeleton.global_transform * ch.skeleton.get_bone_global_pose(ch.bone_index(n)).origin
