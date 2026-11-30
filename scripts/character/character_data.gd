class_name CharacterData
extends Resource
## The whole character as data: body-part shape values and colors.
## Editors write here; the character model listens to the signals and reshapes itself.
## Nothing polls: every change emits exactly one signal.

signal param_changed(key: StringName, value: float)
signal color_changed(slot: StringName, color: Color)
## Emitted after a bulk change (reset, randomize, load). Listeners re-read everything.
signal reset_done

## Shape sliders: key -> [group, label, min, max, default]. 1.0 means "average".
const PARAMS := {
	&"height": ["Body", "Height", 0.8, 1.2, 1.0],
	&"build": ["Body", "Build (thickness)", 0.6, 1.6, 1.0],
	&"shoulder_width": ["Torso", "Shoulder width", 0.7, 1.5, 1.0],
	&"chest_width": ["Torso", "Chest width", 0.7, 1.5, 1.0],
	&"chest_depth": ["Torso", "Chest depth", 0.7, 1.5, 1.0],
	&"belly": ["Torso", "Belly", 0.7, 1.8, 1.0],
	&"waist_width": ["Torso", "Waist width", 0.7, 1.5, 1.0],
	&"hip_width": ["Torso", "Hip width", 0.7, 1.5, 1.0],
	&"torso_length": ["Torso", "Torso length", 0.8, 1.25, 1.0],
	&"head_size": ["Head", "Head size", 0.7, 1.6, 1.0],
	&"head_width": ["Head", "Head width", 0.75, 1.3, 1.0],
	&"head_height": ["Head", "Head height", 0.75, 1.3, 1.0],
	&"neck_length": ["Head", "Neck length", 0.4, 1.8, 1.0],
	&"neck_width": ["Head", "Neck width", 0.7, 1.6, 1.0],
	&"eye_size": ["Head", "Eye size", 0.6, 1.8, 1.0],
	&"eye_spacing": ["Head", "Eye spacing", 0.7, 1.4, 1.0],
	&"hair_volume": ["Head", "Hair volume", 0.0, 1.5, 1.0],
	&"upper_arm_length": ["Arms", "Upper arm length", 0.75, 1.3, 1.0],
	&"forearm_length": ["Arms", "Forearm length", 0.75, 1.3, 1.0],
	&"upper_arm_thickness": ["Arms", "Upper arm thickness", 0.6, 1.8, 1.0],
	&"forearm_thickness": ["Arms", "Forearm thickness", 0.6, 1.8, 1.0],
	&"hand_size": ["Arms", "Hand size", 0.6, 1.6, 1.0],
	&"thigh_length": ["Legs", "Thigh length", 0.75, 1.3, 1.0],
	&"shin_length": ["Legs", "Shin length", 0.75, 1.3, 1.0],
	&"thigh_thickness": ["Legs", "Thigh thickness", 0.6, 1.8, 1.0],
	&"calf_thickness": ["Legs", "Calf thickness", 0.6, 1.8, 1.0],
	&"foot_size": ["Legs", "Foot size", 0.6, 1.6, 1.0],
}

## Color slots: key -> [label, default].
const COLORS := {
	&"skin": ["Skin", Color(0.87, 0.67, 0.53)],
	&"hair": ["Hair", Color(0.22, 0.14, 0.09)],
	&"eyes": ["Eyes", Color(0.25, 0.45, 0.7)],
	&"top": ["Top", Color(0.2, 0.42, 0.75)],
	&"bottom": ["Bottom", Color(0.18, 0.2, 0.26)],
	&"shoes": ["Shoes", Color(0.9, 0.9, 0.9)],
}

const SKIN_TONES: Array[Color] = [
	Color(0.98, 0.84, 0.74), Color(0.94, 0.76, 0.62), Color(0.87, 0.67, 0.53),
	Color(0.76, 0.55, 0.4), Color(0.6, 0.41, 0.28), Color(0.42, 0.28, 0.19),
	Color(0.29, 0.19, 0.13),
]

var _params := {}
var _colors := {}


func _init() -> void:
	_load_defaults()


static func groups() -> Array[String]:
	var out: Array[String] = []
	for k in PARAMS:
		var g: String = PARAMS[k][0]
		if not out.has(g):
			out.append(g)
	return out


func get_param(key: StringName) -> float:
	return _params[key]


func set_param(key: StringName, value: float) -> void:
	assert(PARAMS.has(key), "unknown param " + key)
	value = clampf(value, PARAMS[key][2], PARAMS[key][3])
	if is_equal_approx(_params[key], value):
		return
	_params[key] = value
	param_changed.emit(key, value)


func get_color(slot: StringName) -> Color:
	return _colors[slot]


func set_color(slot: StringName, color: Color) -> void:
	assert(COLORS.has(slot), "unknown color slot " + slot)
	if _colors[slot] == color:
		return
	_colors[slot] = color
	color_changed.emit(slot, color)


func reset() -> void:
	_load_defaults()
	reset_done.emit()


func randomize_all(rng := RandomNumberGenerator.new()) -> void:
	for k in PARAMS:
		var lo: float = PARAMS[k][2]
		var hi: float = PARAMS[k][3]
		# Bias toward the middle so random characters stay plausible.
		var t := (rng.randf() + rng.randf()) * 0.5
		_params[k] = lerpf(lo, hi, t)
	for s in COLORS:
		_colors[s] = Color.from_hsv(rng.randf(), rng.randf_range(0.3, 0.8), rng.randf_range(0.3, 0.9))
	_colors[&"skin"] = SKIN_TONES[rng.randi() % SKIN_TONES.size()]
	reset_done.emit()


## Plain dictionary, ready for saving (stage 4).
func to_dict() -> Dictionary:
	var colors := {}
	for s in _colors:
		colors[String(s)] = _colors[s].to_html()
	var params := {}
	for k in _params:
		params[String(k)] = _params[k]
	return {"version": 1, "params": params, "colors": colors}


func from_dict(d: Dictionary) -> void:
	_load_defaults()
	for k in d.get("params", {}):
		if PARAMS.has(StringName(k)):
			_params[StringName(k)] = clampf(float(d.params[k]), PARAMS[StringName(k)][2], PARAMS[StringName(k)][3])
	for s in d.get("colors", {}):
		if COLORS.has(StringName(s)):
			_colors[StringName(s)] = Color.html(d.colors[s])
	reset_done.emit()


func _load_defaults() -> void:
	for k in PARAMS:
		_params[k] = PARAMS[k][4]
	for s in COLORS:
		_colors[s] = COLORS[s][1]
