extends SceneTree

# The storage chest panel: full of goods and ingredients, while carrying a box,
# and empty. Writes /tmp/chest<UI_TAG>_*.png.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var game = root.get_node("Game")
	var shop = game.session
	shop.new_game("kitsune")
	shop.shop_level = 12
	var chest: Dictionary = shop._forage_chest()
	var loc := "loc:" + str(chest["id"])
	for row in [["healing_potion", 36], ["blossom_wreath", 12], ["marsh_salve", 7], ["orchard_basket", 24], ["wooden_charm", 5],
			["herb", 40], ["wildflower", 22], ["hedge_blossom", 9], ["orchard_apple", 14], ["ivy_vine", 6],
			["wood", 30], ["willow_bark", 11], ["gnarled_root", 8], ["cattail", 12], ["stone", 18], ["iron_ore", 4],
			["wheat", 10], ["pumpkin", 3], ["fertilizer", 5]]:
		shop.ledger.add(loc, str(row[0]), int(row[1]))
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 6:
		await process_frame
	world.player.global_position = (chest["pos"] as Vector3) + Vector3(0, 0.2, 1.6)
	await process_frame
	world.hud.open_storage(str(chest["id"]))
	await _shot("full")
	var scroll: ScrollContainer = world.hud.storage_panel.find_child("chest_scroll", true, false)
	scroll.scroll_vertical = 100000
	await _shot("ingredients")
	var box: Dictionary = shop.order_stock_boxes("reed_flute", 1)
	shop.grab_box(str(box["id"]))
	world.hud.refresh_storage()
	await _shot("carrying")
	shop.drop_carried(chest["pos"] + Vector3(-1.6, 0, 1.4))
	shop.ledger.locations[loc] = {}
	world.hud.storage_sig = ""
	world.hud.refresh_storage()
	await _shot("empty")
	quit(0)

func _shot(name: String) -> void:
	for i in 6:
		await process_frame
	RenderingServer.force_draw()
	var img := root.get_viewport().get_texture().get_image()
	var path := "/tmp/chest%s_%s.png" % [OS.get_environment("UI_TAG"), name]
	img.save_png(path)
	print("saved ", path)
