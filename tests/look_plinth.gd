extends SceneTree

# Two display plinths in the shop, one empty and one stocked, beside a shelf
# for scale. Writes /tmp/plinth<UI_TAG>_{front,high,model,foot}.png and prints the
# fitted size of each plinth's model.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	shop.shop_level = 30
	shop.ledger.earn(20000)
	var ids: Array = []
	for at in [Vector3(1, 0, 2), Vector3(3, 0, 2)]:
		var res: Dictionary = shop.place_piece("display", "shop", at, 0)
		print("place display ", at, " -> ", res)
		if bool(res["ok"]):
			ids.append(str(res["id"]))
	if ids.size() > 1:
		shop.set_display(str(ids[1]), "spirit_staff", 4)
		shop.grant("loc:" + str(ids[1]), "spirit_staff", 4)
		shop._ensure_boards(shop.get_piece(str(ids[1])))
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 6:
		await process_frame
	world.set_process(false)
	world._sync_pieces()
	for id in ids:
		var node: Node3D = world._piece_visual(str(id))
		if node != null:
			print("PLINTH ", id, " fitted=", node.get_meta("fitted_size", "none"), " model=", node.get_node_or_null("model") != null)
			_dump(node, 0)
	world.cam.current = true
	world.cam.global_position = Vector3(2, 2.6, 6.5)
	world.cam.look_at(Vector3(2, 0.6, 2), Vector3.UP)
	await _shot("front")
	world.cam.global_position = Vector3(2, 5.0, 4.5)
	world.cam.look_at(Vector3(2, 0.5, 2), Vector3.UP)
	await _shot("high")
	world.cam.global_position = Vector3(1, 1.6, 3.8)
	world.cam.look_at(Vector3(1, 0.6, 2), Vector3.UP)
	await _shot("model")
	world.cam.global_position = Vector3(1.6, 0.45, 3.4)
	world.cam.look_at(Vector3(1, 0.35, 2), Vector3.UP)
	await _shot("foot")
	quit(0)

func _dump(node: Node, depth: int) -> void:
	if depth > 6:
		return
	var line := "  ".repeat(depth) + node.name + " " + node.get_class()
	if node is Node3D:
		line += " vis=%s gpos=%s" % [(node as Node3D).visible, (node as Node3D).global_position]
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		line += " aabb=%s" % (node as MeshInstance3D).get_aabb()
	print(line)
	for c in node.get_children():
		_dump(c, depth + 1)

func _shot(name: String) -> void:
	for i in 4:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	var path := "/tmp/plinth%s_%s.png" % [OS.get_environment("UI_TAG"), name]
	img.save_png(path)
	print("saved ", path)
