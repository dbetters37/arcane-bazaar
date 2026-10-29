extends SceneTree

# The player's own camera standing in the kitchen doorway and at the stove.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	var spots := {"/tmp/kcam_door.png": Vector3(7.5, 0, 2.2), "/tmp/kcam_stove.png": Vector3(12, 0, 5.4)}
	for path in spots.keys():
		shop.player_pos = spots[path]
		world.player.global_position = spots[path]
		for i in 40:
			await process_frame
		RenderingServer.force_draw()
		var img := root.get_viewport().get_texture().get_image()
		img.save_png(path)
		print("SHOT ", path, " player ", world.player.global_position)
	quit(0)
