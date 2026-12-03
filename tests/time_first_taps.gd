extends SceneTree

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	game.session.new_game("kitsune")
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	if OS.get_environment("NOWARM") == "1":
		world.warm_wait = 1000000
	for i in 10:
		await process_frame
	var s = game.session
	var waited := 0
	var worst_warm := 0.0
	while OS.get_environment("NOWARM") != "1" and (world.warm_wait > 0 or not world.warm_queue.is_empty() or not world.warm_loading.is_empty()):
		var a := Time.get_ticks_usec()
		await process_frame
		worst_warm = maxf(worst_warm, (Time.get_ticks_usec() - a) / 1000.0)
		waited += 1
	print("TIME worst frame during warm-up %.1f ms" % worst_warm)
	print("TIME warm-up took %d frames" % waited)
	var o0 := Time.get_ticks_usec()
	world.hud._toggle_catalog()
	await process_frame
	print("TIME first Order %.1f ms" % ((Time.get_ticks_usec() - o0) / 1000.0))
	world.hud._toggle_catalog()
	s.grants_pending = 3
	var ids: Array = []
	for id in s.spirits.keys():
		if not s.owned.has(id):
			ids.append(id)
	var t0 := Time.get_ticks_usec()
	world.hud.open_spirit_picker()
	await process_frame
	print("TIME open picker %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	for k in 3:
		t0 = Time.get_ticks_usec()
		world.hud._pick_spirit(str(ids[k]))
		var picked := (Time.get_ticks_usec() - t0) / 1000.0
		var worst := 0.0
		for f in 20:
			var a := Time.get_ticks_usec()
			await process_frame
			worst = maxf(worst, (Time.get_ticks_usec() - a) / 1000.0)
		print("TIME pick %s: call %.1f ms, worst frame after %.1f ms" % [ids[k], picked, worst])
	var wid: String = str(s.workers[s.workers.size() - 1]["id"])
	t0 = Time.get_ticks_usec()
	world.hud.open_profile(wid)
	await process_frame
	print("TIME first profile %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	t0 = Time.get_ticks_usec()
	world.hud.open_profile(wid)
	await process_frame
	print("TIME second profile %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	quit(0)
