extends SceneTree

# Screenshots of an outdoor area (AREA env var, default meadow) plus a walkability
# probe: for a grid of points it reports where a standing shaman would overlap
# something that is not a placed piece, how far the floor under the shaman sits
# from the ground that is drawn, and whether the shaman can walk out to the hills.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	shop.shop_level = 30
	shop.start_day()
	var area := OS.get_environment("AREA")
	if area == "":
		area = "meadow"
	shop.view_area = area
	shop.player_pos = Vector3(-10, 0, -6)
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 8:
		await process_frame
	world.set_process(false)
	world._sync_area()
	world._sync_pieces()
	world._sync_vegetation()
	world._sync_actors(0.1)
	for i in 4:
		await process_frame
	await physics_frame
	await physics_frame
	var space: PhysicsDirectSpaceState3D = world.get_world_3d().direct_space_state
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.5
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = cap
	query.exclude = [world.player.get_rid()]
	var blocked := {}
	var total := 0
	var bad := 0
	var worst_gap := 0.0
	var half := int(float(shop.bounds[area]["max"].x)) - 2
	for gz in range(-half, half + 1, 2):
		for gx in range(-half, half + 1, 2):
			total += 1
			var drawn: float = world._height(area, float(gx), float(gz))
			var ray := PhysicsRayQueryParameters3D.create(Vector3(gx, 30, gz), Vector3(gx, -30, gz))
			ray.exclude = [world.player.get_rid()]
			var hit := space.intersect_ray(ray)
			var floor_y := -99.0
			if not hit.is_empty():
				floor_y = (hit["position"] as Vector3).y
			var on_piece := not hit.is_empty() and str((hit["collider"] as Node).get_path()).contains("/piece_")
			var gap := 0.0 if on_piece else floor_y - drawn
			worst_gap = maxf(worst_gap, absf(gap))
			query.transform = Transform3D(Basis.IDENTITY, Vector3(gx, drawn + 0.95, gz))
			var hits := space.intersect_shape(query, 8)
			var names: Array = []
			for h in hits:
				var body: Object = h["collider"]
				var path := str((body as Node).get_path()) if body is Node else str(body)
				blocked[path] = int(blocked.get(path, 0)) + 1
				if not path.contains("/piece_"):
					names.append(path.replace("/root/", ""))
			if absf(gap) > 0.25 or not names.is_empty():
				bad += 1
	print("MEADOW_PROBE points=", total, " bad=", bad, " worst_floor_gap=", snappedf(worst_gap, 0.01))
	for path in blocked.keys():
		var kind := ""
		for part in str(path).split("/"):
			if part.begins_with("piece_"):
				kind = str(shop.get_piece(part.substr(6)).get("kind", "?"))
		print("  blocker ", blocked[path], "x ", path, " ", kind)
	var body: CharacterBody3D = world.player
	var stuck := 0
	for k in 8:
		var a := float(k) / 8.0 * TAU + 0.2
		var dir := Vector3(cos(a), 0, sin(a))
		body.global_position = Vector3(-2, 0.1, -2)
		var vy := 0.0
		for f in 380:
			if body.is_on_floor():
				vy = 0.0
			else:
				vy -= 16.0 * (1.0 / 60.0)
			body.velocity = dir * 5.0 + Vector3(0, vy, 0)
			body.move_and_slide()
			await physics_frame
		var p := body.global_position
		var reach := Vector2(p.x + 2, p.z + 2).length()
		var ground: float = world._height(area, p.x, p.z)
		var ok := reach > float(half) * 0.8 and absf(p.y + 0.15 - ground) < 0.3
		if not ok:
			stuck += 1
		print("  walk dir ", k, " reach=", snappedf(reach, 0.1), " y=", snappedf(p.y, 0.01), " ground=", snappedf(ground, 0.01), "" if ok else "  STUCK")
	print("MEADOW_WALK stuck=", stuck)
	if bad == 0 and stuck == 0:
		print("MEADOW_OK ", area)
	world.cam.current = true
	world.cam.far = 160.0
	var shots := [
		["over", Vector3(0, 38, -34), Vector3(0, 0, 0)],
		["gate", Vector3(-4, 3.0, -16), Vector3(-6, 0.5, -4)],
		["field", Vector3(8, 2.5, 10), Vector3(-6, 0.5, -6)],
		["edge", Vector3(-20, 2.5, 18), Vector3(0, 0.5, 0)],
	]
	for row in shots:
		world.cam.global_position = row[1]
		world.cam.look_at(row[2], Vector3.UP)
		await _shot("/tmp/%s_%s.png" % [area, row[0]])
	quit(0)

func _shot(path: String) -> void:
	for i in 3:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(path)
	print("SHOT ", path)
