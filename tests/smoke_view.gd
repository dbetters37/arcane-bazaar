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
	print("SMOKE_OK area=", game.session.view_area, " dog=", dog_model.scale, " ahuizotl=", az_model.scale)
	quit(0)
