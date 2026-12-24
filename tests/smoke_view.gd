extends SceneTree

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var result: String = str(game.session.new_game("kitsune"))
	if result != "ok":
		print("SMOKE_FAIL new game ", result)
		quit(1)
		return
	if int(game.session.ledger.gold) != 0:
		print("SMOKE_FAIL a new game should start with no gold, not ", game.session.ledger.gold)
		quit(1)
		return
	# The checks below buy things with the 1000 gold the game used to hand out.
	game.session.ledger.gold = 1000
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 8:
		await process_frame
	game.session.place_piece("sigil_wood", "meadow", Vector3(16, 0, 12))
	world.build_mode = true
	game.session.camera_mode = "iso"
	game.session.cross_door()
	for i in 4:
		await process_frame
	game.session.camera_mode = "third"
	game.session.travel_to("shop")
	for i in 4:
		await process_frame
	if world.player == null or world.cam == null:
		print("SMOKE_FAIL missing player or camera")
		quit(1)
		return
	var meadow: Node = world.areas["meadow"]
	var ahuizotl: Node = meadow.get_node_or_null("Ahuizotl")
	var dog: Node = meadow.get_node_or_null("BlackDog")
	if ahuizotl == null or ahuizotl.get_node_or_null("model") == null:
		print("SMOKE_FAIL ahuizotl mesh missing")
		quit(1)
		return
	if dog == null or dog.get_node_or_null("model") == null:
		print("SMOKE_FAIL black dog mesh missing")
		quit(1)
		return
	var dog_model: Node3D = dog.get_node("model")
	var az_model: Node3D = ahuizotl.get_node("model")
	if dog_model.scale.y < 0.15 or dog_model.scale.y > 0.8:
		print("SMOKE_FAIL black dog scale ", dog_model.scale)
		quit(1)
		return
	if az_model.scale.y < 1.5 or az_model.scale.y > 4.0:
		print("SMOKE_FAIL ahuizotl scale ", az_model.scale)
		quit(1)
		return
	world.build_mode = false
	await process_frame
	if world.hud.build_scroll.visible:
		print("SMOKE_FAIL build list covers the shop while build mode is off")
		quit(1)
		return
	if not await _press(world, "Order") or not world.hud.catalog.visible:
		print("SMOKE_FAIL Order button")
		quit(1)
		return
	var restock_names := _label_texts(world.hud.catalog_grid)
	if not restock_names.has("Healing Potion") or not restock_names.has("Blossom Wreath") or not restock_names.has("Wooden Charm") or not _has_locked(restock_names) or restock_names.has("Shelf") or not _locked_card_faded(world.hud.catalog_grid, "Wooden Charm"):
		print("SMOKE_FAIL restock tab ", restock_names)
		quit(1)
		return
	if not await _press(world, "Display"):
		print("SMOKE_FAIL Display tab")
		quit(1)
		return
	var shelf_names := _label_texts(world.hud.catalog_grid)
	var shelf_blob := "\n".join(shelf_names)
	if not shelf_names.has("Shelf") or not shelf_names.has("Short shelf") or not shelf_names.has("Display plinth") or shelf_names.has("Wooden Charm") or shelf_names.has("Wall") or shelf_names.has("Counter") or shelf_blob.find("Put items on this") >= 0:
		print("SMOKE_FAIL shelves tab ", shelf_names)
		quit(1)
		return
	if shelf_names[0] != "Shelf":
		print("SMOKE_FAIL shelf is not the first shelves card ", shelf_names[0])
		quit(1)
		return
	if not await _press(world, "Furniture"):
		print("SMOKE_FAIL Furniture tab")
		quit(1)
		return
	var furniture_names := _label_texts(world.hud.catalog_grid)
	if not furniture_names.has("Counter") or furniture_names.has("Shelf") or furniture_names.has("Short shelf") or furniture_names.has("Wooden Charm") or furniture_names.has("Wall"):
		print("SMOKE_FAIL furniture tab ", furniture_names)
		quit(1)
		return
	if not await _press(world, "Farming"):
		print("SMOKE_FAIL Farming tab")
		quit(1)
		return
	var farm_names := _label_texts(world.hud.catalog_grid)
	if not farm_names.has("Small crop plot") or not farm_names.has("Medium crop plot") or not farm_names.has("Large crop plot") or not farm_names.has("Compost bin") or farm_names.has("Shelf"):
		print("SMOKE_FAIL farming tab ", farm_names)
		quit(1)
		return
	if not await _press(world, "Seeds"):
		print("SMOKE_FAIL Seeds tab")
		quit(1)
		return
	var locked_text := "\n".join(_label_texts(world.hud.catalog_grid))
	if locked_text.find("Meadow Herb") < 0 or locked_text.find("Locked") < 0 or not _locked_card_faded(world.hud.catalog_grid, "Meadow Herb seeds"):
		print("SMOKE_FAIL seeds before level 5 ", locked_text)
		quit(1)
		return
	world.session.shop_level = 30
	world.hud._select_catalog_tab("seeds")
	await process_frame
	var seed_names := _label_texts(world.hud.catalog_grid)
	if not seed_names.has("Wheat seeds") or not seed_names.has("Pumpkin seeds") or not seed_names.has("Whisper Mushroom seeds") or seed_names.has("Small crop plot"):
		print("SMOKE_FAIL seeds tab ", seed_names)
		quit(1)
		return
	world.session.ledger.earn(500)
	var tin_before: int = world.session.seed_count(str(world.session.seed_kinds()[0]))
	if not await _press_in(world.hud.catalog_grid, "Buy") or world.session.seed_count(str(world.session.seed_kinds()[0])) != tin_before + world.session.SEED_PACKET:
		print("SMOKE_FAIL buying seeds ", world.session.seeds)
		quit(1)
		return
	world.session.buy_seeds("pumpkin")
	world.session.shop_level = 1
	var plot_res: Dictionary = {}
	for at in [Vector3(-5, 0, 4), Vector3(5, 0, 4), Vector3(-5, 0, -4), Vector3(5, 0, -4)]:
		plot_res = world.session.place_piece("crop_plot_medium", "meadow", at)
		if bool(plot_res["ok"]):
			break
	if not bool(plot_res.get("ok", false)):
		print("SMOKE_FAIL plot placement ", plot_res)
		quit(1)
		return
	world.session.plant_plot(str(plot_res["id"]), "pumpkin")
	world.session.get_piece(str(plot_res["id"]))["plot"]["ripe"] = true
	world.session.view_area = "meadow"
	world.hud.open_farm(str(plot_res["id"]))
	await process_frame
	var plot_text := "\n".join(_label_texts(world.hud.farm_box))
	world.session.view_area = "shop"
	if plot_text.find("Pumpkin is ripe") < 0 or plot_text.find("Farmer") < 0:
		print("SMOKE_FAIL plot panel ", plot_text, " visible ", world.hud.farm_panel.visible, " kids ", world.hud.farm_box.get_child_count(), " area ", world.session.get_piece(str(plot_res["id"])).get("area"))
		quit(1)
		return
	world.hud.close_farm()
	if not world.hud.catalog.visible:
		world.hud._toggle_catalog()
	if not await _press(world, "Goods"):
		print("SMOKE_FAIL Goods tab")
		quit(1)
		return
	restock_names = _label_texts(world.hud.catalog_grid)
	if not restock_names.has("Healing Potion") or not restock_names.has("Blossom Wreath") or not restock_names.has("Wooden Charm") or not _has_locked(restock_names) or restock_names.has("Shelf"):
		print("SMOKE_FAIL restock tab after switch ", restock_names)
		quit(1)
		return
	if not await _press_in(world.hud.catalog, "Close") or world.hud.catalog.visible:
		print("SMOKE_FAIL catalog Close button")
		quit(1)
		return
	if _button_named(world.hud, "Build") != null:
		print("SMOKE_FAIL the top row still has a Build button")
		quit(1)
		return
	if not await _press(world, "Ledger") or not world.hud.notebook.visible:
		print("SMOKE_FAIL Ledger button")
		quit(1)
		return
	var stock_tab := _button_named(world.hud, "Stock")
	if stock_tab == null:
		print("SMOKE_FAIL ledger tabs")
		quit(1)
		return
	stock_tab.pressed.emit()
	await process_frame
	if world.hud.current_page != "stock":
		print("SMOKE_FAIL Stock tab opened ", world.hud.current_page)
		quit(1)
		return
	if not await _press(world, "Ledger") or world.hud.notebook.visible:
		print("SMOKE_FAIL Ledger does not close")
		quit(1)
		return
	if not await _press(world, "Map") or not world.hud.map_panel.visible:
		print("SMOKE_FAIL Map button")
		quit(1)
		return
	if not await _press(world, "Map") or world.hud.map_panel.visible:
		print("SMOKE_FAIL Map button does not close")
		quit(1)
		return
	var mode_before: String = str(game.session.camera_mode)
	var cam_button: Button = world.hud.camera_button
	if _button_named(world.hud, "Camera") != null or cam_button == null or cam_button.text != "":
		print("SMOKE_FAIL the camera switch should be an icon by the clock, not a Camera tab")
		quit(1)
		return
	cam_button.pressed.emit()
	await process_frame
	if str(game.session.camera_mode) == mode_before:
		print("SMOKE_FAIL Camera button")
		quit(1)
		return
	var jump := _button_named(world.hud, "Jump")
	if jump == null:
		print("SMOKE_FAIL Jump button")
		quit(1)
		return
	jump.button_down.emit()
	if not game.touch_down("jump"):
		print("SMOKE_FAIL Jump does not register")
		quit(1)
		return
	jump.button_up.emit()
	if not await _press(world, "Menu") or not world.paused or not world.hud.pause_panel.visible:
		print("SMOKE_FAIL Menu button")
		quit(1)
		return
	if not await _press(world, "Resume") or world.paused:
		print("SMOKE_FAIL Resume button")
		quit(1)
		return
	game.session.player_pos = Vector3(0, 0, -4.4)
	world._teleport_player()
	var shut: bool = bool(game.session.get_piece(game.session.front_door_id).get("open", false))
	if not await _press(world, "Door") or bool(game.session.get_piece(game.session.front_door_id).get("open", false)) == shut:
		print("SMOKE_FAIL Door button did not open the front door")
		quit(1)
		return
	game.session.player_pos = game.session.get_piece(game.session.portal_id)["pos"] + Vector3(0, 0, -1.4)
	world._teleport_player()
	if not await _press(world, "Door") or str(game.session.view_area) != "meadow":
		print("SMOKE_FAIL meadow door ", game.session.view_area)
		quit(1)
		return
	game.session.player_pos = game.session.meadow_gate + Vector3(0, 0, 1.3)
	world._teleport_player()
	if not await _press(world, "Door") or str(game.session.view_area) != "shop":
		print("SMOKE_FAIL return door ", game.session.view_area)
		quit(1)
		return
	var spin := Stepper.new(1, 20, 2)
	world.hud._buy_stock("healing_potion", spin)
	spin.free()
	if game.session.deliveries.is_empty():
		print("SMOKE_FAIL stock buy")
		quit(1)
		return
	var box: Dictionary = game.session.deliveries[0]
	game.session.player_pos = box["pos"] + Vector3(1.2, 0, 0)
	world._teleport_player()
	var origin: Vector3 = box["pos"] + Vector3(0, 1.6, 1.2)
	var aim: Vector3 = box["pos"] + Vector3(0, 0.4, 0)
	var pick: Dictionary = world._pick_along(origin, (aim - origin).normalized())
	if str(pick.get("kind", "")) != "box":
		print("SMOKE_FAIL click did not hit the box ", pick)
		quit(1)
		return
	world._resolve_pick(pick, box["pos"])
	if game.session.carried_box == "":
		print("SMOKE_FAIL click did not pick up the box")
		quit(1)
		return
	var shelf: Dictionary = game.session.get_piece(game.session.shelf_id)
	var before_n: int = game.session.ledger.count("loc:" + game.session.shelf_id, "healing_potion")
	game.session.player_pos = shelf["pos"] + Vector3(0, 0, 1.4)
	world._teleport_player()
	var origin2: Vector3 = shelf["pos"] + Vector3(0, 2.0, 1.6)
	var aim2: Vector3 = shelf["pos"] + Vector3(0, 0.8, 0)
	var pick2: Dictionary = world._pick_along(origin2, (aim2 - origin2).normalized())
	if str(pick2.get("kind", "")) != "shelf":
		print("SMOKE_FAIL click did not hit the shelf ", pick2)
		quit(1)
		return
	world._resolve_pick(pick2, shelf["pos"])
	await process_frame
	if not world.hud.shelf_numbers.visible or world.hud.shelf_rows.size() != 3:
		print("SMOKE_FAIL tapping a shelf with a box did not show its three numbers")
		quit(1)
		return
	if not await _press_in(world.hud.shelf_numbers, "1"):
		print("SMOKE_FAIL shelf number 1 button")
		quit(1)
		return
	for i in 900:
		if game.session.ledger.count("loc:" + game.session.shelf_id, "healing_potion") >= before_n + 2:
			break
		await process_frame
	if game.session.ledger.count("loc:" + game.session.shelf_id, "healing_potion") < before_n + 2:
		print("SMOKE_FAIL shelf was not restocked")
		quit(1)
		return
	if game.session.carried_box != "":
		game.session.drop_carried(shelf["pos"] + Vector3(1.6, 0, 1.6))
	world._resolve_pick(pick2, shelf["pos"])
	await process_frame
	var back := _button_named(world.hud.shelf_numbers, "Return")
	if back == null or not back.visible:
		print("SMOKE_FAIL empty hands did not offer Return on the stocked shelf")
		quit(1)
		return
	await process_frame
	var rects: Array = []
	for child in world.hud.shelf_numbers.get_children():
		if child is Button and child.visible:
			rects.append((child as Button).get_global_rect())
	for a in rects.size():
		for b in range(a + 1, rects.size()):
			if (rects[a] as Rect2).intersects(rects[b]):
				print("SMOKE_FAIL shelf buttons overlap ", rects[a], " ", rects[b])
				quit(1)
				return
	if world.hud.alerts.get_global_rect().intersects(world.hud.spirit_button.get_global_rect()):
		print("SMOKE_FAIL alerts overlap the Pick a spirit button ", world.hud.alerts.get_global_rect(), " ", world.hud.spirit_button.get_global_rect())
		quit(1)
		return
	world.hud.close_shelf_numbers()
	world.piece_sig = ""
	world._sync_pieces()
	await process_frame
	await process_frame
	var rack := world.areas["shop"].get_node_or_null("piece_" + game.session.shelf_id) as Node3D
	var shown := 0 if rack == null else _named_prefix(rack, "good_")
	if shown < 2:
		print("SMOKE_FAIL stocked charms are not sitting on the shelf ", shown)
		quit(1)
		return
	var chest: Dictionary = {}
	for piece in game.session.pieces:
		if str(piece["area"]) == "shop" and piece.has("storage"):
			chest = piece
	if game.session.carried_box != "":
		game.session.drop_carried(shelf["pos"] + Vector3(1.6, 0, 1.6))
	var crate: Dictionary = game.session.order_stock_boxes("healing_potion", 1)
	game.session.grab_box(str(crate["id"]))
	game.session.player_pos = chest["pos"] + Vector3(-1.4, 0, 0)
	world._teleport_player()
	var origin3: Vector3 = chest["pos"] + Vector3(-1.6, 1.8, 0)
	var aim3: Vector3 = chest["pos"] + Vector3(0, 0.7, 0)
	var pick3: Dictionary = world._pick_along(origin3, (aim3 - origin3).normalized())
	if str(pick3.get("kind", "")) != "storage":
		print("SMOKE_FAIL click did not hit the chest ", pick3)
		quit(1)
		return
	world._resolve_pick(pick3, chest["pos"])
	if game.session.carried_box != "" or game.session.ledger.count("loc:" + str(chest["id"]), "healing_potion") != 12:
		print("SMOKE_FAIL tapping the chest did not store the box")
		quit(1)
		return
	world._resolve_pick(pick3, chest["pos"])
	await process_frame
	if not world.hud.storage_panel.visible:
		print("SMOKE_FAIL tapping the chest with empty hands did not open it")
		quit(1)
		return
	if not await _press_in(world.hud.storage_panel, "Take a box"):
		print("SMOKE_FAIL chest Take a box button")
		quit(1)
		return
	var from_chest: Dictionary = game.session.get_delivery(game.session.carried_box)
	if str(from_chest.get("item", "")) != "healing_potion" or int(from_chest.get("qty", 0)) != 12:
		print("SMOKE_FAIL Take a box did not hand over the potions ", from_chest)
		quit(1)
		return
	world.hud.close_storage()
	game.session.drop_carried(chest["pos"] + Vector3(-1.6, 0, 1.4))
	game.session.raise_level()
	await process_frame
	if not world.hud.spirit_picker.visible:
		print("SMOKE_FAIL leveling up did not open the spirit picker")
		quit(1)
		return
	var choices := 0
	for card in world.hud.spirit_grid.get_children():
		if _button_named(card, "Choose") != null:
			choices += 1
	if choices != game.session.spirits.size() - game.session.owned.size():
		print("SMOKE_FAIL spirit picker shows ", choices, " choices")
		quit(1)
		return
	if not await _press_in(world.hud.spirit_grid, "Choose"):
		print("SMOKE_FAIL spirit Choose button")
		quit(1)
		return
	await process_frame
	if game.session.owned.size() != 2 or game.session.grants_pending != 0 or world.hud.spirit_picker.visible:
		print("SMOKE_FAIL choosing a spirit ", game.session.owned, " pending ", game.session.grants_pending, " open ", world.hud.spirit_picker.visible)
		quit(1)
		return
	var hired: Dictionary = game.session.get_worker_by_spirit(str(game.session.owned[1]))
	if str(hired.get("role", "")) != "restock":
		print("SMOKE_FAIL the second spirit is not a restocker ", hired.get("role", ""))
		quit(1)
		return
	game.session.raise_level()
	await process_frame
	if not world.hud.spirit_picker.visible or not await _press_in(world.hud.spirit_picker, "Later"):
		print("SMOKE_FAIL the next level did not offer a spirit")
		quit(1)
		return
	await process_frame
	if world.hud.spirit_picker.visible or not world.hud.spirit_button.visible:
		print("SMOKE_FAIL Later did not leave a Choose spirit button")
		quit(1)
		return
	# The spirit world is built when the shaman first goes there.
	var came_from := str(game.session.view_area)
	game.session.travel_to("meadow")
	world._teleport_player()
	var wait_frames := 0
	while world.spirit_chunks.is_empty() and wait_frames < 3000:
		await process_frame
		wait_frames += 1
	for _i in 4:
		await process_frame
	var grown := 0
	var painted := 0
	var timbered := 0
	var rocky := 0
	var home_plants := 0
	for plant in game.session.plants:
		if game.session.plant_world(plant) != game.session.current_world_id():
			continue
		home_plants += 1
		# In a generated spirit world the plants live under their chunk.
		var node: Node3D = world.plant_nodes.get(str(plant["id"]), null)
		if node == null or not is_instance_valid(node):
			continue
		grown += 1
		var art: Node = node.get_node_or_null("art")
		var spec: Dictionary = game.session.content["plants"].get(str(plant["kind"]), {})
		if str(spec.get("art", "")) == "rock" and art != null and art.get_node_or_null("model") != null:
			rocky += 1
		elif art is Sprite3D and (art as Sprite3D).texture != null:
			painted += 1
		elif art != null and art.get_node_or_null("model") != null:
			if str(spec.get("art", "")) == "tree":
				timbered += 1
			else:
				painted += 1
		elif art != null and str(spec.get("art", "")) == "rock" and art.get_child_count() >= 1:
			rocky += 1
	if home_plants < 30 or grown != home_plants or painted + timbered + rocky != grown or timbered < 4 or rocky < 6:
		print("SMOKE_FAIL otherworld vegetation ", grown, "/", home_plants, " sprites ", painted, " trees ", timbered, " rocks ", rocky)
		quit(1)
		return
	game.session.travel_to(came_from)
	world._teleport_player()
	for _i in 3:
		await process_frame
	game.session.shop_level = 30
	if not await _press(world, "Gather") or not world.hud.gather_panel.visible:
		print("SMOKE_FAIL Gather button")
		quit(1)
		return
	world.hud.refresh()
	if world.hud.gather_grid.get_child_count() != game.session.workers.size():
		print("SMOKE_FAIL gather tab shows ", world.hud.gather_grid.get_child_count(), " cards for ", game.session.workers.size(), " spirits")
		quit(1)
		return
	var first_card: Node = world.hud.gather_grid.get_child(0)
	var gatherer: Dictionary = game.session.workers[0]
	if not await _press_in(first_card, "Change"):
		print("SMOKE_FAIL gather change button")
		quit(1)
		return
	first_card = world.hud.gather_grid.get_child(0)
	if not await _press_in(first_card, "Crystal Lantern"):
		print("SMOKE_FAIL gather product button")
		quit(1)
		return
	first_card = world.hud.gather_grid.get_child(0)
	if not await _press_in(first_card, "Send"):
		print("SMOKE_FAIL Send button")
		quit(1)
		return
	if str(gatherer.get("role", "")) != "forage" or str(gatherer["forage"]["product"]) != "lantern":
		print("SMOKE_FAIL sending a gatherer ", gatherer.get("role", ""), " ", gatherer.get("forage", {}))
		quit(1)
		return
	world.hud.refresh()
	first_card = world.hud.gather_grid.get_child(0)
	if _button_named(first_card, "Call back") == null or not str(_label_texts(first_card)).contains("Raw Crystal"):
		print("SMOKE_FAIL gather card after sending ", _label_texts(first_card))
		quit(1)
		return
	world.hud.toggle_gather()
	if not await _press(world, "Kitchen") or not world.hud.stove_panel.visible:
		print("SMOKE_FAIL Kitchen button")
		quit(1)
		return
	world.hud.refresh()
	var stove: Dictionary = game.session.stoves()[0]
	if not str(_label_texts(world.hud.stove_panel)).contains("Meadow Herb ×1 + Wildflower ×1") and not str(_button_texts(world.hud.stove_panel)).contains("Meadow Herb ×1 + Wildflower ×1"):
		print("SMOKE_FAIL stove panel recipe ", _button_texts(world.hud.stove_panel))
		quit(1)
		return
	if not await _press_in(world.hud.stove_panel, "Cook here"):
		print("SMOKE_FAIL Cook here button")
		quit(1)
		return
	world.hud.refresh()
	var chef: Dictionary = game.session.stove_cook(str(stove["id"]))
	if chef.is_empty() or _button_named(world.hud.stove_panel, "Dismiss") == null:
		print("SMOKE_FAIL assigning a cook from the stove panel")
		quit(1)
		return
	var shop_root: Node = world.areas["shop"]
	if shop_root.get_node_or_null("piece_" + str(stove["id"])) == null or not world.stove_glow.has(str(stove["id"])):
		print("SMOKE_FAIL the stove has no model in the kitchen ", shop_root.get_node_or_null("piece_" + str(stove["id"])) != null, " glow ", world.stove_glow.keys(), " id ", stove["id"], " shown ", world.shown_area)
		quit(1)
		return
	world.hud.close_stove()
	if not await _press(world, "Spirits") or not world.hud.profile_panel.visible:
		print("SMOKE_FAIL Spirits button")
		quit(1)
		return
	world.hud.refresh()
	var profile_text := str(_label_texts(world.hud.profile_panel))
	for want in ["Gathering", "Chopping", "Digging", "Mining", "Cooking", "Farming", "Charisma", "Speed", "Health", "Strength", "/ 99", "Total level"]:
		if not profile_text.contains(want):
			print("SMOKE_FAIL profile is missing ", want, " ", profile_text.substr(0, 300))
			quit(1)
			return
	var badges: Array = world.hud.profile_panel.find_children("JobBadge", "TextureRect", true, false)
	if badges.size() != game.session.workers.size():
		print("SMOKE_FAIL the spirit tabs show %d job badges for %d spirits" % [badges.size(), game.session.workers.size()])
		quit(1)
		return
	for i in badges.size():
		var badge: TextureRect = badges[i]
		var want_job: String = game.session.job_of(game.session.workers[i])
		if badge.texture == null or str(badge.get_meta("job", "")) != want_job:
			print("SMOKE_FAIL the tab for %s shows the %s badge, not %s" % [game.session.workers[i]["name"], badge.get_meta("job", ""), want_job])
			quit(1)
			return
	var job_button: Button = world.hud.profile_panel.find_child("JobButton", true, false)
	var first: Dictionary = game.session.get_worker(world.hud.profile_id)
	if job_button == null or not job_button.text.begins_with(game.session.job_name(game.session.job_of(first))):
		print("SMOKE_FAIL the profile has no job button showing the job")
		quit(1)
		return
	job_button.pressed.emit()
	await process_frame
	world.hud.refresh()
	var none_button: Button = null
	for b in world.hud.profile_panel.find_children("*", "Button", true, false):
		if str(b.text).begins_with("No job\n"):
			none_button = b
	if none_button == null:
		print("SMOKE_FAIL the job button does not list the jobs")
		quit(1)
		return
	var staffed := {}
	for other in game.session.workers:
		var held: String = game.session.job_of(other)
		staffed[held] = int(staffed.get(held, 0)) + 1
	for choice in game.session.job_choices(first):
		var jid := str(choice["id"])
		if not game.session.job_has_work(jid):
			continue
		var job_choice: Button = world.hud.profile_panel.find_child("Job_" + jid, true, false)
		var want_count: String = world.hud.job_count_text(jid, int(staffed.get(jid, 0)))
		if job_choice == null or not str(job_choice.text).ends_with("\n" + want_count):
			print("SMOKE_FAIL the %s job does not say how many spirits are on it (%s): %s" % [jid, want_count, job_choice.text if job_choice != null else "no button"])
			quit(1)
			return
	none_button.pressed.emit()
	await process_frame
	world.hud.refresh()
	job_button = world.hud.profile_panel.find_child("JobButton", true, false)
	if str(first.get("role", "")) != "none" or job_button == null or not job_button.text.begins_with("No job"):
		print("SMOKE_FAIL picking No job from the profile")
		quit(1)
		return
	game.session.set_spirit_job(str(first["id"]), "shopkeep")
	world.hud.close_profiles()
	var keeper: Dictionary = game.session.workers[0]
	var kpos: Vector3 = keeper["pos"]
	game.session.player_pos = kpos + Vector3(0, 0, 3.4)
	world.player.global_position = game.session.player_pos
	var to_keeper: Vector3 = kpos - game.session.player_pos
	world.yaw = atan2(-to_keeper.x, -to_keeper.z)
	world.pitch = -0.25
	for _i in 6:
		await process_frame
	var hold_spot: Vector2 = world.cam.unproject_position(world._actor_node(str(keeper["id"])).global_position + Vector3(0, 0.75, 0))
	if world.spirit_at(hold_spot) != str(keeper["id"]):
		print("SMOKE_FAIL no spirit under the finger at ", hold_spot)
		quit(1)
		return
	var press := InputEventScreenTouch.new()
	press.position = hold_spot
	press.pressed = true
	world._unhandled_input(press)
	await create_timer(0.25).timeout
	if world.hud.profile_panel.visible:
		print("SMOKE_FAIL the profile opened before the hold finished")
		quit(1)
		return
	await create_timer(0.5).timeout
	if not world.hud.profile_panel.visible or world.hud.profile_id != str(keeper["id"]):
		print("SMOKE_FAIL holding a spirit did not open its profile ", world.hold_at, " ", world.hold_t, " ", world.hold_fired, " ", world.paused, " ", world.edit_mode, " ", world.spirit_at(hold_spot), " ", world.is_processing())
		quit(1)
		return
	var lift := InputEventScreenTouch.new()
	lift.position = hold_spot
	lift.pressed = false
	world._unhandled_input(lift)
	await process_frame
	if not world.hud.profile_panel.visible:
		print("SMOKE_FAIL letting go closed the profile")
		quit(1)
		return
	world.hud.close_profiles()
	var drag_press := InputEventScreenTouch.new()
	drag_press.position = hold_spot
	drag_press.pressed = true
	world._unhandled_input(drag_press)
	var drag := InputEventScreenDrag.new()
	drag.position = hold_spot + Vector2(80, 0)
	drag.relative = Vector2(80, 0)
	world._unhandled_input(drag)
	await create_timer(0.7).timeout
	if world.hud.profile_panel.visible:
		print("SMOKE_FAIL dragging off the spirit still opened the profile")
		quit(1)
		return
	drag_press.pressed = false
	world._unhandled_input(drag_press)
	if not await _board_scroll(world, game):
		quit(1)
		return
	if not await _stock_quickly(world, game):
		quit(1)
		return
	if not await _touch_use(world, game):
		quit(1)
		return
	if not await _menus_on_top(world, game):
		quit(1)
		return
	if not await _fight_screen(world, game):
		quit(1)
		return
	print("SMOKE_OK area=", game.session.view_area, " dog=", dog_model.scale, " ahuizotl=", az_model.scale)
	quit(0)

