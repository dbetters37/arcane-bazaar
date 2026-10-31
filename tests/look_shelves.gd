extends SceneTree

# Shelves side by side and back to back, stocked, with one being dragged.
# Writes /tmp/shelves<UI_TAG>_*.png and runs customers through the row.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	shop.shop_level = 30
	shop.ledger.earn(20000)
	var ids: Array = []
	for row in [
		["shelf", Vector3(0, 0, 2), 0],
		["shelf", Vector3(2, 0, 2), 0],
		["short_shelf", Vector3(3.5, 0, 2), 0],
		["shelf", Vector3(0, 0, 1.6), 2],
		["shelf", Vector3(2, 0, 1.6), 2],
	]:
		var res: Dictionary = shop.place_piece(str(row[0]), "shop", row[1], int(row[2]))
		print("place ", row, " -> ", res, " at ", shop.get_piece(str(res.get("id", ""))).get("pos", "-"))
		if bool(res["ok"]):
			ids.append(str(res["id"]))
	var goods := ["healing_potion", "blossom_wreath", "marsh_salve", "orchard_basket", "wooden_charm"]
	for i in ids.size():
		var piece: Dictionary = shop.get_piece(str(ids[i]))
		shop.set_display(str(ids[i]), str(goods[i % goods.size()]), 24)
		shop.grant("loc:" + str(ids[i]), str(goods[i % goods.size()]), 20)
		shop._ensure_boards(piece)
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 6:
		await process_frame
	world.set_process(false)
	world._sync_pieces()
	world.cam.current = true
	world.cam.global_position = Vector3(1.5, 3.6, 7.5)
	world.cam.look_at(Vector3(1.5, 0.6, 1.8), Vector3.UP)
	await _shot("front")
	world.cam.global_position = Vector3(6.5, 4.5, 1.8)
	world.cam.look_at(Vector3(1.5, 0.5, 1.8), Vector3.UP)
	await _shot("side")
	world.cam.global_position = Vector3(1.5, 3.6, -3.5)
	world.cam.look_at(Vector3(1.5, 0.6, 1.8), Vector3.UP)
	await _shot("back")
	shop.begin_shop_edit()
	world.edit_dragging = true
	world.edit_drag_id = str(ids[0])
	world.edit_drag_rot = 0
	world.edit_drag_point = Vector3(-2.3, 0, 3.1)
	world.edit_drag_open = shop.shelf_spot_open(str(ids[0]), world.edit_drag_point, 0)
	world._apply_drag_visual()
	world._pose_drag_ring()
	world.cam.global_position = Vector3(-1, 4.5, 7.5)
	world.cam.look_at(Vector3(-1, 0.4, 2.5), Vector3.UP)
	await _shot("drag")
	world.edit_dragging = false
	shop.discard_shop_edit()
	world.set_process(true)
	var bought := 0
	var gold0: int = shop.ledger.gold
	shop.start_day()
	for i in 1800:
		shop.tick(0.1)
	var counts: Array = []
	for id in ids:
		var loc := "loc:" + str(id)
		var left := 0
		for item in shop.ledger.locations.get(loc, {}).keys():
			left += int(shop.ledger.locations[loc][item])
		counts.append(left)
	print("SHELF_ROW left on shelves ", counts, " gold +", shop.ledger.gold - gold0)
	quit(0)

func _shot(name: String) -> void:
	for i in 4:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	var path := "/tmp/shelves%s_%s.png" % [OS.get_environment("UI_TAG"), name]
	img.save_png(path)
	print("saved ", path)
