extends SceneTree
func _init() -> void:
	call_deferred("_go")
func _go() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var t0 := Time.get_ticks_usec()
	main._start("kitsune")
	var worst := 0.0
	var frames := 0
	while main.loading == null or main.loading.visible:
		var a := Time.get_ticks_usec()
		await process_frame
		worst = maxf(worst, (Time.get_ticks_usec() - a) / 1000.0)
		frames += 1
	print("TIME loading screen up %.0f ms over %d frames, worst frame %.0f ms" % [(Time.get_ticks_usec() - t0) / 1000.0, frames, worst])
	var w2 := 0.0
	for i in 60:
		var a := Time.get_ticks_usec()
		await process_frame
		w2 = maxf(w2, (Time.get_ticks_usec() - a) / 1000.0)
	print("TIME worst frame after it lifts %.0f ms" % w2)
	var s = main.world.session
	var t2 := Time.get_ticks_usec()
	s.travel_to("meadow")
	main.world._teleport_player()
	var w3 := 0.0
	for i in 30:
		var a := Time.get_ticks_usec()
		await process_frame
		w3 = maxf(w3, (Time.get_ticks_usec() - a) / 1000.0)
	var covered := 0
	while main.world.area_loading != null and main.world.area_loading.visible:
		await process_frame
		covered += 1
	var w4 := 0.0
	for i in 30:
		var a := Time.get_ticks_usec()
		await process_frame
		w4 = maxf(w4, (Time.get_ticks_usec() - a) / 1000.0)
	print("TIME early trip: loading screen %d more frames, worst frame after it lifts %.0f ms, chunks %d, shaman y %.2f" % [covered, w4, main.world.spirit_chunks.size(), main.world.player.global_position.y])
	quit()
