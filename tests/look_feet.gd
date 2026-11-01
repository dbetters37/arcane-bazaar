extends SceneTree

# The shaman beside a stocked shelf and a delivery carton, seen from knee height,
# to check that the floor tiles do not cover feet, shelf bottoms or boxes.
# Writes /tmp/feet<UI_TAG>_{low,wide}.png.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	shop.set_display(shop.shelf_id, "healing_potion", 36)
	shop.grant("loc:" + shop.shelf_id, "healing_potion", 36)
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 6:
		await process_frame
	world.set_process(false)
	world.set_physics_process(false)
	world._sync_pieces()
	var shelf: Dictionary = shop.get_piece(shop.shelf_id)
	var at: Vector3 = shelf["pos"]
	world.player.global_position = at + Vector3(1.6, 0, -1.0)
	world.player.rotation.y = PI * 0.75
	for i in 4:
		await physics_frame
	print("PLAYER y=", world.player.global_position.y, " DOCK_FLOOR=", shop.DOCK_FLOOR)
	world.cam.current = true
	world.cam.global_position = at + Vector3(1.4, 0.45, -3.4)
	world.cam.look_at(at + Vector3(0.6, 0.25, -0.4), Vector3.UP)
	await _shot("low")
	world.cam.global_position = at + Vector3(2.5, 1.8, -4.5)
	world.cam.look_at(at + Vector3(0.6, 0.5, -0.4), Vector3.UP)
	await _shot("wide")
	quit(0)

func _shot(name: String) -> void:
	for i in 4:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	var path := "/tmp/feet%s_%s.png" % [OS.get_environment("UI_TAG"), name]
	img.save_png(path)
	print("saved ", path)
