extends Node3D

const CameraMathScript = preload("res://scripts/sim/camera_math.gd")
const HudScript = preload("res://scripts/presentation/hud.gd")
const SHELF_BAYS := {"shelf": 2, "short_shelf": 1}
const BoxIconsScript = preload("res://scripts/presentation/box_icons.gd")
const ShopDressingScript = preload("res://scripts/presentation/shop_dressing.gd")

const SpiritPose = preload("res://scripts/presentation/spirit_pose.gd")
var session
var areas := {}
var player: CharacterBody3D
var cam: Camera3D
# A new shop opens facing the glowing door at the back.
var yaw := PI
var pitch := -0.28
var distance := 4.6
var iso_yaw := 0.8
var iso_dist := 18.0
var focus := Vector3.ZERO
var build_mode := false
var build_kind := "decor"
var build_rot := 0
var paused := false
var near_door := false
var near_switch := false
var near_box := false
var near_chest := false
var near_circle := ""
var near_deposit := false
var stock_shelf := ""
var stock_board := -1
var stock_gap := 0.0
var stock_flights: Array = []
var edit_mode := false
var edit_selected := ""
var edit_hold := false
var edit_dragging := false
var edit_press := Vector2(-9999, -9999)
var edit_press_id := ""
var edit_press_ui := false
var edit_drag_id := ""
var edit_drag_origin := Vector3.ZERO
var edit_drag_rot := 0
var edit_drag_point := Vector3.ZERO
var edit_drag_open := false
var edit_return_area := ""
var edit_return_camera := "third"
var edit_return_pos := Vector3.ZERO
var drag_ring: Node3D
var shop_bulb: OmniLight3D
var switch_button: MeshInstance3D
var switch_glow: StandardMaterial3D
var delivery_nodes := {}
var circle_goods: Node3D
var box_icons = BoxIconsScript.new()
var cardboard_tex: Texture2D
var hud
var piece_sig := ""
var piece_looks: Dictionary = {}
var fit_cache: Dictionary = {}
var ghost: MeshInstance3D
var actors := {}
var plant_nodes := {}
var plant_sig := ""
var greenery_done := false
# Spirit world chunks that exist right now, keyed "cx,cz". Only the chunk you
# stand in and any within CHUNK_LOAD meters are built; the rest are freed.
var spirit_chunks := {}
var chunk_check_t := 0.0
const CHUNK_LOAD := 14.0
const CHUNK_DROP := 22.0
var stove_glow := {}
var walk_rates := {}

# Full joystick speed. Was 5.4, then 3.78, and is now 10 percent faster.
const SHAMAN_SPEED := 4.158
# A light push on the stick walks at a pace the walk clip is made for (it is
# authored at 0.8 m/s, so this plays it a little brisk); pushed past
# STICK_RUN it eases up to the full run. Keys run unless Shift is held.
const SHAMAN_WALK_SPEED := 1.25
const STICK_RUN := 0.8
# How fast the shaman turns to face where he is going, in radians a second.
const SHAMAN_TURN := 14.0
# Every person is sized by where their head sits, so the shaman and the villagers stand eye to eye.
const HEAD_HEIGHT := 1.48
# Villagers vary by up to this much either side, so a crowd does not look cloned.
const HEAD_SPREAD := 0.03
var route: MeshInstance3D
var show_perf := false
var perf: Label
var env: Environment
var sun: DirectionalLight3D
var dressing
var shown_area := ""
var velocity_y := 0.0
var look_delta := Vector2.ZERO
var screen_look := false
var tap_pos := Vector2(-9999, -9999)
const HOLD_SECONDS := 0.5
var hold_at := Vector2(-9999, -9999)
var hold_t := 0.0
var hold_mouse := false
var hold_fired := false
var hold_spirit := ""
var exhibit_dog: Node3D
var surface_textures := {}

const VILLAGERS := [
	"res://assets/impact/characters/barnaby.glb",
	"res://assets/impact/characters/bram.glb",
	"res://assets/impact/characters/elnya.glb",
	"res://assets/impact/characters/ember.glb",
	"res://assets/impact/characters/finbar.glb",
	"res://assets/impact/characters/grace.glb",
	"res://assets/impact/characters/kael.glb",
	"res://assets/impact/characters/nia.glb",
	"res://assets/impact/characters/orla.glb",
	"res://assets/impact/characters/ren.glb",
	"res://assets/impact/characters/sedri.glb",
	"res://assets/impact/characters/theron.glb",
	"res://assets/impact/characters/young_villager.glb",
	"res://assets/impact/characters/zahur.glb",
]

const FOES := [
	"res://assets/spirits/oni.glb",
	"res://assets/spirits/basilisk.glb",
	"res://assets/spirits/jorogumo.glb",
	"res://assets/spirits/tsuchigumo.glb",
	"res://assets/spirits/umibozu.glb",
	"res://assets/spirits/gashadokuro.glb",
]

const TREES := {
	"meadow": ["res://assets/impact/trees/tree-birch.glb", "res://assets/impact/trees/tree-broadleaf.glb", "res://assets/impact/trees/tree-pine.glb", "res://assets/impact/trees/mossbearded_cedar.glb"],
	"forest": ["res://assets/impact/trees/ancient_broadleaf.glb", "res://assets/impact/trees/mossbearded_cedar.glb", "res://assets/impact/trees/swamp_willow.glb", "res://assets/impact/trees/fallen_giant_log.glb", "res://assets/impact/trees/vine_curtain.glb", "res://assets/impact/trees/mossy_boulder.glb"],
	"ember": ["res://assets/impact/trees/tree-pine.glb", "res://assets/impact/trees/mossy_boulder.glb"],
	"crystal": ["res://assets/impact/trees/mossy_boulder.glb", "res://assets/impact/trees/vine_curtain.glb"],
	"grove": ["res://assets/impact/trees/swamp_willow.glb", "res://assets/impact/trees/tree-broadleaf.glb", "res://assets/impact/trees/fallen_giant_log.glb"],
	"expedition": ["res://assets/impact/trees/ancient_broadleaf.glb", "res://assets/impact/trees/mossy_boulder.glb"],
}

var kind_color := {
	"floor": Color(0.46, 0.32, 0.22),
	"wall": Color(0.62, 0.56, 0.46),
	"roof": Color(0.4, 0.24, 0.18),
	"window": Color(0.55, 0.72, 0.78, 0.7),
	"door": Color(0.42, 0.26, 0.14),
	"stairs": Color(0.5, 0.42, 0.32),
	"balcony": Color(0.55, 0.48, 0.38),
	"shelf": Color(0.52, 0.34, 0.18),
	"short_shelf": Color(0.62, 0.4, 0.22),
	"counter": Color(0.4, 0.26, 0.16),
	"register": Color(0.72, 0.58, 0.28),
	"storage": Color(0.36, 0.28, 0.2),
	"display": Color(0.58, 0.46, 0.28),
	"light": Color(0.95, 0.82, 0.45),
	"furniture": Color(0.45, 0.3, 0.18),
	"decor": Color(0.3, 0.48, 0.28),
	"sign": Color(0.7, 0.55, 0.3),
	"road": Color(0.52, 0.46, 0.32),
	"sanctuary": Color(0.35, 0.62, 0.55),
	"deposit": Color(0.28, 0.24, 0.2),
	"rest_mat": Color(0.45, 0.32, 0.48),
	"meditation": Color(0.55, 0.58, 0.62),
	"shrine": Color(0.72, 0.55, 0.28),
	"training_ring": Color(0.62, 0.42, 0.28),
	"spirit_garden": Color(0.32, 0.55, 0.34),
	"gathering_circle": Color(0.4, 0.48, 0.62),
	"research_desk": Color(0.38, 0.32, 0.5),
	"impossible_door": Color(0.16, 0.62, 0.52),
	"sawmill": Color(0.55, 0.38, 0.18),
	"bench": Color(0.48, 0.32, 0.18),
	"kiln": Color(0.55, 0.28, 0.18),
	"forge": Color(0.6, 0.32, 0.16),
	"alchemy": Color(0.28, 0.48, 0.42),
	"workshop": Color(0.42, 0.32, 0.5),
	"crop_plot_small": Color(0.42, 0.3, 0.2),
	"crop_plot_medium": Color(0.42, 0.3, 0.2),
	"crop_plot_large": Color(0.42, 0.3, 0.2),
	"compost_bin": Color(0.5, 0.38, 0.24),
	"fence": Color(0.62, 0.48, 0.3),
	"scarecrow": Color(0.78, 0.66, 0.36),
}

var element_color := {
	"fire": Color(0.9, 0.38, 0.16),
	"water": Color(0.28, 0.55, 0.86),
	"earth": Color(0.46, 0.58, 0.28),
	"light": Color(0.95, 0.88, 0.55),
	"shadow": Color(0.38, 0.3, 0.5),
}

var thumbs := {}
# Work done a little at a time after the game loads, so the first tap on Order
# or the first new spirit does not stall: every card picture is drawn and every
# spirit model is loaded and drawn once off screen.
var warm_queue: Array = []
var warm_wait := 30
var warm_scenes: Array = []
var warm_loading: Array = []
# Covers the first step into the spirit world while its models finish loading.
var area_loading: CanvasLayer
var area_loading_bar: ProgressBar
var area_loading_total := 0
var meadow_paths: Array = []
var bubbles := {}
var thumb_root: Node

func _ready() -> void:
	if OS.has_feature("mobile"):
		# A phone screen has far more pixels than the 3D scene needs; start a
		# step down and let _tune_resolution settle it.
		res_scale = 0.8
		get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		get_viewport().scaling_3d_scale = res_scale
	session = Game.session
	focus = session.player_pos
	dressing = ShopDressingScript.new(self)
	_world_env()
	_make_player()
	for area in ["shop", "meadow", "forest", "crystal", "ember", "grove", "expedition"]:
		var node := Node3D.new()
		node.name = area
		add_child(node)
		areas[area] = node
		_dress(area)
	_place_impact_creatures()
	_place_shop_switch()
	ghost = MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1, 1, 1)
	ghost.mesh = box
	var gmat := StandardMaterial3D.new()
	gmat.albedo_color = Color(0.35, 0.75, 0.62, 0.35)
	gmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost.material_override = gmat
	add_child(ghost)
	ghost.visible = false
	route = MeshInstance3D.new()
	add_child(route)
	hud = HudScript.new()
	add_child(hud)
	_make_drag_ring()
	hud.setup(self)
	perf = Label.new()
	perf.position = Vector2(12, 220)
	perf.visible = false
	perf.add_theme_color_override("font_color", Color(0.8, 0.95, 0.75))
	hud.add_child(perf)
	_sync_area()
	face_arrival()

func _process(delta: float) -> void:
	_warm_step()
	if Game.just("pause"):
		_step_back()
	if edit_mode:
		_edit_frame(delta)
		return
	if paused:
		return
	session.purify_holding = false
	_tick_hold(delta)
	if Game.just("camera") and not _typing():
		session.camera_mode = "iso" if session.camera_mode == "third" else "third"
	if Game.just("routes"):
		session.show_routes = not session.show_routes
	if Game.just("perf"):
		show_perf = not show_perf
		perf.visible = show_perf
	if Game.just("snap_toggle"):
		session.snap = not session.snap
	if Game.just("undo") and not _typing():
		session.undo()
	if Game.just("redo") and not _typing():
		session.redo()
	if Game.just("map") and not _typing():
		hud.toggle_map()
	var changing_area := shown_area != "" and str(session.view_area) != shown_area
	if changing_area or bool(session.combat.get("active", false)) or str(session.combat.get("result", "")) != "":
		# _play does not run through a fight or a change of area, so the circle
		# and deposit hints it sets would otherwise linger from where it left off.
		near_circle = ""
		near_deposit = false
	if bool(session.combat.get("active", false)):
		_combat(delta)
	elif str(session.combat.get("result", "")) != "":
		session.tick(delta)
		if Game.just("interact"):
			session.dismiss_combat()
	elif changing_area:
		session.tick(delta)
	else:
		_play(delta)
		session.tick(delta)
	_tick_stocking(delta)
	_sync_area()
	_sync_pieces()
	_sync_switch()
	_sync_deliveries()
	_sync_actors(delta)
	_sync_exhibits()
	_update_spirit_chunks(delta)
	_sync_vegetation()
	_pulse_stoves()
	_sync_circle_goods()
	_pulse_circle()
	dressing.tick(delta, shown_area == "shop")
	_pose_actor(player, delta, false, true)
	_sync_tags()
	_routes()
	_ghost()
	if show_perf:
		var nodes := 0
		for sigil in session.sigils:
			nodes += sigil["nodes"].size()
		perf.text = "tick %d us\nspirits %d\nnodes %d\narea %s" % [session.last_tick_us, session.workers.size(), nodes, session.view_area]
	hud.refresh()

# Escape, and Back on a phone: put away whatever is open, or open the menu.
func _step_back() -> void:
	if edit_mode:
		toggle_edit()
	elif paused:
		hud.show_pause(false)
	elif hud.menu_open():
		hud.close_menus()
	elif hud.report_panel.visible:
		hud.report_panel.visible = false
	elif hud.spirit_picker.visible:
		hud.close_spirit_picker()
	else:
		hud.show_pause(true)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and hud != null and is_inside_tree():
		_step_back()

func _play(delta: float) -> void:
	if _tick_area_loading():
		return
	_look(delta)
	if build_mode and session.camera_mode == "iso":
		var pan := Vector3.ZERO
		pan.x = float(Game.down("move_right")) - float(Game.down("move_left"))
		pan.z = float(Game.down("move_back")) - float(Game.down("move_forward"))
		var basis := Basis.from_euler(Vector3(0, iso_yaw, 0))
		focus += basis * pan * 8.0 * delta
	else:
		_move_player(delta)
		focus = player.global_position
	if Game.just("rotate_piece"):
		build_rot = (build_rot + 1) % 4
	if Game.just("interact") and not _typing():
		if str(session.nearest_corrupted()) == "":
			_use_interact()
	_walk_through()
	session.follow_carried(player.global_position)
	if Game.just("delete_piece") and not _typing():
		for id in session.selection.duplicate():
			session.delete_piece(str(id))
		session.selection.clear()
	if Game.just("copy_layout") and not _typing():
		session.copy_selection()
	if Game.just("paste_layout") and not _typing() and not session.blueprints.is_empty():
		session.paste_blueprint(session.blueprints.back(), Vector3(2, 0, 2))
	if build_mode and session.carried_box == "" and Game.just("attack") and not _over_ui():
		var hit := _ground_hit()
		var res: Dictionary = session.place_piece(build_kind, _build_area(), hit, build_rot, session.player_floor, true)
		if not bool(res.get("ok", false)):
			hud.toast(str(res.get("error", "cannot place")))
		else:
			session.toggle_selection(str(res["id"]), false)
	elif Game.just("attack") and not _typing():
		# Left click is bound to attack too. A click on any menu button belongs to
		# that button; only the on-screen Attack button means attack.
		if bool(Game.touch_edge.get("attack", false)):
			_attack_button()
		elif not _over_ui():
			_pointer_use(get_viewport().get_mouse_position())
	if Input.is_action_just_pressed("look") and build_mode and not _over_ui():
		var picked := _nearest_piece(_ground_hit(), 2.2)
		if picked.is_empty():
			if not Input.is_key_pressed(KEY_SHIFT):
				session.selection.clear()
		else:
			session.toggle_selection(str(picked["id"]), Input.is_key_pressed(KEY_SHIFT))
	_camera()
	near_door = not session.nearest_door(player.global_position, session.view_area, 3.6).is_empty()
	near_switch = session.view_area == "shop" and player.global_position.distance_to(session.switch_pos) < SWITCH_REACH
	near_box = session.view_area == "shop" and session.carried_box == "" and not session.nearest_delivery(player.global_position, 2.2).is_empty()
	near_chest = not session.nearest_storage(player.global_position, session.view_area, 2.2).is_empty()
	near_circle = str(session.circle_prompt(player.global_position)) if session.view_area == "meadow" else ""
	near_deposit = session.carried_box != "" and session.on_deposit_square(player.global_position)
	session.purify_holding = Game.down("interact") or Game.touch_down("purify") or str(session.purify_pointer) != ""

func _combat(delta: float) -> void:
	var move := Vector3.ZERO
	move.x = float(Game.down("move_right")) - float(Game.down("move_left"))
	move.z = float(Game.down("move_back")) - float(Game.down("move_forward"))
	var aim := -cam.global_transform.basis.z
	aim.y = 0
	if aim.length() < 0.1:
		aim = Vector3(0, 0, 1)
	session.set_combat_input({
		"move": move,
		"aim": aim.normalized(),
		"abilities": [Game.just("ability_1") or Game.touch_down("ability_1"), Game.just("ability_2") or Game.touch_down("ability_2"), Game.just("ability_3") or Game.touch_down("ability_3")],
		"attack": Game.just("attack") or Game.touch_down("attack"),
		"dodge": Game.just("dodge") or Game.touch_down("dodge"),
		"switch": Game.just("switch_spirit"),
	})
	session.tick(delta)
	player.global_position = session.player_pos
	_look(delta)
	_camera()

func _look(_delta: float) -> void:
	var dragging := screen_look
	screen_look = false
	if session.camera_mode == "third" and (Input.is_action_pressed("look") or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or dragging):
		yaw -= look_delta.x * Game.mouse_sens * 0.01
		pitch -= look_delta.y * Game.mouse_sens * 0.01
		pitch = clampf(pitch, -1.1, 0.4)
	elif session.camera_mode == "iso" and (Input.is_action_pressed("camera_drag") or dragging):
		iso_yaw -= look_delta.x * Game.mouse_sens * 0.01
	look_delta = Vector2.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if edit_mode and _edit_pointer(event):
		return
	if event is InputEventScreenDrag:
		look_delta += event.relative
		screen_look = true
		if hold_at.x > -1000.0 and not hold_mouse and event.position.distance_to(hold_at) > 24.0:
			_end_hold()
	elif event is InputEventMouseMotion:
		look_delta += event.relative
	if event is InputEventScreenTouch:
		if event.pressed:
			tap_pos = event.position
			_begin_hold(event.position, false)
		else:
			var held := hold_fired and not hold_mouse
			if not hold_mouse:
				_end_hold()
			if not held and tap_pos.x > -1000.0 and event.position.distance_to(tap_pos) < 24.0 and not _over_ui():
				_pointer_use(event.position)
			tap_pos = Vector2(-9999, -9999)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.device != InputEvent.DEVICE_ID_EMULATION:
		if event.pressed:
			_begin_hold(event.position, true)
		elif not event.pressed and hold_mouse:
			_end_hold()
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			distance = maxf(2.5, distance - 0.6)
			iso_dist = maxf(8.0, iso_dist - 1.2)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			distance = minf(14.0, distance + 0.6)
			iso_dist = minf(36.0, iso_dist + 1.2)
		elif event.button_index == MOUSE_BUTTON_RIGHT and session.camera_mode == "third" and not build_mode:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_VISIBLE

func _move_player(delta: float) -> void:
	var wish := Vector3.ZERO
	var pace := 0.0
	if Game.stick.length() > 0.12:
		# The stick is analog: its direction exactly, its push sets the pace.
		wish = Vector3(Game.stick.x, 0, Game.stick.y).normalized()
		var push := clampf((Game.stick.length() - 0.12) / 0.88, 0.0, 1.0)
		if push < STICK_RUN:
			pace = lerpf(0.45, SHAMAN_WALK_SPEED, push / STICK_RUN)
		else:
			pace = lerpf(SHAMAN_WALK_SPEED, SHAMAN_SPEED, (push - STICK_RUN) / (1.0 - STICK_RUN))
	else:
		wish.x = float(Game.down("move_right")) - float(Game.down("move_left"))
		wish.z = float(Game.down("move_back")) - float(Game.down("move_forward"))
		if wish.length() > 0.0:
			wish = wish.normalized()
			pace = SHAMAN_WALK_SPEED if Input.is_key_pressed(KEY_SHIFT) else SHAMAN_SPEED
	var facing := yaw if session.camera_mode == "third" else iso_yaw
	var dir := Basis.from_euler(Vector3(0, facing, 0)) * wish
	# The character mesh faces +Z. He turns toward where he is going over a
	# moment rather than snapping; standing still he keeps his last heading.
	if dir.length() > 0.15:
		var want := atan2(dir.x, dir.z)
		player.rotation.y = rotate_toward(player.rotation.y, want, SHAMAN_TURN * delta)
	var vel := dir * pace
	if player.is_on_floor():
		velocity_y = 0.0
		if Game.down("jump"):
			velocity_y = 6.2
	else:
		velocity_y -= 16.0 * delta
	player.velocity = Vector3(vel.x, velocity_y, vel.z)
	player.move_and_slide()
	var pos := player.global_position
	if session.view_area == "meadow" and not session.spirit_world().is_empty():
		pos = _cross_edges(pos)
	else:
		var b: Dictionary = session.bounds.get(session.view_area, {"min": Vector2(-20, -20), "max": Vector2(20, 20)})
		pos.x = clampf(pos.x, float(b["min"].x) + 0.5, float(b["max"].x) - 0.5)
		pos.z = clampf(pos.z, float(b["min"].y) + 0.5, float(b["max"].y) - 0.5)
	if pos.y < -2.0:
		pos.y = 0.0
		velocity_y = 0.0
	player.global_position = pos
	session.player_pos = Vector3(pos.x, 0, pos.z)

# Walking past the edge of a world steps into the next one. Everything is
# shifted back by one world-width, the camera too, so nothing jumps on screen.
func _cross_edges(pos: Vector3) -> Vector3:
	var half: float = session.world_span() * 0.5
	var step := Vector2i(1 if pos.x > half else (-1 if pos.x < -half else 0), 1 if pos.z > half else (-1 if pos.z < -half else 0))
	if step == Vector2i.ZERO:
		return pos
	var shift: Vector3 = Vector3(float(step.x), 0.0, float(step.y)) * session.world_span()
	session.player_pos = Vector3(pos.x, 0, pos.z)
	session.cross_world(step)
	pos -= shift
	player.global_position = pos
	cam.global_position -= shift
	cam_look -= shift
	focus -= shift
	_place_spirit_chunks()
	chunk_check_t = 0.0
	hud.toast(str(session.world_at(session.world_tile).get("name", "Spirit world")))
	return pos

func leave_spirit_world() -> void:
	var left: bool = str(session.leave_spirit_world()) == "ok"
	if not left and str(session.view_area) != "shop":
		left = str(session.travel_to("shop")) == "ok"
	if left:
		_teleport_player()
		_place_spirit_chunks()
		face_arrival()

# Which way to look after stepping into another place: into the shop, or at
# the nearest thing to gather with nothing standing in front of the camera.
func face_arrival() -> void:
	if str(session.view_area) == "shop":
		# A new shop looks at the glowing door; otherwise at the counter.
		yaw = PI if str(session.guide.get("step", "done")) in ["door", "chop"] and session.carried_box == "" else 0.0
	elif str(session.view_area) == "meadow":
		yaw = _open_view()
	pitch = -0.28
	player.rotation.y = yaw + PI
	cam_smoothed = false

func face_fight() -> void:
	yaw = PI
	pitch = -0.42
	cam_smoothed = false

func _open_view() -> float:
	var here: Vector3 = session.player_pos
	var toward := Vector3(0, 0, 1)
	var best := 1.0e9
	for plant in session.plants:
		if session.plant_world(plant) != session.current_world_id() or int(plant["amount"]) <= 0:
			continue
		if str(session.guide.get("step", "done")) in ["door", "chop"] and str(plant["item"]) != "wood":
			continue
		var d := here.distance_to(plant["pos"])
		if d < best:
			best = d
			toward = plant["pos"] - here
	var want := atan2(-toward.x, -toward.z)
	var boxes := _camera_boxes()
	var head := here + Vector3(0, 1.45, 0)
	var pick := want
	var clear := -1.0
	# The camera hangs behind the shaman; turn a little until it has room there.
	for turn in [0.0, 0.4, -0.4, 0.8, -0.8, 1.2, -1.2, 1.7, -1.7]:
		var at: float = want + float(turn)
		var spot := head + Basis.from_euler(Vector3(-0.28, at, 0)) * Vector3(0, 0.45, distance)
		var room := (CameraMathScript.pull_in(head, spot, boxes) as Vector3).distance_to(head)
		if room > clear + 0.6:
			clear = room
			pick = at
	return pick

func _camera() -> void:
	var head := player.global_position + Vector3(0, 1.45, 0)
	var desired := head
	if session.camera_mode == "third":
		var rot := Basis.from_euler(Vector3(pitch, yaw, 0))
		desired = head + rot * Vector3(0, 0.45, distance)
	else:
		var target := focus if build_mode else player.global_position
		var rot2 := Basis.from_euler(Vector3(-0.95, iso_yaw, 0))
		desired = target + rot2 * Vector3(0, 0, iso_dist)
		head = target + Vector3(0, 0.8, 0)
	var placed: Vector3 = CameraMathScript.pull_in(head, desired, _camera_boxes())
	# Eased, and the same at any frame rate: the camera used to jump to its new
	# spot every frame and pop in and out at walls, which read as lag. It still
	# pulls in quickly so a wall never comes between it and the shaman.
	var dt := get_process_delta_time()
	if cam_smoothed and not build_mode:
		var closer := placed.distance_to(head) < cam.global_position.distance_to(head) - 0.05
		var rate := 18.0 if closer else 7.0
		placed = cam.global_position.lerp(placed, 1.0 - exp(-rate * dt))
		cam_look = cam_look.lerp(head, 1.0 - exp(-20.0 * dt))
	else:
		cam_look = head
	cam_smoothed = true
	cam.global_position = placed
	if placed.distance_to(cam_look) > 0.01:
		cam.look_at(cam_look, Vector3.UP)

var cam_smoothed := false
var cam_look := Vector3.ZERO

func _camera_boxes() -> Array:
	var boxes: Array = []
	for piece in session.pieces:
		if str(piece["area"]) != session.view_area:
			continue
		if not bool(piece.get("blocks", false)):
			continue
		var pos: Vector3 = piece["pos"]
		var w := float(piece["w"])
		var d := float(piece["d"])
		var h := float(piece["h"])
		if int(piece.get("rot", 0)) % 2 == 1:
			var swap := w
			w = d
			d = swap
		# The near plane needs room, so a camera sliding along a wall face stops short of it.
		w += 0.5
		d += 0.5
		boxes.append({
			"min": Vector3(pos.x - w * 0.5, pos.y, pos.z - d * 0.5),
			"max": Vector3(pos.x + w * 0.5, pos.y + h, pos.z + d * 0.5),
		})
	return boxes

func _world_env() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.72, 0.84)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.64, 0.66)
	env.ambient_light_energy = 0.85
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_density = 0.018
	env.fog_light_color = Color(0.72, 0.8, 0.74)
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-46, 32, 0)
	sun.shadow_enabled = true
	# Shadows only as far as the eye cares, in two bands rather than four.
	sun.directional_shadow_max_distance = 40.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(sun)
	cam = Camera3D.new()
	cam.current = true
	add_child(cam)

func _make_player() -> void:
	player = CharacterBody3D.new()
	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.5
	shape.shape = cap
	shape.position = Vector3(0, 0.9, 0)
	player.add_child(shape)
	add_child(player)
	_attach_glb(player, "res://assets/impact/characters/shaman.glb", 1.7, "Idle", false, Vector3.ZERO, HEAD_HEIGHT)
	_teleport_player()

func _teleport_player() -> void:
	player.global_position = session.player_pos + Vector3(0, 0.05, 0)
	player.velocity = Vector3.ZERO
	velocity_y = 0.0
	focus = player.global_position
	# A jump to somewhere new is not eased.
	cam_smoothed = false

func _dress(area: String) -> void:
	if area == "meadow" and not session.spirit_world().is_empty():
		# Built a chunk at a time around the shaman by _update_spirit_chunks.
		return
	var size := 40.0
	if area == "shop":
		size = session.SHOP_FLOOR_HALF
	elif area == "expedition":
		size = 16.0
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(size * 2.0, size * 2.0)
	plane.subdivide_width = 24
	plane.subdivide_depth = 24
	var rolling := area != "shop" and area != "expedition"
	if rolling:
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n := 40
		var step := size * 2.0 / float(n)
		for z in n:
			for x in n:
				var x0 := -size + float(x) * step
				var z0 := -size + float(z) * step
				_quad(tool, area, x0, z0, step)
		ground.mesh = tool.commit()
	else:
		ground.mesh = plane
	var ground_tex := _ground_texture(area)
	var repeats := Vector3.ONE
	if area == "shop" or area == "expedition":
		repeats = Vector3(size * 0.24, size * 0.24, 1.0)
	ground.material_override = _mat_tex(ground_tex, repeats, Color.WHITE)
	if area == "shop":
		ground.material_override = dressing.ground_mat()
	areas[area].add_child(ground)
	var body := StaticBody3D.new()
	body.name = "ground_body"
	var col := CollisionShape3D.new()
	if rolling:
		# The floor the shaman stands on is the drawn ground itself, so the two never disagree.
		var terrain := ground.mesh.create_trimesh_shape() as ConcavePolygonShape3D
		terrain.backface_collision = true
		col.shape = terrain
	else:
		var box := BoxShape3D.new()
		box.size = Vector3(size * 2.0, 1.0, size * 2.0)
		col.shape = box
		col.position = Vector3(0, -0.5, 0)
	body.add_child(col)
	areas[area].add_child(body)
	_plant_trees(area, size)
	if area == "shop":
		dressing.build(areas[area])

func _quad(tool: SurfaceTool, area: String, x0: float, z0: float, step: float) -> void:
	var pts := [Vector3(x0, _height(area, x0, z0), z0), Vector3(x0 + step, _height(area, x0 + step, z0), z0), Vector3(x0, _height(area, x0, z0 + step), z0 + step), Vector3(x0 + step, _height(area, x0 + step, z0 + step), z0 + step)]
	# Clockwise from above so the top is the front face and takes the sunlight.
	_tri(tool, pts[0], pts[1], pts[2])
	_tri(tool, pts[1], pts[3], pts[2])

