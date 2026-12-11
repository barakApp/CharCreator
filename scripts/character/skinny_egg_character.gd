class_name SkinnyEggCharacter
extends RiggedCharacter
## Skinny Egg from Egg Head (art/models/skinny_egg.glb, T-pose rig) as the creator's base model.

const SIDES := ["L_", "R_"]


func _model_path() -> String:
	return "res://art/models/skinny_egg.glb"


func _bone_regions() -> Dictionary:
	var r := {
		"Root": &"hips", "Hip": &"hips", "Pelvis": &"hips",
		# The model has no pelvis-weighted vertices: the waist and upper thighs make the hips.
		"Waist": &"hips", "Spine01": &"torso", "NeckTwist01": &"bare",
	}
	for s in SIDES:
		r[s + "Clavicle"] = &"torso"
		r[s + "Upperarm"] = &"upper_arm"
		r[s + "Forearm"] = &"forearm"
		r[s + "Hand"] = &"bare"
		r[s + "Thigh"] = &"thigh"
		r[s + "ThighTwist01"] = &"hips"
		r[s + "ThighTwist02"] = &"thigh"
		r[s + "Calf"] = &"calf"
		r[s + "Foot"] = &"foot"
	return r


func _anchor_bones() -> Dictionary:
	return {
		&"head": ["Head"],
		&"chest": ["Spine02", "Spine01", "Spine02", "L_Clavicle", "R_Clavicle"],
	}


func _joint_bones() -> Dictionary:
	return {
		&"body": "Hip", &"waist": "Waist", &"spine": "Spine01", &"chest": "Spine02",
		&"neck": "NeckTwist01", &"head": "Head",
		&"shoulder_l": "L_Upperarm", &"elbow_l": "L_Forearm", &"wrist_l": "L_Hand",
		&"shoulder_r": "R_Upperarm", &"elbow_r": "R_Forearm", &"wrist_r": "R_Hand",
		&"hip_l": "L_Thigh", &"knee_l": "L_Calf", &"ankle_l": "L_Foot",
		&"hip_r": "R_Thigh", &"knee_r": "R_Calf", &"ankle_r": "R_Foot",
	}


func _bone_sizes() -> Dictionary:
	var p := func(k: StringName) -> float: return data.get_param(k)
	var b: float = p.call(&"build")
	var bs := sqrt(b)
	var tl: float = p.call(&"torso_length")
	var hs: float = p.call(&"head_size")
	var nw: float = p.call(&"neck_width") * bs
	var neck := Vector3(nw, p.call(&"neck_length"), nw)
	var ww: float = p.call(&"waist_width") * bs
	var cw: float = p.call(&"chest_width") * bs
	var belly: float = p.call(&"belly") * bs
	var out := {
		"Head": Vector3(p.call(&"head_width"), p.call(&"head_height"), 1.0) * hs,
		"NeckTwist01": neck, "NeckTwist02": neck,
		"Spine02": Vector3(cw, tl, p.call(&"chest_depth") * bs),
		"Spine01": Vector3(lerpf(ww, cw, 0.5), tl, belly),
		"Waist": Vector3(ww, tl, lerpf(1.0, belly, 0.5)),
		"Pelvis": Vector3(p.call(&"hip_width") * bs, 1.0, bs),
	}
	var ua := Vector3(p.call(&"upper_arm_thickness") * b, p.call(&"upper_arm_length"), p.call(&"upper_arm_thickness") * b)
	var fa := Vector3(p.call(&"forearm_thickness") * b, p.call(&"forearm_length"), p.call(&"forearm_thickness") * b)
	var th := Vector3(p.call(&"thigh_thickness") * b, p.call(&"thigh_length"), p.call(&"thigh_thickness") * b)
	var ca := Vector3(p.call(&"calf_thickness") * b, p.call(&"shin_length"), p.call(&"calf_thickness") * b)
	for s in SIDES:
		out[s + "Clavicle"] = Vector3(1.0, p.call(&"shoulder_width"), 1.0)
		for n in ["Upperarm", "UpperarmTwist01", "UpperarmTwist02"]:
			out[s + n] = ua
		for n in ["Forearm", "ForearmTwist01", "ForearmTwist02"]:
			out[s + n] = fa
		out[s + "Hand"] = Vector3.ONE * p.call(&"hand_size")
		for n in ["Thigh", "ThighTwist01", "ThighTwist02"]:
			out[s + n] = th
		for n in ["Calf", "CalfTwist01", "CalfTwist02"]:
			out[s + n] = ca
		out[s + "Foot"] = Vector3.ONE * p.call(&"foot_size")
		out[s + "ToeBase"] = Vector3.ONE
	return out
