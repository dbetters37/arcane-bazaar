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
	# The first trip waits behind the loading screen for the plant models.
	var waited := 0
	while w.spirit_chunks.is_empty() and waited < 3000:
		await process_frame
		waited += 1
	if w.area_loading == null:
		return _fail("an early first trip through the door shows no loading screen")
	# Stand deep in one corner chunk of home: only that chunk is built.
	s.player_pos = Vector3(24, 0, 24)
	w._teleport_player()
	await create_timer(0.6).timeout
	var keys: Array = w.spirit_chunks.keys()
	keys.sort()
	if keys != ["0,0,1,1", "0,1,1,0", "1,0,0,1"]:
		return _fail("in a corner only that chunk and the two across the seams are built, not %s" % str(keys))
	for plant in s.plants:
		var here: bool = s.plant_world(plant) == s.spirit_world_id and s.spirit_chunk_of(plant["pos"]) == Vector2i(1, 1)
		if w.plant_nodes.has(str(plant["id"])) != here:
			return _fail("%s is %s" % [plant["id"], "built" if w.plant_nodes.has(str(plant["id"])) else "missing"])
	if w.areas["meadow"].get_node_or_null("chunk_0_0_1_1/ground_body") == null:
		return _fail("the chunk has no ground to stand on")
	# Near the east edge the next world's chunk is built beside it.
	s.player_pos = Vector3(30, 0, 18)
	w._teleport_player()
	await create_timer(0.6).timeout
	if not w.spirit_chunks.has("1,0,0,1"):
		return _fail("near the east edge the next world's chunk is built: %s" % str(w.spirit_chunks.keys()))
	var seam_a: float = w._spirit_height_g(36.0, 18.0)
	var next_chunk: Node3D = w.spirit_chunks["1,0,0,1"]
	if absf(next_chunk.position.x - 72.0) > 0.01:
		return _fail("the next world's chunk sits one world over, at %s" % str(next_chunk.position))
	# Walk across: the tile changes, the shaman lands on the west edge.
	var furniture: int = 0
	for child in w.areas["meadow"].get_children():
		if str(child.name).begins_with("piece_"):
			furniture += 1
	if furniture == 0:
		return _fail("home has its door and chest")
	w.player.global_position = Vector3(36.4, w._spirit_height(36.4, 18.0) + 0.05, 18.0)
	w._cross_edges(w.player.global_position)
	await create_timer(0.6).timeout
	if s.world_tile != Vector2i(1, 0) or absf(w.player.global_position.x + 35.6) > 0.05:
		return _fail("crossing east enters the next world: tile %s at %s" % [str(s.world_tile), str(w.player.global_position)])
	if absf(next_chunk.position.x) > 0.01 or absf(w._spirit_height(-36.0, 18.0) - seam_a) > 0.001:
		return _fail("after crossing the ground and chunks line up (%s)" % str(next_chunk.position))
	for _i in 4:
		await process_frame
	for child in w.areas["meadow"].get_children():
		if str(child.name).begins_with("piece_"):
			return _fail("home's %s shows up in another world" % child.name)
	if not w.hud.leave_button.visible:
		return _fail("the Leave button shows in the spirit world")
	w.leave_spirit_world()
	await process_frame
	if s.view_area != "shop" or s.world_tile != Vector2i.ZERO:
		return _fail("Leave goes back to the shop")
	w.hud.refresh()
	if w.hud.leave_button.visible:
		return _fail("Leave hides in the shop")
	s.travel_to("meadow")
	s.player_pos = Vector3(1, 0, 1)
	w._teleport_player()
	await create_timer(0.6).timeout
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
	for _i in 2:
		await process_frame
	var held: Node3D = w.delivery_nodes.get(s.carried_box)
	if held == null or not held.visible or held.get_parent() != w.areas["meadow"] or held.global_position.distance_to(w.player.global_position) > 1.2:
		return _fail("the shaman holds the box being filled in the spirit world")
	for _i in 8:
		w._use_interact()
		await process_frame
	if s.carried_box == "":
		return _fail("Use at a bare tree dropped the box of wood")
	if not w.hud.toast_label.text.contains("More in"):
		return _fail("Use at a bare tree should say so: %s" % w.hud.toast_label.text)
	var y: float = w.player.global_position.y
	var ground: float = w._spirit_height(w.player.global_position.x, w.player.global_position.z)
	if absf(y - ground) > 0.4:
		return _fail("the shaman floats or sinks: %.2f over ground %.2f" % [y, ground])
	# Every spirit gets the pose layer, and work shows as a pose with a prop.
	var helper: Dictionary = s.workers[0]
	var actor: Node3D = w._actor("probe_work", Color.WHITE, 1.15, str(helper["spirit_id"]))
	if actor == null or actor.get_meta("pose", null) == null:
		return _fail("the spirit has no pose layer")
	for pair in [["cook_at", "cook", "ladle"], ["make_at", "craft", "hammer"], ["research", "research", "book"], ["mind", "checkout", "coin"]]:
		helper["task"] = {"kind": pair[0]}
		helper["phase"] = "work"
		if w.spirit_activity(helper) != pair[1]:
			return _fail("%s should read as %s, not %s" % [pair[0], pair[1], w.spirit_activity(helper)])
		# The world frees actors it did not draw this frame, so make it fresh each time.
		actor = w._actor("probe_work_" + str(pair[1]), Color.WHITE, 1.15, str(helper["spirit_id"]))
		w._pose_spirit(actor, helper, 0.016)
		var prop: Node = actor.find_child("prop", true, false)
		if prop == null or str(prop.get_meta("kind", "")) != pair[2]:
			return _fail("%s should hold a %s" % [pair[1], pair[2]])
		await process_frame
	for spirit_id in s.spirits.keys():
		var probe: Node3D = w._actor("probe_" + spirit_id, Color.WHITE, 1.15, spirit_id)
		var pose = probe.get_meta("pose", null)
		if pose == null or str(pose.body) == "" or int(pose.head) < 0:
			return _fail("%s has no head or body type in its rig" % spirit_id)
		# Clips made in Blender by tools/blender/animate.py.
		var clips: AnimationPlayer = w._find_anim(probe.get_node("model"))
		for clip in ["Walk", "Carry", "Checkout", "Cook", "Craft", "Research", "Gather", "Happy", "LookAround"]:
			if not clips.has_animation(clip):
				return _fail("%s has no %s clip" % [spirit_id, clip])
		if not (clips.has_animation("Idle") or clips.has_animation("Flying_Idle")):
			return _fail("%s has no idle clip" % spirit_id)
		probe.queue_free()
		w.actors.erase("probe_" + spirit_id)
	for path in w.VILLAGERS:
		var guest: Node3D = w._actor("probe_guest", Color.WHITE, 1.65, "", str(path))
		var guest_clips: AnimationPlayer = w._find_anim(guest.get_node("model"))
		for clip in ["Idle", "Casual_Walk", "RunFast", "Browse", "Happy", "Sad"]:
			if not guest_clips.has_animation(clip):
				return _fail("%s has no %s clip" % [path, clip])
		guest.queue_free()
		w.actors.erase("probe_guest")
	print("WORLD_OK world=%s chunks=%d plants=%d" % [s.spirit_world_id, w.spirit_chunks.size(), w.plant_nodes.size()])
	quit(0)