func _tri(tool: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var n := (b - a).cross(c - a)
	if n.y < 0.0:
		n = -n
	if n.length_squared() < 0.000001:
		n = Vector3.UP
	else:
		n = n.normalized()
	for p in [a, b, c]:
		tool.set_normal(n)
		tool.set_uv(Vector2(p.x, p.z) * 0.55)
		tool.add_vertex(p)

# The sim walks everyone at y = 0, so the middle of each outdoor area is level
# and the ground only rolls up into hills toward the rim.
func _height(area: String, x: float, z: float) -> float:
	if area == "shop" or area == "expedition":
		return 0.0
	if area == "meadow" and not session.spirit_world().is_empty():
		return _spirit_height(x, z)
	var h := sin(x * 0.09) * cos(z * 0.07) * 1.3
	if area == "ember":
		h = absf(sin(x * 0.15)) * 2.0
	elif area == "crystal":
		h = sin(x * 0.2) * sin(z * 0.2) * 1.6
	elif area == "forest":
		h = sin(x * 0.12 + z * 0.05) * 1.8
	elif area == "grove":
		h = cos(x * 0.08) * 0.8
	var b: Dictionary = session.bounds.get(area, {"max": Vector2(28, 28)})
	var flat := float(b["max"].x) * 0.68
	var rise := smoothstep(flat, flat + 12.0, Vector2(x, z).length())
	return rise * (1.3 + h * 0.45)

func _sync_area() -> void:
	var area := str(session.view_area)
	if bool(session.combat.get("active", false)):
		area = "expedition"
	for key in areas.keys():
		var here := str(key) == area
		areas[key].visible = here
		# Hiding a node leaves its colliders in the physics world, so the walls and
		# fittings of every other area stood invisible wherever they overlap this one.
		areas[key].process_mode = Node.PROCESS_MODE_INHERIT if here else Node.PROCESS_MODE_DISABLED
	if shown_area == area:
		return
	shown_area = area
	_teleport_player()
	var sky := Color(0.55, 0.72, 0.84)
	var fog := Color(0.72, 0.8, 0.74)
	sun.light_energy = 1.0
	sun.light_color = Color.WHITE
	# Indoors the grey evening light barely casts a shadow, and drawing every
	# mesh a second time for it was half the shop's draw calls.
	sun.shadow_enabled = area != "shop"
	if area == "shop":
		# A wet grey evening over the street; the torches and hearth warm the room.
		sky = dressing.sky_rest
		fog = Color(0.22, 0.25, 0.3)
		env.fog_density = 0.011
		sun.light_energy = 0.55
		sun.light_color = Color(0.74, 0.8, 0.94)
	elif area == "forest":
		sky = Color(0.32, 0.42, 0.36)
		fog = Color(0.4, 0.5, 0.4)
		env.fog_density = 0.028
	elif area == "crystal":
		sky = Color(0.45, 0.5, 0.7)
		fog = Color(0.55, 0.6, 0.75)
		env.fog_density = 0.02
	elif area == "ember":
		sky = Color(0.55, 0.32, 0.22)
		fog = Color(0.5, 0.32, 0.22)
		env.fog_density = 0.022
	elif area == "grove":
		sky = Color(0.28, 0.36, 0.5)
		fog = Color(0.45, 0.5, 0.62)
		env.fog_density = 0.02
	elif area == "expedition":
		sky = Color(0.18, 0.16, 0.22)
		fog = Color(0.2, 0.16, 0.22)
		env.fog_density = 0.03
	else:
		env.fog_density = 0.016
	env.background_color = sky
	env.fog_light_color = fog

# Checked every third frame unless something was just placed on a shelf: the
# check walks every piece and its stock, and ran every frame.
var piece_wait := 0

func _sync_pieces() -> void:
	if piece_wait > 0 and stock_flights.is_empty() and not edit_mode:
		piece_wait -= 1
		return
	piece_wait = 2
	# The layout (which pieces exist, where they stand) changes rarely, in Edit
	# or when something is built. What sits on a piece (shelf stock, a plot's
	# growth, the prep counter, a door swinging, the selection) changes often:
	# every item a spirit puts on a shelf. Those only rebuild their own piece.
	# Rebuilding every piece, with every good on every shelf, for each item
	# stocked is what made stocking crawl.
	var layout: String = str(session.view_area) + str(session.world_tile)
	var looks: Dictionary = {}
	for piece in session.pieces:
		var id := str(piece["id"])
		layout += "|" + id + ":" + str(piece["pos"]) + ":" + str(piece["rot"]) + ":" + str(piece.get("blocks", false)) + ":" + str(piece.get("district", ""))
		var look := str(piece.get("open", false)) + ":" + str(session.selection.has(piece["id"]))
		if piece.has("display"):
			look += ":" + _stock_bits("loc:" + id) + ":" + _board_bits(piece)
			look += ":" + session.shelf_face(piece)
		if piece.has("plot"):
			look += ":%s%d%s%d" % [str(piece["plot"].get("planted", "")), floori(session.plot_progress(piece) * 4.0), str(piece["plot"].get("fert", false)), int(piece["plot"].get("dry", 0)) * 2 + int(bool(piece["plot"].get("tended", false)))]
		if piece.has("compost"):
			look += ":%d" % floori(_compost_fill(piece) * 4.0)
		if piece.has("prep"):
			look += ":" + _stock_bits("loc:" + id)
		looks[id] = look
	if layout != piece_sig:
		piece_sig = layout
		piece_looks = looks
		_rebuild_all_pieces()
		return
	var remerge := false
	for piece in session.pieces:
		var id := str(piece["id"])
		if str(piece_looks.get(id, "")) == str(looks[id]):
			continue
		piece_looks[id] = looks[id]
		var parent: Node3D = areas.get(str(piece["area"]), null)
		if parent == null or _away_from_home(piece):
			continue
		var old_node := parent.get_node_or_null("piece_%s" % id)
		if old_node != null:
			parent.remove_child(old_node)
			old_node.queue_free()
		stove_glow.erase(id)
		parent.add_child(_piece_node(piece))
		if MERGE_KINDS.has(str(piece["kind"])) and str(piece["area"]) == "shop":
			remerge = true
	if remerge:
		_merge_shop_statics()

# What is on each board, including goods a spirit is still placing.
func _board_bits(piece: Dictionary) -> String:
	var bits: PackedStringArray = []
	for board in piece["display"].get("boards", []):
		bits.append("%s=%d/%d" % [str(board.get("item", "")), int(board.get("qty", 0)), int(board.get("pending", 0))])
	return ",".join(bits)

func _rebuild_all_pieces() -> void:
	stove_glow.clear()
	dressing.reset_flames()
	for key in areas.keys():
		var root: Node3D = areas[key]
		for child in root.get_children():
			if str(child.name).begins_with("piece_"):
				# Out of the tree now, so the rebuilt piece can take the same name.
				root.remove_child(child)
				child.queue_free()
	for piece in session.pieces:
		var parent: Node3D = areas.get(str(piece["area"]), null)
		if parent == null or _away_from_home(piece):
			continue
		parent.add_child(_piece_node(piece))
	dressing.dress_pieces(areas["shop"])
	_merge_shop_statics()

# Walls, floors, the joined wall trim and the street outside never move, but
# they were hundreds of separate meshes, each its own draw call (twice, with
# the shadow pass). They are combined into one mesh per material; the
# originals stay in place, hidden, for picking and rebuilding. Flames and
# windows, which change, are left alone.
const MERGE_KINDS := ["wall", "floor"]

func _merge_shop_statics() -> void:
	var shop: Node3D = areas.get("shop", null)
	if shop == null:
		return
	var old := shop.get_node_or_null("piece_merged")
	if old != null:
		shop.remove_child(old)
		old.queue_free()
	var skip := {}
	for f in dressing.flames:
		if is_instance_valid(f):
			skip[f] = true
	for row in dressing.windows:
		if is_instance_valid(row["mesh"]):
			skip[row["mesh"]] = true
	var sources: Array = []
	for piece in session.pieces:
		if str(piece["area"]) == "shop" and MERGE_KINDS.has(str(piece["kind"])):
			var node := shop.get_node_or_null("piece_%s" % piece["id"])
			if node != null:
				sources.append(node)
	for name in ["piece_dressing", "dressing"]:
		var node2 := shop.get_node_or_null(name)
		if node2 != null:
			sources.append(node2)
	var merged := _merge_meshes(shop, sources, skip)
	merged.name = "piece_merged"
	shop.add_child(merged)

func _merge_meshes(base: Node3D, sources: Array, skip: Dictionary) -> Node3D:
	var out := Node3D.new()
	var tools := {}
	var mats := {}
	var used: Array = []
	for src in sources:
		for found in (src as Node).find_children("*", "MeshInstance3D", true, false):
			var mi := found as MeshInstance3D
			if skip.has(mi) or mi.mesh == null or mi.skin != null or not str(mi.skeleton) in ["", ".."]:
				continue
			if not mi.visible and not mi.has_meta("merged"):
				continue
			if mi.mesh is ArrayMesh and (mi.mesh as ArrayMesh).get_blend_shape_count() > 0:
				continue
			var xf := _relative_xf(base, mi)
			var ok := true
			if mi.mesh is ArrayMesh:
				for si in mi.mesh.get_surface_count():
					if (mi.mesh as ArrayMesh).surface_get_primitive_type(si) != Mesh.PRIMITIVE_TRIANGLES:
						ok = false
			if not ok:
				continue
			for si in mi.mesh.get_surface_count():
				var mat: Material = mi.get_active_material(si)
				var key := _mat_key(mat)
				if not tools.has(key):
					var st := SurfaceTool.new()
					st.begin(Mesh.PRIMITIVE_TRIANGLES)
					tools[key] = st
					mats[key] = mat
				(tools[key] as SurfaceTool).append_from(mi.mesh, si, xf)
			used.append(mi)
	for key in tools.keys():
		var st: SurfaceTool = tools[key]
		var mesh := st.commit()
		if mesh == null or mesh.get_surface_count() == 0:
			continue
		var holder := MeshInstance3D.new()
		holder.mesh = mesh
		if mats[key] != null:
			holder.material_override = mats[key]
		out.add_child(holder)
	for mi in used:
		(mi as MeshInstance3D).visible = false
		(mi as MeshInstance3D).set_meta("merged", true)
	return out

# Materials that look the same share one merged mesh, even when the dressing
# made a separate copy of them for every window frame and roof.
func _mat_key(mat: Material) -> String:
	if mat == null:
		return "none"
	if not (mat is StandardMaterial3D):
		return str(mat.get_instance_id())
	var m := mat as StandardMaterial3D
	return "%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s" % [m.albedo_color, m.albedo_texture.get_instance_id() if m.albedo_texture else 0, m.normal_texture.get_instance_id() if m.normal_texture else 0, m.emission_enabled, m.emission, m.emission_energy_multiplier, m.roughness, m.metallic, m.uv1_triplanar, m.uv1_world_triplanar, m.uv1_scale, m.shading_mode, m.transparency, m.cull_mode]

func _relative_xf(base: Node3D, node: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var n: Node = node
	while n != null and n != base:
		if n is Node3D:
			xf = (n as Node3D).transform * xf
		n = n.get_parent()
	return xf

# The door, chest, sanctuary and anything built in the spirit world stand in
# the home world. Out in another world they are not there.
func _away_from_home(piece: Dictionary) -> bool:
	return str(piece["area"]) == "meadow" and not session.in_home_world() and not session.spirit_world().is_empty()

func _piece_node(piece: Dictionary) -> Node3D:
	if str(piece["kind"]) == "door":
		return _swing_door(piece)
	var root := Node3D.new()
	root.name = "piece_%s" % piece["id"]
	var pos: Vector3 = piece["pos"]
	root.position = pos + Vector3(0, float(piece.get("perch", 0.0)) + _ground_under(piece), 0)
	root.rotation.y = float(piece["rot"]) * PI * 0.5
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(float(piece["w"]), float(piece["h"]), float(piece["d"]))
	mesh.mesh = box
	mesh.position = Vector3(0, float(piece["h"]) * 0.5, 0)
	var kind := str(piece["kind"])
	# Feet and fittings stand at the piece origin, so a floor tile sinks to
	# leave only a sliver above it instead of burying the bottom 20 cm.
	if kind == "floor":
		mesh.position.y = session.DOCK_FLOOR - float(piece["h"]) * 0.5
	var shop_floor := kind == "floor" and str(piece["area"]) == "shop"
	var col: Color = kind_color.get(kind, Color(0.5, 0.45, 0.4))
	if kind.begins_with("sigil"):
		col = Color(0.42, 0.75, 0.62)
	var tex_name := _kind_texture(kind)
	if piece.has("skin"):
		tex_name = str(piece["skin"])
	if kind == "road" and str(piece["area"]) in ["forest", "grove"]:
		tex_name = "roadDirt"
	elif kind == "road" and str(piece["area"]) == "ember":
		tex_name = "ash"
	var mat: StandardMaterial3D
	if tex_name != "":
		mat = _mat_tex(tex_name, Vector3(maxf(float(piece["w"]), 0.4), maxf(float(piece["h"]), 0.4), 1.0), Color.WHITE)
	else:
		mat = StandardMaterial3D.new()
		mat.albedo_color = col
	if kind == "light":
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.72, 0.32)
		mat.emission_energy_multiplier = 0.45
	if kind == "window":
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = col
	if shop_floor:
		mat = dressing.floor_mat(pos)
		# Out front the street and sidewalk are drawn instead of the old path tiles.
		mesh.visible = not dressing.outdoors(pos)
	if session.selection.has(piece["id"]):
		mat = mat.duplicate() as StandardMaterial3D
		mat.albedo_color = mat.albedo_color.lightened(0.25)
		mesh.visible = true
	mesh.material_override = _portal_mat(box.size) if kind == "impossible_door" else mat
	root.add_child(mesh)
	var showed_holder := false
	if (kind == "shelf" or kind == "short_shelf") and _attach_shelf_bays(root, piece):
		mesh.visible = false
		showed_holder = true
	# The Meshy display.glb came back as a floor-height slab with no pedestal, so the plinth is built here.
	elif kind != "display" and _attach_glb(root, _meshy_path(str(PIECE_MODELS.get(kind, kind))), float(piece["h"]), "", true, Vector3(float(piece["w"]), float(piece["h"]), float(piece["d"]))):
		mesh.visible = false
		_show_albedo(root.get_node("model"))
		showed_holder = true
	elif kind == "shelf" or kind == "short_shelf":
		mesh.visible = false
		_build_rack(root, piece)
		showed_holder = true
	elif kind == "display":
		mesh.visible = false
		_build_plinth(root, piece)
		showed_holder = true
	elif kind == "stove":
		mesh.visible = false
		_build_stove(root, piece)
		showed_holder = true
	elif kind == "craft_table":
		mesh.visible = false
		_build_craft_table(root, piece)
		showed_holder = true
	elif kind == "craft_bench":
		mesh.visible = false
		_build_craft_bench(root, piece)
		showed_holder = true
	elif kind == "wall" and str(piece["area"]) == "shop":
		mesh.visible = false
		dressing.build_wall(root, piece)
		showed_holder = true
	elif kind == "fireplace":
		mesh.visible = false
		dressing.build_fireplace(root, piece)
		showed_holder = true
	elif kind == "research_desk":
		mesh.visible = false
		_build_research_desk(root, piece)
		showed_holder = true
	elif kind == "sanctuary":
		mesh.visible = false
		_build_sanctuary(root, piece)
		showed_holder = true
	elif kind == "deposit":
		mesh.visible = false
		_build_deposit(root, piece)
		showed_holder = true
	elif kind == "impossible_door":
		_build_portal_frame(root, piece)
		showed_holder = true
	elif piece.has("plot"):
		mesh.visible = false
		_build_plot(root, piece)
		showed_holder = true
	elif piece.has("compost"):
		mesh.visible = false
		_build_compost(root, piece)
		showed_holder = true
	elif kind == "fence":
		mesh.visible = false
		_build_fence(root, piece)
		showed_holder = true
	elif kind == "scarecrow":
		mesh.visible = false
		_build_scarecrow(root)
		showed_holder = true
	var prop := "" if showed_holder else _prop_for(kind)
	if prop != "" and _attach_glb(root, prop, float(piece["h"]), ""):
		mesh.visible = false
		var paint_name := tex_name if tex_name != "" else "wood"
		_fill_missing_textures(root, _tex(paint_name))
	if piece.has("display"):
		_add_stock(root, piece)
	if kind == "light" and str(piece["area"]) == "shop":
		dressing.lamp_glow(root)
	if piece.has("prep") or piece.has("bench"):
		_add_prep_goods(root, piece)
	if bool(piece.get("blocks", false)):
		if bool(piece.get("passage", false)):
			_side_collider(root, float(piece["w"]), float(piece["h"]), float(piece["d"]))
		else:
			var body := StaticBody3D.new()
			var shape := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = box.size
			shape.shape = bs
			shape.position = mesh.position
			body.add_child(shape)
			root.add_child(body)
	if not PLAIN_PIECES.has(kind):
		var label := Label3D.new()
		label.text = _tag_name(piece)
		if piece.has("plot"):
			label.text += "\n" + plot_label(piece)
		label.visible = false
		label.add_to_group("prop_tags")
		label.font_size = PROP_TAG_FONT
		label.position = Vector3(0, float(piece["h"]) + 0.35, 0)
		label.modulate = Color(0.95, 0.91, 0.84)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.no_depth_test = true
		label.fixed_size = true
		label.pixel_size = 0.0009
		label.outline_size = 8
		label.outline_modulate = Color(0.12, 0.08, 0.05, 0.85)
		root.add_child(label)
	return root

# Outdoor ground rolls, so fittings sit on the highest point under them
# instead of sinking into a rise.
func _ground_under(piece: Dictionary) -> float:
	var area := str(piece.get("area", ""))
	if area == "shop" or area == "expedition" or _floorish_kind(str(piece["kind"])) or str(piece["kind"]) in ["sanctuary", "impossible_door"]:
		return 0.0
	var pos: Vector3 = piece["pos"]
	var hw := float(piece["w"]) * 0.5
	var hd := float(piece["d"]) * 0.5
	var top := _height(area, pos.x, pos.z)
	for corner in [Vector2(-hw, -hd), Vector2(hw, -hd), Vector2(-hw, hd), Vector2(hw, hd)]:
		top = maxf(top, _height(area, pos.x + corner.x, pos.z + corner.y))
	return maxf(0.0, top)

func _floorish_kind(kind: String) -> bool:
	return kind in ["floor", "road", "roof", "balcony"]

func _tex(name: String) -> Texture2D:
	if surface_textures.has(name):
		return surface_textures[name]
	var path := "res://assets/meshy/textures/%s.png" % name
	if not ResourceLoader.exists(path):
		path = "res://assets/impact/textures/%s.png" % name
	var tex := load(path) as Texture2D
	surface_textures[name] = tex
	return tex

func _meshy_surface(name: String) -> bool:
	return ResourceLoader.exists("res://assets/meshy/textures/%s.png" % name)

func _plant_sprite(name: String) -> Texture2D:
	var path := "res://assets/meshy/sprites/%s.png" % name
	if not ResourceLoader.exists(path):
		path = "res://assets/impact/vegetation/%s.png" % name
	return load(path) as Texture2D

func _mat_tex(name: String, repeats: Vector3, tint: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	# The old surface art was grey and took its colour from the tint. Meshy art is already coloured.
	mat.albedo_color = tint.lerp(Color.WHITE, 0.65) if _meshy_surface(name) else tint
	var tex := _tex(name)
	if tex != null:
		mat.albedo_texture = tex
		mat.uv1_scale = repeats
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mat.roughness = 0.9
	return mat

func _ground_texture(area: String) -> String:
	match area:
		"shop":
			return "wood"
		"forest":
			return "forest"
		"grove":
			return "moss"
		"ember":
			return "volcanic"
		"crystal":
			return "paleStone"
		"expedition":
			return "shadowFloor"
		_:
			return "grass"

func _kind_texture(kind: String) -> String:
	if kind == "road":
		return "roadStone"
	if kind == "roof":
		return "bark"
	if kind == "sanctuary" or kind == "decor":
		return "moss"
	if kind == "kiln":
		return "volcanic"
	if kind == "forge":
		return "ash"
	if kind == "alchemy" or kind == "window":
		return "wet"
	if kind == "stairs" or kind == "balcony":
		return "roadPlank"
	if kind == "sign":
		return "meadow"
	if kind == "impossible_door" or kind.begins_with("sigil"):
		return "paleStone"
	if kind == "light":
		return "wood"
	# soil is the fallback for any piece that does not have a closer match
	if kind == "research_desk":
		return "soil"
	return "wood"

func _fill_missing_textures(node: Node, tex: Texture2D) -> void:
	if tex == null:
		return
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null and mi.material_override == null:
			for s in mi.mesh.get_surface_count():
				var current := mi.get_active_material(s)
				if current is StandardMaterial3D and (current as StandardMaterial3D).albedo_texture == null:
					var copy := (current as StandardMaterial3D).duplicate() as StandardMaterial3D
					copy.albedo_texture = tex
					copy.albedo_color = Color.WHITE
					copy.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
					var arrays: Array = mi.mesh.surface_get_arrays(s)
					var uv_data: Variant = arrays[Mesh.ARRAY_TEX_UV]
					var has_uv := uv_data is PackedVector2Array and not (uv_data as PackedVector2Array).is_empty()
					if not has_uv:
						copy.uv1_triplanar = true
						copy.uv1_world_triplanar = true
						copy.uv1_scale = Vector3(1.6, 1.6, 1.6)
					mi.set_surface_override_material(s, copy)
	for child in node.get_children():
		_fill_missing_textures(child, tex)

func _prop_for(kind: String) -> String:
	if kind in ["decor", "kiln", "forge", "alchemy"]:
		return "res://assets/impact/props/barrel.glb"
	if kind in ["counter", "storage", "furniture", "sawmill", "bench", "workshop", "register", "research_desk"]:
		return "res://assets/impact/props/crate.glb"
	return ""

# Pieces whose Meshy model has another name.
const PIECE_MODELS := {"alchemy": "alchemy_table", "bench": "workbench", "workshop": "workbench"}
# Harvest spots drawn with a Meshy model when one has been downloaded.
const PLANT_MODELS := {"stone": "rock_stone", "iron": "ore_iron", "crystal": "crystal_cluster", "ember": "ember_rock", "herbs": "herb_meadow", "flowerbed": "flower_meadow", "mushroom": "mushroom"}

func _meshy_path(asset_id: String) -> String:
	return "res://assets/meshy/downloads/%s.glb" % asset_id

func _stock_bits(loc: String) -> String:
	var bag: Dictionary = session.ledger.locations.get(loc, {})
	var bits: PackedStringArray = []
	for item in bag.keys():
		bits.append("%s=%s" % [str(item), str(bag[item])])
	bits.sort()
	return ",".join(bits)

func _board_tops(kind: String, h: float) -> Array:
	return session.board_tops(kind, h)

func _stock_slots(piece: Dictionary, root: Node3D) -> Array:
	var kind := str(piece["kind"])
	var w := float(piece["w"])
	var h := float(piece["h"])
	var d := float(piece["d"])
	if root.has_meta("fitted_size"):
		var fitted: Vector3 = root.get_meta("fitted_size")
		w = fitted.x
		h = fitted.y
		d = fitted.z
	elif root.has_meta("fitted_height"):
		h = float(root.get_meta("fitted_height"))
	var layers: Array = _board_tops(kind, h)
	var cap := int(piece.get("display", {}).get("capacity", 8))
	if cap < 1:
		cap = layers.size()
	var per := maxi(1, int(ceil(float(cap) / float(layers.size()))))
	var span := w * 0.62
	var slots: Array = []
	for layer_y in layers:
		for col in per:
			var x := 0.0 if per == 1 else lerpf(-span * 0.5, span * 0.5, float(col) / float(per - 1))
			slots.append(Vector3(x, float(layer_y), d * 0.04))
	return slots

# A shelf model stretched to fill its whole spot, so a row of them has no gaps and
# the drawn shelf is exactly as big as its collision. The tall shelf is two bays
# side by side; one Meshy bookcase stretched to 2 m wide looks squashed.
func _attach_shelf_bays(root: Node3D, piece: Dictionary) -> bool:
	var kind := str(piece["kind"])
	var path := _meshy_path(kind)
	if not ResourceLoader.exists(path):
		return false
	var packed := ResourceLoader.load(path, "PackedScene") as PackedScene
	if packed == null:
		return false
	var bays := SHELF_BAYS.get(kind, 1) as int
	var w := float(piece["w"])
	var h := float(piece["h"])
	var d := float(piece["d"])
	var bay_w := w / float(bays)
	for i in bays:
		var inst := packed.instantiate() as Node3D
		inst.name = "model" if i == 0 else "model_%d" % i
		root.add_child(inst)
		var measured: Dictionary = _aabb_under(inst, Transform3D.IDENTITY)
		var box: AABB = measured["box"]
		if not bool(measured["found"]) or box.size.x < 0.01 or box.size.y < 0.01 or box.size.z < 0.01:
			inst.queue_free()
			return false
		var k := Vector3(bay_w / box.size.x, h / box.size.y, d / box.size.z)
		inst.scale = k
		var mid := box.position + box.size * 0.5
		inst.position = Vector3(-mid.x * k.x - w * 0.5 + bay_w * (float(i) + 0.5), -box.position.y * k.y, -mid.z * k.z)
		_show_albedo(inst)
	root.set_meta("fitted_height", h)
	root.set_meta("fitted_size", Vector3(w, h, d))
	return true

func _build_rack(root: Node3D, piece: Dictionary) -> void:
	var w := float(piece["w"])
	var h := float(piece["h"])
	var d := float(piece["d"])
	var mat := _mat_tex("wood", Vector3(maxf(w, 0.4), maxf(h, 0.4), 1.0), Color(0.92, 0.78, 0.58))
	var post := 0.07
	for side in [-1.0, 1.0]:
		var upright := MeshInstance3D.new()
		var upright_box := BoxMesh.new()
		upright_box.size = Vector3(post, h, d * 0.82)
		upright.mesh = upright_box
		upright.position = Vector3(side * (w * 0.5 - post * 0.5), h * 0.5, 0)
		upright.material_override = mat
		root.add_child(upright)
	var back := MeshInstance3D.new()
	var back_box := BoxMesh.new()
	back_box.size = Vector3(w, h, 0.045)
	back.mesh = back_box
	back.position = Vector3(0, h * 0.5, -d * 0.38)
	back.material_override = mat
	root.add_child(back)
	var thick := 0.045
	for top_y in _board_tops(str(piece["kind"]), h):
		var board := MeshInstance3D.new()
		var board_box := BoxMesh.new()
		board_box.size = Vector3(maxf(w - post * 2.2, 0.2), thick, d * 0.86)
		board.mesh = board_box
		board.position = Vector3(0, float(top_y) - thick * 0.5, 0.02)
		board.material_override = mat
		root.add_child(board)

func _build_plinth(root: Node3D, piece: Dictionary) -> void:
	var w := float(piece["w"])
	var h := float(piece["h"])
	var d := float(piece["d"])
	var selected: bool = session.selection.has(piece["id"])
	var stone := _mat_tex("paleStone", Vector3(1.0, 1.0, 1.0), Color(0.86, 0.76, 0.62))
	var marble := _mat_tex("marble", Vector3(1.0, 1.0, 1.0), Color.WHITE)
	marble.albedo_color = Color(0.7, 0.69, 0.66)
	marble.roughness = 0.55
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.78, 0.6, 0.3)
	brass.roughness = 0.45
	if selected:
		for m in [stone, marble, brass]:
			m.albedo_color = m.albedo_color.lightened(0.25)
	var top_y: float = _board_tops("display", h)[0]
	var slab := 0.08
	var foot: float = session.DOCK_FLOOR + 0.1
	# Bottom up: plinth foot, step, column, capital, brass band, marble top.
	var parts := [
		[Vector3(w * 0.9, foot, d * 0.9), 0.0, stone],
		[Vector3(w * 0.78, 0.06, d * 0.78), foot, stone],
		[Vector3(w * 0.58, top_y - slab - 0.09 - foot - 0.06, d * 0.58), foot + 0.06, stone],
		[Vector3(w * 0.76, 0.06, d * 0.76), top_y - slab - 0.09, stone],
		[Vector3(w * 0.9, 0.03, d * 0.9), top_y - slab - 0.03, brass],
		[Vector3(w * 0.96, slab, d * 0.96), top_y - slab, marble],
	]
	for part in parts:
		var size: Vector3 = part[0]
		var block := MeshInstance3D.new()
		var block_box := BoxMesh.new()
		block_box.size = size
		block.mesh = block_box
		block.position = Vector3(0, float(part[1]) + size.y * 0.5, 0)
		block.material_override = part[2]
		root.add_child(block)

func _add_stock(root: Node3D, piece: Dictionary) -> void:
	session._ensure_boards(piece)
	var boards: Array = piece["display"].get("boards", [])
	var n := 0
	for i in boards.size():
		var board: Dictionary = boards[i]
		var item := str(board.get("item", ""))
		var qty := int(board.get("qty", 0))
		if item == "" or qty <= 0:
			if item != "" and qty <= 0 and int(board.get("pending", 0)) <= 0:
				_add_remembered(root, piece, item, i)
			continue
		for s in qty:
			_add_good(root, piece, item, _board_slot_local(piece, i, s), n)
			n += 1

const PREP_SLOTS := [Vector2(0.12, -0.17), Vector2(0.12, 0.17), Vector2(0.47, -0.17), Vector2(0.47, 0.17), Vector2(0.82, -0.17), Vector2(0.82, 0.17)]

# Ingredients waiting for the cook sit in bowls on the right of the prep counter.
func _add_prep_goods(root: Node3D, piece: Dictionary) -> void:
	var bag: Dictionary = session.ledger.locations.get("loc:" + str(piece["id"]), {})
	var items: Array = []
	for key in bag.keys():
		if int(bag[key]) > 0:
			items.append(str(key))
	items.sort()
	var top := float(piece["h"])
	for i in mini(items.size(), PREP_SLOTS.size()):
		var item := str(items[i])
		var slot: Vector2 = PREP_SLOTS[i]
		var holder := Node3D.new()
		holder.name = "prep_%s" % item
		holder.position = Vector3(slot.x, top, slot.y)
		root.add_child(holder)
		_prep_bowl(holder)
		holder.add_child(_ingredient_art(item))
		var tag := Label3D.new()
		tag.name = "count"
		tag.text = "×%d" % int(bag[item])
		tag.font_size = 32
		tag.pixel_size = 0.0024
		tag.outline_size = 6
		tag.modulate = Color(0.97, 0.93, 0.84)
		tag.outline_modulate = Color(0.12, 0.08, 0.05, 0.9)
		tag.position = Vector3(0, 0.4, 0)
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.no_depth_test = true
		tag.shaded = false
		holder.add_child(tag)
		holder.set_meta("item", item)

func _prep_bowl(holder: Node3D) -> void:
	var bowl := CylinderMesh.new()
	bowl.top_radius = 0.14
	bowl.bottom_radius = 0.095
	bowl.height = 0.07
	var wood := _mat_tex("wood", Vector3(0.4, 0.4, 1.0), Color(0.78, 0.6, 0.42))
	_add_shape(holder, bowl, Vector3(0, 0.035, 0), wood)
	var hollow := CylinderMesh.new()
	hollow.top_radius = 0.12
	hollow.bottom_radius = 0.12
	hollow.height = 0.01
	_add_shape(holder, hollow, Vector3(0, 0.066, 0), _plain_mat(Color(0.32, 0.22, 0.14)))

func _ingredient_art(item: String) -> Node3D:
	var art := Node3D.new()
	art.name = "art"
	var plant: Dictionary = {}
	for kind in session.content.get("plants", {}).keys():
		var spec: Dictionary = session.content["plants"][kind]
		if str(spec.get("item", "")) == item:
			plant = spec
			break
	var sprite_art := str(plant.get("art", ""))
	if item == "wood":
		var bark := _mat_tex("bark", Vector3(0.3, 0.3, 1.0), Color(0.9, 0.8, 0.7))
		for j in 3:
			var stick := CylinderMesh.new()
			stick.top_radius = 0.035
			stick.bottom_radius = 0.035
			stick.height = 0.24
			var piece_node := _add_shape(art, stick, Vector3(-0.05 + float(j) * 0.05, 0.1 + float(j % 2) * 0.05, 0), bark)
			piece_node.rotation = Vector3(0, 0, PI * 0.5)
		return art
	if sprite_art == "rock" or item in ["stone", "iron_ore", "crystal"]:
		var tones := {"stone": Color(0.55, 0.53, 0.49), "iron_ore": Color(0.42, 0.33, 0.3), "crystal": Color(0.62, 0.72, 0.95)}
		var mat := _plain_mat(tones.get(item, Color(0.55, 0.53, 0.49)), 0.8)
		if item == "crystal":
			mat.emission_enabled = true
			mat.emission = Color(0.4, 0.55, 0.95)
			mat.emission_energy_multiplier = 0.4
			for j in 3:
				var prism := CylinderMesh.new()
				prism.top_radius = 0.0
				prism.bottom_radius = 0.035
				prism.height = 0.16 + float(j) * 0.04
				prism.radial_segments = 5
				var shard := _add_shape(art, prism, Vector3(-0.04 + float(j) * 0.04, 0.07 + prism.height * 0.5, float(j % 2) * 0.03), mat)
				shard.rotation = Vector3(0.0, 0.0, -0.25 + float(j) * 0.25)
			return art
		for lump in [[Vector3(0, 0.1, 0), 0.06], [Vector3(0.06, 0.09, 0.04), 0.045], [Vector3(-0.06, 0.09, -0.03), 0.04]]:
			var ball := SphereMesh.new()
			ball.radius = float(lump[1])
			ball.height = float(lump[1]) * 1.6
			_add_shape(art, ball, lump[0], mat)
		return art
	if item == "pumpkin":
		var gourd := SphereMesh.new()
		gourd.radius = 0.1
		gourd.height = 0.15
		_add_shape(art, gourd, Vector3(0, 0.14, 0), _plain_mat(Color(0.9, 0.5, 0.15), 0.7))
		var stem := CylinderMesh.new()
		stem.top_radius = 0.012
		stem.bottom_radius = 0.018
		stem.height = 0.05
		_add_shape(art, stem, Vector3(0, 0.235, 0), _plain_mat(Color(0.35, 0.45, 0.2)))
		return art
	if item == "wheat":
		var straw := _plain_mat(Color(0.88, 0.74, 0.38), 0.85)
		for j in 5:
			var stalk := CylinderMesh.new()
			stalk.top_radius = 0.012
			stalk.bottom_radius = 0.008
			stalk.height = 0.26
			var s := _add_shape(art, stalk, Vector3(-0.04 + float(j) * 0.02, 0.2, 0), straw)
			s.rotation = Vector3(0, 0, -0.2 + float(j) * 0.1)
		return art
	var tex: Texture2D = _plant_sprite(sprite_art if sprite_art != "" else "herbs")
	var spr := Sprite3D.new()
	spr.name = "sprite"
	spr.texture = tex
	if tex != null:
		spr.pixel_size = 0.3 / float(tex.get_height())
		spr.offset = Vector2(0, float(tex.get_height()) * 0.5)
	spr.position = Vector3(0, 0.05, 0)
	spr.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	spr.double_sided = true
	spr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	spr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	art.add_child(spr)
	return art

func _add_remembered(root: Node3D, piece: Dictionary, item: String, board_i: int) -> void:
	var spec: Dictionary = session.content["items"].get(item, {})
	var note := Label3D.new()
	note.name = "remember_%d" % board_i
	note.text = str(spec.get("name", item))
	note.font_size = 32
	note.pixel_size = 0.003
	note.outline_size = 8
	note.modulate = Color(0.62, 0.56, 0.48)
	note.outline_modulate = Color(0.12, 0.08, 0.05)
	note.position = _board_slot_local(piece, board_i, 0) + Vector3(0, 0.06, 0)
	note.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	note.no_depth_test = true
	note.shaded = false
	root.add_child(note)

func _board_slot_local(piece: Dictionary, board_i: int, slot_i: int) -> Vector3:
	return session.good_local(piece, board_i, slot_i)

func _slot_world(piece: Dictionary, local: Vector3) -> Vector3:
	var yaw := float(piece["rot"]) * PI * 0.5
	var turned := Basis(Vector3.UP, yaw) * local
	return (piece["pos"] as Vector3) + turned

func _good_height(piece: Dictionary) -> float:
	var kind := str(piece["kind"])
	if kind == "short_shelf":
		return 0.24
	if kind == "display":
		return 0.28
	return 0.26

func _add_good(root: Node3D, piece: Dictionary, item: String, at: Vector3, index: int) -> void:
	var holder := Node3D.new()
	holder.name = "good_%d" % index
	holder.position = at
	root.add_child(holder)
	var fit := _good_height(piece)
	if _attach_glb(holder, _meshy_path(item), fit, "", true):
		_show_albedo(holder)
		return
	var look: Dictionary = session.content["items"].get(item, {}).get("look", {})
	if not look.is_empty():
		holder.add_child(GoodsShapes.model(str(look.get("shape", "")), look.get("color", [0.7, 0.5, 0.3]), fit))
		return
	if str(session.content["items"].get(item, {}).get("cat", "")) != "product":
		# Raw wood and ore from the spirit world sit on the shelf as they were cut.
		var raw := _ingredient_art(item)
		raw.scale = Vector3.ONE * clampf(fit / 0.3, 0.8, 1.6)
		holder.add_child(raw)
		return
	var mesh := MeshInstance3D.new()
	mesh.name = "fallback"
	var mat := StandardMaterial3D.new()
	mat.roughness = 0.55
	match item:
		"healing_potion":
			var bottle := CylinderMesh.new()
			bottle.top_radius = 0.045
			bottle.bottom_radius = 0.055
			bottle.height = fit * 0.8
			mesh.mesh = bottle
			mesh.position = Vector3(0, fit * 0.4, 0)
			mat.albedo_color = Color(0.78, 0.14, 0.18)
		"iron_blade":
			var blade := BoxMesh.new()
			blade.size = Vector3(0.04, fit, 0.012)
			mesh.mesh = blade
			mesh.position = Vector3(0, fit * 0.5, 0)
			mat.albedo_color = Color(0.75, 0.78, 0.82)
			mat.metallic = 0.35
		"lantern":
			var lamp := BoxMesh.new()
			lamp.size = Vector3(fit * 0.45, fit * 0.7, fit * 0.45)
			mesh.mesh = lamp
			mesh.position = Vector3(0, fit * 0.35, 0)
			mat.albedo_color = Color(0.98, 0.82, 0.35)
			mat.emission_enabled = true
			mat.emission = Color(1.0, 0.72, 0.28)
			mat.emission_energy_multiplier = 0.35
		"spirit_staff":
			var staff := CylinderMesh.new()
			staff.top_radius = 0.02
			staff.bottom_radius = 0.025
			staff.height = fit
			mesh.mesh = staff
			mesh.position = Vector3(0, fit * 0.5, 0)
			mat.albedo_color = Color(0.45, 0.62, 0.85)
		_:
			var charm := SphereMesh.new()
			charm.radius = fit * 0.28
			charm.height = fit * 0.56
			mesh.mesh = charm
			mesh.position = Vector3(0, fit * 0.28, 0)
			mat.albedo_color = Color(0.78, 0.52, 0.22)
	mesh.material_override = mat
	holder.add_child(mesh)

func _show_albedo(node: Node) -> void:
	# gl_compatibility paints a raw metallic PBR map black or white. Keep the
	# Meshy color texture and drop the metal response so the goods stay readable.
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh != null:
			for s in mesh.mesh.get_surface_count():
				var source := mesh.get_active_material(s) as StandardMaterial3D
				if source == null:
					continue
				var copy := source.duplicate() as StandardMaterial3D
				if copy == null:
					continue
				if copy.albedo_texture != null:
					copy.albedo_color = Color.WHITE
				copy.metallic = 0.0
				copy.roughness = maxf(copy.roughness, 0.55)
				copy.emission_enabled = false
				mesh.set_surface_override_material(s, copy)
	for child in node.get_children():
		_show_albedo(child)

func _side_collider(root: Node3D, w: float, h: float, d: float) -> void:
	for side in [-1.0, 1.0]:
		var body := StaticBody3D.new()
		var shape := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(w * 0.28, h, d)
		shape.shape = bs
		shape.position = Vector3(side * w * 0.36, h * 0.5, 0)
		body.add_child(shape)
		root.add_child(body)

func _swing_door(piece: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "piece_%s" % piece["id"]
	root.position = piece["pos"]
	root.rotation.y = float(piece["rot"]) * PI * 0.5
	var w := float(piece["w"])
	var h := float(piece["h"])
	var d := float(piece["d"])
	var open := bool(piece.get("open", false))
	var selected: bool = session.selection.has(piece["id"])
	var wood := _door_wood(selected, false)
	var jamb_w := 0.22
	for side in [-1.0, 1.0]:
		var post := MeshInstance3D.new()
		var post_box := BoxMesh.new()
		post_box.size = Vector3(jamb_w, h, maxf(d, 0.18) + 0.08)
		post.mesh = post_box
		post.position = Vector3(side * (w * 0.5 - jamb_w * 0.5), h * 0.5, 0)
		post.material_override = wood
		root.add_child(post)
		var post_body := StaticBody3D.new()
		var post_shape := CollisionShape3D.new()
		var post_bs := BoxShape3D.new()
		post_bs.size = post_box.size
		post_shape.shape = post_bs
		post_shape.position = post.position
		post_body.add_child(post_shape)
		root.add_child(post_body)
	var lintel := BoxMesh.new()
	lintel.size = Vector3(w - jamb_w, 0.16, maxf(d, 0.18) + 0.1)
	_add_shape(root, lintel, Vector3(0, h - 0.08, 0), wood)
	var sill := BoxMesh.new()
	sill.size = Vector3(w - jamb_w * 1.2, 0.06, maxf(d, 0.18) + 0.16)
	_add_shape(root, sill, Vector3(0, 0.03, 0.02), _door_wood(selected, true))
	var hinge := Node3D.new()
	hinge.position = Vector3(-w * 0.5 + jamb_w, 0, 0)
	hinge.rotation.y = -1.25 if open else 0.0
	root.add_child(hinge)
	var leaf_w := w - jamb_w * 2.0 - 0.06
	var leaf_h := h - 0.28
	var leaf := Node3D.new()
	leaf.name = "leaf"
	leaf.position = Vector3(0.03, 0.08, 0)
	hinge.add_child(leaf)
	# A Meshy door leaf replaces the built one when assets/meshy/downloads/shop_door.glb is present.
	if not _attach_shop_door(leaf, leaf_w, leaf_h):
		_build_heavy_door(leaf, leaf_w, leaf_h, selected)
	if not open:
		var slab := StaticBody3D.new()
		var slab_shape := CollisionShape3D.new()
		var slab_bs := BoxShape3D.new()
		slab_bs.size = Vector3(leaf_w, h, maxf(d, 0.16))
		slab_shape.shape = slab_bs
		slab_shape.position = Vector3(0, h * 0.5, 0)
		slab.add_child(slab_shape)
		root.add_child(slab)
	var label := Label3D.new()
	label.text = "%s: %s" % [str(piece["name"]), "open" if open else "closed"]
	label.visible = false
	label.add_to_group("prop_tags")
	label.font_size = PROP_TAG_FONT
	label.position = Vector3(0, h + 0.35, 0)
	label.modulate = Color(0.95, 0.91, 0.84)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.fixed_size = true
	label.pixel_size = 0.0009
	label.outline_size = 8
	label.outline_modulate = Color(0.12, 0.08, 0.05, 0.85)
	root.add_child(label)
	return root

func _door_wood(selected: bool, darker: bool) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	var tex := _tex("wood")
	if tex != null:
		mat.albedo_texture = tex
		mat.uv1_scale = Vector3(0.8, 1.6, 0.8)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# The oak texture is honey coloured. Multiplying it down reads as a dark stain, with the grain still visible.
	mat.albedo_color = Color(0.28, 0.15, 0.08) if darker else Color(0.46, 0.26, 0.14)
	if selected:
		mat.albedo_color = mat.albedo_color.lightened(0.28)
	mat.roughness = 0.58
	return mat

func _door_iron(selected: bool) -> StandardMaterial3D:
	var mat := _plain_mat(Color(0.28, 0.26, 0.24), 0.34)
	mat.metallic = 0.82
	if selected:
		mat.albedo_color = mat.albedo_color.lightened(0.35)
	return mat

func _attach_shop_door(leaf: Node3D, leaf_w: float, leaf_h: float) -> bool:
	var path := _meshy_path("shop_door")
	if not ResourceLoader.exists(path):
		return false
	var holder := Node3D.new()
	holder.name = "shop_door"
	holder.position = Vector3(leaf_w * 0.5, 0, 0)
	leaf.add_child(holder)
	return _attach_glb(holder, path, leaf_h, "", true, Vector3(leaf_w, leaf_h, 0.22))

func _build_heavy_door(leaf: Node3D, leaf_w: float, leaf_h: float, selected: bool) -> void:
	var wood := _door_wood(selected, false)
	var iron := _door_iron(selected)
	var plank_d := 0.13
	var count := 5
	var seam := 0.016
	var pw := (leaf_w - seam * float(count - 1)) / float(count)
	var ph := leaf_h - 0.04
	for i in count:
		var shade := wood.duplicate() as StandardMaterial3D
		shade.albedo_color = wood.albedo_color.darkened(0.05 * float(i % 2))
		var board := BoxMesh.new()
		board.size = Vector3(pw, ph, plank_d)
		_add_shape(leaf, board, Vector3(pw * 0.5 + float(i) * (pw + seam), 0.02 + ph * 0.5, 0), shade)
	# Rails stand proud of the planks on the street side (local -Z).
	var face_z := -plank_d * 0.5
	var rail := BoxMesh.new()
	rail.size = Vector3(leaf_w, 0.14, 0.045)
	for y in [0.12, leaf_h * 0.52, leaf_h - 0.1]:
		_add_shape(leaf, rail, Vector3(leaf_w * 0.5, y, face_z - 0.022), wood)
	var strap := BoxMesh.new()
	strap.size = Vector3(leaf_w * 0.9, 0.055, 0.018)
	var stud := CylinderMesh.new()
	stud.top_radius = 0.016
	stud.bottom_radius = 0.02
	stud.height = 0.028
	for y in [0.2, leaf_h - 0.18]:
		_add_shape(leaf, strap, Vector3(leaf_w * 0.5, y, face_z - 0.05), iron)
		for i in 4:
			var sx := leaf_w * (0.16 + 0.22 * float(i))
			var nail := _add_shape(leaf, stud, Vector3(sx, y, face_z - 0.07), iron)
			nail.rotation.x = PI * 0.5
	var barrel := CylinderMesh.new()
	barrel.top_radius = 0.032
	barrel.bottom_radius = 0.032
	barrel.height = 0.18
	for y in [0.34, leaf_h - 0.36]:
		var pin := _add_shape(leaf, barrel, Vector3(0.03, y, 0.0), iron)
		pin.rotation.x = PI * 0.5
	var plate := BoxMesh.new()
	plate.size = Vector3(0.14, 0.2, 0.02)
	var handle_x := leaf_w - 0.24
	var handle_y := leaf_h * 0.46
	_add_shape(leaf, plate, Vector3(handle_x, handle_y, face_z - 0.055), iron)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.045
	ring.outer_radius = 0.078
	var pull := _add_shape(leaf, ring, Vector3(handle_x, handle_y - 0.02, face_z - 0.1), iron)
	pull.rotation.x = PI * 0.5

func _sync_actors(delta: float) -> void:
	var keep := {}
	var talking := {}
	var area := shown_area
	if area != "expedition":
		for w in session.workers:
			if str(w["area"]) != area or bool(w["suspended"]):
				continue
			if area == "meadow" and not session.in_home_world():
				continue
			keep[str(w["id"])] = true
			var node := _actor(str(w["id"]), _spirit_color(str(w["spirit_id"])), 1.15, str(w["spirit_id"]))
			node.position = w["pos"]
			if area == "shop" or area == "expedition":
				node.position.y = 0.0
			else:
				node.position.y = _height(area, node.position.x, node.position.z)
			_pose_spirit(node, w, delta)
			var stocking: Variant = _stock_look(w)
			if stocking is Vector3 and node.position.distance_to(stocking) < 1.8:
				_face_toward(node, delta, stocking)
			else:
				_face_walk(node, delta, _worker_look(w))
			_set_label(node, "%s\n%s" % [w["name"], w["label"]])
			if float(w.get("say_t", 0.0)) > 0.0 and str(w.get("say", "")) != "":
				talking[str(w["id"])] = true
				_show_bubble(str(w["id"]), str(w["say"]), node.global_position + Vector3(0, 2.35, 0), float(w["say_t"]))
		for c in session.customers:
			if area != "shop":
				continue
			keep[str(c["id"])] = true
			var node2 := _actor(str(c["id"]), Color(0.72, 0.62, 0.48), 1.65, "", _pick(VILLAGERS, str(c["id"])))
			node2.position = c["pos"] + Vector3(0, 0.06, 0)
			if not _customer_mood(node2, c):
				_pose_actor(node2, delta, true)
			else:
				# Still tracked, so the mood ends as soon as they walk on.
				var was_at: Vector3 = node2.get_meta("prev", node2.position)
				node2.set_meta("speed_now", (node2.position - was_at).length() / maxf(delta, 0.001))
				node2.set_meta("prev", node2.position)
			var face_at: Variant = null
			if str(c["phase"]) == "checkout" or float(c.get("coin", 0.0)) > 0.0:
				var reg: Dictionary = session._first_kind("register")
				if not reg.is_empty():
					face_at = reg["pos"]
			elif str(c["phase"]) == "pickup":
				var rack: Dictionary = session.get_piece(str(c.get("display_id", "")))
				if not rack.is_empty():
					face_at = rack["pos"]
			_face_walk(node2, delta, face_at)
			_set_label(node2, session.customer_blurb(c))
			_sync_storm(node2, c)
			_sync_pay_coin(node2, c)
			if float(c.get("say_t", 0.0)) > 0.0 and str(c.get("say", "")) != "":
				talking[str(c["id"])] = true
				_show_bubble(str(c["id"]), str(c["say"]), node2.global_position + Vector3(0, 2.75, 0), float(c["say_t"]))
		for sigil in session.sigils:
			if str(sigil["area"]) != area:
				continue
			for node_row in sigil["nodes"]:
				var nid := str(node_row["id"])
				keep[nid] = true
				var amount := int(node_row["amount"])
				var mesh := _actor(nid, _resource_color(str(sigil["resource"])), 0.45)
				mesh.position = node_row["pos"]
				mesh.visible = amount > 0
				mesh.scale = Vector3.ONE * (0.4 + float(amount) / float(maxi(1, node_row["max"])))
				_set_label(mesh, "")
	else:
		for foe in session.combat.get("enemies", []):
			if not bool(foe.get("alive", false)):
				continue
			keep[str(foe["id"])] = true
			var node3 := _actor(str(foe["id"]), Color(0.7, 0.22, 0.2), 1.35, "", _pick(FOES, str(foe["id"])))
			node3.position = foe["pos"]
			_pose_actor(node3, delta)
			_set_label(node3, "%s %d" % [foe["name"], int(foe["hp"])])
		var party: Array = session.combat.get("party", [])
		var idx := int(session.combat.get("active_index", 0))
		if idx >= 0 and idx < party.size():
			var sid := str(party[idx]["spirit_id"])
			keep["fighter"] = true
			var fighter := _actor("fighter", _spirit_color(sid), 1.15, sid)
			fighter.position = session.player_pos + Vector3(0.6, 0, 0.4)
			_pose_actor(fighter, delta)
			_set_label(fighter, str(session.spirits[sid]["name"]))
	for id in actors.keys():
		if not keep.has(id):
			actors[id].queue_free()
			actors.erase(id)
	for id in bubbles.keys():
		if not talking.has(id):
			bubbles[id].queue_free()
			bubbles.erase(id)

func _show_bubble(id: String, text: String, at: Vector3, left: float) -> void:
	var box: PanelContainer = bubbles.get(id, null)
	if box == null or not is_instance_valid(box):
		box = PanelContainer.new()
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.98, 0.96, 0.9, 0.95)
		style.border_color = Color(0.35, 0.26, 0.18)
		style.set_border_width_all(2)
		style.set_corner_radius_all(10)
		style.content_margin_left = 12
		style.content_margin_right = 12
		style.content_margin_top = 6
		style.content_margin_bottom = 6
		box.add_theme_stylebox_override("panel", style)
		var words := Label.new()
		words.name = "words"
		words.add_theme_color_override("font_color", Color(0.22, 0.16, 0.1))
		words.add_theme_font_size_override("font_size", 20)
		box.add_child(words)
		hud.add_child(box)
		# Under every panel, so an open menu is never covered by a customer talking.
		hud.move_child(box, 0)
		bubbles[id] = box
	var words_label: Label = box.get_node("words")
	words_label.text = text
	box.reset_size()
	if cam == null or cam.is_position_behind(at):
		box.visible = false
		return
	box.visible = true
	var spot := cam.unproject_position(at)
	box.position = spot - Vector2(box.size.x * 0.5, box.size.y)
	box.modulate.a = clampf(left / 0.6, 0.0, 1.0)

func _actor_node(id: String) -> Node3D:
	var node: Variant = actors.get(id, null)
	if node is Node3D and is_instance_valid(node):
		return node
	return null

func villager_head(path: String) -> float:
	if not VILLAGERS.has(path):
		return 0.0
	var step := float(absi(hash(path.get_file())) % 7 - 3) / 3.0
	return HEAD_HEIGHT + HEAD_SPREAD * step

func _actor(id: String, color: Color, height: float, spirit_id: String = "", model_override: String = "") -> Node3D:
	if actors.has(id):
		var existing: Node3D = actors[id]
		if str(existing.get_meta("spirit", "")) == spirit_id and str(existing.get_meta("model", "")) == model_override:
			return existing
		existing.queue_free()
		actors.erase(id)
	var root := Node3D.new()
	root.set_meta("spirit", spirit_id)
	root.set_meta("model", model_override)
	var model_path := model_override
	if model_path == "" and spirit_id != "":
		model_path = "res://assets/spirits/%s.glb" % spirit_id
	# In the tree before the mesh, so the walk cycle can be measured in meters.
	add_child(root)
	actors[id] = root
	var attached := _attach_glb(root, model_path, height, "Idle", false, Vector3.ZERO, villager_head(model_path))
	if attached and spirit_id != "":
		var skel := _find_skeleton(root.get_node_or_null("model"))
		if skel != null:
			var pose := SpiritPose.new()
			pose.name = "pose"
			skel.add_child(pose)
			pose.setup(skel)
			root.set_meta("pose", pose)
	if not attached:
		var mesh := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.28
		cap.height = maxf(height, 0.7)
		mesh.mesh = cap
		mesh.position = Vector3(0, height * 0.5 + 0.28, 0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mesh.material_override = mat
		root.add_child(mesh)
	var label := Label3D.new()
	label.name = "tag"
	label.add_to_group("people_tags")
	label.font_size = PEOPLE_TAG_FONT
	label.position = Vector3(0, height + 0.8, 0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	# The same size on screen at any distance: a customer brushing past the camera
	# used to fill the view with their tag, and far ones were unreadable.
	label.fixed_size = true
	label.pixel_size = 0.0011
	label.outline_size = 10
	label.outline_modulate = Color(0.12, 0.08, 0.05, 0.9)
	label.modulate = Color(0.95, 0.91, 0.84)
	root.add_child(label)
	return root

func _place_impact_creatures() -> void:
	var meadow: Node3D = areas["meadow"]
	_stand_creature(meadow, "res://assets/creatures/ahuizotl.glb", "Ahuizotl", Vector3(6.5, 0, 5.5), 1.5, "")
	exhibit_dog = _stand_creature(meadow, "res://assets/spirits/black_dog.glb", "Black Dog", Vector3(-5.5, 0, 6.5), 1.15, "Idle")

func _stand_creature(parent: Node3D, path: String, label_text: String, pos: Vector3, height: float, clip: String) -> Node3D:
	var root := Node3D.new()
	root.name = label_text.replace(" ", "")
	pos.y = _height("meadow", pos.x, pos.z)
	root.position = pos
	parent.add_child(root)
	_attach_glb(root, path, height, clip)
	var tag := Label3D.new()
	tag.text = label_text
	tag.position = Vector3(0, height + 0.45, 0)
	_float_tag(tag, "people_tags", 34)
	root.add_child(tag)
	return root

func _sync_vegetation() -> void:
	var meadow: Node3D = areas.get("meadow", null)
	if meadow == null:
		return
	var chunked: bool = not session.spirit_world().is_empty()
	var sig := ""
	if chunked:
		# Plants are only ever added; the count and the last id say when.
		sig = "%d:%s" % [session.plants.size(), str(session.plants[-1]["id"]) if not session.plants.is_empty() else ""]
	else:
		var ids: Array = []
		for plant in session.plants:
			ids.append(str(plant["id"]))
		sig = ",".join(ids)
	if chunked:
		var keys := spirit_chunks.keys()
		keys.sort()
		sig += "|" + ",".join(keys) + "|" + str(session.world_tile)
	if sig != plant_sig:
		plant_sig = sig
		for node in plant_nodes.values():
			if is_instance_valid(node):
				(node as Node3D).queue_free()
		plant_nodes.clear()
		if not chunked:
			for plant in session.plants:
				plant_nodes[str(plant["id"])] = _make_plant(meadow, plant)
		else:
			# A world's plants are drawn in each loaded chunk of a tile showing that
			# world. The tile the shaman is in uses the plain plant id, so taps and
			# the growth display find it; neighbors' copies are keyed by tile.
			var by_world := {}
			for plant in session.plants:
				var wid: String = session.plant_world(plant)
				if not by_world.has(wid):
					by_world[wid] = []
				by_world[wid].append(plant)
			var span: float = session.world_span()
			for key in spirit_chunks.keys():
				var chunk: Node3D = spirit_chunks[key]
				var bits: PackedStringArray = str(key).split(",")
				var tile := Vector2i(int(bits[0]), int(bits[1]))
				var local := Vector2i(int(bits[2]), int(bits[3]))
				var wid := str(session.world_at(tile).get("id", ""))
				for plant in by_world.get(wid, []):
					if session.spirit_chunk_of(plant["pos"]) != local:
						continue
					var node := _make_plant(chunk, plant)
					var at: Vector3 = plant["pos"]
					node.position.y = _spirit_height_g(at.x + float(tile.x) * span, at.z + float(tile.y) * span)
					var nkey := str(plant["id"]) if tile == session.world_tile else "%s|%s" % [str(key), str(plant["id"])]
					plant_nodes[nkey] = node
		if not greenery_done and not chunked:
			greenery_done = true
			_scatter_greenery(meadow)
	if shown_area != "meadow":
		return
	var near: Vector3 = player.global_position if player != null else Vector3.ZERO
	for plant in session.plants:
		var root: Node3D = plant_nodes.get(str(plant["id"]), null)
		if root == null:
			continue
		var full := float(plant["amount"]) / float(maxi(1, int(plant["max"])))
		var art: Node3D = root.get_node_or_null("art")
		if art != null:
			var tall := str(plant["kind"]) == "timber"
			var s := (0.9 + 0.1 * full) if tall else (0.55 + 0.45 * full)
			art.scale = Vector3.ONE * s
			var spr := art as Sprite3D
			if spr != null:
				spr.modulate = Color(1, 1, 1).lerp(Color(0.55, 0.5, 0.42), 1.0 - full)
		var tag: Label3D = root.get_node_or_null("tag")
		if tag != null:
			var close := Vector2(near.x, near.z).distance_to(Vector2(root.position.x, root.position.z)) < 5.0
			if close:
				var item_name := str(session.content["items"].get(str(plant["item"]), {}).get("name", plant["item"]))
				if int(plant["amount"]) > 0:
					tag.text = "%s: %d left" % [item_name, int(plant["amount"])]
				else:
					tag.text = "%s: back in %d s" % [item_name, session.regrow_seconds(plant)]
				tag.modulate = Color(0.95, 0.91, 0.84) if int(plant["amount"]) > 0 else Color(0.75, 0.7, 0.62)

# The built-in trees plus any Meshy trees that have been downloaded.
func _timber_models() -> Array:
	var list: Array = TIMBER.duplicate()
	for id in ["tree_meadow", "tree_forest"]:
		if ResourceLoader.exists(_meshy_path(id)):
			list.append(_meshy_path(id))
	return list

const TIMBER := [
	"res://assets/impact/trees/tree-broadleaf.glb",
	"res://assets/impact/trees/tree-birch.glb",
	"res://assets/impact/trees/ancient_broadleaf.glb",
	"res://assets/impact/trees/tree-pine.glb",
	"res://assets/impact/trees/mossbearded_cedar.glb",
	"res://assets/impact/trees/swamp_willow.glb",
]
const GREENERY := ["grass", "grass", "fern", "flowerbed", "grass", "ivy", "hedge", "roots", "bramble", "marsh"]

# The spirit world's ground. One set of hill waves runs across every world,
# so the ground meets where one world's edge joins the next. Each world's
# middle is a level clearing, where the home world keeps its door and circle.
func _spirit_height(x: float, z: float) -> float:
	var span: float = session.world_span()
	return _spirit_height_g(x + float(session.world_tile.x) * span, z + float(session.world_tile.y) * span)

func _spirit_height_g(x: float, z: float) -> float:
	var world: Dictionary = session.spirit_world()
	var h := 0.0
	for wave in world.get("hills", []):
		h += float(wave["amp"]) * sin(x * float(wave["fx"]) + float(wave["phase"])) * cos(z * float(wave["fz"]) - float(wave["phase"]) * 0.5)
	var span: float = session.world_span()
	var lx: float = x - round(x / span) * span
	var lz: float = z - round(z / span) * span
	var t := clampf((Vector2(lx, lz).length() - 9.0) / 9.0, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t) * (0.9 + h * 0.7)

func _chunk_rect(cx: int, cz: int) -> Rect2:
	var size := float(session.spirit_worlds.get("chunk_size", 36.0))
	var half := float(session.spirit_worlds.get("half", 36.0))
	return Rect2(-half + float(cx) * size, -half + float(cz) * size, size, size)

# The color of a chunk anywhere in the endless spirit world, by global chunk
# index: which world's tile it is in, and which of that world's chunks.
func _global_chunk_tint(i: int, j: int) -> Color:
	var nx := int(session.spirit_worlds.get("chunks_x", 2))
	var nz := int(session.spirit_worlds.get("chunks_z", 2))
	var tile := Vector2i(floori(float(i) / float(nx)), floori(float(j) / float(nz)))
	var local := Vector2i(i - tile.x * nx, j - tile.y * nz)
	for c in session.world_at(tile).get("chunks", []):
		if int(c["cx"]) == local.x and int(c["cz"]) == local.y:
			var t: Array = c.get("tint", [0.5, 0.6, 0.4])
			return Color(float(t[0]), float(t[1]), float(t[2]))
	return Color(0.5, 0.6, 0.4)

func _chunk_tint_g(x: float, z: float) -> Color:
	# Blend between chunk centers so neither biomes nor worlds meet at a hard seam.
	var size := float(session.spirit_worlds.get("chunk_size", 36.0))
	var half := float(session.spirit_worlds.get("half", 36.0))
	var fx := (x + half) / size - 0.5
	var fz := (z + half) / size - 0.5
	var i0 := floori(fx)
	var j0 := floori(fz)
	var ax := fx - float(i0)
	var az := fz - float(j0)
	var a := _global_chunk_tint(i0, j0).lerp(_global_chunk_tint(i0 + 1, j0), ax)
	var b := _global_chunk_tint(i0, j0 + 1).lerp(_global_chunk_tint(i0 + 1, j0 + 1), ax)
	return a.lerp(b, az)

func _tile_offset(tile: Vector2i) -> Vector3:
	var span: float = session.world_span()
	return Vector3(float(tile.x - session.world_tile.x) * span, 0.0, float(tile.y - session.world_tile.y) * span)

func _update_spirit_chunks(delta: float) -> void:
	if session.spirit_world().is_empty() or not areas.has("meadow"):
		return
	# The first chunks wait for the plant models, behind the loading screen.
	if spirit_chunks.is_empty() and _meadow_models_loading() > 0:
		return
	# Nothing of the spirit world is built until the shaman goes there, so a new
	# game opens on the shop alone.
	if str(session.view_area) != "meadow":
		return
	chunk_check_t -= delta
	if chunk_check_t > 0.0 and not spirit_chunks.is_empty():
		return
	chunk_check_t = 0.25
	var here: Vector3 = player.global_position if player != null and str(session.view_area) == "meadow" else session.meadow_gate
	var p := Vector2(here.x, here.z)
	var nx := int(session.spirit_worlds.get("chunks_x", 2))
	var nz := int(session.spirit_worlds.get("chunks_z", 2))
	var cur: Vector2i = session.world_tile
	var wanted := {}
	for ty in range(cur.y - 1, cur.y + 2):
		for tx in range(cur.x - 1, cur.x + 2):
			var tile := Vector2i(tx, ty)
			var off := _tile_offset(tile)
			for cz in nz:
				for cx in nx:
					var rect := _chunk_rect(cx, cz)
					rect.position += Vector2(off.x, off.z)
					var nearest := Vector2(clampf(p.x, rect.position.x, rect.end.x), clampf(p.y, rect.position.y, rect.end.y))
					var gap := p.distance_to(nearest)
					var key := "%d,%d,%d,%d" % [tx, ty, cx, cz]
					if gap <= CHUNK_LOAD or (spirit_chunks.has(key) and gap <= CHUNK_DROP):
						wanted[key] = true
						if not spirit_chunks.has(key):
							spirit_chunks[key] = _build_spirit_chunk(tile, cx, cz)
	for key in spirit_chunks.keys():
		if not wanted.has(key):
			var node: Node3D = spirit_chunks[key]
			spirit_chunks.erase(key)
			areas["meadow"].remove_child(node)
			node.queue_free()

# After a crossing every chunk sits one world-width further over.
func _place_spirit_chunks() -> void:
	for key in spirit_chunks.keys():
		var bits: PackedStringArray = str(key).split(",")
		(spirit_chunks[key] as Node3D).position = _tile_offset(Vector2i(int(bits[0]), int(bits[1])))

func _build_spirit_chunk(tile: Vector2i, cx: int, cz: int) -> Node3D:
	var world: Dictionary = session.world_at(tile)
	var rect := _chunk_rect(cx, cz)
	var span: float = session.world_span()
	var gx := float(tile.x) * span
	var gz := float(tile.y) * span
	var root := Node3D.new()
	root.name = "chunk_%d_%d_%d_%d" % [tile.x, tile.y, cx, cz]
	root.set_meta("tile", tile)
	root.position = _tile_offset(tile)
	areas["meadow"].add_child(root)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 18
	var step := rect.size.x / float(n)
	for zi in n:
		for xi in n:
			var x0 := rect.position.x + float(xi) * step
			var z0 := rect.position.y + float(zi) * step
			var pts := []
			for off in [Vector2(0, 0), Vector2(step, 0), Vector2(0, step), Vector2(step, step)]:
				var x: float = x0 + off.x
				var z: float = z0 + off.y
				pts.append(Vector3(x, _spirit_height_g(x + gx, z + gz), z))
			for tri in [[0, 1, 2], [1, 3, 2]]:
				var a: Vector3 = pts[tri[0]]
				var b: Vector3 = pts[tri[1]]
				var c: Vector3 = pts[tri[2]]
				var nrm := (b - a).cross(c - a)
				if nrm.y < 0.0:
					nrm = -nrm
				nrm = nrm.normalized() if nrm.length_squared() > 0.000001 else Vector3.UP
				for v in [a, b, c]:
					tool.set_normal(nrm)
					tool.set_color(_chunk_tint_g(v.x + gx, v.z + gz))
					tool.set_uv(Vector2(v.x, v.z) * 0.55)
					tool.add_vertex(v)
	var ground := MeshInstance3D.new()
	ground.name = "ground"
	ground.mesh = tool.commit()
	var mat := _mat_tex(_ground_texture("meadow"), Vector3.ONE, Color.WHITE).duplicate() as StandardMaterial3D
	mat.vertex_color_use_as_albedo = true
	ground.material_override = mat
	root.add_child(ground)
	var body := StaticBody3D.new()
	body.name = "ground_body"
	var col := CollisionShape3D.new()
	var terrain := ground.mesh.create_trimesh_shape() as ConcavePolygonShape3D
	terrain.backface_collision = true
	col.shape = terrain
	body.add_child(col)
	root.add_child(body)
	var i := 0
	for d in world.get("decor", []):
		var x := float(d["x"])
		var z := float(d["z"])
		if not rect.has_point(Vector2(x, z)):
			continue
		i += 1
		if d.has("tree"):
			var tree := Node3D.new()
			tree.name = "rim_tree_%d" % i
			tree.position = Vector3(x, _spirit_height_g(x + gx, z + gz), z)
			tree.rotation.y = float(i) * 1.7
			root.add_child(tree)
			_attach_glb(tree, str(TIMBER[int(d["tree"]) % TIMBER.size()]), float(d.get("h", 6.5)), "")
			_fill_missing_textures(tree, _tex("bark"))
			continue
		var tex: Texture2D = _plant_sprite(str(d.get("art", "grass")))
		if tex == null:
			continue
		var spr := Sprite3D.new()
		spr.name = "greenery_%d" % i
		spr.texture = tex
		spr.pixel_size = float(d.get("h", 0.9)) / float(tex.get_height())
		spr.offset = Vector2(0, float(tex.get_height()) * 0.5)
		spr.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		spr.shaded = false
		spr.double_sided = true
		spr.flip_h = i % 2 == 0
		spr.modulate = Color(0.9, 0.93, 0.88)
		spr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		spr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spr.position = Vector3(x, _spirit_height_g(x + gx, z + gz), z)
		root.add_child(spr)
	return root

func _scatter_greenery(meadow: Node3D) -> void:
	for i in 72:
		var ang := float(i) * 2.399
		var r := 7.0 + fmod(float(i) * 7.31, 24.0)
		var x := cos(ang) * r
		var z := sin(ang) * r
		var near_plant := false
		for plant in session.plants:
			if Vector2(x, z).distance_to(Vector2(plant["pos"].x, plant["pos"].z)) < 1.6:
				near_plant = true
				break
		if near_plant:
			continue
		var art := str(GREENERY[i % GREENERY.size()])
		var tex: Texture2D = _plant_sprite(art)
		if tex == null:
			continue
		var spr := Sprite3D.new()
		spr.name = "greenery_%d" % i
		spr.texture = tex
		var h := 0.7 + fmod(float(i) * 0.37, 0.6)
		spr.pixel_size = h / float(tex.get_height())
		spr.offset = Vector2(0, float(tex.get_height()) * 0.5)
		spr.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		spr.shaded = false
		spr.double_sided = true
		spr.flip_h = i % 2 == 0
		spr.modulate = Color(0.9, 0.93, 0.88)
		spr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		spr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spr.position = Vector3(x, _height("meadow", x, z), z)
		meadow.add_child(spr)

func _make_plant(meadow: Node3D, plant: Dictionary) -> Node3D:
	var spec: Dictionary = session.content["plants"].get(str(plant["kind"]), {})
	var height := float(spec.get("height", 1.0))
	var root := Node3D.new()
	root.name = "plant_" + str(plant["id"])
	var at: Vector3 = plant["pos"]
	root.position = Vector3(at.x, _height("meadow", at.x, at.z), at.z)
	meadow.add_child(root)
	var variant := int(plant.get("variant", 0))
	var art := str(spec.get("art", ""))
	var model_id := str(PLANT_MODELS.get(str(spec.get("rock", "stone")) if art == "rock" else art, ""))
	if model_id != "" and ResourceLoader.exists(_meshy_path(model_id)):
		var shaped := Node3D.new()
		shaped.name = "art"
		shaped.rotation.y = float(absi(str(plant["id"]).hash()) % 628) / 100.0
		root.add_child(shaped)
		var tall := height if art != "rock" else maxf(height, 0.9)
		_attach_glb(shaped, _meshy_path(model_id), tall * (0.9 + float(variant % 3) * 0.1), "")
		# Herbs, flowers and mushrooms are too small for their shadow to matter,
		# and each is a detailed model: drawing it again for the sun cost a lot.
		if art != "rock":
			for found in shaped.find_children("*", "GeometryInstance3D", true, false):
				(found as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif art == "rock":
		root.add_child(_rock_outcrop(str(spec.get("rock", "stone")), variant))
	elif art == "tree":
		var holder := Node3D.new()
		holder.name = "art"
		holder.rotation.y = float(absi(str(plant["id"]).hash()) % 628) / 100.0
		root.add_child(holder)
		var trees := _timber_models()
		_attach_glb(holder, str(trees[variant % trees.size()]), height, "")
		_fill_missing_textures(holder, _tex("bark"))
	else:
		var spr := Sprite3D.new()
		spr.name = "art"
		var tex: Texture2D = _plant_sprite(str(spec.get("art", "grass")))
		spr.texture = tex
		if tex != null:
			spr.pixel_size = height / float(tex.get_height())
			spr.offset = Vector2(0, float(tex.get_height()) * 0.5)
		spr.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		spr.shaded = false
		spr.double_sided = true
		spr.flip_h = variant % 2 == 1
		spr.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		spr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(spr)
		if bool(spec.get("hang", false)):
			spr.position.y = 2.32 - height
			_planter_frame(root)
	var tag := Label3D.new()
	tag.name = "tag"
	# Tall trees carry their name at head height, where it is on the screen.
	tag.position = Vector3(0, minf(2.7 if bool(spec.get("hang", false)) else height + 0.35, 2.6), 0)
	_float_tag(tag, "plant_tags", PROP_TAG_FONT)
	root.add_child(tag)
	return root

func _rock_outcrop(rock: String, variant: int) -> Node3D:
	var holder := Node3D.new()
	holder.name = "art"
	holder.rotation.y = float(variant) * 1.9
	var body := MeshInstance3D.new()
	body.mesh = GoodsShapes.boulder(rock, variant)
	body.material_override = GoodsShapes._material()
	holder.add_child(body)
	if rock == "crystal":
		var glass := StandardMaterial3D.new()
		glass.albedo_color = Color(0.55, 0.85, 1.0)
		glass.emission_enabled = true
		glass.emission = Color(0.35, 0.7, 1.0)
		glass.emission_energy_multiplier = 0.6
		glass.roughness = 0.2
		for spike in [[Vector3(0, 0.75, 0), 0.9, 0.0], [Vector3(0.3, 0.55, 0.15), 0.6, 0.35], [Vector3(-0.28, 0.5, -0.1), 0.55, -0.4], [Vector3(0.05, 0.45, -0.38), 0.45, 0.25]]:
			var prism := MeshInstance3D.new()
			var cone := CylinderMesh.new()
			cone.top_radius = 0.0
			cone.bottom_radius = 0.14
			cone.height = float(spike[1])
			cone.radial_segments = 6
			prism.mesh = cone
			prism.position = spike[0]
			prism.rotation.z = float(spike[2])
			prism.material_override = glass
			holder.add_child(prism)
	return holder

func _build_research_desk(root: Node3D, piece: Dictionary) -> void:
	var w := float(piece["w"])
	var d := float(piece["d"])
	var h := float(piece["h"])
	var wood: StandardMaterial3D = dressing.timber_mat()
	var dark: StandardMaterial3D = dressing.surface("timber_old", 1.4, Color(0.55, 0.45, 0.38))
	dressing._box(root, Vector3(w, 0.07, d), Vector3(0, h - 0.035, 0), wood)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			dressing._box(root, Vector3(0.08, h - 0.07, 0.08), Vector3(sx * (w * 0.5 - 0.07), (h - 0.07) * 0.5, sz * (d * 0.5 - 0.07)), dark)
	dressing._box(root, Vector3(w * 0.46, 0.18, d - 0.12), Vector3(w * 0.22, h - 0.16, 0), dark)
	dressing._box(root, Vector3(w - 0.14, 0.04, d - 0.14), Vector3(0, 0.16, 0), dark)
	var page := _plain_mat(Color(0.92, 0.87, 0.74))
	var cover := _plain_mat(Color(0.42, 0.16, 0.12))
	var book := Node3D.new()
	book.position = Vector3(-w * 0.12, h, 0.02)
	book.rotation.y = 0.2
	root.add_child(book)
	dressing._box(book, Vector3(0.5, 0.02, 0.34), Vector3(0, 0.01, 0), cover)
	for side in [-1.0, 1.0]:
		var leaf: MeshInstance3D = dressing._box(book, Vector3(0.23, 0.03, 0.31), Vector3(side * 0.12, 0.035, 0), page)
		leaf.rotation.z = side * -0.09
	for i in 3:
		var scroll := CylinderMesh.new()
		scroll.top_radius = 0.035
		scroll.bottom_radius = 0.035
		scroll.height = 0.34
		var s := _add_shape(root, scroll, Vector3(w * 0.3, h + 0.04 + float(i) * 0.06, -d * 0.18 + float(i % 2) * 0.05), page)
		s.rotation.z = PI * 0.5
		s.rotation.y = float(i) * 0.25
	var stub := CylinderMesh.new()
	stub.top_radius = 0.035
	stub.bottom_radius = 0.04
	stub.height = 0.14
	_add_shape(root, stub, Vector3(-w * 0.4, h + 0.07, -d * 0.25), _plain_mat(Color(0.9, 0.86, 0.72)))
	var flame := SphereMesh.new()
	flame.radius = 0.025
	flame.height = 0.07
	_add_shape(root, flame, Vector3(-w * 0.4, h + 0.17, -d * 0.25), dressing.glow(Color(1.0, 0.7, 0.3), 3.0))
	var ink := CylinderMesh.new()
	ink.top_radius = 0.03
	ink.bottom_radius = 0.045
	ink.height = 0.08
	_add_shape(root, ink, Vector3(w * 0.05, h + 0.04, -d * 0.3), _plain_mat(Color(0.08, 0.1, 0.14), 0.2))

# The sanctuary is walked over, so it stays a low dais with nothing to bump into.
func _build_sanctuary(root: Node3D, piece: Dictionary) -> void:
	var r := minf(float(piece["w"]), float(piece["d"])) * 0.5
	var stone: StandardMaterial3D = dressing.surface("flagstone_old", 2.0, Color(0.82, 0.86, 0.8), 0.85)
	var moss := _plain_mat(Color(0.3, 0.42, 0.22))
	var base := CylinderMesh.new()
	base.top_radius = r
	base.bottom_radius = r + 0.08
	base.height = 0.1
	base.radial_segments = 32
	_add_shape(root, base, Vector3(0, 0.05, 0), moss)
	var top := CylinderMesh.new()
	top.top_radius = r - 0.12
	top.bottom_radius = r - 0.08
	top.height = 0.06
	top.radial_segments = 32
	_add_shape(root, top, Vector3(0, 0.12, 0), stone)
	var rune := TorusMesh.new()
	rune.inner_radius = r * 0.62
	rune.outer_radius = r * 0.62 + 0.06
	rune.rings = 48
	rune.ring_segments = 6
	var ring := _add_shape(root, rune, Vector3(0, 0.155, 0), dressing.glow(Color(0.4, 0.95, 0.8), 1.6))
	ring.scale = Vector3(1, 0.25, 1)
	for i in 6:
		var a := float(i) / 6.0 * TAU
		var mark := BoxMesh.new()
		mark.size = Vector3(0.08, 0.01, 0.26)
		var m := _add_shape(root, mark, Vector3(cos(a), 0, sin(a)) * r * 0.38 + Vector3(0, 0.155, 0), dressing.glow(Color(0.4, 0.95, 0.8), 1.2))
		m.rotation.y = -a
	var light := OmniLight3D.new()
	light.light_color = Color(0.45, 1.0, 0.85)
	light.light_energy = 0.6
	light.omni_range = r * 2.2
	light.position = Vector3(0, 0.5, 0)
	root.add_child(light)
	# The rock stays the center. A ring and eight flat stones sit around it, and none of them block a walk.
	var ground := TorusMesh.new()
	ground.inner_radius = 1.85
	ground.outer_radius = 2.25
	ground.rings = 48
	ground.ring_segments = 8
	var rite := _add_shape(root, ground, Vector3(0, 0.02, 0), dressing.glow(Color(0.55, 0.85, 1.0), 0.35), Vector3(1, 0.12, 1))
	rite.name = "rite_ring"
	for n in 8:
		var ang := TAU * float(n) / 8.0 + PI / 8.0
		var rock := CylinderMesh.new()
		rock.top_radius = 0.42
		rock.bottom_radius = 0.48
		rock.height = 0.12
		rock.radial_segments = 16
		var stone_node := _add_shape(root, rock, Vector3(cos(ang), 0.06, sin(ang)) * 2.6, stone)
		stone_node.name = "rite_stone_%d" % n

func _build_deposit(root: Node3D, piece: Dictionary) -> void:
	var w := float(piece["w"])
	var d := float(piece["d"])
	var slab := BoxMesh.new()
	slab.size = Vector3(w * 0.78, 0.05, d * 0.78)
	_add_shape(root, slab, Vector3(0, 0.045, 0), _plain_mat(Color(0.16, 0.14, 0.12)))
	var rim := BoxMesh.new()
	rim.size = Vector3(w, 0.04, d)
	var frame := _add_shape(root, rim, Vector3(0, 0.02, 0), dressing.glow(Color(0.85, 0.68, 0.28), 0.45))
	frame.name = "deposit_frame"

# The way between the shop and the spirit world: slow light turning inward.
const PORTAL_SHADER := """
shader_type spatial;
render_mode unshaded, fog_disabled;
uniform vec2 half_size = vec2(0.8, 1.4);
varying vec3 spot;
void vertex() { spot = VERTEX; }
void fragment() {
	vec2 q = spot.xy / half_size;
	float r = length(q);
	float a = atan(q.y, q.x);
	float arms = 0.5 + 0.5 * sin(a * 3.0 + r * 6.5 + TIME * 1.3);
	float rings = 0.5 + 0.5 * sin(r * 9.0 + TIME * 2.0 + arms * 2.0);
	vec3 deep = vec3(0.02, 0.20, 0.24);
	vec3 bright = vec3(0.20, 0.92, 0.78);
	vec3 c = mix(deep, bright, clamp(arms * 0.6 + rings * 0.3, 0.0, 1.0));
	c = mix(vec3(0.85, 1.0, 0.95), c, smoothstep(0.0, 0.6, r));
	ALBEDO = c;
}
"""

func _portal_mat(size: Vector3) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = PORTAL_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("half_size", Vector2(size.x, size.y) * 0.5)
	return mat

func _build_portal_frame(root: Node3D, piece: Dictionary) -> void:
	var w := float(piece["w"])
	var d := float(piece["d"])
	var h := float(piece["h"])
	var stone: StandardMaterial3D = dressing.timber_mat() if str(piece["area"]) == "shop" else dressing.wall_mat()
	var shine := OmniLight3D.new()
	shine.light_color = Color(0.35, 1.0, 0.85)
	shine.light_energy = 1.4
	shine.omni_range = 5.0
	shine.position = Vector3(0, h * 0.5, -0.9 if str(piece["area"]) == "shop" else 0.9)
	root.add_child(shine)
	var body := StaticBody3D.new()
	root.add_child(body)
	for side in [-1.0, 1.0]:
		var size := Vector3(0.32, h + 0.1, d + 0.2)
		var at := Vector3(side * (w * 0.5 + 0.16), (h + 0.1) * 0.5, 0)
		dressing._box(root, size, at, stone)
		var shape := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		shape.shape = bs
		shape.position = at
		body.add_child(shape)
	dressing._box(root, Vector3(w + 0.84, 0.34, d + 0.3), Vector3(0, h + 0.27, 0), stone)
	dressing._box(root, Vector3(w + 0.9, 0.12, d + 0.6), Vector3(0, 0.06, 0), stone)

func _build_stove(root: Node3D, piece: Dictionary) -> void:
	var w := float(piece["w"])
	var d := float(piece["d"])
	var h := float(piece["h"])
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.2, 0.19, 0.19)
	iron.metallic = 0.55
	iron.roughness = 0.45
	var plate := StandardMaterial3D.new()
	plate.albedo_color = Color(0.1, 0.1, 0.11)
	plate.metallic = 0.4
	plate.roughness = 0.6
	var copper := StandardMaterial3D.new()
	copper.albedo_color = Color(0.72, 0.42, 0.24)
	copper.metallic = 0.7
	copper.roughness = 0.35
	var glows: Array = []
	_stove_box(root, Vector3(w, h - 0.06, d), Vector3(0, (h - 0.06) * 0.5, 0), iron)
	_stove_box(root, Vector3(w + 0.04, 0.06, d + 0.04), Vector3(0, h - 0.03, 0), plate)
	_stove_box(root, Vector3(w * 0.56, h * 0.44, 0.03), Vector3(0, h * 0.4, -d * 0.5 - 0.01), plate)
	var window := _glow_mat(Color(1.0, 0.45, 0.12))
	glows.append(window)
	_stove_box(root, Vector3(w * 0.34, h * 0.16, 0.02), Vector3(0, h * 0.44, -d * 0.5 - 0.03), window)
	_stove_box(root, Vector3(w * 0.4, 0.04, 0.05), Vector3(0, h * 0.66, -d * 0.5 - 0.04), copper)
	for x in [-w * 0.25, w * 0.25]:
		var ring := MeshInstance3D.new()
		var rm := CylinderMesh.new()
		rm.top_radius = 0.2
		rm.bottom_radius = 0.2
		rm.height = 0.02
		ring.mesh = rm
		ring.position = Vector3(x, h + 0.01, 0)
		var flame := _glow_mat(Color(1.0, 0.35, 0.08))
		glows.append(flame)
		ring.material_override = flame
		root.add_child(ring)
	var pot := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.24
	pm.bottom_radius = 0.18
	pm.height = 0.3
	pot.mesh = pm
	pot.position = Vector3(-w * 0.25, h + 0.17, 0)
	pot.material_override = copper
	root.add_child(pot)
	var brew := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.21
	bm.bottom_radius = 0.21
	bm.height = 0.02
	brew.mesh = bm
	brew.position = Vector3(-w * 0.25, h + 0.3, 0)
	var brew_mat := _glow_mat(Color(0.55, 0.95, 0.5))
	glows.append(brew_mat)
	brew.material_override = brew_mat
	root.add_child(brew)
	var pipe := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.08
	cm.bottom_radius = 0.08
	cm.height = 1.5
	pipe.mesh = cm
	pipe.position = Vector3(w * 0.36, h + 0.75, d * 0.3)
	pipe.material_override = iron
	root.add_child(pipe)
	stove_glow[str(piece["id"])] = glows

func _build_craft_table(root: Node3D, piece: Dictionary) -> void:
	var w := float(piece["w"])
	var d := float(piece["d"])
	var h := float(piece["h"])
	var timber := StandardMaterial3D.new()
	timber.albedo_color = Color(0.45, 0.28, 0.16)
	timber.roughness = 0.78
	var plank := StandardMaterial3D.new()
	plank.albedo_color = Color(0.62, 0.42, 0.24)
	plank.roughness = 0.7
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.28, 0.28, 0.3)
	iron.metallic = 0.65
	iron.roughness = 0.4
	for corner in [Vector3(-w * 0.38, h * 0.38, -d * 0.32), Vector3(w * 0.38, h * 0.38, -d * 0.32), Vector3(-w * 0.38, h * 0.38, d * 0.32), Vector3(w * 0.38, h * 0.38, d * 0.32)]:
		_stove_box(root, Vector3(0.1, h * 0.76, 0.1), corner, timber)
	_stove_box(root, Vector3(w, 0.1, d), Vector3(0, h - 0.05, 0), plank)
	_stove_box(root, Vector3(w * 0.92, 0.04, d * 0.55), Vector3(0, h * 0.62, 0), timber)
	# A vise on the right end, so the table reads as a place to work rather than a counter.
	_stove_box(root, Vector3(0.16, 0.1, d * 0.42), Vector3(w * 0.42, h + 0.05, 0), iron)
	_stove_box(root, Vector3(0.06, 0.16, d * 0.28), Vector3(w * 0.5, h + 0.12, 0), iron)
	var screw := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 0.04
	sm.bottom_radius = 0.04
	sm.height = 0.22
	screw.mesh = sm
	screw.rotation.z = PI * 0.5
	screw.position = Vector3(w * 0.42, h + 0.14, 0)
	screw.material_override = iron
	root.add_child(screw)
	var handle := MeshInstance3D.new()
	var hm := CylinderMesh.new()
	hm.top_radius = 0.025
	hm.bottom_radius = 0.025
	hm.height = 0.28
	handle.mesh = hm
	handle.rotation.x = PI * 0.5
	handle.position = Vector3(w * 0.28, h + 0.16, 0)
	var oak := StandardMaterial3D.new()
	oak.albedo_color = Color(0.72, 0.5, 0.28)
	handle.material_override = oak
	root.add_child(handle)
	# A mallet and a curled shaving on the top.
	var mallet := MeshInstance3D.new()
	var mm := CylinderMesh.new()
	mm.top_radius = 0.07
	mm.bottom_radius = 0.07
	mm.height = 0.16
	mallet.mesh = mm
	mallet.rotation.z = PI * 0.5
	mallet.position = Vector3(-w * 0.18, h + 0.08, d * 0.12)
	mallet.material_override = timber
	root.add_child(mallet)
	_stove_box(root, Vector3(0.28, 0.03, 0.03), Vector3(-w * 0.18, h + 0.04, -0.02), oak)
	var lamp := _glow_mat(Color(1.0, 0.72, 0.32))
	_stove_box(root, Vector3(0.08, 0.08, 0.08), Vector3(-w * 0.34, h + 0.08, -d * 0.2), lamp)
	if not stove_glow.has(str(piece["id"])):
		stove_glow[str(piece["id"])] = []
	stove_glow[str(piece["id"])].append(lamp)

func _build_craft_bench(root: Node3D, piece: Dictionary) -> void:
	var w := float(piece["w"])
	var d := float(piece["d"])
	var h := float(piece["h"])
	var timber := StandardMaterial3D.new()
	timber.albedo_color = Color(0.4, 0.26, 0.15)
	timber.roughness = 0.8
	var seat := StandardMaterial3D.new()
	seat.albedo_color = Color(0.58, 0.4, 0.22)
	seat.roughness = 0.68
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.35, 0.28, 0.2)
	cloth.roughness = 0.9
	for corner in [Vector3(-w * 0.4, h * 0.36, -d * 0.28), Vector3(w * 0.4, h * 0.36, -d * 0.28), Vector3(-w * 0.4, h * 0.36, d * 0.28), Vector3(w * 0.4, h * 0.36, d * 0.28)]:
		_stove_box(root, Vector3(0.08, h * 0.72, 0.08), corner, timber)
	_stove_box(root, Vector3(w, 0.08, d), Vector3(0, h - 0.04, 0), seat)
	_stove_box(root, Vector3(w * 0.86, h * 0.28, 0.06), Vector3(0, h + h * 0.1, d * 0.28), timber)
	# A tray of parts, the bench's job the way the prep counter holds ingredients.
	_stove_box(root, Vector3(w * 0.34, 0.04, d * 0.46), Vector3(-w * 0.22, h + 0.02, 0), cloth)
	var bowl := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.1
	bm.bottom_radius = 0.07
	bm.height = 0.06
	bowl.mesh = bm
	bowl.position = Vector3(w * 0.22, h + 0.05, 0)
	var clay := StandardMaterial3D.new()
	clay.albedo_color = Color(0.55, 0.32, 0.2)
	bowl.material_override = clay
	root.add_child(bowl)

func _stove_box(root: Node3D, size: Vector3, at: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position = at
	mi.material_override = mat
	root.add_child(mi)

func _glow_mat(col: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col.darkened(0.55)
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 0.05
	return mat

func _pulse_stoves() -> void:
	for id in stove_glow.keys():
		var busy: bool = session.stove_busy(str(id)) or session.table_busy(str(id))
		var energy := 0.04
		if busy:
			energy = 1.1 + 0.45 * sin(Time.get_ticks_msec() / 160.0 + float(absi(str(id).hash()) % 7))
		for mat in stove_glow[id]:
			(mat as StandardMaterial3D).emission_energy_multiplier = energy

func _pulse_circle() -> void:
	var meadow: Node3D = areas.get("meadow", null)
	if meadow == null:
		return
	var ring := meadow.find_child("rite_ring", true, false) as MeshInstance3D
	if ring == null:
		return
	var mat := ring.material_override as StandardMaterial3D
	if mat == null:
		return
	var energy := 0.35
	var phase := str(session.circle_phase)
	if phase == "rite":
		var u := 1.0 - clampf(float(session.circle_t) / float(session.RITE_SECONDS), 0.0, 1.0)
		energy = 0.6 + u * 2.2 + 0.35 * sin(Time.get_ticks_msec() / 90.0)
	elif phase == "combine":
		energy = 2.4 + 0.4 * sin(Time.get_ticks_msec() / 70.0)
	elif phase == "ready":
		energy = 1.3 + 0.4 * sin(Time.get_ticks_msec() / 220.0)
	mat.emission_energy_multiplier = energy

func _sync_circle_goods() -> void:
	var meadow: Node3D = areas.get("meadow", null)
	if meadow == null:
		return
	if circle_goods == null or not is_instance_valid(circle_goods):
		circle_goods = Node3D.new()
		circle_goods.name = "circle_goods"
		meadow.add_child(circle_goods)
	var spots: Dictionary = session.circle_spots()
	if spots.is_empty():
		circle_goods.visible = false
		return
	circle_goods.visible = true
	var center: Vector3 = spots["center"]
	var rocks: Array = spots["rocks"]
	var fly := 0.0
	if str(session.circle_phase) == "combine":
		fly = 1.0 - clampf(float(session.circle_t) / float(session.COMBINE_SECONDS), 0.0, 1.0)
	_sync_circle_slot(-1, center, str(session.circle_center))
	for i in rocks.size():
		var item := ""
		if i < session.circle_outer.size():
			item = str(session.circle_outer[i])
		var rock: Vector3 = rocks[i]
		var at := rock
		if item != "":
			at = rock.lerp(center, fly)
		_sync_circle_slot(i, at, item)
	_sync_circle_swirl(center)

func _sync_circle_slot(slot: int, at: Vector3, item: String) -> void:
	var node_name := "slot_%d" % (slot + 1)
	var node := circle_goods.get_node_or_null(node_name) as Node3D
	if node == null:
		node = Node3D.new()
		node.name = node_name
		var tag := Label3D.new()
		tag.name = "tag"
		tag.font_size = 28
		tag.position = Vector3(0, 0.52, 0)
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.no_depth_test = true
		tag.pixel_size = 0.004
		tag.modulate = Color(0.95, 0.91, 0.84)
		node.add_child(tag)
		circle_goods.add_child(node)
	node.position = at + Vector3(0, 0.13, 0)
	node.visible = item != ""
	if item == "":
		var gone := node.get_node_or_null("art")
		if gone != null:
			node.remove_child(gone)
			gone.queue_free()
		return
	var art := node.get_node_or_null("art") as Node3D
	if art == null or str(art.get_meta("item", "")) != item:
		if art != null:
			node.remove_child(art)
			art.queue_free()
		art = _offer_visual(item)
		art.name = "art"
		art.set_meta("item", item)
		node.add_child(art)
		var label := node.get_node("tag") as Label3D
		label.text = session._item_label(item)
	var scale := 1.0
	if str(session.circle_phase) == "ready" and slot == -1:
		scale = 1.25
	if int(session.circle_pop) == slot and float(session.circle_pop_t) > 0.0:
		var p := 1.0 - clampf(float(session.circle_pop_t) / 0.4, 0.0, 1.0)
		scale *= p
	node.scale = Vector3.ONE * scale

func _offer_visual(item: String) -> Node3D:
	var spec: Dictionary = session.content["items"].get(item, {})
	var cat := str(spec.get("cat", ""))
	if item.begins_with("rite_") or cat == "rite":
		var glow := Node3D.new()
		var mesh := MeshInstance3D.new()
		var orb := SphereMesh.new()
		orb.radius = 0.16
		orb.height = 0.32
		mesh.mesh = orb
		mesh.position = Vector3(0, 0.18, 0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.75, 0.95, 0.82)
		mat.emission_enabled = true
		mat.emission = Color(0.75, 0.95, 0.82)
		mat.emission_energy_multiplier = 1.6
		mesh.material_override = mat
		glow.add_child(mesh)
		return glow
	if cat == "product" or session.sells_on_shelf(item):
		var holder := Node3D.new()
		_add_good(holder, {"kind": "display"}, item, Vector3.ZERO, 0)
		return holder
	return _ingredient_art(item)

func _sync_circle_swirl(center: Vector3) -> void:
	var phase := str(session.circle_phase)
	var live := phase == "rite" or phase == "combine"
	var spin := float(Time.get_ticks_msec()) / 280.0
	var radius := 2.35
	if phase == "combine":
		var fold := 1.0 - clampf(float(session.circle_t) / float(session.COMBINE_SECONDS), 0.0, 1.0)
		radius = lerpf(2.35, 0.35, fold)
	elif phase == "rite":
		var wake := 1.0 - clampf(float(session.circle_t) / float(session.RITE_SECONDS), 0.0, 1.0)
		radius = lerpf(2.75, 2.05, wake)
	for n in 8:
		var orb_name := "swirl_%d" % n
		var orb := circle_goods.get_node_or_null(orb_name) as Node3D
		if orb == null:
			orb = Node3D.new()
			orb.name = orb_name
			var mesh := MeshInstance3D.new()
			var ball := SphereMesh.new()
			ball.radius = 0.07
			ball.height = 0.14
			mesh.mesh = ball
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.75, 0.95, 1.0)
			mat.emission_enabled = true
			mat.emission = Color(0.65, 0.92, 1.0)
			mat.emission_energy_multiplier = 2.6
			mesh.material_override = mat
			orb.add_child(mesh)
			var light := OmniLight3D.new()
			light.light_color = Color(0.7, 0.95, 1.0)
			light.light_energy = 1.6
			light.omni_range = 2.4
			orb.add_child(light)
			circle_goods.add_child(orb)
		orb.visible = live
		if not live:
			continue
		var ang := spin + TAU * float(n) / 8.0
		orb.position = center + Vector3(cos(ang) * radius, 0.62 + 0.1 * sin(ang * 2.0), sin(ang) * radius)

func _planter_frame(root: Node3D) -> void:
	var mat := _mat_tex("wood", Vector3.ONE, Color(0.62, 0.46, 0.3))
	for x in [-0.75, 0.75]:
		var post := MeshInstance3D.new()
		var pm := BoxMesh.new()
		pm.size = Vector3(0.12, 2.3, 0.12)
		post.mesh = pm
		post.position = Vector3(x, 1.15, 0)
		post.material_override = mat
		root.add_child(post)
	var beam := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(1.75, 0.12, 0.14)
	beam.mesh = bm
	beam.position = Vector3(0, 2.3, 0)
	beam.material_override = mat
	root.add_child(beam)

func _plain_mat(col: Color, rough: float = 0.9) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = rough
	return mat

func _add_shape(root: Node3D, mesh: Mesh, at: Vector3, mat: Material, scale := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = at
	mi.scale = scale
	mi.material_override = mat
	root.add_child(mi)
	return mi

func plot_label(piece: Dictionary) -> String:
	var bed: Dictionary = piece["plot"]
	match session.plot_stage(piece):
		"empty":
			return "empty"
		"ripe":
			return "%s ripe" % str(session.crop_spec(str(bed["planted"])).get("name", ""))
	var name := str(session.crop_spec(str(bed["planted"])).get("name", ""))
	if bool(bed.get("tended", false)):
		return "%s growing" % name
	if int(bed.get("dry", 0)) > 0:
		return "%s wilting, tend it" % name
	return "%s needs tending" % name

func _plot_slots(n: int, w: float, d: float) -> Array:
	var cols := 2 if n <= 4 else 4
	var rows := maxi(1, ceili(float(n) / float(cols)))
	if n <= 2:
		rows = 1
	var out: Array = []
	for i in n:
		var cx := i % cols
		var cz := i / cols
		var x := (float(cx) + 0.5) / float(cols) * w * 0.8 - w * 0.4
		var z := (float(cz) + 0.5) / float(rows) * d * 0.8 - d * 0.4
		out.append(Vector3(x, 0, z))
	return out

func _build_plot(root: Node3D, piece: Dictionary) -> void:
	var w := float(piece["w"])
	var d := float(piece["d"])
	var bed: Dictionary = piece["plot"]
	var fert := bool(bed.get("fert", false))
	var soil := _mat_tex("soil", Vector3(w, d, 1.0), Color(0.62, 0.48, 0.36) if not fert else Color(0.42, 0.32, 0.24))
	var dirt := BoxMesh.new()
	dirt.size = Vector3(w - 0.12, 0.16, d - 0.12)
	_add_shape(root, dirt, Vector3(0, 0.08, 0), soil)
	var plank := _mat_tex("wood", Vector3.ONE, Color(0.6, 0.44, 0.28))
	for side in [-1.0, 1.0]:
		var long := BoxMesh.new()
		long.size = Vector3(w, 0.22, 0.08)
		_add_shape(root, long, Vector3(0, 0.11, side * (d * 0.5 - 0.04)), plank)
		var short := BoxMesh.new()
		short.size = Vector3(0.08, 0.22, d)
		_add_shape(root, short, Vector3(side * (w * 0.5 - 0.04), 0.11, 0), plank)
	if fert:
		var speck := _plain_mat(Color(0.86, 0.82, 0.7))
		var grain := SphereMesh.new()
		grain.radius = 0.025
		grain.height = 0.05
		for i in 10:
			var fx := (float((i * 37) % 17) / 17.0 - 0.5) * (w - 0.3)
			var fz := (float((i * 53) % 13) / 13.0 - 0.5) * (d - 0.3)
			_add_shape(root, grain, Vector3(fx, 0.17, fz), speck)
	var planted := str(bed.get("planted", ""))
	if planted == "":
		var furrow := BoxMesh.new()
		furrow.size = Vector3(w - 0.3, 0.03, 0.07)
		var dark := _plain_mat(Color(0.26, 0.18, 0.12))
		for z in [-d * 0.22, d * 0.22]:
			_add_shape(root, furrow, Vector3(0, 0.17, z), dark)
		return
	var grow: float = session.plot_progress(piece)
	var ripe: bool = session.plot_stage(piece) == "ripe"
	var wilting := int(bed.get("dry", 0)) > 0 and not ripe
	var leaf := _plain_mat(Color(0.55, 0.47, 0.24) if wilting else Color(0.32, 0.6, 0.26))
	var tone: Array = session.crop_spec(planted).get("color", [0.8, 0.7, 0.3])
	var crop_mat := _plain_mat(Color(float(tone[0]), float(tone[1]), float(tone[2])), 0.7)
	for spot in _plot_slots(int(bed["slots"]), w, d):
		var at: Vector3 = spot + Vector3(0, 0.16, 0)
		if not ripe:
			var sprout := CylinderMesh.new()
			sprout.top_radius = 0.02
			sprout.bottom_radius = 0.05
			sprout.height = 0.12 + 0.4 * grow
			_add_shape(root, sprout, at + Vector3(0, sprout.height * 0.5, 0), leaf)
			var bud := SphereMesh.new()
			bud.radius = 0.05 + 0.09 * grow
			bud.height = bud.radius * 1.2
			_add_shape(root, bud, at + Vector3(0, sprout.height, 0), leaf)
		elif planted == "pumpkin":
			var gourd := SphereMesh.new()
			gourd.radius = 0.2
			gourd.height = 0.3
			_add_shape(root, gourd, at + Vector3(0, 0.15, 0), crop_mat)
			var stem := CylinderMesh.new()
			stem.top_radius = 0.02
			stem.bottom_radius = 0.03
			stem.height = 0.1
			_add_shape(root, stem, at + Vector3(0, 0.34, 0), leaf)
			var vine := SphereMesh.new()
			vine.radius = 0.12
			vine.height = 0.08
			_add_shape(root, vine, at + Vector3(0.18, 0.04, 0.1), leaf)
		elif planted == "mushroom":
			var stipe := CylinderMesh.new()
			stipe.top_radius = 0.035
			stipe.bottom_radius = 0.05
			stipe.height = 0.18
			var cap := SphereMesh.new()
			cap.radius = 0.13
			cap.height = 0.12
			var pale := _plain_mat(Color(0.92, 0.9, 0.84))
			for k in 3:
				var ang := float(k) / 3.0 * TAU + 0.4
				var off := Vector3(cos(ang) * 0.1, 0, sin(ang) * 0.1)
				var s := 1.0 - 0.2 * float(k)
				_add_shape(root, stipe, at + off + Vector3(0, 0.09 * s, 0), pale)
				_add_shape(root, cap, at + off + Vector3(0, 0.18 * s, 0), crop_mat)
		elif planted in ["herb", "wildflower", "brambleberry"]:
			var bush := SphereMesh.new()
			bush.radius = 0.2
			bush.height = 0.3
			_add_shape(root, bush, at + Vector3(0, 0.15, 0), leaf)
			var dot := SphereMesh.new()
			dot.radius = 0.05 if planted != "herb" else 0.07
			dot.height = dot.radius * 2.0
			var dot_mat := crop_mat if planted != "herb" else _plain_mat(Color(0.5, 0.78, 0.4))
			for k in 6:
				var ang := float(k) / 6.0 * TAU
				var lift := 0.2 + 0.08 * float(k % 2)
				_add_shape(root, dot, at + Vector3(cos(ang) * 0.15, lift, sin(ang) * 0.15), dot_mat)
		else:
			var stalk := CylinderMesh.new()
			stalk.top_radius = 0.012
			stalk.bottom_radius = 0.018
			stalk.height = 0.62
			var head := CylinderMesh.new()
			head.top_radius = 0.012
			head.bottom_radius = 0.035
			head.height = 0.16
			for k in 5:
				var ang := float(k) / 5.0 * TAU
				var off := Vector3(cos(ang) * 0.09, 0, sin(ang) * 0.09)
				_add_shape(root, stalk, at + off + Vector3(0, 0.31, 0), crop_mat)
				_add_shape(root, head, at + off + Vector3(0, 0.68, 0), crop_mat)

func _compost_fill(piece: Dictionary) -> float:
	var cap := maxf(1.0, float(piece["compost"].get("capacity", 40)))
	return clampf(float(session.ledger.total("loc:" + str(piece["id"]))) / cap, 0.0, 1.0)

func _build_compost(root: Node3D, piece: Dictionary) -> void:
	var w := float(piece["w"])
	var d := float(piece["d"])
	var h := float(piece["h"])
	var slat := _mat_tex("wood", Vector3.ONE, Color(0.55, 0.4, 0.26))
	for y in [0.15, 0.45, 0.75]:
		for side in [-1.0, 1.0]:
			var long := BoxMesh.new()
			long.size = Vector3(w, 0.2, 0.06)
			_add_shape(root, long, Vector3(0, y, side * (d * 0.5 - 0.03)), slat)
			var short := BoxMesh.new()
			short.size = Vector3(0.06, 0.2, d)
			_add_shape(root, short, Vector3(side * (w * 0.5 - 0.03), y, 0), slat)
	var post := BoxMesh.new()
	post.size = Vector3(0.1, h, 0.1)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_add_shape(root, post, Vector3(sx * (w * 0.5 - 0.05), h * 0.5, sz * (d * 0.5 - 0.05)), slat)
	var fill := _compost_fill(piece)
	var heap := BoxMesh.new()
	heap.size = Vector3(w - 0.14, 0.06 + (h - 0.2) * fill, d - 0.14)
	_add_shape(root, heap, Vector3(0, heap.size.y * 0.5, 0), _mat_tex("soil", Vector3.ONE, Color(0.38, 0.28, 0.18)))
	if fill > 0.05:
		var scrap := SphereMesh.new()
		scrap.radius = 0.07
		scrap.height = 0.06
		var green := _plain_mat(Color(0.4, 0.55, 0.24))
		for i in 4:
			_add_shape(root, scrap, Vector3((float(i % 2) - 0.5) * w * 0.4, heap.size.y, (float(i / 2) - 0.5) * d * 0.4), green)

func _build_fence(root: Node3D, piece: Dictionary) -> void:
	var w := float(piece["w"])
	var h := float(piece["h"])
	var wood := _mat_tex("wood", Vector3.ONE, Color(0.66, 0.5, 0.32))
	var post := BoxMesh.new()
	post.size = Vector3(0.1, h, 0.1)
	for x in [-w * 0.5 + 0.05, 0.0, w * 0.5 - 0.05]:
		_add_shape(root, post, Vector3(x, h * 0.5, 0), wood)
	var rail := BoxMesh.new()
	rail.size = Vector3(w, 0.08, 0.05)
	for y in [h * 0.38, h * 0.78]:
		_add_shape(root, rail, Vector3(0, y, 0), wood)

func _build_scarecrow(root: Node3D) -> void:
	var wood := _mat_tex("wood", Vector3.ONE, Color(0.55, 0.4, 0.26))
	var straw := _plain_mat(Color(0.86, 0.74, 0.4))
	var cloth := _plain_mat(Color(0.48, 0.3, 0.42))
	var pole := BoxMesh.new()
	pole.size = Vector3(0.08, 1.7, 0.08)
	_add_shape(root, pole, Vector3(0, 0.85, 0), wood)
	var arm := BoxMesh.new()
	arm.size = Vector3(1.0, 0.07, 0.07)
	_add_shape(root, arm, Vector3(0, 1.28, 0), wood)
	var coat := BoxMesh.new()
	coat.size = Vector3(0.42, 0.55, 0.22)
	_add_shape(root, coat, Vector3(0, 1.1, 0), cloth)
	var head := SphereMesh.new()
	head.radius = 0.16
	head.height = 0.32
	_add_shape(root, head, Vector3(0, 1.55, 0), straw)
	var hat := CylinderMesh.new()
	hat.top_radius = 0.02
	hat.bottom_radius = 0.24
	hat.height = 0.24
	_add_shape(root, hat, Vector3(0, 1.78, 0), _plain_mat(Color(0.3, 0.22, 0.14)))

func _sync_exhibits() -> void:
	if exhibit_dog == null:
		return
	var hired := false
	for w in session.workers:
		if str(w["spirit_id"]) == "black_dog" and str(w["area"]) == "meadow" and not bool(w["suspended"]):
			hired = true
	exhibit_dog.visible = not hired

func _attach_glb(root: Node3D, path: String, height: float, clip: String, center_xz: bool = false, fit_size: Vector3 = Vector3.ZERO, head_h: float = 0.0) -> bool:
	if path == "":
		return false
	# An exported pack keeps the imported scene, not the source .glb. On a phone
	# FileAccess.file_exists is false for that path, so this used to skip the
	# shaman and turn every customer into a capsule. ResourceLoader still finds it.
	if not ResourceLoader.exists(path):
		return false
	var packed: PackedScene = ResourceLoader.load(path, "PackedScene") as PackedScene
	if packed == null:
		return false
	var inst := packed.instantiate()
	inst.name = "model"
	root.add_child(inst)
	# Measuring walks every mesh in the model. Shelves show dozens of copies of
	# the same few goods, so measure each model once.
	var measured: Dictionary
	if fit_cache.has(path):
		measured = fit_cache[path]
	else:
		measured = _fit_box(inst)
		fit_cache[path] = measured
	if bool(measured["found"]):
		var box: AABB = measured["box"]
		if box.size.y > 0.01:
			var scale_v := Vector3.ONE * (height / box.size.y)
			if fit_size != Vector3.ZERO and box.size.x > 0.01 and box.size.z > 0.01:
				var uniform := minf(fit_size.x / box.size.x, minf(fit_size.y / box.size.y, fit_size.z / box.size.z))
				scale_v = Vector3.ONE * uniform
				# A square Meshy prop dropped into a shallow slot (counter, plinth,
				# lantern post) would shrink into a floor mat. Stretch those into
				# the piece footprint so they keep the height the shop expects.
				# Skip props that are already a flat slab. Stretching those into a
				# tall box hides the textured top and leaves blank sides.
				var visual_h := uniform * box.size.y
				if visual_h < fit_size.y * 0.75 and visual_h > fit_size.y * 0.38:
					scale_v = Vector3(fit_size.x / box.size.x, fit_size.y / box.size.y, fit_size.z / box.size.z)
			inst.scale = scale_v
			var ox := 0.0
			var oz := 0.0
			if center_xz:
				ox = -(box.position.x + box.size.x * 0.5) * scale_v.x
				oz = -(box.position.z + box.size.z * 0.5) * scale_v.z
			inst.position = Vector3(ox, -box.position.y * scale_v.y, oz)
			var fitted_size := Vector3(box.size.x * scale_v.x, box.size.y * scale_v.y, box.size.z * scale_v.z)
			if head_h > 0.0:
				var head_now := _head_height(root, inst)
				if head_now > 0.1:
					var k := head_h / head_now
					inst.scale *= k
					inst.position *= k
					fitted_size *= k
			root.set_meta("fitted_height", fitted_size.y)
			root.set_meta("fitted_size", fitted_size)
	_cache_walk_rate(root, path)
	var anim := _find_anim(inst)
	if anim != null:
		var start := clip if clip != "" and anim.has_animation(clip) else _best_clip(anim, false)
		if start != "":
			anim.speed_scale = 1.0
			anim.play(start)
	return true

# The shelf a spirit is stocking, so they look at its face instead of the room.
func _stock_look(w: Dictionary) -> Variant:
	var task: Dictionary = w.get("task", {})
	var kind := str(task.get("kind", ""))
	var piece: Dictionary = {}
	if kind == "stock_box":
		piece = session.get_piece(str(task.get("shelf_id", "")))
	elif kind == "deposit" or (kind == "pickup" and str(task.get("next", "")) == "shelf"):
		var loc := str(task.get("loc", "")) if kind == "deposit" else str(task.get("dst", ""))
		if loc.begins_with("loc:"):
			piece = session.get_piece(loc.substr(4))
	if piece.is_empty() or not piece.has("display"):
		return null
	return piece["pos"]

# Where a standing spirit looks; null keeps the heading it walked in with.
func _worker_look(w: Dictionary) -> Variant:
	var stocking: Variant = _stock_look(w)
	if stocking is Vector3:
		return stocking
	var tending := str(w["job"]) == "shopkeep" or str(w["label"]) == "helping" or str(w["label"]) == "shopkeeping"
	if tending and str(w["area"]) == "shop":
		var reg: Dictionary = session._first_kind("register")
		if not reg.is_empty():
			return reg["pos"]
	if str(w.get("role", "")) == "none" and str(w.get("haven_id", "")) != "":
		var spot: Dictionary = session.get_piece(str(w["haven_id"]))
		if not spot.is_empty():
			return spot["pos"]
	return null

const TURN_RATE := 10.0

# Walkers face the way they are moving; once they stop they turn to idle_target if there is one.
func _face_walk(node: Node3D, delta: float, idle_target: Variant) -> void:
	var here := node.position
	var step := Vector3.ZERO
	if node.has_meta("face_prev"):
		step = here - (node.get_meta("face_prev") as Vector3)
	node.set_meta("face_prev", here)
	step.y = 0.0
	var want := node.rotation.y
	var speed := step.length() / delta if delta > 0.0 else 0.0
	if speed > 0.25 and step.length() < 2.0:
		want = atan2(step.x, step.z)
	elif idle_target is Vector3:
		var flat: Vector3 = (idle_target as Vector3) - here
		flat.y = 0.0
		if flat.length() < 0.2:
			return
		want = atan2(flat.x, flat.z)
	else:
		return
	node.rotation.y = lerp_angle(node.rotation.y, want, clampf(TURN_RATE * delta, 0.0, 1.0))

func _face_toward(node: Node3D, delta: float, target: Vector3) -> void:
	node.set_meta("face_prev", node.position)
	var flat := target - node.position
	flat.y = 0.0
	if flat.length() < 0.2:
		return
	var want := atan2(flat.x, flat.z)
	node.rotation.y = lerp_angle(node.rotation.y, want, clampf(TURN_RATE * delta, 0.0, 1.0))

func _sync_pay_coin(actor: Node3D, c: Dictionary) -> void:
	var show := float(c.get("coin", 0.0)) > 0.0
	var coin := actor.get_node_or_null("pay_coin") as Node3D
	if not show:
		if coin != null:
			coin.visible = false
		return
	if coin == null:
		coin = Node3D.new()
		coin.name = "pay_coin"
		actor.add_child(coin)
		if not _attach_glb(coin, "res://assets/meshy/downloads/gold_coin.glb", 0.55, ""):
			var mesh := MeshInstance3D.new()
			var disc := CylinderMesh.new()
			disc.top_radius = 0.16
			disc.bottom_radius = 0.16
			disc.height = 0.045
			mesh.mesh = disc
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.95, 0.78, 0.22)
			mat.metallic = 0.85
			mat.roughness = 0.28
			mat.emission_enabled = true
			mat.emission = Color(0.85, 0.62, 0.12)
			mat.emission_energy_multiplier = 0.35
			mesh.material_override = mat
			coin.add_child(mesh)
	coin.visible = true
	if not bool(coin.get_meta("warmed", false)):
		_warm_coin(coin)
		coin.set_meta("warmed", true)
	var life := 3.0
	var age := life - float(c["coin"])
	var pop := 1.0 + sin(age * 5.0) * 0.08
	coin.position = Vector3(0, 2.25 + sin(age * 6.0) * 0.12, 0)
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		coin.look_at(cam.global_position, Vector3.UP)
		coin.rotate_y(PI)
	coin.rotate_object_local(Vector3.FORWARD, age * 7.0)
	coin.scale = Vector3.ONE * pop

func _warm_coin(node: Node) -> void:
	if node is MeshInstance3D:
		var mesh := node as MeshInstance3D
		if mesh.mesh != null:
			for s in mesh.mesh.get_surface_count():
				var source := mesh.get_active_material(s) as StandardMaterial3D
				var mat := StandardMaterial3D.new()
				if source != null:
					mat.albedo_texture = source.albedo_texture
					mat.albedo_color = source.albedo_color
				mat.metallic = 0.55
				mat.roughness = 0.32
				mat.emission_enabled = true
				mat.emission = Color(1.0, 0.78, 0.22)
				mat.emission_energy_multiplier = 0.55
				mesh.set_surface_override_material(s, mat)
	for child in node.get_children():
		_warm_coin(child)

# What a spirit is doing, for its pose: carrying a box, or working where it stands.
func spirit_activity(w: Dictionary) -> String:
	for box in session.deliveries:
		if bool(box.get("carried", false)) and str(box.get("carrier", "")) == str(w["id"]):
			return "carry"
	var task: Dictionary = w.get("task", {})
	var kind := str(task.get("kind", ""))
	var job := str(w.get("job", ""))
	var phase := str(w.get("phase", ""))
	if phase == "goto":
		return ""
	match kind:
		"cook_at":
			return "cook"
		"make_at", "operate", "commission_make":
			return "craft"
		"research":
			return "research"
		"mind", "shop":
			return "checkout"
		"harvest", "forage":
			return "gather"
	if job == "shopkeep":
		return "checkout"
	return ""

const SPIRIT_RUN_MPS := 2.2
const JOB_CLIPS := {"carry": "Carry", "checkout": "Checkout", "cook": "Cook", "craft": "Craft", "research": "Research", "gather": "Gather"}

# Customers browse at a shelf, hop when they have paid, and slump when they
# leave without what they came for.
func _customer_mood(root: Node3D, c: Dictionary) -> bool:
	var anim := _find_anim(root.get_node_or_null("model"))
	if anim == null:
		return false
	var phase := str(c["phase"])
	var still := float(root.get_meta("speed_now", 0.0)) <= 0.15
	var clip := ""
	# A paid customer gives one happy hop on the way out, even mid-step.
	if phase == "leave" and int(c.get("paid", 0)) > 0 and not bool(root.get_meta("cheered", false)):
		root.set_meta("cheered", true)
		root.set_meta("cheer_until", Time.get_ticks_msec() / 1000.0 + 0.9)
	if Time.get_ticks_msec() / 1000.0 < float(root.get_meta("cheer_until", 0.0)):
		clip = "Happy"
	elif not still:
		return false
	elif phase == "sulk":
		clip = "Sad"
	elif phase == "to_shelf":
		clip = "Browse"
	if clip == "" or not anim.has_animation(clip):
		return false
	if anim.current_animation != clip:
		anim.play(clip, 0.3)
	anim.speed_scale = 1.0
	return true

# Walk or run by how fast the spirit actually moves, playback matched to it,
# then the work or carry pose on top, with a prop in paw for the work.
func _pose_spirit(root: Node3D, w: Dictionary, delta: float) -> void:
	var model := root.get_node_or_null("model")
	var anim: AnimationPlayer = _find_anim(model) if model != null else null
	var flat := Vector3.ZERO
	if root.has_meta("prev"):
		flat = root.position - (root.get_meta("prev") as Vector3)
		flat.y = 0.0
	root.set_meta("prev", root.position)
	var speed := flat.length() / delta if delta > 0.0 else 0.0
	var smooth := lerpf(float(root.get_meta("speed", 0.0)), speed, clampf(delta * 8.0, 0.0, 1.0))
	root.set_meta("speed", smooth)
	var moving := smooth > 0.15
	var activity := spirit_activity(w)
	var working := activity if activity == "carry" or not moving else ""
	var pose: Variant = root.get_meta("pose", null)
	# Clips made in Blender (tools/blender/animate.py) play when the spirit is
	# standing at its work, cross-fading in and out; a finished job gets a happy
	# hop, and a spirit left idle looks around now and then.
	var clip_for := ""
	if anim != null and not moving:
		clip_for = str(JOB_CLIPS.get(working, ""))
		var was := str(root.get_meta("activity", ""))
		var now := Time.get_ticks_msec() / 1000.0
		if was != "" and was != "carry" and working == "" and anim.has_animation("Happy"):
			root.set_meta("cheer_until", now + 0.9)
		root.set_meta("activity", working)
		if working == "" and now < float(root.get_meta("cheer_until", 0.0)):
			clip_for = "Happy"
		elif working == "" and anim.has_animation("LookAround"):
			var next_look := float(root.get_meta("next_look", 0.0))
			if next_look <= 0.0:
				root.set_meta("next_look", now + randf_range(6.0, 14.0))
			elif now > next_look:
				root.set_meta("look_until", now + 3.2)
				root.set_meta("next_look", now + 3.2 + randf_range(8.0, 16.0))
			if now < float(root.get_meta("look_until", 0.0)):
				clip_for = "LookAround"
	else:
		root.set_meta("activity", working)
	if clip_for != "" and anim.has_animation(clip_for):
		if anim.current_animation != clip_for:
			anim.play(clip_for, 0.3)
		anim.speed_scale = 1.0
		if pose != null and is_instance_valid(pose):
			pose.set_mode("")
			_spirit_prop(root, pose, working)
		return
	if anim != null:
		var clip := ""
		if moving:
			if smooth > SPIRIT_RUN_MPS:
				for name in ["Run", "Gallop", "Fast_Flying", "Walk"]:
					if anim.has_animation(name):
						clip = name
						break
				anim.speed_scale = clampf(smooth / 3.4, 0.8, 1.6)
			else:
				for name in ["Walk", "Fast_Flying", "Run"]:
					if anim.has_animation(name):
						clip = name
						break
				anim.speed_scale = clampf(smooth / 1.3, 0.6, 1.5)
		else:
			clip = _best_clip(anim, false)
			anim.speed_scale = 1.0
		if clip != "" and anim.current_animation != clip:
			anim.play(clip, 0.3)
	if pose != null and is_instance_valid(pose):
		pose.set_mode(working)
		_spirit_prop(root, pose, working)

const WORK_PROPS := {"cook": "ladle", "craft": "hammer", "research": "book", "checkout": "coin"}

func _spirit_prop(root: Node3D, pose: Node, activity: String) -> void:
	var want := str(WORK_PROPS.get(activity, ""))
	var holder := root.get_node_or_null("prop") as BoneAttachment3D
	if holder != null and str(holder.get_meta("kind", "")) == want:
		return
	if holder != null:
		holder.queue_free()
	if want == "":
		return
	var skel := pose.get_parent() as Skeleton3D
	var bone: int = pose.prop_bone()
	if skel == null or bone < 0:
		return
	# Some rigs' "limbs" are tendrils or robes that reach the floor; a prop held
	# down there reads as dropped, so it goes by the head instead.
	if int(pose.head) >= 0 and bone != int(pose.head):
		var tip_y := skel.to_global(skel.get_bone_global_pose(bone).origin).y - root.global_position.y
		var head_y := skel.to_global(skel.get_bone_global_pose(int(pose.head)).origin).y - root.global_position.y
		if tip_y < head_y * 0.35:
			bone = int(pose.head)
	holder = BoneAttachment3D.new()
	holder.name = "prop"
	holder.set_meta("kind", want)
	skel.add_child(holder)
	holder.bone_idx = bone
	var item := _work_prop(want)
	# Props are made in meters; undo the rig's scale so they stay that size.
	var rig := (skel.global_basis * skel.get_bone_global_pose(bone).basis).get_scale()
	if rig.y > 0.0001:
		item.scale = Vector3.ONE / rig.y
	holder.add_child(item)

func _work_prop(kind: String) -> Node3D:
	var out := Node3D.new()
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.55, 0.36, 0.2)
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.62, 0.64, 0.68)
	metal.metallic = 0.7
	metal.roughness = 0.35
	match kind:
		"hammer":
			var handle := MeshInstance3D.new()
			var stick := CylinderMesh.new()
			stick.top_radius = 0.018
			stick.bottom_radius = 0.018
			stick.height = 0.28
			handle.mesh = stick
			handle.material_override = wood
			out.add_child(handle)
			var head_mesh := MeshInstance3D.new()
			var block := BoxMesh.new()
			block.size = Vector3(0.14, 0.07, 0.07)
			head_mesh.mesh = block
			head_mesh.position = Vector3(0, 0.15, 0)
			head_mesh.material_override = metal
			out.add_child(head_mesh)
		"ladle":
			var handle2 := MeshInstance3D.new()
			var stick2 := CylinderMesh.new()
			stick2.top_radius = 0.012
			stick2.bottom_radius = 0.012
			stick2.height = 0.32
			handle2.mesh = stick2
			handle2.material_override = wood
			out.add_child(handle2)
			var bowl := MeshInstance3D.new()
			var cup := SphereMesh.new()
			cup.radius = 0.05
			cup.height = 0.06
			bowl.mesh = cup
			bowl.position = Vector3(0, -0.17, 0)
			bowl.material_override = metal
			out.add_child(bowl)
		"book":
			var cover := StandardMaterial3D.new()
			cover.albedo_color = Color(0.45, 0.16, 0.14)
			var paper := StandardMaterial3D.new()
			paper.albedo_color = Color(0.94, 0.9, 0.8)
			for side in [-1.0, 1.0]:
				var leaf := MeshInstance3D.new()
				var page := BoxMesh.new()
				page.size = Vector3(0.12, 0.012, 0.16)
				leaf.mesh = page
				leaf.position = Vector3(side * 0.06, 0, 0.0)
				leaf.rotation.z = side * -0.25
				leaf.material_override = paper
				out.add_child(leaf)
			var back := MeshInstance3D.new()
			var spine := BoxMesh.new()
			spine.size = Vector3(0.25, 0.008, 0.17)
			back.mesh = spine
			back.position = Vector3(0, -0.012, 0)
			back.material_override = cover
			out.add_child(back)
		"coin":
			var gold := StandardMaterial3D.new()
			gold.albedo_color = Color(0.95, 0.78, 0.3)
			gold.metallic = 0.85
			gold.roughness = 0.3
			gold.emission_enabled = true
			gold.emission = Color(0.6, 0.45, 0.12)
			var coin := MeshInstance3D.new()
			var disc := CylinderMesh.new()
			disc.top_radius = 0.05
			disc.bottom_radius = 0.05
			disc.height = 0.012
			coin.mesh = disc
			coin.rotation.x = PI * 0.5
			coin.material_override = gold
			out.add_child(coin)
	return out

