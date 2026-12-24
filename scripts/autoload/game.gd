extends Node

var session

func _session_script() -> GDScript:
	return load("res://scripts/sim/session.gd") as GDScript
var mouse_sens := 0.22
var save_path := "user://shaman_shop_save.json"
var touch := {}
var touch_edge := {}

# Saving happens by itself while a shop is open: every AUTOSAVE_EVERY seconds,
# a few seconds after anything important changes, and at once when the app goes
# to the background or closes. Turned on by main.gd when a game starts.
const AUTOSAVE_EVERY := 45.0
const AUTOSAVE_SOON := 3.0
const SETTINGS_PATH := "user://settings.cfg"
const DAY_SPEEDS := {"long": 60.0, "normal": 120.0, "short": 200.0}
var playing := false
var save_in := AUTOSAVE_EVERY
var save_sig := ""
var save_task := -1
var last_save_ok := true
var day_speed := "normal"

func _ready() -> void:
	process_priority = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	# The phone's Back button closes menus instead of closing the game.
	get_tree().quit_on_go_back = false
	# Goes into the default look, so every screen picks it up wherever it hangs.
	ThemeDB.get_default_theme().merge_with(UiTheme.build())
	add_child(FingerScroll.new())
	session = _session_script().new()
	load_settings()
	_bind_actions()

func _process(delta: float) -> void:
	touch_edge.clear()
	_tick_autosave(delta)

func _notification(what: int) -> void:
	# Android gives a paused app no promise that it will come back.
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_EXIT_TREE:
		save_now()

# --- saving ----------------------------------------------------------------

func start_autosave() -> void:
	playing = true
	save_in = AUTOSAVE_SOON
	save_sig = _save_signature()

func stop_autosave() -> void:
	save_now()
	playing = false

# A fight is not part of a save and an edit is not finished yet, so both wait.
func can_save() -> bool:
	return playing and session != null and session.started and session.combat.is_empty() and not session.edit_active

func save_now() -> bool:
	if not can_save():
		return false
	_finish_save_task()
	last_save_ok = session.save_to(save_path)
	save_in = AUTOSAVE_EVERY
	return last_save_ok

func has_save() -> bool:
	return FileAccess.file_exists(save_path) or FileAccess.file_exists(save_path + ".bak")

# The copy the player keeps by pressing Save. Autosave never writes over it.
func kept_path() -> String:
	return save_path.get_basename() + "_kept.json"

func keep_save() -> bool:
	if not save_now():
		return false
	return session.save_to(kept_path())

func kept_day() -> int:
	if not FileAccess.file_exists(kept_path()):
		return -1
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(kept_path()))
	return int(parsed.get("day_number", 0)) if parsed is Dictionary else -1

func load_game(path: String) -> String:
	_finish_save_task()
	var result := str(session.load_from(path))
	if result == "ok":
		apply_settings()
	return result

func _save_signature() -> String:
	return "%s|%s|%d|%d|%d|%d|%s|%d|%s" % [session.day_running, session.view_area, session.day_number, session.shop_level, session.owned.size(), session.pieces.size(), str(session.research_active.get("id", "")), session.research_done.size(), str(session.guide.get("step", ""))]

func _tick_autosave(delta: float) -> void:
	if save_task >= 0 and WorkerThreadPool.is_task_completed(save_task):
		_finish_save_task()
	if not playing:
		return
	var sig := _save_signature()
	if sig != save_sig:
		save_sig = sig
		save_in = minf(save_in, AUTOSAVE_SOON)
	save_in -= delta
	# Goods in the air land first, so a save never makes them jump.
	if save_in > 0.0 or save_task >= 0 or not can_save() or not session.air_stock.is_empty():
		return
	save_in = AUTOSAVE_EVERY
	# The snapshot is quick; turning it into text and writing it is the slow part.
	save_task = WorkerThreadPool.add_task(_write_snapshot.bind(save_path, session.to_dict()))

