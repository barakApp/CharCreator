class_name SliderRow
extends ParamRow
## A shape slider with its value shown as a percentage of average.

var slider := HSlider.new()
var value_label := Label.new()


func _build() -> void:
	var spec: Array = CharacterData.PARAMS[key]
	slider.min_value = spec[2]
	slider.max_value = spec[3]
	slider.step = 0.01
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.y = 32
	slider.value_changed.connect(_on_slider)
	add_child(slider)
	value_label.custom_minimum_size.x = 50
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.add_theme_font_size_override("font_size", 14)
	add_child(value_label)


func _on_slider(v: float) -> void:
	data.set_param(key, v)
	_show(v)


func _refresh() -> void:
	var v := data.get_param(key)
	slider.set_value_no_signal(v)
	_show(v)


func _show(v: float) -> void:
	value_label.text = "%d%%" % roundi(v * 100.0)
