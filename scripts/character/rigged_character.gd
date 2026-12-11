@abstract
class_name RiggedCharacter
extends CharacterBase
## A character made from a rigged glTF model. Shape sliders scale bones; colors tint body
## regions through a shader. Subclasses name the model, the bone regions and the bone sizes.
##
## Bone sizes are given per bone as Vector3(width, length, thickness) multipliers (1 = as modelled).
## Each bone's own scale is kept out of its children, so a thick upper arm does not make a thick hand.

const SHADER := preload("res://shaders/region_tint.gdshader")
## Body regions baked from bone weights; clothing styles map each one to a color slot.
const BODY_REGIONS: Array[StringName] = [&"bare", &"torso", &"upper_arm", &"forearm", &"hips", &"thigh", &"calf", &"foot"]
## The texture's own skin tone, which region colors replace.
const BASE_TONE := Vector3(0.97, 0.93, 0.84)
## Color slots the body shader can paint, in shader order.
const BODY_SLOTS: Array[StringName] = [&"skin", &"top", &"bottom", &"shoes"]
## Outfit slots are layered in this order (boots go over pants).
const OUTFIT_ORDER: Array[StringName] = [&"top", &"bottom", &"shoes"]

var model: Node3D
var skeleton: Skeleton3D
var mesh_instance: MeshInstance3D
var _mat := ShaderMaterial.new()
## Per bone: local axis indices for [width, length, thickness].
var _axes: Array[Vector3i] = []
var _scale_now: Array[Vector3] = []
## Anchor name -> Node3D that follows a bone, with axes x right, y up, z forward.
var anchors: Dictionary[StringName, Node3D] = {}
## Anchor name -> the anchored body part's size box, in that anchor's frame.
var anchor_boxes: Dictionary[StringName, AABB] = {}
var _outfit: Dictionary[StringName, OutfitPiece] = {}
var _props: Dictionary[StringName, Node3D] = {}
## Color slot -> materials of props painted with it.
var _prop_mats: Dictionary[StringName, Array] = {}


@abstract func _model_path() -> String


## Bone name -> body region (one of BODY_REGIONS). Unlisted bones inherit their parent's.
@abstract func _bone_regions() -> Dictionary


## Bone name -> Vector3(width, length, thickness) from current data.
@abstract func _bone_sizes() -> Dictionary


## PoseData joint -> bone name.
@abstract func _joint_bones() -> Dictionary


## Anchor name -> [bone that props (hair, hats, backpacks) attach to, bones whose vertices
## measure the anchor's box...]. With only the first bone, it measures itself.
func _anchor_bones() -> Dictionary:
	return {}


## Bones that can touch the ground; the lowest one is kept on it.
func _ground_bones() -> Array:
	return ["L_Foot", "R_Foot"]


## Model height in meters at height 1.0.
func _model_height() -> float:
	return 1.75


func is_built() -> bool:
	return skeleton != null


func joint_names() -> PackedStringArray:
	var out := PackedStringArray()
	for i in skeleton.get_bone_count():
		out.append(skeleton.get_bone_name(i))
	return out


func bone_index(bone: String) -> int:
	return skeleton.find_bone(bone)


func _build() -> void:
	model = (load(_model_path()) as PackedScene).instantiate()
	add_child(model)
	skeleton = model.find_children("*", "Skeleton3D", true, false)[0]
	mesh_instance = skeleton.find_children("*", "MeshInstance3D", true, false)[0]
	_face_forward()
	var aabb := mesh_instance.get_aabb()
	model.scale = Vector3.ONE * (_model_height() / aabb.size.y)
	_find_axes()
	_bake_regions()
	_build_anchors()


## Turn the model so it faces +Z (its left hand toward +X).
func _face_forward() -> void:
	var l := skeleton.find_bone("L_Hand")
	if l < 0:
		return
	var left := skeleton.get_bone_global_rest(l).origin
	left.y = 0
	model.rotation.y = atan2(left.z, left.x)


func _find_axes() -> void:
	# The model may have been turned; compare in the skeleton's own frame.
	var rest_right := model.basis.orthonormalized().inverse() * Vector3.RIGHT
	for i in skeleton.get_bone_count():
		var b := skeleton.get_bone_global_rest(i).basis.orthonormalized()
		var axes := [b.x, b.y, b.z]
		var w := 0 if absf(axes[0].dot(rest_right)) >= absf(axes[2].dot(rest_right)) else 2
		var t := 2 if w == 0 else 0
		_axes.append(Vector3i(w, 1, t))
		_scale_now.append(Vector3.ONE)