func _board_scroll(world, game) -> bool:
	var session = game.session
	var posted := 0
	for tpl in session.content["commission_board"]["templates"]:
		if posted >= 8:
			break
		session._post_commission(tpl, {"type": "villager", "label": "Hana, a villager"}, true)
		posted += 1
	world.hud.toggle_board()
	if not world.hud.board_panel.visible:
		print("SMOKE_FAIL board did not open")
		return false
	for _i in 4:
		await process_frame
	var scroll: ScrollContainer = world.hud.board_panel.get_node("board_scroll")
	if scroll.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		print("SMOKE_FAIL board still scrolls sideways")
		return false
	if world.hud.board_box.get_combined_minimum_size().x > scroll.size.x + 24:
		print("SMOKE_FAIL board is wider than the panel ", world.hud.board_box.get_combined_minimum_size().x, " ", scroll.size.x)
		return false
	var intro: Node = world.hud.board_box.get_child(0)
	if intro is Label and (intro as Label).mouse_filter != Control.MOUSE_FILTER_IGNORE:
		print("SMOKE_FAIL board text still eats the drag")
		return false
	var max_scroll := int(scroll.get_v_scroll_bar().max_value - scroll.get_v_scroll_bar().page)
	if max_scroll < 40:
		print("SMOKE_FAIL board scroll range ", max_scroll, " content ", world.hud.board_box.size.y, " view ", scroll.size.y)
		return false
	var target := mini(160, max_scroll - 60)
	scroll.scroll_vertical = target
	await process_frame
	var placed := int(scroll.scroll_vertical)
	if placed < 40:
		print("SMOKE_FAIL board would not scroll ", placed, " ", max_scroll)
		return false
	var when := _board_clock_label(world.hud.board_box)
	if when == null:
		print("SMOKE_FAIL board has no deadline line")
		return false
	var before_text := when.text
	var child_count: int = world.hud.board_box.get_child_count()
	session.game_seconds += 3700.0
	world.hud.refresh_board()
	for _j in 3:
		await process_frame
	if int(scroll.scroll_vertical) < placed - 4:
		print("SMOKE_FAIL clock jump reset the board scroll ", scroll.scroll_vertical, " ", placed)
		return false
	if world.hud.board_box.get_child_count() != child_count:
		print("SMOKE_FAIL clock jump rebuilt the board")
		return false
	if when.text == before_text:
		print("SMOKE_FAIL deadline line did not move ", before_text)
		return false
	world.hud.board_sig = ""
	world.hud.refresh_board()
	for _k in 4:
		await process_frame
	if int(scroll.scroll_vertical) < placed - 4:
		print("SMOKE_FAIL rebuilding the board reset the scroll ", scroll.scroll_vertical, " ", placed)
		return false
	# A finger can drag the board from a card, and the card's button does not fire.
	world.hud.spirit_picker.visible = false
	var middle := scroll.get_global_rect().get_center()
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = middle
	root.push_input(down, true)
	for lift in [20.0, 180.0]:
		var motion := InputEventMouseMotion.new()
		motion.position = middle - Vector2(0, lift)
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		root.push_input(motion, true)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.position = middle - Vector2(0, 180)
	root.push_input(up, true)
	await process_frame
	if int(scroll.scroll_vertical) <= placed + 20:
		print("SMOKE_FAIL dragging the board did not scroll ", scroll.scroll_vertical, " ", placed)
		return false
	var cid: String = game.session.offer_consultation("quiet_cleanse")
	if cid == "":
		print("SMOKE_FAIL no cleansing to open")
		return false
	if game.session.accept_commission(cid) != "ok":
		print("SMOKE_FAIL cleansing would not be accepted")
		return false
	var spirit_name := str(game.session.workers[0]["name"])
	var wid := str(game.session.workers[0]["id"])
	if game.session.assign_commission(cid, wid) != "ok":
		print("SMOKE_FAIL cleansing would not take the starter spirit")
		return false
	world.hud._open_job(cid)
	for _n in 3:
		await process_frame
	if _button_named(world.hud.board_box, "With %s: Draw the circle" % spirit_name) != null:
		print("SMOKE_FAIL the rite is still on the consultation ", _button_texts(world.hud.board_box))
		return false
	var later: Array = _label_texts(world.hud.board_box)
	if later.has("The rite") or later.has("Then  ·  Lay the salt"):
		print("SMOKE_FAIL the rite section is still showing ", later)
		return false
	var held := _button_named(world.hud.board_box, "Put 1 more Dried Herb in a chest")
	if held == null or not held.disabled:
		print("SMOKE_FAIL the hand-over does not wait on the herb ", _button_texts(world.hud.board_box))
		return false
	var bundle := ""
	for tpl in session.content["commission_board"]["templates"]:
		if str(tpl["id"]) == "herb_bundle":
			bundle = session._post_commission(tpl, {"type": "villager", "label": "Hana, a villager"}, true)
	if session.accept_commission(bundle) != "ok":
		print("SMOKE_FAIL the herb bundle would not be accepted")
		return false
	var chest: Dictionary = session._first_kind("storage")
	session.grant("loc:" + str(chest["id"]), "herb", 6)
	world.hud.refresh()
	var ready: int = session.commission_ready_count()
	if ready < 1 or world.hud.board_badge_panel == null or not world.hud.board_badge_panel.visible:
		print("SMOKE_FAIL the board tab did not mark a finished commission")
		return false
	if world.hud.board_badge.text != str(ready) or world.hud.board_button.text != "Board":
		print("SMOKE_FAIL the board badge count is wrong ", world.hud.board_badge.text, " ", ready)
		return false
	world.hud.toggle_board()
	return true

