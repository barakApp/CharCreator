class_name CharacterStore
extends RefCounted
## Named characters saved on the device (shape, colors, style pieces and pose), one JSON file each.

signal saved(name: String)
signal deleted(name: String)

const VERSION := 1

var dir: String


func _init(folder := "user://characters") -> void:
	dir = folder
	DirAccess.make_dir_recursive_absolute(dir)


func names() -> PackedStringArray:
	var out := PackedStringArray()
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".json"):
			var d := _read(dir.path_join(f))
			out.append(d.get("name", f.get_basename()))
	out.sort()
	return out


func has(name: String) -> bool:
	return FileAccess.file_exists(_path(name))


static func pack(name: String, data: CharacterData, pose: PoseData) -> Dictionary:
	return {"store_version": VERSION, "name": name, "character": data.to_dict(), "pose": pose.to_dict()}


static func unpack(d: Dictionary, data: CharacterData, pose: PoseData) -> void:
	data.from_dict(d.get("character", {}))
	pose.from_dict(d.get("pose", {}))


func save(name: String, data: CharacterData, pose: PoseData) -> Error:
	name = name.strip_edges()
	if name == "":
		return ERR_INVALID_PARAMETER
	var f := FileAccess.open(_path(name), FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(pack(name, data, pose), "\t"))
	f.close()
	saved.emit(name)
	return OK


func load_into(name: String, data: CharacterData, pose: PoseData) -> Error:
	if not has(name):
		return ERR_FILE_NOT_FOUND
	unpack(_read(_path(name)), data, pose)
	return OK


func remove(name: String) -> Error:
	if not has(name):
		return ERR_FILE_NOT_FOUND
	var err := DirAccess.remove_absolute(_path(name))
	if err == OK:
		deleted.emit(name)
	return err


## File name from the character's name: letters, digits, - and _ only.
func _path(name: String) -> String:
	var safe := ""
	for c in name.strip_edges().to_lower():
		safe += c if c.is_valid_identifier() or c.is_valid_int() or c == "-" else "_"
	return dir.path_join(safe + ".json")


func _read(path: String) -> Dictionary:
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}
