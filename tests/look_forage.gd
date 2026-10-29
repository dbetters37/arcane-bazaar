extends SceneTree

# Screenshots of the otherworld vegetation, a gatherer at work and the Gather tab.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	shop.ledger.gold = 5000
	shop.raise_level()
	shop.choose_spirit("oni")
	var fox: Dictionary = shop.get_worker_by_spirit("kitsune")
	var oni: Dictionary = shop.get_worker_by_spirit("oni")
	shop.send_forager(str(fox["id"]), "healing_potion", 12)
	shop.send_forager(str(oni["id"]), "lantern", 12)
	for i in 900:
		shop.tick(0.2)
		if str(fox["phase"]) == "gather" and str(fox["area"]) == "meadow" and i > 300:
			break
	shop.view_area = "meadow"
	var herbs: Vector3 = shop.get_plant("plant_herbs_0")["pos"]
	shop.player_pos = herbs + Vector3(-3.0, 0, -3.0)
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 6:
		await process_frame
	world.set_process(false)
	world._sync_area()
	world._sync_actors(0.1)
	world._sync_vegetation()
	world.cam.current = true
	world.cam.far = 160.0
	world.cam.global_position = Vector3(0, 26, -30)
	world.cam.look_at(Vector3(0, 0, 2), Vector3.UP)
	await _shot("/tmp/forage_overview.png")
	world.cam.global_position = herbs + Vector3(-6.5, 3.6, -7.5)
	world.cam.look_at(herbs + Vector3(0, 0.8, 0), Vector3.UP)
	await _shot("/tmp/forage_herbs.png")
	var tall: Vector3 = shop.get_plant("plant_timber_0")["pos"]
	world.cam.global_position = tall * 0.55 + Vector3(0, 4.0, 0)
	world.cam.look_at(tall + Vector3(0, 2.0, 0), Vector3.UP)
	await _shot("/tmp/forage_trees.png")
	world.hud.toggle_gather()
	world.hud.refresh()
	await _shot("/tmp/forage_tab.png")
	print("LOOK_FORAGE fox=", shop.forage_status(fox), " oni=", shop.forage_status(oni), " herb=", shop.chest_count("herb"), " wildflower=", shop.chest_count("wildflower"))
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
