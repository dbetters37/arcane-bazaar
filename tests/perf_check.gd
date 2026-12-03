extends SceneTree
func _init() -> void:
	call_deferred("_go")
func _go() -> void:
	var game = root.get_node("Game")
	var s = game.session
	s.new_game("kitsune")
	s.ledger.gold = 5000
	s.grants_pending = 4
	for id in s.spirits.keys():
		if not s.owned.has(id) and s.grants_pending > 0:
			s.choose_spirit(str(id))
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 1200:
		await process_frame
		if world.warm_queue.is_empty() and world.warm_loading.is_empty() and world.warm_wait == 0:
			break
	# A busy open shop.
	s.toggle_shop_light()
	if OS.get_environment("MEADOW") == "1":
		s.travel_to("meadow")
		world._teleport_player()
		for i in 1500:
			await process_frame
			if not world.spirit_chunks.is_empty():
				break
		for i in 30:
			await process_frame
	else:
		for i in 6:
			s.spawn_test_customer()
	var tris := 0
	var meshes := 0
	var surfaces := 0
	var big: Dictionary = {}
	for m in world.areas[str(s.view_area)].find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if not mi.is_visible_in_tree() or mi.mesh == null:
			continue
		meshes += 1
		var t := 0
		for si in mi.mesh.get_surface_count():
			surfaces += 1
			var arr := mi.mesh.surface_get_arrays(si)
			var idx = arr[Mesh.ARRAY_INDEX]
			t += (idx.size() / 3) if idx != null and idx.size() > 0 else (arr[Mesh.ARRAY_VERTEX].size() / 3)
		tris += t
		var owner_name: PackedStringArray = str(mi.get_path()).split("/")
		var rel := str(world.areas[str(s.view_area)].get_path_to(mi)).split("/")
		var key: String = rel[0] if rel.size() > 0 else "?"
		if key.begins_with("piece_p"):
			key = "piece:" + str(s.get_piece(key.substr(6)).get("kind", "?"))
		big[key] = int(big.get(key, 0)) + 1
	print("GPU shop meshes=%d surfaces=%d tris=%d" % [meshes, surfaces, tris])
	var keys: Array = big.keys()
	keys.sort_custom(func(a, b): return big[a] > big[b])
	for k in keys.slice(0, 12):
		print("GPU  %s meshes %d" % [k, big[k]])
	var frames: Array = []
	var tick_us: Array = []
	for i in 600:
		var a := Time.get_ticks_usec()
		await process_frame
		frames.append((Time.get_ticks_usec() - a) / 1000.0)
		tick_us.append(int(s.last_tick_us))
	frames.sort()
	tick_us.sort()
	print("CPU frame median %.1f ms p95 %.1f ms worst %.1f ms; sim tick median %d us p95 %d us; customers %d spirits %d" % [frames[300], frames[570], frames[599], tick_us[300], tick_us[570], s.customers.size(), s.workers.size()])
	quit()
