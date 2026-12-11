class_name PosePanel
extends VBoxContainer
## The Pose tab: pick a joint (list, arrows or tap on the body), turn it on three axes,
## mirror to the other side, or load a preset pose. Writes to PoseData only.

signal joint_selected(joint: StringName)

var pose: PoseData
var joint: StringName = &"head"
var mirror := CheckBox.new()
var picker := OptionButton.new()
var _ids: Array[StringName] = []
var _sliders: Array[HSlider] = []
var _labels: Array[Label] = []
var _values: Array[Label] = []


func setup(p: PoseData) -> void:
	pose = p
	add_theme_constant_override("separation", 6)
	var hint := Label.new()
	hint.text = "Tap a body part or pick a joint."
	hint.add_theme_font_size_override("font_size", 14)
	hint.modulate = Color(1, 1, 1, 0.7)
	add_child(hint)

	var row := HBoxContainer.new()
	add_child(row)
	for j in PoseData.JOINTS:
		_ids.append(j)
		picker.add_item(PoseData.JOINTS[j][0])
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	picker.custom_minimum_size.y = 40
	picker.item_selected.connect(func(i: int): select(_ids[i]))
	_small_button(row, "<", func(): select(_ids[wrapi(_ids.find(joint) - 1, 0, _ids.size())]))
	row.add_child(picker)
	_small_button(row, ">", func(): select(_ids[wrapi(_ids.find(joint) + 1, 0, _ids.size())]))

	for k in 3:
		var r := HBoxContainer.new()
		add_child(r)
		var l := Label.new()
		l.custom_minimum_size.x = 80
		l.add_theme_font_size_override("font_size", 15)
		r.add_child(l)
		var s := HSlider.new()
		s.min_value = -PoseData.LIMIT
		s.max_value = PoseData.LIMIT
		s.step = 1
		s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s.custom_minimum_size.y = 32
		s.value_changed.connect(_on_slider.bind(k))
		r.add_child(s)
		var v := Label.new()
		v.custom_minimum_size.x = 50
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		v.add_theme_font_size_override("font_size", 14)
		r.add_child(v)
		_labels.append(l)
		_sliders.append(s)
		_values.append(v)

	var tools := HBoxContainer.new()
	add_child(tools)
	mirror.text = "Mirror left/right"
	mirror.button_pressed = true
	mirror.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tools.add_child(mirror)
	_small_button(tools, "Zero joint", func(): _write(Vector3.ZERO))

	var title := Label.new()
	title.text = "Poses"
	title.add_theme_font_size_override("font_size", 16)
	add_child(title)
	var grid := GridContainer.new()
	grid.columns = 3
	add_child(grid)
	for name in PoseData.PRESETS:
		var b := Button.new()
		b.text = name
		b.custom_minimum_size = Vector2(0, 40)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(pose.apply_preset.bind(name))
		grid.add_child(b)

	pose.pose_reset.connect(_refresh)
	pose.joint_changed.connect(func(j, _v): if j == joint: _refresh())
	select(joint)


func select(j: StringName) -> void:
	joint = j
	picker.select(_ids.find(j))
	var names := PoseData.axis_labels(j)
	for k in 3:
		_labels[k].text = names[k]
	_refresh()
	joint_selected.emit(j)


func _on_slider(value: float, axis: int) -> void:
	var v := pose.get_joint(joint)
	v[axis] = value
	_write(v)


func _write(v: Vector3) -> void:
	pose.set_joint(joint, v)
	var other := PoseData.mirror_of(joint)
	if mirror.button_pressed and other != &"":
		pose.set_joint(other, v)
	_refresh()


func _refresh() -> void:
	var v := pose.get_joint(joint)
	for k in 3:
		_sliders[k].set_value_no_signal(v[k])
		_values[k].text = "%d°" % roundi(v[k])


func _small_button(parent: Control, text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(40, 40)
	b.pressed.connect(cb)
	parent.add_child(b)