# Where a spirit holds a box it carries: in its arms, on its back, below its
# wings, or on its head, read off its own bones each frame.
func spirit_carry_point(root: Node3D) -> Vector3:
	var pose: Variant = root.get_meta("pose", null)
	var top := root.global_position + Vector3(0, 1.2, 0)
	if pose == null or not is_instance_valid(pose):
		return top
	var skel := (pose as Node).get_parent() as Skeleton3D
	var forward := root.global_basis.z.normalized()
	match str(pose.body):
		"biped":
			if not pose.tips.is_empty():
				var hands := Vector3.ZERO
				for tip in pose.tips:
					hands += skel.to_global(skel.get_bone_global_pose(int(tip)).origin)
				hands /= float(pose.tips.size())
				return hands + forward * 0.12
		"quadruped":
			var back := skel.find_bone("Back")
			if back < 0:
				back = skel.find_bone("Torso")
			if back < 0 and pose.neck >= 0:
				back = skel.get_bone_parent(int(pose.neck))
			if back >= 0:
				return skel.to_global(skel.get_bone_global_pose(back).origin) + Vector3(0, 0.22, 0)
		"flier":
			var torso := skel.find_bone("Torso")
			if torso >= 0:
				return skel.to_global(skel.get_bone_global_pose(torso).origin) - Vector3(0, 0.35, 0)
	if int(pose.head) >= 0:
		return skel.to_global(skel.get_bone_global_pose(int(pose.head)).origin) + Vector3(0, 0.3, 0)
	return top

