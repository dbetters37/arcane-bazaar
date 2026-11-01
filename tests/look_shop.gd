extends SceneTree

# Screenshots of the redressed shop: street, storefront, hearth, kitchen, a corner and an overview.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	shop.shop_level = 30
	shop.grant("loc:" + shop.shelf_id, "healing_potion", 8)
	shop.start_day()
	for i in 3:
		shop.spawn_test_customer()
	for i in 30:
		shop.tick(0.2)
	shop.view_area = "shop"
	shop.player_pos = Vector3(1.5, 0, -8.2)
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 8:
		await process_frame
	world.set_process(false)
	world._sync_area()
	world._sync_pieces()
	world._sync_deliveries()
	world._sync_actors(0.1)
	world.cam.current = true
	world.cam.far = 160.0
	var shots := [
		["street", Vector3(-6.0, 2.2, -7.6), Vector3(6.0, 1.6, -14.0)],
		["front", Vector3(2.0, 3.0, -16.5), Vector3(0.0, 1.4, -6.5)],
		["hearth", Vector3(3.5, 2.6, 2.5), Vector3(-7.0, 1.0, -1.0)],
		["room", Vector3(6.5, 3.4, -4.5), Vector3(-4.0, 0.6, 4.0)],
		["kitchen", Vector3(9.0, 3.2, 1.0), Vector3(14.0, 0.8, 6.0)],
		["corner", Vector3(4.0, 2.0, 3.5), Vector3(8.0, 1.6, 8.0)],
		["overview", Vector3(4.0, 26.0, -24.0), Vector3(2.0, 0.0, -2.0)],
	]
	for row in shots:
		world.cam.global_position = row[1]
		world.cam.look_at(row[2], Vector3.UP)
		for i in 4:
			world.dressing.tick(0.05, true)
			await process_frame
		await _shot("/tmp/shop_%s.png" % row[0])
	var torches := 0
	var joins := 0
	var dressed: Node = world.areas["shop"].get_node_or_null("piece_dressing")
	if dressed != null:
		for child in dressed.get_children():
			if str(child.name).begins_with("torch_"):
				torches += 1
			if str(child.name).begins_with("join_"):
				joins += 1
	print("LOOK_SHOP torches=", torches, " joins=", joins, " fireplace=", not shop.pieces.filter(func(p): return str(p["kind"]) == "fireplace").is_empty())
	quit(0)

func _shot(path: String) -> void:
	for i in 3:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(path)
	print("SHOT ", path)
