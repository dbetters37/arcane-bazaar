extends Node

var session

func _session_script() -> GDScript:
	return load("res://scripts/sim/session.gd") as GDScript
var mouse_sens := 0.22
var fullscreen := false
var save_path := "user://shaman_shop_save.json"
var touch := {}
var touch_edge := {}

func _ready() -> void:
	process_priority = 100
	session = _session_script().new()
	_bind_actions()

func _process(_delta: float) -> void:
	touch_edge.clear()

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