func _pose_actor(root: Node3D, delta: float, match_speed: bool = false, match_gait: bool = false) -> void:
	var model := root.get_node_or_null("model")
	if model == null:
		return
	var anim := _find_anim(model)
	if anim == null:
		return
	var flat := Vector3.ZERO
	if root.has_meta("prev"):
		var prev: Vector3 = root.get_meta("prev")
		flat = root.position - prev
		if match_gait:
			flat.y = 0.0
	root.set_meta("prev", root.position)
	var moved := flat.length()
	var speed := moved / delta if delta > 0.0 else 0.0
	root.set_meta("speed_now", speed)
	# A per-frame distance check misses a customer at 60fps, because one step
	# of their walk is shorter than 3cm. Match the clip to meters per second.
	var moving := speed > 0.12 if (match_speed or match_gait) else moved > 0.03
	var clip := ""
	var authored := 0.0
	if match_gait and moving:
		var picked: Dictionary = _clip_for_speed(root, anim, speed)
		clip = str(picked.get("clip", ""))
		authored = float(picked.get("mps", 0.0))
	else:
		clip = _best_clip(anim, moving)
		authored = float(root.get_meta("walk_mps", 0.0))
	if clip == "":
		return
	if match_speed or match_gait:
		var playback := 1.0
		if moving and authored > 0.05:
			# A dodge is one long step. Keep that from turning the cycle into a blur.
			var capped := minf(speed, 8.0)
			playback = clampf(capped / authored, 0.45, 3.0)
		anim.speed_scale = playback
	if anim.current_animation != clip:
		anim.play(clip)