# Before each of the checks below: no menu open, not paused, empty hands.
func _settle(world, game) -> void:
	world.hud.close_menus()
	if world.paused:
		world.hud.show_pause(false)
	if game.session.carried_box != "":
		game.session.drop_carried(game.session.player_pos)

# Stocking a board used to rebuild every piece in every area for each good
# placed, and took 2.6 seconds for twelve. Now only that shelf is rebuilt and
# a board fills in about a second.
func _stock_quickly(world, game) -> bool:
	var session = game.session
	_settle(world, game)
	session.travel_to("shop")
	var shelf: Dictionary = session.get_piece(session.shelf_id)
	session.ledger.locations.erase("loc:" + str(shelf["id"]))
	session._ensure_boards(shelf)
	for board in shelf["display"]["boards"]:
		board["item"] = ""
		board["qty"] = 0
	for _i in 3:
		await process_frame
	var other: Node = null
	for child in world.areas["shop"].get_children():
		if str(child.name).begins_with("piece_") and str(child.name) != "piece_" + str(shelf["id"]) and str(child.name) != "piece_dressing":
			other = child
			break
	var box: Dictionary = session._stock_box_from("healing_potion", 12, session.player_pos)
	box["carried"] = true
	session.deliveries.append(box)
	session.carried_box = str(box["id"])
	session.player_pos = (shelf["pos"] as Vector3) + Vector3(1.5, 0, 0)
	world._teleport_player()
	await process_frame
	world.stock_chosen_board(str(shelf["id"]), 0)
	var waited := 0.0
	var grew_in_place := true
	while (session.carried_box != "" or not world.stock_flights.is_empty()) and waited < 5.0:
		await process_frame
		waited += root.get_process_delta_time()
		for flight in world.stock_flights:
			if (flight["node"] as Node3D).global_position.distance_to(flight["to"]) > 0.01:
				grew_in_place = false
	if not grew_in_place:
		print("SMOKE_FAIL stocked goods should grow in their spot on the shelf, not fly there")
		return false
	var qty := int(session.get_piece(session.shelf_id)["display"]["boards"][0].get("qty", 0))
	if qty != 12 or waited > 1.6:
		print("SMOKE_FAIL stocking twelve goods took %.2f s and placed %d (carried %s left %s, flights %d, paused %s)" % [waited, qty, session.carried_box, str(session.get_delivery(session.carried_box).get("qty", "?")), world.stock_flights.size(), world.paused])
		return false
	if other == null or not is_instance_valid(other) or other.is_queued_for_deletion():
		print("SMOKE_FAIL stocking a shelf rebuilt other furniture too")
		return false
	# With empty hands, a shelf's number opens what is on it and its price.
	world.hud.open_shelf_numbers(str(shelf["id"]))
	for _i in 3:
		await process_frame
	world.hud._press_shelf_number(0)
	for _i in 3:
		await process_frame
	var info: PanelContainer = world.hud.shelf_info
	if not info.visible:
		print("SMOKE_FAIL tapping shelf 1 did not show its item")
		return false
	var field := info.find_child("PriceField", true, false) as LineEdit
	var before: int = session.price_of("healing_potion")
	if field == null or field.text != str(before):
		print("SMOKE_FAIL the shelf card does not show the price")
		return false
	(info.find_child("PriceUp", true, false) as Button).pressed.emit()
	for _i in 2:
		await process_frame
	field = info.find_child("PriceField", true, false) as LineEdit
	if session.price_of("healing_potion") != before + 1 or field.text != str(before + 1):
		print("SMOKE_FAIL the price arrow did not raise the price: %d -> %d" % [before, session.price_of("healing_potion")])
		return false
	world.hud._type_shelf_price("healing_potion", str(before))
	if session.price_of("healing_potion") != before:
		print("SMOKE_FAIL typing a price did not set it")
		return false
	world.hud.close_shelf_numbers()
	return true

