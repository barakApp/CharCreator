class_name OrbitCamera
extends Node3D
## Orbits a target point. One-finger / mouse drag rotates, pinch / wheel zooms.
## Driven by input events only (no per-frame work).

@export var distance := 3.2
@export var min_distance := 0.8
@export var max_distance := 6.0
@export var yaw := 20.0
@export var pitch := -8.0
@export var rotate_speed := 0.3
@export var h_offset_ratio := 0.14

signal view_changed

var camera := Camera3D.new()
var _touches := {}


func _ready() -> void:
	camera.fov = 40.0
	add_child(camera)
	_apply()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			_touches[e.index] = e.position
		else:
			_touches.erase(e.index)
	elif e is InputEventScreenDrag:
		if _touches.size() >= 2 and _touches.has(e.index):
			var other: Vector2 = _touches[_touches.keys().filter(func(i): return i != e.index)[0]]
			var before: float = (_touches[e.index] as Vector2).distance_to(other)
			var after: float = e.position.distance_to(other)
			if after > 1.0:
				zoom(before / after)
		else:
			orbit(e.relative)
		_touches[e.index] = e.position
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom(0.9)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom(1.1)
	elif e is InputEventMagnifyGesture:
		zoom(1.0 / e.factor)


func orbit(delta: Vector2) -> void:
	yaw -= delta.x * rotate_speed
	pitch = clampf(pitch - delta.y * rotate_speed, -80.0, 60.0)
	_apply()


func zoom(factor: float) -> void:
	distance = clampf(distance * factor, min_distance, max_distance)
	_apply()


func _apply() -> void:
	rotation_degrees = Vector3(pitch, yaw, 0)
	camera.position = Vector3(0, 0, distance)
	# Shift the view so the character sits left of the editor panel.
	camera.h_offset = distance * h_offset_ratio
	view_changed.emit()