func _clip_for_speed(root: Node3D, anim: AnimationPlayer, speed: float) -> Dictionary:
	var rates: Dictionary = {}
	if root.has_meta("gait_mps"):
		rates = root.get_meta("gait_mps")
	var walk_clip := ""
	var walk_rate := 0.0
	for name in ["Walk", "Casual_Walk"]:
		if rates.has(name) and float(rates[name]) > 0.05:
			walk_clip = str(name)
			walk_rate = float(rates[name])
			break
	var run_clip := ""
	var run_rate := 0.0
	for name in ["Run", "RunFast", "Gallop"]:
		if rates.has(name) and float(rates[name]) > walk_rate + 0.15:
			run_clip = str(name)
			run_rate = float(rates[name])
			break
	if walk_clip == "":
		return {"clip": _best_clip(anim, true), "mps": float(root.get_meta("walk_mps", 0.0))}
	# The walk only stretches so far. Past that, the run cycle is the one that fits.
	if run_clip != "" and speed > walk_rate * 1.65:
		return {"clip": run_clip, "mps": run_rate}
	return {"clip": walk_clip, "mps": walk_rate}

# Height of the head bone above the feet, in the rest pose. Hats, horns, raised arms and
# held props make the bounding box a poor guide to how tall a person looks.
func _head_height(root: Node3D, inst: Node3D) -> float:
	var skel := _find_skeleton(inst)
	if skel == null:
		return -1.0
	var bone := skel.find_bone("Head")
	if bone < 0:
		for b in skel.get_bone_count():
			var bone_name := skel.get_bone_name(b).to_lower()
			if bone_name.contains("head") and not bone_name.contains("end") and not bone_name.contains("top"):
				bone = b
				break
	if bone < 0:
		return -1.0
	var xf := Transform3D.IDENTITY
	var n: Node = skel
	while n != null and n != root:
		if n is Node3D:
			xf = (n as Node3D).transform * xf
		n = n.get_parent()
	return (xf * skel.get_bone_global_rest(bone)).origin.y

