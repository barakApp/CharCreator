class_name EditorPanel
extends PanelContainer
## Right-hand editor: one tab per body group plus Style, Colors, Pose and Save tabs, and Reset / Random buttons.

var data: CharacterData
var tabs := TabContainer.new()
var pose_panel := PosePanel.new()
var save_panel := SavePanel.new()


func setup(d: CharacterData, pose: PoseData, store: CharacterStore, ch: CharacterBase, exporters: Array[Exporter]) -> void:
	data = d
	custom_minimum_size.x = 430
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.11, 0.14, 0.92)
	sb.set_content_margin_all(12)
	add_theme_stylebox_override("panel", sb)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	add_child(col)

	var title := Label.new()
	title.text = "Character Creator"
	title.add_theme_font_size_override("font_size", 22)
	col.add_child(title)

	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(tabs)
	for g in CharacterData.groups():
		var box := _tab(g)
		for k in CharacterData.PARAMS:
			if CharacterData.PARAMS[k][0] == g:
				var row := SliderRow.new()
				row.bind(data, k, CharacterData.PARAMS[k][1])
				box.add_child(row)
	var sbox := _tab("Style")
	for slot in PieceCatalog.SLOTS:
		var row := OptionRow.new()
		row.bind(data, slot, PieceCatalog.SLOTS[slot][0])
		sbox.add_child(row)
	var cbox := _tab("Colors")
	for s in CharacterData.COLORS:
		var row := ColorRow.new()
		if s == &"skin":
			row.swatches = CharacterData.SKIN_TONES
		row.bind(data, s, CharacterData.COLORS[s][0])
		cbox.add_child(row)

	var pscroll := _tab("Pose")
	pose_panel.setup(pose)
	pose_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pscroll.add_child(pose_panel)

	var save_scroll := _tab("Save")
	save_panel.setup(store, ch, exporters)
	save_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save_scroll.add_child(save_panel)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	col.add_child(buttons)
	_button(buttons, "Reset", data.reset)
	_button(buttons, "Random", func(): data.randomize_all())


func _tab(title: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = title
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 6)
	scroll.add_child(box)
	return box


func is_pose_tab() -> bool:
	return tabs.get_current_tab_control().name == "Pose"


func _button(parent: Control, text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(120, 44)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.pressed.connect(cb)
	parent.add_child(b)
