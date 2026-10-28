extends SceneTree

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var result: String = str(game.session.new_game("kitsune"))
	if result != "ok":
		print("LOOK_FAIL new game ", result)
		quit(1)
		return
	game.session.light_on = true
	game.session.day_running = true
	game.session.spawn_test_customer()
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 12:
		await process_frame
	_report(world, "shop")
	await _shot(world, "/tmp/look_shop.png")
	world.set_process(false)
	world.set_physics_process(false)
	world.cam.global_position = world.player.global_position + Vector3(2.4, 1.55, 2.6)
	world.cam.look_at(world.player.global_position + Vector3(0, 1.05, 0), Vector3.UP)
	await _shot(world, "/tmp/look_avatar.png")
	world.set_process(true)
	world.set_physics_process(true)
	game.session.travel_to("meadow")
	for i in 8:
		await process_frame
	_report(world, "meadow")
	await _shot(world, "/tmp/look_meadow.png")
	world.set_process(false)
	world.set_physics_process(false)
	world.cam.global_position = world.player.global_position + Vector3(-2.6, 1.35, -2.2)
	world.cam.look_at(world.player.global_position + Vector3(0, 1.05, 0), Vector3.UP)
	await _shot(world, "/tmp/look_player.png")
	print("LOOK_DONE")
	quit(0)

func _report(world, area: String) -> void:
	var player: Node3D = world.player
	var model := player.get_node_or_null("model")
	print("AREA ", area, " player ", player.global_position, " model ", model)
	if model is Node3D:
		var m3 := model as Node3D
		print("  model scale ", m3.scale, " pos ", m3.position, " visible ", m3.visible)
		var box: Dictionary = world._aabb_under(m3, m3.global_transform)
		print("  model aabb found ", box["found"], " box ", box["box"] if box["found"] else "")
	var counts := {"missing": 0, "textured": 0, "bare": 0}
	_walk(world, counts)
	print("  meshes textured ", counts["textured"], " missing_albedo ", counts["missing"], " no_material ", counts["bare"])
	_scales(world)

func _scales(node: Node) -> void:
	if node is Node3D and str(node.name) == "model":
		var n3 := node as Node3D
		if n3.scale.y > 4.0 or n3.scale.y < 0.05:
			print("  OVERSCALE ", _path(n3), " ", n3.scale)
	for child in node.get_children():
		_scales(child)

func _walk(node: Node, counts: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.visible and mi.mesh != null:
			for s in mi.mesh.get_surface_count():
				var mat: Material = mi.get_active_material(s)
				var over: Material = mi.get_surface_override_material(s)
				if over != null:
					mat = over
				if mi.material_override != null:
					mat = mi.material_override
				if mat == null:
					counts["bare"] = int(counts["bare"]) + 1
					print("  BARE ", _path(mi), " surf ", s)
				elif mat is StandardMaterial3D and (mat as StandardMaterial3D).albedo_texture == null:
					counts["missing"] = int(counts["missing"]) + 1
					print("  FLAT ", _path(mi), " ", (mat as StandardMaterial3D).resource_name, " color ", (mat as StandardMaterial3D).albedo_color)
				else:
					counts["textured"] = int(counts["textured"]) + 1
	for child in node.get_children():
		_walk(child, counts)

func _path(node: Node) -> String:
	var parts := PackedStringArray()
	var cur: Node = node
	while cur != null and not (cur is Window):
		parts.insert(0, str(cur.name))
		cur = cur.get_parent()
	return "/".join(parts)

func _shot(world, path: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_viewport().get_texture().get_image()
	if img == null:
		print("SHOT_FAIL null ", path)
		return
	var err := img.save_png(path)
	print("SHOT ", path, " ", img.get_width(), "x", img.get_height(), " err ", err)
