extends SceneTree

# A real mouse click on a shelf number has to stock that shelf from the carried box.
# Left click is also the attack action, which used to reopen the numbers and eat the click.
# Needs a window: godot --path . --resolution 1280x720 -s tests/click_stock.gd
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
	print("order ", shop.order_stock_boxes("healing_potion", 1))
	for i in 200:
		await process_frame
	var box: Dictionary = shop.deliveries.back()
	print("box ", box.get("kind"), " pos ", box.get("pos"), " rest ", box.get("rest"))
	world.player.global_position = Vector3(box["pos"].x, 0.2, box["pos"].z)
	print("grab ", shop.grab_box(str(box["id"])), " carried ", shop.carried_box)
	var shelf: Dictionary = shop.get_piece(shop.shelf_id)
	print("shelf pos ", shelf["pos"], " w ", shelf["w"], " d ", shelf["d"])
	world.player.global_position = (shelf["pos"] as Vector3) + Vector3(0, 0.2, 1.0)
	for i in 10:
		await process_frame
	print("player at ", world.player.global_position)
	world._open_shelf_numbers(shelf)
	await process_frame
	print("numbers visible ", world.hud.shelf_numbers.visible if "shelf_numbers" in world.hud else "?")
	for i in 5:
		await process_frame
	var row: Dictionary = world.hud.shelf_rows[0]
	var btn: Button = row["number"]
	var at: Vector2 = btn.get_global_rect().get_center()
	print("button ", btn.text, " visible ", btn.visible, " rect ", btn.get_global_rect(), " disabled ", btn.disabled)
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = at
		ev.global_position = at
		Input.parse_input_event(ev)
		Input.flush_buffered_events()
		for i in 3:
			await process_frame
		print("after ", "press" if pressed else "release", ": stock_shelf=", world.stock_shelf, " board=", world.stock_board)
	for i in 120:
		await process_frame
	var on_shelf: int = shop.ledger.count("loc:" + shop.shelf_id, "healing_potion")
	print("CLICK_STOCK_OK" if on_shelf == 12 else "CLICK_STOCK_FAIL %d on the shelf" % on_shelf)
	quit(0 if on_shelf == 12 else 1)
