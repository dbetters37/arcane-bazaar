extends SceneTree

# The front door from the street, shut and open, close enough to see the planks and iron.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	shop.view_area = "shop"
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 8:
		await process_frame
	world.set_process(false)
	world._sync_area()
	world._sync_pieces()
	world.cam.current = true
	world.cam.far = 40.0
	var door: Dictionary = shop.get_piece(str(shop.front_door_id))
	var piece_node: Node = world.areas["shop"].get_node("piece_%s" % door["id"])
	var leaf: Node = null
	for child in piece_node.get_children():
		var found := child.get_node_or_null("leaf")
		if found != null:
			leaf = found
	var meshes := 0
	if leaf != null:
		meshes = _count_meshes(leaf)
	print("DOOR_MESHES ", meshes)
	world.cam.global_position = Vector3(0.4, 1.45, -9.2)
	world.cam.look_at(Vector3(0.0, 1.25, -6.0), Vector3.UP)
	await _shot("/tmp/door_shut.png")
	shop.use_nearest_door(Vector3(0, 0, -4.2), "shop", 3.6)
	world._sync_pieces()
	for i in 3:
		await process_frame
	world.cam.global_position = Vector3(1.6, 1.5, -8.4)
	world.cam.look_at(Vector3(-0.4, 1.2, -5.6), Vector3.UP)
	await _shot("/tmp/door_open.png")
	print("DOOR_LOOK_OK" if meshes >= 8 else "DOOR_LOOK_FAIL")
	quit(0 if meshes >= 8 else 1)

func _count_meshes(node: Node) -> int:
	var n := 0
	if node is MeshInstance3D:
		n += 1
	for child in node.get_children():
		n += _count_meshes(child)
	return n

func _shot(path: String) -> void:
	for i in 3:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(path)
	print("SHOT ", path)
