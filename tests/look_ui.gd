extends SceneTree

# UI audit: screenshots every panel in a mid-game shop to /tmp/ui_*.png.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	shop.shop_level = 6
	shop.ledger.gold = 2400
	var shelf: Dictionary = shop.get_piece(shop.shelf_id)
	shop.ledger.add("loc:" + shop.shelf_id, "healing_potion", 7)
	shop._ensure_boards(shelf)
	var chest: Dictionary = shop._forage_chest()
	if not chest.is_empty():
		shop.ledger.add("loc:" + str(chest["id"]), "herb", 9)
		shop.ledger.add("loc:" + str(chest["id"]), "wildflower", 4)
	shop.start_day()
	for i in 3:
		shop.spawn_test_customer()
	for i in 120:
		shop.spawn_cd = 999.0
		shop.tick(0.1)
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 8:
		await process_frame
	var hud = world.hud
	await _shot("/tmp/ui_main.png")
	hud._toggle_catalog()
	for tab in ["restock", "shelves", "furniture", "farming", "seeds"]:
		hud._select_catalog_tab(tab)
		hud.refresh()
		await _shot("/tmp/ui_order_%s.png" % tab)
	hud._toggle_catalog()
	hud.toggle_gather()
	hud.refresh()
	await _shot("/tmp/ui_gather.png")
	hud.toggle_gather()
	hud.toggle_kitchen()
	hud.refresh()
	await _shot("/tmp/ui_kitchen.png")
	hud.toggle_kitchen()
	hud.toggle_profiles()
	hud.refresh()
	await _shot("/tmp/ui_spirits.png")
	if not shop.workers.is_empty():
		hud.open_profile(str(shop.workers[0]["id"]))
		hud.refresh()
		await _shot("/tmp/ui_profile.png")
		hud._toggle_job_menu()
		hud.refresh()
		await _shot("/tmp/ui_jobs.png")
		hud._toggle_job_menu()
	hud.toggle_profiles()
	for page in ["overview", "stock", "spirits", "craft", "research", "contracts", "prices"]:
		hud.notebook.visible = true
		hud._show_page(page)
		hud.refresh()
		await _shot("/tmp/ui_ledger_%s.png" % page)
	hud.notebook.visible = false
	hud.toggle_map()
	hud.refresh()
	await _shot("/tmp/ui_map.png")
	hud.toggle_map()
	hud.open_shelf_numbers(shop.shelf_id)
	hud.refresh()
	await _shot("/tmp/ui_shelf_numbers.png")
	if not chest.is_empty():
		hud.open_storage(str(chest["id"]))
		hud.refresh()
		await _shot("/tmp/ui_storage.png")
	hud.show_pause(true)
	await _shot("/tmp/ui_pause.png")
	hud.show_pause(false)
	world.toggle_edit()
	hud.refresh()
	await _shot("/tmp/ui_edit.png")
	world.toggle_edit()
	hud.refresh()
	await _shot("/tmp/ui_edit_confirm.png")
	quit(0)

func _shot(path: String) -> void:
	var tag := OS.get_environment("UI_TAG")
	if tag != "":
		path = path.replace("/tmp/ui_", "/tmp/ui%s_" % tag)
	for i in 4:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(path)
	print("saved ", path)
