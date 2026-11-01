extends SceneTree

# Walks the shaman out from the otherworld door on both sides (shop and meadow)
# in eight directions, and prints where each walk stops and what it hit.
# Fails if a walk touches a collider from an area the player is not in.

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
	world.set_physics_process(false)
	world.set_process(false)
	var stuck := 0
	var stray := 0
	for area in ["shop", "meadow"]:
		shop.travel_to(area)
		world._sync_area()
		world._sync_pieces()
		for i in 3:
			await physics_frame
		var gate: Vector3 = shop.shop_gate if area == "shop" else shop.meadow_gate
		var out := Vector3(0, 0, -1) if area == "shop" else Vector3(0, 0, 1)
		print("AREA ", area, " gate=", gate)
		for piece in shop.pieces:
			if str(piece["area"]) == area and Vector3(piece["pos"]).distance_to(gate) < 4.0:
				print("  near piece ", piece["kind"], " ", piece["pos"], " blocks=", piece.get("blocks", false))
		_list_bodies(world, gate)
		var start: Vector3 = gate + out * 1.2
		for k in 8:
			var ang := float(k) * PI / 4.0
			var dir := Vector3(sin(ang), 0, cos(ang))
			world.player.global_position = start + Vector3(0, 0.3, 0)
			world.velocity_y = 0.0
			var hits := {}
			for f in 60:
				world.player.velocity = dir * 3.0 + Vector3(0, -1.0, 0)
				world.player.move_and_slide()
				for c in world.player.get_slide_collision_count():
					var col: KinematicCollision3D = world.player.get_slide_collision(c)
					var other := col.get_collider() as Node
					if other != null and not str(world.get_path_to(other)).begins_with(area + "/") and str(world.get_path_to(other)).find("/" + area + "/") < 0:
						stray += 1
						print("    STRAY ", _path(other))
					if other != null and absf(col.get_normal().y) < 0.7:
						hits[_path(other) + " at " + str(col.get_position().snapped(Vector3.ONE * 0.01))] = true
				await physics_frame
			var moved: float = (world.player.global_position - start).length()
			if moved < 2.0:
				stuck += 1
			print("  walk dir=", dir.snapped(Vector3.ONE * 0.01), " moved ", snappedf(moved, 0.01))
			for h in hits.keys():
				print("    hit ", h)
	print("DOOR_WALK stuck=", stuck, " stray=", stray)
	print("DOOR_WALK_OK" if stray == 0 else "DOOR_WALK_FAIL")
	quit(0)

func _path(node: Node) -> String:
	var bits: PackedStringArray = []
	var n := node
	for i in 3:
		if n == null:
			break
		bits.insert(0, str(n.name))
		n = n.get_parent()
	return "/".join(bits)

func _list_bodies(world: Node, gate: Vector3) -> void:
	for body in _bodies(world):
		var b := body as CollisionObject3D
		if not b.is_visible_in_tree():
			continue
		if b.global_position.distance_to(gate) < 4.0 and b != world.player:
			print("  near body ", _path(b), " at ", b.global_position.snapped(Vector3.ONE * 0.01))

func _bodies(node: Node) -> Array:
	var out: Array = []
	if node is CollisionObject3D:
		out.append(node)
	for c in node.get_children():
		out.append_array(_bodies(c))
	return out
