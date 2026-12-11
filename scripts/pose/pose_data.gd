class_name PoseData
extends Resource
## The character's pose: one rotation per joint, in easy "user" axes (degrees).
## The pose UI writes here; the character listens and turns its bones. No polling.
##
## Axis meaning depends on the joint kind (see AXES). Left and right use the same numbers
## for mirrored movement, so "Raise 60" lifts either arm.

signal joint_changed(joint: StringName, value: Vector3)
## Emitted after a whole-pose change (preset, reset, load). Listeners re-read every joint.
signal pose_reset

## Joint kind -> labels of its three axes.
const AXES := {
	&"spine": ["Nod", "Turn", "Tilt"],
	&"arm": ["Raise", "Forward", "Twist"],
	&"leg": ["Forward", "Out", "Twist"],
}

## joint -> [label, kind, side (0 center, 1 left, -1 right)]. Order is the picker order.
const JOINTS := {
	&"body": ["Whole body", &"spine", 0],
	&"waist": ["Waist", &"spine", 0],
	&"spine": ["Belly", &"spine", 0],
	&"chest": ["Chest", &"spine", 0],
	&"neck": ["Neck", &"spine", 0],
	&"head": ["Head", &"spine", 0],
	&"shoulder_l": ["Left shoulder", &"arm", 1],
	&"elbow_l": ["Left elbow", &"arm", 1],
	&"wrist_l": ["Left wrist", &"arm", 1],
	&"shoulder_r": ["Right shoulder", &"arm", -1],
	&"elbow_r": ["Right elbow", &"arm", -1],
	&"wrist_r": ["Right wrist", &"arm", -1],
	&"hip_l": ["Left hip", &"leg", 1],
	&"knee_l": ["Left knee", &"leg", 1],
	&"ankle_l": ["Left ankle", &"leg", 1],
	&"hip_r": ["Right hip", &"leg", -1],
	&"knee_r": ["Right knee", &"leg", -1],
	&"ankle_r": ["Right ankle", &"leg", -1],
}

const LIMIT := 180.0

## Preset poses: name -> {joint: Vector3}. Joints left out are 0. "Relaxed" is the default.
const PRESETS := {
	"Relaxed": {&"shoulder_l": Vector3(-72, 0, 0), &"shoulder_r": Vector3(-72, 0, 0)},
	"T-pose": {},
	"Wave": {
		&"shoulder_l": Vector3(-72, 0, 0), &"shoulder_r": Vector3(5, 15, 0),
		&"elbow_r": Vector3(95, 0, 0), &"head": Vector3(0, -10, -8),
	},
	"Cheer": {
		&"shoulder_l": Vector3(60, 10, 0), &"shoulder_r": Vector3(60, 10, 0),
		&"elbow_l": Vector3(20, 0, 0), &"elbow_r": Vector3(20, 0, 0), &"head": Vector3(-15, 0, 0),
	},
	"Hands on hips": {
		&"shoulder_l": Vector3(-45, -15, 0), &"shoulder_r": Vector3(-45, -15, 0),
		&"elbow_l": Vector3(-95, 0, 0), &"elbow_r": Vector3(-95, 0, 0),
		&"hip_l": Vector3(0, 6, 0), &"hip_r": Vector3(0, 6, 0),
	},
	"Thinker": {
		&"shoulder_l": Vector3(-72, 0, 0), &"shoulder_r": Vector3(-60, 40, 0),
		&"elbow_r": Vector3(0, 130, 0), &"head": Vector3(15, 0, -6), &"chest": Vector3(8, 0, 0),
	},
	"Run": {
		&"chest": Vector3(12, 0, 0),
		&"shoulder_l": Vector3(-70, -40, 0), &"elbow_l": Vector3(0, 80, 0),
		&"shoulder_r": Vector3(-70, 40, 0), &"elbow_r": Vector3(0, 80, 0),
		&"hip_l": Vector3(40, 0, 0), &"knee_l": Vector3(-70, 0, 0),
		&"hip_r": Vector3(-25, 0, 0), &"knee_r": Vector3(-35, 0, 0),
	},
	"Bow": {
		&"waist": Vector3(40, 0, 0), &"head": Vector3(10, 0, 0),
		&"shoulder_l": Vector3(-80, 0, 0), &"shoulder_r": Vector3(-80, 0, 0),
	},
	"Kick": {
		&"shoulder_l": Vector3(-30, 20, 0), &"shoulder_r": Vector3(-30, -20, 0),
		&"hip_r": Vector3(80, 0, 0), &"knee_l": Vector3(-10, 0, 0), &"chest": Vector3(-10, 0, 0),
	},
	"Sit": {
		&"shoulder_l": Vector3(-72, 10, 0), &"shoulder_r": Vector3(-72, 10, 0),
		&"elbow_l": Vector3(0, 40, 0), &"elbow_r": Vector3(0, 40, 0),
		&"hip_l": Vector3(90, 4, 0), &"hip_r": Vector3(90, 4, 0),
		&"knee_l": Vector3(-90, 0, 0), &"knee_r": Vector3(-90, 0, 0),
	},
}