func _cache_walk_rate(root: Node3D, path: String) -> void:
	var model := root.get_node_or_null("model") as Node3D
	if model == null or not root.is_inside_tree():
		return
	var anim := _find_anim(model)
	var skel := _find_skeleton(model)
	if anim == null or skel == null:
		return
	if skel.find_bone("LeftFoot") < 0 or skel.find_bone("RightFoot") < 0:
		return
	var clips: Array = []
	for name in ["Walk", "Casual_Walk", "Run", "RunFast", "Gallop"]:
		if anim.has_animation(str(name)):
			clips.append(str(name))
	if clips.is_empty():
		return
	var key := "%s|%.4f" % [path, model.scale.y]
	var rates: Dictionary = {}
	if walk_rates.has(key):
		rates = walk_rates[key]
	else:
		for clip in clips:
			var measured := _measure_walk(root, anim, skel, str(clip))
			if measured > 0.05:
				rates[str(clip)] = measured
		walk_rates[key] = rates
	if not rates.is_empty():
		root.set_meta("gait_mps", rates)
	var walk_rate := 0.0
	if rates.has("Casual_Walk"):
		walk_rate = float(rates["Casual_Walk"])
	elif rates.has("Walk"):
		walk_rate = float(rates["Walk"])
	if walk_rate > 0.05:
		root.set_meta("walk_mps", walk_rate)

func _measure_walk(root: Node3D, anim: AnimationPlayer, skel: Skeleton3D, clip: String) -> float:
	var length := anim.get_animation(clip).length
	if length <= 0.05:
		return 0.0
	var left := skel.find_bone("LeftFoot")
	var right := skel.find_bone("RightFoot")
	var left_toe := skel.find_bone("LeftToeBase")
	var right_toe := skel.find_bone("RightToeBase")
	anim.play(clip)
	var samples := 48
	var soles: Array = []
	var low_l := 999.0
	var low_r := 999.0
	for i in samples:
		anim.seek(length * float(i) / float(samples), true)
		skel.force_update_all_bone_transforms()
		var lsole := _foot_local(root, skel, left, left_toe)
		var rsole := _foot_local(root, skel, right, right_toe)
		soles.append([lsole, rsole])
		low_l = minf(low_l, lsole.y)
		low_r = minf(low_r, rsole.y)
	var back := 0.0
	var fore := 0.0
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	var planted_l := false
	var planted_r := false
	for i in samples:
		var pair: Array = soles[i]
		var lsole: Vector3 = pair[0]
		var rsole: Vector3 = pair[1]
		var now_l := lsole.y <= low_l + 0.04
		var now_r := rsole.y <= low_r + 0.04
		if i > 0 and planted_l and now_l:
			var dz := lsole.z - prev_l.z
			if dz < 0.0:
				back -= dz
			else:
				fore += dz
		if i > 0 and planted_r and now_r:
			var dz2 := rsole.z - prev_r.z
			if dz2 < 0.0:
				back -= dz2
			else:
				fore += dz2
		prev_l = lsole
		prev_r = rsole
		planted_l = now_l
		planted_r = now_r
	# Whichever way the clip faces, the planted feet slide opposite the travel.
	var travel := maxf(back, fore)
	if travel < 0.2:
		return 0.0
	return travel / length

func _foot_local(root: Node3D, skel: Skeleton3D, foot: int, toe: int) -> Vector3:
	var pos: Vector3 = skel.to_global(skel.get_bone_global_pose(foot).origin)
	if toe >= 0:
		var tip: Vector3 = skel.to_global(skel.get_bone_global_pose(toe).origin)
		pos = (pos + tip) * 0.5
	return root.to_local(pos)

func _best_clip(anim: AnimationPlayer, moving: bool) -> String:
	var options: Array = ["Walk", "Casual_Walk", "Run", "Gallop", "Fast_Flying", "RunFast"] if moving else ["Idle", "Flying_Idle"]
	for name in options:
		if anim.has_animation(str(name)):
			return str(name)
	return ""

func _pick(paths: Array, salt: String) -> String:
	if paths.is_empty():
		return ""
	return str(paths[absi(salt.hash()) % paths.size()])

func _plant_trees(area: String, size: float) -> void:
	if not TREES.has(area):
		return
	var paths: Array = TREES[area]
	var count := 8
	for i in count:
		var ang := float(i) / float(count) * TAU + 0.35
		var radius := size * 0.62
		var x := cos(ang) * radius
		var z := sin(ang) * radius
		var root := Node3D.new()
		root.name = "impact_tree_%d" % i
		root.position = Vector3(x, _height(area, x, z), z)
		root.rotation.y = ang
		areas[area].add_child(root)
		var path := str(paths[i % paths.size()])
		# Props are fitted by height, which suits a tree. The boulder is far wider
		# than it is tall: at tree height it is 17 m across, and on the fight
		# arena's small ring that buries the middle of the arena and the camera.
		var tall := 1.8 if area == "expedition" and path.ends_with("mossy_boulder.glb") else 7.0
		_attach_glb(root, path, tall, "")
		_fill_missing_textures(root, _tex("bark"))

# Found once per model and kept on it: searching the model every frame for every
# actor cost several milliseconds a frame on its own.
func _find_anim(node: Node) -> AnimationPlayer:
	if node == null:
		return null
	if node.has_meta("anim_player"):
		var known: Variant = node.get_meta("anim_player")
		if known != null and is_instance_valid(known):
			return known as AnimationPlayer
	var found := _search_anim(node)
	if found != null:
		node.set_meta("anim_player", found)
	return found

func _search_anim(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found: AnimationPlayer = _search_anim(child)
		if found != null:
			return found
	return null

func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found: Skeleton3D = _find_skeleton(child)
		if found != null:
			return found
	return null

func _fit_box(inst: Node3D) -> Dictionary:
	var measured: Dictionary = _aabb_under(inst, Transform3D.IDENTITY)
	var skel: Skeleton3D = _find_skeleton(inst)
	if skel == null or not bool(measured["found"]) or skel.get_bone_count() == 0:
		return measured
	var mesh_box: AABB = measured["box"]
	var rel := Transform3D.IDENTITY
	var node: Node = skel
	while node is Node3D and node != inst:
		rel = (node as Node3D).transform * rel
		node = node.get_parent()
	var mn := Vector3(INF, INF, INF)
	var mx := Vector3(-INF, -INF, -INF)
	for i in skel.get_bone_count():
		var local_p: Vector3 = rel * skel.get_bone_global_rest(i).origin
		mn.x = minf(mn.x, local_p.x)
		mn.y = minf(mn.y, local_p.y)
		mn.z = minf(mn.z, local_p.z)
		mx.x = maxf(mx.x, local_p.x)
		mx.y = maxf(mx.y, local_p.y)
		mx.z = maxf(mx.z, local_p.z)
	var bone_size := mx - mn
	# A 0.01 armature scale shrinks the bind-pose AABB while the posed body
	# follows the bones. Fitting that tiny box blows the avatar up ~100x.
	if bone_size.y > mesh_box.size.y * 3.0 and bone_size.y > 0.2 and bone_size.y < 20.0:
		return {"found": true, "box": AABB(mn, bone_size)}
	return measured

func _aabb_under(node: Node, xform: Transform3D) -> Dictionary:
	var found := false
	var box := AABB()
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			box = xform * mi.mesh.get_aabb()
			found = true
	for child in node.get_children():
		var next := xform
		if child is Node3D:
			next = xform * (child as Node3D).transform
		var sub: Dictionary = _aabb_under(child, next)
		if not bool(sub["found"]):
			continue
		var child_box: AABB = sub["box"]
		if not found:
			box = child_box
			found = true
		else:
			box = box.merge(child_box)
	return {"found": found, "box": box}

# Order menu pictures: the same models the world builds, rendered once into a
# small offscreen view and cached by key.
func piece_thumb(kind: String) -> Texture2D:
	return _thumb("piece:" + kind, _preview_piece.bind(kind, ""))

func good_thumb(item: String) -> Texture2D:
	return _thumb("good:" + item, _preview_good.bind(item))

func crop_thumb(crop: String) -> Texture2D:
	return _thumb("crop:" + crop, _preview_piece.bind("crop_plot_small", crop))

func _preview_piece(kind: String, crop: String) -> Node3D:
	var spec: Dictionary = session.content["pieces"][kind]
	var piece := {
		"id": "thumb_" + kind,
		"kind": kind,
		"name": str(spec.get("name", kind)),
		"area": "shop",
		"pos": Vector3.ZERO,
		"rot": 0,
		"floor": 0,
		"w": float(spec.get("w", 1)),
		"d": float(spec.get("d", 1)),
		"h": float(spec.get("h", 1)),
		"blocks": false,
	}
	if spec.has("stove"):
		piece["stove"] = {"recipe": "healing_potion", "keep": 0, "made": 0}
	if spec.has("plot"):
		piece["plot"] = {"slots": int(spec.get("slots", 2)), "crop": crop, "planted": crop, "days": 0, "tended": true, "dry": 0, "ripe": crop != "", "left": 0, "fert": false}
	if spec.has("compost"):
		piece["compost"] = {"capacity": int(spec.get("capacity", 40)), "made": 0}
	var node := _piece_node(piece)
	node.position = Vector3.ZERO
	node.rotation = Vector3.ZERO
	for child in node.get_children():
		if child is Label3D or child is CollisionObject3D:
			child.free()
	return node

func _preview_good(item: String) -> Node3D:
	var root := Node3D.new()
	_add_good(root, {"kind": "display"}, item, Vector3.ZERO, 0)
	return root

# Models the shop needs the moment it opens, for the loading screen to read on
# background threads before the world is built.
# True while the loading screen is up for the spirit world. The shaman stays
# put until the ground and plants are built.
func _tick_area_loading() -> bool:
	var meadow_waits: bool = str(session.view_area) == "meadow" and not session.spirit_world().is_empty() and spirit_chunks.is_empty()
	if not meadow_waits:
		if area_loading != null and area_loading.visible:
			area_loading.visible = false
		return false
	if warm_wait > 0:
		warm_wait = 1
	if area_loading == null:
		area_loading = CanvasLayer.new()
		area_loading.layer = 90
		add_child(area_loading)
		var bg := ColorRect.new()
		bg.color = Color(0.06, 0.08, 0.1)
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.mouse_filter = Control.MOUSE_FILTER_STOP
		area_loading.add_child(bg)
		var box := VBoxContainer.new()
		box.set_anchors_preset(Control.PRESET_CENTER)
		box.offset_left = -260
		box.offset_right = 260
		box.offset_top = -50
		box.offset_bottom = 50
		box.add_theme_constant_override("separation", 14)
		area_loading.add_child(box)
		var text := Label.new()
		text.text = "Crossing into the spirit world…"
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		text.add_theme_font_size_override("font_size", 26)
		text.add_theme_color_override("font_color", Color(0.7, 0.9, 0.85))
		box.add_child(text)
		area_loading_bar = ProgressBar.new()
		area_loading_bar.custom_minimum_size = Vector2(520, 26)
		area_loading_bar.show_percentage = false
		box.add_child(area_loading_bar)
	area_loading.visible = true
	var left := _meadow_models_loading()
	area_loading_total = maxi(area_loading_total, left)
	if area_loading_total > 0:
		area_loading_bar.value = 100.0 * float(area_loading_total - left) / float(area_loading_total)
	_teleport_player()
	return true

func _meadow_models_loading() -> int:
	if warm_wait > 0:
		return 1
	var n := 0
	for path in warm_loading:
		if meadow_paths.has(path):
			n += 1
	return n

func preload_paths() -> Array:
	if session == null:
		session = Game.session
	var out: Array = ["res://assets/impact/characters/shaman.glb"]
	for piece in session.pieces:
		var kind := str(piece.get("kind", ""))
		out.append(_meshy_path(str(PIECE_MODELS.get(kind, kind))))
		if piece.has("display"):
			for board in piece["display"].get("boards", []):
				if str(board.get("item", "")) != "":
					out.append(_meshy_path(session._base(str(board["item"]))))
	for w in session.workers:
		out.append("res://assets/spirits/%s.glb" % str(w.get("spirit_id", "")))
	var keep: Array = []
	for path in out:
		if not keep.has(path) and ResourceLoader.exists(str(path)):
			keep.append(path)
	return keep

# Phones draw the 3D view at a resolution they can hold steady: if frames run
# long for a second, the 3D view drops a step (never below 60%), and it climbs
# back when there is room. The menus stay sharp; only the 3D scene scales.
var res_scale := 1.0
var res_frames := 0
var res_time := 0.0
const RES_MIN := 0.6
const RES_SLOW := 1.0 / 50.0
const RES_FAST := 1.0 / 58.0

func _tune_resolution() -> void:
	if not OS.has_feature("mobile"):
		return
	res_frames += 1
	res_time += get_process_delta_time()
	if res_time < 1.0:
		return
	var avg := res_time / float(res_frames)
	res_frames = 0
	res_time = 0.0
	var next := res_scale
	if avg > RES_SLOW:
		next = maxf(RES_MIN, res_scale - 0.1)
	elif avg < RES_FAST and res_scale < 1.0:
		next = minf(1.0, res_scale + 0.05)
	if not is_equal_approx(next, res_scale):
		res_scale = next
		get_viewport().scaling_3d_scale = res_scale

func _plan_warmup() -> void:
	warm_queue.clear()
	# Models load on background threads first; the drawing waits for them.
	# Only what Order and new spirits show, so unused models stay out of memory.
	# The spirit world's plants and trees go first, so an early first trip
	# through the door only waits for them.
	meadow_paths.clear()
	for id in PLANT_MODELS.values():
		meadow_paths.append(_meshy_path(str(id)))
	meadow_paths.append(_meshy_path("tree_meadow"))
	meadow_paths.append(_meshy_path("tree_forest"))
	meadow_paths.append_array(TIMBER)
	var paths: Array = meadow_paths.duplicate()
	for item in session.catalog_goods():
		paths.append(_meshy_path(str(item)))
	for kind in session.furniture_kinds() + session.shelves_kinds() + session.farm_kinds():
		paths.append(_meshy_path(str(PIECE_MODELS.get(str(kind), str(kind)))))
	for id in session.spirits.keys():
		paths.append("res://assets/spirits/%s.glb" % id)
	# Customers, so one walking in does not stall the frame while it loads.
	paths.append_array(VILLAGERS)
	for path in paths:
		if not warm_loading.has(path) and ResourceLoader.exists(path) and ResourceLoader.load_threaded_request(path, "PackedScene") == OK:
			warm_loading.append(path)
	for item in session.catalog_goods():
		warm_queue.append(good_thumb.bind(str(item)))
	for kind in session.furniture_kinds() + session.shelves_kinds() + session.farm_kinds():
		warm_queue.append(piece_thumb.bind(str(kind)))
	for crop in session.catalog_seeds():
		warm_queue.append(crop_thumb.bind(str(crop)))
	for id in session.spirits.keys():
		warm_queue.append(_warm_spirit.bind(str(id)))

# One piece of warm-up every other frame, starting a moment after the game loads.
func _warm_step() -> void:
	_tune_resolution()
	if warm_wait > 0:
		warm_wait -= 1
		if warm_wait == 0:
			_plan_warmup()
		return
	for path in warm_loading.duplicate():
		var state := ResourceLoader.load_threaded_get_status(path)
		if state == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			continue
		if state == ResourceLoader.THREAD_LOAD_LOADED:
			warm_scenes.append(ResourceLoader.load_threaded_get(path))
		warm_loading.erase(path)
	if not warm_loading.is_empty():
		return
	# Drawing a picture is a burst of GPU work: only while the shaman stands
	# still, so it never lands in the middle of walking.
	if warm_queue.is_empty() or Engine.get_process_frames() % 3 != 0 or Game.stick.length() > 0.12:
		return
	if player != null and float(player.get_meta("speed_now", 0.0)) > 0.1:
		return
	var job: Callable = warm_queue.pop_front()
	job.call()

func _warm_spirit(id: String) -> void:
	var path := "res://assets/spirits/%s.glb" % id
	if thumbs.has("spirit:" + id) or not ResourceLoader.exists(path):
		return
	var packed := ResourceLoader.load(path, "PackedScene") as PackedScene
	if packed == null:
		return
	# Kept loaded so the spirit appears at once when it joins.
	warm_scenes.append(packed)
	_thumb("spirit:" + id, func() -> Node3D: return packed.instantiate() as Node3D)

func _thumb(key: String, build: Callable) -> Texture2D:
	if thumbs.has(key):
		return thumbs[key]
	if thumb_root == null:
		thumb_root = Node.new()
		thumb_root.name = "thumbs"
		add_child(thumb_root)
	var vp := SubViewport.new()
	vp.size = Vector2i(320, 200)
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_2X
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	thumb_root.add_child(vp)
	var we := WorldEnvironment.new()
	var look := Environment.new()
	look.background_mode = Environment.BG_CLEAR_COLOR
	look.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	look.ambient_light_color = Color(0.7, 0.7, 0.72)
	look.ambient_light_energy = 0.9
	we.environment = look
	vp.add_child(we)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-42, 28, 0)
	light.light_energy = 1.1
	vp.add_child(light)
	var model: Node3D = build.call()
	vp.add_child(model)
	var measured: Dictionary = _aabb_under(model, model.transform)
	var box: AABB = measured["box"] if bool(measured["found"]) else AABB(Vector3(-0.5, 0, -0.5), Vector3.ONE)
	var shot := Camera3D.new()
	shot.fov = 30.0
	vp.add_child(shot)
	var center := box.get_center()
	var radius := maxf(box.size.length() * 0.5, 0.05)
	var dir := Vector3(0.5, 0.55, 1.0).normalized()
	var dist := radius / sin(deg_to_rad(shot.fov * 0.5)) * 0.82
	shot.near = maxf(0.01, dist - radius * 2.0)
	shot.far = dist + radius * 3.0
	shot.look_at_from_position(center + dir * dist, center, Vector3.UP)
	shot.current = true
	var tex := vp.get_texture()
	thumbs[key] = tex
	return tex

