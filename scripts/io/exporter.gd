@abstract
class_name Exporter
extends RefCounted
## Writes the finished character to a file other apps can use. Subclasses pick the format.

## Folder for exports: Downloads/CharCreator when the device allows it, else the app's own folder.
static var folder_override := ""

var label: String
var extension: String


func _init(text: String, ext: String) -> void:
	label = text
	extension = ext


static func output_dir() -> String:
	if folder_override != "":
		DirAccess.make_dir_recursive_absolute(folder_override)
		return folder_override
	var dl := OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	if dl != "":
		var d := dl.path_join("CharCreator")
		if DirAccess.make_dir_recursive_absolute(d) == OK and _writable(d):
			return d
	var fallback := "user://exports"
	DirAccess.make_dir_recursive_absolute(fallback)
	return ProjectSettings.globalize_path(fallback)


## Export with a file name from the character's name. Returns the written path, or "" on failure.
func export_named(ch: CharacterBase, name: String) -> String:
	var base := name.strip_edges().replace("/", "_").replace("\\", "_")
	if base == "":
		base = "character"
	var path := output_dir().path_join("%s.%s" % [base, extension])
	var err: Error = await write(ch, path)
	return path if err == OK else ""


## May await (for example to render a frame).
@abstract func write(ch: CharacterBase, path: String) -> Error


static func _writable(d: String) -> bool:
	var probe := d.path_join(".probe")
	var f := FileAccess.open(probe, FileAccess.WRITE)
	if f == null:
		return false
	f.close()
	DirAccess.remove_absolute(probe)
	return true
