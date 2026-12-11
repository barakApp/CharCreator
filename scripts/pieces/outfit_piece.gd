class_name OutfitPiece
extends Piece
## A clothing style: which body regions this slot's color covers (no extra mesh).
## Regions are RiggedCharacter.BODY_REGIONS; color slot = the style slot name (top, bottom, shoes).

var covers: Array[StringName] = []


func _init(piece_id: StringName, text: String, regions: Array[StringName]) -> void:
	super(piece_id, text)
	covers = regions


func apply(ch: RiggedCharacter, slot: StringName) -> void:
	ch.set_outfit(slot, self)