const PROP_TAG_FONT := 40
# Things that need no name: nothing happens when you walk up to them.
const PLAIN_PIECES := ["floor", "wall", "road", "stairs", "balcony", "roof", "window", "counter", "light", "furniture", "decor", "sign", "fireplace", "fence", "scarecrow"]
const PEOPLE_TAG_FONT := 38
const PROP_TAG_REACH := 3.6
const PEOPLE_TAG_REACH := 11.0
const PLANT_TAG_REACH := 4.0

func _float_tag(tag: Label3D, group: String, font: int) -> void:
	tag.visible = false
	tag.add_to_group(group)
	tag.font_size = font
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = true
	tag.fixed_size = true
	tag.pixel_size = 0.0009
	tag.outline_size = 8
	tag.outline_modulate = Color(0.12, 0.08, 0.05, 0.85)
	tag.modulate = Color(0.95, 0.91, 0.84)

# Names that sound like the thing they are on.
func _tag_name(piece: Dictionary) -> String:
	var name := str(piece["name"])
	match name:
		"Storage":
			return "Chest"
		"Spirit Sanctuary":
			return "Ring of stones"
		"Impossible Door":
			return "Door to the spirit world"
		"Shop door":
			return "Door to your shop"
		"Deposit square":
			return "Send boxes from here"
	return name

# Names hang over things only close by, and never over each other: the nearest
# one wins, with people ahead of furniture.
func _sync_tags() -> void:
	if cam == null or player == null:
		return
	var view := get_viewport().get_visible_rect().size
	var rows: Array = []
	for group in [["people_tags", PEOPLE_TAG_REACH, 100.0], ["prop_tags", PROP_TAG_REACH, 200.0], ["plant_tags", PLANT_TAG_REACH, 0.0]]:
		for node in get_tree().get_nodes_in_group(str(group[0])):
			var tag := node as Label3D
			if tag == null or tag.is_queued_for_deletion():
				continue
			var holder := tag.get_parent() as Node3D
			if holder == null or not holder.is_visible_in_tree() or tag.text == "":
				tag.visible = false
				continue
			# The guide's arrow says enough about the thing it hangs over.
			if hud.guide_arrow.visible and holder.global_position.distance_to(hud.guide_arrow.spot) < 0.7:
				tag.visible = false
				continue
			var gap := holder.global_position - player.global_position
			var d := Vector2(gap.x, gap.z).length()
			if d > float(group[1]) or edit_mode or cam.is_position_behind(tag.global_position):
				tag.visible = false
				continue
			rows.append({"tag": tag, "d": d + float(group[2])})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["d"]) < float(b["d"]))
	var taken: Array = []
	for row in rows:
		var tag: Label3D = row["tag"]
		var lines := tag.text.split("\n")
		var long := 0
		for line in lines:
			long = maxi(long, line.length())
		# How big a fixed-size label of this font comes out on this screen.
		var unit := float(tag.font_size) * tag.pixel_size * view.y * 0.72
		var size := Vector2(float(long) * unit * 0.52, float(lines.size()) * unit * 1.25)
		var spot := cam.unproject_position(tag.global_position)
		var rect := Rect2(spot - size * 0.5, size)
		var clash := false
		for other in taken:
			if (other as Rect2).intersects(rect):
				clash = true
				break
		tag.visible = not clash
		if not clash:
			taken.append(rect)

func _set_label(root: Node3D, text: String) -> void:
	var label := root.get_node_or_null("tag")
	if label is Label3D:
		label.text = text

func _spirit_color(id: String) -> Color:
	if not session.spirits.has(id):
		return Color(0.8, 0.8, 0.8)
	return element_color.get(str(session.spirits[id]["element"]), Color(0.8, 0.8, 0.8))

func _resource_color(item: String) -> Color:
	if item.find("wood") >= 0:
		return Color(0.28, 0.45, 0.18)
	if item.find("ore") >= 0 or item == "stone":
		return Color(0.45, 0.45, 0.42)
	if item.find("crystal") >= 0:
		return Color(0.55, 0.75, 0.9)
	if item.find("ember") >= 0:
		return Color(0.8, 0.35, 0.15)
	return Color(0.3, 0.6, 0.35)

func _routes() -> void:
	if not session.show_routes:
		route.visible = false
		return
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	var any := false
	for w in session.workers:
		if str(w["area"]) != shown_area:
			continue
		var prev: Vector3 = w["pos"] + Vector3(0, 0.4, 0)
		for point in w["path"]:
			var p: Vector3 = point
			im.surface_add_vertex(prev)
			im.surface_add_vertex(p + Vector3(0, 0.4, 0))
			prev = p + Vector3(0, 0.4, 0)
			any = true
	im.surface_end()
	route.mesh = im
	route.visible = any
	if route.material_override == null:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.95, 0.8, 0.35)
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		route.material_override = mat

func piece_color(kind: String) -> Color:
	if str(kind).begins_with("sigil"):
		return Color(0.42, 0.75, 0.62)
	return kind_color.get(kind, Color(0.55, 0.42, 0.3))

func press_door() -> void:
	if bool(session.combat.get("active", false)):
		hud.toast("The door stays shut during a fight.")
		return
	var result: String = session.use_nearest_door(player.global_position, session.view_area, 3.6)
	_report_door(result)

# Walking into the glowing door goes through it. It has to be stepped away
# from first, so arriving never sends the shaman straight back.
const PORTAL_STEP := 0.95
var portal_armed := false

func _walk_through() -> void:
	var door: Dictionary = {}
	if str(session.view_area) == "shop":
		door = session.get_piece(session.portal_id)
	elif str(session.view_area) == "meadow" and session.in_home_world():
		door = session.get_piece(session.meadow_portal_id)
	if door.is_empty():
		return
	var gap: Vector3 = (door["pos"] as Vector3) - player.global_position
	var d := Vector2(gap.x, gap.z).length()
	if d > 1.7:
		portal_armed = true
	elif portal_armed and d < PORTAL_STEP and Vector2(player.velocity.x, player.velocity.z).length() > 0.3:
		portal_armed = false
		_report_door(session.use_door_id(str(door["id"])))

func _report_door(result: String) -> void:
	if result == "ok":
		_teleport_player()
		face_arrival()
	elif result == "open":
		hud.toast("Door open.")
	elif result == "closed":
		hud.toast("Door closed.")
	elif result == "none":
		hud.toast("Stand next to a door first.")
	else:
		hud.toast(result)

func _use_interact() -> void:
	if _shop_service():
		return
	if _spirit_interact():
		return
	if _circle_interact():
		return
	if _deposit_interact():
		return
	var here: Vector3 = player.global_position
	for stove in session.stoves():
		if str(stove["area"]) == session.view_area and here.distance_to(stove["pos"]) < 1.9 and session.carried_box == "":
			hud.open_stove(str(stove["id"]))
			return
	for table in session.craft_tables():
		if str(table["area"]) == session.view_area and here.distance_to(table["pos"]) < 1.9 and session.carried_box == "":
			hud.open_craft(str(table["id"]))
			return
	var chest: Dictionary = session.nearest_storage(here, session.view_area, 2.2)
	if not chest.is_empty():
		var rack: Dictionary = session.nearest_display(here, session.view_area, 2.4)
		if rack.is_empty() or here.distance_to(chest["pos"]) < here.distance_to(rack["pos"]):
			use_storage(chest)
			return
	var crop: Dictionary = _harvestable_near(here)
	if not crop.is_empty():
		_harvest(crop)
		return
	if session.carried_box != "":
		var carried: Dictionary = session.get_delivery(session.carried_box)
		if str(carried.get("kind")) == "stock":
			var shelf: Dictionary = session.nearest_display(here, session.view_area, 2.4)
			if not shelf.is_empty():
				_open_shelf_numbers(shelf)
				return
		stock_shelf = ""
		stock_board = -1
		session.drop_carried(here)
		hud.toast("You put the box down.")
		return
	if session.view_area == "shop":
		var box: Dictionary = session.nearest_delivery(here, 1.7)
		if not box.is_empty():
			_take_box(box)
			return
		var rack: Dictionary = session.nearest_display(here, session.view_area, 2.4)
		if not rack.is_empty():
			_open_shelf_numbers(rack)
			return
	var door: Dictionary = session.nearest_door(here, session.view_area, 2.8)
	var door_d := 999.0
	if not door.is_empty():
		door_d = here.distance_to(door["pos"])
	var switch_d := here.distance_to(session.switch_pos) if session.view_area == "shop" else 999.0
	if not door.is_empty() and door_d <= switch_d:
		_report_door(session.use_door_id(str(door["id"])))
		return
	if switch_d < SWITCH_REACH:
		_toggle_light()
		return
	hud.toast("Nothing to use here. Walk up to something first.")

const SWITCH_REACH := 1.55

# What pressing Use would do right now, in a couple of words. It asks the same
# questions in the same order as _use_interact and changes nothing.
func use_hint() -> String:
	if player == null or edit_mode:
		return ""
	if str(session.combat.get("result", "")) != "":
		return "Go on"
	var here: Vector3 = player.global_position
	var free: bool = session.carried_box == ""
	if session.view_area == "shop" and free:
		if session.player_at_counter() and session.checkout_waiting():
			return "Take payment"
		if session.nearest_question() != "":
			return "Help this customer"
		if session.nearest_thief() != "":
			return "Stop the thief"
		if session.shop_mess > 0:
			var reg: Dictionary = session._first_kind("register")
			if not reg.is_empty() and here.distance_to(reg["pos"]) <= 1.8:
				return "Sweep the floor"
	if free and session.view_area != "expedition":
		var w: Dictionary = session.get_worker(session.nearest_spirit())
		if not w.is_empty() and here.distance_to(w["pos"]) <= 1.7:
			return "Talk to %s" % str(w["name"])
		var haven: Dictionary = session.nearest_haven(here, session.view_area, 1.7)
		if not haven.is_empty() and str(haven.get("haven", "")) in ["shrine", "training_ring"]:
			return "Turn the shrine" if str(haven["haven"]) == "shrine" else "Change the training"
	match near_circle:
		"set":
			return "Put it on the circle"
		"take":
			return "Take the finished item"
		"lift":
			return "Pick it back up"
		"start":
			return "Start the circle"
	if near_deposit:
		return "Send this box"
	if free:
		for stove in session.stoves():
			if str(stove["area"]) == session.view_area and here.distance_to(stove["pos"]) < 1.9:
				return "Cook"
		for table in session.craft_tables():
			if str(table["area"]) == session.view_area and here.distance_to(table["pos"]) < 1.9:
				return "Make things"
	var chest: Dictionary = session.nearest_storage(here, session.view_area, 2.2)
	if not chest.is_empty():
		var rack: Dictionary = session.nearest_display(here, session.view_area, 2.4)
		if rack.is_empty() or here.distance_to(chest["pos"]) < here.distance_to(rack["pos"]):
			return "Open the chest" if free else "Put this box in the chest"
	var crop: Dictionary = _harvestable_near(here)
	if not crop.is_empty():
		return _harvest_hint(crop)
	if not free:
		if str(session.get_delivery(session.carried_box).get("kind", "")) == "stock" and not session.nearest_display(here, session.view_area, 2.4).is_empty():
			return "Put it on this shelf"
		return "Put the box down"
	if session.view_area == "shop":
		if not session.nearest_delivery(here, 1.7).is_empty():
			return "Pick up the box"
		if not session.nearest_display(here, session.view_area, 2.4).is_empty():
			return "Look at this shelf"
	var door: Dictionary = session.nearest_door(here, session.view_area, 2.8)
	var door_d: float = here.distance_to(door["pos"]) if not door.is_empty() else 999.0
	var switch_d: float = here.distance_to(session.switch_pos) if session.view_area == "shop" else 999.0
	if not door.is_empty() and door_d <= switch_d:
		if str(door["kind"]) == "impossible_door":
			return "Go to the spirit world" if session.view_area == "shop" else "Go back to the shop"
		return "Close the door" if bool(door.get("open", false)) else "Open the door"
	if switch_d < SWITCH_REACH:
		return "Turn light off" if session.day_running else "Turn light on"
	return ""

func _harvest_hint(plant: Dictionary) -> String:
	var item := str(plant["item"])
	var name := str(session.content["items"].get(item, {}).get("name", item))
	var held: Dictionary = session.get_delivery(session.carried_box) if session.carried_box != "" else {}
	if not held.is_empty() and str(held.get("item", "")) != item:
		return "Your box is for %s" % str(held.get("name", "something else"))
	if int(held.get("qty", 0)) >= session.BOX_LIMIT:
		return "Your box is full"
	if int(plant["amount"]) <= 0:
		return "%s grows back in %d s" % [name, session.regrow_seconds(plant)]
	var verb: String = {"chopping": "Chop", "mining": "Mine", "digging": "Dig up"}.get(str(session.content["plants"].get(str(plant["kind"]), {}).get("skill", "")), "Pick")
	return "%s %s (%d left)" % [verb, name, int(plant["amount"])]

func _circle_interact() -> bool:
	if session.view_area != "meadow":
		return false
	var touch: String = session.circle_touch(player.global_position)
	if touch == "":
		return false
	if touch == "working":
		hud.toast("The circle is still working.")
	elif touch == "center":
		hud.toast("You put it on the middle stone.")
	elif touch == "stone":
		hud.toast("You put it on a stone.")
	elif touch == "took":
		hud.toast("It is in your box. Take it to the yellow square in your shop.")
	elif touch == "started":
		hud.toast("The circle starts to work.")
	elif touch == "hands":
		hud.toast("Put the box down first.")
	elif touch == "lifted":
		hud.toast("You picked it up again.")
	else:
		hud.toast(touch)
	return true

func _deposit_interact() -> bool:
	if session.view_area != "shop" or session.carried_box == "":
		return false
	var sent: String = session.start_ship(player.global_position)
	if sent == "":
		return false
	if sent != "ok":
		hud.toast(sent)
		return true
	if session.carried_box != "":
		var left: Dictionary = session.get_delivery(session.carried_box)
		hud.toast("Sent. You still have %d in your box." % int(left.get("qty", 0)))
	else:
		hud.toast("Your box is on its way.")
	return true

func _shop_service() -> bool:
	if session.view_area != "shop" or session.carried_box != "":
		return false
	if session.player_at_counter() and session.checkout_waiting():
		var paid: String = session.ring_checkout()
		if paid == "ok":
			hud.toast("Payment taken.")
		else:
			hud.toast(paid)
		return true
	var ask: String = session.nearest_question()
	if ask != "":
		var helped: String = session.assist_nearby()
		if helped == "ok":
			hud.toast("You point them to the right goods.")
		else:
			hud.toast(helped)
		return true
	var thief: String = session.nearest_thief()
	if thief != "":
		var stopped: String = session.stop_thief(thief)
		if stopped == "ok":
			hud.toast("You stop them and the goods stay on the shelf.")
		else:
			hud.toast(stopped)
		return true
	if session.shop_mess > 0 and not session.checkout_waiting():
		var reg: Dictionary = session._first_kind("register")
		if not reg.is_empty() and player.global_position.distance_to(reg["pos"]) <= 1.8:
			session.clean_shop()
			hud.toast("You swept the floor.")
			return true
	return false

func _spirit_interact() -> bool:
	if edit_mode or session.carried_box != "" or session.view_area == "expedition":
		return false
	var sid: String = session.nearest_spirit()
	if sid != "":
		var w: Dictionary = session.get_worker(sid)
		if not w.is_empty() and player.global_position.distance_to(w["pos"]) <= 1.7:
			var greeted: String = session.greet_spirit(sid)
			if greeted == "ok" or greeted == "soon":
				hud.toast(str(w.get("say", "They look over.")))
			else:
				hud.toast("Step closer.")
			return true
	var haven: Dictionary = session.nearest_haven(player.global_position, session.view_area, 1.7)
	if haven.is_empty():
		return false
	var turned: String = session.cycle_haven(str(haven["id"]))
	if turned == "":
		return false
	if str(haven.get("haven", "")) == "shrine":
		hud.toast("The shrine now helps with %s." % turned)
	else:
		hud.toast("They will train %s now." % session.skill_name(turned))
	return true

func use_storage(chest: Dictionary) -> void:
	if edit_mode or chest.is_empty():
		return
	if player.global_position.distance_to(chest["pos"]) > 4.5:
		hud.toast("Move closer to the chest.")
		return
	if session.carried_box != "":
		var held: Dictionary = session.get_delivery(session.carried_box)
		if str(held.get("kind", "")) != "stock":
			hud.toast("Only boxes of shop goods go in the chest.")
			return
		stock_shelf = ""
		stock_board = -1
		var res: Dictionary = session.store_carried(str(chest["id"]))
		if not bool(res.get("ok", false)):
			hud.toast(str(res.get("error", "The chest is full.")))
		elif int(res.get("left", 0)) > 0:
			hud.toast("Stored %d. The chest is full, so %d stay in the box." % [int(res["moved"]), int(res["left"])])
		else:
			hud.toast("You put %d %s in the chest." % [int(res["moved"]), str(held.get("name", "goods"))])
		hud.refresh_storage()
		return
	hud.open_storage(str(chest["id"]))

func _toggle_light() -> void:
	var state: String = session.toggle_shop_light()
	hud.toast("The light is on. Customers will come in." if state == "open" else "The light is off. The shop is closed for today.")

func _take_box(box: Dictionary) -> void:
	var grabbed: String = session.grab_box(str(box["id"]))
	if grabbed != "ok":
		hud.toast(grabbed)
		return
	build_mode = false
	if str(box.get("kind")) == "stock":
		hud.toast("Take it to a shelf and press Use.")
	else:
		hud.toast("Tap the floor where you want it.")

func _open_shelf_numbers(piece: Dictionary) -> void:
	if edit_mode or piece.is_empty():
		return
	if player.global_position.distance_to(piece["pos"]) > 4.5:
		hud.toast("Move closer to the shelf.")
		return
	stock_shelf = ""
	stock_board = -1
	hud.open_shelf_numbers(str(piece["id"]))

func stock_chosen_board(shelf_id: String, board_i: int) -> void:
	if session.carried_box == "":
		return
	if stock_shelf != shelf_id or stock_board != board_i:
		hud.toast("Filling shelf %d." % (board_i + 1))
	stock_shelf = shelf_id
	stock_board = board_i
	stock_gap = 0.0

# A full board of 12 takes about a second: every STOCK_GAP seconds the next
# good grows into its own spot on the shelf over STOCK_FLIGHT seconds, so the
# shelf visibly fills up with the item itself.
const STOCK_GAP := 0.07
const STOCK_FLIGHT := 0.2

func _tick_stocking(delta: float) -> void:
	if stock_shelf != "" and stock_board >= 0 and session.carried_box != "":
		stock_gap -= delta
		if stock_gap <= 0.0:
			var launched: Dictionary = session.stock_board(session.carried_box, stock_shelf, stock_board)
			if bool(launched.get("ok", false)):
				_launch_stock(launched)
				stock_gap = STOCK_GAP
			else:
				var err := str(launched.get("error", ""))
				if err != "" and err != "empty":
					hud.toast(err)
				stock_shelf = ""
				stock_board = -1
	else:
		stock_shelf = ""
		stock_board = -1
	for i in range(stock_flights.size() - 1, -1, -1):
		var flight: Dictionary = stock_flights[i]
		flight["t"] = float(flight["t"]) + delta
		var u := clampf(float(flight["t"]) / STOCK_FLIGHT, 0.0, 1.0)
		var node := flight["node"] as Node3D
		# Grows from nothing with a small overshoot, then settles.
		var grow := 1.0 + sin(u * PI) * 0.18 if u > 0.55 else u / 0.55 * 1.12
		node.scale = Vector3.ONE * maxf(0.01, grow)
		if u >= 1.0:
			session.land_stock(str(flight["token"]))
			node.queue_free()
			stock_flights.remove_at(i)

func _launch_stock(launched: Dictionary) -> void:
	var shelf: Dictionary = session.get_piece(str(launched.get("shelf_id", "")))
	if shelf.is_empty():
		session.land_stock(str(launched.get("token", "")))
		return
	var local := _board_slot_local(shelf, int(launched.get("board", 0)), int(launched.get("slot", 0)))
	var dest := _slot_world(shelf, local)
	var node := Node3D.new()
	node.name = "stock_fly"
	var shop: Node3D = areas[str(shelf.get("area", "shop"))] if areas.has(str(shelf.get("area", "shop"))) else areas["shop"]
	shop.add_child(node)
	# The same look the good has once it is on the shelf, in its own spot.
	_add_good(node, shelf, str(launched.get("item", "")), Vector3.ZERO, 0)
	node.global_position = dest
	node.rotation.y = float(shelf.get("rot", 0)) * PI * 0.5
	node.scale = Vector3.ONE * 0.01
	stock_flights.append({"node": node, "to": dest, "t": 0.0, "token": str(launched.get("token", ""))})

func _attack_button() -> void:
	var here: Vector3 = player.global_position
	var crop: Dictionary = _harvestable_near(here)
	if not crop.is_empty():
		_harvest(crop)
		return
	if session.carried_box != "":
		var carried: Dictionary = session.get_delivery(session.carried_box)
		if str(carried.get("kind")) == "stock":
			var shelf: Dictionary = session.nearest_display(here, session.view_area, 2.4)
			if shelf.is_empty():
				hud.toast("Carry the box up to a shelf.")
			else:
				_open_shelf_numbers(shelf)
			return
		_place_carried(_ahead_point())
		return
	var box: Dictionary = session.nearest_delivery(here, 2.2)
	if not box.is_empty():
		_take_box(box)

func _begin_hold(screen: Vector2, mouse: bool) -> void:
	hold_at = screen
	hold_t = 0.0
	hold_mouse = mouse
	hold_fired = false
	hold_spirit = spirit_at(screen)

func _end_hold() -> void:
	hold_at = Vector2(-9999, -9999)
	hold_t = 0.0
	hold_fired = false
	hold_mouse = false
	hold_spirit = ""
	session.purify_pointer = ""

func _tick_hold(delta: float) -> void:
	session.purify_pointer = ""
	if hold_at.x < -1000.0 or hold_fired:
		return
	if hold_mouse and get_viewport().get_mouse_position().distance_to(hold_at) > 24.0:
		_end_hold()
		return
	var cid := customer_at(hold_at)
	if cid != "":
		session.purify_pointer = cid
		return
	hold_t += delta
	if hold_t < HOLD_SECONDS:
		return
	var wid := hold_spirit if hold_spirit != "" else spirit_at(hold_at)
	if wid == "" or session.get_worker(wid).is_empty():
		_end_hold()
		return
	hold_fired = true
	hud.open_profile(wid)

func customer_at(screen: Vector2) -> String:
	if cam == null or shown_area != "shop" or bool(session.combat.get("active", false)):
		return ""
	var best := ""
	var best_d := 1e9
	for c in session.customers:
		if not bool(c.get("corrupted", false)) or bool(c.get("purified", false)):
			continue
		var phase := str(c.get("phase", ""))
		if phase == "leave" or phase == "sulk":
			continue
		var at: Vector3 = c["pos"]
		var node := _actor_node(str(c["id"]))
		if node != null:
			at = node.global_position
		var center := at + Vector3(0, 0.75, 0)
		if cam.is_position_behind(center):
			continue
		var spot := cam.unproject_position(center)
		var edge := cam.unproject_position(center + cam.global_transform.basis.x * 0.75)
		var reach := maxf(40.0, spot.distance_to(edge) * 1.25)
		var gap := spot.distance_to(screen)
		if gap > reach:
			continue
		var depth := cam.global_position.distance_to(center)
		if depth < best_d:
			best_d = depth
			best = str(c["id"])
	return best

func _sync_storm(node: Node3D, c: Dictionary) -> void:
	var storm := node.get_node_or_null("storm") as Node3D
	var corrupt := bool(c.get("corrupted", false)) and not bool(c.get("purified", false))
	var tag := node.get_node_or_null("tag") as Label3D
	if not corrupt:
		if storm != null:
			storm.visible = false
		if tag != null:
			tag.modulate = Color(0.95, 0.91, 0.84)
		return
	if storm == null:
		storm = Node3D.new()
		storm.name = "storm"
		var cloud := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.42
		sphere.height = 0.5
		cloud.mesh = sphere
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.42, 0.18, 0.72, 0.88)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.emission_enabled = true
		mat.emission = Color(0.55, 0.22, 0.95)
		mat.emission_energy_multiplier = 0.85
		cloud.material_override = mat
		storm.add_child(cloud)
		for n in 4:
			var mote := MeshInstance3D.new()
			mote.name = "mote%d" % n
			var ball := SphereMesh.new()
			ball.radius = 0.07
			ball.height = 0.14
			mote.mesh = ball
			var mote_mat := StandardMaterial3D.new()
			mote_mat.albedo_color = Color(0.75, 0.48, 1.0)
			mote_mat.emission_enabled = true
			mote_mat.emission = Color(0.68, 0.35, 1.0)
			mote_mat.emission_energy_multiplier = 1.3
			mote.material_override = mote_mat
			storm.add_child(mote)
		node.add_child(storm)
	storm.visible = true
	storm.position = Vector3(0, 2.15, 0)
	var u := 0.0
	if str(session.purify_id) == str(c.get("id", "")) and float(session.purify_t) > 0.0:
		u = clampf(float(session.purify_t) / float(session.PURIFY_SECONDS), 0.0, 1.0)
	var shrink := lerpf(1.0, 0.3, u)
	storm.scale = Vector3(shrink, shrink * 0.55, shrink)
	var spin := float(Time.get_ticks_msec()) / 1000.0
	for mote_i in 4:
		var mote2 := storm.get_node_or_null("mote%d" % mote_i) as MeshInstance3D
		if mote2 == null:
			continue
		var ang := spin * 1.7 + float(mote_i) * TAU / 4.0
		mote2.position = Vector3(cos(ang) * 0.55, 0.2 + 0.08 * sin(spin * 2.2 + float(mote_i)), sin(ang) * 0.55)
	if tag != null:
		tag.modulate = Color(0.72, 0.45, 0.95)

func spirit_at(screen: Vector2) -> String:
	if cam == null or bool(session.combat.get("active", false)):
		return ""
	var best := ""
	var best_d := 1e9
	for w in session.workers:
		if str(w["area"]) != shown_area or bool(w["suspended"]):
			continue
		var at: Vector3 = w["pos"]
		var node := _actor_node(str(w["id"]))
		if node != null:
			at = node.global_position
		var center := at + Vector3(0, 0.75, 0)
		if cam.is_position_behind(center):
			continue
		var spot := cam.unproject_position(center)
		var edge := cam.unproject_position(center + cam.global_transform.basis.x * 0.75)
		var reach := maxf(40.0, spot.distance_to(edge) * 1.25)
		var gap := spot.distance_to(screen)
		if gap > reach:
			continue
		var depth := cam.global_position.distance_to(center)
		if depth < best_d:
			best_d = depth
			best = str(w["id"])
	return best

func _pointer_use(screen: Vector2) -> void:
	if bool(session.combat.get("active", false)):
		return
	var from := cam.project_ray_origin(screen)
	var dir := cam.project_ray_normal(screen)
	var pick: Dictionary = _pick_along(from, dir)
	_resolve_pick(pick, _ground_from(from, dir))

func _resolve_pick(pick: Dictionary, ground: Vector3) -> void:
	var kind := str(pick.get("kind", ""))
	var here: Vector3 = player.global_position
	if kind == "plant":
		_harvest(pick["plant"])
		return
	if kind == "shelf":
		var shelf_piece: Dictionary = pick["piece"]
		var holding_stock := false
		if session.carried_box != "":
			var held: Dictionary = session.get_delivery(session.carried_box)
			holding_stock = str(held.get("kind", "")) == "stock"
		if session.carried_box == "" or holding_stock:
			_open_shelf_numbers(shelf_piece)
			return
	else:
		hud.close_shelf_numbers()
	if kind == "storage":
		use_storage(pick["piece"])
		return
	if kind == "stove":
		hud.open_stove(str(pick["piece"]["id"]))
		return
	if kind == "craft":
		hud.open_craft(str(pick["piece"]["id"]))
		return
	if kind == "farm":
		var carrying: Dictionary = session.get_delivery(session.carried_box) if session.carried_box != "" else {}
		if carrying.is_empty() or str(carrying.get("kind", "")) == "stock":
			if here.distance_to(pick["piece"]["pos"]) > 8.0:
				hud.toast("Move closer to the %s." % str(pick["piece"]["name"]).to_lower())
			else:
				hud.open_farm(str(pick["piece"]["id"]))
			return
	if session.carried_box == "":
		if kind == "box":
			var box: Dictionary = pick["box"]
			if here.distance_to(box["pos"]) > 8.0:
				hud.toast("Move closer to the box.")
			else:
				_take_box(box)
			return
		if kind == "door":
			if here.distance_to(pick["piece"]["pos"]) > 8.0:
				hud.toast("Move closer to the door.")
			else:
				_report_door(session.use_door_id(str(pick["piece"]["id"])))
			return
		if kind == "switch":
			if here.distance_to(session.switch_pos) > 4.0:
				hud.toast("Move closer to the light switch.")
			else:
				_toggle_light()
		return
	var carried: Dictionary = session.get_delivery(session.carried_box)
	if kind == "box":
		hud.toast("You can only carry one box.")
		return
	if str(carried.get("kind")) == "stock":
		if kind == "door":
			_report_door(session.use_door_id(str(pick["piece"]["id"])))
			return
		hud.toast("Click a shelf to unload this box onto it.")
		return
	if kind == "door":
		_report_door(session.use_door_id(str(pick["piece"]["id"])))
		return
	if kind == "switch":
		_toggle_light()
		return
	_place_carried(ground)

