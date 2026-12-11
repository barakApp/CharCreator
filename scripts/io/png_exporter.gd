class_name PngExporter
extends Exporter
## A square picture of the character on a transparent background, seen from the current camera angle.

var size := 1024
## Set by the scene before exporting: where the picture is taken from.
var camera_transform := Transform3D(Basis(), Vector3(0, 1, 3))
var fov := 40.0
## Nodes to hide while the picture is taken (floor, markers).
var hide: Array[Node3D] = []


func _init() -> void:
	super("Picture", "png")


func write(ch: CharacterBase, path: String) -> Error:
	var vp := SubViewport.new()
	vp.size = Vector2i(size, size)
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.world_3d = ch.get_viewport().world_3d
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var cam := Camera3D.new()
	cam.fov = fov
	vp.add_child(cam)
	ch.add_child(vp)
	cam.global_transform = camera_transform
	cam.current = true
	var shown := []
	for n in hide:
		shown.append(n.visible)
		n.visible = false
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	for i in hide.size():
		hide[i].visible = shown[i]
	vp.queue_free()
	if img == null or img.is_empty():
		return ERR_CANT_CREATE
	return img.save_png(path)
