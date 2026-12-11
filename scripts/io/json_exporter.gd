class_name JsonExporter
extends Exporter
## The character file: everything needed to rebuild the character (shape, colors, pieces, pose).


func _init() -> void:
	super("Character file", "json")


func write(ch: CharacterBase, path: String) -> Error:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(CharacterStore.pack(path.get_file().get_basename(), ch.data, ch.pose), "\t"))
	f.close()
	return OK
