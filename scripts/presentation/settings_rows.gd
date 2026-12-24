class_name SettingsRows
extends RefCounted

## The settings themselves, shown on the title screen and in the pause menu.
## Every change is kept for next time.

static func build() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	box.add_child(_caption("How fast the camera turns when you drag"))
	var turn := HSlider.new()
	turn.name = "turn_speed"
	turn.min_value = 0.05
	turn.max_value = 0.6
	turn.step = 0.01
	turn.value = Game.mouse_sens
	turn.custom_minimum_size = Vector2(420, 44)
	turn.value_changed.connect(func(v: float) -> void:
		Game.mouse_sens = v
		Game.save_settings()
	)
	box.add_child(turn)
	box.add_child(_caption("How long a shop day lasts"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	box.add_child(row)
	var group := ButtonGroup.new()
	for pair in [["long", "13 minutes"], ["normal", "6 minutes"], ["short", "4 minutes"]]:
		var b := Button.new()
		b.text = str(pair[1])
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = Game.day_speed == str(pair[0])
		b.custom_minimum_size = Vector2(0, 52)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var speed := str(pair[0])
		b.pressed.connect(func() -> void:
			Game.day_speed = speed
			Game.save_settings()
		)
		row.add_child(b)
	return box

static func _caption(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	return l