func _write_snapshot(path: String, data: Dictionary) -> void:
	last_save_ok = _session_script().write_save(path, data)

func _finish_save_task() -> void:
	if save_task >= 0:
		WorkerThreadPool.wait_for_task_completion(save_task)
		save_task = -1

# --- settings --------------------------------------------------------------

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		mouse_sens = clampf(float(cfg.get_value("play", "turn_speed", mouse_sens)), 0.05, 0.6)
		day_speed = str(cfg.get_value("play", "day_speed", day_speed))
	if not DAY_SPEEDS.has(day_speed):
		day_speed = "normal"
	apply_settings()

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("play", "turn_speed", mouse_sens)
	cfg.set_value("play", "day_speed", day_speed)
	cfg.save(SETTINGS_PATH)
	apply_settings()

# Loading a game reads the game's numbers afresh, so this runs after every load.
func apply_settings() -> void:
	session.content["economy"]["clock_scale"] = float(DAY_SPEEDS[day_speed])

func set_touch(action: String, down: bool) -> void:
	var was := bool(touch.get(action, false))
	touch[action] = down
	if down and not was:
		touch_edge[action] = true

# How far the on-screen stick is pushed, 0 to 1, in any direction: a light
# push walks, a full push runs.
var stick := Vector2.ZERO

func set_stick(dir: Vector2) -> void:
	stick = dir
	if stick.length() > 1.0:
		stick = stick.normalized()
	touch["move_forward"] = stick.y < -0.28
	touch["move_back"] = stick.y > 0.28
	touch["move_left"] = stick.x < -0.28
	touch["move_right"] = stick.x > 0.28

func touch_down(action: String) -> bool:
	return bool(touch.get(action, false))

func _bind_actions() -> void:
	_key("move_forward", KEY_W)
	_key("move_back", KEY_S)
	_key("move_left", KEY_A)
	_key("move_right", KEY_D)
	_key("jump", KEY_SPACE)
	_key("interact", KEY_E)
	_key("camera", KEY_V)
	_key("ledger", KEY_TAB)
	_key("dodge", KEY_Q)
	_key("ability_1", KEY_1)
	_key("ability_2", KEY_2)
	_key("ability_3", KEY_3)
	_key("switch_spirit", KEY_F)
	_key("pause", KEY_ESCAPE)
	_key("undo", KEY_Z, true)
	_key("redo", KEY_Y, true)
	_key("copy_layout", KEY_C, true)
	_key("paste_layout", KEY_V, true)
	_key("snap_toggle", KEY_G)
	_key("rotate_piece", KEY_R)
	_key("delete_piece", KEY_X)
	_key("routes", KEY_T)
	_key("perf", KEY_F3)
	_key("map", KEY_M)
	if not OS.has_feature("mobile"):
		_mouse("attack", MOUSE_BUTTON_LEFT)
	_mouse("look", MOUSE_BUTTON_RIGHT)
	_mouse("camera_drag", MOUSE_BUTTON_MIDDLE)

func _key(action: String, code: Key, ctrl: bool = false) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.ctrl_pressed = ctrl
	if not _has_key(action, code, ctrl):
		InputMap.action_add_event(action, ev)

func _has_key(action: String, code: Key, ctrl: bool) -> bool:
	for ev in InputMap.action_get_events(action):
		if ev is InputEventKey and ev.keycode == code and ev.ctrl_pressed == ctrl:
			return true
	return false

func _mouse(action: String, button: MouseButton) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for ev in InputMap.action_get_events(action):
		if ev is InputEventMouseButton and ev.button_index == button:
			return
	var mb := InputEventMouseButton.new()
	mb.button_index = button
	InputMap.action_add_event(action, mb)

func down(action: String) -> bool:
	return Input.is_action_pressed(action) or touch_down(action)

func just(action: String) -> bool:
	return Input.is_action_just_pressed(action) or bool(touch_edge.get(action, false))