var _joints := {}


func _init() -> void:
	_fill("Relaxed")


static func axis_labels(joint: StringName) -> Array:
	return AXES[JOINTS[joint][1]]


static func side(joint: StringName) -> int:
	return JOINTS[joint][2]


## The same joint on the other side, or "" for center joints.
static func mirror_of(joint: StringName) -> StringName:
	var s := String(joint)
	if s.ends_with("_l"):
		return StringName(s.trim_suffix("_l") + "_r")
	if s.ends_with("_r"):
		return StringName(s.trim_suffix("_r") + "_l")
	return &""


func get_joint(joint: StringName) -> Vector3:
	return _joints[joint]


func set_joint(joint: StringName, v: Vector3) -> void:
	assert(JOINTS.has(joint), "unknown joint " + joint)
	v = v.clamp(Vector3.ONE * -LIMIT, Vector3.ONE * LIMIT)
	if _joints[joint].is_equal_approx(v):
		return
	_joints[joint] = v
	joint_changed.emit(joint, v)


func apply_preset(name: String) -> void:
	_fill(name)
	pose_reset.emit()


func reset() -> void:
	apply_preset("Relaxed")


func to_dict() -> Dictionary:
	var out := {}
	for j in _joints:
		if _joints[j] != Vector3.ZERO:
			out[String(j)] = [_joints[j].x, _joints[j].y, _joints[j].z]
	return out


func from_dict(d: Dictionary) -> void:
	_fill("T-pose")
	for j in d:
		if JOINTS.has(StringName(j)) and d[j] is Array and d[j].size() == 3:
			_joints[StringName(j)] = Vector3(d[j][0], d[j][1], d[j][2]).clamp(Vector3.ONE * -LIMIT, Vector3.ONE * LIMIT)
	pose_reset.emit()


func _fill(preset: String) -> void:
	var p: Dictionary = PRESETS.get(preset, {})
	for j in JOINTS:
		_joints[j] = p.get(j, Vector3.ZERO)


## User-axis degrees -> rotation in the character's facing frame (x right, y up, z forward),
## measured from the T-pose, as Euler degrees.
static func to_facing(joint: StringName, v: Vector3) -> Vector3:
	var s := side(joint)
	match JOINTS[joint][1]:
		&"arm":
			# T-pose arm points sideways: raise = roll about z, forward = swing about y, twist = about x.
			var left := Vector3(v.z, -v.y, v.x)
			return left if s >= 0 else Vector3(left.x, -left.y, -left.z)
		&"leg":
			var left := Vector3(-v.x, v.z, v.y)
			return left if s >= 0 else Vector3(left.x, -left.y, -left.z)
		_:
			return Vector3(v.x, v.y, -v.z)
