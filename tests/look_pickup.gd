extends SceneTree

# Screenshots of the starter shelf before a customer picks up a potion, in their hands, and after the sale.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	var shelf: Dictionary = shop.get_piece(shop.shelf_id)
	for piece in shop.pieces:
		if piece.has("display"):
			shop.ledger.locations.erase("loc:" + str(piece["id"]))
	shop._ensure_boards(shelf)
	shop.ledger.add("loc:" + shop.shelf_id, "healing_potion", 6)
	shop._ensure_boards(shelf)
	shop.start_day()
	shop.spawn_test_customer()
	var c: Dictionary = shop.customers.back()
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 6:
		await process_frame
	world.set_process(false)
	world.cam.current = true
	world.cam.far = 200.0
	await _shot(world, "/tmp/pickup_before.png", shop)
	for _i in 2000:
		shop.spawn_cd = 999.0
		shop.tick(0.05)
		if str(c["phase"]) == "checkout" and not (c.get("basket", []) as Array).is_empty():
			break
	await _shot(world, "/tmp/pickup_hands.png", shop)
	for _i in 2000:
		shop.spawn_cd = 999.0
		shop.tick(0.05)
		if str(c["phase"]) == "leave":
			break
	await _shot(world, "/tmp/pickup_after.png", shop)
	quit(0)

func _shot(world, path: String, shop) -> void:
	world._sync_area()
	world._sync_pieces()
	world._sync_actors(0.1)
	var shelf_now: Dictionary = shop.get_piece(shop.shelf_id)
	var at: Vector3 = shelf_now["pos"]
	var face := Basis(Vector3.UP, float(shelf_now["rot"]) * PI * 0.5) * Vector3(0, 0, 1)
	world.cam.global_position = at + face * 1.8 + Vector3(0, 1.4, 0)
	world.cam.look_at(at + Vector3(0, 0.8, 0), Vector3.UP)
	for i in 3:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(path)
	var shelf: Dictionary = shop.get_piece(shop.shelf_id)
	print("saved ", path, " ledger ", shop.ledger.count("loc:" + shop.shelf_id, "healing_potion"), " face ", shop.shelf_face(shelf))
