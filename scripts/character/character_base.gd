@abstract
class_name CharacterBase
extends Node3D
## A character built from joints (Node3D pivots) and BodyParts hanging off them.
## It reacts to CharacterData signals only; it never polls.
## Subclasses build the skeleton (_build) and map data values onto part sizes (_apply_shape).

## Emitted after the shape was recomputed from data (tests and future systems hook here).
signal shape_applied

var data: CharacterData
var joints: Dictionary[StringName, Node3D] = {}
var parts: Dictionary[StringName, BodyPart] = {}


func bind(d: CharacterData) -> void:
	if data:
		data.param_changed.disconnect(_on_param_changed)
		data.color_changed.disconnect(_on_color_changed)
		data.reset_done.disconnect(_refresh_all)
	data = d
	if joints.is_empty():
		_build()
	data.param_changed.connect(_on_param_changed)
	data.color_changed.connect(_on_color_changed)
	data.reset_done.connect(_refresh_all)
	_refresh_all()


func get_joint(id: StringName) -> Node3D:
	return joints.get(id)


func get_part(id: StringName) -> BodyPart:
	return parts.get(id)


func add_joint(id: StringName, parent: Node3D) -> Node3D:
	var j := Node3D.new()
	j.name = String(id)
	parent.add_child(j)
	joints[id] = j
	return j


func add_part(p: BodyPart, joint: Node3D) -> BodyPart:
	joint.add_child(p)
	parts[StringName(p.name)] = p
	return p


@abstract func _build() -> void


@abstract func _apply_shape() -> void


func _on_param_changed(_key: StringName, _value: float) -> void:
	_apply_shape()
	shape_applied.emit()


func _on_color_changed(slot: StringName, c: Color) -> void:
	for p in parts.values():
		if p.color_slot == slot:
			p.set_color(c)


func _refresh_all() -> void:
	_apply_shape()
	for slot in CharacterData.COLORS:
		_on_color_changed(slot, data.get_color(slot))
	shape_applied.emit()
