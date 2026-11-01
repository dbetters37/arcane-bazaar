extends SceneTree

# Five spirits on a mix of jobs, with the job menu open on the first one, so
# each job shows how many spirits are on it. Writes /tmp/jobs<UI_TAG>.png.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	for sid in shop.spirits.keys():
		if shop.owned.size() >= 5:
			break
		shop.grants_pending = maxi(shop.grants_pending, 1)
		shop.choose_spirit(str(sid))
	var jobs := ["shopkeep", "forage", "forage", "restock", "none"]
	for i in shop.workers.size():
		shop.set_spirit_job(str(shop.workers[i]["id"]), jobs[i % jobs.size()])
	for w in shop.workers:
		print("WORKER ", w["name"], " ", shop.job_of(w))
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 6:
		await process_frame
	var hud = world.hud
	hud.open_profile(str(shop.workers[0]["id"]))
	hud._toggle_job_menu()
	hud.refresh()
	for i in 4:
		await process_frame
	RenderingServer.force_draw()
	var path := "/tmp/jobs%s.png" % OS.get_environment("UI_TAG")
	root.get_viewport().get_texture().get_image().save_png(path)
	print("saved ", path)
	quit(0)