# One press of an on-screen hold button, the way a finger lands and lifts.
func _use(button: Button) -> void:
	await process_frame
	button.button_down.emit()
	await process_frame
	button.button_up.emit()
	await process_frame

# A real click through the viewport, so the topmost control under it gets it.
func _click(at: Vector2) -> void:
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		ev.position = at
		ev.global_position = at
		root.push_input(ev, true)
		await process_frame

# Use is the E key for a finger. Found by playing 1.3.6 with taps only: the
# summoning circle and the deposit square answered to nothing on the screen.
func _touch_use(world, game) -> bool:
	var session = game.session
	var hud = world.hud
	_settle(world, game)
	var use := _button_named(hud, "Use")
	if use == null:
		print("SMOKE_FAIL no Use button on the touch pad")
		return false
	# The summoning circle: set an item on the center rock, then lift it back.
	session.travel_to("meadow")
	var center: Vector3 = session.circle_spots()["center"]
	session.player_pos = center + Vector3(0.6, 0, 0.5)
	world._teleport_player()
	var herb: Dictionary = session._stock_box_from("dried_herb", 1, session.player_pos)
	herb["carried"] = true
	session.deliveries.append(herb)
	session.carried_box = str(herb["id"])
	for _i in 4:
		await process_frame
	if world.near_circle != "set" or world.use_hint() != "Put it on the circle":
		print("SMOKE_FAIL no hint at the summoning circle: ", world.near_circle, " / ", world.use_hint())
		return false
	await _use(use)
	if str(session.circle_center) != "dried_herb" or session.carried_box != "":
		print("SMOKE_FAIL Use did not set the herb on the center rock: ", session.circle_center, " ", hud.toast_label.text)
		return false
	for _i in 2:
		await process_frame
	if world.near_circle != "lift" or world.use_hint() != "Pick it back up":
		print("SMOKE_FAIL no hint for lifting an item off the circle: ", world.near_circle, " / ", world.use_hint())
		return false
	await _use(use)
	if session.carried_box == "" or str(session.circle_center) != "":
		print("SMOKE_FAIL Use did not lift the herb back off the rock: ", hud.toast_label.text)
		return false
	# The deposit square answers Use while the box is still in hand.
	session.travel_to("shop")
	session.player_pos = session.get_piece(session.deposit_id)["pos"]
	world._teleport_player()
	for _i in 4:
		await process_frame
	if not world.near_deposit or world.use_hint() != "Send this box":
		print("SMOKE_FAIL no hint on the deposit square: ", world.near_deposit, " / ", world.use_hint())
		return false
	hud.toast("")
	await _use(use)
	if not hud.toast_label.text.begins_with("The square"):
		print("SMOKE_FAIL Use did not reach the deposit square: ", hud.toast_label.text)
		return false
	session.drop_carried(session.player_pos)
	return true

