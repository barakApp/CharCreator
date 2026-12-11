@abstract
class_name Piece
extends RefCounted
## One choice for one style slot (a hair style, a hat, a kind of top...).
## The character asks the piece to apply itself; subclasses decide how.

var id: StringName
var label: String


func _init(piece_id: StringName, text: String) -> void:
	id = piece_id
	label = text


@abstract func apply(ch: RiggedCharacter, slot: StringName) -> void
