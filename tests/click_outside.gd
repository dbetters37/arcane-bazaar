extends SceneTree

# Every menu (Order, Gather, Kitchen, Spirits, Ledger, Map, a chest, a farm plot)
# stays open when clicked inside and closes when the world outside it is clicked.
# The closing click must not reach the world: it lands on the chest when it can,
# and a leaked click would open the chest again.
# Needs a window: godot --path . --resolution 1280x720 -s tests/click_outside.gd

var fails := 0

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
	var hud = world.hud
	var chest: Dictionary = shop._first_kind("storage")
	var opens := {
		"Order": func() -> void: hud._toggle_catalog(),
		"Gather": func() -> void: hud.toggle_gather(),
		"Kitchen": func() -> void: hud.toggle_kitchen(),
		"Craft": func() -> void: hud.toggle_craft(),
		"Spirits": func() -> void: hud.toggle_profiles(),
		"Ledger": func() -> void: hud._toggle_book(),
		"Board": func() -> void: hud.toggle_board(),
		"Map": func() -> void: hud.toggle_map(),
		"Chest": func() -> void: hud.open_storage(str(chest["id"])),
	}
	for name in opens.keys():
		if name == "Chest":
			world.player.global_position = (chest["pos"] as Vector3) + Vector3(0, 0, -1.6)
			shop.player_pos = world.player.global_position
			for i in 10:
				await process_frame
		(opens[name] as Callable).call()
		for i in 3:
			await process_frame
		var panel: Control = _open_panel(hud)
		if panel == null:
			_fail("%s did not open" % name)
			continue
		var inside: Vector2 = panel.get_global_rect().position + Vector2(12, panel.get_global_rect().size.y - 12)
		await _click(inside)
		if not panel.visible:
			_fail("%s closed on a click inside it" % name)
			continue
		var chest_at: Vector2 = world.cam.unproject_position((chest["pos"] as Vector3) + Vector3(0, 0.7, 0))
		var outside := _outside_point(hud, panel, chest_at)
		print("  %s: clicking outside at %s%s" % [name, outside, " (the chest)" if outside == chest_at else ""])
		await _click(outside)
		if panel.visible or hud.menu_open():
			_fail("%s stayed open after a click outside at %s" % [name, outside])
		else:
			print("ok %s closes on an outside click at %s" % [name, outside])
		for i in 6:
			await process_frame
		if hud.menu_scrim.visible:
			_fail("%s: the scrim stayed up with no menu open" % name)
	# Leak check: a click on the chest opens it, unless it is closing a menu.
	world.player.global_position = (chest["pos"] as Vector3) + Vector3(-2.4, 0, -0.6)
	shop.player_pos = world.player.global_position
	for i in 20:
		await process_frame
	var on_chest: Vector2 = world.cam.unproject_position((chest["pos"] as Vector3) + Vector3(0, 0.7, 0))
	print("  chest on screen at ", on_chest)
	await _click(on_chest)
	if not hud.storage_panel.visible:
		_fail("a click on the chest with no menu open did not open it")
	hud.close_menus()
	for i in 6:
		await process_frame
	hud.toggle_map()
	for i in 3:
		await process_frame
	if hud.map_panel.get_global_rect().has_point(on_chest):
		_fail("the chest is behind the Map panel; move the camera")
	await _click(on_chest)
	if hud.map_panel.visible:
		_fail("Map stayed open after a click on the chest")
	elif hud.storage_panel.visible:
		_fail("the click that closed Map also opened the chest")
	else:
		print("ok the click that closes Map does not reach the chest")
	print("CLICK_OUTSIDE_OK" if fails == 0 else "CLICK_OUTSIDE_FAIL %d" % fails)
	quit(0 if fails == 0 else 1)

func _open_panel(hud) -> Control:
	for panel in hud._menus():
		if panel != null and (panel as Control).visible:
			return panel
	return null

# The chest comes first: if the closing click leaked into the world it would open the chest.
func _outside_point(hud, panel: Control, chest_at: Vector2) -> Vector2:
	var view: Vector2 = root.get_visible_rect().size
	for at in [chest_at, Vector2(view.x * 0.5, view.y - 40), Vector2(view.x * 0.62, view.y * 0.5), Vector2(view.x - 330, view.y * 0.5), Vector2(260, view.y * 0.45), Vector2(view.x * 0.5, 110)]:
		if not Rect2(Vector2(20, 100), view - Vector2(40, 140)).has_point(at) or panel.get_global_rect().has_point(at):
			continue
		var over: Control = root.gui_find_control(at) if root.has_method("gui_find_control") else null
		if over == null or over == hud.menu_scrim:
			return at
	return Vector2(view.x * 0.5, view.y - 40)

func _click(at: Vector2) -> void:
	# The world reads the real cursor for clicks on the shop, so move it too.
	Input.warp_mouse(at)
	var move := InputEventMouseMotion.new()
	move.position = at
	move.global_position = at
	Input.parse_input_event(move)
	for pressed in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = at
		ev.global_position = at
		# Left to the main loop to flush at the start of a frame, like real input,
		# so the world sees the attack edge in its own _process.
		Input.parse_input_event(ev)
		for i in 3:
			await process_frame

func _fail(text: String) -> void:
	fails += 1
	print("FAIL ", text)
