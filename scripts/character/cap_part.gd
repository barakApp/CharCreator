class_name CapPart
extends BodyPart
## A dome (half ellipsoid) whose flat side sits at `offset`. size = width, dome height, depth.
## Used for hair.


func _make_mesh() -> Mesh:
	var m := SphereMesh.new()
	m.is_hemisphere = true
	m.radius = 0.5
	m.height = 0.5
	m.radial_segments = 32
	m.rings = 12
	return m


func resize(size: Vector3, offset: Vector3) -> void:
	visible = size.y > 0.001
	var aabb := mesh.get_aabb()
	var s := Vector3(size.x / aabb.size.x, size.y / maxf(aabb.size.y, 0.0001), size.z / aabb.size.z)
	scale = s.max(Vector3.ONE * 0.0001)
	# Put the flat bottom of the dome at the offset.
	position = offset - Vector3(0, aabb.position.y * scale.y, 0)
