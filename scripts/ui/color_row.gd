class_name ColorRow
extends ParamRow
## A color slot: a picker button plus optional quick swatches.

var picker := ColorPickerButton.new()
var swatches: Array[Color] = []


func _build() -> void:
	label.custom_minimum_size.x = 80
	add_theme_constant_override("separation", 4)
	picker.custom_minimum_size = Vector2(64, 36)
	picker.edit_alpha = false
	picker.color_changed.connect(func(c: Color): data.set_color(key, c))
	add_child(picker)
	for c in swatches:
		var b := Button.new()
		b.custom_minimum_size = Vector2(26, 26)
		var sb := StyleBoxFlat.new()
		sb.bg_color = c
		sb.set_corner_radius_all(13)
		for st in ["normal", "hover", "pressed", "focus"]:
			b.add_theme_stylebox_override(st, sb)
		b.pressed.connect(func():
			data.set_color(key, c)
			picker.color = c)
		add_child(b)


func _refresh() -> void:
	picker.color = data.get_color(key)
