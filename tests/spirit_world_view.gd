extends SceneTree

# The spirit world on screen: built a chunk at a time around the shaman, with
# trees and ore only in the chunks that exist, and chopping by Use.
# Run: godot --headless --path . -s res://tests/spirit_world_view.gd

func _init() -> void:
	call_deferred("_go")

func _fail(msg: String) -> void:
	print("WORLD_FAIL ", msg)
	quit(1)

func _go() -> void:
	root.size = Vector2i(1280, 720)
	var game = root.get_node("Game")
	var s = game.session
	var f := FileAccess.open("res://tools/spirit_worlds/candidates.json", FileAccess.READ)
	s.spirit_worlds = JSON.parse_string(f.get_as_text())
	if s.new_game("hoo") != "ok":
		return _fail("new game")
	var w = load("res://scripts/presentation/world.gd").new()
	root.add_child(w)
	for _i in 5:
		await process_frame
	s.travel_to("meadow")
	# Stand deep in one corner chunk: only that chunk should exist.
	s.player_pos = Vector3(28, 0, 28)
	w._teleport_player()
	await create_timer(0.6).timeout
	var keys: Array = w.spirit_chunks.keys()
	if keys != ["1,1"]:
		return _fail("in the far corner only its own chunk is built, not %s" % str(keys))
	for plant in s.plants:
		var c: Vector2i = s.spirit_chunk_of(plant["pos"])
		var built: bool = w.plant_nodes.has(str(plant["id"]))
		if built != (c == Vector2i(1, 1)):
			return _fail("%s in chunk %s is %s" % [plant["id"], str(c), "built" if built else "missing"])
	if w.areas["meadow"].get_node_or_null("chunk_1_1/ground_body") == null:
		return _fail("the chunk has no ground to stand on")
	# Walk to the door: the chunks around it come back, the corner one stays
	# until the shaman is far enough away.
	s.player_pos = Vector3(1, 0, 1)
	w._teleport_player()
	await create_timer(0.6).timeout
	if w.spirit_chunks.size() != 4:
		return _fail("at the door all four chunks touch the plaza, got %s" % str(w.spirit_chunks.keys()))
	# Chop a tree with Use.
	var tree: Dictionary = {}
	for plant in s.plants:
		if str(plant["kind"]) == "timber":
			tree = plant
			break
	s.player_pos = (tree["pos"] as Vector3) + Vector3(1.2, 0, 0)
	w._teleport_player()
	for _i in 8:
		await process_frame
	w._use_interact()
	await process_frame
	var box: Dictionary = s.get_delivery(s.carried_box)
	if str(box.get("item", "")) != "wood" or int(box.get("qty", 0)) != 1:
		return _fail("Use beside a tree chops one wood into your hands: %s / %s" % [str(box), w.hud.toast_label.text])
	for _i in 8:
		w._use_interact()
		await process_frame
	if s.carried_box == "":
		return _fail("Use at a bare tree dropped the box of wood")
	if not w.hud.toast_label.text.contains("bare"):
		return _fail("Use at a bare tree should say so: %s" % w.hud.toast_label.text)
	var y: float = w.player.global_position.y
	var ground: float = w._spirit_height(w.player.global_position.x, w.player.global_position.z)
	if absf(y - ground) > 0.4:
		return _fail("the shaman floats or sinks: %.2f over ground %.2f" % [y, ground])
	print("WORLD_OK world=%s chunks=%d plants=%d" % [s.spirit_world_id, w.spirit_chunks.size(), w.plant_nodes.size()])
	quit(0)