func _place_carried(at: Vector3) -> void:
	var unpacked: Dictionary = session.place_from_box(session.carried_box, _build_area(), at, build_rot, session.player_floor)
	if not bool(unpacked.get("ok", false)):
		hud.toast(str(unpacked.get("error", "cannot place")))
		return
	var left := int(unpacked.get("left", 0))
	hud.toast("Placed. %d left in the box." % left if left > 0 else "Placed. The box is empty.")

func _pick_along(origin: Vector3, dir: Vector3) -> Dictionary:
	var best_t := 80.0
	var best: Dictionary = {}
	for box in session.deliveries:
		if bool(box["carried"]) or str(box.get("area", "shop")) != str(session.view_area):
			continue
		var half := Vector3(0.30, session.CARTON_H * 0.5, 0.24)
		var center: Vector3 = box["pos"] + Vector3(0, session.CARTON_H * 0.5, 0)
		var t := _ray_aabb(origin, dir, center, half)
		if t >= 0.0 and t < best_t:
			best_t = t
			best = {"kind": "box", "box": box}
	for piece in session.pieces:
		if str(piece["area"]) != session.view_area:
			continue
		var piece_kind := str(piece["kind"])
		var tag := ""
		if piece_kind == "door" or piece_kind == "impossible_door":
			tag = "door"
		elif piece.has("display"):
			tag = "shelf"
		elif piece.has("storage"):
			tag = "storage"
		elif piece.has("stove"):
			tag = "stove"
		elif piece.has("craft"):
			tag = "craft"
		elif piece.has("plot") or piece.has("compost"):
			tag = "farm"
		else:
			continue
		var t2 := _ray_piece(origin, dir, piece)
		if t2 >= 0.0 and t2 < best_t:
			best_t = t2
			best = {"kind": tag, "piece": piece}
	if session.view_area == "shop":
		var t3 := _ray_aabb(origin, dir, session.switch_pos + Vector3(0, 1.25, -0.35), Vector3(0.35, 0.5, 0.35))
		if t3 >= 0.0 and t3 < best_t:
			best = {"kind": "switch"}
	for plant in session.plants:
		if str(plant.get("area", "meadow")) != session.view_area or not plant_nodes.has(str(plant["id"])):
			continue
		var spec: Dictionary = session.content["plants"].get(str(plant["kind"]), {})
		var tall := clampf(float(spec.get("height", 1.0)), 0.8, 3.0)
		var at: Vector3 = plant["pos"]
		var base_y := _height("meadow", at.x, at.z)
		var t4 := _ray_aabb(origin, dir, Vector3(at.x, base_y + tall * 0.5, at.z), Vector3(0.7, tall * 0.5, 0.7))
		if t4 >= 0.0 and t4 < best_t:
			best_t = t4
			best = {"kind": "plant", "plant": plant}
	return best

# The nearest tree, ore vein or plant in reach that the shaman could take
# from: with empty hands, or holding a box of the same thing.
func _harvestable_near(here: Vector3) -> Dictionary:
	if session.view_area != "meadow" or edit_mode:
		return {}
	var held: Dictionary = session.get_delivery(session.carried_box) if session.carried_box != "" else {}
	if not held.is_empty() and str(held.get("kind", "")) != "stock":
		return {}
	var best: Dictionary = {}
	var best_d := 1.0e9
	for plant in session.plants:
		if str(plant.get("area", "meadow")) != "meadow":
			continue
		if not session.spirit_world().is_empty() and session.plant_world(plant) != session.current_world_id():
			continue
		var at: Vector3 = plant["pos"]
		var d := Vector2(here.x, here.z).distance_to(Vector2(at.x, at.z))
		if d >= session.HAND_REACH:
			continue
		# One that fits the box comes first, then one with something left. Any
		# other still answers, so Use says why instead of dropping the box the
		# shaman is filling.
		if not held.is_empty() and str(held.get("item", "")) != str(plant["item"]):
			d += 200.0
		if int(plant["amount"]) <= 0:
			d += 100.0
		if d < best_d:
			best_d = d
			best = plant
	return best

func _harvest(plant: Dictionary) -> void:
	session.player_pos = player.global_position
	var got: Dictionary = session.player_harvest(str(plant["id"]))
	hud.toast(str(got.get("text", "")) if bool(got.get("ok", false)) else str(got.get("error", "")))
	if bool(got.get("ok", false)):
		var node: Node3D = plant_nodes.get(str(plant["id"]), null)
		if node != null:
			var tw := create_tween()
			tw.tween_property(node, "rotation:z", 0.06, 0.06)
			tw.tween_property(node, "rotation:z", -0.04, 0.08)
			tw.tween_property(node, "rotation:z", 0.0, 0.08)

func _ray_piece(origin: Vector3, dir: Vector3, piece: Dictionary) -> float:
	var yaw := float(piece["rot"]) * PI * 0.5
	var c := cos(-yaw)
	var s := sin(-yaw)
	var local: Vector3 = origin - piece["pos"]
	var local_o := Vector3(local.x * c - local.z * s, local.y, local.x * s + local.z * c)
	var local_d := Vector3(dir.x * c - dir.z * s, dir.y, dir.x * s + dir.z * c)
	var half := Vector3(float(piece["w"]) * 0.5, float(piece["h"]) * 0.5, float(piece["d"]) * 0.5)
	return _ray_aabb(local_o, local_d, Vector3(0, float(piece["h"]) * 0.5, 0), half)

func _ray_aabb(origin: Vector3, dir: Vector3, center: Vector3, half: Vector3) -> float:
	var tmin := 0.0
	var tmax := 80.0
	for axis in 3:
		var o: float = origin[axis]
		var d: float = dir[axis]
		var mn: float = center[axis] - half[axis]
		var mx: float = center[axis] + half[axis]
		if absf(d) < 0.00001:
			if o < mn or o > mx:
				return -1.0
			continue
		var t1 := (mn - o) / d
		var t2 := (mx - o) / d
		if t1 > t2:
			var swap := t1
			t1 = t2
			t2 = swap
		tmin = maxf(tmin, t1)
		tmax = minf(tmax, t2)
		if tmin > tmax:
			return -1.0
	return tmin

func _ground_from(from: Vector3, dir: Vector3) -> Vector3:
	if absf(dir.y) < 0.0001:
		return focus
	var t := -from.y / dir.y
	if t < 0.0:
		return focus
	var hit := from + dir * t
	if session.snap:
		hit = Vector3(round(hit.x), 0.0, round(hit.z))
	return hit

func _ahead_point() -> Vector3:
	var forward := -cam.global_transform.basis.z
	forward.y = 0.0
	if forward.length() < 0.2:
		forward = Vector3(0, 0, -1)
	var hit := player.global_position + forward.normalized() * 1.8
	if session.snap:
		hit = Vector3(round(hit.x), 0.0, round(hit.z))
	return hit

func _place_shop_switch() -> void:
	var shop: Node3D = areas["shop"]
	var plate := MeshInstance3D.new()
	plate.name = "switch_plate"
	var plate_mesh := BoxMesh.new()
	plate_mesh.size = Vector3(0.28, 0.42, 0.06)
	plate.mesh = plate_mesh
	plate.position = session.switch_pos + Vector3(0, 1.25, -0.35)
	plate.material_override = _mat_tex("grayStone", Vector3(1.0, 1.4, 1.0), Color(0.72, 0.7, 0.66))
	shop.add_child(plate)
	switch_button = MeshInstance3D.new()
	switch_button.name = "switch_button"
	var knob := SphereMesh.new()
	knob.radius = 0.07
	knob.height = 0.14
	switch_button.mesh = knob
	switch_button.position = plate.position + Vector3(0, 0.02, 0.06)
	switch_glow = _mat_tex("grayStone", Vector3(1.0, 1.0, 1.0), Color(0.85, 0.8, 0.7))
	switch_glow.emission_enabled = true
	switch_glow.emission = Color(0.15, 0.12, 0.08)
	switch_button.material_override = switch_glow
	shop.add_child(switch_button)
	var bulb := MeshInstance3D.new()
	bulb.name = "switch_bulb"
	var bulb_mesh := SphereMesh.new()
	bulb_mesh.radius = 0.16
	bulb_mesh.height = 0.32
	bulb.mesh = bulb_mesh
	bulb.position = Vector3(0, 2.55, -5.2)
	var bulb_mat := _mat_tex("paleStone", Vector3(1.0, 1.0, 1.0), Color(1, 0.96, 0.88))
	bulb_mat.emission_enabled = true
	bulb_mat.emission = Color(1, 0.86, 0.45)
	bulb.material_override = bulb_mat
	bulb.set_meta("bulb", true)
	shop.add_child(bulb)
	shop_bulb = OmniLight3D.new()
	shop_bulb.name = "switch_light"
	shop_bulb.position = Vector3(0, 2.4, -4.2)
	shop_bulb.omni_range = 9.0
	shop_bulb.light_energy = 0.0
	shop_bulb.light_color = Color(1, 0.9, 0.7)
	shop.add_child(shop_bulb)
	var tag := Label3D.new()
	tag.name = "switch_tag"
	tag.text = "Light switch"
	tag.visible = false
	tag.add_to_group("prop_tags")
	tag.font_size = PROP_TAG_FONT
	tag.position = plate.position + Vector3(0, 0.45, 0.1)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test = true
	tag.fixed_size = true
	tag.pixel_size = 0.0009
	tag.outline_size = 8
	tag.outline_modulate = Color(0.12, 0.08, 0.05, 0.85)
	tag.modulate = Color(0.95, 0.91, 0.84)
	shop.add_child(tag)

func _sync_switch() -> void:
	if shop_bulb == null or switch_glow == null:
		return
	var on: bool = session.light_on
	shop_bulb.light_energy = 1.6 if on else 0.0
	switch_glow.emission = Color(1, 0.82, 0.35) if on else Color(0.15, 0.12, 0.08)
	switch_glow.emission_energy_multiplier = 2.2 if on else 0.2
	switch_button.position.y = session.switch_pos.y + (1.34 if on else 1.2)
	var shop: Node3D = areas["shop"]
	for child in shop.get_children():
		if child is MeshInstance3D and bool(child.get_meta("bulb", false)):
			var mat := (child as MeshInstance3D).material_override as StandardMaterial3D
			if mat != null:
				mat.emission_energy_multiplier = 1.8 if on else 0.05

func _sync_deliveries() -> void:
	var keep := {}
	for box in session.deliveries:
		var id := str(box["id"])
		keep[id] = true
		# A carried box goes where the shaman goes, the spirit world included;
		# a box set down stays in the area it was set down in.
		var carrier := str(box.get("carrier", ""))
		var by_player := id == str(session.carried_box)
		var by_spirit: Node3D = actors.get(carrier) if bool(box["carried"]) and not by_player and carrier != "" else null
		var where := str(session.view_area) if by_player else str(box.get("area", "shop"))
		if by_spirit != null:
			where = shown_area
		var home: Node3D = areas.get(where, areas["shop"])
		var node: Node3D = delivery_nodes.get(id, null)
		if node == null:
			node = _delivery_node(box)
			home.add_child(node)
			delivery_nodes[id] = node
		elif node.get_parent() != home:
			node.get_parent().remove_child(node)
			home.add_child(node)
		node.position = box["pos"]
		node.rotation.y = 0.0
		if by_player and player != null:
			# Held in both hands in front of the shaman, on hills too.
			node.global_position = player.global_position + player.global_basis * Vector3(0, 0.78, 0.42)
			node.rotation.y = player.rotation.y
		elif by_spirit != null and is_instance_valid(by_spirit):
			node.global_position = spirit_carry_point(by_spirit) - Vector3(0, session.CARTON_H * 0.5, 0)
			node.rotation.y = by_spirit.rotation.y
		node.scale = Vector3.ONE
		var ship := float(box.get("ship", -1.0))
		if ship >= 0.0:
			var u := clampf((ship - float(session.SHIP_HOLD)) / float(session.SHIP_LIFT), 0.0, 1.0)
			node.position.y += u * 1.6
			node.scale = Vector3.ONE * (1.0 - u * 0.85)
		node.visible = not bool(box["carried"]) or by_player or (by_spirit != null and by_spirit.visible)
		var stack: Node = node.get_node_or_null("stack")
		if stack != null:
			_paint_stack(stack, box)
		var tag := node.get_node_or_null("tag") as Label3D
		if tag != null:
			tag.text = str(box["name"])
		if stack != null:
			_refresh_box_count(stack, box)
	for id in delivery_nodes.keys():
		if not keep.has(id):
			delivery_nodes[id].queue_free()
			delivery_nodes.erase(id)

func _delivery_node(box: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "delivery_%s" % box["id"]
	var stack := Node3D.new()
	stack.name = "stack"
	root.add_child(stack)
	_paint_stack(stack, box)
	var tag := Label3D.new()
	tag.name = "tag"
	tag.position = Vector3(0, 0.55, 0)
	_float_tag(tag, "prop_tags", PROP_TAG_FONT)
	root.add_child(tag)
	return root

func _paint_stack(stack: Node, box: Dictionary) -> void:
	# One delivery is one carton. A purchase of several boxes is several of these, stacked in the room.
	var want := 1
	if stack.get_meta("painted", -1) == want:
		return
	stack.set_meta("painted", want)
	for child in stack.get_children():
		child.free()
	for i in want:
		var step := Node3D.new()
		step.position = Vector3(0, float(i) * 0.42, 0)
		stack.add_child(step)
		_add_cardboard_box(step)
		if i == want - 1:
			_add_lid_sprite(step, box)
			_add_count_labels(step, box)

func _add_cardboard_box(step: Node3D) -> void:
	var body := MeshInstance3D.new()
	body.name = "carton"
	var cube := BoxMesh.new()
	cube.size = Vector3(0.58, 0.34, 0.46)
	body.mesh = cube
	body.position = Vector3(0, 0.17, 0)
	body.material_override = _cardboard_material(Color(0.93, 0.78, 0.55))
	step.add_child(body)
	var lip := MeshInstance3D.new()
	lip.name = "flaps"
	var lid_box := BoxMesh.new()
	lid_box.size = Vector3(0.6, 0.045, 0.48)
	lip.mesh = lid_box
	lip.position = Vector3(0, 0.358, 0)
	lip.material_override = _cardboard_material(Color(0.84, 0.67, 0.44))
	step.add_child(lip)

func _add_count_labels(step: Node3D, box: Dictionary) -> void:
	# The carton body is 0.58 wide, 0.34 tall, 0.46 deep, centered at y 0.17.
	# The count sits on every vertical face so it stays readable as you walk around.
	var text: String = session.box_mark(box)
	var faces := [
		{"pos": Vector3(0, 0.23, 0.252), "yaw": 0.0},
		{"pos": Vector3(0, 0.23, -0.252), "yaw": PI},
		{"pos": Vector3(0.312, 0.23, 0), "yaw": -PI * 0.5},
		{"pos": Vector3(-0.312, 0.23, 0), "yaw": PI * 0.5},
	]
	for i in faces.size():
		var face: Dictionary = faces[i]
		var mark := Label3D.new()
		mark.name = "count_%d" % i
		mark.text = text
		mark.font_size = 48
		mark.pixel_size = 0.0028
		mark.outline_size = 14
		mark.modulate = Color(0.18, 0.09, 0.05)
		mark.outline_modulate = Color(0.98, 0.93, 0.82)
		mark.position = face["pos"]
		mark.rotation.y = float(face["yaw"])
		mark.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		mark.shaded = false
		mark.double_sided = false
		mark.no_depth_test = false
		mark.fixed_size = false
		mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		step.add_child(mark)

func _refresh_box_count(stack: Node, box: Dictionary) -> void:
	var text: String = session.box_mark(box)
	_write_count(stack, text)

func _write_count(node: Node, text: String) -> void:
	for child in node.get_children():
		if str(child.name).begins_with("count_") and child is Label3D:
			(child as Label3D).text = text
		_write_count(child, text)

func _cardboard_material(tint: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = _cardboard_texture()
	mat.albedo_color = tint
	mat.roughness = 0.94
	mat.metallic = 0.0
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return mat

func _cardboard_texture() -> Texture2D:
	if cardboard_tex != null:
		return cardboard_tex
	var n := 128
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	var kraft := Color(0.78, 0.6, 0.38)
	for y in n:
		for x in n:
			var fx := float(x) / float(n - 1)
			var fy := float(y) / float(n - 1)
			var grain := _cardboard_hash(x, y)
			var pulp := _cardboard_hash(x / 3, y / 3)
			var fiber := 0.93 + grain * 0.08 + pulp * 0.05
			var flute := 0.992 + 0.008 * sin(fy * TAU * 48.0)
			var shade := 1.0
			if absf(fy - 0.5) < 0.018:
				shade = 0.7
			if fx < 0.045 or fx > 0.955 or fy < 0.045 or fy > 0.955:
				shade *= 0.78
			img.set_pixel(x, y, kraft * fiber * flute * shade)
	cardboard_tex = ImageTexture.create_from_image(img)
	return cardboard_tex

func _cardboard_hash(x: int, y: int) -> float:
	var h := x * 374761393 + y * 668265263
	h = (h ^ (h >> 13)) * 1274126177
	return float(h & 65535) / 65535.0

func _add_lid_sprite(step: Node3D, box: Dictionary) -> void:
	var lid := MeshInstance3D.new()
	lid.name = "lid"
	var quad := QuadMesh.new()
	quad.size = Vector2(0.36, 0.36)
	lid.mesh = quad
	# The carton top is at y = 0.38. The picture lies flat on that face.
	lid.position = Vector3(0, 0.405, 0)
	lid.rotation.x = -PI * 0.5
	lid.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	if box_icons.looks.is_empty():
		for key in session.content["items"].keys():
			var look: Dictionary = session.content["items"][key].get("look", {})
			if not look.is_empty():
				box_icons.looks[str(key)] = look
	mat.albedo_texture = box_icons.texture_for(box)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	lid.material_override = mat
	step.add_child(lid)

func _ghost() -> void:
	var kind := build_kind
	var show := build_mode
	if session.carried_box != "":
		var carried: Dictionary = session.get_delivery(session.carried_box)
		if not carried.is_empty():
			kind = str(carried["kind"])
			show = true
	ghost.visible = show and not bool(session.combat.get("active", false))
	if not ghost.visible:
		return
	var spec: Dictionary = session.content["pieces"].get(kind, {})
	if spec.is_empty():
		ghost.visible = false
		return
	var box := ghost.mesh as BoxMesh
	if box != null:
		var w := float(spec.get("w", 1))
		var d := float(spec.get("d", 1))
		if build_rot % 2 == 1:
			var tmp := w
			w = d
			d = tmp
		box.size = Vector3(w, float(spec.get("h", 1)), d)
	var hit := _ground_hit()
	if session.snap:
		hit = Vector3(round(hit.x), 0, round(hit.z))
	ghost.position = hit + Vector3(0, float(spec.get("h", 1)) * 0.5, 0)

func _ground_hit() -> Vector3:
	var from := cam.project_ray_origin(get_viewport().get_mouse_position())
	var dir := cam.project_ray_normal(get_viewport().get_mouse_position())
	if absf(dir.y) < 0.0001:
		return focus
	var t := -from.y / dir.y
	if t < 0.0:
		return focus
	return from + dir * t

func _nearest_piece(pos: Vector3, reach: float) -> Dictionary:
	var best: Dictionary = {}
	var best_d := reach
	for piece in session.pieces:
		if str(piece["area"]) != session.view_area:
			continue
		var d := pos.distance_to(piece["pos"])
		if d < best_d:
			best_d = d
			best = piece
	return best

func _build_area() -> String:
	if session.view_area == "expedition":
		return "meadow"
	return session.view_area

func _edit_frame(_delta: float) -> void:
	_look(_delta)
	_camera()
	_sync_area()
	_sync_pieces()
	_sync_switch()
	_sync_deliveries()
	_sync_actors(_delta)
	if edit_dragging:
		_apply_drag_visual()
	_pose_drag_ring()
	var show_rotate: bool = edit_selected != "" and not edit_dragging and not hud.edit_confirm_open()
	hud.place_rotate(_rotate_screen(), show_rotate)
	hud.refresh()

func toggle_edit() -> void:
	if hud.edit_confirm_open():
		return
	if edit_mode:
		if session.shop_edit_dirty():
			hud.show_edit_confirm(true)
		else:
			_end_edit(true)
	else:
		_start_edit()

func finish_edit(keep: bool) -> void:
	_end_edit(keep)

func _start_edit() -> void:
	if bool(session.combat.get("active", false)):
		hud.toast("Finish the fight before editing the shop.")
		return
	edit_mode = true
	build_mode = false
	stock_shelf = ""
	stock_board = -1
	hud.close_shelf_numbers()
	paused = false
	hud.show_pause(false)
	edit_selected = ""
	edit_dragging = false
	edit_hold = false
	edit_drag_id = ""
	session.begin_shop_edit()
	edit_return_area = ""
	if str(session.view_area) != "shop":
		edit_return_area = str(session.view_area)
		edit_return_pos = session.player_pos
		session.view_area = "shop"
		session.player_pos = Vector3(0, 0, 0.4)
		session.player_parked = true
	# Shelves are moved from above, where the whole floor shows.
	edit_return_camera = str(session.camera_mode)
	session.camera_mode = "iso"
	hud.toast("Hold a shelf and drag it. Press Edit again when you are done.")

func _end_edit(keep: bool) -> void:
	var dirty: bool = session.shop_edit_dirty()
	if keep:
		session.keep_shop_edit()
	else:
		session.discard_shop_edit()
	edit_mode = false
	edit_selected = ""
	edit_dragging = false
	edit_hold = false
	edit_drag_id = ""
	if drag_ring != null:
		drag_ring.visible = false
	session.player_parked = false
	session.camera_mode = edit_return_camera
	if edit_return_area != "":
		session.view_area = edit_return_area
		session.player_pos = edit_return_pos
		edit_return_area = ""
	hud.show_edit_confirm(false)
	hud.place_rotate(Vector2.ZERO, false)
	if not dirty:
		hud.toast("Back to the shop.")
	elif keep:
		hud.toast("Shelf changes kept.")
	else:
		hud.toast("Shelf changes undone.")

func rotate_selected_shelf() -> void:
	if not edit_mode or edit_selected == "":
		return
	var res: Dictionary = session.edit_rotate_shelf(edit_selected)
	if not bool(res.get("ok", false)):
		hud.toast(_edit_reason(str(res.get("error", ""))))

func _edit_reason(err: String) -> String:
	if err == "outside the store":
		return "Shelves stay inside the store."
	if err == "blocked":
		return "That spot is taken."
	if err == "not a shelf":
		return "Only shelves can be moved here."
	return err

func _edit_pointer(event: InputEvent) -> bool:
	if hud.edit_confirm_open():
		return event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventScreenDrag
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_edit_press(event.position)
		else:
			_edit_release(event.position)
		return true
	if event is InputEventScreenTouch:
		if event.pressed:
			_edit_press(event.position)
		else:
			_edit_release(event.position)
		return true
	if edit_hold and (event is InputEventMouseMotion or event is InputEventScreenDrag):
		_edit_slide(event.position)
		return true
	return false

func _edit_press(screen: Vector2) -> void:
	edit_press = screen
	edit_press_ui = _over_ui()
	edit_hold = false
	edit_press_id = ""
	if edit_press_ui:
		return
	var from := cam.project_ray_origin(screen)
	var dir := cam.project_ray_normal(screen)
	var pick: Dictionary = _pick_along(from, dir)
	if str(pick.get("kind", "")) != "shelf":
		return
	var piece: Dictionary = pick["piece"]
	if str(piece.get("area", "")) != "shop" or not piece.has("display"):
		return
	edit_hold = true
	edit_press_id = str(piece["id"])

func _edit_slide(screen: Vector2) -> void:
	if not edit_hold or edit_press_id == "":
		return
	if not edit_dragging and screen.distance_to(edit_press) < 18.0:
		return
	if not edit_dragging:
		var piece: Dictionary = session.get_piece(edit_press_id)
		if piece.is_empty():
			edit_hold = false
			return
		edit_dragging = true
		edit_drag_id = edit_press_id
		edit_drag_origin = piece["pos"]
		edit_drag_rot = int(piece["rot"])
		edit_drag_point = edit_drag_origin
		edit_drag_open = true
	var from := cam.project_ray_origin(screen)
	var dir := cam.project_ray_normal(screen)
	var hit := _ground_from(from, dir)
	edit_drag_point = hit
	edit_drag_open = session.shelf_spot_open(edit_drag_id, hit, edit_drag_rot)

func _edit_release(screen: Vector2) -> void:
	var dragged := edit_dragging
	var held := edit_press_id
	var from_ui := edit_press_ui
	var tap := screen.distance_to(edit_press) < 18.0
	var piece_id := edit_drag_id
	var point := edit_drag_point
	edit_hold = false
	edit_press_ui = false
	edit_dragging = false
	edit_drag_id = ""
	if drag_ring != null:
		drag_ring.visible = false
	if from_ui:
		return
	if dragged:
		var res: Dictionary = session.edit_place_shelf(piece_id, point)
		if bool(res.get("ok", false)):
			edit_selected = piece_id
		else:
			_drop_drag_visual(piece_id)
			hud.toast(_edit_reason(str(res.get("error", ""))))
		return
	if tap and held != "":
		edit_selected = held
	elif tap:
		edit_selected = ""

func _drop_drag_visual(id: String) -> void:
	var node := _piece_visual(id)
	if node != null:
		node.position = edit_drag_origin

func _apply_drag_visual() -> void:
	var node := _piece_visual(edit_drag_id)
	if node == null:
		return
	var at: Vector3 = session.shelf_drop_spot(edit_drag_id, edit_drag_point, edit_drag_rot)
	node.position = Vector3(at.x, 0.22, at.z)

func _pose_drag_ring() -> void:
	if drag_ring == null:
		return
	if not edit_dragging or edit_drag_id == "":
		drag_ring.visible = false
		return
	var piece: Dictionary = session.get_piece(edit_drag_id)
	if piece.is_empty():
		drag_ring.visible = false
		return
	drag_ring.visible = true
	# Floor tiles are 0.2 tall, so the outline sits on their top face.
	var at: Vector3 = session.shelf_drop_spot(edit_drag_id, edit_drag_point, edit_drag_rot)
	drag_ring.position = Vector3(at.x, 0.24, at.z)
	drag_ring.rotation.y = float(edit_drag_rot) * PI * 0.5
	_size_ring(float(piece["w"]), float(piece["d"]))
	var col := Color(1.0, 0.82, 0.15, 1.0) if edit_drag_open else Color(0.92, 0.16, 0.12, 1.0)
	for child in drag_ring.get_children():
		if child is MeshInstance3D:
			var mat := (child as MeshInstance3D).material_override as StandardMaterial3D
			if mat != null:
				mat.albedo_color = col

func _make_drag_ring() -> void:
	drag_ring = Node3D.new()
	drag_ring.name = "drag_ring"
	drag_ring.visible = false
	for i in 4:
		var edge := MeshInstance3D.new()
		edge.name = "edge_%d" % i
		var box := BoxMesh.new()
		box.size = Vector3(1, 0.08, 0.1)
		edge.mesh = box
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(1.0, 0.82, 0.15, 1.0)
		edge.material_override = mat
		edge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		drag_ring.add_child(edge)
	add_child(drag_ring)

func _size_ring(w: float, d: float) -> void:
	var edges := drag_ring.get_children()
	if edges.size() < 4:
		return
	# Drawn just inside the edge, so the outline is the shelf's real footprint.
	var thick := 0.06
	var mesh0 := (edges[0] as MeshInstance3D).mesh as BoxMesh
	var mesh1 := (edges[1] as MeshInstance3D).mesh as BoxMesh
	var mesh2 := (edges[2] as MeshInstance3D).mesh as BoxMesh
	var mesh3 := (edges[3] as MeshInstance3D).mesh as BoxMesh
	mesh0.size = Vector3(w, 0.08, thick)
	mesh1.size = Vector3(w, 0.08, thick)
	mesh2.size = Vector3(thick, 0.08, d)
	mesh3.size = Vector3(thick, 0.08, d)
	(edges[0] as MeshInstance3D).position = Vector3(0, 0, d * 0.5 - thick * 0.5)
	(edges[1] as MeshInstance3D).position = Vector3(0, 0, -d * 0.5 + thick * 0.5)
	(edges[2] as MeshInstance3D).position = Vector3(w * 0.5 - thick * 0.5, 0, 0)
	(edges[3] as MeshInstance3D).position = Vector3(-w * 0.5 + thick * 0.5, 0, 0)

func _rotate_screen() -> Vector2:
	if edit_selected == "" or cam == null:
		return Vector2(-9999, -9999)
	var piece: Dictionary = session.get_piece(edit_selected)
	if piece.is_empty():
		return Vector2(-9999, -9999)
	var at: Vector3 = piece["pos"] + Vector3(0, float(piece["h"]) + 0.55, 0)
	if cam.is_position_behind(at):
		return Vector2(-9999, -9999)
	return cam.unproject_position(at)

func _piece_visual(id: String) -> Node3D:
	var shop: Node3D = areas.get("shop", null)
	if shop == null:
		return null
	var node := shop.get_node_or_null("piece_%s" % id)
	if node is Node3D:
		return node
	return null

func _over_ui() -> bool:
	return get_viewport().gui_get_hovered_control() != null

func _typing() -> bool:
	var focus_owner := get_viewport().gui_get_focus_owner()
	return focus_owner is LineEdit or focus_owner is TextEdit

func leave_to_menu() -> void:
	Game.stop_autosave()
	queue_free()

# Open another save in place of this one, from the pause menu.
func reload_from(path: String) -> void:
	if str(Game.load_game(path)) != "ok":
		hud.toast("That save will not open.")
		return
	hud.seen_reports = session.day_reports.size()
	hud.report_panel.visible = false
	hud.spirit_later_level = int(session.shop_level)
	hud.close_menus()
	hud.close_shelf_numbers()
	hud.spirit_picker.visible = false
	hud.show_pause(false)
	stock_shelf = ""
	stock_board = -1
	piece_sig = ""
	_teleport_player()
	_place_spirit_chunks()
	face_arrival()
	Game.start_autosave()
	hud.toast("You are back at your older save.")
