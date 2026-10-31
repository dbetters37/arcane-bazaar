extends SceneTree

# Screenshots of the farm: plots at each stage, the compost bin, the plot and
# compost panels, and the Farming tab of the Order panel.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	shop.shop_level = 20
	shop.ledger.gold = 5000
	var gate: Vector3 = shop.meadow_gate
	var base := gate + Vector3(0, 0, 5)
	var ids := {}
	var layout := [
		["crop_plot_small", Vector3(-4, 0, 0)],
		["crop_plot_medium", Vector3(-1, 0, 0)],
		["crop_plot_large", Vector3(3, 0, 0)],
		["crop_plot_large", Vector3(3, 0, 2.5)],
		["compost_bin", Vector3(-4, 0, 2.5)],
		["scarecrow", Vector3(-1, 0, 2.5)],
		["fence", Vector3(-4, 0, -1.5)],
		["fence", Vector3(-2, 0, -1.5)],
		["fence", Vector3(0, 0, -1.5)],
	]
	for row in layout:
		var res: Dictionary = shop.place_piece(str(row[0]), "meadow", base + row[1])
		print("place ", row[0], " ", res)
		if bool(res["ok"]):
			ids[str(row[0]) + str(ids.size())] = str(res["id"])
	var plots: Array = shop.plots()
	print("plots ", plots.size())
	for crop in shop.seed_kinds():
		shop.buy_seeds(str(crop), 3)
	shop.plant_plot(str(plots[0]["id"]), "pumpkin")
	plots[0]["plot"]["days"] = 1
	plots[0]["plot"]["tended"] = false
	plots[0]["plot"]["dry"] = 1
	shop.plant_plot(str(plots[1]["id"]), "wheat")
	plots[1]["plot"]["tended"] = false
	shop.plant_plot(str(plots[2]["id"]), "brambleberry")
	plots[2]["plot"]["ripe"] = true
	plots[2]["plot"]["fert"] = true
	if plots.size() >= 4:
		shop.plant_plot(str(plots[3]["id"]), "mushroom")
		plots[3]["plot"]["ripe"] = true
	var bin: Dictionary = shop.compost_bins()[0] if not shop.compost_bins().is_empty() else {}
	if not bin.is_empty():
		shop.ledger.add("loc:" + str(bin["id"]), "herb", 14)
		shop.ledger.add("loc:" + str(bin["id"]), "fertilizer", 3)
	var chest: Dictionary = shop._forage_chest()
	shop.ledger.add("loc:" + str(chest["id"]), "mushroom", 9)
	shop.ledger.add("loc:" + str(chest["id"]), "orchard_apple", 6)
	shop.view_area = "meadow"
	shop.player_pos = base + Vector3(0, 0, -3)
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 6:
		await process_frame
	world.set_process(false)
	world._sync_area()
	world._sync_pieces()
	world._sync_actors(0.1)
	world._sync_vegetation()
	world.cam.current = true
	world.cam.far = 160.0
	var mid := base + Vector3(0, 0, 1.5)
	world.cam.global_position = mid + Vector3(1.5, 5.5, -6.5)
	world.cam.look_at(mid, Vector3.UP)
	await _shot("/tmp/farm_wide.png")
	world.cam.global_position = mid + Vector3(2.5, 2.4, -3.0)
	world.cam.look_at(base + Vector3(2.5, 0.3, 1.2), Vector3.UP)
	await _shot("/tmp/farm_close.png")
	world.hud.open_farm(str(plots[0]["id"]))
	world.hud.refresh()
	await _shot("/tmp/farm_plot_panel.png")
	world.hud.open_farm(str(bin["id"]))
	world.hud.refresh()
	await _shot("/tmp/farm_compost_panel.png")
	world.hud.close_farm()
	shop.shop_level = 1
	world.hud._toggle_catalog()
	world.hud._select_catalog_tab("farming")
	world.hud.refresh()
	await _shot("/tmp/farm_order.png")
	world.hud._select_catalog_tab("seeds")
	world.hud.refresh()
	await _shot("/tmp/farm_seeds.png")
	for tab in ["restock", "shelves", "furniture"]:
		world.hud._select_catalog_tab(tab)
		world.hud.refresh()
		await _shot("/tmp/order_%s.png" % tab)
	quit(0)

func _shot(path: String) -> void:
	for i in 3:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	if img == null:
		print("no image for ", path)
		return
	img.save_png(path)
	print("saved ", path)
