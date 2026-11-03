extends SceneTree

# Inside and outside the shop corners: back-left by the otherworld door,
# and both front corners beside the door.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	shop.view_area = "shop"
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 8:
		await process_frame
	world.set_process(false)
	world._sync_area()
	world._sync_pieces()
	world.cam.current = true
	world.cam.far = 80.0
	var shots := [
		["nw_in", Vector3(-4.2, 2.4, 4.6), Vector3(-8.0, 1.3, 8.0)],
		["nw_out", Vector3(-11.2, 2.6, 11.2), Vector3(-8.1, 1.2, 8.1)],
		["sw_in", Vector3(-4.0, 2.3, -2.6), Vector3(-8.0, 1.2, -6.0)],
		["sw_out", Vector3(-11.0, 2.4, -9.4), Vector3(-8.1, 1.2, -6.1)],
		["se_out", Vector3(11.2, 2.4, -9.4), Vector3(8.1, 1.2, -6.1)],
		["se_in", Vector3(4.2, 2.3, -2.6), Vector3(8.0, 1.2, -6.0)],
		["ne_in", Vector3(4.5, 2.4, 4.8), Vector3(8.0, 1.3, 8.0)],
	]
	for row in shots:
		world.cam.global_position = row[1]
		world.cam.look_at(row[2], Vector3.UP)
		for i in 3:
			await process_frame
		await _shot("/tmp/corner_%s.png" % row[0])
	print("LOOK_CORNERS_OK")
	quit(0)

func _shot(path: String) -> void:
	for i in 2:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(path)
	print("SHOT ", path)
