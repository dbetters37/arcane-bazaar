extends SceneTree

# Screenshot of the end-of-day report after a day with bare shelves.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 6:
		await process_frame
	for piece in shop.pieces:
		if piece.has("display"):
			shop._ensure_boards(piece)
			piece["display"]["boards"][0]["item"] = "healing_potion"
			piece["display"]["boards"][0]["qty"] = 2
			shop.ledger.add("loc:" + str(piece["id"]), "healing_potion", 2)
			break
	shop.start_day()
	for i in 1500:
		shop.tick(0.25)
	shop.end_day("nine")
	shop.grants_pending = 0
	world.hud.refresh()
	for i in 4:
		await process_frame
	RenderingServer.force_draw()
	root.get_viewport().get_texture().get_image().save_png("/tmp/day_report.png")
	print("LOOK_REPORT ", shop.day_reports.back())
	quit(0)