# The pause menu and the Map used to open underneath the panels built after
# them, where nothing could be seen or tapped.
func _menus_on_top(world, game) -> bool:
	var hud = world.hud
	_settle(world, game)
	hud.toggle_gather()
	await process_frame
	if not hud.gather_panel.visible or not await _press(world, "Menu") or not world.paused:
		print("SMOKE_FAIL Menu did not pause with Gather open")
		return false
	await process_frame
	var resume := _button_named(hud.pause_panel, "Resume")
	await _click(resume.get_global_rect().get_center())
	if world.paused:
		print("SMOKE_FAIL the pause menu is underneath Gather: a tap on Resume did not reach it")
		hud.show_pause(false)
		return false
	# Each tab in the top row replaces whatever menu was open.
	hud.open_profile("")
	await process_frame
	if not await _press(world, "Map") or not hud.map_panel.visible or hud.profile_panel.visible:
		print("SMOKE_FAIL Map opened without putting Spirits away")
		return false
	if not await _press(world, "Order") or not hud.catalog.visible or hud.map_panel.visible:
		print("SMOKE_FAIL Order opened without putting the Map away")
		return false
	hud.toggle_gather()
	await process_frame
	if not await _press(world, "Ledger") or not hud.notebook.visible or hud.gather_panel.visible:
		print("SMOKE_FAIL Ledger opened without putting Gather away")
		return false
	hud.toggle_gather()
	await process_frame
	if not await _press(world, "Map") or not hud.map_panel.visible or hud.gather_panel.visible or hud.notebook.visible:
		print("SMOKE_FAIL Map opened without putting Gather away")
		return false
	if not await _press(world, "Gather") or not hud.gather_panel.visible or hud.map_panel.visible:
		print("SMOKE_FAIL Gather opened without putting the Map away")
		return false
	hud.toggle_map()
	await process_frame
	if not await _press(world, "Spirits") or not hud.profile_panel.visible or hud.map_panel.visible:
		print("SMOKE_FAIL Spirits opened without putting the Map away")
		return false
	hud.close_menus()
	return true

