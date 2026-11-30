extends TestCase
## Smoke tests shared by every Godot game: all scripts compile and the main scene loads.


func _scripts(dir: String, out: Array[String]) -> void:
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		if d != "tests" and d != "addons" and not d.begins_with("."):
			_scripts(dir.path_join(d), out)


func test_all_scripts_compile() -> void:
	var paths: Array[String] = []
	_scripts("res://", paths)
	assert_true(paths.size() > 0, "no scripts found")
	for p in paths:
		var s: GDScript = load(p)
		assert_true(s != null and s.can_instantiate(), "script does not compile: " + p)


func test_main_scene_instantiates() -> void:
	var path: String = ProjectSettings.get_setting("application/run/main_scene")
	var scene: PackedScene = load(path)
	assert_not_null(scene, "main scene missing: " + path)
	if scene:
		var n := scene.instantiate()
		assert_not_null(n, "main scene did not instantiate")
		if n:
			n.free()
