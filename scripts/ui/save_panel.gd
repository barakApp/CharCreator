class_name SavePanel
extends VBoxContainer
## The Save tab: name the character, save it, load or delete saved ones, and export files.

var store: CharacterStore
var character: CharacterBase
var exporters: Array[Exporter] = []
var name_edit := LineEdit.new()
var status := Label.new()
var _list := VBoxContainer.new()


func setup(s: CharacterStore, ch: CharacterBase, ex: Array[Exporter]) -> void:
	store = s
	character = ch
	exporters = ex
	add_theme_constant_override("separation", 8)

	var row := HBoxContainer.new()
	add_child(row)
	name_edit.placeholder_text = "Character name"
	name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_edit.custom_minimum_size.y = 40
	name_edit.text_submitted.connect(func(_t): save())
	row.add_child(name_edit)
	_button(row, "Save", save)

	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_font_size_override("font_size", 14)
	status.modulate = Color(1, 1, 1, 0.8)
	add_child(status)

	_title("Saved characters")
	add_child(_list)

	_title("Export")
	var grid := GridContainer.new()
	grid.columns = 3
	add_child(grid)
	for e in exporters:
		var b := _button(grid, e.label, export_with.bind(e))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	store.saved.connect(func(_n): _rebuild_list())
	store.deleted.connect(func(_n): _rebuild_list())
	_rebuild_list()


func save() -> void:
	var n := name_edit.text.strip_edges()
	if n == "":
		_say("Type a name first.")
		return
	var err := store.save(n, character.data, character.pose)
	_say("Saved \"%s\"." % n if err == OK else "Could not save (error %d)." % err)


func load_character(n: String) -> void:
	if store.load_into(n, character.data, character.pose) == OK:
		name_edit.text = n
		_say("Loaded \"%s\"." % n)


func delete_character(n: String) -> void:
	store.remove(n)
	_say("Deleted \"%s\"." % n)


func export_with(e: Exporter) -> void:
	_say("Exporting %s..." % e.label.to_lower())
	var n := name_edit.text.strip_edges()
	var path: String = await e.export_named(character, n if n != "" else "character")
	_say("Saved to %s" % path if path != "" else "Export failed.")


func _rebuild_list() -> void:
	for c in _list.get_children():
		c.queue_free()
	var names := store.names()
	if names.is_empty():
		var l := Label.new()
		l.text = "Nothing saved yet."
		l.modulate = Color(1, 1, 1, 0.6)
		_list.add_child(l)
	for n in names:
		var r := HBoxContainer.new()
		var l := Label.new()
		l.text = n
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.clip_text = true
		r.add_child(l)
		_button(r, "Load", load_character.bind(n))
		_button(r, "Delete", delete_character.bind(n))
		_list.add_child(r)


func _say(t: String) -> void:
	status.text = t


func _title(t: String) -> void:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", 16)
	add_child(l)


func _button(parent: Control, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(70, 40)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b
