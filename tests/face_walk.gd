extends SceneTree

# Spirits and customers face the way they walk, not the shaman, and a standing
# customer at the shelf or the register faces it.
# Needs a window: godot --path . --resolution 1280x720 -s tests/face_walk.gd
func _init():
	call_deferred("_go")

func _go():
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	shop.shop_level = 30
	shop.view_area = "shop"
	shop.player_pos = Vector3(-6, 0, 5)
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 6:
		await process_frame
	world.set_process(false)
	world._sync_area()
	world._sync_pieces()
	world.player.global_position = Vector3(-6, 0, 5)
	var w: Dictionary = shop.workers[0]
	w["job"] = "haul"
	w["label"] = "walking"
	w["area"] = "shop"
	var fails := []
	# Walk east (+x) with the shaman off to the west-south; the model faces +x = yaw PI/2.
	for dir in [Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(-0.7071, 0, 0.7071)]:
		w["pos"] = Vector3(2, 0, 2)
		for f in 40:
			w["pos"] = (w["pos"] as Vector3) + dir * 0.03
			world._sync_actors(1.0 / 60.0)
		var node: Node3D = world.actors[str(w["id"])]
		var want := atan2(dir.x, dir.z)
		var off := absf(angle_difference(node.rotation.y, want))
		if off > 0.15:
			fails.append("spirit walking %s faces %.2f, want %.2f" % [dir, node.rotation.y, want])
	# Standing still afterwards keeps the last heading instead of turning to the shaman.
	var before: float = world.actors[str(w["id"])].rotation.y
	for f in 40:
		world._sync_actors(1.0 / 60.0)
	if absf(angle_difference(world.actors[str(w["id"])].rotation.y, before)) > 0.05:
		fails.append("a standing spirit turned toward the shaman")
	shop.start_day()
	shop.spawn_test_customer()
	var c: Dictionary = shop.customers[0]
	c["phase"] = "to_shelf"
	c["pos"] = Vector3(-3, 0, -2)
	for f in 40:
		c["pos"] = (c["pos"] as Vector3) + Vector3(0, 0, 0.03)
		world._sync_actors(1.0 / 60.0)
	var cnode: Node3D = world.actors[str(c["id"])]
	if absf(angle_difference(cnode.rotation.y, 0.0)) > 0.15:
		fails.append("customer walking +z faces %.2f" % cnode.rotation.y)
	var reg: Dictionary = shop._first_kind("register")
	c["phase"] = "checkout"
	for f in 90:
		world._sync_actors(1.0 / 60.0)
	var to_reg: Vector3 = (reg["pos"] as Vector3) - cnode.position
	if absf(angle_difference(cnode.rotation.y, atan2(to_reg.x, to_reg.z))) > 0.15:
		fails.append("a customer at checkout does not face the register")
	print("FACE_WALK_OK" if fails.is_empty() else "FACE_WALK_FAIL %s" % str(fails))
	quit(0 if fails.is_empty() else 1)