# A guardian fight, started the way the Map starts it. After it ends the shaman
# stands still until the result is dismissed, and only E used to do that.
func _fight_screen(world, game) -> bool:
	var session = game.session
	var hud = world.hud
	_settle(world, game)
	var use := _button_named(hud, "Use")
	hud.toast("")
	hud._face_region("meadow")
	if not bool(session.combat.get("active", false)):
		print("SMOKE_FAIL the guardian fight did not start: ", hud.toast_label.text)
		return false
	if hud.toast_label.visible and hud.toast_label.text == "ok":
		print("SMOKE_FAIL starting a fight shows a bare ok")
		return false
	for _i in 4:
		await process_frame
	var ring := 16.0 * 0.62
	for i in 8:
		var prop: Node = world.areas["expedition"].get_node_or_null("impact_tree_%d" % i)
		if prop == null or not prop.has_meta("fitted_size"):
			print("SMOKE_FAIL the arena is missing a prop on its ring: ", i)
			return false
		var across: Vector3 = prop.get_meta("fitted_size")
		if maxf(across.x, across.z) * 0.5 > ring - 6.0:
			print("SMOKE_FAIL an arena prop reaches into the middle of the fight: ", prop.name, " ", across)
			return false
	var status_lines := 0
	for child in hud.combat_box.find_children("*", "Label", true, false):
		if child.is_visible_in_tree() and not child.is_queued_for_deletion():
			status_lines += 1
			if (child as Label).size.y > 60.0:
				print("SMOKE_FAIL the fight status wraps one letter to a line: ", (child as Label).text, " ", (child as Label).size)
				return false
	if not hud.combat_box.visible or status_lines < 2 or hud.combat_box.size.x < 300.0:
		print("SMOKE_FAIL the fight status has no width: ", hud.combat_box.size, " lines ", status_lines)
		return false
	session.combat["party"][0]["hp"] = 0
	session.combat["party"][0]["alive"] = false
	for _i in 4:
		await process_frame
	if str(session.combat.get("result", "")) != "defeat" or world.use_hint() != "Go on":
		print("SMOKE_FAIL the lost fight did not end with its hint: ", session.combat.get("result", ""), " / ", world.use_hint())
		return false
	await _use(use)
	if str(session.combat.get("result", "")) != "":
		print("SMOKE_FAIL Use did not leave the fight result")
		return false
	return true

