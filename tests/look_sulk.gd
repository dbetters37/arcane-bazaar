extends SceneTree

# Screenshot of a customer who found nothing, stopped and saying what they wanted.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	for piece in shop.pieces:
		if piece.has("display"):
			shop.ledger.locations.erase("loc:" + str(piece["id"]))
	shop.start_day()
	shop.spawn_test_customer()
	var c: Dictionary = shop.customers.back()
	for _i in 600:
		shop.spawn_cd = 999.0
		shop.tick(0.05)
		if str(c["phase"]) == "sulk":
			break
	print("phase ", c["phase"], " say ", c.get("say", ""))
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 6:
		await process_frame
	world.set_process(false)
	world._sync_area()
	world._sync_pieces()
	world._sync_actors(0.1)
	world.cam.current = true
	var at: Vector3 = c["pos"]
	print("customer at ", at, " view ", shop.view_area, " light ", shop.light_on)
	world.cam.far = 200.0
	world.cam.global_position = at + Vector3(2.0, 2.4, 4.0)
	world.cam.look_at(at + Vector3(0, 1.2, 0), Vector3.UP)
	world._sync_actors(0.1)
	await _shot("/tmp/sulk.png")
	quit(0)

func _shot(path: String) -> void:
	for i in 3:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(path)
	print("saved ", path)
