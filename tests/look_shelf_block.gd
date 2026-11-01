extends SceneTree

# Carrying a box to a shelf: a board that holds another good, or is full, shows a
# red number with the reason beside it and cannot be pressed.
# Needs a window: godot --path . --resolution 1280x720 -s tests/look_shelf_block.gd
func _init():
	call_deferred("_go")

func _go():
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 5:
		await process_frame
	var shelf: Dictionary = shop.get_piece(shop.shelf_id)
	shop._ensure_boards(shelf)
	var boards: Array = shelf["display"]["boards"]
	shop.ledger.add("loc:" + shop.shelf_id, "wooden_charm", 4)
	boards[0]["item"] = "wooden_charm"
	boards[0]["qty"] = 4
	shop.ledger.add("loc:" + shop.shelf_id, "healing_potion", shop.BOARD_LIMIT)
	boards[2]["item"] = "healing_potion"
	boards[2]["qty"] = shop.BOARD_LIMIT
	shop.order_stock_boxes("healing_potion", 1)
	for i in 200:
		await process_frame
	var box: Dictionary = shop.deliveries.back()
	world.player.global_position = Vector3(box["pos"].x, 0.2, box["pos"].z)
	shop.grab_box(str(box["id"]))
	world.player.global_position = (shelf["pos"] as Vector3) + Vector3(0, 0.2, 1.0)
	for i in 10:
		await process_frame
	world._open_shelf_numbers(shelf)
	for i in 6:
		await process_frame
	var report := []
	var ok := true
	for row in world.hud.shelf_rows:
		var btn: Button = row["number"]
		var note: Label = row["note"]
		report.append("%s disabled=%s note='%s'" % [btn.text, btn.disabled, note.text if note.visible else ""])
	var rows: Array = world.hud.shelf_rows
	ok = rows.size() >= 3
	if ok:
		ok = (rows[0]["number"] as Button).disabled and (rows[0]["note"] as Label).text == "Has Wooden Charm"
		ok = ok and not (rows[1]["number"] as Button).disabled and not (rows[1]["note"] as Label).visible
		ok = ok and (rows[2]["number"] as Button).disabled and (rows[2]["note"] as Label).text == "Full"
	print(report)
	world.cam.current = true
	for i in 3:
		await process_frame
	RenderingServer.force_draw()
	root.get_viewport().get_texture().get_image().save_png("/tmp/shelf_block.png")
	print("SHELF_BLOCK_OK" if ok else "SHELF_BLOCK_FAIL")
	quit(0 if ok else 1)
