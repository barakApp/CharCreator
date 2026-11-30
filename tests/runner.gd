extends Node
## Headless test runner. Usage (from the project folder):
##   godot --headless res://tests/runner.tscn
## Optional: TEST_FILTER=<substring> runs only matching files or methods.
## Exit code is 0 when every test passes, 1 otherwise.

const DIR := "res://tests"


func _ready() -> void:
	var filter := OS.get_environment("TEST_FILTER")
	var passed := 0
	var failed := 0
	var files := DirAccess.get_files_at(DIR)
	files.sort()
	for f in files:
		if not (f.begins_with("test_") and f.ends_with(".gd")) or f == "test_case.gd":
			continue
		var script: GDScript = load(DIR + "/" + f)
		if script == null or not script.can_instantiate():
			print("FAIL  %s: script failed to load" % f)
			failed += 1
			continue
		for m in script.get_script_method_list():
			var name: String = m.name
			if not name.begins_with("test_"):
				continue
			if filter != "" and not (filter in f or filter in name):
				continue
			var t: TestCase = script.new()
			add_child(t)
			t.before_each()
			await t.call(name)
			t.after_each()
			if t.failures.is_empty():
				passed += 1
				print("  ok  %s :: %s" % [f.get_basename(), name])
			else:
				failed += 1
				print("FAIL  %s :: %s" % [f.get_basename(), name])
				for msg in t.failures:
					print("        " + msg)
			t.queue_free()
			await get_tree().process_frame
	print("\n%d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)
