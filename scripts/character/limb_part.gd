class_name LimbPart
extends BodyPart
## A capsule between two joints. size.x = radius, size.y = joint-to-joint length,
## size.z = depth factor (1 = round). Hangs down from its joint unless `upward`.

var upward := false


func _make_mesh() -> Mesh:
	return CapsuleMesh.new()


func resize(size: Vector3, offset: Vector3) -> void:
	var m := mesh as CapsuleMesh
	m.radius = size.x
	# Overlap into both joints so bends never show a gap.
	m.height = maxf(size.y + size.x, size.x * 2.0)
	scale = Vector3(1, 1, size.z if size.z > 0 else 1.0)
	position = offset + Vector3(0, size.y * (0.5 if upward else -0.5), 0)
