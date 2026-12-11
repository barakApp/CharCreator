extends TestCase
## Stage 3: posing through PoseData events.

var data: CharacterData
var ch: SkinnyEggCharacter


func before_each() -> void:
	data = CharacterData.new()
	ch = SkinnyEggCharacter.new()
	add_child(ch)
	ch.bind(data)


func test_set_joint_emits_once_and_clamps() -> void:
	var got := []
	ch.pose.joint_changed.connect(func(j, v): got.append(v))
	ch.pose.set_joint(&"head", Vector3(500, 0, 0))
	ch.pose.set_joint(&"head", Vector3(500, 0, 0))
	assert_eq(got.size(), 1, "one event")
	assert_almost(ch.pose.get_joint(&"head").x, PoseData.LIMIT, 0.001, "clamped")


func test_every_joint_maps_to_a_bone() -> void:
	for j in PoseData.JOINTS:
		assert_not_null(ch.joint_position(j), "bone for " + j)


func test_default_relaxed_arms_hang_down() -> void:
	var sh: Vector3 = ch.joint_position(&"shoulder_l")
	var wr: Vector3 = ch.joint_position(&"wrist_l")
	assert_true(sh.y - wr.y > 0.3, "left wrist below shoulder")
	ch.pose.apply_preset("T-pose")
	wr = ch.joint_position(&"wrist_l")
	assert_almost(wr.y, sh.y, 0.08, "T-pose wrist at shoulder height")


func test_raise_lifts_either_arm() -> void:
	for side in ["l", "r"]:
		ch.pose.reset()
		var before: Vector3 = ch.joint_position(StringName("wrist_" + side))
		ch.pose.set_joint(StringName("shoulder_" + side), Vector3(60, 0, 0))
		var after: Vector3 = ch.joint_position(StringName("wrist_" + side))
		assert_true(after.y > before.y + 0.5, side + " wrist goes up")


func test_forward_moves_arm_forward_on_both_sides() -> void:
	for side in ["l", "r"]:
		ch.pose.reset()
		ch.pose.set_joint(StringName("shoulder_" + side), Vector3(0, 80, 0))
		var wr: Vector3 = ch.joint_position(StringName("wrist_" + side))
		assert_true(wr.z > 0.3, side + " wrist in front (z %f)" % wr.z)


func test_hip_forward_kicks_leg_forward_and_feet_stay_grounded() -> void:
	ch.pose.set_joint(&"hip_r", Vector3(80, 0, 0))
	var ankle: Vector3 = ch.joint_position(&"ankle_r")
	assert_true(ankle.z > 0.4, "right foot forward")
	var standing: Vector3 = ch.joint_position(&"ankle_l")
	var rest := SkinnyEggCharacter.new()
	add_child(rest)
	rest.bind(CharacterData.new())
	assert_almost(standing.y, (rest.joint_position(&"ankle_l") as Vector3).y, 0.01, "standing foot on ground")
	rest.queue_free()


func test_head_nod_tips_face_down() -> void:
	var nose_before := _head_forward()
	ch.pose.set_joint(&"head", Vector3(40, 0, 0))
	assert_true(_head_forward().y < nose_before.y - 0.3, "face points down")


func test_presets_apply_and_reset() -> void:
	var resets := [0]
	ch.pose.pose_reset.connect(func(): resets[0] += 1)
	for name in PoseData.PRESETS:
		ch.pose.apply_preset(name)
	assert_eq(resets[0], PoseData.PRESETS.size(), "event per preset")
	ch.pose.apply_preset("Sit")
	assert_eq(ch.pose.get_joint(&"knee_l"), Vector3(-90, 0, 0), "sit knees")
	ch.pose.reset()
	assert_eq(ch.pose.get_joint(&"knee_l"), Vector3.ZERO, "relaxed knees")


func test_pose_round_trip() -> void:
	ch.pose.apply_preset("Run")
	var copy := PoseData.new()
	copy.from_dict(JSON.parse_string(JSON.stringify(ch.pose.to_dict())))
	for j in PoseData.JOINTS:
		assert_true(copy.get_joint(j).is_equal_approx(ch.pose.get_joint(j)), String(j))


func test_pose_survives_shape_change() -> void:
	ch.pose.apply_preset("Cheer")
	var before: Vector3 = ch.joint_position(&"wrist_l")
	data.set_param(&"upper_arm_length", 1.3)
	assert_true((ch.joint_position(&"wrist_l") as Vector3).y > before.y, "longer raised arm reaches higher")


func test_mirror_names() -> void:
	assert_eq(PoseData.mirror_of(&"knee_l"), &"knee_r", "l->r")
	assert_eq(PoseData.mirror_of(&"head"), &"", "center")


func _head_forward() -> Vector3:
	var i := ch.bone_index("Head")
	var b := (ch.skeleton.global_transform * ch.skeleton.get_bone_global_pose(i)).basis
	var rest := (ch.skeleton.global_transform * ch.skeleton.get_bone_global_rest(i)).basis
	# The direction that was "forward" for the head at rest, as it is now.
	return (b * (rest.inverse() * Vector3.BACK)).normalized()


func test_panel_mirror_writes_both_sides() -> void:
	var panel := PosePanel.new()
	add_child(panel)
	panel.setup(ch.pose)
	panel.select(&"elbow_l")
	panel._sliders[1].value = 50
	assert_eq(ch.pose.get_joint(&"elbow_r").y, 50.0, "mirrored")
	panel.mirror.button_pressed = false
	panel._sliders[1].value = 20
	assert_eq(ch.pose.get_joint(&"elbow_r").y, 50.0, "not mirrored")
	panel.queue_free()