func _bake_regions() -> void:
	var src := mesh_instance.mesh as ArrayMesh
	var skin := mesh_instance.skin
	var regions := _bone_regions()
	# Region per skeleton bone, inherited down the tree.
	var bone_region := PackedInt32Array()
	bone_region.resize(skeleton.get_bone_count())
	for i in skeleton.get_bone_count():
		var n := skeleton.get_bone_name(i)
		var p := skeleton.get_bone_parent(i)
		if regions.has(n):
			bone_region[i] = BODY_REGIONS.find(regions[n])
		else:
			bone_region[i] = bone_region[p] if p >= 0 else 0
	var bind_region := PackedInt32Array()
	for b in skin.get_bind_count():
		var bi := skin.get_bind_bone(b)
		if bi < 0:
			bi = skeleton.find_bone(skin.get_bind_name(b))
		bind_region.append(bone_region[maxi(bi, 0)])
	var out := ArrayMesh.new()
	for s in src.get_surface_count():
		var arr := src.surface_get_arrays(s)
		var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var vcount: int = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var per := bones.size() / vcount
		var colors := PackedColorArray()
		colors.resize(vcount)
		var extra := PackedFloat32Array()
		extra.resize(vcount * 4)
		for v in vcount:
			var c := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
			for k in per:
				c[bind_region[bones[v * per + k]]] += weights[v * per + k]
			colors[v] = Color(c[0], c[1], c[2], c[3])
			for k in 4:
				extra[v * 4 + k] = c[4 + k]
		arr[Mesh.ARRAY_COLOR] = colors
		arr[Mesh.ARRAY_CUSTOM0] = extra
		var flags := Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		if per == 8:
			flags |= Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		out.add_surface_from_arrays(src.surface_get_primitive_type(s), arr, [], {}, flags)
		var std := src.surface_get_material(s) as StandardMaterial3D
		if std and s == 0:
			_mat.shader = SHADER
			_mat.set_shader_parameter("base_tone", BASE_TONE)
			_mat.set_shader_parameter("edge_sharpness", 3.0)
			_mat.set_shader_parameter("albedo_tex", std.albedo_texture)
			if std.normal_enabled and std.normal_texture:
				_mat.set_shader_parameter("normal_tex", std.normal_texture)
				_mat.set_shader_parameter("use_normal", true)
	mesh_instance.mesh = out
	mesh_instance.material_override = _mat


## One anchor per _anchor_bones entry. Its frame faces like the character, and its box is
## measured from the vertices that mostly follow that bone.
func _build_anchors() -> void:
	var face := model.basis.orthonormalized().inverse()
	var arr := (mesh_instance.mesh as ArrayMesh).surface_get_arrays(0)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
	var per := bones.size() / verts.size()
	var skin := mesh_instance.skin
	var ab := _anchor_bones()
	for name in ab:
		var spec: Array = ab[name]
		var bone_name: String = spec[0]
		var measure: Array = spec.slice(1) if spec.size() > 1 else [bone_name]
		var bi := skeleton.find_bone(bone_name)
		var binds := []
		for b in skin.get_bind_count():
			var bb := skin.get_bind_bone(b)
			var bn := skeleton.get_bone_name(bb) if bb >= 0 else String(skin.get_bind_name(b))
			if measure.has(bn):
				binds.append(b)
		var rest := skeleton.get_bone_global_rest(bi)
		var frame := Transform3D(face, rest.origin)
		var inv := frame.affine_inverse()
		var box := AABB()
		var first := true
		for v in verts.size():
			var w := 0.0
			for k in per:
				if binds.has(bones[v * per + k]):
					w += weights[v * per + k]
			if w < 0.5:
				continue
			var p := inv * verts[v]
			if first:
				box = AABB(p, Vector3.ZERO)
				first = false
			else:
				box = box.expand(p)
		var att := BoneAttachment3D.new()
		att.name = "Anchor_" + String(name)
		att.bone_name = bone_name
		skeleton.add_child(att)
		var node := Node3D.new()
		node.name = String(name)
		node.transform = rest.affine_inverse() * frame
		att.add_child(node)
		anchors[name] = node
		anchor_boxes[name] = box


