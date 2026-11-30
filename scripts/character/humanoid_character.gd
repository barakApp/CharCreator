class_name HumanoidCharacter
extends CharacterBase
## A generic humanoid. Joint tree (each joint can be rotated for posing in stage 3):
##   pelvis > spine > chest > neck > head
##                     chest > shoulder_l/r > elbow_l/r > wrist_l/r
##   pelvis > hip_l/r > knee_l/r > ankle_l/r
## Faces +Z, feet on y = 0. Measurements are meters at height 1.0.

const SIDES := {&"l": 1.0, &"r": -1.0}
## Arms rest slightly away from the body so they read clearly while editing.
const ARM_REST_DEG := 7.0


func _build() -> void:
	var pelvis := add_joint(&"pelvis", self)
	add_part(BlobPart.new(&"hips", &"bottom"), pelvis)
	var spine := add_joint(&"spine", pelvis)
	add_part(BlobPart.new(&"belly", &"top"), spine)
	var chest := add_joint(&"chest", spine)
	add_part(BlobPart.new(&"chest", &"top"), chest)
	var neck := add_joint(&"neck", chest)
	var neck_part := LimbPart.new(&"neck", &"skin")
	neck_part.upward = true
	add_part(neck_part, neck)
	var head := add_joint(&"head", neck)
	add_part(BlobPart.new(&"head", &"skin"), head)
	add_part(CapPart.new(&"hair", &"hair"), head)
	for s in SIDES:
		add_part(BlobPart.new(StringName("eye_white_" + s), &"", Color(0.96, 0.96, 0.96)), head)
		add_part(BlobPart.new(StringName("iris_" + s), &"eyes"), head)
		add_part(BlobPart.new(StringName("pupil_" + s), &"", Color(0.05, 0.05, 0.05)), head)
		var sh := add_joint(StringName("shoulder_" + s), chest)
		add_part(LimbPart.new(StringName("upper_arm_" + s), &"top"), sh)
		var el := add_joint(StringName("elbow_" + s), sh)
		add_part(LimbPart.new(StringName("forearm_" + s), &"skin"), el)
		var wr := add_joint(StringName("wrist_" + s), el)
		add_part(BlobPart.new(StringName("hand_" + s), &"skin"), wr)
		var hip := add_joint(StringName("hip_" + s), pelvis)
		add_part(LimbPart.new(StringName("thigh_" + s), &"bottom"), hip)
		var kn := add_joint(StringName("knee_" + s), hip)
		add_part(LimbPart.new(StringName("shin_" + s), &"bottom"), kn)
		var an := add_joint(StringName("ankle_" + s), kn)
		add_part(BlobPart.new(StringName("foot_" + s), &"shoes"), an)
		sh.rotation_degrees.z = ARM_REST_DEG * SIDES[s]


