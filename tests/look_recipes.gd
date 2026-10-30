extends SceneTree

# Screenshots of the two-ingredient goods: rock outcrops, the stove's recipe list,
# the Order panel, and the new goods on a shelf and on box lids.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	shop.ledger.gold = 5000
	shop.view_area = "meadow"
	var rock: Vector3 = shop.get_plant("plant_crystal_cluster_0")["pos"]
	shop.player_pos = rock + Vector3(-3.0, 0, -3.0)
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 6:
		await process_frame
	world.set_process(false)
	world._sync_area()
	world._sync_actors(0.1)
	world._sync_vegetation()
	world.cam.current = true
	world.cam.far = 160.0
	var iron: Vector3 = shop.get_plant("plant_iron_vein_0")["pos"]
	var stone: Vector3 = shop.get_plant("plant_stone_outcrop_0")["pos"]
	var mid := (rock + iron + stone) / 3.0
	world.cam.global_position = mid + (mid.normalized() * -1.0) * 5.5 + Vector3(0, 4.5, 0)
	world.cam.look_at(mid + Vector3(0, 0.4, 0), Vector3.UP)
	await _shot("/tmp/recipes_rocks_wide.png")
	world.cam.global_position = rock + Vector3(-2.6, 1.8, -2.6)
	world.cam.look_at(rock + Vector3(0, 0.5, 0), Vector3.UP)
	await _shot("/tmp/recipes_rock_crystal.png")
	world.cam.global_position = iron + Vector3(-2.6, 1.8, -2.6)
	world.cam.look_at(iron + Vector3(0, 0.5, 0), Vector3.UP)
	await _shot("/tmp/recipes_rock_iron.png")

	shop.view_area = "shop"
	shop.player_pos = Vector3(0, 0, 0)
	var shelf: Dictionary = {}
	for piece in shop.pieces:
		if str(piece["kind"]) == "shelf":
			shelf = piece
			break
	shop._ensure_boards(shelf)
	var shown := ["orchard_basket", "bramble_pie", "willow_bow", "forest_stew", "reed_flute", "spirit_totem"]
	var boards: Array = shelf["display"]["boards"]
	for i in boards.size():
		boards[i]["item"] = shown[i % shown.size()]
		boards[i]["qty"] = 4
		shop.ledger.add("loc:" + str(shelf["id"]), shown[i % shown.size()], 4)
	var cart := 0
	for item in ["blossom_wreath", "marsh_salve", "starglass_incense", "river_charm"]:
		shop.order_stock_boxes(item, 1)
		cart += 1
	world._sync_area()
	world._sync_pieces()
	world._sync_actors(0.1)
	var at: Vector3 = shelf["pos"]
	world.cam.global_position = at + Vector3(0.4, 1.6, 2.6)
	world.cam.look_at(at + Vector3(0, 0.9, 0), Vector3.UP)
	await _shot("/tmp/recipes_shelf.png")
	world.hud.open_stove(str(shop.stoves()[0]["id"]))
	world.hud.refresh()
	await _shot("/tmp/recipes_stove.png")
	world.hud.close_stove()
	world.hud._toggle_catalog()
	world.hud.refresh()
	await _shot("/tmp/recipes_order.png")
	print("LOOK_RECIPES boxes ", cart, " deliveries ", shop.deliveries.size())
	quit(0)

func _shot(path: String) -> void:
	for i in 3:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	if img == null:
		print("SHOT_FAIL ", path)
		return
	img.save_png(path)
	print("SHOT ", path)
