class_name OptionRow
extends ParamRow
## A style slot: a dropdown of pieces plus previous / next buttons for quick flipping.

var picker := OptionButton.new()
var _ids: Array[StringName] = []


func _build() -> void:
	label.custom_minimum_size.x = 110
	for p in PieceCatalog.options(key):
		_ids.append(p.id)
		picker.add_item(p.label)
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	picker.custom_minimum_size.y = 40
	picker.item_selected.connect(func(i: int): data.set_piece(key, _ids[i]))
	_arrow("<", -1)
	add_child(picker)
	_arrow(">", 1)


func step(dir: int) -> void:
	var i := wrapi(_ids.find(data.get_piece(key)) + dir, 0, _ids.size())
	data.set_piece(key, _ids[i])
	picker.select(i)


func _refresh() -> void:
	picker.select(_ids.find(data.get_piece(key)))


func _arrow(text: String, dir: int) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(40, 40)
	b.pressed.connect(step.bind(dir))
	add_child(b)