func _board_clock_label(node: Node) -> Label:
	if node.has_meta("board_clock") and node is Label and str(node.get_meta("board_clock")) != "ward":
		return node as Label
	for child in node.get_children():
		var found: Label = _board_clock_label(child)
		if found != null:
			return found
	return null

func _named_prefix(node: Node, prefix: String) -> int:
	var n := 0
	if str(node.name).begins_with(prefix):
		n += 1
	for child in node.get_children():
		n += _named_prefix(child, prefix)
	return n

func _press(world, text: String) -> bool:
	var button := _button_named(world.hud, text)
	if button == null:
		return false
	button.pressed.emit()
	await process_frame
	return true

func _press_in(parent: Node, text: String) -> bool:
	var button := _button_named(parent, text)
	if button == null:
		return false
	button.pressed.emit()
	await process_frame
	return true

func _has_locked(names: Array) -> bool:
	for name in names:
		if str(name).begins_with("Locked"):
			return true
	return false

func _locked_card_faded(grid: Node, title: String) -> bool:
	for card in grid.get_children():
		var names: Array = _label_texts(card)
		if not names.has(title):
			continue
		var said := false
		for name in names:
			if str(name).begins_with("Locked"):
				said = true
		return said and _any_faded(card)
	return false

func _any_faded(node: Node) -> bool:
	if node is CanvasItem and (node as CanvasItem).modulate.a < 0.4:
		return true
	for child in node.get_children():
		if _any_faded(child):
			return true
	return false

func _label_texts(node: Node) -> Array:
	var out: Array = []
	if node is Label:
		var text := str(node.text).strip_edges()
		if text != "":
			out.append(text.split("\n")[0])
			if text.find("\n") >= 0:
				out.append(text)
	for child in node.get_children():
		out.append_array(_label_texts(child))
	return out

func _button_texts(node: Node) -> Array:
	var out: Array = []
	if node is Button:
		out.append(str(node.text))
	for child in node.get_children():
		out.append_array(_button_texts(child))
	return out

func _button_named(node: Node, text: String) -> Button:
	if node is Button and str(node.text) == text:
		return node
	for child in node.get_children():
		var found: Button = _button_named(child, text)
		if found != null:
			return found
	return null
