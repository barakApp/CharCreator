class_name PropPiece
extends Piece
## Extra geometry fixed to a body anchor (head, chest): hair, hats, glasses, beards, scarves.
## Shapes are written in anchor-box units: the box is the anchored body part's own size,
## centered at 0, from -0.5 to 0.5 on each axis; x = right, y = up, z = forward.
## Each shape: [kind, position, size, rotation_degrees, color]
##   kind: sphere | box | cylinder | cone | torus | capsule
##   color: a CharacterData color slot (StringName) or a fixed Color.

var anchor: StringName
var shapes: Array = []


func _init(piece_id: StringName, text: String, anchor_name: StringName, shape_list: Array) -> void:
	super(piece_id, text)
	anchor = anchor_name
	shapes = shape_list


func apply(ch: RiggedCharacter, slot: StringName) -> void:
	ch.set_prop(slot, self)


## Builds the node tree for this piece inside a box of the given size.
func build(box: AABB, paint: Callable) -> Node3D:
	var root := Node3D.new()
	root.name = String(id)
	for s in shapes:
		var mi := MeshInstance3D.new()
		mi.mesh = _mesh(s[0])
		var pos: Vector3 = s[1]
		var size: Vector3 = s[2]
		var rot: Vector3 = s[3] if s.size() > 3 else Vector3.ZERO
		mi.position = box.get_center() + pos * box.size
		mi.rotation_degrees = rot
		mi.scale = size * box.size
		paint.call(mi, s[4] if s.size() > 4 else &"accessory")
		root.add_child(mi)
	return root


static var _meshes := {}


static func _mesh(kind: String) -> Mesh:
	if _meshes.has(kind):
		return _meshes[kind]
	var m: Mesh
	match kind:
		"sphere":
			m = SphereMesh.new()
			m.radius = 0.5
			m.height = 1.0
		"box":
			m = BoxMesh.new()
		"cylinder":
			m = CylinderMesh.new()
			m.top_radius = 0.5
			m.bottom_radius = 0.5
			m.height = 1.0
		"cone":
			m = CylinderMesh.new()
			m.top_radius = 0.0
			m.bottom_radius = 0.5
			m.height = 1.0
		"torus":
			m = TorusMesh.new()
			m.inner_radius = 0.38
			m.outer_radius = 0.5
		"capsule":
			m = CapsuleMesh.new()
			m.radius = 0.25
			m.height = 1.0
		_:
			push_error("unknown shape " + kind)
			m = BoxMesh.new()
	_meshes[kind] = m
	return m