func set_outfit(slot: StringName, piece: OutfitPiece) -> void:
	_outfit[slot] = piece
	var map := PackedInt32Array()
	map.resize(BODY_REGIONS.size())
	map.fill(0)
	for s in OUTFIT_ORDER:
		if _outfit.has(s):
			for r in _outfit[s].covers:
				map[BODY_REGIONS.find(r)] = BODY_SLOTS.find(s)
	_mat.set_shader_parameter("region_slot", map)


## Which color slot paints a body region right now.
func region_color_slot(region: StringName) -> StringName:
	var map: PackedInt32Array = _mat.get_shader_parameter("region_slot")
	return BODY_SLOTS[map[BODY_REGIONS.find(region)]]


func set_prop(slot: StringName, piece: PropPiece) -> void:
	if _props.has(slot):
		var old := _props[slot]
		for c in _prop_mats:
			_prop_mats[c] = _prop_mats[c].filter(func(m): return is_instance_valid(m) and not old.is_ancestor_of(m))
		old.queue_free()
		_props.erase(slot)
	if piece.shapes.is_empty() or not anchors.has(piece.anchor):
		return
	var node := piece.build(anchor_boxes[piece.anchor], _paint_prop)
	anchors[piece.anchor].add_child(node)
	_props[slot] = node


func get_prop(slot: StringName) -> Node3D:
	return _props.get(slot)


func _paint_prop(mi: MeshInstance3D, color) -> void:
	var m := StandardMaterial3D.new()
	m.roughness = 0.6
	m.rim_enabled = true
	m.rim = 0.2
	mi.material_override = m
	if color is Color:
		m.albedo_color = color
		m.metallic = 0.6 if color.r > 0.9 and color.b < 0.4 else 0.0
		return
	m.albedo_color = data.get_color(color) if data else Color.WHITE
	if not _prop_mats.has(color):
		_prop_mats[color] = []
	_prop_mats[color].append(mi)


func _apply_piece(slot: StringName, id: StringName) -> void:
	var piece := PieceCatalog.find(slot, id)
	if piece:
		piece.apply(self, slot)


func _apply_joint(joint: StringName, facing: Vector3) -> void:
	var i := skeleton.find_bone(_joint_bones().get(joint, ""))
	if i < 0:
		return
	var p := skeleton.get_bone_parent(i)
	var pg := skeleton.get_bone_global_rest(p).basis.orthonormalized() if p >= 0 else Basis()
	var rest := skeleton.get_bone_rest(i).basis.orthonormalized()
	# Rotation in the facing frame -> the skeleton's frame -> this bone's parent frame.
	var face := model.basis.orthonormalized()
	var rg := face.inverse() * Basis.from_euler(facing * (PI / 180.0)) * face
	var local := pg.inverse() * rg * pg * rest
	skeleton.set_bone_pose_rotation(i, local.get_rotation_quaternion())


## A static mesh of the body as posed now, with the region colors baked into vertex colors
## over the model's texture (for export).
func baked_body_mesh() -> ArrayMesh:
	var src := (mesh_instance.mesh as ArrayMesh).surface_get_arrays(0)
	var arr := _skin_on_cpu(src)
	var ra: PackedColorArray = src[Mesh.ARRAY_COLOR]
	var rb: PackedFloat32Array = src[Mesh.ARRAY_CUSTOM0]
	var map: PackedInt32Array = _mat.get_shader_parameter("region_slot")
	var base: Vector3 = _mat.get_shader_parameter("base_tone")
	var sharp: float = _mat.get_shader_parameter("edge_sharpness")
	var slot_cols: Array[Color] = []
	for slot in BODY_SLOTS:
		slot_cols.append(get_color(slot))
	var cols := PackedColorArray()
	cols.resize(ra.size())
	for v in ra.size():
		var w := [ra[v].r, ra[v].g, ra[v].b, ra[v].a, rb[v * 4], rb[v * 4 + 1], rb[v * 4 + 2], rb[v * 4 + 3]]
		var c := Color(0, 0, 0)
		var total := 0.0
		for k in 8:
			var wk := pow(maxf(w[k], 0.0), sharp)
			total += wk
			var sc := slot_cols[map[k]]
			c.r += sc.r * wk
			c.g += sc.g * wk
			c.b += sc.b * wk
		total = maxf(total, 1e-4)
		# glTF stores vertex colors linear.
		cols[v] = Color(minf(c.r / total / base.x, 1.0), minf(c.g / total / base.y, 1.0), minf(c.b / total / base.z, 1.0)).srgb_to_linear()
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	for k in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_INDEX]:
		out[k] = arr[k]
	out[Mesh.ARRAY_COLOR] = cols
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
	var m := StandardMaterial3D.new()
	m.albedo_texture = _mat.get_shader_parameter("albedo_tex")
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.7
	mesh.surface_set_material(0, m)
	return mesh


