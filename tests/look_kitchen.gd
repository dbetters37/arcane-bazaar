extends SceneTree

# Screenshots of the L-shaped shop, a cook at the stove and the stove panel.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	var chest := ""
	for piece in shop.pieces:
		if piece.has("storage") and str(piece["area"]) == "shop":
			chest = str(piece["id"])
	shop.ledger.add("loc:" + chest, "herb", 8)
	shop.ledger.add("loc:" + chest, "wildflower", 8)
	var fox: Dictionary = shop.get_worker_by_spirit("kitsune")
	var stove: Dictionary = shop.stoves()[0]
	shop.assign_cook(str(fox["id"]), str(stove["id"]))
	for i in 600:
		shop.tick(0.2)
		if str(fox["phase"]) == "cook" and shop.chest_count("healing_potion") >= 2:
			break
	shop.view_area = "shop"
	shop.player_pos = Vector3(6, 0, 2)
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 6:
		await process_frame
	world.set_process(false)
	world._sync_area()
	world._sync_pieces()
	world._sync_actors(0.1)
	world._pulse_stoves()
	world.cam.current = true
	world.cam.far = 160.0
	world.cam.global_position = Vector3(3, 24, -12)
	world.cam.look_at(Vector3(4, 0, 2), Vector3.UP)
	await _shot("/tmp/kitchen_overview.png")
	world.cam.global_position = Vector3(10.5, 3.2, 2.2)
	world.cam.look_at(Vector3(12, 0.8, 7.0), Vector3.UP)
	await _shot("/tmp/kitchen_stove.png")
	world.hud.open_stove(str(stove["id"]))
	world.hud.refresh()
	await _shot("/tmp/kitchen_panel.png")
	print("LOOK_KITCHEN fox=", shop.forage_status(fox), " potions=", shop.chest_count("healing_potion"), " herb=", shop.chest_count("herb"))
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
