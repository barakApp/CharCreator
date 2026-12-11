extends TestCase
## Stage 2: style pieces (clothing styles and props) swap through data events.

var data: CharacterData
var ch: SkinnyEggCharacter


func before_each() -> void:
	data = CharacterData.new()
	ch = SkinnyEggCharacter.new()
	add_child(ch)
	ch.bind(data)


func test_catalog_defaults_exist() -> void:
	for slot in PieceCatalog.SLOTS:
		assert_not_null(PieceCatalog.find(slot, PieceCatalog.SLOTS[slot][1]), "default for " + slot)
		assert_true(PieceCatalog.options(slot).size() >= 3, "choices for " + slot)


func test_set_piece_emits_once_and_rejects_unknown() -> void:
	var got := []
	data.piece_changed.connect(func(s, id): got.append(id))
	data.set_piece(&"hat", &"cap")
	data.set_piece(&"hat", &"cap")
	data.set_piece(&"hat", &"nope")
	assert_eq(got, [&"cap"], "one event")
	assert_eq(data.get_piece(&"hat"), &"cap", "unknown ignored")


func test_top_style_changes_sleeve_color() -> void:
	data.set_piece(&"top", &"tank")
	assert_eq(ch.region_color_slot(&"upper_arm"), &"skin", "tank: bare arms")
	data.set_piece(&"top", &"long")
	assert_eq(ch.region_color_slot(&"forearm"), &"top", "long sleeves")
	assert_eq(ch.region_color_slot(&"bare"), &"skin", "hands and head stay skin")


func test_boots_cover_pants_on_calf() -> void:
	data.set_piece(&"bottom", &"pants")
	data.set_piece(&"shoes", &"boots")
	assert_eq(ch.region_color_slot(&"calf"), &"shoes", "boots on top")
	data.set_piece(&"shoes", &"none")
	assert_eq(ch.region_color_slot(&"calf"), &"bottom", "pants back")
	assert_eq(ch.region_color_slot(&"foot"), &"skin", "barefoot")


func test_every_prop_builds_on_its_anchor() -> void:
	for slot in PieceCatalog.SLOTS:
		for p in PieceCatalog.options(slot):
			if p is PropPiece:
				data.set_piece(slot, p.id)
				if p.shapes.is_empty():
					assert_true(ch.get_prop(slot) == null, "%s/%s empty" % [slot, p.id])
				else:
					var n := ch.get_prop(slot)
					assert_not_null(n, "%s/%s built" % [slot, p.id])
					if n:
						assert_eq(n.get_child_count(), p.shapes.size(), "%s/%s shapes" % [slot, p.id])
						assert_true(ch.anchors[p.anchor].is_ancestor_of(n), "%s/%s on anchor" % [slot, p.id])


func test_swapping_prop_replaces_old_one() -> void:
	data.set_piece(&"hair", &"afro")
	var first := ch.get_prop(&"hair")
	data.set_piece(&"hair", &"mohawk")
	assert_true(first.is_queued_for_deletion(), "old hair freed")
	assert_eq(String(ch.get_prop(&"hair").name), "mohawk", "new hair")
	data.set_piece(&"hair", &"none")
	assert_true(ch.get_prop(&"hair") == null, "bald")


func test_hair_color_event_paints_hair_props() -> void:
	data.set_piece(&"hair", &"ponytail")
	data.set_color(&"hair", Color.GREEN)
	assert_eq(ch.get_color(&"hair"), Color.GREEN, "hair recolored")
	data.set_piece(&"hair", &"buzz")
	assert_eq(ch.get_color(&"hair"), Color.GREEN, "new hair takes current color")


func test_head_anchor_box_is_head_sized() -> void:
	var b: AABB = ch.anchor_boxes[&"head"]
	assert_true(b.size.y > b.size.x and b.size.x > 0.05, "egg head taller than wide: %s" % b)
	assert_almost(b.get_center().x, 0.0, b.size.x * 0.1, "centered left/right")


func test_hat_sits_on_top_of_head() -> void:
	data.set_piece(&"hat", &"top_hat")
	var hat := ch.get_prop(&"hat")
	var head := ch.skeleton.global_transform * ch.skeleton.get_bone_global_pose(ch.bone_index("Head")).origin
	assert_true(hat.get_child(1).global_position.y > head.y + 0.1, "hat above head bone")


func test_head_size_scales_hat() -> void:
	data.set_piece(&"hat", &"cap")
	await get_tree().process_frame
	var before: float = ch.get_prop(&"hat").get_child(0).global_transform.basis.get_scale().length()
	data.set_param(&"head_size", 1.5)
	await get_tree().process_frame
	var after: float = ch.get_prop(&"hat").get_child(0).global_transform.basis.get_scale().length()
	assert_almost(after / before, 1.5, 0.05, "hat grows with head")


func test_pieces_round_trip_and_reset() -> void:
	data.set_piece(&"glasses", &"shades")
	data.set_piece(&"top", &"long")
	var copy := CharacterData.new()
	copy.from_dict(JSON.parse_string(JSON.stringify(data.to_dict())))
	assert_eq(copy.get_piece(&"glasses"), &"shades", "glasses saved")
	assert_eq(copy.get_piece(&"top"), &"long", "top saved")
	data.reset()
	assert_true(ch.get_prop(&"glasses") == null, "reset removes glasses")
	assert_eq(ch.region_color_slot(&"forearm"), &"skin", "reset top style")