## The surface arrays with every vertex moved to its current skinned position (no GPU needed).
func _skin_on_cpu(src: Array) -> Array:
	var skin := mesh_instance.skin
	var xf: Array[Transform3D] = []
	for b in skin.get_bind_count():
		var bi := skin.get_bind_bone(b)
		if bi < 0:
			bi = skeleton.find_bone(skin.get_bind_name(b))
		xf.append(skeleton.get_bone_global_pose(bi) * skin.get_bind_pose(b))
	var verts: PackedVector3Array = src[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = src[Mesh.ARRAY_NORMAL]
	var bones: PackedInt32Array = src[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = src[Mesh.ARRAY_WEIGHTS]
	var per := bones.size() / verts.size()
	var out_v := PackedVector3Array()
	var out_n := PackedVector3Array()
	out_v.resize(verts.size())
	out_n.resize(verts.size())
	for v in verts.size():
		var p := Vector3.ZERO
		var n := Vector3.ZERO
		for k in per:
			var w := weights[v * per + k]
			if w <= 0.0:
				continue
			var t := xf[bones[v * per + k]]
			p += (t * verts[v]) * w
			n += (t.basis * normals[v]) * w
		out_v[v] = p
		out_n[v] = n.normalized()
	var arr := src.duplicate()
	arr[Mesh.ARRAY_VERTEX] = out_v
	arr[Mesh.ARRAY_NORMAL] = out_n
	arr[Mesh.ARRAY_TANGENT] = null
	return arr


func _after_pose() -> void:
	_keep_on_ground()


func joint_position(joint: StringName) -> Variant:
	var i := skeleton.find_bone(_joint_bones().get(joint, ""))
	if i < 0:
		return null
	return skeleton.global_transform * skeleton.get_bone_global_pose(i).origin


func _apply_shape() -> void:
	model.scale = Vector3.ONE * (_model_height() / mesh_instance.mesh.get_aabb().size.y) * data.get_param(&"height")
	var sizes := _bone_sizes()
	# Desired own scale per bone, in each bone's local axes.
	for i in skeleton.get_bone_count():
		var s: Vector3 = sizes.get(skeleton.get_bone_name(i), Vector3.ONE)
		var a := _axes[i]
		var local := Vector3.ONE
		local[a.x] = s.x
		local[a.y] = s.y
		local[a.z] = s.z
		_scale_now[i] = local
	for i in skeleton.get_bone_count():
		var p := skeleton.get_bone_parent(i)
		var comp := Vector3.ONE
		if p >= 0:
			# Undo the parent's own scale as seen in this bone's frame.
			var r := skeleton.get_bone_rest(i).basis.orthonormalized()
			var ps := _scale_now[p]
			for k in 3:
				var axis: Vector3 = r[k]
				comp[k] = axis.x * axis.x / ps.x + axis.y * axis.y / ps.y + axis.z * axis.z / ps.z
		skeleton.set_bone_pose_scale(i, _scale_now[i] * comp)
	_keep_on_ground()


func _keep_on_ground() -> void:
	var best := INF
	for n in _ground_bones():
		var g := skeleton.find_bone(n)
		if g < 0:
			continue
		var rest_y := skeleton.get_bone_global_rest(g).origin.y
		var now_y := skeleton.get_bone_global_pose(g).origin.y
		# Ankle height grows with the foot itself.
		best = minf(best, now_y - rest_y * _scale_now[g].y)
	if best < INF:
		model.position.y = -best * model.scale.y


func _apply_color(slot: StringName, c: Color) -> void:
	if BODY_SLOTS.has(slot):
		_mat.set_shader_parameter("col_" + String(slot), c)
	for mi in _prop_mats.get(slot, []):
		(mi.material_override as StandardMaterial3D).albedo_color = c


func get_color(slot: StringName) -> Color:
	if BODY_SLOTS.has(slot):
		return _mat.get_shader_parameter("col_" + String(slot))
	var list: Array = _prop_mats.get(slot, [])
	return (list[0].material_override as StandardMaterial3D).albedo_color if not list.is_empty() else Color.TRANSPARENT


## The bone's current scale in its own frame (what the sliders asked for).
func bone_size(bone: String) -> Vector3:
	return _scale_now[skeleton.find_bone(bone)]
