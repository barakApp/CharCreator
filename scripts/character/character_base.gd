@abstract
class_name CharacterBase
extends Node3D
## A character driven by CharacterData. It reacts to data signals only; it never polls.
## Subclasses build the model (_build), map shape values onto it (_apply_shape),
## paint color slots (_apply_color) and swap style pieces (_apply_piece).

## Emitted after the shape was recomputed from data (tests and future systems hook here).
signal shape_applied

var data: CharacterData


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


@abstract func is_built() -> bool


@abstract func _build() -> void


@abstract func _apply_shape() -> void


@abstract func _apply_color(slot: StringName, c: Color) -> void


## Swap the style piece in one slot (PieceCatalog.SLOTS).
@abstract func _apply_piece(slot: StringName, id: StringName) -> void


## Names of the joints that posing (stage 3) can rotate.
@abstract func joint_names() -> PackedStringArray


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
