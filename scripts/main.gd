extends Node
## Builds the creator scene: lights, floor, the character, orbit camera and editor panel.
## Screenshot hook: CC_SHOT=/path.png saves one frame and quits (CC_RANDOM=<seed> randomizes first).

var data := CharacterData.new()
var character := SkinnyEggCharacter.new()
var orbit := OrbitCamera.new()
var panel := EditorPanel.new()
var marker := MeshInstance3D.new()
var floor_node := MeshInstance3D.new()
var store := CharacterStore.new()
var png := PngExporter.new()
var _press_at := Vector2.INF


func _ready() -> void:
	_build_world()
	character.name = "Character"
	add_child(character)
	character.bind(data)
	orbit.position = Vector3(0, 0.95, 0)
	add_child(orbit)

	var ui := CanvasLayer.new()
	add_child(ui)
	png.hide = [floor_node, marker]
	panel.setup(data, character.pose, store, character, [png, GlbExporter.new(), JsonExporter.new()] as Array[Exporter])
	panel.save_panel.status.text = "Exports go to: " + Exporter.output_dir()
	# The picture is taken from the current view, centered on the character.
	orbit.view_changed.connect(_aim_picture)
	_aim_picture()
	panel.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	panel.offset_left = -panel.custom_minimum_size.x
	ui.add_child(panel)
	_build_marker()
	panel.pose_panel.joint_selected.connect(func(_j): _place_marker())
	panel.tabs.tab_changed.connect(func(_t): _place_marker())
	character.pose.joint_changed.connect(func(_j, _v): _place_marker())
	character.pose.pose_reset.connect(_place_marker)
	character.shape_applied.connect(_place_marker)
	_place_marker()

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


## A quick tap (not a camera drag) on the body picks the nearest joint while posing.
func _unhandled_input(e: InputEvent) -> void:
	var press: bool
	var pos: Vector2
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		press = e.pressed
		pos = e.position
	elif e is InputEventScreenTouch and e.index == 0:
		press = e.pressed
		pos = e.position
	else:
		return
	if press:
		_press_at = pos
		return
	if pos.distance_to(_press_at) > 12.0 or not panel.is_pose_tab():
		return
	var j := pick_joint(pos)
	if j != &"":
		panel.pose_panel.select(j)


## Nearest pose joint to a screen point (within 70 px), or "".
func pick_joint(screen: Vector2) -> StringName:
	var best := &""
	var best_d := 70.0
	for j in PoseData.JOINTS:
		var w = character.joint_position(j)
		if w == null or orbit.camera.is_position_behind(w):
			continue
		var d := orbit.camera.unproject_position(w).distance_to(screen)
		if d < best_d:
			best_d = d
			best = j
	return best


func _build_marker() -> void:
	var m := SphereMesh.new()
	m.radius = 0.035
	m.height = 0.07
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.8, 0.1)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.no_depth_test = true
	mat.render_priority = 1
	m.material = mat
	marker.mesh = m
	add_child(marker)


func _place_marker() -> void:
	var w = character.joint_position(panel.pose_panel.joint)
	marker.visible = w != null and panel.is_pose_tab()
	if w != null:
		marker.global_position = w


func _aim_picture() -> void:
	png.camera_transform = orbit.camera.global_transform
	# A little tighter than the screen view, so the character fills the square picture.
	png.fov = orbit.camera.fov * 0.8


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
	floor_node.mesh = floor_mesh
	floor_node.position.y = -0.02
	add_child(floor_node)
