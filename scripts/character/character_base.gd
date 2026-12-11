@abstract
class_name CharacterBase
extends Node3D
## A character driven by CharacterData. It reacts to data signals only; it never polls.
## Subclasses build the model (_build), map shape values onto it (_apply_shape),
## paint color slots (_apply_color) and swap style pieces (_apply_piece).

## Emitted after the shape was recomputed from data (tests and future systems hook here).
signal shape_applied

var data: CharacterData
## The pose this character shows. Replace with bind_pose to share one with an editor.
var pose := PoseData.new()


func bind(d: CharacterData) -> void:
	if data:
		data.param_changed.disconnect(_on_param_changed)
		data.color_changed.disconnect(_apply_color)
		data.reset_done.disconnect(_refresh_all)
		data.piece_changed.disconnect(_apply_piece)
	elif not is_built():
		_build()
	data = d
	data.param_changed.connect(_on_param_changed)
	data.color_changed.connect(_apply_color)
	data.reset_done.connect(_refresh_all)
	data.piece_changed.connect(_apply_piece)
	_refresh_all()
	bind_pose(pose)


func bind_pose(p: PoseData) -> void:
	if pose.joint_changed.is_connected(_on_joint_changed):
		pose.joint_changed.disconnect(_on_joint_changed)
		pose.pose_reset.disconnect(_apply_whole_pose)
	pose = p
	pose.joint_changed.connect(_on_joint_changed)
	pose.pose_reset.connect(_apply_whole_pose)
	_apply_whole_pose()


@abstract func is_built() -> bool


@abstract func _build() -> void


@abstract func _apply_shape() -> void


@abstract func _apply_color(slot: StringName, c: Color) -> void


## Swap the style piece in one slot (PieceCatalog.SLOTS).
@abstract func _apply_piece(slot: StringName, id: StringName) -> void


## Names of the model's bones (for debugging and tools).
@abstract func joint_names() -> PackedStringArray


## Turn one PoseData joint. `facing` is from PoseData.to_facing (degrees, facing frame).
@abstract func _apply_joint(joint: StringName, facing: Vector3) -> void


## Called once after a joint or a whole pose changed (keep feet on the ground, etc.).
func _after_pose() -> void:
	pass


## World position of a pose joint (for tap-to-select and markers). Null if unknown.
@abstract func joint_position(joint: StringName) -> Variant


func _on_joint_changed(joint: StringName, v: Vector3) -> void:
	_apply_joint(joint, PoseData.to_facing(joint, v))
	_after_pose()


func _apply_whole_pose() -> void:
	if not is_built():
		return
	for j in PoseData.JOINTS:
		_apply_joint(j, PoseData.to_facing(j, pose.get_joint(j)))
	_after_pose()


func _on_param_changed(_key: StringName, _value: float) -> void:
	_apply_shape()
	shape_applied.emit()


func _refresh_all() -> void:
	_apply_shape()
	for slot in PieceCatalog.SLOTS:
		_apply_piece(slot, data.get_piece(slot))
	for slot in CharacterData.COLORS:
		_apply_color(slot, data.get_color(slot))
	shape_applied.emit()
