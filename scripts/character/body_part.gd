@abstract
class_name BodyPart
extends MeshInstance3D
## One visible piece of a character (head, forearm, foot...). It hangs off a joint node,
## so rotating the joint later (posing) carries the piece along.
## Subclasses decide the mesh shape and how a size maps onto it.

## Which CharacterData color slot paints this part. Empty = fixed color.
var color_slot: StringName
var _mat := StandardMaterial3D.new()


func _init(id: StringName, slot: StringName, fixed_color := Color.WHITE) -> void:
	name = String(id)
	color_slot = slot
	_mat.albedo_color = fixed_color
	_mat.roughness = 0.75
	_mat.rim_enabled = true
	_mat.rim = 0.25
	mesh = _make_mesh()
	material_override = _mat


func set_color(c: Color) -> void:
	_mat.albedo_color = c


func get_color() -> Color:
	return _mat.albedo_color


## Size in meters (meaning per subclass) and where the part sits relative to its joint.
@abstract func resize(size: Vector3, offset: Vector3) -> void


@abstract func _make_mesh() -> Mesh
