extends SceneTree

# Screenshots of the street front (sign and lantern posts) and the register on the counter.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	shop.player_pos = Vector3(0, 0, -12)
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 6:
		await process_frame
	world.set_process(false)
	world._sync_area()
	world._sync_pieces()
	world._sync_actors(0.1)
	world.cam.current = true
	world.cam.far = 160.0
	world.cam.global_position = Vector3(-1.5, 4.2, -16)
	world.cam.look_at(Vector3(0, 1.0, -6.5), Vector3.UP)
	await _shot("/tmp/storefront_street.png")
	world.cam.global_position = Vector3(4.6, 2.6, 1.6)
	world.cam.look_at(Vector3(2, 1.0, -2), Vector3.UP)
	await _shot("/tmp/storefront_counter.png")
	quit(0)

func _shot(path: String) -> void:
	for i in 3:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(path)
	print("SHOT ", path)
