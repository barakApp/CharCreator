extends Node
## Builds the creator scene: lights, floor, the character, orbit camera and editor panel.
## Screenshot hook: CC_SHOT=/path.png saves one frame and quits (CC_RANDOM=<seed> randomizes first).

var data := CharacterData.new()
var character := SkinnyEggCharacter.new()
var orbit := OrbitCamera.new()
var panel := EditorPanel.new()


func _ready() -> void:
	_build_world()
	character.name = "Character"
	add_child(character)
	character.bind(data)
	orbit.position = Vector3(0, 0.95, 0)
	add_child(orbit)

	var ui := CanvasLayer.new()
	add_child(ui)
	panel.setup(data)
	panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	panel.offset_left = -panel.custom_minimum_size.x
	ui.add_child(panel)

	var shot := OS.get_environment("CC_SHOT")
	if shot != "":
		var seed_txt := OS.get_environment("CC_RANDOM")
		if seed_txt != "":
			var rng := RandomNumberGenerator.new()
			rng.seed = int(seed_txt)
			data.randomize_all(rng)
		var tab := OS.get_environment("CC_TAB")
		if tab != "":
			panel.tabs.current_tab = int(tab)
		for i in 10:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(shot)
		get_tree().quit()


func _build_world() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.2, 0.22, 0.27)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.78, 0.85)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-40, 35, 0)
	key.light_energy = 1.1
	key.shadow_enabled = true
	add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20, -140, 0)
	fill.light_energy = 0.35
	add_child(fill)

	var floor_mesh := CylinderMesh.new()
	floor_mesh.top_radius = 1.2
	floor_mesh.bottom_radius = 1.2
	floor_mesh.height = 0.04
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.32, 0.34, 0.4)
	floor_mesh.material = mat
	var floor_node := MeshInstance3D.new()
	floor_node.mesh = floor_mesh
	floor_node.position.y = -0.02
	add_child(floor_node)