func _apply_shape() -> void:
	var p := func(k: StringName) -> float: return data.get_param(k)
	var b: float = p.call(&"build")
	var bs := sqrt(b)
	scale = Vector3.ONE * p.call(&"height")

	# Legs (bottom up).
	var ankle_h := 0.08
	var shin_l: float = 0.42 * p.call(&"shin_length")
	var thigh_l: float = 0.44 * p.call(&"thigh_length")
	var hip_y := ankle_h + shin_l + thigh_l
	var hip_w: float = p.call(&"hip_width")
	var fs: float = p.call(&"foot_size")
	var thigh_r: float = 0.07 * p.call(&"thigh_thickness") * b
	var calf_r: float = 0.052 * p.call(&"calf_thickness") * b
	joints[&"pelvis"].position = Vector3(0, hip_y, 0)
	parts[&"hips"].resize(Vector3(0.34 * hip_w * bs, 0.22, 0.22 * bs), Vector3(0, 0.04, 0))
	for s in SIDES:
		var x: float = SIDES[s]
		joints[StringName("hip_" + s)].position = Vector3(0.09 * hip_w * x, 0, 0)
		parts[StringName("thigh_" + s)].resize(Vector3(thigh_r, thigh_l, 1.0), Vector3.ZERO)
		joints[StringName("knee_" + s)].position = Vector3(0, -thigh_l, 0)
		parts[StringName("shin_" + s)].resize(Vector3(calf_r, shin_l, 1.0), Vector3.ZERO)
		joints[StringName("ankle_" + s)].position = Vector3(0, -shin_l, 0)
		parts[StringName("foot_" + s)].resize(Vector3(0.1 * fs * bs, ankle_h * 1.1, 0.26 * fs), Vector3(0, -ankle_h * 0.5, 0.055 * fs))

	# Torso.
	var t: float = p.call(&"torso_length")
	joints[&"spine"].position = Vector3(0, 0.1, 0)
	parts[&"belly"].resize(Vector3(0.28 * p.call(&"waist_width") * bs, 0.26 * t, 0.19 * p.call(&"belly") * bs),
			Vector3(0, 0.1 * t, 0.012 * (p.call(&"belly") - 1.0)))
	joints[&"chest"].position = Vector3(0, 0.19 * t, 0)
	parts[&"chest"].resize(Vector3(0.36 * p.call(&"chest_width") * bs, 0.33 * t, 0.21 * p.call(&"chest_depth") * bs),
			Vector3(0, 0.11 * t, 0))

	# Arms.
	var sw: float = p.call(&"shoulder_width")
	var ua_l: float = 0.3 * p.call(&"upper_arm_length")
	var fa_l: float = 0.26 * p.call(&"forearm_length")
	var hs: float = p.call(&"hand_size")
	for s in SIDES:
		var x: float = SIDES[s]
		joints[StringName("shoulder_" + s)].position = Vector3(0.19 * sw * x, 0.22 * t, 0)
		parts[StringName("upper_arm_" + s)].resize(Vector3(0.048 * p.call(&"upper_arm_thickness") * b, ua_l, 1.0), Vector3.ZERO)
		joints[StringName("elbow_" + s)].position = Vector3(0, -ua_l, 0)
		parts[StringName("forearm_" + s)].resize(Vector3(0.04 * p.call(&"forearm_thickness") * b, fa_l, 1.0), Vector3.ZERO)
		joints[StringName("wrist_" + s)].position = Vector3(0, -fa_l, 0)
		parts[StringName("hand_" + s)].resize(Vector3(0.045 * hs, 0.17 * hs, 0.085 * hs), Vector3(0, -0.07 * hs, 0))

	# Neck and head.
	var neck_l: float = 0.09 * p.call(&"neck_length")
	joints[&"neck"].position = Vector3(0, 0.25 * t, -0.01)
	parts[&"neck"].resize(Vector3(0.05 * p.call(&"neck_width") * bs, neck_l, 1.0), Vector3.ZERO)
	joints[&"head"].position = Vector3(0, neck_l, 0)
	var hsz: float = p.call(&"head_size")
	var head := Vector3(0.19 * p.call(&"head_width"), 0.25 * p.call(&"head_height"), 0.22) * hsz
	var head_c := Vector3(0, head.y * 0.45, 0.01)
	parts[&"head"].resize(head, head_c)
	var hv: float = p.call(&"hair_volume")
	var hair: BodyPart = parts[&"hair"]
	hair.resize(Vector3(head.x * 1.08, head.y * 0.55 * hv, head.z * 1.1), head_c + Vector3(0, head.y * 0.1, -head.z * 0.03))
	hair.rotation_degrees.x = -12.0

	var es: float = 0.042 * p.call(&"eye_size") * hsz
	var ex: float = head.x * 0.2 * p.call(&"eye_spacing")
	var ey := head_c.y + head.y * 0.06
	for s in SIDES:
		var x: float = SIDES[s] * ex
		# Place the eye on the head's front surface at this x/y (ellipsoid).
		var nx := x / (head.x * 0.5)
		var ny := (ey - head_c.y) / (head.y * 0.5)
		var ez := head_c.z + head.z * 0.5 * sqrt(maxf(0.0, 1.0 - nx * nx - ny * ny)) - es * 0.3
		parts[StringName("eye_white_" + s)].resize(Vector3(es, es, es * 0.6), Vector3(x, ey, ez))
		parts[StringName("iris_" + s)].resize(Vector3(es * 0.6, es * 0.6, es * 0.3), Vector3(x, ey, ez + es * 0.2))
		parts[StringName("pupil_" + s)].resize(Vector3(es * 0.28, es * 0.28, es * 0.16), Vector3(x, ey, ez + es * 0.3))
