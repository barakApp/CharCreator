extends TestCase
## Stage 4: saving, loading and exporting characters.

const DIR := "user://test_store"
var data: CharacterData
var ch: SkinnyEggCharacter
var store: CharacterStore


func before_each() -> void:
	_wipe(DIR)
	_wipe(DIR + "_exports")
	data = CharacterData.new()
	ch = SkinnyEggCharacter.new()
	add_child(ch)
	ch.bind(data)
	store = CharacterStore.new(DIR)
	Exporter.folder_override = ProjectSettings.globalize_path(DIR + "_exports")


func after_each() -> void:
	Exporter.folder_override = ""
	_wipe(DIR)
	_wipe(DIR + "_exports")


func test_save_load_restores_everything() -> void:
	data.set_param(&"head_size", 1.4)
	data.set_color(&"top", Color.RED)
	data.set_piece(&"hat", &"crown")
	ch.pose.apply_preset("Wave")
	assert_eq(store.save("Captain Egg", data, ch.pose), OK, "saved")
	data.reset()
	ch.pose.reset()
	assert_eq(store.load_into("Captain Egg", data, ch.pose), OK, "loaded")
	assert_almost(data.get_param(&"head_size"), 1.4, 0.001, "shape")
	assert_eq(data.get_color(&"top").to_html(), Color.RED.to_html(), "color")
	assert_eq(data.get_piece(&"hat"), &"crown", "piece")
	assert_eq(ch.pose.get_joint(&"elbow_r"), PoseData.PRESETS["Wave"][&"elbow_r"], "pose")
	assert_not_null(ch.get_prop(&"hat"), "character rebuilt crown")


func test_names_list_and_delete_emit_events() -> void:
	var events := []
	store.saved.connect(func(n): events.append("s:" + n))
	store.deleted.connect(func(n): events.append("d:" + n))
	store.save("Bob", data, ch.pose)
	store.save("Ann", data, ch.pose)
	assert_eq(Array(store.names()), ["Ann", "Bob"], "sorted names")
	store.remove("Bob")
	assert_eq(Array(store.names()), ["Ann"], "deleted")
	assert_eq(events, ["s:Bob", "s:Ann", "d:Bob"], "events")


func test_blank_name_and_odd_characters() -> void:
	assert_eq(store.save("   ", data, ch.pose), ERR_INVALID_PARAMETER, "blank refused")
	assert_eq(store.save("a/b:c", data, ch.pose), OK, "odd chars saved")
	assert_eq(Array(store.names()), ["a/b:c"], "name kept as typed")


func test_json_export_round_trips() -> void:
	ch.pose.apply_preset("Bow")
	data.set_piece(&"hair", &"afro")
	var path: String = await JsonExporter.new().export_named(ch, "egg")
	assert_true(path.ends_with("egg.json") and FileAccess.file_exists(path), "file written")
	var d2 := CharacterData.new()
	var p2 := PoseData.new()
	CharacterStore.unpack(JSON.parse_string(FileAccess.get_file_as_string(path)), d2, p2)
	assert_eq(d2.get_piece(&"hair"), &"afro", "piece")
	assert_eq(p2.get_joint(&"waist"), PoseData.PRESETS["Bow"][&"waist"], "pose")


func test_glb_export_has_posed_body_and_props() -> void:
	data.set_piece(&"hat", &"top_hat")
	data.set_color(&"top", Color(0.1, 0.2, 0.9))
	ch.pose.apply_preset("Cheer")
	var path: String = await GlbExporter.new().export_named(ch, "egg")
	assert_true(FileAccess.file_exists(path), "glb written")
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	assert_eq(doc.append_from_file(path, state), OK, "glb reads back")
	var scene := doc.generate_scene(state)
	var meshes := scene.find_children("*", "ImporterMeshInstance3D", true, false)
	meshes.append_array(scene.find_children("*", "MeshInstance3D", true, false))
	assert_true(meshes.size() >= 1 + PieceCatalog.find(&"hat", &"top_hat").shapes.size(), "body + hat parts (%d)" % meshes.size())
	scene.free()


func test_baked_body_is_posed_and_colored() -> void:
	ch.pose.apply_preset("Cheer")
	data.set_color(&"top", Color(0.1, 0.2, 0.9))
	var mesh := ch.baked_body_mesh()
	var top := mesh.get_aabb().end.y
	assert_true(top > ch.mesh_instance.mesh.get_aabb().end.y * 1.05, "raised arms make it taller")
	var cols: PackedColorArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var blue := 0
	for c in cols:
		if c.b > 0.6 and c.r < 0.1:
			blue += 1
	assert_true(blue > 100, "top color baked (%d blue vertices)" % blue)


func test_glb_build_scene_skips_hidden_props() -> void:
	data.set_piece(&"hair", &"none")
	var root := GlbExporter.new().build_scene(ch)
	assert_eq(root.get_child_count(), 1, "only the body")
	root.free()


func _wipe(dir: String) -> void:
	if not DirAccess.dir_exists_absolute(dir):
		return
	for f in DirAccess.get_files_at(dir):
		DirAccess.remove_absolute(dir.path_join(f))
	DirAccess.remove_absolute(dir)
