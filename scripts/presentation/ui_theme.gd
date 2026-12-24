class_name UiTheme
extends RefCounted

## One warm look for every button, slider and list, with text and touch
## targets big enough for a phone.

static func build() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 17
	var wood := Color(0.24, 0.185, 0.14, 0.96)
	var edge := Color(0.5, 0.39, 0.25)
	for kind in ["Button", "OptionButton"]:
		theme.set_stylebox("normal", kind, _box(wood, edge))
		theme.set_stylebox("hover", kind, _box(Color(0.3, 0.23, 0.17, 0.98), Color(0.66, 0.52, 0.32)))
		theme.set_stylebox("pressed", kind, _box(Color(0.47, 0.35, 0.17), Color(0.93, 0.76, 0.38)))
		theme.set_stylebox("hover_pressed", kind, _box(Color(0.47, 0.35, 0.17), Color(0.93, 0.76, 0.38)))
		theme.set_stylebox("disabled", kind, _box(Color(0.17, 0.145, 0.125, 0.85), Color(0.3, 0.26, 0.22)))
		theme.set_stylebox("focus", kind, StyleBoxEmpty.new())
		theme.set_color("font_color", kind, Color(0.96, 0.92, 0.85))
		theme.set_color("font_hover_color", kind, Color(1.0, 0.97, 0.9))
		theme.set_color("font_pressed_color", kind, Color(1.0, 0.95, 0.8))
		theme.set_color("font_focus_color", kind, Color(0.96, 0.92, 0.85))
		theme.set_color("font_disabled_color", kind, Color(0.58, 0.54, 0.49))
	var grab := StyleBoxFlat.new()
	grab.bg_color = Color(0.72, 0.58, 0.36, 0.85)
	grab.set_corner_radius_all(6)
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.2, 0.165, 0.14, 0.6)
	track.set_corner_radius_all(6)
	track.set_content_margin_all(6)
	for kind in ["VScrollBar", "HScrollBar"]:
		theme.set_stylebox("scroll", kind, track)
		for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
			theme.set_stylebox(state, kind, grab)
	return theme

static func _box(fill: Color, line: Color) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = line
	box.set_border_width_all(2)
	box.set_corner_radius_all(8)
	box.content_margin_left = 12
	box.content_margin_right = 12
	box.content_margin_top = 6
	box.content_margin_bottom = 6
	return box
