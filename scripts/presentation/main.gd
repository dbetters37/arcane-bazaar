extends Node

const WorldScript = preload("res://scripts/presentation/world.gd")

var menu: Control
var picker: Control
var settings: Control
var world: Node

func _ready() -> void:
	_build_menu()

func _build_menu() -> void:
	menu = Control.new()
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(menu)
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.07, 0.06)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu.add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.offset_left = -220
	box.offset_top = -180
	box.offset_right = 220
	box.offset_bottom = 180
	box.add_theme_constant_override("separation", 10)
	menu.add_child(box)
	var title := Label.new()
	title.text = "Shaman Shop"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	box.add_child(title)
	var sub := Label.new()
	sub.text = "The spirit world behind the door is larger than the shop."
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	box.add_child(sub)
	box.add_child(_button("New game", _open_picker))
	var cont := _button("Continue", _continue)
	cont.disabled = not FileAccess.file_exists(Game.save_path)
	box.add_child(cont)
	box.add_child(_button("Settings", _open_settings))
	box.add_child(_button("Quit", func() -> void: get_tree().quit()))
	_build_picker()
	_build_settings()

func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 36)
	b.pressed.connect(cb)
	return b

func _build_picker() -> void:
	picker = _overlay()
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 24
	scroll.offset_top = 64
	scroll.offset_right = -24
	scroll.offset_bottom = -24
	picker.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(grid)
	var heading := Label.new()
	heading.text = "Choose the first spirit. The others wait at the sanctuary."
	heading.position = Vector2(24, 24)
	heading.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	picker.add_child(heading)
	var ids: Array = Game.session.spirits.keys()
	ids.sort()
	for id in ids:
		var defn: Dictionary = Game.session.spirits[id]
		var b := Button.new()
		b.text = "%s\n%s · %s" % [defn["name"], str(defn["element"]), str(defn["role"])]
		b.custom_minimum_size = Vector2(220, 64)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var sid := str(id)
		b.pressed.connect(func() -> void: _start(sid))
		grid.add_child(b)
	picker.hide()

func _build_settings() -> void:
	settings = _overlay()
	var box := VBoxContainer.new()
	box.position = Vector2(48, 48)
	box.custom_minimum_size = Vector2(420, 300)
	settings.add_child(box)
	box.add_child(_label("Settings"))
	var sens := HSlider.new()
	sens.min_value = 0.05
	sens.max_value = 0.6
	sens.step = 0.01
	sens.value = Game.mouse_sens
	sens.custom_minimum_size = Vector2(320, 24)
	sens.value_changed.connect(func(v: float) -> void: Game.mouse_sens = v)
	box.add_child(_label("Mouse look"))
	box.add_child(sens)
	var clock := HSlider.new()
	clock.min_value = 12
	clock.max_value = 240
	clock.step = 1
	clock.value = float(Game.session.content["economy"].get("clock_scale", 120))
	clock.custom_minimum_size = Vector2(320, 24)
	clock.value_changed.connect(func(v: float) -> void:
		Game.session.content["economy"]["clock_scale"] = v
	)
	box.add_child(_label("Clock speed (game seconds per real second)"))
	box.add_child(clock)
	var snap := CheckButton.new()
	snap.text = "Snap building to the grid"
	snap.button_pressed = true
	snap.toggled.connect(func(on: bool) -> void: Game.session.snap = on)
	box.add_child(snap)
	var full := CheckButton.new()
	full.text = "Fullscreen"
	full.toggled.connect(func(on: bool) -> void:
		Game.fullscreen = on
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED)
	)
	box.add_child(full)
	box.add_child(_button("Back", func() -> void: settings.hide()))
	settings.hide()

func _overlay() -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.07, 0.06, 0.96)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(bg)
	menu.add_child(c)
	return c

func _label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	return l

func _open_picker() -> void:
	picker.show()

func _open_settings() -> void:
	settings.show()

func _continue() -> void:
	var result := str(Game.session.load_from(Game.save_path))
	if result != "ok":
		return
	_enter_world()

func _start(spirit_id: String) -> void:
	var result := str(Game.session.new_game(spirit_id))
	if result != "ok":
		return
	_enter_world()

# A loading screen covers starting or continuing a game. The shop's models
# load on background threads behind it with a progress bar, then the world is
# built while it is still up, and it lifts once the first frames have drawn.
var loading: CanvasLayer
var loading_bar: ProgressBar
var loading_text: Label

func _show_loading(text: String) -> void:
	if loading == null:
		loading = CanvasLayer.new()
		loading.layer = 100
		add_child(loading)
		var bg := ColorRect.new()
		bg.color = Color(0.08, 0.07, 0.06)
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.mouse_filter = Control.MOUSE_FILTER_STOP
		loading.add_child(bg)
		var box := VBoxContainer.new()
		box.set_anchors_preset(Control.PRESET_CENTER)
		box.offset_left = -260
		box.offset_right = 260
		box.offset_top = -60
		box.offset_bottom = 60
		box.add_theme_constant_override("separation", 14)
		loading.add_child(box)
		loading_text = Label.new()
		loading_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		loading_text.add_theme_font_size_override("font_size", 26)
		loading_text.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
		box.add_child(loading_text)
		loading_bar = ProgressBar.new()
		loading_bar.custom_minimum_size = Vector2(520, 26)
		loading_bar.show_percentage = false
		box.add_child(loading_bar)
	loading_text.text = text
	loading_bar.value = 0.0
	loading.visible = true

func _enter_world() -> void:
	if world != null:
		world.queue_free()
	_show_loading("Opening the shop…")
	menu.hide()
	var next = WorldScript.new()
	var paths: Array = next.preload_paths()
	var pending: Array = []
	for path in paths:
		if ResourceLoader.load_threaded_request(str(path), "PackedScene") == OK:
			pending.append(str(path))
	# Held until the world is built, so the loaded models stay cached.
	var held: Array = []
	var total := maxi(1, pending.size())
	while not pending.is_empty():
		for path in pending.duplicate():
			var state := ResourceLoader.load_threaded_get_status(path)
			if state != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				if state == ResourceLoader.THREAD_LOAD_LOADED:
					held.append(ResourceLoader.load_threaded_get(path))
				pending.erase(path)
		loading_bar.value = 85.0 * float(total - pending.size()) / float(total)
		await get_tree().process_frame
	loading_text.text = "Setting out the shelves…"
	loading_bar.value = 90.0
	await get_tree().process_frame
	await get_tree().process_frame
	_add_world(next)
	for _i in 4:
		await get_tree().process_frame
	loading_bar.value = 100.0
	held.clear()
	loading.visible = false

func _add_world(next: Node) -> void:
	world = next
	world.tree_exited.connect(func() -> void:
		world = null
		menu.show()
		picker.hide()
	)
	add_child(world)
