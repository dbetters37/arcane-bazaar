extends SceneTree

# Screenshots of the Spirits profile panel and the level-up picker cards.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	shop.raise_level()
	shop.choose_spirit("kappa")
	var kappa: Dictionary = shop.get_worker_by_spirit("kappa")
	shop.send_forager(str(kappa["id"]), "healing_potion", 12)
	for i in 900:
		shop.tick(0.2)
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 6:
		await process_frame
	world.hud.open_profile(str(kappa["id"]))
	world.hud.refresh()
	await _shot("/tmp/profile_kappa.png")
	var scroller: ScrollContainer = world.hud.profile_panel.get_child(0)
	scroller.scroll_vertical = 230
	await _shot("/tmp/profile_kappa_mid.png")
	scroller.scroll_vertical = 10000
	await _shot("/tmp/profile_kappa_low.png")
	scroller.scroll_vertical = 0
	world.hud._toggle_job_menu()
	world.hud.refresh()
	await _shot("/tmp/profile_jobs.png")
	world.hud._toggle_job_menu()
	world.hud.close_profiles()
	shop.raise_level()
	world.hud.refresh()
	for i in 4:
		await process_frame
	await _shot("/tmp/profile_picker.png")
	print("LOOK_PROFILES kappa ", shop.skill_profile(kappa).map(func(r): return "%s %d" % [r["name"], r["level"]]))
	quit(0)

func _shot(path: String) -> void:
	for i in 3:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(path)
	print("SHOT ", path)
