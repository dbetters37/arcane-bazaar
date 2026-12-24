class_name SpiritCard
extends RefCounted

## The card for one spirit when choosing who joins: its picture, what it is
## good for in the shop, and a button. The title screen and the game share it.

const WIDE := 232.0
const TALL := 316.0
const CREAM := Color(0.95, 0.91, 0.84)
const GOLD := Color(0.93, 0.76, 0.38)
const GREEN := Color(0.65, 0.86, 0.55)

static func portrait(spirit_id: String) -> Texture2D:
	var path := "res://assets/portraits/%s.webp" % spirit_id
	return load(path) as Texture2D if ResourceLoader.exists(path) else null

# The two shop jobs this spirit starts out best at.
static func best_at(session, spirit_id: String) -> String:
	var levels: Dictionary = session.start_levels(spirit_id)
	var names := {"charisma": "Customers"}
	var keys: Array = []
	for key in ["gathering", "chopping", "digging", "mining", "cooking", "farming", "charisma"]:
		if levels.has(key):
			keys.append(key)
	keys.sort_custom(func(a, b) -> bool: return int(levels[a]) > int(levels[b]))
	var bits: PackedStringArray = []
	for key in keys.slice(0, 2):
		bits.append("%s %d" % [names.get(key, session.skill_name(str(key))), int(levels[key])])
	return "Best: " + ", ".join(bits)

static func build(session, spirit_id: String, button_text: String, chosen: Callable) -> PanelContainer:
	var spec: Dictionary = session.spirits[spirit_id]
	var card := PanelContainer.new()
	card.name = "spirit_" + spirit_id
	card.custom_minimum_size = Vector2(WIDE, TALL)
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.17, 0.135, 0.11)
	style.border_color = Color(0.42, 0.34, 0.24)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(12)
	card.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(box)
	var face := TextureRect.new()
	face.texture = portrait(spirit_id)
	face.custom_minimum_size = Vector2(0, 112)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(face)
	box.add_child(_text(str(spec.get("name", spirit_id)), 21, CREAM))
	var about := _text(str(spec.get("shop", "")), 16, Color(0.84, 0.79, 0.72))
	about.size_flags_vertical = Control.SIZE_EXPAND_FILL
	about.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	box.add_child(about)
	box.add_child(_text(best_at(session, spirit_id), 15, GREEN))
	var choose := Button.new()
	choose.name = "choose"
	choose.text = button_text
	choose.custom_minimum_size = Vector2(0, 50)
	choose.mouse_filter = Control.MOUSE_FILTER_PASS
	choose.pressed.connect(chosen)
	box.add_child(choose)
	return card

static func _text(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(WIDE - 24.0, 0)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label
