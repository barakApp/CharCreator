class_name BlobPart
extends BodyPart
## An ellipsoid: size = full width, height, depth. Used for head, chest, pelvis, hands, feet, eyes.


func _make_mesh() -> Mesh:
	var m := SphereMesh.new()
	m.radius = 0.5
	m.height = 1.0
	m.radial_segments = 32
	m.rings = 16
	return m


func resize(size: Vector3, offset: Vector3) -> void:
	scale = size.max(Vector3.ONE * 0.0001)
	position = offset
