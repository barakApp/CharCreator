@abstract
class_name ParamRow
extends HBoxContainer
## One editor row bound to one CharacterData entry. User input writes to data;
## the row refreshes itself only when data says a bulk change happened (reset, randomize, load).

var data: CharacterData
var key: StringName
var label := Label.new()


func bind(d: CharacterData, k: StringName, text: String) -> void:
	data = d
	key = k
	label.text = text
	label.custom_minimum_size.x = 150
	label.add_theme_font_size_override("font_size", 15)
	add_child(label)
	_build()
	data.reset_done.connect(_refresh)
	_refresh()


@abstract func _build() -> void


## Show the current data value without echoing it back to data.
@abstract func _refresh() -> void
