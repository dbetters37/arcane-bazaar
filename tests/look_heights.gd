extends SceneTree

# Lines up the shaman and every villager model at their in-game sizes, prints each head height
# and saves /tmp/heights.png.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var world = load("res://scripts/presentation/world.gd").new()
	var stage := Node3D.new()
	root.add_child(stage)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 30, 0)
	stage.add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.55, 0.6, 0.66)
	env.environment.ambient_light_color = Color(1, 1, 1)
	env.environment.ambient_light_energy = 0.6
	stage.add_child(env)
	var paths: Array = ["res://assets/impact/characters/shaman.glb"] + Array(world.VILLAGERS)
	var holders: Array = []
	for i in paths.size():
		var holder := Node3D.new()
		holder.position = Vector3(float(i) * 0.9, 0, 0)
		stage.add_child(holder)
		var h: float = 1.7 if i == 0 else 1.65
		var head: float = world.HEAD_HEIGHT if i == 0 else world.villager_head(str(paths[i]))
		if OS.get_environment("HEIGHTS_RAW") != "":
			head = 0.0
		world._attach_glb(holder, str(paths[i]), h, "Idle", false, Vector3.ZERO, head)
		holders.append(holder)
	for f in 20:
		await process_frame
	var cam := Camera3D.new()
	stage.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.size = 2.4
	cam.current = true
	for i in paths.size():
		for j in holders.size():
			(holders[j] as Node3D).visible = j == i
		var holder: Node3D = holders[i]
		cam.position = holder.position + Vector3(0, 1.2, 6.0)
		cam.look_at(holder.position + Vector3(0, 1.2, 0), Vector3.UP)
		for f in 3:
			await process_frame
		RenderingServer.force_draw()
		var img := root.get_viewport().get_texture().get_image()
		var bg := img.get_pixel(2, 2)
		var top_row := -1
		for y in img.get_height():
			for x in range(0, img.get_width(), 2):
				var px := img.get_pixel(x, y)
				if absf(px.r - bg.r) + absf(px.g - bg.g) + absf(px.b - bg.b) > 0.08:
					top_row = y
					break
			if top_row >= 0:
				break
		var top_m := 1.2 + (float(img.get_height()) * 0.5 - float(top_row)) * 2.4 / float(img.get_height())
		print("HEIGHT %-16s top %.2f head %.2f" % [str(paths[i]).get_file().get_basename(), top_m, _head_y(holder)])
	for j in holders.size():
		(holders[j] as Node3D).visible = true
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.size = float(paths.size()) * 0.9 + 0.4
	var mid := float(paths.size() - 1) * 0.45
	cam.position = Vector3(mid, 1.0, 9.5)
	cam.look_at(Vector3(mid, 1.0, 0), Vector3.UP)
	var line := MeshInstance3D.new()
	var bar := BoxMesh.new()
	bar.size = Vector3(float(paths.size()) * 0.9 + 0.6, 0.015, 0.015)
	line.mesh = bar
	line.position = Vector3(mid, 1.41, 0.4)
	stage.add_child(line)
	for f in 4:
		await process_frame
	RenderingServer.force_draw()
	root.get_viewport().get_texture().get_image().save_png("/tmp/heights_raw.png" if OS.get_environment("HEIGHTS_RAW") != "" else "/tmp/heights.png")
	quit(0)

func _box_top(holder: Node3D) -> float:
	var top := -1e9
	for mi in holder.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		var box: AABB = m.global_transform * m.get_aabb()
		top = maxf(top, box.end.y)
	return top

func _head_y(holder: Node3D) -> float:
	for sk in holder.find_children("*", "Skeleton3D", true, false):
		var skel: Skeleton3D = sk
		for b in skel.get_bone_count():
			if skel.get_bone_name(b).to_lower().contains("head") and not skel.get_bone_name(b).to_lower().contains("end"):
				return (skel.global_transform * skel.get_bone_global_pose(b)).origin.y
	return -1.0
