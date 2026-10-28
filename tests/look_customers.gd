extends SceneTree

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	game.session.new_game("kitsune")
	game.session.grant("loc:" + game.session.shelf_id, "wooden_charm", 8)
	game.session.start_day()
	var reg: Dictionary = game.session._first_kind("register")
	game.session.player_pos = reg["pos"]
	game.session.view_area = "shop"
	for i in 3:
		game.session.spawn_test_customer()
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	world.set_process(false)
	world.set_physics_process(false)
	for i in 4:
		await process_frame
	world._sync_pieces()
	world._sync_actors()
	_report(world, "street")
	world.cam.current = true
	world.cam.far = 120.0
	# South of the white floor, looking north, so the rim is the line under their feet.
	world.cam.global_position = Vector3(7.5, 4.2, -32.0)
	world.cam.look_at(Vector3(0.0, 0.8, -16.0), Vector3.UP)
	await _shot(world, "/tmp/customers_street.png")
	var flashed := false
	for i in range(80):
		game.session.tick(0.4)
		world._sync_actors()
		for c in game.session.customers:
			if float(c.get("coin", 0.0)) > 1.5:
				flashed = true
				world._sync_actors()
				var node := world.actors.get(str(c["id"]), null) as Node3D
				if node != null:
					var coin := node.get_node_or_null("pay_coin") as Node3D
					print("COIN node=", coin != null, " visible=", coin.visible if coin != null else false, " pos=", c["pos"], " coin_t=", c["coin"])
					if coin != null:
						print("COIN children=", coin.get_child_count(), " model=", coin.get_node_or_null("model") != null)
					world.cam.global_position = node.global_position + Vector3(2.2, 1.9, 2.6)
					world.cam.look_at(node.global_position + Vector3(0, 1.85, 0), Vector3.UP)
					world._sync_actors()
				break
		if flashed:
			break
	await _shot(world, "/tmp/customers_coin.png")
	print("LOOK_CUSTOMERS flashed=", flashed, " sold=", game.session.stats["sold"])
	quit(0)

func _report(world, label: String) -> void:
	print("LOOK", label)
	for c in world.session.customers:
		var node := world.actors.get(str(c["id"]), null) as Node3D
		var model := node.get_node_or_null("model") if node != null else null
		print("  ", c["type"], " phase=", c["phase"], " pos=", c["pos"], " actor=", node != null, " mesh=", model != null)

func _shot(world, path: String) -> void:
	for i in 3:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	if img == null:
		print("SHOT_FAIL ", path)
		return
	img.save_png(path)
	print("SHOT ", path, " ", img.get_width(), "x", img.get_height())
