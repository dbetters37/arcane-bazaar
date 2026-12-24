extends SceneTree

## Draws the small picture of every spirit shown when choosing one, into
## assets/portraits. Run on a machine with a display after changing a model:
##   godot --path . -s res://tools/portraits.gd

const SIZE := 256
const OUT := "res://assets/portraits/"

func _initialize() -> void:
	_run()

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var roster: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/spirits.json"))
	for row in roster["spirits"]:
		await _draw(str(row["id"]))
	quit()

func _draw(id: String) -> void:
	var packed := load("res://assets/spirits/%s.glb" % id) as PackedScene
	if packed == null:
		return
	var vp := SubViewport.new()
	vp.size = Vector2i(SIZE * 2, SIZE * 2)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var we := WorldEnvironment.new()
	var look := Environment.new()
	look.background_mode = Environment.BG_CLEAR_COLOR
	look.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	look.ambient_light_color = Color(0.8, 0.8, 0.84)
	look.ambient_light_energy = 1.0
	we.environment = look
	vp.add_child(we)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-38, 28, 0)
	light.light_energy = 1.2
	vp.add_child(light)
	var model := packed.instantiate() as Node3D
	vp.add_child(model)
	var anim := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim != null:
		for clip in anim.get_animation_list():
			if str(clip).to_lower().contains("idle"):
				anim.play(clip)
				break
	var cam := Camera3D.new()
	cam.fov = 28.0
	vp.add_child(cam)
	var box := _bounds(model)
	var center := box.get_center()
	var reach := maxf(box.size.y, maxf(box.size.x, box.size.z)) * 0.56
	var dist := reach / tan(deg_to_rad(cam.fov * 0.5)) + box.size.z * 0.5
	cam.look_at_from_position(center + Vector3(0.45, 0.22, 1.0).normalized() * dist, center, Vector3.UP)
	cam.current = true
	for i in 12:
		await process_frame
	var img := vp.get_texture().get_image()
	var used := img.get_used_rect()
	if used.size.x > 8 and used.size.y > 8:
		var side := int(maxi(used.size.x, used.size.y) * 1.06)
		var square := Image.create(side, side, false, img.get_format())
		square.blit_rect(img, used, (Vector2i(side, side) - used.size) / 2)
		img = square
	img.resize(SIZE, SIZE, Image.INTERPOLATE_LANCZOS)
	img.save_webp(ProjectSettings.globalize_path(OUT + id + ".webp"), true, 0.9)
	print(id, " ", used)
	vp.queue_free()
	await process_frame

func _bounds(node: Node) -> AABB:
	var out := AABB()
	var first := true
	for mesh in node.find_children("*", "MeshInstance3D", true, false):
		var inst := mesh as MeshInstance3D
		var here := inst.global_transform * inst.get_aabb()
		out = here if first else out.merge(here)
		first = false
	return out
