extends SceneTree

# Screenshots of the prep counter with ingredients the hauler brought and boxes the cook packed.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	shop.shop_level = 30
	var chest := ""
	for piece in shop.pieces:
		if piece.has("storage") and str(piece["area"]) == "shop":
			chest = str(piece["id"])
	shop.ledger.add("loc:" + chest, "herb", 30)
	shop.ledger.add("loc:" + chest, "wildflower", 30)
	var fox: Dictionary = shop.get_worker_by_spirit("kitsune")
	var oni: Dictionary = shop._add_worker("oni", "shop", Vector3(6, 0, 2))
	var stove: Dictionary = shop.stoves()[0]
	shop.set_stove_recipe(str(stove["id"]), "healing_potion", 30)
	shop.set_spirit_job(str(fox["id"]), "cook")
	shop.set_spirit_job(str(oni["id"]), "haul")
	var prep: Dictionary = shop.prep_table()
	for i in 4000:
		shop.tick(0.2)
		if shop.pack_box_count("healing_potion") >= 14:
			break
	var ploc: String = shop.prep_loc(prep)
	shop.ledger.add(ploc, "mushroom", 2)
	shop.ledger.add(ploc, "crystal", 3)
	shop.ledger.add(ploc, "orchard_apple", 2)
	shop.ledger.add(ploc, "wood", 2)
	shop.view_area = "shop"
	shop.player_pos = Vector3(6, 0, 2)
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 6:
		await process_frame
	world.set_process(false)
	world._sync_area()
	world._sync_pieces()
	world._sync_deliveries()
	world._sync_actors(0.1)
	world._pulse_stoves()
	world.cam.current = true
	world.cam.far = 160.0
	world.cam.global_position = Vector3(12.6, 2.6, 4.4)
	world.cam.look_at(Vector3(15.2, 1.0, 4.5), Vector3.UP)
	await _shot("/tmp/prep_close.png")
	world.cam.global_position = Vector3(10.0, 4.2, 1.6)
	world.cam.look_at(Vector3(13.6, 0.8, 5.2), Vector3.UP)
	await _shot("/tmp/prep_kitchen.png")
	world.cam.global_position = Vector3(11.5, 2.6, 3.6)
	world.cam.look_at(Vector3(8.6, 0.5, 0.6), Vector3.UP)
	await _shot("/tmp/prep_door_boxes.png")
	world.hud.open_stove(str(stove["id"]))
	world.hud.refresh()
	await _shot("/tmp/prep_panel.png")
	var sizes: Array = []
	for box in shop.pack_boxes():
		sizes.append("%s %d" % [box["item"], int(box["qty"])])
	print("LOOK_PREP boxes=", sizes, " prep=", shop.ledger.locations.get(ploc, {}), " cook=", fox["label"], " hauler=", oni["label"])
	quit(0)

func _shot(path: String) -> void:
	for i in 3:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	if img == null:
		print("SHOT_FAIL ", path)
		return
	img.save_png(path)
	print("SHOT ", path, " ", img.get_width(), "x", img.get_height())
