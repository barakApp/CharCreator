class_name GlbExporter
extends Exporter
## The posed character as a 3D model (glTF binary) with its colors baked into vertex colors,
## props included. Opens in Blender, Godot, and most 3D viewers.


func _init() -> void:
	super("3D model", "glb")


func write(ch: CharacterBase, path: String) -> Error:
	var root := build_scene(ch)
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var err := doc.append_from_scene(root, state)
	if err == OK:
		err = doc.write_to_filesystem(state, path)
	root.free()
	return err


## A static copy of the character as it looks now (not in the tree; caller frees it).
func build_scene(ch: CharacterBase) -> Node3D:
	var root := Node3D.new()
	root.name = path_safe_name(ch)
	var inv := ch.global_transform.affine_inverse()
	if ch is RiggedCharacter:
		var rc := ch as RiggedCharacter
		var body := MeshInstance3D.new()
		body.name = "Body"
		body.mesh = rc.baked_body_mesh()
		body.transform = inv * rc.mesh_instance.global_transform
		root.add_child(body)
	for mi in ch.find_children("*", "MeshInstance3D", true, false):
		if ch is RiggedCharacter and mi == (ch as RiggedCharacter).mesh_instance:
			continue
		if not mi.is_visible_in_tree() or mi.mesh == null:
			continue
		var copy := MeshInstance3D.new()
		copy.name = String(mi.get_parent().name) + "_" + String(mi.name)
		copy.mesh = mi.mesh
		copy.material_override = mi.material_override
		copy.transform = inv * mi.global_transform
		root.add_child(copy)
	return root


static func path_safe_name(ch: Node) -> String:
	return String(ch.name).validate_node_name() if String(ch.name) != "" else "Character"
