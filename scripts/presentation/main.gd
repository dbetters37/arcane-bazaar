extends Node

const WorldScript = preload("res://scripts/presentation/world.gd")

var menu: Control
var picker: Control
var settings: Control
var confirm: Control
var world: Node
var continue_button: Button
var continue_note: Label

const CREAM := Color(0.95, 0.91, 0.84)
const GOLD := Color(0.93, 0.76, 0.38)

func _ready() -> void:
	_build_menu()

func _notification(what: int) -> void:
	if what != NOTIFICATION_WM_GO_BACK_REQUEST or world != null or menu == null:
		return
	for layer in [confirm, picker, settings]:
		if layer != null and layer.visible:
			layer.hide()
			return
	get_tree().quit()

func _build_menu() -> void:
	menu = Control.new()
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(menu)
	menu.add_child(_backdrop(1.0))
	if ResourceLoader.exists("res://assets/ui/title.webp"):
		var picture := TextureRect.new()
		picture.texture = load("res://assets/ui/title.webp") as Texture2D
		picture.set_anchors_preset(Control.PRESET_FULL_RECT)
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		menu.add_child(picture)
		menu.add_child(_backdrop(0.5))
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.custom_minimum_size = Vector2(440, 0)
	box.add_theme_constant_override("separation", 14)
	menu.add_child(box)
	var title := _label("Shaman Shop", 64, GOLD)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_constant_override("outline_size", 14)
	title.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.05))
	box.add_child(title)
	var sub := _label("Gather in the spirit world. Sell it in your shop.", 21, CREAM)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(sub)
	box.add_child(_gap(8))
	continue_button = _button("Continue", _continue)
	box.add_child(continue_button)
	box.add_child(_button("New game", _new_game))
	box.add_child(_button("Settings", _open_settings))
	box.add_child(_button("Quit", func() -> void: get_tree().quit()))
	continue_note = _label("", 19, Color(1.0, 0.72, 0.6))
	continue_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	continue_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	continue_note.custom_minimum_size = Vector2(440, 0)
	continue_note.hide()
	box.add_child(continue_note)
	_build_picker()
	_build_settings()
	_build_confirm()
	_refresh_menu()

func _refresh_menu() -> void:
	continue_button.visible = Game.has_save()
	continue_note.hide()

func _backdrop(alpha: float) -> ColorRect:
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.07, 0.06, alpha)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	return bg

func _gap(tall: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, tall)
	return c

func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 62)
	b.add_theme_font_size_override("font_size", 24)
	b.pressed.connect(cb)
	return b

func _build_picker() -> void:
	picker = _overlay()
	var heading := _label("Who helps you in the shop?", 30, GOLD)
	heading.position = Vector2(32, 16)
	picker.add_child(heading)
	var note := _label("Pick one spirit to start with. More join you as your shop grows.", 18, CREAM)
	note.position = Vector2(32, 58)
	picker.add_child(note)
	var back := _button("Back", func() -> void: picker.hide())
	back.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	back.offset_left = -172
	back.offset_top = 18
	back.offset_right = -32
	back.offset_bottom = 76
	picker.add_child(back)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 32
	scroll.offset_top = 98
	scroll.offset_right = -20
	scroll.offset_bottom = -12
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	picker.add_child(scroll)
	var flow := HFlowContainer.new()
	flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 14)
	flow.add_theme_constant_override("v_separation", 14)
	scroll.add_child(flow)
	for id in Game.session.spirits.keys():
		flow.add_child(SpiritCard.build(Game.session, str(id), "Choose", _start.bind(str(id))))
	picker.hide()

func _build_settings() -> void:
	settings = _overlay()
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.custom_minimum_size = Vector2(560, 0)
	box.add_theme_constant_override("separation", 14)
	settings.add_child(box)
	box.add_child(_label("Settings", 34, GOLD))
	box.add_child(SettingsRows.build())
	box.add_child(_gap(6))
	box.add_child(_button("Back", func() -> void: settings.hide()))
	settings.hide()

func _build_confirm() -> void:
	confirm = _overlay()
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	box.custom_minimum_size = Vector2(560, 0)
	box.add_theme_constant_override("separation", 16)
	confirm.add_child(box)
	box.add_child(_label("Start a new shop?", 34, GOLD))
	var note := _label("Your saved shop will be replaced by the new one.", 21, CREAM)
	box.add_child(note)
	box.add_child(_button("Start a new shop", func() -> void:
		confirm.hide()
		picker.show()
	))
	box.add_child(_button("Keep my old shop", func() -> void: confirm.hide()))
	confirm.hide()

func _overlay() -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.add_child(_backdrop(1.0))
	menu.add_child(c)
	return c

func _label(text: String, size: int = 18, color: Color = CREAM) -> Label:
	var l := Label.new()
	l.text = text
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l

func _new_game() -> void:
	if Game.has_save():
		confirm.show()
	else:
		picker.show()

func _open_settings() -> void:
	settings.show()

func _continue() -> void:
	var result := str(Game.load_game(Game.save_path))
	if result != "ok":
		continue_note.text = "This saved shop will not open. You can start a new one."
		continue_note.show()
		return
	_enter_world()

func _start(spirit_id: String) -> void:
	var result := str(Game.session.new_game(spirit_id))
	if result != "ok":
		return
	Game.apply_settings()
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
	Game.start_autosave()

func _add_world(next: Node) -> void:
	world = next
	world.tree_exited.connect(func() -> void:
		world = null
		if not is_inside_tree():
			return
		menu.show()
		picker.hide()
		_refresh_menu()
	)
	add_child(world)
