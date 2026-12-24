extends CanvasLayer

var world
var session
var bar: Label
var alerts: Label
var alerts_box: PanelContainer
var toast_label: Label
const TOAST_SECONDS := 4.0
const COMBAT_BOX_WIDE := 360.0
var toast_left := 0.0
# Panels start under the top row and run to the bottom of the screen; the
# buttons at the lower right step aside while one is open.
const PANEL_TOP := 116.0
const PANEL_BOTTOM := -12.0
const CREAM := Color(0.95, 0.91, 0.84)
const GOLD := Color(0.93, 0.76, 0.38)
const GREEN := Color(0.65, 0.86, 0.55)
var light_button: Button
var walk_pad: Control
var fight_pad: Control
var move_buttons: Array = []
var switch_button: Button
var use_label: Label
var carry_label: Label
var guide_card: PanelContainer
var guide_title: Label
var guide_text: Label
var guide_arrow: GuideArrow
var ending_panel: PanelContainer
var fight_result_up := false
var top_row: HBoxContainer
var menu_button: Button
var pause_box: VBoxContainer
var fight_party: Array = []
var news_sig := ""
var news_left := 0.0
var page_wait := 0.0
var page_sig := ""
var notebook: Panel
var pages := {}
var page_box: VBoxContainer
var build_rail: VBoxContainer
var build_scroll: ScrollContainer
var pause_panel: Panel
var map_panel: Panel
var combat_box: VBoxContainer
var touch_row: HBoxContainer
var purify_button: Button
var current_page := "overview"
var build_sig := ""
var map_dirty := true
var clock_label: Label
var catalog: Panel
var catalog_grid: GridContainer
var catalog_sig := ""
var catalog_tab := "restock"
var catalog_blurb: Label
var catalog_tab_buttons := {}
var report_panel: Panel
var seen_reports := 0
var edit_button: Button
var rotate_button: Button
var edit_confirm: Panel
var leave_button: Button
var camera_button: Button
var shelf_numbers: Control
var shelf_number_id := ""
var shelf_number_sig := ""
# The card that opens when you tap a shelf's number with empty hands: what is
# on that shelf, what it costs to order and sells for, and its price to change.
var shelf_info: PanelContainer
var shelf_info_board := -1
var shelf_info_sig := ""
var shelf_rows: Array = []
var counter_card: PanelContainer
var counter_label: Label
var company_card: PanelContainer
var company_label: Label
var company_follow: Button
var spirit_picker: Panel
var spirit_grid: HFlowContainer
var spirit_title: Label
var spirit_blurb: Label
var spirit_sig := ""
var spirit_later_level := -1
var spirit_button: Button
var storage_panel: Panel
var storage_box: VBoxContainer
var storage_head: VBoxContainer
var storage_id := ""
var storage_sig := ""
var gather_panel: Panel
var gather_grid: GridContainer
var gather_sig := ""
var board_panel: Panel
var board_box: VBoxContainer
var board_sig := ""
var board_time_sig := ""
var board_scroll_keep := -1
var board_scroll_hold := 0
var board_focus := ""
var board_button: Button
var board_badge_panel: Panel
var board_badge: Label
var gather_pick := {}
var gather_keep := {}
var gather_status := {}
var gather_needs := {}
var profile_panel: Panel
var profile_box: VBoxContainer
var profile_id := ""
var profile_sig := ""
var profile_live := {}
var job_menu_open := false
var job_icons = preload("res://scripts/presentation/job_icons.gd").new()
var stove_panel: Panel
var stove_box: VBoxContainer
var stove_id := ""
var stove_sig := ""
var stove_status: Label
var stove_rows := {}
var craft_panel: Panel
var craft_box: VBoxContainer
var craft_id := ""
var craft_sig := ""
var craft_status: Label
var craft_rows := {}
var stove_make: Dictionary = {}
var craft_make: Dictionary = {}
var farm_panel: Panel
var farm_box: VBoxContainer
var farm_id := ""
var farm_sig := ""
var farm_status: Label
# Sits under every HUD control while a menu is open, so a click on the world closes it.
var menu_scrim: Control
var scrim_grace := 0

const PERK_WORDS := {
	"shop_charm": "Charms customers",
	"shop_speed": "Faster checkout",
	"haul_speed": "Faster hauling",
	"forge_speed": "Faster forging",
	"craft_quality": "Better crafts",
	"alchemy_speed": "Faster potions",
	"herb_speed": "Faster herb picking",
	"mine_speed": "Faster mining",
	"harvest_speed": "Faster harvesting",
	"research_speed": "Faster research",
	"refund_chance": "Saves materials",
	"combat_damage": "Hits harder",
}

func setup(owner) -> void:
	world = owner
	session = world.session
	layer = 10
	# A shop that is opened again does not go over yesterday's summary, and a
	# spirit still waiting to be picked waits on its button.
	seen_reports = session.day_reports.size()
	spirit_later_level = int(session.shop_level) if session.grants_pending > 0 else -1
	_guide_marker()
	_bar()
	_clock()
	_side_buttons()
	_leave_button()
	_guide_box()
	_alerts()
	_notebook()
	_catalog()
	_day_report()
	_build_rail()
	_pause()
	_map()
	_combat()
	_touch()
	_edit_ui()
	_shelf_numbers()
	_counter_card()
	_company_card()
	_spirit_picker()
	_storage_panel()
	_gather_panel()
	_board_panel()
	_stove_panel()
	_craft_panel()
	_farm_panel()
	_profile_panel()
	_ending()
	_menu_scrim()
	toast_label = Label.new()
	toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_label.add_theme_color_override("font_color", Color(0.98, 0.86, 0.55))
	toast_label.add_theme_font_size_override("font_size", 20)
	var toast_style := StyleBoxFlat.new()
	toast_style.bg_color = Color(0.11, 0.09, 0.08, 0.88)
	toast_style.set_corner_radius_all(6)
	toast_style.content_margin_left = 10
	toast_style.content_margin_right = 10
	toast_style.content_margin_top = 4
	toast_style.content_margin_bottom = 4
	toast_label.add_theme_stylebox_override("normal", toast_style)
	toast_label.visible = false
	add_child(toast_label)

func _bar() -> void:
	var panel := Panel.new()
	panel.position = Vector2(8, 8)
	panel.size = Vector2(620, 42)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dark_panel(panel)
	add_child(panel)
	bar = Label.new()
	bar.position = Vector2(20, 8)
	bar.size = Vector2(600, 42)
	bar.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_font_size_override("font_size", 20)
	bar.add_theme_color_override("font_color", CREAM)
	add_child(bar)
	var row := HBoxContainer.new()
	top_row = row
	row.name = "TopRow"
	row.position = Vector2(8, 58)
	row.add_theme_constant_override("separation", 6)
	add_child(row)
	row.add_child(_top("Order", func() -> void: _toggle_catalog()))
	row.add_child(_top("Gather", func() -> void: toggle_gather()))
	row.add_child(_top("Kitchen", func() -> void: toggle_kitchen()))
	row.add_child(_top("Craft", func() -> void: toggle_craft()))
	row.add_child(_top("Spirits", func() -> void: toggle_profiles()))
	row.add_child(_top("Ledger", func() -> void: _toggle_book()))
	board_button = _top("Board", func() -> void: toggle_board())
	board_button.clip_contents = false
	row.add_child(board_button)
	board_badge_panel = Panel.new()
	board_badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_badge_panel.position = Vector2(66, -8)
	board_badge_panel.size = Vector2(24, 24)
	board_badge_panel.visible = false
	board_badge_panel.z_index = 2
	var badge_style := StyleBoxFlat.new()
	badge_style.bg_color = Color(0.75, 0.16, 0.14)
	badge_style.set_corner_radius_all(12)
	board_badge_panel.add_theme_stylebox_override("panel", badge_style)
	board_button.add_child(board_badge_panel)
	board_badge = Label.new()
	board_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_badge.set_anchors_preset(Control.PRESET_FULL_RECT)
	board_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	board_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	board_badge.add_theme_font_size_override("font_size", 15)
	board_badge.add_theme_color_override("font_color", Color.WHITE)
	board_badge_panel.add_child(board_badge)
	row.add_child(_top("Map", func() -> void: toggle_map()))
	edit_button = _top("Edit", func() -> void: world.toggle_edit())
	row.add_child(edit_button)
	menu_button = _top("Menu", func() -> void: show_pause(true))
	row.add_child(menu_button)

func _top(text: String, cb: Callable) -> Button:
	var b := _small(text, cb)
	b.custom_minimum_size = Vector2(84, 50)
	return b

func _dark_plate() -> StyleBoxFlat:
	var plate := StyleBoxFlat.new()
	plate.bg_color = Color(0.09, 0.07, 0.06, 0.88)
	plate.set_corner_radius_all(8)
	return plate

func _clock() -> void:
	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -196
	panel.offset_top = 8
	panel.offset_right = -8
	panel.offset_bottom = 92
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _dark_plate())
	add_child(panel)
	clock_label = Label.new()
	clock_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	clock_label.offset_left = -188
	clock_label.offset_top = 12
	clock_label.offset_right = -16
	clock_label.offset_bottom = 88
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	clock_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	clock_label.add_theme_font_size_override("font_size", 19)
	clock_label.add_theme_constant_override("line_spacing", -3)
	clock_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	clock_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(clock_label)
	camera_button = Button.new()
	camera_button.name = "CameraSwitch"
	camera_button.tooltip_text = "Switch camera view"
	camera_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	camera_button.offset_left = -284
	camera_button.offset_top = 8
	camera_button.offset_right = -204
	camera_button.offset_bottom = 92
	camera_button.pressed.connect(func() -> void:
		session.camera_mode = "iso" if session.camera_mode == "third" else "third"
	)
	var icon := CameraSwapIcon.new()
	icon.set_anchors_preset(Control.PRESET_FULL_RECT)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camera_button.add_child(icon)
	add_child(camera_button)

# Leave sits above Level while the shaman is anywhere in the spirit world,
# however far from the door, and goes straight back to the shop.
func _leave_button() -> void:
	leave_button = _side_button("Leave", 0, func() -> void: world.leave_spirit_world())
	leave_button.name = "LeaveButton"

# A column down the right edge for the one or two things that matter here:
# Leave in the spirit world, the light by the switch, a spirit to pick.
func _side_button(text: String, place: int, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	b.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	b.offset_left = -196
	b.offset_top = -6 + 74 * place
	b.offset_right = -16
	b.offset_bottom = 58 + 74 * place
	b.custom_minimum_size = Vector2(180, 64)
	b.add_theme_font_size_override("font_size", 20)
	b.visible = false
	b.pressed.connect(cb)
	add_child(b)
	return b

func _side_buttons() -> void:
	light_button = _side_button("Turn light on", 0, func() -> void: world._toggle_light())
	light_button.name = "LightButton"
	spirit_button = _side_button("Pick a spirit", 1, open_spirit_picker)
	spirit_button.modulate = Color(1.0, 0.86, 0.5)

func _storage_panel() -> void:
	storage_panel = Panel.new()
	storage_panel.set_anchors_preset(Control.PRESET_CENTER)
	storage_panel.offset_left = -390
	storage_panel.offset_top = -255
	storage_panel.offset_right = 390
	storage_panel.offset_bottom = 255
	storage_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.09, 0.08, 1)
	style.border_color = Color(0.42, 0.34, 0.26)
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	storage_panel.add_theme_stylebox_override("panel", style)
	add_child(storage_panel)
	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 18
	root.offset_top = 14
	root.offset_right = -18
	root.offset_bottom = -14
	root.add_theme_constant_override("separation", 10)
	storage_panel.add_child(root)
	storage_head = VBoxContainer.new()
	storage_head.add_theme_constant_override("separation", 8)
	root.add_child(storage_head)
	var scroll := ScrollContainer.new()
	scroll.name = "chest_scroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	storage_box = VBoxContainer.new()
	storage_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	storage_box.add_theme_constant_override("separation", 8)
	scroll.add_child(storage_box)

func open_storage(piece_id: String) -> void:
	close_shelf_numbers()
	close_farm()
	map_panel.visible = false
	storage_id = piece_id
	storage_sig = ""
	storage_panel.visible = true
	refresh_storage()

func close_storage() -> void:
	storage_id = ""
	storage_panel.visible = false

const CHEST_GROUPS := ["gathering", "climbing", "chopping", "digging", "mining", "farming", "other"]
const CHEST_GROUP_COLORS := {
	"gathering": Color(0.55, 0.78, 0.45),
	"climbing": Color(0.45, 0.75, 0.72),
	"chopping": Color(0.78, 0.58, 0.38),
	"digging": Color(0.85, 0.68, 0.36),
	"mining": Color(0.62, 0.68, 0.82),
	"farming": Color(0.86, 0.82, 0.42),
	"other": Color(0.7, 0.66, 0.6),
}

func refresh_storage() -> void:
	if storage_panel == null or not storage_panel.visible:
		return
	var chest: Dictionary = session.get_piece(storage_id)
	if chest.is_empty() or str(chest.get("area", "")) != str(session.view_area) or world.player == null or world.player.global_position.distance_to(chest["pos"]) > 5.5:
		close_storage()
		return
	var rows: Array = session.storage_rows(storage_id)
	var fill: Vector2i = session.storage_fill(storage_id)
	var sig := "%s|%s|%s" % [storage_id, session.carried_box, str(rows)]
	if sig == storage_sig:
		return
	storage_sig = sig
	for holder in [storage_head, storage_box]:
		for child in holder.get_children():
			holder.remove_child(child)
			child.queue_free()
	_chest_header(chest, fill)
	var held: Dictionary = session.get_delivery(session.carried_box) if session.carried_box != "" else {}
	if str(held.get("kind", "")) == "stock":
		var put := _small("Put %s, %s, in the chest" % [str(held.get("name", "box")), session.box_mark(held)], func() -> void: world.use_storage(session.get_piece(storage_id)))
		put.custom_minimum_size = Vector2(0, 46)
		var gold := StyleBoxFlat.new()
		gold.bg_color = Color(0.36, 0.27, 0.12)
		gold.border_color = Color(0.93, 0.76, 0.38)
		gold.set_border_width_all(2)
		gold.set_corner_radius_all(6)
		var gold_hover := gold.duplicate() as StyleBoxFlat
		gold_hover.bg_color = Color(0.45, 0.34, 0.15)
		put.add_theme_stylebox_override("normal", gold)
		put.add_theme_stylebox_override("hover", gold_hover)
		put.add_theme_stylebox_override("pressed", gold_hover)
		put.add_theme_color_override("font_color", Color(0.98, 0.9, 0.66))
		storage_head.add_child(put)
	elif session.carried_box != "":
		storage_head.add_child(_chest_note("Set down the box you are carrying to take something out."))
	if rows.is_empty():
		var empty := _chest_note("The chest is empty. Carry a box of goods here and tap the chest to store it, or send a spirit out from Gather to bring ingredients back.")
		empty.custom_minimum_size = Vector2(700, 0)
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		storage_box.add_child(empty)
		return
	var goods: Array = []
	var groups := {}
	for row in rows:
		if bool(row["boxable"]):
			goods.append(row)
			continue
		var group := _chest_group(str(row["item"]))
		if not groups.has(group):
			groups[group] = []
		groups[group].append(row)
	if not goods.is_empty():
		storage_box.add_child(_chest_section("Shop goods", goods, Color(0.93, 0.76, 0.38), "Take a box carries up to %d to a shelf." % session.BOX_LIMIT))
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 10)
		flow.add_theme_constant_override("v_separation", 10)
		for row in goods:
			flow.add_child(_chest_good_card(row))
		storage_box.add_child(flow)
	for group in CHEST_GROUPS:
		if not groups.has(group):
			continue
		var list: Array = groups[group]
		var title := "Other" if group == "other" else "%s ingredients" % session.skill_name(str(group))
		storage_box.add_child(_chest_section(title, list, CHEST_GROUP_COLORS[group], "Take 1 is for the ring of stones."))
		var chips := HFlowContainer.new()
		chips.add_theme_constant_override("h_separation", 8)
		chips.add_theme_constant_override("v_separation", 8)
		for row in list:
			chips.add_child(_chest_chip(row, CHEST_GROUP_COLORS[group]))
		storage_box.add_child(chips)

func _chest_group(item: String) -> String:
	var spec: Dictionary = session.content["items"].get(item, {})
	if str(spec.get("cat", "")) == "material":
		return "other"
	var skill: String = session.skill_for_item(item)
	return skill if CHEST_GROUPS.has(skill) else "other"

func _chest_header(chest: Dictionary, fill: Vector2i) -> void:
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	var title := Label.new()
	title.text = str(chest.get("name", "Storage"))
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	head.add_child(title)
	var where := Label.new()
	where.text = "Shop chest" if str(chest.get("area", "")) == "shop" else _area_name(str(chest.get("area", "")))
	where.add_theme_color_override("font_color", Color(0.7, 0.66, 0.6))
	where.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	where.size_flags_vertical = Control.SIZE_SHRINK_END
	head.add_child(where)
	var close := _small("Close", close_storage)
	close.custom_minimum_size = Vector2(96, 40)
	head.add_child(close)
	storage_head.add_child(head)
	var bar_row := HBoxContainer.new()
	bar_row.add_theme_constant_override("separation", 12)
	var bar := ProgressBar.new()
	bar.max_value = maxi(1, fill.y)
	bar.value = fill.x
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 14)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.22, 0.18, 0.15)
	back.set_corner_radius_all(7)
	var front := StyleBoxFlat.new()
	var full := float(fill.x) / float(maxi(1, fill.y))
	front.bg_color = Color(0.9, 0.42, 0.3) if full >= 0.9 else Color(0.93, 0.76, 0.38)
	front.set_corner_radius_all(7)
	bar.add_theme_stylebox_override("background", back)
	bar.add_theme_stylebox_override("fill", front)
	bar_row.add_child(bar)
	var count := Label.new()
	count.text = "%d / %d items" % [fill.x, fill.y]
	count.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	bar_row.add_child(count)
	storage_head.add_child(bar_row)

func _chest_note(text: String) -> Label:
	var note := _line(text)
	note.add_theme_color_override("font_color", Color(0.78, 0.74, 0.68))
	return note

func _chest_section(title: String, rows: Array, accent: Color, hint: String) -> HBoxContainer:
	var total := 0
	for row in rows:
		total += int(row["qty"])
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	var name_label := Label.new()
	name_label.text = "%s  ·  %d" % [title, total]
	name_label.add_theme_font_size_override("font_size", 17)
	name_label.add_theme_color_override("font_color", accent)
	line.add_child(name_label)
	var about := Label.new()
	about.text = hint
	about.add_theme_font_size_override("font_size", 15)
	about.add_theme_color_override("font_color", Color(0.62, 0.58, 0.53))
	about.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(about)
	return line

func _chest_good_card(row: Dictionary) -> Panel:
	var card := _order_card()
	card.custom_minimum_size = Vector2(136, 236)
	var box := VBoxContainer.new()
	box.position = Vector2(7, 6)
	box.custom_minimum_size = Vector2(122, 224)
	box.add_theme_constant_override("separation", 3)
	card.add_child(box)
	var frame := _thumb_frame(world.good_thumb(str(row["item"])))
	frame.custom_minimum_size = Vector2(122, 74)
	(frame.get_child(0) as Control).custom_minimum_size = Vector2(122, 74)
	box.add_child(frame)
	var name_label := Label.new()
	name_label.text = str(row["name"])
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.tooltip_text = str(row["name"])
	name_label.add_theme_font_size_override("font_size", 15)
	name_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	box.add_child(name_label)
	var qty := Label.new()
	qty.text = "×%d" % int(row["qty"])
	qty.add_theme_font_size_override("font_size", 20)
	qty.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	box.add_child(qty)
	var take := _small("Take a box", _take_from_chest.bind(str(row["item"])))
	take.custom_minimum_size = Vector2(122, 40)
	take.disabled = session.carried_box != ""
	take.tooltip_text = "Carry %d to a shelf." % mini(int(row["qty"]), session.BOX_LIMIT)
	box.add_child(take)
	var one := _small("Take 1", _take_one_from_chest.bind(str(row["item"])))
	one.custom_minimum_size = Vector2(122, 36)
	one.disabled = session.carried_box != ""
	one.tooltip_text = "Carry just one, for the ring of stones."
	box.add_child(one)
	return card

func _chest_chip(row: Dictionary, accent: Color) -> PanelContainer:
	var chip := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.19, 0.16, 0.14)
	style.border_color = accent
	style.border_width_left = 4
	style.set_corner_radius_all(6)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	chip.add_theme_stylebox_override("panel", style)
	chip.custom_minimum_size = Vector2(248, 0)
	var line := HBoxContainer.new()
	line.add_theme_constant_override("separation", 10)
	chip.add_child(line)
	var name_label := Label.new()
	name_label.text = str(row["name"])
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	line.add_child(name_label)
	var qty := Label.new()
	qty.text = str(int(row["qty"]))
	qty.add_theme_font_size_override("font_size", 18)
	qty.add_theme_color_override("font_color", accent)
	line.add_child(qty)
	var take := _small("Take 1", _take_one_from_chest.bind(str(row["item"])))
	take.custom_minimum_size = Vector2(72, 36)
	take.disabled = session.carried_box != ""
	line.add_child(take)
	return chip

func _take_from_chest(item: String) -> void:
	var res: Dictionary = session.take_from_storage(storage_id, item)
	if bool(res.get("ok", false)):
		var spec: Dictionary = session.content["items"].get(item, {})
		toast("Carrying %d %s from the chest. Tap a shelf, then a number." % [int(res["qty"]), str(spec.get("name", item))])
		world.build_mode = false
	else:
		toast(str(res.get("error", "Nothing to take.")))
	storage_sig = ""
	refresh_storage()

func _take_one_from_chest(item: String) -> void:
	var res: Dictionary = session.take_one_from_storage(storage_id, item)
	if bool(res.get("ok", false)):
		var spec: Dictionary = session.content["items"].get(item, {})
		toast("Carrying 1 %s." % str(spec.get("name", item)))
		world.build_mode = false
	else:
		toast(str(res.get("error", "Nothing to take.")))
	storage_sig = ""
	refresh_storage()

func _gather_panel() -> void:
	gather_panel = Panel.new()
	gather_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	gather_panel.offset_left = 24 + MoveStick.WIDE + 16
	gather_panel.offset_top = PANEL_TOP
	gather_panel.offset_right = -16
	gather_panel.offset_bottom = PANEL_BOTTOM
	gather_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.09, 0.08, 1)
	style.set_corner_radius_all(8)
	gather_panel.add_theme_stylebox_override("panel", style)
	add_child(gather_panel)
	var title := Label.new()
	title.text = "Gather"
	title.position = Vector2(16, 8)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	gather_panel.add_child(title)
	var blurb := Label.new()
	blurb.text = "Choose what a spirit brings, then press Send. They put it in your shop chest."
	blurb.position = Vector2(16, 44)
	blurb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	blurb.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	gather_panel.add_child(blurb)
	var close := _small("Close", func() -> void: gather_panel.visible = false)
	close.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	close.offset_left = -108
	close.offset_top = 12
	close.offset_right = -16
	close.offset_bottom = 56
	gather_panel.add_child(close)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 12
	scroll.offset_top = 76
	scroll.offset_right = -12
	scroll.offset_bottom = -12
	gather_panel.add_child(scroll)
	gather_grid = GridContainer.new()
	gather_grid.columns = 3
	gather_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gather_grid.add_theme_constant_override("h_separation", 12)
	gather_grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(gather_grid)

func toggle_gather() -> void:
	gather_panel.visible = not gather_panel.visible
	if gather_panel.visible:
		catalog.visible = false
		notebook.visible = false
		map_panel.visible = false
		close_storage()
		close_stove()
		close_craft()
		close_farm()
		close_profiles()
		close_shelf_numbers()
		board_panel.visible = false
		gather_sig = ""
		refresh_gather()
	refresh_stove()
	refresh_profiles()

func refresh_gather() -> void:
	if gather_panel == null or not gather_panel.visible:
		return
	var width := get_viewport().get_visible_rect().size.x
	gather_grid.columns = maxi(1, int((width - MoveStick.WIDE - 80.0) / (GATHER_CARD + 12.0)))
	var bits: Array = []
	for w in session.workers:
		var cfg: Dictionary = w.get("forage", {})
		bits.append("%s:%s:%s:%s:%s:%s" % [w["id"], w.get("role", ""), cfg.get("product", ""), cfg.get("recall", false), w["suspended"], gather_pick.get(str(w["id"]), "")])
	var sig := "|".join(bits)
	if sig != gather_sig:
		gather_sig = sig
		for child in gather_grid.get_children():
			gather_grid.remove_child(child)
			child.queue_free()
		gather_status.clear()
		gather_needs.clear()
		if session.workers.is_empty():
			gather_grid.add_child(_line("No spirits yet. Level up the shop to welcome one."))
		for w in session.workers:
			gather_grid.add_child(_gather_card(w))
	for w in session.workers:
		var wid := str(w["id"])
		var status: Label = gather_status.get(wid, null)
		if status != null:
			status.text = session.forage_status(w)
		var needs: Label = gather_needs.get(wid, null)
		if needs != null:
			needs.text = _gather_needs_text(w)

func _gather_product(w: Dictionary) -> String:
	var wid := str(w["id"])
	if str(w.get("role", "")) == "forage":
		return str(w["forage"]["product"])
	var pick := str(gather_pick.get(wid, ""))
	return pick if pick != "" else "wood"

func _gather_keep(w: Dictionary) -> int:
	if str(w.get("role", "")) == "forage":
		return int(w["forage"].get("keep", session.FORAGE_KEEP))
	return int(gather_keep.get(str(w["id"]), session.FORAGE_KEEP))

func _gather_needs_text(w: Dictionary) -> String:
	var product := _gather_product(w)
	var need: Dictionary = session.gather_need(product)
	var keep := _gather_keep(w)
	var lines: Array = []
	for item in need.keys():
		var spec: Dictionary = session.content["items"].get(str(item), {})
		lines.append("%s: %d of %d in the chest" % [str(spec.get("name", item)), session.chest_count(str(item)), keep * int(need[item])])
	return "\n".join(lines)

const GATHER_CARD := 420.0
# The spirit whose list of things to bring is open.
var gather_open := ""

func _open_gather_choices(wid: String) -> void:
	gather_open = wid
	gather_sig = ""
	refresh_gather()

func _gather_name(product: String) -> String:
	var name := str(session.content["items"].get(product, {}).get("name", product))
	return name if session.RAW_GATHER.has(product) else "what %s needs" % session.an(name)

func _gather_card(w: Dictionary) -> PanelContainer:
	var wid := str(w["id"])
	var out := str(w.get("role", "")) == "forage"
	var defn: Dictionary = session.spirits[str(w["spirit_id"])]
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(GATHER_CARD, 0)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.16, 0.12, 1) if out else Color(0.16, 0.13, 0.11, 1)
	style.border_color = Color(0.55, 0.78, 0.45) if out else Color(0.42, 0.34, 0.26)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	card.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	card.add_child(box)
	var name_label := Label.new()
	name_label.text = "%s  ·  %s" % [str(w["name"]), str(defn.get("element", "")).capitalize()]
	name_label.add_theme_font_size_override("font_size", 19)
	name_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	box.add_child(name_label)
	var status := Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status.custom_minimum_size = Vector2(310, 0)
	status.add_theme_color_override("font_color", Color(0.65, 0.86, 0.55) if out else Color(0.78, 0.74, 0.68))
	status.text = session.forage_status(w)
	box.add_child(status)
	gather_status[wid] = status
	var current := _gather_product(w)
	var choosing := gather_open == wid
	var bring := HBoxContainer.new()
	bring.add_theme_constant_override("separation", 10)
	var what := _line("Bring: " + _gather_name(current))
	what.add_theme_font_size_override("font_size", 18)
	what.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bring.add_child(what)
	var change := _small("Keep it" if choosing else "Change", _open_gather_choices.bind("" if choosing else wid))
	change.disabled = bool(w["suspended"])
	bring.add_child(change)
	box.add_child(bring)
	if choosing:
		var picks: HFlowContainer = null
		var last_raw := false
		for product in session.gather_choices():
			var pid := str(product)
			var raw: bool = session.RAW_GATHER.has(pid)
			if picks == null or raw != last_raw:
				box.add_child(_caption("One thing" if raw else "Everything needed to make"))
				picks = HFlowContainer.new()
				picks.add_theme_constant_override("h_separation", 6)
				picks.add_theme_constant_override("v_separation", 6)
				box.add_child(picks)
				last_raw = raw
			var b := _small(str(session.content["items"][pid]["name"]), _pick_gather.bind(wid, pid))
			b.custom_minimum_size = Vector2(0, 46)
			b.toggle_mode = true
			b.set_pressed_no_signal(pid == current)
			picks.add_child(b)
	var needs := Label.new()
	needs.add_theme_font_size_override("font_size", 15)
	needs.add_theme_color_override("font_color", Color(0.86, 0.8, 0.7))
	needs.text = _gather_needs_text(w)
	box.add_child(needs)
	gather_needs[wid] = needs
	var keep_row := HBoxContainer.new()
	keep_row.add_theme_constant_override("separation", 8)
	var keep_label := Label.new()
	keep_label.text = "Stop when the chest has"
	keep_label.add_theme_color_override("font_color", Color(0.86, 0.8, 0.7))
	keep_row.add_child(keep_label)
	var keep := Stepper.new(1, 48, _gather_keep(w))
	keep.value_changed.connect(_set_gather_keep.bind(wid))
	keep_row.add_child(keep)
	box.add_child(keep_row)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var act: Button
	if bool(w["suspended"]):
		act = _small("Away fighting with you", func() -> void: pass)
		act.disabled = true
	elif out and bool(w["forage"].get("recall", false)):
		act = _small("On the way home", func() -> void: pass)
		act.disabled = true
	elif out:
		act = _small("Call back", _recall_gatherer.bind(wid))
	else:
		act = _small("Send", _send_gatherer.bind(wid))
		act.modulate = Color(0.75, 1.0, 0.7)
	act.custom_minimum_size = Vector2(0, 46)
	box.add_child(act)
	return card

func _pick_gather(wid: String, product: String) -> void:
	var w: Dictionary = session.get_worker(wid)
	if w.is_empty():
		return
	gather_pick[wid] = product
	gather_open = ""
	if str(w.get("role", "")) == "forage":
		session.send_forager(wid, product, _gather_keep(w))
		toast("%s will bring %s now." % [w["name"], session.gather_text(product)])
	gather_sig = ""
	refresh_gather()

func _set_gather_keep(value: float, wid: String) -> void:
	gather_keep[wid] = int(value)
	var w: Dictionary = session.get_worker(wid)
	if not w.is_empty() and str(w.get("role", "")) == "forage":
		w["forage"]["keep"] = int(value)

func _send_gatherer(wid: String) -> void:
	var w: Dictionary = session.get_worker(wid)
	if w.is_empty():
		return
	var res: Dictionary = session.send_forager(wid, _gather_product(w), _gather_keep(w))
	if bool(res.get("ok", false)):
		toast("%s is on the way." % w["name"])
	else:
		toast(str(res.get("error", "Could not send that spirit.")))
	gather_sig = ""
	refresh_gather()

func _recall_gatherer(wid: String) -> void:
	var res: Dictionary = session.recall_forager(wid)
	if not bool(res.get("ok", false)):
		toast(str(res.get("error", "")))
	gather_sig = ""
	refresh_gather()

func _stove_panel() -> void:
	stove_panel = Panel.new()
	stove_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	stove_panel.offset_left = 24 + MoveStick.WIDE + 16
	stove_panel.offset_top = PANEL_TOP
	stove_panel.offset_right = -16
	stove_panel.offset_bottom = PANEL_BOTTOM
	stove_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.09, 0.08, 1)
	style.set_corner_radius_all(8)
	stove_panel.add_theme_stylebox_override("panel", style)
	add_child(stove_panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 16
	scroll.offset_top = 10
	scroll.offset_right = -16
	scroll.offset_bottom = -10
	stove_panel.add_child(scroll)
	stove_box = VBoxContainer.new()
	stove_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stove_box.add_theme_constant_override("separation", 8)
	scroll.add_child(stove_box)

func toggle_kitchen() -> void:
	if stove_panel.visible:
		close_stove()
		return
	var all: Array = session.stoves()
	if all.is_empty():
		toast("There is no stove yet. Order one from Furniture.")
		return
	open_stove(str(all[0]["id"]))

func open_stove(id: String) -> void:
	close_craft()
	close_farm()
	close_profiles()
	catalog.visible = false
	notebook.visible = false
	gather_panel.visible = false
	board_panel.visible = false
	map_panel.visible = false
	close_storage()
	close_shelf_numbers()
	stove_id = id
	stove_sig = ""
	stove_panel.visible = true
	refresh_stove()

func close_stove() -> void:
	stove_id = ""
	stove_panel.visible = false

func refresh_stove() -> void:
	if stove_panel == null or not stove_panel.visible:
		return
	var stove: Dictionary = session.get_piece(stove_id)
	if stove.is_empty() or not stove.has("stove"):
		close_stove()
		return
	var cook: Dictionary = session.stove_cook(stove_id)
	var bits: Array = [stove_id, stove["stove"]["recipe"], cook.get("id", "")]
	for w in session.workers:
		bits.append("%s:%s:%s" % [w["id"], w.get("role", ""), w["suspended"]])
	var sig := "|".join(bits)
	if sig != stove_sig:
		stove_sig = sig
		_build_stove_panel(stove, cook)
	stove_status.text = _stove_status_text(stove, cook)
	_refresh_hand_row(stove_make, str(stove["stove"]["recipe"]))
	for wid in stove_rows.keys():
		var w: Dictionary = session.get_worker(str(wid))
		if not w.is_empty():
			(stove_rows[wid] as Label).text = session.forage_status(w)

func _stove_status_text(stove: Dictionary, cook: Dictionary) -> String:
	var product := str(stove["stove"]["recipe"])
	var name := _item_name(product)
	var lines: Array = []
	if not cook.is_empty():
		lines.append("%s: %s" % [cook["name"], session.forage_status(cook)])
	var ready: int = session.pack_box_count(product)
	if ready > 0:
		lines.append("%d %s waiting in boxes by the kitchen door." % [ready, name])
	elif session.cook_stock(product) > 0:
		lines.append("%d %s in the chest." % [session.cook_stock(product), name])
	else:
		lines.append("No %s made yet." % name)
	return "\n".join(lines)

func _build_stove_panel(stove: Dictionary, cook: Dictionary) -> void:
	for child in stove_box.get_children():
		stove_box.remove_child(child)
		child.queue_free()
	stove_rows.clear()
	var head := HBoxContainer.new()
	var title := Label.new()
	title.text = "Kitchen"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	head.add_child(title)
	var close := _small("Close", close_stove)
	close.custom_minimum_size = Vector2(92, 44)
	head.add_child(close)
	stove_box.add_child(head)
	stove_status = Label.new()
	stove_status.add_theme_color_override("font_color", Color(0.65, 0.86, 0.55))
	stove_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stove_status.custom_minimum_size = Vector2(600, 0)
	stove_box.add_child(stove_status)
	stove_box.add_child(_caption("What to cook"))
	var grid := GridContainer.new()
	grid.columns = 3 if get_viewport().get_visible_rect().size.x >= 1400.0 else (2 if get_viewport().get_visible_rect().size.x >= 900.0 else 1)
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	stove_box.add_child(grid)
	var current := str(stove["stove"]["recipe"])
	for product in session.cook_recipes():
		var pid := str(product)
		var spec: Dictionary = session.content["items"][pid]
		var need: Dictionary = session.product_ingredients(pid)
		var parts: Array = []
		for item in need.keys():
			parts.append("%s ×%d" % [str(session.content["items"].get(str(item), {}).get("name", item)), int(need[item])])
		var ready: bool = session.cook_ready(pid)
		var text := "%s\n%s" % [str(spec["name"]), " + ".join(parts) if ready else "Coming later"]
		var b := _small(text, _pick_stove_recipe.bind(pid))
		b.custom_minimum_size = Vector2(250, 64)
		b.toggle_mode = true
		b.set_pressed_no_signal(pid == current)
		b.disabled = not ready
		b.modulate = Color(1.0, 0.94, 0.7) if pid == current else (Color(0.8, 0.76, 0.7) if ready else Color(0.55, 0.52, 0.5))
		grid.add_child(b)
	var keep_row := HBoxContainer.new()
	keep_row.add_theme_constant_override("separation", 8)
	var keep_label := Label.new()
	keep_label.text = "A cook stops when there are"
	keep_label.add_theme_color_override("font_color", Color(0.86, 0.8, 0.7))
	keep_row.add_child(keep_label)
	var keep := Stepper.new(1, 96, int(stove["stove"].get("keep", session.COOK_KEEP)))
	keep.value_changed.connect(func(v: float) -> void:
		var st: Dictionary = session.get_piece(stove_id)
		if not st.is_empty():
			st["stove"]["keep"] = int(v)
	)
	keep_row.add_child(keep)
	stove_box.add_child(keep_row)
	stove_make = _hand_row(stove_box)
	stove_box.add_child(_caption("Or let a spirit cook. It takes what it needs from the chest and leaves full boxes by the kitchen door."))
	if session.workers.is_empty():
		stove_box.add_child(_line("No spirits yet."))
	for w in session.workers:
		var wid := str(w["id"])
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 10)
		var name_label := Label.new()
		name_label.text = str(w["name"])
		name_label.custom_minimum_size = Vector2(120, 0)
		name_label.add_theme_font_size_override("font_size", 18)
		name_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
		line.add_child(name_label)
		var status := Label.new()
		status.text = session.forage_status(w)
		status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		status.clip_text = true
		status.add_theme_color_override("font_color", Color(0.78, 0.74, 0.68))
		line.add_child(status)
		stove_rows[wid] = status
		var act: Button
		if str(cook.get("id", "")) == wid:
			act = _small("Dismiss", _dismiss_stove_cook.bind(wid))
		else:
			act = _small("Cook here", _assign_stove_cook.bind(wid))
			act.modulate = Color(0.75, 1.0, 0.7)
			act.disabled = bool(w["suspended"])
		act.custom_minimum_size = Vector2(124, 44)
		line.add_child(act)
		stove_box.add_child(line)

func _pick_stove_recipe(product: String) -> void:
	var res: Dictionary = session.set_stove_recipe(stove_id, product)
	if not bool(res.get("ok", false)):
		toast(str(res.get("error", "")))
	stove_sig = ""
	refresh_stove()

func _assign_stove_cook(wid: String) -> void:
	var res: Dictionary = session.assign_cook(wid, stove_id)
	var w: Dictionary = session.get_worker(wid)
	if bool(res.get("ok", false)):
		toast("%s heads to the stove." % w.get("name", "The spirit"))
	else:
		toast(str(res.get("error", "")))
	stove_sig = ""
	gather_sig = ""
	refresh_stove()

func _dismiss_stove_cook(wid: String) -> void:
	session.dismiss_cook(wid)
	stove_sig = ""
	gather_sig = ""
	refresh_stove()

# "Make 1 yourself", under the recipes in the kitchen and the workshop.
func _hand_row(into: VBoxContainer) -> Dictionary:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	into.add_child(row)
	var note := _plain("")
	var b := _work_button("Make 1 yourself", func() -> void: _make_by_hand(into), true)
	b.custom_minimum_size = Vector2(250, 56)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	row.add_child(b)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(note)
	return {"button": b, "note": note}

func _refresh_hand_row(row: Dictionary, product: String) -> void:
	if row.is_empty() or not is_instance_valid(row["button"]):
		return
	var batches: int = session.can_make(product)
	(row["button"] as Button).text = "Make 1 %s yourself" % _item_name(product)
	(row["button"] as Button).disabled = batches <= 0 or session.view_area != "shop"
	var note := "The chest has enough for %d." % batches
	if session.view_area != "shop":
		note = "Go back to your shop first."
	elif batches <= 0:
		note = "Put %s in the chest first." % session.makings_text(product)
	(row["note"] as Label).text = note

func _make_by_hand(from: VBoxContainer) -> void:
	var piece: Dictionary = session.get_piece(stove_id if from == stove_box else craft_id)
	if piece.is_empty():
		return
	var product := str(piece["stove"]["recipe"]) if piece.has("stove") else str(piece["craft"]["recipe"])
	var res: Dictionary = session.make_by_hand(product)
	toast(str(res["text"]) if bool(res["ok"]) else str(res["error"]))

func _craft_panel() -> void:
	craft_panel = Panel.new()
	craft_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	craft_panel.offset_left = 24 + MoveStick.WIDE + 16
	craft_panel.offset_top = PANEL_TOP
	craft_panel.offset_right = -16
	craft_panel.offset_bottom = PANEL_BOTTOM
	craft_panel.visible = false
	_dark_panel(craft_panel)
	add_child(craft_panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 16
	scroll.offset_top = 10
	scroll.offset_right = -16
	scroll.offset_bottom = -10
	craft_panel.add_child(scroll)
	craft_box = VBoxContainer.new()
	craft_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	craft_box.add_theme_constant_override("separation", 8)
	scroll.add_child(craft_box)

func toggle_craft() -> void:
	if craft_panel.visible:
		close_craft()
		return
	var all: Array = session.craft_tables()
	if all.is_empty():
		toast("There is no crafting table yet.")
		return
	open_craft(str(all[0]["id"]))

func open_craft(id: String) -> void:
	close_stove()
	close_farm()
	close_profiles()
	catalog.visible = false
	notebook.visible = false
	gather_panel.visible = false
	board_panel.visible = false
	map_panel.visible = false
	close_storage()
	close_shelf_numbers()
	craft_id = id
	craft_sig = ""
	craft_panel.visible = true
	refresh_craft()

func close_craft() -> void:
	craft_id = ""
	if craft_panel != null:
		craft_panel.visible = false

func refresh_craft() -> void:
	if craft_panel == null or not craft_panel.visible:
		return
	var table: Dictionary = session.get_piece(craft_id)
	if table.is_empty() or not table.has("craft"):
		close_craft()
		return
	var maker: Dictionary = session.table_maker(craft_id)
	var bits: Array = [craft_id, table["craft"]["recipe"], maker.get("id", "")]
	for w in session.workers:
		bits.append("%s:%s:%s" % [w["id"], w.get("role", ""), w["suspended"]])
	var sig := "|".join(bits)
	if sig != craft_sig:
		craft_sig = sig
		_build_craft_panel(table, maker)
	craft_status.text = _craft_status_text(table, maker)
	_refresh_hand_row(craft_make, str(table["craft"]["recipe"]))
	for wid in craft_rows.keys():
		var who: Dictionary = session.get_worker(str(wid))
		if not who.is_empty():
			(craft_rows[wid] as Label).text = session.forage_status(who)

func _craft_status_text(table: Dictionary, maker: Dictionary) -> String:
	var product := str(table["craft"]["recipe"])
	var name := _item_name(product)
	var lines: Array = []
	if not maker.is_empty():
		lines.append("%s: %s" % [maker["name"], session.forage_status(maker)])
	var ready: int = session.craft_pack_box_count(product)
	if ready > 0:
		lines.append("%d %s waiting in boxes by the workshop door." % [ready, name])
	elif session.craft_stock(product) > 0:
		lines.append("%d %s in the chest." % [session.craft_stock(product), name])
	else:
		lines.append("No %s made yet." % name)
	return "\n".join(lines)

func _build_craft_panel(table: Dictionary, maker: Dictionary) -> void:
	for child in craft_box.get_children():
		craft_box.remove_child(child)
		child.queue_free()
	craft_rows.clear()
	var head := HBoxContainer.new()
	var title := Label.new()
	title.text = "Workshop"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	head.add_child(title)
	var close := _small("Close", close_craft)
	close.custom_minimum_size = Vector2(92, 44)
	head.add_child(close)
	craft_box.add_child(head)
	craft_status = Label.new()
	craft_status.add_theme_color_override("font_color", Color(0.78, 0.7, 0.48))
	craft_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	craft_status.custom_minimum_size = Vector2(600, 0)
	craft_box.add_child(craft_status)
	craft_box.add_child(_caption("What to make"))
	var grid := GridContainer.new()
	grid.columns = 3 if get_viewport().get_visible_rect().size.x >= 1400.0 else (2 if get_viewport().get_visible_rect().size.x >= 900.0 else 1)
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	craft_box.add_child(grid)
	var current := str(table["craft"]["recipe"])
	for product in session.craft_recipes():
		var pid := str(product)
		var spec: Dictionary = session.content["items"][pid]
		var need: Dictionary = session.product_ingredients(pid)
		var parts: Array = []
		for item in need.keys():
			parts.append("%s ×%d" % [str(session.content["items"].get(str(item), {}).get("name", item)), int(need[item])])
		var ready: bool = session.craft_ready(pid)
		var text := "%s\n%s" % [str(spec["name"]), " + ".join(parts) if ready else "Coming later"]
		var b := _small(text, _pick_craft_recipe.bind(pid))
		b.custom_minimum_size = Vector2(250, 64)
		b.toggle_mode = true
		b.set_pressed_no_signal(pid == current)
		b.disabled = not ready
		b.modulate = Color(1.0, 0.9, 0.62) if pid == current else (Color(0.8, 0.76, 0.7) if ready else Color(0.55, 0.52, 0.5))
		grid.add_child(b)
	var keep_row := HBoxContainer.new()
	keep_row.add_theme_constant_override("separation", 8)
	var keep_label := Label.new()
	keep_label.text = "A maker stops when there are"
	keep_label.add_theme_color_override("font_color", Color(0.86, 0.8, 0.7))
	keep_row.add_child(keep_label)
	var keep := Stepper.new(1, 96, int(table["craft"].get("keep", session.COOK_KEEP)))
	keep.value_changed.connect(func(v: float) -> void:
		var st: Dictionary = session.get_piece(craft_id)
		if not st.is_empty():
			st["craft"]["keep"] = int(v)
	)
	keep_row.add_child(keep)
	craft_box.add_child(keep_row)
	craft_make = _hand_row(craft_box)
	craft_box.add_child(_caption("Or let a spirit make them. It takes what it needs from the chest and leaves full boxes by the workshop door."))
	if session.workers.is_empty():
		craft_box.add_child(_line("No spirits yet."))
	for w in session.workers:
		var wid := str(w["id"])
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 10)
		var name_label := Label.new()
		name_label.text = str(w["name"])
		name_label.custom_minimum_size = Vector2(120, 0)
		name_label.add_theme_font_size_override("font_size", 18)
		name_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
		line.add_child(name_label)
		var status := Label.new()
		status.text = session.forage_status(w)
		status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		status.clip_text = true
		status.add_theme_color_override("font_color", Color(0.78, 0.74, 0.68))
		line.add_child(status)
		craft_rows[wid] = status
		var act: Button
		if str(maker.get("id", "")) == wid:
			act = _small("Dismiss", _dismiss_maker.bind(wid))
		else:
			act = _small("Work here", _assign_maker.bind(wid))
			act.modulate = Color(0.85, 0.78, 0.45)
			act.disabled = bool(w["suspended"])
		act.custom_minimum_size = Vector2(124, 44)
		line.add_child(act)
		craft_box.add_child(line)

func _pick_craft_recipe(product: String) -> void:
	var res: Dictionary = session.set_craft_recipe(craft_id, product)
	if not bool(res.get("ok", false)):
		toast(str(res.get("error", "")))
	craft_sig = ""
	refresh_craft()

func _assign_maker(wid: String) -> void:
	var res: Dictionary = session.assign_maker(wid, craft_id)
	var w: Dictionary = session.get_worker(wid)
	if bool(res.get("ok", false)):
		toast("%s heads to the crafting table." % w.get("name", "The spirit"))
	else:
		toast(str(res.get("error", "")))
	craft_sig = ""
	gather_sig = ""
	refresh_craft()

func _dismiss_maker(wid: String) -> void:
	session.dismiss_maker(wid)
	craft_sig = ""
	gather_sig = ""
	refresh_craft()

func _farm_panel() -> void:
	farm_panel = Panel.new()
	farm_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	farm_panel.offset_left = 24 + MoveStick.WIDE + 16
	farm_panel.offset_top = PANEL_TOP
	farm_panel.offset_right = -16
	farm_panel.offset_bottom = PANEL_BOTTOM
	farm_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.09, 0.08, 1)
	style.set_corner_radius_all(8)
	farm_panel.add_theme_stylebox_override("panel", style)
	add_child(farm_panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 16
	scroll.offset_top = 10
	scroll.offset_right = -16
	scroll.offset_bottom = -10
	farm_panel.add_child(scroll)
	farm_box = VBoxContainer.new()
	farm_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	farm_box.add_theme_constant_override("separation", 8)
	scroll.add_child(farm_box)

func open_farm(id: String) -> void:
	close_stove()
	close_craft()
	close_storage()
	close_profiles()
	close_shelf_numbers()
	catalog.visible = false
	notebook.visible = false
	gather_panel.visible = false
	map_panel.visible = false
	farm_id = id
	farm_sig = ""
	farm_panel.visible = true
	refresh_farm()

func close_farm() -> void:
	farm_id = ""
	if farm_panel != null:
		farm_panel.visible = false

func refresh_farm() -> void:
	if farm_panel == null or not farm_panel.visible:
		return
	var piece: Dictionary = session.get_piece(farm_id)
	if piece.is_empty() or not (piece.has("plot") or piece.has("compost")) or str(piece.get("area", "")) != str(session.view_area):
		close_farm()
		return
	var bits: Array = [farm_id, session.carried_box]
	if piece.has("plot"):
		bits.append(session.plot_stage(piece))
		bits.append(str(piece["plot"].get("crop", "")))
		bits.append(str(piece["plot"].get("fert", false)))
		bits.append("%s:%s:%s" % [piece["plot"].get("days", 0), piece["plot"].get("tended", false), piece["plot"].get("dry", 0)])
		bits.append(session.fertilizer_count() > 0)
		bits.append(str(session.seeds))
		bits.append(session.shop_level)
		for w in session.workers:
			bits.append("%s:%s:%s" % [w["id"], w.get("role", ""), w["suspended"]])
	else:
		bits.append(str(session.ledger.locations.get("loc:" + farm_id, {})))
		bits.append(str(session.compost_candidates()))
		bits.append(session.plots().size())
	var sig := "|".join(bits)
	if sig != farm_sig:
		farm_sig = sig
		if piece.has("plot"):
			_build_plot_panel(piece)
		else:
			_build_compost_panel(piece)
	if farm_status != null and piece.has("plot"):
		farm_status.text = _plot_status_text(piece)

func _farm_head(title_text: String) -> void:
	for child in farm_box.get_children():
		farm_box.remove_child(child)
		child.queue_free()
	var head := HBoxContainer.new()
	var title := Label.new()
	title.text = title_text
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	head.add_child(title)
	var close := _small("Close", close_farm)
	close.custom_minimum_size = Vector2(92, 44)
	head.add_child(close)
	farm_box.add_child(head)

func _wrap(label: Label) -> Label:
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(560, 0)
	return label

func _days_text(n: int) -> String:
	return "%d day%s" % [n, "" if n == 1 else "s"]

func _plot_status_text(plot: Dictionary) -> String:
	var bed: Dictionary = plot["plot"]
	var lines: Array = []
	var stage: String = session.plot_stage(plot)
	if stage == "empty":
		var pick: Dictionary = session.crop_spec(str(bed.get("crop", "")))
		lines.append("Nothing planted. Next crop: %s." % str(pick.get("name", "none")))
	elif stage == "growing":
		var spec: Dictionary = session.crop_spec(str(bed["planted"]))
		var total: int = session.crop_days(str(bed["planted"]))
		var done := int(bed.get("days", 0))
		var tended := bool(bed.get("tended", false))
		lines.append("%s growing, %d of %s tended." % [str(spec.get("name", "")), done, _days_text(total)])
		if tended:
			lines.append("Tended today. %s" % ("Ripe tomorrow morning." if done + 1 >= total else "It grows another day tonight."))
		elif int(bed.get("dry", 0)) > 0:
			lines.append("Wilting. Nobody tended it yesterday, and it dies tonight unless someone tends it today.")
		else:
			lines.append("Not tended today. It won't grow tonight, and two days without tending kills it.")
	else:
		var spec: Dictionary = session.crop_spec(str(bed["planted"]))
		var due := int(bed.get("left", 0))
		if due <= 0:
			due = session.plot_yield(plot, 1)
		lines.append("%s is ripe. About %d to pick." % [str(spec.get("name", "")), due])
	if bool(bed.get("fert", false)):
		lines.append("Fertilized: the next harvest is bigger.")
	else:
		lines.append("Not fertilized. %d fertilizer ready." % session.fertilizer_count())
	var tenders: Array = session.farmers()
	if tenders.is_empty():
		lines.append("No farmer. Tend it by hand every day, or make a spirit the farmer below.")
	else:
		for w in tenders:
			lines.append("%s, Farming %d  ·  %s" % [w["name"], session.skill_level(w, "farming"), session.forage_status(w)])
	return "\n".join(lines)

func _build_plot_panel(plot: Dictionary) -> void:
	var bed: Dictionary = plot["plot"]
	_farm_head("%s  ·  %d plants" % [str(plot.get("name", "Crop plot")), int(bed["slots"])])
	farm_box.add_child(_wrap(_caption("Crops only grow on days someone tends them, and a crop left untended two days in a row dies with its seeds. Farmers tend every plot each day, plant the chosen crop, spread fertilizer from the compost bin and carry the harvest to the shop chest. Fertilizer gives 25% more at Farming 1, rising to double at Farming 99.")))
	farm_status = _wrap(Label.new())
	farm_status.add_theme_color_override("font_color", Color(0.65, 0.86, 0.55))
	farm_box.add_child(farm_status)
	farm_box.add_child(_caption("Crop"))
	var grid := GridContainer.new()
	grid.columns = 3 if get_viewport().get_visible_rect().size.x >= 1400.0 else (2 if get_viewport().get_visible_rect().size.x >= 900.0 else 1)
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	farm_box.add_child(grid)
	var current := str(bed.get("crop", ""))
	for crop in session.crop_ids():
		var cid := str(crop)
		if not session.crop_unlocked(cid) and cid != current and session.seed_count(cid) <= 0:
			continue
		var spec: Dictionary = session.crop_spec(cid)
		var text := "%s  ·  you have %d seeds\n%d a harvest  ·  ripe in %s" % [str(spec["name"]), session.seed_count(cid), int(bed["slots"]) * int(spec.get("yield", 1)), _days_text(session.crop_days(cid))]
		var b := _small(text, _pick_plot_crop.bind(cid))
		b.custom_minimum_size = Vector2(270, 64)
		b.toggle_mode = true
		b.set_pressed_no_signal(cid == current)
		b.modulate = Color(1.0, 0.94, 0.7) if cid == current else Color(0.8, 0.76, 0.7)
		grid.add_child(b)
	var acts := HBoxContainer.new()
	acts.add_theme_constant_override("separation", 8)
	var stage: String = session.plot_stage(plot)
	var need: int = session.seeds_needed(plot)
	var plant := _small("Plant (%d seeds)" % need, _plot_action.bind("plant"))
	plant.disabled = stage != "empty" or not session.is_crop(current) or session.seed_count(current) < need
	var tend := _small("Tend", _plot_action.bind("tend"))
	tend.disabled = not session.needs_tending(plot)
	var pick := _small("Harvest", _plot_action.bind("harvest"))
	pick.disabled = stage != "ripe"
	var feed := _small("Fertilize", _plot_action.bind("fertilize"))
	feed.disabled = stage == "ripe" or bool(bed.get("fert", false)) or session.fertilizer_count() <= 0
	for b in [plant, tend, pick, feed]:
		(b as Button).custom_minimum_size = Vector2(150, 48)
		acts.add_child(b)
	farm_box.add_child(acts)
	if stage == "empty" and session.is_crop(current) and session.seed_count(current) < need:
		var short := _wrap(Label.new())
		short.text = "Not enough %s seeds. Buy more in Order, under Seeds." % session.crop_spec(current)["name"]
		short.add_theme_color_override("font_color", Color(0.95, 0.62, 0.45))
		farm_box.add_child(short)
	farm_box.add_child(_caption("Farmer"))
	if session.workers.is_empty():
		farm_box.add_child(_line("No spirits yet."))
	for w in session.workers:
		var wid := str(w["id"])
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 10)
		var name_label := Label.new()
		name_label.text = "%s  ·  Farming %d" % [w["name"], session.skill_level(w, "farming")]
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.add_theme_font_size_override("font_size", 18)
		name_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
		line.add_child(name_label)
		var act: Button
		if str(w.get("role", "")) == "farm":
			act = _small("Stop farming", _set_farmer.bind(wid, false))
		else:
			act = _small("Farm here", _set_farmer.bind(wid, true))
			act.modulate = Color(0.75, 1.0, 0.7)
			act.disabled = bool(w["suspended"])
		act.custom_minimum_size = Vector2(150, 44)
		line.add_child(act)
		farm_box.add_child(line)

func _pick_plot_crop(crop: String) -> void:
	session.set_plot_crop(farm_id, crop)
	farm_sig = ""
	refresh_farm()

func _plot_action(what: String) -> void:
	var res: Dictionary = {}
	match what:
		"plant":
			res = session.plant_plot(farm_id)
			if bool(res.get("ok", false)):
				toast("Planted %d seeds." % int(res.get("used", 0)))
		"tend":
			res = session.tend_plot(farm_id)
			if bool(res.get("ok", false)):
				toast("Tended. It grows another day tonight.")
		"harvest":
			res = session.harvest_plot(farm_id)
			if bool(res.get("ok", false)):
				toast("Picked %d %s into the shop chest." % [int(res["qty"]), str(session.content["items"][str(res["item"])]["name"])])
		"fertilize":
			res = session.fertilize_plot(farm_id)
			if bool(res.get("ok", false)):
				toast("Fertilized. The next harvest will be bigger.")
	if not bool(res.get("ok", false)):
		toast(str(res.get("error", "")))
	farm_sig = ""
	refresh_farm()

func _set_farmer(wid: String, on: bool) -> void:
	var res: Dictionary = session.assign_farmer(wid) if on else session.dismiss_farmer(wid)
	if not bool(res.get("ok", false)):
		toast(str(res.get("error", "")))
	farm_sig = ""
	gather_sig = ""
	refresh_farm()

func _build_compost_panel(bin: Dictionary) -> void:
	var loc := "loc:" + str(bin["id"])
	_farm_head("%s  %d/%d" % [str(bin.get("name", "Compost bin")), session.ledger.total(loc), int(bin["compost"]["capacity"])])
	farm_status = null
	var per := int(session.content.get("farming", {}).get("per_fertilizer", 2))
	farm_box.add_child(_wrap(_caption("Put plants and food in. Overnight every %d of them rot into 1 fertilizer, which farmers spread on the plots." % per)))
	var parts: Array = []
	var fert := 0
	for item in session.ledger.locations.get(loc, {}).keys():
		var n: int = session.ledger.count(loc, str(item))
		if n <= 0:
			continue
		if str(item) == "fertilizer":
			fert = n
		else:
			parts.append("%s ×%d" % [str(session.content["items"][str(item)]["name"]), n])
	farm_box.add_child(_wrap(_line("Rotting: %s" % (", ".join(parts) if not parts.is_empty() else "nothing yet"))))
	var ready := _wrap(_line("Fertilizer ready: %d   ·   made here: %d" % [fert, int(bin["compost"].get("made", 0))]))
	ready.add_theme_color_override("font_color", Color(0.65, 0.86, 0.55))
	farm_box.add_child(ready)
	if fert > 0 and not session.plots().is_empty():
		var spread := _small("Fertilize every plot", _spread_fertilizer)
		spread.custom_minimum_size = Vector2(220, 44)
		farm_box.add_child(spread)
	var held: Dictionary = session.get_delivery(session.carried_box) if session.carried_box != "" else {}
	if str(held.get("kind", "")) == "stock" and session.is_organic(str(held.get("item", ""))):
		var put := _small("Put the %s box in, %s" % [str(held.get("name", "")), session.box_mark(held)], _compost_box)
		put.custom_minimum_size = Vector2(0, 44)
		farm_box.add_child(put)
	farm_box.add_child(_caption("From the shop chests"))
	var rows: Array = session.compost_candidates()
	if rows.is_empty():
		farm_box.add_child(_wrap(_line("No plants or food in the shop chests. Gatherers and farmers fill them.")))
	for row in rows:
		var line := HBoxContainer.new()
		line.add_theme_constant_override("separation", 10)
		var name_label := Label.new()
		name_label.text = "%s  ×%d" % [str(row["name"]), int(row["qty"])]
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
		line.add_child(name_label)
		for amount in [5, -1]:
			var add := _small("Add all" if amount < 0 else "Add %d" % amount, _compost_item.bind(str(row["item"]), amount))
			add.custom_minimum_size = Vector2(96, 44)
			line.add_child(add)
		farm_box.add_child(line)

func _compost_item(item: String, qty: int) -> void:
	var res: Dictionary = session.compost_add(farm_id, item, qty)
	if bool(res.get("ok", false)):
		toast("Added %d %s to the compost." % [int(res["moved"]), str(session.content["items"][item]["name"])])
	else:
		toast(str(res.get("error", "")))
	farm_sig = ""
	refresh_farm()

func _compost_box() -> void:
	var res: Dictionary = session.compost_add_carried(farm_id)
	toast("Composted %d." % int(res["moved"]) if bool(res.get("ok", false)) else str(res.get("error", "")))
	farm_sig = ""
	refresh_farm()

func _spread_fertilizer() -> void:
	var n := 0
	for plot in session.plots():
		if bool(session.fertilize_plot(str(plot["id"])).get("ok", false)):
			n += 1
	toast("Fertilized %d plot%s." % [n, "" if n == 1 else "s"] if n > 0 else "Every plot is already fertilized or ripe.")
	farm_sig = ""
	refresh_farm()

func _spirit_picker() -> void:
	spirit_picker = Panel.new()
	spirit_picker.set_anchors_preset(Control.PRESET_FULL_RECT)
	spirit_picker.offset_left = 24
	spirit_picker.offset_top = 12
	spirit_picker.offset_right = -24
	spirit_picker.offset_bottom = PANEL_BOTTOM
	spirit_picker.visible = false
	_dark_panel(spirit_picker)
	add_child(spirit_picker)
	spirit_title = Label.new()
	spirit_title.position = Vector2(20, 10)
	spirit_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spirit_title.add_theme_font_size_override("font_size", 28)
	spirit_title.add_theme_color_override("font_color", GOLD)
	spirit_picker.add_child(spirit_title)
	spirit_blurb = Label.new()
	spirit_blurb.position = Vector2(20, 50)
	spirit_blurb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spirit_blurb.add_theme_font_size_override("font_size", 18)
	spirit_blurb.add_theme_color_override("font_color", CREAM)
	spirit_picker.add_child(spirit_blurb)
	var later := _small("Later", close_spirit_picker)
	later.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	later.offset_left = -156
	later.offset_top = 14
	later.offset_right = -20
	later.offset_bottom = 70
	spirit_picker.add_child(later)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 20
	scroll.offset_top = 88
	scroll.offset_right = -8
	scroll.offset_bottom = -10
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	spirit_picker.add_child(scroll)
	spirit_grid = HFlowContainer.new()
	spirit_grid.alignment = FlowContainer.ALIGNMENT_CENTER
	spirit_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spirit_grid.add_theme_constant_override("h_separation", 14)
	spirit_grid.add_theme_constant_override("v_separation", 14)
	scroll.add_child(spirit_grid)

func open_spirit_picker() -> void:
	if session.grants_pending <= 0:
		return
	close_menus()
	close_shelf_numbers()
	spirit_sig = ""
	spirit_picker.visible = true
	spirit_picker.move_to_front()
	_refresh_spirit_picker()

func close_spirit_picker() -> void:
	spirit_later_level = int(session.shop_level)
	spirit_picker.visible = false

# It waits for the day summary to be read, and never opens over a menu, a
# fight or an edit.
func _picker_waits() -> bool:
	return report_panel.visible or ending_panel.visible or menu_open() or world.paused or world.edit_mode or not session.combat.is_empty()

func _refresh_spirit_picker() -> void:
	if spirit_picker == null:
		return
	var pending := int(session.grants_pending)
	if pending > 0 and not spirit_picker.visible and int(session.shop_level) != spirit_later_level and not _picker_waits():
		open_spirit_picker()
		return
	spirit_button.visible = pending > 0 and not spirit_picker.visible and session.combat.is_empty() and not world.edit_mode
	if spirit_button.visible:
		spirit_button.text = "Pick a spirit" if pending == 1 else "Pick %d spirits" % pending
	if not spirit_picker.visible:
		return
	if pending <= 0:
		spirit_picker.visible = false
		return
	var sig := "%d:%d:%d" % [pending, session.owned.size(), int(session.shop_level)]
	if sig == spirit_sig:
		return
	spirit_sig = sig
	spirit_title.text = "Shop level %d. Pick a spirit to join you." % int(session.shop_level)
	if session.owned.size() == 1:
		spirit_blurb.text = "This one will carry boxes to the shelves for you."
	else:
		spirit_blurb.text = "They help at the counter first. You can change their job in Spirits."
	if pending > 1:
		spirit_blurb.text += " You can pick %d." % pending
	for child in spirit_grid.get_children():
		spirit_grid.remove_child(child)
		child.queue_free()
	for id in session.spirits.keys():
		if session.owned.has(id):
			continue
		spirit_grid.add_child(SpiritCard.build(session, str(id), "Choose", _pick_spirit.bind(str(id))))

func best_skills_text(levels: Dictionary, count: int) -> String:
	var keys: Array = levels.keys()
	keys.sort_custom(func(a, b) -> bool: return int(levels[a]) > int(levels[b]))
	var bits: PackedStringArray = []
	for key in keys.slice(0, count):
		bits.append("%s %d" % [session.skill_name(str(key)), int(levels[key])])
	return "Best: " + ", ".join(bits)

func _profile_panel() -> void:
	profile_panel = Panel.new()
	profile_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	profile_panel.offset_left = 24 + MoveStick.WIDE + 16
	profile_panel.offset_top = PANEL_TOP
	profile_panel.offset_right = -16
	profile_panel.offset_bottom = PANEL_BOTTOM
	profile_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.09, 0.1, 1)
	style.set_corner_radius_all(8)
	profile_panel.add_theme_stylebox_override("panel", style)
	add_child(profile_panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 16
	scroll.offset_top = 10
	scroll.offset_right = -16
	scroll.offset_bottom = -10
	profile_panel.add_child(scroll)
	profile_box = VBoxContainer.new()
	profile_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	profile_box.add_theme_constant_override("separation", 8)
	scroll.add_child(profile_box)

func toggle_profiles() -> void:
	if profile_panel.visible:
		close_profiles()
		return
	open_profile("")

func open_profile(worker_id: String) -> void:
	catalog.visible = false
	notebook.visible = false
	gather_panel.visible = false
	board_panel.visible = false
	map_panel.visible = false
	close_stove()
	close_craft()
	close_storage()
	close_shelf_numbers()
	if worker_id == "" and not session.workers.is_empty():
		worker_id = profile_id if not session.get_worker(profile_id).is_empty() else str(session.workers[0]["id"])
	if worker_id != profile_id:
		job_menu_open = false
	profile_id = worker_id
	profile_sig = ""
	profile_panel.visible = true
	refresh_profiles()

func close_profiles() -> void:
	if profile_panel != null:
		profile_panel.visible = false

func refresh_profiles() -> void:
	if profile_panel == null or not profile_panel.visible:
		return
	var bits: Array = [profile_id, job_menu_open, session.stoves().size()]
	for w in session.workers:
		bits.append("%s:%s:%s" % [w["id"], session.job_of(w), w["suspended"]])
	var sig := "|".join(bits)
	if sig != profile_sig:
		profile_sig = sig
		_build_profiles()
	var w: Dictionary = session.get_worker(profile_id)
	if w.is_empty():
		return
	(profile_live["status"] as Label).text = "Now: " + session.forage_status(w)
	if profile_live.has("company"):
		(profile_live["company"] as Label).text = session.company_blurb(w)
	(profile_live["total"] as Label).text = "Total level %d" % session.total_level(w)
	for row in session.skill_profile(w):
		var sid := str(row["id"])
		if not profile_live.has(sid):
			continue
		var parts: Dictionary = profile_live[sid]
		(parts["level"] as Label).text = "%d / %d" % [int(row["level"]), session.SKILL_MAX]
		(parts["bar"] as ProgressBar).value = float(row["progress"]) * 100.0
		if int(row["level"]) >= session.SKILL_MAX:
			(parts["xp"] as Label).text = "%s xp · mastered" % _thousands(int(row["xp"]))
		else:
			(parts["xp"] as Label).text = "%s xp · %s to level %d" % [_thousands(int(row["xp"])), _thousands(int(row["next"]) - int(row["xp"])), int(row["level"]) + 1]
		(parts["speed"] as Label).text = "×%.2f %s" % [float(row["speed"]), str(row.get("effect", "speed"))]

func job_counts() -> Dictionary:
	var counts := {}
	for other in session.workers:
		var job: String = session.job_of(other)
		counts[job] = int(counts.get(job, 0)) + 1
	return counts

func job_count_text(job: String, n: int) -> String:
	if job == "" or job == "none":
		return "%d with no job" % n if n > 0 else "Every spirit has a job"
	if n == 0:
		return "Nobody on this job yet"
	return "%d spirit%s on this job" % [n, "" if n == 1 else "s"]

func _toggle_job_menu() -> void:
	job_menu_open = not job_menu_open
	profile_sig = ""
	refresh_profiles()

func _pick_job(job: String) -> void:
	var w: Dictionary = session.get_worker(profile_id)
	var res: Dictionary = session.set_spirit_job(profile_id, job)
	if bool(res.get("ok", false)):
		toast("%s: %s." % [w.get("name", "Spirit"), session.job_name(job)])
		job_menu_open = false
	else:
		toast(str(res.get("error", "")))
	profile_sig = ""
	gather_sig = ""
	stove_sig = ""
	refresh_profiles()

func _thousands(n: int) -> String:
	var raw := str(absi(n))
	var out := ""
	while raw.length() > 3:
		out = "," + raw.substr(raw.length() - 3) + out
		raw = raw.substr(0, raw.length() - 3)
	return ("-" if n < 0 else "") + raw + out

func _build_profiles() -> void:
	for child in profile_box.get_children():
		profile_box.remove_child(child)
		child.queue_free()
	profile_live.clear()
	var head := HBoxContainer.new()
	var title := Label.new()
	title.text = "Spirits"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	head.add_child(title)
	var close := _small("Close", close_profiles)
	close.custom_minimum_size = Vector2(92, 44)
	head.add_child(close)
	profile_box.add_child(head)
	if session.workers.is_empty():
		profile_box.add_child(_line("No spirits have joined you yet."))
		return
	var tabs := HFlowContainer.new()
	tabs.add_theme_constant_override("h_separation", 8)
	tabs.add_theme_constant_override("v_separation", 8)
	for w in session.workers:
		var wid := str(w["id"])
		var tab := _small(str(w["name"]), open_profile.bind(wid))
		tab.custom_minimum_size = Vector2(156, 44)
		tab.toggle_mode = true
		tab.set_pressed_no_signal(wid == profile_id)
		tab.self_modulate = Color(1.0, 0.94, 0.7) if wid == profile_id else Color(0.8, 0.76, 0.7)
		var job: String = session.job_of(w)
		tab.tooltip_text = session.job_name(job)
		var badge := TextureRect.new()
		badge.name = "JobBadge"
		badge.texture = job_icons.texture_for(job)
		badge.set_meta("job", job)
		badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		badge.offset_left = -22
		badge.offset_right = -2
		badge.offset_top = 2
		badge.offset_bottom = 22
		tab.add_child(badge)
		tabs.add_child(tab)
	profile_box.add_child(tabs)
	var w: Dictionary = session.get_worker(profile_id)
	if w.is_empty():
		return
	var spec: Dictionary = session.spirits.get(str(w["spirit_id"]), {})
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 14)
	var name_label := Label.new()
	name_label.text = str(w["name"])
	name_label.add_theme_font_size_override("font_size", 26)
	name_label.add_theme_color_override("font_color", Color(0.97, 0.93, 0.86))
	name_row.add_child(name_label)
	var kind := Label.new()
	kind.text = "%s  ·  %s" % [str(spec.get("element", "")).capitalize(), str(spec.get("role", "")).capitalize()]
	kind.add_theme_color_override("font_color", _element_color(str(spec.get("element", ""))))
	kind.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_row.add_child(kind)
	var total := Label.new()
	total.add_theme_font_size_override("font_size", 18)
	total.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	name_row.add_child(total)
	profile_live["total"] = total
	profile_box.add_child(name_row)
	var summary := Label.new()
	summary.text = "%s\nIn a fight: %s" % [str(spec.get("shop", "")), str(spec.get("summary", ""))]
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.custom_minimum_size = Vector2(600, 0)
	summary.add_theme_color_override("font_color", Color(0.78, 0.74, 0.68))
	profile_box.add_child(summary)
	var status := Label.new()
	status.add_theme_color_override("font_color", Color(0.65, 0.86, 0.55))
	profile_box.add_child(status)
	profile_live["status"] = status
	var company := Label.new()
	company.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	company.add_theme_color_override("font_color", Color(0.78, 0.86, 0.78))
	profile_box.add_child(company)
	profile_live["company"] = company
	var job_row := HBoxContainer.new()
	job_row.add_theme_constant_override("separation", 10)
	var job_label := Label.new()
	job_label.text = "Job"
	job_label.add_theme_font_size_override("font_size", 18)
	job_label.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	job_row.add_child(job_label)
	var job_button := _small("%s  %s" % [session.job_name(session.job_of(w)), "▴" if job_menu_open else "▾"], _toggle_job_menu)
	job_button.name = "JobButton"
	job_button.custom_minimum_size = Vector2(200, 44)
	job_button.modulate = Color(1.0, 0.94, 0.7)
	job_button.disabled = bool(w["suspended"])
	job_row.add_child(job_button)
	profile_box.add_child(job_row)
	if job_menu_open:
		var grid := GridContainer.new()
		grid.columns = 3 if get_viewport().get_visible_rect().size.x >= 1400.0 else (2 if get_viewport().get_visible_rect().size.x >= 900.0 else 1)
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		var current: String = session.job_of(w)
		var staffed := job_counts()
		for choice in session.job_choices(w):
			var jid := str(choice["id"])
			# Sawmills and forges went away with building, and so did their work.
			if not session.job_has_work(jid) and jid != current:
				continue
			var hint := str(choice["hint"]) if bool(choice["ok"]) else str(choice["why"])
			var b := _small("%s\n%s\n%s" % [str(choice["name"]), hint, job_count_text(jid, int(staffed.get(jid, 0)))], _pick_job.bind(jid))
			b.name = "Job_" + jid
			b.custom_minimum_size = Vector2(280, 86)
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.disabled = not bool(choice["ok"])
			b.toggle_mode = true
			b.set_pressed_no_signal(jid == current)
			b.modulate = Color(1.0, 0.94, 0.7) if jid == current else (Color(0.85, 0.8, 0.74) if bool(choice["ok"]) else Color(0.55, 0.52, 0.5))
			grid.add_child(b)
		profile_box.add_child(grid)
	profile_box.add_child(_caption("Skills"))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 10)
	profile_box.add_child(grid)
	for row in session.skill_profile(w):
		var left := VBoxContainer.new()
		left.add_theme_constant_override("separation", 0)
		left.custom_minimum_size = Vector2(300, 0)
		left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sname := Label.new()
		sname.text = str(row["name"])
		sname.add_theme_font_size_override("font_size", 19)
		sname.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
		left.add_child(sname)
		var blurb := Label.new()
		blurb.text = str(row["blurb"])
		blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		blurb.add_theme_font_size_override("font_size", 15)
		blurb.add_theme_color_override("font_color", Color(0.7, 0.66, 0.6))
		left.add_child(blurb)
		grid.add_child(left)
		var level := Label.new()
		level.add_theme_font_size_override("font_size", 22)
		level.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
		level.custom_minimum_size = Vector2(86, 0)
		level.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		grid.add_child(level)
		var mid := VBoxContainer.new()
		mid.custom_minimum_size = Vector2(240, 0)
		mid.alignment = BoxContainer.ALIGNMENT_CENTER
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(240, 14)
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color(0.55, 0.8, 0.45)
		fill.set_corner_radius_all(4)
		var back := StyleBoxFlat.new()
		back.bg_color = Color(0.22, 0.2, 0.2)
		back.set_corner_radius_all(4)
		bar.add_theme_stylebox_override("fill", fill)
		bar.add_theme_stylebox_override("background", back)
		mid.add_child(bar)
		var xp := Label.new()
		xp.add_theme_font_size_override("font_size", 15)
		xp.add_theme_color_override("font_color", Color(0.78, 0.74, 0.68))
		mid.add_child(xp)
		grid.add_child(mid)
		var speed := Label.new()
		speed.add_theme_color_override("font_color", Color(0.65, 0.86, 0.55))
		speed.custom_minimum_size = Vector2(110, 0)
		grid.add_child(speed)
		profile_live[str(row["id"])] = {"level": level, "bar": bar, "xp": xp, "speed": speed}
	var note := _caption("Skills go up by doing the work, from 1 to 99, and make that work faster. Health and Strength go up in fights. Press and hold a spirit in the shop to open this page.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size = Vector2(600, 0)
	profile_box.add_child(note)

func spirit_perks(spirit_id: String) -> String:
	var bonuses: Dictionary = session.spirits[spirit_id].get("bonuses", {})
	var bits: PackedStringArray = []
	var keys: Array = bonuses.keys()
	keys.sort_custom(func(a, b) -> bool: return float(bonuses[a]) > float(bonuses[b]))
	for key in keys:
		var value := float(bonuses[key])
		if value <= 0.0 or bits.size() >= 3:
			continue
		if str(key) == "carry_bonus":
			bits.append("Carries %d more" % int(value))
		elif PERK_WORDS.has(str(key)):
			bits.append("%s +%d%%" % [PERK_WORDS[str(key)], int(round(value * 100.0))])
	return ", ".join(bits)

func _element_color(element: String) -> Color:
	match element:
		"fire":
			return Color(1.0, 0.55, 0.35)
		"water":
			return Color(0.45, 0.75, 1.0)
		"earth":
			return Color(0.72, 0.85, 0.45)
		"light":
			return Color(1.0, 0.92, 0.55)
		"shadow":
			return Color(0.75, 0.62, 0.95)
	return Color(0.85, 0.82, 0.78)

func _shelf_numbers() -> void:
	shelf_numbers = Control.new()
	shelf_numbers.set_anchors_preset(Control.PRESET_FULL_RECT)
	shelf_numbers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shelf_numbers.visible = false
	add_child(shelf_numbers)
	shelf_info = PanelContainer.new()
	shelf_info.name = "ShelfInfo"
	shelf_info.visible = false
	shelf_info.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.09, 0.08, 0.95)
	style.border_color = Color(0.93, 0.76, 0.38)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	shelf_info.add_theme_stylebox_override("panel", style)
	add_child(shelf_info)

const SHELF_LEAVE := 5.2

func open_shelf_numbers(piece_id: String) -> void:
	shelf_number_id = piece_id
	shelf_number_sig = ""
	if shelf_numbers != null:
		shelf_numbers.visible = true

func close_shelf_numbers() -> void:
	_close_shelf_info()
	shelf_number_id = ""
	shelf_number_sig = ""
	if shelf_numbers != null:
		shelf_numbers.visible = false

func _layout_shelf_numbers() -> void:
	if shelf_numbers == null:
		return
	if shelf_number_id == "" or world.edit_mode or world.cam == null:
		shelf_numbers.visible = false
		if shelf_info != null:
			shelf_info.visible = false
		return
	var piece: Dictionary = session.get_piece(shelf_number_id)
	if piece.is_empty() or not piece.has("display") or str(piece.get("area", "")) != str(session.view_area):
		close_shelf_numbers()
		return
	# Walking off puts the numbers away.
	if world.player != null and world.player.global_position.distance_to(piece["pos"]) > SHELF_LEAVE:
		close_shelf_numbers()
		return
	session._ensure_boards(piece)
	var boards: Array = piece["display"].get("boards", [])
	var carrying := false
	var box_item := ""
	if session.carried_box != "":
		var box: Dictionary = session.get_delivery(session.carried_box)
		carrying = str(box.get("kind", "")) == "stock"
		box_item = str(box.get("item", ""))
	var sig := "%s|%d|%s" % [shelf_number_id, boards.size(), box_item if carrying else "hand"]
	for board in boards:
		sig += "|%d|%d|%s" % [int(board.get("qty", 0)), int(board.get("pending", 0)), str(board.get("item", ""))]
	if sig != shelf_number_sig:
		shelf_number_sig = sig
		_build_shelf_rows(boards, carrying, box_item)
	shelf_numbers.visible = true
	# Boards sit close together on screen from a distance, so the buttons form one column
	# that follows the shelf with a fixed gap instead of sitting on each board.
	var placed: Array = []
	var sum_x := 0.0
	for row in shelf_rows:
		var i := int(row["board"])
		var number: Button = row["number"]
		var back: Button = row["back"]
		var at: Vector3 = session._good_world(piece, session.good_local(piece, i, 0))
		at.y += 0.42
		if world.cam.is_position_behind(at):
			number.visible = false
			back.visible = false
			(row["note"] as Label).visible = false
			continue
		var screen: Vector2 = world.cam.unproject_position(at)
		sum_x += screen.x
		placed.append({"row": row, "y": screen.y})
	if placed.is_empty():
		return
	placed.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["y"]) < float(b["y"]))
	var view: Vector2 = get_viewport().get_visible_rect().size
	# With empty hands each number has a line above it saying what is there.
	var gap := 66.0 if carrying else 92.0
	# Never over the stick, the goal card or the buttons at the right.
	var x := clampf(sum_x / placed.size() - 26.0, 24.0 + MoveStick.WIDE + 74.0, view.x - 400.0)
	var mid := 0.0
	for entry in placed:
		mid += float(entry["y"])
	mid /= placed.size()
	var top := clampf(mid - gap * (placed.size() - 1) * 0.5 - 26.0, 150.0, maxf(150.0, view.y - gap * placed.size() - 8.0))
	for k in placed.size():
		var row: Dictionary = placed[k]["row"]
		var i := int(row["board"])
		var number: Button = row["number"]
		var back: Button = row["back"]
		number.visible = true
		number.position = Vector2(x, top + gap * k)
		var show_back := not carrying and i < boards.size() and int(boards[i].get("qty", 0)) > 0
		back.visible = show_back
		if show_back:
			back.position = number.position + Vector2(66, 0)
		var note: Label = row["note"]
		note.visible = note.text != ""
		if carrying:
			note.position = number.position + Vector2(66, 12)
		else:
			note.position = number.position + Vector2(0, -34)
		if i == shelf_info_board:
			number.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
			_layout_shelf_info(number.position + Vector2(0, 26))

func _build_shelf_rows(boards: Array, carrying: bool, box_item: String = "") -> void:
	var old: Array = shelf_numbers.get_children()
	for child in old:
		shelf_numbers.remove_child(child)
		child.queue_free()
	shelf_rows = []
	for i in boards.size():
		var number := Button.new()
		number.text = str(i + 1)
		number.custom_minimum_size = Vector2(56, 56)
		number.add_theme_font_size_override("font_size", 22)
		number.pressed.connect(_press_shelf_number.bind(i))
		shelf_numbers.add_child(number)
		var refusal: String = session.board_refusal(box_item, boards[i]) if carrying else ""
		var note := Label.new()
		note.name = "shelf_note_%d" % i
		note.mouse_filter = Control.MOUSE_FILTER_IGNORE
		note.add_theme_font_size_override("font_size", 16)
		note.add_theme_color_override("font_color", Color(1.0, 0.8, 0.74))
		var note_box := StyleBoxFlat.new()
		note_box.bg_color = Color(0.32, 0.08, 0.07, 0.9)
		note_box.set_corner_radius_all(6)
		note_box.content_margin_left = 8
		note_box.content_margin_right = 8
		note_box.content_margin_top = 4
		note_box.content_margin_bottom = 4
		note.add_theme_stylebox_override("normal", note_box)
		note.visible = false
		if refusal != "":
			number.disabled = true
			number.tooltip_text = refusal
			var shut := StyleBoxFlat.new()
			shut.bg_color = Color(0.42, 0.1, 0.09, 0.92)
			shut.border_color = Color(0.9, 0.36, 0.3)
			shut.set_border_width_all(2)
			shut.set_corner_radius_all(6)
			number.add_theme_stylebox_override("disabled", shut)
			number.add_theme_color_override("font_disabled_color", Color(1.0, 0.72, 0.66))
			note.text = _short_refusal(box_item, boards[i])
		elif carrying:
			for state in ["normal", "hover", "pressed"]:
				var open := StyleBoxFlat.new()
				open.bg_color = Color(0.12, 0.26, 0.14, 0.92) if state == "normal" else Color(0.18, 0.38, 0.2, 0.95)
				open.border_color = Color(0.55, 0.9, 0.5)
				open.set_border_width_all(2)
				open.set_corner_radius_all(6)
				number.add_theme_stylebox_override(state, open)
			note.text = "Put it here"
			note.add_theme_color_override("font_color", Color(0.8, 1.0, 0.76))
			note_box.bg_color = Color(0.1, 0.2, 0.11, 0.9)
		elif not carrying:
			var listed := str(boards[i].get("item", ""))
			var qty := int(boards[i].get("qty", 0))
			if listed != "" and qty > 0:
				var name := str(session.content["items"].get(session._base(listed), {}).get("name", listed))
				note.text = "%s %d/%d" % [name, qty, session.BOARD_LIMIT]
				note.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
				note_box.bg_color = Color(0.11, 0.09, 0.08, 0.9)
				number.tooltip_text = note.text
		shelf_numbers.add_child(note)
		var back := Button.new()
		back.text = "Return"
		back.custom_minimum_size = Vector2(100, 56)
		back.visible = not carrying and int(boards[i].get("qty", 0)) > 0
		back.pressed.connect(_press_shelf_return.bind(i))
		shelf_numbers.add_child(back)
		shelf_rows.append({"board": i, "number": number, "back": back, "note": note})

func _short_refusal(box_item: String, board: Dictionary) -> String:
	if not session._bought_in_boxes(box_item):
		return "Not for shelves"
	var listed := str(board.get("item", ""))
	var used := int(board.get("qty", 0)) + int(board.get("pending", 0))
	if listed != "" and listed != box_item and used > 0:
		var name := str(session.content["items"].get(listed, {}).get("name", listed))
		return "Has %s" % name
	return "Full"

func _press_shelf_number(board_i: int) -> void:
	if shelf_number_id == "":
		return
	if session.carried_box == "":
		if shelf_info_board == board_i and shelf_info.visible:
			_close_shelf_info()
		else:
			shelf_info_board = board_i
			shelf_info_sig = ""
		return
	var box: Dictionary = session.get_delivery(session.carried_box)
	if str(box.get("kind", "")) != "stock":
		return
	world.stock_chosen_board(shelf_number_id, board_i)

func _close_shelf_info() -> void:
	shelf_info_board = -1
	shelf_info_sig = ""
	if shelf_info != null:
		shelf_info.visible = false

func _shelf_info_board() -> Dictionary:
	var piece: Dictionary = session.get_piece(shelf_number_id)
	if piece.is_empty() or not piece.has("display"):
		return {}
	var boards: Array = piece["display"].get("boards", [])
	if shelf_info_board < 0 or shelf_info_board >= boards.size():
		return {}
	return boards[shelf_info_board]

# Rebuilt only when what it shows changes, and placed beside the number column.
func _layout_shelf_info(anchor: Vector2) -> void:
	if shelf_info == null:
		return
	if shelf_info_board < 0 or session.carried_box != "" or shelf_number_id == "":
		shelf_info.visible = false
		return
	var board := _shelf_info_board()
	if board.is_empty():
		_close_shelf_info()
		return
	var item := str(board.get("item", ""))
	var qty := int(board.get("qty", 0))
	if qty <= 0:
		item = ""
	var sig := "%s|%d|%s|%d|%d" % [shelf_number_id, shelf_info_board, item, qty, session.price_of(item) if item != "" else 0]
	if sig != shelf_info_sig:
		shelf_info_sig = sig
		_build_shelf_info(item, qty)
	shelf_info.visible = true
	var view := get_viewport().get_visible_rect().size
	shelf_info.reset_size()
	var size := shelf_info.get_combined_minimum_size()
	var x := anchor.x - size.x - 14.0
	if x < 8.0:
		x = anchor.x + 170.0
	shelf_info.position = Vector2(clampf(x, 8.0, view.x - size.x - 8.0), clampf(anchor.y - size.y * 0.5, 8.0, view.y - size.y - 8.0))

func _build_shelf_info(item: String, qty: int) -> void:
	for child in shelf_info.get_children():
		shelf_info.remove_child(child)
		child.queue_free()
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	box.custom_minimum_size = Vector2(300, 0)
	shelf_info.add_child(box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	box.add_child(head)
	var title := Label.new()
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var shut := _small("✕", _close_shelf_info)
	shut.custom_minimum_size = Vector2(44, 40)
	if item == "":
		title.text = "Shelf %d is empty" % (shelf_info_board + 1)
		head.add_child(title)
		head.add_child(shut)
		var hint := Label.new()
		hint.text = "Carry a box here and tap this number to stock it."
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.add_theme_color_override("font_color", Color(0.85, 0.82, 0.78))
		box.add_child(hint)
		return
	var spec: Dictionary = session.content["items"].get(session._base(item), {})
	var frame := _thumb_frame(world.good_thumb(session._base(item)))
	frame.custom_minimum_size = Vector2(96, 60)
	(frame.get_child(0) as Control).custom_minimum_size = Vector2(96, 60)
	head.add_child(frame)
	title.text = str(spec.get("name", item))
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.add_child(title)
	head.add_child(shut)
	var cost: int = session.wholesale_price(item)
	var fair: int = session.fair_price(item)
	var price: int = session.price_of(item)
	var facts := [
		"On shelf %d: %d/%d" % [shelf_info_board + 1, qty, session.BOARD_LIMIT],
		"Costs %d gold each to order (%d gold a box)" % [cost, session.box_price(session._base(item))],
		"Fair price: %d gold" % fair,
		"You earn %d gold on each at your price" % (price - cost),
	]
	for line in facts:
		var l := Label.new()
		l.text = line
		l.add_theme_font_size_override("font_size", 16)
		l.add_theme_color_override("font_color", Color(0.85, 0.82, 0.78))
		box.add_child(l)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	var label := Label.new()
	label.text = "Price"
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	row.add_child(label)
	var field := LineEdit.new()
	field.name = "PriceField"
	field.text = str(price)
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.custom_minimum_size = Vector2(84, 48)
	field.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	field.add_theme_font_size_override("font_size", 20)
	var down := _small("◀", _nudge_shelf_price.bind(item, -1))
	down.name = "PriceDown"
	down.custom_minimum_size = Vector2(52, 48)
	var up := _small("▶", _nudge_shelf_price.bind(item, 1))
	up.name = "PriceUp"
	up.custom_minimum_size = Vector2(52, 48)
	field.text_submitted.connect(func(text: String) -> void: _type_shelf_price(item, text))
	field.focus_exited.connect(func() -> void: _type_shelf_price(item, field.text))
	row.add_child(down)
	row.add_child(field)
	row.add_child(up)
	var gold := Label.new()
	gold.text = "g"
	gold.add_theme_font_size_override("font_size", 18)
	gold.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	row.add_child(gold)

func _nudge_shelf_price(item: String, step: int) -> void:
	_set_shelf_price(item, session.price_of(item) + step)

func _type_shelf_price(item: String, text: String) -> void:
	var digits := text.strip_edges()
	if not digits.is_valid_int():
		shelf_info_sig = ""
		return
	if int(digits) != session.price_of(item):
		_set_shelf_price(item, int(digits))

func _set_shelf_price(item: String, price: int) -> void:
	var res: String = session.set_price(item, maxi(1, price))
	if res == "below cost":
		toast("That is too far below what %s is worth." % str(session.content["items"].get(session._base(item), {}).get("name", item)))
	shelf_info_sig = ""

func _press_shelf_return(board_i: int) -> void:
	var res: Dictionary = session.return_board(shelf_number_id, board_i)
	if bool(res.get("ok", false)):
		var spec: Dictionary = session.content["items"].get(str(res.get("item", "")), {})
		toast("Boxed %d %s." % [int(res.get("qty", 0)), str(spec.get("name", "items"))])
	else:
		toast(str(res.get("error", "That shelf can't be boxed.")))
	shelf_number_sig = ""

func _counter_card() -> void:
	counter_card = PanelContainer.new()
	counter_card.visible = false
	counter_card.position = Vector2(8, 118)
	counter_card.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.09, 0.08, 0.94)
	style.set_corner_radius_all(8)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	counter_card.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	counter_card.add_child(box)
	counter_label = Label.new()
	counter_label.custom_minimum_size = Vector2(280, 0)
	counter_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	counter_label.add_theme_font_size_override("font_size", 16)
	counter_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	box.add_child(counter_label)
	var pay := Button.new()
	pay.text = "Take payment"
	pay.custom_minimum_size = Vector2(160, 40)
	pay.pressed.connect(_take_payment)
	box.add_child(pay)
	add_child(counter_card)

func _company_card() -> void:
	company_card = PanelContainer.new()
	company_card.visible = false
	company_card.position = Vector2(8, 118)
	company_card.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.12, 0.11, 0.94)
	style.set_corner_radius_all(8)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	company_card.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	company_card.add_child(box)
	company_label = Label.new()
	company_label.custom_minimum_size = Vector2(260, 0)
	company_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	company_label.add_theme_font_size_override("font_size", 16)
	company_label.add_theme_color_override("font_color", Color(0.93, 0.95, 0.9))
	box.add_child(company_label)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	box.add_child(row)
	var talk := Button.new()
	talk.text = "Talk"
	talk.custom_minimum_size = Vector2(84, 40)
	talk.pressed.connect(_talk_spirit)
	row.add_child(talk)
	var gift := Button.new()
	gift.text = "Give gift"
	gift.custom_minimum_size = Vector2(110, 40)
	gift.pressed.connect(_gift_spirit)
	row.add_child(gift)
	company_follow = Button.new()
	company_follow.text = "Follow"
	company_follow.custom_minimum_size = Vector2(96, 40)
	company_follow.pressed.connect(_toggle_follow)
	row.add_child(company_follow)
	add_child(company_card)

func _near_spirit() -> Dictionary:
	return session.get_worker(session.nearest_spirit())

func _talk_spirit() -> void:
	var w := _near_spirit()
	if w.is_empty():
		return
	var res: String = session.greet_spirit(str(w["id"]))
	if res == "ok" or res == "soon":
		toast(str(w.get("say", "They look over.")))
	else:
		toast("Step closer.")

func _gift_spirit() -> void:
	var w := _near_spirit()
	if w.is_empty():
		return
	var res: String = session.gift_spirit(str(w["id"]))
	if res == "ok":
		toast(str(w.get("say", "They take the gift.")))
	elif res == "none":
		toast("No fitting gift is in a chest.")
	else:
		toast("Step closer.")

func _toggle_follow() -> void:
	var w := _near_spirit()
	if w.is_empty():
		return
	var res := "quiet"
	if str(w.get("job", "")) == "follow":
		res = session.dismiss_follow(str(w["id"]))
	else:
		res = session.invite_follow(str(w["id"]))
	if res == "ok":
		toast(str(w.get("say", w["name"])))
	elif res == "busy":
		toast("%s still has a job. Clear it first." % str(w["name"]))
	else:
		toast(res)

func _refresh_company() -> void:
	if company_card == null:
		return
	var show: bool = session.view_area != "expedition" and not world.edit_mode and not menu_open() and session.nearest_spirit() != ""
	if counter_card != null and counter_card.visible:
		show = false
	company_card.visible = show
	if not show:
		return
	var w := _near_spirit()
	if w.is_empty():
		company_card.visible = false
		return
	var text := "%s\n%s" % [str(w["name"]), session.company_blurb(w)]
	company_label.text = text
	company_follow.text = "Stay" if str(w.get("job", "")) == "follow" else "Follow"

func _take_payment() -> void:
	var paid: String = session.ring_checkout()
	if paid == "ok":
		toast("Payment taken.")
	elif paid == "empty":
		toast("Nobody is ready to pay.")
	elif paid == "counter":
		toast("Stand at the counter.")
	else:
		toast(paid)

func _refresh_counter() -> void:
	if counter_card == null:
		return
	var show: bool = session.view_area == "shop" and session.player_at_counter() and session.checkout_waiting()
	counter_card.visible = show and not world.edit_mode and not menu_open()
	if not counter_card.visible:
		return
	counter_label.text = session.checkout_text()

func _alerts() -> void:
	# The log sits on a dark backdrop that grows with the text, so it reads over a bright floor.
	alerts_box = PanelContainer.new()
	alerts_box.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	alerts_box.offset_left = -340
	alerts_box.offset_top = 100
	alerts_box.offset_right = -12
	alerts_box.offset_bottom = 100
	alerts_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	alerts_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var alert_style := StyleBoxFlat.new()
	alert_style.bg_color = Color(0.09, 0.07, 0.06, 0.8)
	alert_style.set_corner_radius_all(6)
	alert_style.content_margin_left = 8
	alert_style.content_margin_right = 8
	alert_style.content_margin_top = 4
	alert_style.content_margin_bottom = 4
	alerts_box.add_theme_stylebox_override("panel", alert_style)
	add_child(alerts_box)
	alerts = Label.new()
	alerts.custom_minimum_size.x = 316
	alerts.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	alerts.max_lines_visible = 8
	alerts.add_theme_font_size_override("font_size", 17)
	alerts.add_theme_constant_override("outline_size", 5)
	alerts.add_theme_color_override("font_outline_color", Color(0.12, 0.08, 0.05, 0.9))
	alerts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	alerts.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	alerts_box.add_child(alerts)

func _dark_panel(panel: Control) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.09, 0.08, 1)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)

func _notebook() -> void:
	notebook = Panel.new()
	notebook.set_anchors_preset(Control.PRESET_FULL_RECT)
	notebook.offset_left = 24 + MoveStick.WIDE + 16
	notebook.offset_top = PANEL_TOP
	notebook.offset_right = -16
	notebook.offset_bottom = PANEL_BOTTOM
	notebook.visible = false
	_dark_panel(notebook)
	add_child(notebook)
	var tabs := HBoxContainer.new()
	tabs.position = Vector2(14, 12)
	tabs.add_theme_constant_override("separation", 8)
	notebook.add_child(tabs)
	for page in ["overview", "stock", "research", "prices"]:
		var tab := _small("My goods" if page == "overview" else str(page).capitalize(), _show_page.bind(str(page)))
		tab.custom_minimum_size = Vector2(130, 50)
		tab.toggle_mode = true
		tabs.add_child(tab)
		pages[page] = tab
	var close := _small("Close", func() -> void: notebook.visible = false)
	close.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	close.offset_left = -126
	close.offset_top = 12
	close.offset_right = -14
	close.offset_bottom = 62
	notebook.add_child(close)
	var page_scroll := ScrollContainer.new()
	page_scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	page_scroll.offset_left = 16
	page_scroll.offset_top = 74
	page_scroll.offset_right = -10
	page_scroll.offset_bottom = -12
	page_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	notebook.add_child(page_scroll)
	page_box = VBoxContainer.new()
	page_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_box.add_theme_constant_override("separation", 10)
	page_scroll.add_child(page_box)

func _build_rail() -> void:
	build_scroll = ScrollContainer.new()
	build_scroll.position = Vector2(8, 96)
	build_scroll.size = Vector2(188, 460)
	build_scroll.visible = false
	add_child(build_scroll)
	build_rail = VBoxContainer.new()
	build_rail.custom_minimum_size.x = 170
	build_scroll.add_child(build_rail)

func _pause() -> void:
	pause_panel = Panel.new()
	pause_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_panel.visible = false
	var shade := StyleBoxFlat.new()
	shade.bg_color = Color(0.06, 0.05, 0.045, 0.86)
	pause_panel.add_theme_stylebox_override("panel", shade)
	add_child(pause_panel)
	pause_box = VBoxContainer.new()
	pause_box.set_anchors_preset(Control.PRESET_CENTER)
	pause_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	pause_box.grow_vertical = Control.GROW_DIRECTION_BOTH
	pause_box.custom_minimum_size = Vector2(520, 0)
	pause_box.add_theme_constant_override("separation", 12)
	pause_panel.add_child(pause_box)
	_pause_main()

func _pause_clear(title: String, note: String = "") -> void:
	for child in pause_box.get_children():
		pause_box.remove_child(child)
		child.queue_free()
	var head := _caption(title)
	head.add_theme_font_size_override("font_size", 32)
	pause_box.add_child(head)
	if note != "":
		var line := _line(note)
		line.add_theme_font_size_override("font_size", 19)
		line.custom_minimum_size = Vector2(520, 0)
		pause_box.add_child(line)

func _pause_button(text: String, cb: Callable) -> Button:
	var b := _small(text, cb)
	b.custom_minimum_size = Vector2(0, 58)
	b.add_theme_font_size_override("font_size", 21)
	pause_box.add_child(b)
	return b

func _pause_main() -> void:
	_pause_clear("Paused", "The game saves by itself while you play.")
	_pause_button("Resume", func() -> void: show_pause(false))
	_pause_button("Save", _pause_save)
	var day: int = Game.kept_day()
	if day >= 0:
		_pause_button("Go back to an older save", _pause_load)
	_pause_button("Settings", _pause_settings)
	_pause_button("Main menu", func() -> void: world.leave_to_menu())
	_pause_button("Quit", func() -> void:
		Game.stop_autosave()
		world.get_tree().quit()
	)
	var about := _line("Version %s" % ProjectSettings.get_setting("application/config/version"))
	about.add_theme_color_override("font_color", Color(0.62, 0.58, 0.53))
	pause_box.add_child(about)

func _pause_save() -> void:
	if not session.combat.is_empty():
		_pause_clear("Not during a fight", "You can save as soon as the fight is over.")
	elif Game.keep_save():
		_pause_clear("Saved", "You can come back to this moment from the menu whenever you like.")
	else:
		_pause_clear("That did not save", "The phone may be full. Free up some space and try again.")
	_pause_button("Back", _pause_main)

func _pause_load() -> void:
	var day: int = Game.kept_day()
	var when := "before your first day" if day == 0 else "on day %d" % day
	_pause_clear("Go back?", "This opens the save you made %s. What you did after it is lost." % when)
	_pause_button("Go back to it", func() -> void: world.reload_from(Game.kept_path()))
	_pause_button("Stay here", _pause_main)

func _pause_settings() -> void:
	_pause_clear("Settings")
	pause_box.add_child(SettingsRows.build())
	if str(session.guide.get("step", "done")) != "done":
		_pause_button("Hide the tips", func() -> void:
			session.skip_guide()
			_pause_settings()
		)
	_pause_button("Free shop level", func() -> void:
		var level: int = session.raise_level()
		_pause_clear("Shop level %d" % level, "A new spirit is waiting to join you.")
		_pause_button("Back", _pause_main)
	)
	_pause_button("Back", _pause_main)

func _map() -> void:
	map_panel = Panel.new()
	map_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_panel.offset_left = 24 + MoveStick.WIDE + 16
	map_panel.offset_top = PANEL_TOP
	map_panel.offset_right = -16
	map_panel.offset_bottom = PANEL_BOTTOM
	map_panel.visible = false
	_dark_panel(map_panel)
	add_child(map_panel)

func _combat() -> void:
	combat_box = VBoxContainer.new()
	combat_box.position = Vector2(16, 118)
	# The lines wrap, so without a width of its own the box shrinks to one
	# letter across and the fight status runs down the screen.
	combat_box.custom_minimum_size = Vector2(COMBAT_BOX_WIDE, 0)
	combat_box.visible = false
	combat_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	combat_box.add_theme_constant_override("separation", 6)
	add_child(combat_box)

func _touch() -> void:
	var stick := MoveStick.new()
	stick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	stick.offset_left = 24
	stick.offset_bottom = -50
	stick.offset_right = 24 + MoveStick.WIDE
	stick.offset_top = -50 - MoveStick.REACH
	add_child(stick)
	# Walking around: one big Use button, with what it will do written above it.
	walk_pad = _pad()
	carry_label = _pad_label(CREAM)
	walk_pad.add_child(carry_label)
	use_label = _pad_label(GOLD)
	walk_pad.add_child(use_label)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 8)
	walk_pad.add_child(row)
	touch_row = row
	purify_button = _hold("Purify", "purify", Vector2(130, 84))
	purify_button.visible = false
	row.add_child(purify_button)
	var door_b := _small("Door", func() -> void: world.press_door())
	door_b.custom_minimum_size = Vector2(96, 64)
	door_b.size_flags_vertical = Control.SIZE_SHRINK_END
	row.add_child(door_b)
	row.add_child(_hold("Jump", "jump", Vector2(96, 64)))
	# Use is the E key for a finger. The summoning circle, the deposit square,
	# a customer's question and the end of a fight have no other touch control.
	var use := _hold("Use", "interact", Vector2(150, 92))
	use.add_theme_font_size_override("font_size", 26)
	row.add_child(use)
	# Fighting: only there while a fight is on.
	fight_pad = _pad()
	fight_pad.visible = false
	var moves := HBoxContainer.new()
	moves.alignment = BoxContainer.ALIGNMENT_END
	moves.add_theme_constant_override("separation", 8)
	fight_pad.add_child(moves)
	for i in 3:
		var b := _hold(str(i + 1), "ability_%d" % (i + 1), Vector2(168, 74))
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size", 17)
		moves.add_child(b)
		move_buttons.append(b)
	var hits := HBoxContainer.new()
	hits.alignment = BoxContainer.ALIGNMENT_END
	hits.add_theme_constant_override("separation", 8)
	fight_pad.add_child(hits)
	switch_button = _hold("Next spirit", "switch_spirit", Vector2(150, 84))
	hits.add_child(switch_button)
	hits.add_child(_hold("Dodge", "dodge", Vector2(130, 84)))
	var attack := _hold("Attack", "attack", Vector2(168, 84))
	attack.add_theme_font_size_override("font_size", 24)
	hits.add_child(attack)

func _pad() -> VBoxContainer:
	var pad := VBoxContainer.new()
	pad.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	pad.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	pad.grow_vertical = Control.GROW_DIRECTION_BEGIN
	pad.offset_right = -16
	pad.offset_bottom = -14
	pad.alignment = BoxContainer.ALIGNMENT_END
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_theme_constant_override("separation", 8)
	add_child(pad)
	return pad

func _pad_label(color: Color) -> Label:
	var l := Label.new()
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.size_flags_horizontal = Control.SIZE_SHRINK_END
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", 20)
	l.add_theme_color_override("font_color", color)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.11, 0.09, 0.08, 0.82)
	back.set_corner_radius_all(6)
	back.content_margin_left = 12
	back.content_margin_right = 12
	back.content_margin_top = 4
	back.content_margin_bottom = 4
	l.add_theme_stylebox_override("normal", back)
	l.visible = false
	return l

func _refresh_pads() -> void:
	var fighting := bool(session.combat.get("active", false))
	var busy: bool = menu_open() or report_panel.visible or spirit_picker.visible or world.edit_mode
	walk_pad.visible = not fighting and not busy
	fight_pad.visible = fighting
	if walk_pad.visible:
		var what: String = world.use_hint()
		use_label.text = what
		use_label.visible = what != ""
		var held: Dictionary = session.get_delivery(session.carried_box) if session.carried_box != "" else {}
		carry_label.visible = not held.is_empty()
		if not held.is_empty():
			if str(held.get("kind", "")) == "stock":
				carry_label.text = "In your box: %s %d/%d" % [str(held.get("name", "goods")), int(held.get("qty", 0)), session.BOX_LIMIT]
			else:
				carry_label.text = "You are carrying: %s. Tap the floor to place it." % str(held.get("name", "a box"))
	var near_light: bool = session.view_area == "shop" and world.player != null and world.player.global_position.distance_to(session.switch_pos) < 4.0
	light_button.visible = near_light and not busy and not fighting
	light_button.text = "Turn light off" if session.day_running else "Turn light on"
	light_button.modulate = Color.WHITE if session.day_running else Color(1.0, 0.9, 0.6)

func _hold(text: String, action: String, big: Vector2 = Vector2(96, 64)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = big
	b.size_flags_vertical = Control.SIZE_SHRINK_END
	b.add_theme_font_size_override("font_size", 19)
	b.button_down.connect(func() -> void: Game.set_touch(action, true))
	b.button_up.connect(func() -> void: Game.set_touch(action, false))
	return b

# --- the first-day guide ---------------------------------------------------

func _guide_marker() -> void:
	guide_arrow = GuideArrow.new()
	guide_arrow.set_anchors_preset(Control.PRESET_FULL_RECT)
	guide_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(guide_arrow)

func _guide_box() -> void:
	guide_card = PanelContainer.new()
	guide_card.name = "GuideCard"
	guide_card.position = Vector2(8, 118)
	guide_card.custom_minimum_size = Vector2(384, 0)
	guide_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	guide_card.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.1, 0.08, 0.93)
	style.border_color = GOLD
	style.border_width_left = 5
	style.set_corner_radius_all(8)
	style.content_margin_left = 16
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 12
	guide_card.add_theme_stylebox_override("panel", style)
	add_child(guide_card)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 2)
	guide_card.add_child(box)
	guide_title = _caption("")
	guide_title.add_theme_font_size_override("font_size", 21)
	guide_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	guide_title.custom_minimum_size = Vector2(352, 0)
	guide_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(guide_title)
	guide_text = _line("")
	guide_text.add_theme_font_size_override("font_size", 17)
	guide_text.custom_minimum_size = Vector2(352, 0)
	guide_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(guide_text)

func _refresh_guide() -> void:
	var view: Dictionary = session.guide_view()
	var show: bool = not view.is_empty() and session.combat.is_empty() and not world.edit_mode and not menu_open() and not spirit_picker.visible and not report_panel.visible
	guide_card.visible = show
	guide_arrow.visible = show and view.has("target") and world.cam != null
	if show:
		if guide_title.text != str(view["title"]) or guide_text.text != str(view["text"]):
			guide_title.text = str(view["title"])
			guide_text.text = str(view["text"])
			guide_card.reset_size()
		if guide_arrow.visible:
			guide_arrow.point_at(world.cam, view["target"], world.player.global_position)
	# The cards for a customer or a spirit close by sit right under it.
	var under := guide_card.position.y + guide_card.size.y + 8.0 if show else 118.0
	counter_card.position.y = under
	company_card.position.y = under

# --- the ending ------------------------------------------------------------

func _ending() -> void:
	ending_panel = PanelContainer.new()
	ending_panel.set_anchors_preset(Control.PRESET_CENTER)
	ending_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	ending_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	ending_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.1, 0.08, 0.98)
	style.border_color = GOLD
	style.set_border_width_all(3)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(28)
	ending_panel.add_theme_stylebox_override("panel", style)
	add_child(ending_panel)

func _refresh_ending() -> void:
	if ending_panel.visible or bool(session.guide.get("ending_seen", false)) or not session.combat.is_empty() or not session.all_guardians_beaten():
		return
	session.guide["ending_seen"] = true
	for child in ending_panel.get_children():
		child.queue_free()
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	ending_panel.add_child(box)
	var head := _caption("You did it!")
	head.add_theme_font_size_override("font_size", 38)
	box.add_child(head)
	var sold := 0
	for item in session.stats["sold"].keys():
		sold += int(session.stats["sold"][item])
	var story := _line("All five guardians are beaten and the spirit world is safe.\n\nYou started with an empty shop. Now it is level %d, with %d spirits, %d things sold and %d days open.\n\nThe shop is yours to keep running for as long as you like." % [session.shop_level, session.owned.size(), sold, session.day_number])
	story.add_theme_font_size_override("font_size", 21)
	story.custom_minimum_size = Vector2(620, 0)
	box.add_child(story)
	var on := _small("Keep playing", func() -> void: ending_panel.visible = false)
	on.custom_minimum_size = Vector2(0, 60)
	on.add_theme_font_size_override("font_size", 22)
	box.add_child(on)
	ending_panel.visible = true
	spirit_picker.visible = false
	ending_panel.move_to_front()

func _refresh_purify() -> void:
	if purify_button == null:
		return
	var near: String = str(session.nearest_corrupted())
	purify_button.visible = near != ""
	if float(session.purify_t) > 0.0:
		var pct: int = int(float(session.purify_t) / float(session.PURIFY_SECONDS) * 100.0)
		purify_button.text = "Purify %d%%" % pct
	else:
		purify_button.text = "Purify"

func _refresh_board_badge() -> void:
	if board_button == null or board_badge_panel == null or board_badge == null:
		return
	var ready: int = session.commission_ready_count()
	if ready <= 0:
		board_button.modulate = Color.WHITE
		board_badge_panel.visible = false
		board_badge.text = ""
		return
	board_button.modulate = Color(1.0, 0.82, 0.35)
	board_badge_panel.visible = true
	board_badge.text = str(ready)

func _small(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(72, 36)
	b.pressed.connect(cb)
	return b

func _caption(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	return l

func _edit_ui() -> void:
	rotate_button = Button.new()
	rotate_button.text = "Rotate"
	rotate_button.custom_minimum_size = Vector2(96, 44)
	rotate_button.visible = false
	rotate_button.pressed.connect(func() -> void: world.rotate_selected_shelf())
	add_child(rotate_button)
	edit_confirm = Panel.new()
	edit_confirm.position = Vector2(390, 240)
	edit_confirm.size = Vector2(460, 188)
	edit_confirm.visible = false
	add_child(edit_confirm)
	var box := VBoxContainer.new()
	box.position = Vector2(18, 16)
	box.custom_minimum_size = Vector2(424, 156)
	edit_confirm.add_child(box)
	var ask := _caption("Keep these shelf changes?")
	ask.add_theme_font_size_override("font_size", 22)
	box.add_child(ask)
	var note := Label.new()
	note.text = "Yes leaves the shelves where you moved them. No puts them back."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size = Vector2(420, 48)
	note.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	box.add_child(note)
	var choices := HBoxContainer.new()
	choices.add_theme_constant_override("separation", 8)
	box.add_child(choices)
	var yes := _small("Yes", func() -> void: world.finish_edit(true))
	yes.custom_minimum_size = Vector2(120, 44)
	var no := _small("No", func() -> void: world.finish_edit(false))
	no.custom_minimum_size = Vector2(120, 44)
	choices.add_child(yes)
	choices.add_child(no)

func place_rotate(screen: Vector2, show: bool) -> void:
	if rotate_button == null:
		return
	if not show or screen.x < -100.0:
		rotate_button.visible = false
		return
	rotate_button.visible = true
	var sz := rotate_button.size
	if sz.x < 8.0:
		sz = rotate_button.custom_minimum_size
	var view := get_viewport().get_visible_rect().size
	var x := clampf(screen.x - sz.x * 0.5, 8.0, maxf(8.0, view.x - sz.x - 8.0))
	var y := clampf(screen.y - sz.y - 12.0, 92.0, maxf(92.0, view.y - sz.y - 8.0))
	rotate_button.position = Vector2(x, y)

func edit_confirm_open() -> bool:
	return edit_confirm != null and edit_confirm.visible

func show_edit_confirm(on: bool) -> void:
	if edit_confirm != null:
		edit_confirm.visible = on
	if on and rotate_button != null:
		rotate_button.visible = false

func show_pause(on: bool) -> void:
	world.paused = on
	pause_panel.visible = on
	if on:
		_pause_main()
		# Gather, the Board, the spirit picker and the other panels built after
		# this one would draw over it and take the taps meant for Resume and Save.
		pause_panel.move_to_front()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func toggle_map() -> void:
	map_panel.visible = not map_panel.visible
	if map_panel.visible:
		_only_menu(map_panel)
	map_dirty = true

# The menus share the middle of the screen and the later-built ones draw over
# the earlier ones, so opening one puts the rest away.
func _only_menu(keep: Control) -> void:
	if keep != catalog:
		catalog.visible = false
	if keep != gather_panel:
		gather_panel.visible = false
	if keep != board_panel:
		board_panel.visible = false
	if keep != notebook:
		notebook.visible = false
	if keep != map_panel:
		map_panel.visible = false
	if keep != stove_panel:
		close_stove()
	if keep != craft_panel:
		close_craft()
	if keep != profile_panel:
		close_profiles()
	if keep != storage_panel:
		close_storage()
	if keep != farm_panel:
		close_farm()

func toast_text(text: String) -> void:
	toast(text)

func toast(text: String) -> void:
	# The rules answer in short notes; on the screen they read as sentences.
	if text == "not enough gold":
		text = "You don't have enough gold."
	elif text != "" and text[0] != text[0].to_upper():
		text = text[0].to_upper() + text.substr(1) + ("" if text.right(1) in [".", "!", "?"] else ".")
	if toast_label != null:
		toast_label.text = text
		toast_label.visible = text != ""
		toast_label.reset_size()
		var view := get_viewport().get_visible_rect().size
		var wide := toast_label.get_combined_minimum_size().x
		# Between the stick and the buttons at the lower right, a little up from
		# the edge, where it covers nothing.
		toast_label.position = Vector2(clampf(view.x * 0.5 - wide * 0.5, 24.0 + MoveStick.WIDE, maxf(24.0 + MoveStick.WIDE, view.x - wide - 16.0)), view.y - 190.0)
		toast_label.move_to_front()
		toast_left = TOAST_SECONDS

func _toggle_book() -> void:
	notebook.visible = not notebook.visible
	if notebook.visible:
		_only_menu(notebook)
		_show_page(current_page)

func _menu_scrim() -> void:
	menu_scrim = Control.new()
	menu_scrim.name = "menu_scrim"
	menu_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	menu_scrim.visible = false
	menu_scrim.gui_input.connect(_scrim_input)
	add_child(menu_scrim)
	move_child(menu_scrim, 0)

func _menus() -> Array:
	return [catalog, gather_panel, board_panel, stove_panel, craft_panel, profile_panel, notebook, map_panel, storage_panel, farm_panel]

func menu_open() -> bool:
	for panel in _menus():
		if panel != null and (panel as Control).visible:
			return true
	return false

func close_menus() -> void:
	catalog.visible = false
	gather_panel.visible = false
	board_panel.visible = false
	notebook.visible = false
	map_panel.visible = false
	close_stove()
	close_craft()
	close_profiles()
	close_storage()
	close_farm()

func _scrim_input(event: InputEvent) -> void:
	var press: bool = (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed)
	if not press:
		return
	menu_scrim.accept_event()
	close_menus()
	# Left click is also attack, polled after this event. Keep the scrim up for
	# a few frames so the world still sees the pointer over the UI and ignores it.
	scrim_grace = 3

func _process(delta: float) -> void:
	if menu_scrim != null:
		if scrim_grace > 0:
			scrim_grace -= 1
		menu_scrim.visible = menu_open() or scrim_grace > 0
	if toast_left > 0.0:
		toast_left -= delta
		if toast_left <= 0.0 and toast_label != null:
			toast_label.visible = false

func _area_name(area: String) -> String:
	if area == "shop":
		return "Shop"
	if area == "expedition":
		return "Fight"
	return str(session.content.get("regions", {}).get(area, {}).get("name", area.capitalize()))

func refresh() -> void:
	var area := str(session.view_area)
	var fighting := bool(session.combat.get("active", false))
	leave_button.visible = area != "shop" and area != "expedition" and not fighting and not world.edit_mode and not menu_open()
	bar.text = "Gold %d      Level %d  (%d/%d)      Fame %d      %s" % [
		session.ledger.gold,
		session.shop_level,
		session.shop_xp,
		session._xp_need(),
		session.reputation,
		_area_name(area),
	]
	if clock_label != null:
		clock_label.text = session.clock_label()
		clock_label.add_theme_color_override("font_color", GOLD if session.light_on else CREAM)
	if edit_button != null:
		edit_button.modulate = Color(1.0, 0.78, 0.28) if world.edit_mode else Color(1, 1, 1)
	# Shop business waits while a fight is on.
	for b in top_row.get_children():
		(b as Control).visible = not fighting or b == menu_button
	_refresh_board_badge()
	_refresh_purify()
	_refresh_news()
	_refresh_build()
	_refresh_map()
	_refresh_combat()
	_refresh_catalog()
	_refresh_report()
	_refresh_fight_result()
	_refresh_ending()
	_refresh_guide()
	_layout_shelf_numbers()
	_refresh_counter()
	_refresh_company()
	_refresh_spirit_picker()
	_refresh_pads()
	_refresh_page()
	refresh_storage()
	refresh_gather()
	refresh_board()
	refresh_farm()
	refresh_craft()
	refresh_stove()
	refresh_profiles()

const NEWS_SECONDS := 9.0

# What needs the player now, then the last couple of things that happened.
# News goes away by itself; things to deal with stay until they are dealt with.
func _refresh_news() -> void:
	var lines: Array = []
	if world.edit_mode:
		lines.append("The shop is paused. Hold a shelf and drag it. Press Edit when you are done.")
	for row in session.problems.slice(0, 2):
		lines.append(str(row))
	if session.view_area == "shop":
		if session.checkout_waiting() and not session.player_at_counter() and session._shopkeeper_near() == null:
			lines.append("A customer is waiting to pay at the counter.")
		if str(session.nearest_corrupted()) != "":
			lines.append("Hold Purify to help this customer.")
		if session.shop_mess > 0:
			lines.append("The floor needs a sweep. Stand at the register and press Use.")
	if str(session.omen.get("state", "")) == "open":
		lines.append("Something strange: %s. Open the Board." % str(session.omen.get("name", "in the shop")))
	var last: String = str(session.messages.back()) if not session.messages.is_empty() else ""
	var sig := "%s|%s" % [last, session.messages.size()]
	if sig != news_sig:
		news_sig = sig
		news_left = NEWS_SECONDS
	news_left -= get_process_delta_time()
	if news_left > 0.0:
		for msg in session.messages.slice(maxi(0, session.messages.size() - 2), session.messages.size()):
			lines.append(str(msg))
	alerts.text = "\n".join(lines)
	alerts_box.visible = alerts.text != "" and not menu_open()
	alerts_box.reset_size()

func _refresh_build() -> void:
	var show_build: bool = world.build_mode
	build_rail.visible = show_build
	if build_scroll != null:
		build_scroll.visible = show_build
	if not show_build:
		return
	var sig: String = str(world._build_area()) + ":" + str(session.unlocked.size())
	if sig == build_sig:
		return
	build_sig = sig
	for child in build_rail.get_children():
		child.queue_free()
	var head := Label.new()
	head.text = session.view_area + " pieces"
	build_rail.add_child(head)
	var kinds: Array = session.content["pieces"].keys()
	kinds.sort()
	for kind in kinds:
		if str(kind) == "deposit":
			continue
		var spec: Dictionary = session.content["pieces"][kind]
		var areas: Array = spec.get("areas", [])
		if not areas.has(world._build_area()):
			continue
		if spec.has("unlock") and not session.unlocked.has(str(spec["unlock"])):
			continue
		var label := "%s (%d)" % [spec["name"], int(spec.get("cost", 0))]
		build_rail.add_child(_small(label, _pick_build.bind(str(kind))))

func _show_page(page: String) -> void:
	current_page = page
	if page_box == null:
		return
	for key in pages.keys():
		(pages[key] as Button).set_pressed_no_signal(str(key) == page)
	for child in page_box.get_children():
		page_box.remove_child(child)
		child.queue_free()
	page_sig = _page_signature()
	if page == "stock":
		_page_stock()
	elif page == "research":
		_page_research()
	elif page == "prices":
		_page_prices()
	else:
		_page_overview()

# The Research page keeps up with what is being studied while it is open.
func _page_signature() -> String:
	if current_page != "research":
		return current_page
	var bits: Array = [session.ledger.gold]
	for id in session.content["research"].keys():
		var view: Dictionary = session.research_view(str(id))
		bits.append("%s%s%d" % [view["state"], view["payable"], int(float(view["share"]) * 20.0)])
	return "|".join(bits)

func _refresh_page() -> void:
	if not notebook.visible or current_page != "research":
		return
	page_wait -= get_process_delta_time()
	if page_wait > 0.0:
		return
	page_wait = 0.4
	if _page_signature() != page_sig:
		_show_page(current_page)

func _page_overview() -> void:
	page_box.add_child(_caption("Everything you have, in chests and on shelves"))
	var counts := {}
	for loc in session.ledger.locations.keys():
		for item in session.ledger.locations[loc].keys():
			var base: String = str(session._base(str(item)))
			counts[base] = int(counts.get(base, 0)) + int(session.ledger.locations[loc][item])
	var keys: Array = counts.keys().filter(func(key: Variant) -> bool: return int(counts[key]) > 0)
	keys.sort_custom(func(a: Variant, b: Variant) -> bool: return _item_name(str(a)) < _item_name(str(b)))
	if keys.is_empty():
		page_box.add_child(_line("Nothing yet. Go through the glowing door and fill a box."))
		return
	var grid := HFlowContainer.new()
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	page_box.add_child(grid)
	for key in keys:
		var chip := _board_shell()
		chip.custom_minimum_size = Vector2(250, 0)
		chip.size_flags_horizontal = Control.SIZE_FILL
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var name_label := _line(_item_name(str(key)))
		name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		var many := _caption(str(int(counts[key])))
		many.add_theme_font_size_override("font_size", 20)
		row.add_child(many)
		chip.get_child(0).add_child(row)
		grid.add_child(chip)

func _page_stock() -> void:
	page_box.add_child(_caption("What each shelf should be filled with. Your restocker keeps it that way."))
	var n := 0
	for piece in session.pieces:
		if not piece.has("display"):
			continue
		n += 1
		var id := str(piece["id"])
		var current := str(piece["display"].get("item", ""))
		var card := _board_shell()
		var box := card.get_child(0) as VBoxContainer
		var held: Array = []
		for board in piece["display"].get("boards", []):
			if int(board.get("qty", 0)) > 0:
				held.append("%d %s" % [int(board["qty"]), _item_name(str(board["item"]))])
		var title := _line("%s %d: %s" % [piece["name"], n, ", ".join(held) if not held.is_empty() else "empty"])
		title.add_theme_font_size_override("font_size", 19)
		box.add_child(title)
		var pick := OptionButton.new()
		pick.custom_minimum_size = Vector2(280, 48)
		var goods: Array = session.shelf_goods()
		if current != "" and not goods.has(current):
			goods.append(current)
		for i in goods.size():
			pick.add_item(_item_name(str(goods[i])))
			pick.set_item_metadata(i, str(goods[i]))
			if str(goods[i]) == current:
				pick.select(i)
		var qty := Stepper.new(0, 24, float(piece["display"].get("target", 0)))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.add_child(_plain("Fill with"))
		row.add_child(pick)
		row.add_child(_plain("Keep"))
		row.add_child(qty)
		row.add_child(_small("Set shelf", _apply_shelf.bind(id, pick, qty)))
		box.add_child(row)
		page_box.add_child(card)

func _plain(text: String) -> Label:
	var l := _line(text)
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	return l

func _page_research() -> void:
	var intro := _line("Each study costs gold and materials once, and makes your shop better for good.")
	intro.add_theme_color_override("font_color", GOLD)
	page_box.add_child(intro)
	var groups := {}
	for id in session.content["research"].keys():
		var view: Dictionary = session.research_view(str(id))
		if not groups.has(view["branch"]):
			groups[view["branch"]] = []
		groups[view["branch"]].append(view)
	for branch in groups.keys():
		page_box.add_child(_caption(str(branch)))
		var flow := HFlowContainer.new()
		flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		flow.add_theme_constant_override("h_separation", 12)
		flow.add_theme_constant_override("v_separation", 12)
		page_box.add_child(flow)
		for view in groups[branch]:
			flow.add_child(_research_card(view))

func _research_card(view: Dictionary) -> PanelContainer:
	var card := _board_shell()
	card.custom_minimum_size = Vector2(326, 232)
	card.size_flags_horizontal = Control.SIZE_FILL
	var box := card.get_child(0) as VBoxContainer
	var state := str(view["state"])
	var title := _line(str(view["name"]))
	title.add_theme_font_size_override("font_size", 21)
	box.add_child(title)
	var about := _line(str(view["desc"]))
	about.custom_minimum_size = Vector2(300, 0)
	about.add_theme_color_override("font_color", GREEN)
	box.add_child(about)
	var pad := Control.new()
	pad.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if state == "done":
		box.add_child(pad)
		var done := _caption("Learned")
		done.add_theme_font_size_override("font_size", 20)
		box.add_child(done)
		return card
	if state == "active":
		box.add_child(pad)
		box.add_child(_caption("Studying now"))
		var meter := ProgressBar.new()
		meter.value = float(view["share"]) * 100.0
		meter.show_percentage = false
		meter.custom_minimum_size = Vector2(0, 20)
		box.add_child(meter)
		return card
	var needs := HFlowContainer.new()
	needs.add_theme_constant_override("h_separation", 14)
	needs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for row in view["needs"]:
		var enough := int(row["have"]) >= int(row["need"])
		var need := _plain("%d %s" % [int(row["need"]), row["name"]] if enough else "%d %s (you have %d)" % [int(row["need"]), row["name"], int(row["have"])])
		need.add_theme_color_override("font_color", CREAM if enough else Color(1.0, 0.62, 0.5))
		needs.add_child(need)
	box.add_child(needs)
	var time := _line("Takes %d seconds" % int(view["seconds"]))
	time.add_theme_color_override("font_color", Color(0.72, 0.68, 0.62))
	box.add_child(time)
	box.add_child(pad)
	var text := "Study this"
	if state == "locked":
		text = "First learn %s" % " and ".join(view["first"])
	elif state == "next":
		text = "Up next"
	elif not bool(view["payable"]):
		text = "You need more"
	elif not session.research_active.is_empty():
		text = "Study this next"
	box.add_child(_work_button(text, _queue_research.bind(str(view["id"])), state == "open" and bool(view["payable"])))
	return card

func _board_panel() -> void:
	board_panel = Panel.new()
	board_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	board_panel.offset_left = 24 + MoveStick.WIDE + 16
	board_panel.offset_top = PANEL_TOP
	board_panel.offset_right = -16
	board_panel.offset_bottom = PANEL_BOTTOM
	board_panel.visible = false
	board_panel.clip_contents = true
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.09, 0.08, 1)
	style.set_corner_radius_all(8)
	board_panel.add_theme_stylebox_override("panel", style)
	add_child(board_panel)
	var title := Label.new()
	title.text = "Jobs people ask you to do"
	title.position = Vector2(16, 8)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	board_panel.add_child(title)
	var close := _small("Close", func() -> void: board_panel.visible = false)
	close.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	close.offset_left = -108
	close.offset_top = 12
	close.offset_right = -16
	close.offset_bottom = 56
	board_panel.add_child(close)
	var scroll := ScrollContainer.new()
	scroll.name = "board_scroll"
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 12
	scroll.offset_top = 60
	scroll.offset_right = -12
	scroll.offset_bottom = -12
	# Sideways scrolling fought the vertical drag and hid the buttons off the right edge.
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = false
	scroll.clip_contents = true
	var grab := StyleBoxFlat.new()
	grab.bg_color = Color(0.72, 0.58, 0.36, 0.95)
	grab.set_corner_radius_all(6)
	grab.set_content_margin_all(6)
	var bar := scroll.get_v_scroll_bar()
	bar.custom_minimum_size.x = 22
	bar.add_theme_stylebox_override("grabber", grab)
	bar.add_theme_stylebox_override("grabber_highlight", grab)
	bar.add_theme_stylebox_override("grabber_pressed", grab)
	board_panel.add_child(scroll)
	board_box = VBoxContainer.new()
	board_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_box.add_theme_constant_override("separation", 8)
	scroll.add_child(board_box)

func toggle_board() -> void:
	board_panel.visible = not board_panel.visible
	if board_panel.visible:
		catalog.visible = false
		notebook.visible = false
		gather_panel.visible = false
		map_panel.visible = false
		close_storage()
		close_stove()
		close_craft()
		close_farm()
		close_profiles()
		close_shelf_numbers()
		board_sig = ""
		board_time_sig = ""
		board_scroll_keep = -1
		board_scroll_hold = 0
		refresh_board()

func refresh_board() -> void:
	if board_panel == null or not board_panel.visible:
		return
	if board_focus != "":
		var open_job: Dictionary = session._find_commission(board_focus)
		var open_state := ""
		if not open_job.is_empty():
			open_state = str(open_job.get("state", ""))
		if open_state not in ["offered", "accepted"]:
			board_focus = ""
	var bits: Array = []
	var omen: Dictionary = session.omen
	bits.append("focus:%s" % board_focus)
	bits.append("omen:%s:%s:%s:%s" % [omen.get("id", ""), omen.get("state", ""), omen.get("picked", false), session.ward_until > session.game_seconds])
	for c in session.commissions:
		if str(c["state"]) not in ["offered", "accepted"]:
			continue
		var prog: Dictionary = session.commission_progress(c)
		bits.append("%s:%s:%s:%s:%s:%s:%s:%s" % [c["id"], c["state"], c.get("worker_id", ""), prog["have"], c.get("step_i", 0), c.get("read_ok", false), c.get("fought", false), c.get("element", "")])
	var sig := "|".join(bits)
	var time_sig := str(int(session.game_seconds / 60.0))
	if sig == board_sig:
		# The clock moves the deadlines. Refreshing those lines must not rebuild the list, or the scroll jumps back to the top.
		if time_sig != board_time_sig:
			board_time_sig = time_sig
			_refresh_board_clock()
		_apply_board_scroll()
		return
	board_sig = sig
	board_time_sig = time_sig
	var scroller := board_box.get_parent() as ScrollContainer
	var kept := 0
	if scroller != null:
		kept = scroller.scroll_vertical
	for child in board_box.get_children():
		board_box.remove_child(child)
		child.queue_free()
	# Layout does not know the new height until the next frame, so a scroll set here clamps to zero.
	board_scroll_keep = kept
	board_scroll_hold = 3
	var offered := 0
	var active := 0
	for c in session.commissions:
		if session.is_consultation(c):
			continue
		var state := str(c["state"])
		if state == "offered":
			offered += 1
		elif state == "accepted":
			active += 1
	if board_focus == "":
		_omen_card()
	var consults := 0
	for c in session.commissions:
		if session.is_consultation(c) and str(c["state"]) in ["offered", "accepted"]:
			consults += 1
	if board_focus == "":
		var intro := _board_line("Take a job, get what it asks for into a chest, then hand it over for gold. Saying no costs nothing.")
		intro.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
		board_box.add_child(intro)
	if board_focus != "":
		board_box.add_child(_work_button("Back to all jobs", _board_back, true))
		var focused: Dictionary = session._find_commission(board_focus)
		if not focused.is_empty():
			_board_sheet(focused)
	else:
		if offered == 0 and active == 0 and consults == 0 and str(session.omen.get("state", "")) == "":
			board_box.add_child(_board_line("No jobs right now. People ask for something new every few hours while the shop is open."))
		if consults > 0:
			board_box.add_child(_board_caption("Spirit trouble"))
		for c in session.commissions:
			if session.is_consultation(c) and str(c["state"]) in ["offered", "accepted"]:
				_board_row(c)
		if offered > 0:
			board_box.add_child(_board_caption("New jobs"))
		for c in session.commissions:
			if str(c["state"]) == "offered" and not session.is_consultation(c):
				_board_row(c)
		if active > 0:
			board_box.add_child(_board_caption("Jobs you took"))
		for c in session.commissions:
			if str(c["state"]) == "accepted" and not session.is_consultation(c):
				_board_row(c)
	for i in range(session.commissions.size() - 1, -1, -1):
		var past: Dictionary = session.commissions[i]
		if str(past["state"]) not in ["done", "failed"]:
			continue
		var pay := ""
		if str(past["state"]) == "done":
			pay = "  +%d gold" % int(past.get("paid", 0))
		board_box.add_child(_board_line("Last job: %s, %s.%s" % [past["name"], session.commission_time_text(past), pay]))
		break
	_apply_board_scroll()

func _board_line(text: String) -> Label:
	var line := _line(text)
	# Ignore so a drag on the words reaches the scroll, not a label that swallows it.
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return line

func _board_caption(text: String) -> Label:
	var cap := _caption(text)
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return cap

func _apply_board_scroll() -> void:
	if board_scroll_keep < 0 or board_box == null:
		return
	var scroller := board_box.get_parent() as ScrollContainer
	if scroller == null:
		return
	var bar := scroller.get_v_scroll_bar()
	var limit := int(bar.max_value - bar.page)
	if limit < 0:
		limit = 0
	# A rebuild reports no range until the cards have a height. Keep trying.
	if board_scroll_keep > 0 and limit <= 0:
		return
	var target := mini(board_scroll_keep, limit)
	scroller.scroll_vertical = target
	board_scroll_hold -= 1
	if board_scroll_hold <= 0:
		board_scroll_keep = -1

func _refresh_board_clock() -> void:
	_stamp_board_clock(board_box)

func _stamp_board_clock(node: Node) -> void:
	if node.has_meta("board_clock") and node is Label:
		var key := str(node.get_meta("board_clock"))
		if key == "ward":
			var hours := int((session.ward_until - session.game_seconds) / 3600.0)
			(node as Label).text = "Your shop is safe from bad spirits for about %d hours." % maxi(1, hours)
		else:
			var job: Dictionary = session._find_commission(key)
			if not job.is_empty():
				(node as Label).text = session.commission_time_text(job)
	for child in node.get_children():
		_stamp_board_clock(child)

func _board_row(c: Dictionary) -> void:
	var card := _board_shell()
	var box := card.get_child(0) as VBoxContainer
	var top := HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(top)
	var title := _board_line(str(c["name"]))
	title.add_theme_font_size_override("font_size", 20)
	top.add_child(title)
	var gold := _line("%d gold" % int(c["gold"]))
	gold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gold.autowrap_mode = TextServer.AUTOWRAP_OFF
	gold.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	top.add_child(gold)
	box.add_child(_board_line("%s wants: %s" % [_customer_short(c), _wants_text(c)]))
	var stage := _stage_text(c)
	if stage != "":
		box.add_child(_board_line(stage))
	var when := _board_line(session.commission_time_text(c))
	when.set_meta("board_clock", str(c["id"]))
	when.add_theme_color_override("font_color", Color(0.72, 0.67, 0.6))
	box.add_child(when)
	box.add_child(_work_button("Look at this job", _open_job.bind(str(c["id"])), true))
	board_box.add_child(card)

# What the job comes down to, in a few words.
func _wants_text(c: Dictionary) -> String:
	if bool(c.get("fight", false)):
		return "a bad spirit driven out"
	var bits: PackedStringArray = []
	for row in c.get("needs", []):
		bits.append("%d %s" % [int(row.get("qty", 0)), session._item_label(str(row.get("item", "")))])
	if bits.is_empty():
		return "a spirit to help"
	return ", ".join(bits)

func _board_sheet(c: Dictionary) -> void:
	var card := _board_shell()
	var box := card.get_child(0) as VBoxContainer
	var consult: bool = session.is_consultation(c)
	var title := _board_line("%s  ·  %s" % [c["name"], str(c["difficulty"]).capitalize()])
	title.add_theme_font_size_override("font_size", 20)
	box.add_child(title)
	box.add_child(_board_line("From %s" % str(c.get("customer", "a customer"))))
	box.add_child(_board_line(str(c.get("blurb", ""))))
	var pay := _board_line(_pay_text(c))
	pay.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	box.add_child(pay)
	var when := _board_line(session.commission_time_text(c))
	when.set_meta("board_clock", str(c["id"]))
	box.add_child(when)
	var cid := str(c["id"])
	if str(c["state"]) == "offered":
		_skill_lines(box, c)
		_need_bars(box, c)
		var pair := HBoxContainer.new()
		pair.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pair.add_theme_constant_override("separation", 10)
		pair.add_child(_work_button("Take the job", _board_accept.bind(cid), true))
		var no := _board_action("No thanks", _board_decline.bind(cid))
		no.custom_minimum_size = Vector2(0, 44)
		pair.add_child(no)
		box.add_child(pair)
		board_box.add_child(card)
		return
	if consult:
		_reading_block(box, c)
	else:
		_skill_lines(box, c)
	_need_bars(box, c)
	_spirit_block(box, c)
	if consult:
		_rite_block(box, c)
	var wait := _job_wait(c)
	var verb := "Hand it over to %s" % _customer_short(c)
	if consult:
		verb = "Help %s" % _customer_short(c)
	box.add_child(_work_button(verb if wait == "" else wait, _board_deliver.bind(cid), wait == ""))
	if consult and not bool(c.get("fight", false)):
		var circle_note := _board_line(session.circle_hint(c))
		circle_note.add_theme_color_override("font_color", Color(0.72, 0.67, 0.6))
		box.add_child(circle_note)
	board_box.add_child(card)

func _board_shell() -> PanelContainer:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var inset := StyleBoxFlat.new()
	inset.bg_color = Color(0.16, 0.13, 0.11, 1)
	inset.set_corner_radius_all(6)
	inset.set_content_margin_all(10)
	card.add_theme_stylebox_override("panel", inset)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 4)
	card.add_child(box)
	return card

func _open_job(cid: String) -> void:
	board_focus = cid
	board_sig = ""
	var scroller := board_box.get_parent() as ScrollContainer
	if scroller != null:
		scroller.scroll_vertical = 0
	refresh_board()

func _board_back() -> void:
	board_focus = ""
	board_sig = ""
	refresh_board()

func _customer_short(c: Dictionary) -> String:
	var bits := str(c.get("customer", "the customer")).split(",")
	var name := str(bits[0]).strip_edges()
	if name == "":
		return "the customer"
	return name

func _stage_text(c: Dictionary) -> String:
	if str(c.get("state", "")) == "offered":
		return ""
	if session.is_consultation(c):
		var wait := _job_wait(c)
		return "Next: " + wait.trim_suffix(".") if wait != "" else "Ready. Open it to finish."
	var prog: Dictionary = session.commission_progress(c)
	if int(prog["need"]) <= 0 or bool(prog["done"]):
		return "Everything is in your chest. Open it to hand it over."
	var who: Dictionary = session._assigned_worker(c)
	if not who.is_empty():
		return "%s is out getting this. In your chests: %d of %d." % [str(who.get("name", "A spirit")), int(prog["have"]), int(prog["need"])]
	return "In your chests: %d of %d." % [int(prog["have"]), int(prog["need"])]

func _pay_text(c: Dictionary) -> String:
	var extras: Array = []
	for item in c.get("rewards", []):
		extras.append("%d %s" % [int(item.get("qty", 0)), session._item_label(str(item.get("item", "")))])
	var extra := ""
	if not extras.is_empty():
		extra = ", and " + ", ".join(extras)
	if str(c.get("state", "")) != "accepted":
		return "Pays %d gold and %d fame%s" % [int(c["gold"]), int(c["rep"]), extra]
	var pay: Dictionary = session.commission_payout(c)
	var line := "Pays %d gold and %d fame now%s." % [int(pay["gold"]), int(pay["rep"]), extra]
	if str(c.get("worker_id", "")) == "" and not session.is_consultation(c):
		line += " Pick a spirit to help and it pays more."
	return line

func _job_wait(c: Dictionary) -> String:
	if session.is_consultation(c):
		match str(session._consult_block(c)):
			"unread":
				return "Answer the question first"
			"unassigned":
				return "Pick a spirit first"
			"element":
				return "Pick %s spirit" % session.an(str(c.get("element", "")))
			"unfought":
				return "Win the fight first"
	var skills: Array = c.get("skills", [])
	if not skills.is_empty():
		var w: Dictionary = session.get_worker(str(c.get("worker_id", "")))
		if w.is_empty():
			return "Pick a spirit first"
		if not session._spirit_meets(w, c):
			return "%s isn't skilled enough yet" % str(w["name"])
	var prog: Dictionary = session.commission_progress(c)
	for row in prog["lines"]:
		if int(row["have"]) < int(row["qty"]):
			return "Put %d more %s in a chest" % [int(row["qty"]) - int(row["have"]), str(row["name"])]
	return ""

func _reading_done(c: Dictionary) -> bool:
	var reading: Dictionary = {}
	if c.get("reading", {}) is Dictionary:
		reading = c["reading"]
	if reading.is_empty():
		return true
	return bool(c.get("read_ok", false))

func _rite_ready(c: Dictionary) -> bool:
	if not _reading_done(c):
		return false
	var w: Dictionary = session.get_worker(str(c.get("worker_id", "")))
	if w.is_empty():
		return false
	var el := str(c.get("element", ""))
	if el != "" and session.spirit_element(w) != el:
		return false
	return true

func _skill_lines(box: VBoxContainer, c: Dictionary) -> void:
	for row in session.commission_skill_lines(c):
		var met := int(row["best"]) >= int(row["level"])
		var who := str(row["who"])
		var text := "Needs a spirit with %s %d or more." % [row["name"], int(row["level"])]
		if who != "":
			text += " %s %s." % [who, "can do it" if met else "has %d" % int(row["best"])]
		var line := _board_line(text)
		line.add_theme_color_override("font_color", Color(0.65, 0.86, 0.55) if met else Color(1.0, 0.6, 0.48))
		box.add_child(line)

func _need_bars(box: VBoxContainer, c: Dictionary) -> void:
	var prog: Dictionary = session.commission_progress(c)
	var lines: Array = prog["lines"]
	if lines.is_empty():
		return
	box.add_child(_board_caption("What it needs, and what is in your chests"))
	for row in lines:
		var have := int(row["have"])
		var qty := int(row["qty"])
		box.add_child(_board_line("%s: %d of %d" % [str(row["name"]), have, qty]))
		var bar := ProgressBar.new()
		bar.max_value = maxi(1, qty)
		bar.value = have
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 12)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var back := StyleBoxFlat.new()
		back.bg_color = Color(0.22, 0.18, 0.15)
		back.set_corner_radius_all(6)
		var front := StyleBoxFlat.new()
		if have >= qty:
			front.bg_color = Color(0.55, 0.72, 0.42)
		else:
			front.bg_color = Color(0.93, 0.76, 0.38)
		front.set_corner_radius_all(6)
		bar.add_theme_stylebox_override("background", back)
		bar.add_theme_stylebox_override("fill", front)
		box.add_child(bar)

func _reading_block(box: VBoxContainer, c: Dictionary) -> void:
	var reading: Dictionary = {}
	if c.get("reading", {}) is Dictionary:
		reading = c["reading"]
	if reading.is_empty() or bool(c.get("read_ok", false)):
		return
	box.add_child(_board_caption(str(reading.get("prompt", "What do you think it is?"))))
	var cid := str(c["id"])
	for choice in reading.get("choices", []):
		var choice_id := str(choice.get("id", ""))
		box.add_child(_work_button(str(choice.get("label", choice_id)), _board_read.bind(cid, choice_id), true))

func _rite_block(box: VBoxContainer, c: Dictionary) -> void:
	if not bool(c.get("fight", false)):
		return
	if bool(c.get("fought", false)):
		box.add_child(_board_line("You won the fight."))
		return
	box.add_child(_work_button("Fight the %s" % str(c.get("enemy", "shade")).to_lower(), _board_fight.bind(str(c["id"])), _rite_ready(c)))

func _spirit_block(box: VBoxContainer, c: Dictionary) -> void:
	var cid := str(c["id"])
	box.add_child(_board_caption("Which spirit helps"))
	var worker: Dictionary = session.get_worker(str(c.get("worker_id", "")))
	if worker.is_empty():
		box.add_child(_board_line("None yet."))
	else:
		var standing := "%s is helping" % str(worker["name"])
		var el: String = session.spirit_element(worker)
		if el != "":
			standing += "  (%s)" % el
		box.add_child(_board_line(standing))
		box.add_child(_board_action("Send them back", _board_assign.bind(cid, "")))
	var shown := 0
	for w in session.workers:
		if shown >= 8:
			break
		var wid := str(w["id"])
		if wid == str(c.get("worker_id", "")):
			continue
		var meets := true
		for row in c.get("skills", []):
			if session.skill_level(w, str(row.get("skill", ""))) < int(row.get("level", 1)):
				meets = false
		if not meets and not (c.get("skills", []) as Array).is_empty():
			continue
		var need_el := str(c.get("element", ""))
		if need_el != "" and session.spirit_element(w) != need_el:
			continue
		var detail := str(w["name"])
		var spirit_el: String = session.spirit_element(w)
		if spirit_el != "":
			detail += "  (%s)" % spirit_el
		if not (c.get("skills", []) as Array).is_empty():
			var bits: Array = []
			for row in c.get("skills", []):
				bits.append("%s %d" % [session.skill_name(str(row.get("skill", ""))), session.skill_level(w, str(row.get("skill", "")))])
			detail += "  (" + ", ".join(bits) + ")"
		box.add_child(_assign_row(detail, _board_assign.bind(cid, wid)))
		shown += 1
	if shown == 0 and worker.is_empty() and (not (c.get("skills", []) as Array).is_empty() or str(c.get("element", "")) != ""):
		box.add_child(_board_line("None of your spirits can do this yet."))

func _assign_row(detail: String, cb: Callable) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	var who := _board_line(detail)
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(who)
	row.add_child(_small("Pick", cb))
	return row

func _work_button(text: String, cb: Callable, enabled: bool) -> Button:
	var b := _board_action(text, cb)
	b.disabled = not enabled
	b.custom_minimum_size = Vector2(0, 44)
	if not enabled:
		return b
	var gold := StyleBoxFlat.new()
	gold.bg_color = Color(0.42, 0.30, 0.12, 1)
	gold.set_corner_radius_all(6)
	gold.set_content_margin_all(8)
	var hot := StyleBoxFlat.new()
	hot.bg_color = Color(0.55, 0.40, 0.16, 1)
	hot.set_corner_radius_all(6)
	hot.set_content_margin_all(8)
	b.add_theme_stylebox_override("normal", gold)
	b.add_theme_stylebox_override("hover", hot)
	b.add_theme_stylebox_override("pressed", hot)
	b.add_theme_color_override("font_color", Color(0.98, 0.92, 0.78))
	return b

func _omen_card() -> void:
	if session.ward_until > session.game_seconds and str(session.omen.get("state", "")) != "open":
		var hours := int((session.ward_until - session.game_seconds) / 3600.0)
		var ward := _board_line("Your shop is safe from bad spirits for about %d hours." % maxi(1, hours))
		ward.set_meta("board_clock", "ward")
		board_box.add_child(ward)
	var o: Dictionary = session.omen
	var state := str(o.get("state", ""))
	if state == "":
		return
	board_box.add_child(_board_caption("Trouble in your shop: %s" % str(o.get("name", "something is wrong"))))
	var blurb := _board_line(str(o.get("blurb", "")))
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	board_box.add_child(blurb)
	if state != "open":
		var word := "This is over. Your shop is fine again." if state == "done" else "You ran out of time, and it cost you some fame."
		board_box.add_child(_board_line(word))
		board_box.add_child(_small("OK", _board_omen_dismiss))
		return
	if str(o.get("kind", "")) == "invasion":
		board_box.add_child(_board_line("Pick a spirit to fight it."))
		var shown := 0
		for w in session.workers:
			if shown >= 6:
				break
			board_box.add_child(_board_action("Fight with %s" % str(w["name"]), _board_repel.bind(str(w.get("spirit_id", "")))))
			shown += 1
		return
	if not bool(o.get("picked", false)):
		if str(o.get("prompt", "")) != "":
			board_box.add_child(_board_line(str(o["prompt"])))
		for choice in o.get("choices", []):
			var choice_id := str(choice.get("id", ""))
			board_box.add_child(_board_action(str(choice.get("label", choice_id)), _board_omen.bind(choice_id)))
		return
	board_box.add_child(_board_action(str(o.get("gesture_label", "Finish")), _board_omen_gesture.bind(str(o.get("gesture", "")))))

func _board_action(text: String, cb: Callable) -> Button:
	var b := _small(text, cb)
	b.custom_minimum_size = Vector2(0, 44)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.clip_text = true
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b

func _rite_toast(res: String) -> void:
	match res:
		"ok":
			toast("That's it.")
		"wrong":
			toast("That's not it. Try another answer.")
		"slip":
			toast("That didn't work. Start again.")
		"unread":
			toast("Answer the question first.")
		"unassigned":
			toast("Pick a spirit first.")
		"element":
			toast("This job needs another kind of spirit.")
		"unfought":
			toast("Win the fight first.")
		"unfinished":
			toast("This isn't finished yet.")
		"short":
			toast("Your chests don't have enough yet.")
		"skill":
			toast("That spirit isn't skilled enough yet.")
		"disturbance":
			toast("Deal with the trouble in the shop first.")
		"done", "already":
			toast("Already done.")
		"expired":
			toast("Too late. The time ran out.")
		_:
			toast(res)

func _board_accept(cid: String) -> void:
	var res: String = session.accept_commission(cid)
	toast("Job taken." if res == "ok" else res)
	board_sig = ""
	refresh_board()

func _board_decline(cid: String) -> void:
	var res: String = session.decline_commission(cid)
	toast("Job turned down." if res == "ok" else res)
	board_sig = ""
	refresh_board()

func _board_deliver(cid: String) -> void:
	var res: String = session.deliver_commission(cid)
	if res == "ok":
		toast("Done. You got paid.")
	else:
		_rite_toast(res)
	board_sig = ""
	refresh_board()

func _board_read(cid: String, choice_id: String) -> void:
	var res: String = session.read_consultation(cid, choice_id)
	if res == "ok":
		toast("Yes, that's it.")
	else:
		_rite_toast(res)
	board_sig = ""
	refresh_board()

func _board_fight(cid: String) -> void:
	Game.save_now()
	var res: String = session.begin_consult_fight(cid)
	if res == "ok":
		toast("Here it comes!")
		board_panel.visible = false
	else:
		_rite_toast(res)
	board_sig = ""
	refresh_board()

func _board_repel(spirit_id: String) -> void:
	Game.save_now()
	var res: String = session.begin_omen_fight(spirit_id)
	if res == "ok":
		toast("Here it comes!")
		board_panel.visible = false
	else:
		_rite_toast(res)
	board_sig = ""
	refresh_board()

func _board_omen(choice_id: String) -> void:
	var res: String = session.answer_omen(choice_id)
	_rite_toast(res)
	board_sig = ""
	refresh_board()

func _board_omen_gesture(gesture: String) -> void:
	var res: String = session.omen_gesture(gesture)
	_rite_toast(res)
	board_sig = ""
	refresh_board()

func _board_omen_dismiss() -> void:
	session.dismiss_omen()
	board_sig = ""
	refresh_board()

func _board_assign(cid: String, worker_id: String) -> void:
	var res: String = session.assign_commission(cid, worker_id)
	toast(("They will help." if worker_id != "" else "They went back to their own job.") if res == "ok" else res)
	board_sig = ""
	refresh_board()

func _page_prices() -> void:
	var note := _caption("A fair price sells well. Charge a little more and some people leave. Nobody pays more than 3 times the fair price.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page_box.add_child(note)
	for item_id in session.shelf_goods():
		if not session.content["items"].has(item_id):
			continue
		var iid: String = str(item_id)
		var edit := Stepper.new(1, 999, float(session.price_of(iid)))
		var row := _labelled("%s   fair price %d" % [session.content["items"][iid]["name"], session.fair_price(iid)], edit)
		row.add_child(_small("Set price", _set_item_price.bind(iid, edit)))
		page_box.add_child(row)

const PARTY_MAX := 3

func _refresh_map() -> void:
	if not map_panel.visible or not map_dirty:
		return
	map_dirty = false
	for child in map_panel.get_children():
		map_panel.remove_child(child)
		child.queue_free()
	var close := _small("Close", func() -> void: map_panel.visible = false)
	close.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	close.offset_left = -126
	close.offset_top = 12
	close.offset_right = -14
	close.offset_bottom = 62
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 18
	scroll.offset_top = 14
	scroll.offset_right = -10
	scroll.offset_bottom = -12
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	map_panel.add_child(scroll)
	map_panel.add_child(close)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 10)
	scroll.add_child(box)
	var go := HBoxContainer.new()
	go.add_theme_constant_override("separation", 10)
	box.add_child(go)
	for pair in [["Go to the shop", "shop"], ["Go to the spirit world", "meadow"]]:
		var b := _small(str(pair[0]), _travel.bind(str(pair[1])))
		b.custom_minimum_size = Vector2(230, 52)
		b.disabled = str(session.view_area) == str(pair[1])
		go.add_child(b)
	var head := _caption("Guardians")
	head.add_theme_font_size_override("font_size", 23)
	box.add_child(head)
	box.add_child(_line("Each place has a guardian. Beat one to win gold and open the next place. The shop keeps running while you fight."))
	# Who goes: tap a face to bring that spirit along or leave it at home.
	fight_party = fight_party.filter(func(id: Variant) -> bool: return session.owned.has(id))
	if fight_party.is_empty():
		fight_party = _strongest(PARTY_MAX)
	box.add_child(_caption("Who comes with you (up to %d)" % PARTY_MAX))
	var faces := HFlowContainer.new()
	faces.add_theme_constant_override("h_separation", 8)
	faces.add_theme_constant_override("v_separation", 8)
	box.add_child(faces)
	for id in session.owned:
		var sid := str(id)
		var face := _small(str(session.spirits[sid]["name"]), _toggle_party.bind(sid))
		face.toggle_mode = true
		face.set_pressed_no_signal(fight_party.has(sid))
		face.icon = SpiritCard.portrait(sid)
		face.expand_icon = true
		face.custom_minimum_size = Vector2(196, 66)
		faces.add_child(face)
	var last := ""
	for id in session.GUARDIAN_ORDER:
		var reg: Dictionary = session.content["regions"][id]
		var open := bool(session.regions_state.get(id, {}).get("unlocked", false))
		var beaten := bool(session.defeated.get(id, false))
		var card := _board_shell()
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		card.get_child(0).add_child(row)
		var words := VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(words)
		var name_label := _line("%s: %s" % [reg["name"], reg["guardian"]])
		name_label.add_theme_font_size_override("font_size", 20)
		words.add_child(name_label)
		var note := "Locked. Beat the %s first." % last
		if beaten:
			note = "Beaten. You can fight again for %d gold." % int(reg["reward_gold"])
		elif open:
			note = "Wins you %d gold. %d enemies." % [int(reg["reward_gold"]), int(reg["enemy_count"])]
		var line := _line(note)
		line.add_theme_color_override("font_color", GREEN if beaten else (CREAM if open else Color(0.62, 0.58, 0.53)))
		words.add_child(line)
		var fight := _work_button("Fight again" if beaten else "Fight", _face_region.bind(str(id)), open)
		fight.custom_minimum_size = Vector2(150, 56)
		fight.size_flags_horizontal = Control.SIZE_SHRINK_END
		row.add_child(fight)
		box.add_child(card)
		last = str(reg["guardian"])

func _strongest(count: int) -> Array:
	var ids: Array = session.owned.duplicate()
	ids.sort_custom(func(a: Variant, b: Variant) -> bool: return _fight_worth(str(a)) > _fight_worth(str(b)))
	return ids.slice(0, count)

func _fight_worth(sid: String) -> float:
	return float(session.spirits[sid]["max_health"]) * session.fighter_factor(sid, "health") * session.fighter_factor(sid, "strength")

func _toggle_party(sid: String) -> void:
	if fight_party.has(sid):
		if fight_party.size() > 1:
			fight_party.erase(sid)
		else:
			toast("At least one spirit has to come.")
	elif fight_party.size() >= PARTY_MAX:
		toast("Only %d can come. Tap one to leave it at home first." % PARTY_MAX)
	else:
		fight_party.append(sid)
	map_dirty = true

func _travel(area: String) -> void:
	map_panel.visible = false
	if session.travel_to(area) == "ok":
		world.face_arrival()

func _refresh_combat() -> void:
	var active := bool(session.combat.get("active", false))
	combat_box.visible = active
	if not active:
		return
	for child in combat_box.get_children():
		combat_box.remove_child(child)
		child.queue_free()
	var party: Array = session.combat.get("party", [])
	var idx := int(session.combat.get("active_index", 0))
	for i in party.size():
		var member: Dictionary = party[i]
		var name := str(session.spirits[str(member["spirit_id"])]["name"])
		var shield := int(member.get("shield", 0))
		var note := "  shield %d" % shield if shield > 0 else ""
		_health_bar(name + note, int(member["hp"]), int(member["max_hp"]), Color(0.45, 0.72, 0.38) if i == idx else Color(0.35, 0.45, 0.33), i == idx)
	combat_box.add_child(HSeparator.new())
	for foe in session.combat.get("enemies", []):
		if bool(foe.get("alive", false)):
			_health_bar(str(foe["name"]), int(foe["hp"]), int(foe["max_hp"]), Color(0.78, 0.3, 0.24), true)
	switch_button.visible = party.size() > 1
	if idx < 0 or idx >= party.size():
		return
	var fighter: Dictionary = party[idx]
	var moves: Array = session.spirits[str(fighter["spirit_id"])]["moves"]
	for i in move_buttons.size():
		var b: Button = move_buttons[i]
		b.visible = i < moves.size()
		if not b.visible:
			continue
		var wait := float(fighter["cds"].get(str(moves[i]["id"]), 0.0))
		b.text = str(moves[i]["name"]) if wait <= 0.05 else "%s\n%d" % [moves[i]["name"], ceili(wait)]
		b.modulate = Color.WHITE if wait <= 0.05 else Color(0.6, 0.57, 0.53)

func _health_bar(who: String, hp: int, most: int, tint: Color, strong: bool) -> void:
	var meter := ProgressBar.new()
	meter.max_value = maxi(1, most)
	meter.value = maxi(0, hp)
	meter.show_percentage = false
	meter.custom_minimum_size = Vector2(COMBAT_BOX_WIDE, 32 if strong else 24)
	meter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.1, 0.08, 0.07, 0.85)
	back.set_corner_radius_all(6)
	var fill := StyleBoxFlat.new()
	fill.bg_color = tint
	fill.set_corner_radius_all(6)
	meter.add_theme_stylebox_override("background", back)
	meter.add_theme_stylebox_override("fill", fill)
	var words := Label.new()
	words.text = "  %s   %d/%d" % [who, maxi(0, hp), most]
	words.set_anchors_preset(Control.PRESET_FULL_RECT)
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.add_theme_font_size_override("font_size", 17 if strong else 14)
	words.add_theme_constant_override("outline_size", 4)
	words.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.04))
	meter.add_child(words)
	combat_box.add_child(meter)

func _item_name(item: String) -> String:
	return str(session.content["items"].get(session._base(item), {}).get("name", item.replace("_", " ").capitalize()))

func _labelled(text: String, field: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var label := _line(text)
	label.custom_minimum_size.x = 380
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(label)
	row.add_child(field)
	return row

func _line(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	return l

func _catalog() -> void:
	catalog = Panel.new()
	catalog.set_anchors_preset(Control.PRESET_FULL_RECT)
	catalog.offset_left = 24 + MoveStick.WIDE + 16
	catalog.offset_top = PANEL_TOP
	catalog.offset_right = -16
	catalog.offset_bottom = PANEL_BOTTOM
	catalog.visible = false
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.11, 0.09, 0.08, 1)
	panel_style.set_corner_radius_all(8)
	catalog.add_theme_stylebox_override("panel", panel_style)
	add_child(catalog)
	catalog_blurb = Label.new()
	catalog_blurb.set_anchors_preset(Control.PRESET_TOP_WIDE)
	catalog_blurb.offset_left = 16
	catalog_blurb.offset_top = 8
	catalog_blurb.offset_right = -16
	catalog_blurb.offset_bottom = 36
	catalog_blurb.clip_text = true
	catalog_blurb.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	catalog_blurb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	catalog_blurb.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	catalog.add_child(catalog_blurb)
	var tabs := HBoxContainer.new()
	tabs.position = Vector2(16, 40)
	tabs.add_theme_constant_override("separation", 10)
	catalog.add_child(tabs)
	catalog_tab_buttons["restock"] = _catalog_tab_button(tabs, "Goods", "restock")
	catalog_tab_buttons["shelves"] = _catalog_tab_button(tabs, "Display", "shelves")
	catalog_tab_buttons["furniture"] = _catalog_tab_button(tabs, "Furniture", "furniture")
	catalog_tab_buttons["farming"] = _catalog_tab_button(tabs, "Farming", "farming")
	catalog_tab_buttons["seeds"] = _catalog_tab_button(tabs, "Seeds", "seeds")
	var close := _small("Close", func() -> void: catalog.visible = false)
	close.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	close.offset_left = -108
	close.offset_top = 40
	close.offset_right = -16
	close.offset_bottom = 84
	catalog.add_child(close)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 12
	scroll.offset_top = PANEL_TOP
	scroll.offset_right = -12
	scroll.offset_bottom = -12
	catalog.add_child(scroll)
	catalog_grid = GridContainer.new()
	catalog_grid.columns = 4
	catalog_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	catalog_grid.add_theme_constant_override("h_separation", 12)
	catalog_grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(catalog_grid)
	_paint_catalog_tabs()

func _catalog_tab_button(parent: HBoxContainer, text: String, tab: String) -> Button:
	var button := _small(text, _select_catalog_tab.bind(tab))
	button.custom_minimum_size = Vector2(120, 44)
	button.toggle_mode = true
	parent.add_child(button)
	return button

func _select_catalog_tab(tab: String) -> void:
	catalog_tab = tab
	catalog_sig = ""
	_paint_catalog_tabs()
	_refresh_catalog()

func _paint_catalog_tabs() -> void:
	for key in catalog_tab_buttons.keys():
		var button: Button = catalog_tab_buttons[key]
		var on := str(key) == catalog_tab
		button.set_pressed_no_signal(on)
		button.modulate = Color(1.0, 0.94, 0.7) if on else Color(0.72, 0.68, 0.62)
	if catalog_blurb == null:
		return
	if catalog_tab == "restock":
		catalog_blurb.text = "Goods to sell. They come in a box by the front door. Carry it to a shelf." + _next_unlock_text("goods")
	elif catalog_tab == "shelves":
		catalog_blurb.text = "Shelves and stands to put your goods on."
	elif catalog_tab == "farming":
		catalog_blurb.text = "Farming. Carry the box through the glowing door and put it down in the spirit world."
	elif catalog_tab == "seeds":
		catalog_blurb.text = "Plant one seed per square, and look after your crops every day." + _next_unlock_text("seeds")
	else:
		catalog_blurb.text = "Things that make your shop nicer."

func _toggle_catalog() -> void:
	catalog.visible = not catalog.visible
	if catalog.visible:
		_only_menu(catalog)
		catalog_sig = ""
		_paint_catalog_tabs()
		_refresh_catalog()

func _refresh_catalog() -> void:
	if catalog == null or not catalog.visible:
		return
	var width := get_viewport().get_visible_rect().size.x
	catalog_grid.columns = maxi(2, int((width - 24.0 - MoveStick.WIDE - 72.0) / (ORDER_CARD + 12.0)))
	var sig := "%s:%d:%d:%d:%s" % [catalog_tab, session.ledger.gold, session.unlocked.size(), session.shop_level, str(session.seeds) if catalog_tab == "seeds" else ""]
	if sig == catalog_sig:
		return
	catalog_sig = sig
	for child in catalog_grid.get_children():
		child.queue_free()
	if catalog_tab == "restock":
		for item_id in session.catalog_goods():
			catalog_grid.add_child(_stock_card(str(item_id)))
	elif catalog_tab == "shelves":
		var shelves: Array = session.shelves_kinds()
		for kind in shelves:
			catalog_grid.add_child(_catalog_card(str(kind)))
		if shelves.is_empty():
			catalog_grid.add_child(_line("No shelves to order yet."))
	elif catalog_tab == "farming":
		for kind in session.farm_kinds():
			catalog_grid.add_child(_catalog_card(str(kind)))
	elif catalog_tab == "seeds":
		for crop in session.catalog_seeds():
			catalog_grid.add_child(_seed_card(str(crop)))
	else:
		var kinds: Array = session.furniture_kinds()
		for kind in kinds:
			catalog_grid.add_child(_catalog_card(str(kind)))
		if kinds.is_empty():
			catalog_grid.add_child(_line("No furniture to order yet."))
	_paint_catalog_tabs()

func _catalog_card(kind: String) -> Panel:
	var spec: Dictionary = session.content["pieces"][kind]
	var card := _order_card()
	card.custom_minimum_size = Vector2(ORDER_CARD, 276)
	var box := VBoxContainer.new()
	_fill_card(box)
	card.add_child(box)
	box.add_child(_thumb_frame(world.piece_thumb(kind)))
	var title_label := Label.new()
	title_label.text = str(spec["name"])
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	box.add_child(title_label)
	var price := Label.new()
	price.text = "%d gold" % int(spec.get("cost", 0))
	price.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	price.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	box.add_child(price)
	if spec.has("blurb"):
		card.custom_minimum_size = Vector2(ORDER_CARD, 322)
		var about := Label.new()
		about.text = str(spec["blurb"])
		about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		about.custom_minimum_size = Vector2(160, 0)
		about.add_theme_font_size_override("font_size", 15)
		about.add_theme_color_override("font_color", Color(0.78, 0.74, 0.68))
		box.add_child(about)
	var qty := Stepper.new(1, 20, 1)
	box.add_child(qty)
	box.add_child(_small("Buy", _buy_fixture.bind(kind, qty)))
	return card

func _next_unlock_text(kind: String) -> String:
	var at := -1
	var names: Array = []
	for row in session.upcoming_unlocks():
		if str(row["kind"]) != kind:
			continue
		if at < 0:
			at = int(row["level"])
		if int(row["level"]) == at:
			names.append(str(row["name"]))
	if names.is_empty():
		return ""
	return "  Next: %s%s at level %d." % [" and ".join(names), " seeds" if kind == "seeds" else "", at]

func _seed_card(crop: String) -> Panel:
	var spec: Dictionary = session.crop_spec(crop)
	var card := _order_card()
	card.custom_minimum_size = Vector2(ORDER_CARD, 322)
	var box := VBoxContainer.new()
	_fill_card(box)
	card.add_child(box)
	box.add_child(_thumb_frame(world.crop_thumb(crop)))
	var title_label := Label.new()
	title_label.text = "%s seeds" % spec["name"]
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	box.add_child(title_label)
	var price := Label.new()
	price.autowrap_mode = TextServer.AUTOWRAP_OFF
	price.clip_text = true
	price.custom_minimum_size = Vector2(160, 24)
	price.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	box.add_child(price)
	var about := Label.new()
	about.text = "You have: %d\n%d a square  ·  ripe in %s" % [session.seed_count(crop), int(spec.get("yield", 1)), _days_text(session.crop_days(crop))]
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about.custom_minimum_size = Vector2(160, 0)
	about.add_theme_font_size_override("font_size", 15)
	about.add_theme_color_override("font_color", Color(0.78, 0.74, 0.68))
	box.add_child(about)
	var qty := Stepper.new(1, 20, 1)
	box.add_child(qty)
	var buy := _small("Buy", _buy_seeds.bind(crop, qty))
	box.add_child(buy)
	var thumb: Control = box.get_child(0)
	if session.crop_unlocked(crop):
		price.text = "%d gold · %d seeds" % [session.packet_price(crop), session.SEED_PACKET]
	else:
		_mark_order_locked(card, [thumb, title_label, about, qty, buy], price, session.crop_level(crop))
	return card

func _mark_order_locked(card: Panel, faded: Array, status: Label, level: int) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.17, 0.15, 0.32)
	style.set_corner_radius_all(6)
	card.add_theme_stylebox_override("panel", style)
	status.text = "Locked · level %d" % level
	for node in faded:
		var item := node as CanvasItem
		if item != null:
			item.modulate = Color(1, 1, 1, 0.18)
		var spin := node as Stepper
		if spin != null:
			spin.editable = false
	var buy := faded.back() as Button
	if buy != null:
		buy.disabled = true

func _buy_seeds(crop: String, qty: Stepper) -> void:
	var res: Dictionary = session.buy_seeds(crop, int(qty.value))
	if bool(res.get("ok", false)):
		toast("Bought %d %s seeds for %d gold." % [int(res["qty"]), session.crop_spec(crop)["name"], int(res["cost"])])
		catalog_sig = ""
		farm_sig = ""
	else:
		toast(str(res.get("error", "cannot buy")))

func _thumb_frame(tex: Texture2D) -> PanelContainer:
	var frame := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.3, 0.26, 0.22, 1)
	style.set_corner_radius_all(4)
	frame.add_theme_stylebox_override("panel", style)
	frame.custom_minimum_size = Vector2(160, 100)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pic := TextureRect.new()
	pic.texture = tex
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.custom_minimum_size = Vector2(160, 100)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(pic)
	return frame

const ORDER_CARD := 204.0

func _fill_card(box: VBoxContainer) -> void:
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 8
	box.offset_top = 6
	box.offset_right = -8
	box.offset_bottom = -8

func _order_card() -> Panel:
	var card := Panel.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.17, 0.15, 1)
	style.set_corner_radius_all(6)
	card.add_theme_stylebox_override("panel", style)
	return card

func _stock_card(item: String) -> Panel:
	var spec: Dictionary = session.content["items"][item]
	var card := _order_card()
	card.custom_minimum_size = Vector2(ORDER_CARD, 322)
	var box := VBoxContainer.new()
	_fill_card(box)
	card.add_child(box)
	box.add_child(_thumb_frame(world.good_thumb(item)))
	var title_label := Label.new()
	title_label.text = str(spec["name"])
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	box.add_child(title_label)
	var price := Label.new()
	price.autowrap_mode = TextServer.AUTOWRAP_OFF
	price.clip_text = true
	price.custom_minimum_size = Vector2(160, 24)
	price.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	box.add_child(price)
	var about := Label.new()
	about.text = "%d in a box\nEach sells for %d" % [session.BOX_LIMIT, session.price_of(item)]
	about.add_theme_font_size_override("font_size", 15)
	about.add_theme_color_override("font_color", Color(0.78, 0.74, 0.68))
	box.add_child(about)
	var qty := Stepper.new(1, 20, 1)
	box.add_child(qty)
	var buy := _small("Buy", _buy_stock.bind(item, qty))
	box.add_child(buy)
	var thumb: Control = box.get_child(0)
	if session.goods_unlocked(item):
		price.text = "%d gold a box" % session.box_price(item)
	else:
		_mark_order_locked(card, [thumb, title_label, about, qty, buy], price, session.goods_level(item))
	return card

func _buy_fixture(kind: String, qty: Stepper) -> void:
	var res: Dictionary = session.order_box(kind, int(qty.value))
	var spec: Dictionary = session.content["pieces"][kind]
	if bool(res.get("ok", false)):
		var n := int(qty.value)
		if n > 1:
			toast("Bought %d boxes of %s. They are by the front door." % [n, spec["name"]])
		elif bool(res.get("stacked", false)):
			toast("Bought %s. It is by the front door." % spec["name"])
		else:
			toast("Bought %s. It is in a box by the front door." % spec["name"])
		catalog_sig = ""
	else:
		toast(str(res.get("error", "cannot buy")))

func _buy_stock(item: String, qty: Stepper) -> void:
	var boxes := int(qty.value)
	var res: Dictionary = session.order_stock_boxes(item, boxes)
	var spec: Dictionary = session.content["items"][item]
	if bool(res.get("ok", false)):
		if boxes == 1:
			toast("Bought a box of %s. It is by the front door." % str(spec["name"]))
		else:
			toast("Bought %d boxes of %s. They are by the front door." % [boxes, spec["name"]])
		catalog_sig = ""
	else:
		toast(str(res.get("error", "cannot buy")))

func _pick_build(kind: String) -> void:
	world.build_kind = kind

func _apply_shelf(id: String, pick: OptionButton, qty: Stepper) -> void:
	if pick.selected < 0:
		return
	var res: String = session.set_display(id, str(pick.get_item_metadata(pick.selected)), int(qty.value))
	toast_text("Shelf set: %s, keep %d." % [pick.get_item_text(pick.selected), int(qty.value)] if res == "ok" else res)

func _pick_spirit(sid: String) -> void:
	var second: bool = session.owned.size() == 1
	var res: String = session.choose_spirit(sid)
	var name := str(session.spirits.get(sid, {}).get("name", sid))
	if res != "ok":
		toast(res)
	elif second:
		toast("%s joined and will carry boxes to the shelves." % name)
	else:
		toast("%s joined and helps at the counter." % name)
	spirit_sig = ""
	_refresh_spirit_picker()

func _queue_research(rid: String) -> void:
	if session.queue_research(rid) == "ok":
		toast("Studying %s." % str(session.content["research"][rid]["name"]))
	_show_page("research")

func _set_item_price(item_id: String, edit: Stepper) -> void:
	var name := str(session.content["items"][item_id]["name"])
	if session.set_price(item_id, int(edit.value)) == "ok":
		toast("%s now sells for %d gold." % [name, int(edit.value)])
	else:
		toast("That is too low for %s." % name)

func _face_region(area: String) -> void:
	# The last safe moment before a fight, which is not part of a save.
	Game.save_now()
	var res: Dictionary = session.start_expedition(area, fight_party)
	if not bool(res.get("ok", false)):
		toast(str(res.get("error", "")))
		return
	world.face_fight()
	map_panel.visible = false
	toast("Walk up and press Attack. Press Dodge when an enemy glows.")

func _day_report() -> void:
	report_panel = Panel.new()
	report_panel.set_anchors_preset(Control.PRESET_CENTER)
	report_panel.visible = false
	_dark_panel(report_panel)
	(report_panel.get_theme_stylebox("panel") as StyleBoxFlat).set_border_width_all(2)
	(report_panel.get_theme_stylebox("panel") as StyleBoxFlat).border_color = GOLD
	add_child(report_panel)

func _refresh_report() -> void:
	if session.day_reports.size() <= seen_reports or not session.combat.is_empty() or world.edit_mode:
		return
	seen_reports = session.day_reports.size()
	var report: Dictionary = session.day_reports.back()
	var lines: Array = ["You earned %d gold." % int(report["earned"])]
	if int(report["spent"]) > 0:
		lines.append("You spent %d gold." % int(report["spent"]))
	lines.append("You have %d gold." % int(report["gold"]))
	var walked := int(report.get("walkouts", 0))
	if walked > 0:
		lines.append("%d customer%s found nothing to buy." % [walked, "" if walked == 1 else "s"])
	var gone: Array = report.get("sold_out", [])
	if not gone.is_empty():
		var names: Array = []
		for item in gone:
			names.append(str(session.content["items"].get(str(item), {}).get("name", item)))
		lines.append("Sold out: %s." % ", ".join(names))
	lines.append("Fill your shelves, then turn the light on for the next day.")
	_show_note("Day %d is over" % int(report["day"]), lines, "Close", func() -> void: report_panel.visible = false)

# Says how a fight went, once, until it is closed.
func _refresh_fight_result() -> void:
	var result := str(session.combat.get("result", ""))
	if result == "":
		if fight_result_up:
			fight_result_up = false
			report_panel.visible = false
		return
	if fight_result_up:
		return
	fight_result_up = true
	var lines: Array = []
	if result == "victory":
		if int(session.combat.get("won_gold", 0)) > 0:
			lines.append("You won %d gold." % int(session.combat["won_gold"]))
		if str(session.combat.get("opened", "")) != "":
			lines.append("The next guardian waits in %s. Open Map to fight it." % str(session.combat["opened"]))
		if bool(session.combat.get("skirmish", false)):
			lines.append("The bad spirit is gone.")
		lines.append("Your spirits got stronger.")
	else:
		lines.append("You lost nothing. Your shop is fine.")
		lines.append("Bring more spirits, press Dodge when an enemy glows, and try again.")
	_show_note("You won!" if result == "victory" else "You lost this fight", lines, "OK", func() -> void: session.dismiss_combat())

func _show_note(title: String, lines: Array, button: String, done: Callable) -> void:
	close_menus()
	# It comes back by itself once this is closed.
	spirit_picker.visible = false
	close_shelf_numbers()
	for child in report_panel.get_children():
		child.queue_free()
	var box := VBoxContainer.new()
	box.position = Vector2(26, 18)
	box.custom_minimum_size = Vector2(468, 0)
	box.add_theme_constant_override("separation", 8)
	report_panel.add_child(box)
	var head := _caption(title)
	head.add_theme_font_size_override("font_size", 30)
	box.add_child(head)
	for text in lines:
		var row := _line(str(text))
		row.add_theme_font_size_override("font_size", 20)
		row.custom_minimum_size = Vector2(468, 0)
		box.add_child(row)
	var shut := _small(button, done)
	shut.custom_minimum_size = Vector2(0, 58)
	shut.add_theme_font_size_override("font_size", 21)
	box.add_child(shut)
	var tall := box.get_combined_minimum_size().y + 40.0
	report_panel.offset_left = -260
	report_panel.offset_right = 260
	report_panel.offset_top = -tall * 0.5
	report_panel.offset_bottom = tall * 0.5
	report_panel.visible = true
	report_panel.move_to_front()

class MoveStick extends Control:
	const PAD := 193.6 # 176 grown by 10 percent
	# The finger can start the stick this much higher than the pad is wide.
	const REACH := 232.32 # PAD grown by 20 percent in height
	# The finger can also start the stick this much further toward the middle of the screen.
	const WIDE := 302.016 # PAD grown by 30 percent in width, then by another 20 percent
	const TRAVEL := 67.76
	const RING := 82.28
	const KNOB := 31.46
	var home := Vector2(96.8, 135.52)
	var base := Vector2(96.8, 135.52)
	var knob := Vector2(96.8, 135.52)
	var touch_index := -1
	var mouse_held := false

	func _ready() -> void:
		custom_minimum_size = Vector2(WIDE, REACH)
		mouse_filter = Control.MOUSE_FILTER_STOP
		resized.connect(_park)

	func _rest_home() -> Vector2:
		var h := REACH
		if size.y > 1.0:
			h = size.y
		# Keep the idle knob on the original pad, and let presses start above and beside it.
		return Vector2(PAD * 0.5, h - PAD * 0.5)

	func _park() -> void:
		home = _rest_home()
		if touch_index < 0 and not mouse_held:
			base = home
			knob = home
			queue_redraw()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			_release()

	# Presses start on the pad. Drags and releases are read here so the finger
	# can leave the pad without the last direction staying held.
	func _input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			if event.pressed and touch_index < 0 and _owns(event.position):
				touch_index = event.index
				_begin(_to_local(event.position))
				get_viewport().set_input_as_handled()
			elif not event.pressed and event.index == touch_index:
				_release()
				get_viewport().set_input_as_handled()
		elif event is InputEventScreenDrag and event.index == touch_index:
			_drag(_to_local(event.position))
			get_viewport().set_input_as_handled()
		elif touch_index >= 0 and (event is InputEventMouseButton or event is InputEventMouseMotion):
			get_viewport().set_input_as_handled()
		elif touch_index < 0 and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and _owns(event.position):
				mouse_held = true
				_begin(_to_local(event.position))
				get_viewport().set_input_as_handled()
			elif not event.pressed and mouse_held:
				_release()
				get_viewport().set_input_as_handled()
		elif mouse_held and event is InputEventMouseMotion:
			_drag(_to_local(event.position))
			get_viewport().set_input_as_handled()

	func _owns(global_pos: Vector2) -> bool:
		return Rect2(Vector2.ZERO, size).has_point(_to_local(global_pos))

	func _to_local(global_pos: Vector2) -> Vector2:
		return get_global_transform_with_canvas().affine_inverse() * global_pos

	func _begin(local: Vector2) -> void:
		home = _rest_home()
		base = _limit_base(local)
		knob = base
		Game.set_stick(Vector2.ZERO)
		queue_redraw()

	func _drag(local: Vector2) -> void:
		var delta := local - base
		if delta.length() > TRAVEL:
			base = _limit_base(local - delta.normalized() * TRAVEL)
			delta = local - base
			if delta.length() > TRAVEL:
				delta = delta.normalized() * TRAVEL
		knob = base + delta
		Game.set_stick(delta / TRAVEL)
		queue_redraw()

	func _limit_base(local_point: Vector2) -> Vector2:
		var xform := get_global_transform_with_canvas()
		var global_p := xform * local_point
		var screen := get_viewport().get_visible_rect().size
		global_p.x = clampf(global_p.x, RING, maxf(RING + 40.0, screen.x * 0.46))
		global_p.y = clampf(global_p.y, RING, maxf(RING, screen.y - RING))
		return xform.affine_inverse() * global_p

	func _release() -> void:
		touch_index = -1
		mouse_held = false
		home = _rest_home()
		base = home
		knob = home
		Game.set_stick(Vector2.ZERO)
		queue_redraw()

	func _draw() -> void:
		draw_circle(base, RING, Color(0.95, 0.91, 0.84, 0.16))
		draw_arc(base, RING, 0, TAU, 32, Color(0.93, 0.76, 0.38, 0.7), 2.0)
		draw_circle(knob, KNOB, Color(0.93, 0.76, 0.38, 0.9))

# The gold arrow of the first-day guide: it hangs over the place to go, or sits
# at the edge of the screen pointing the way when that place is out of view.
class GuideArrow extends Control:
	const MARGIN := Vector2(150, 190)
	var spot := Vector3.INF
	var tip := Vector2.ZERO
	var angle := PI * 0.5
	var t := 0.0

	func point_at(cam: Camera3D, target: Vector3, here: Vector3) -> void:
		spot = target
		var view := get_viewport_rect().size
		var inner := Rect2(MARGIN, view - MARGIN * 2.0)
		# Hang over the thing itself, lower down when its top is off the screen.
		for lift in [2.3, 1.5, 0.8]:
			var over := target + Vector3(0, float(lift), 0)
			if not cam.is_position_behind(over) and inner.has_point(cam.unproject_position(over)):
				tip = cam.unproject_position(over)
				angle = PI * 0.5
				queue_redraw()
				return
		# Out of sight: point the way to walk. Straight ahead is up the screen.
		var gap := target - here
		var right := cam.global_transform.basis.x
		var ahead := Vector3(right.z, 0, -right.x)
		var dir := Vector2(gap.dot(right), -gap.dot(ahead)).normalized()
		if dir.length() < 0.1:
			dir = Vector2.DOWN
		var reach := inner.size * 0.5
		var k := minf(reach.x / maxf(0.001, absf(dir.x)), reach.y / maxf(0.001, absf(dir.y)))
		tip = view * 0.5 + dir * k
		angle = dir.angle()
		queue_redraw()

	func _process(delta: float) -> void:
		t += delta

	func _draw() -> void:
		var along := Vector2.from_angle(angle)
		var side := along.orthogonal()
		var at := tip - along * (10.0 + 8.0 * absf(sin(t * 3.2)))
		var body := PackedVector2Array([
			at,
			at - along * 30.0 + side * 26.0,
			at - along * 30.0 + side * 11.0,
			at - along * 62.0 + side * 11.0,
			at - along * 62.0 - side * 11.0,
			at - along * 30.0 - side * 11.0,
			at - along * 30.0 - side * 26.0,
		])
		var line := body.duplicate()
		line.append(body[0])
		draw_colored_polygon(body, Color(1.0, 0.8, 0.3, 0.95))
		draw_polyline(line, Color(0.18, 0.11, 0.05, 0.95), 4.0, true)

class CameraSwapIcon extends Control:
	const INK := Color(0.95, 0.91, 0.84)

	func _draw() -> void:
		var c := size * 0.5
		var u := minf(size.x, size.y) / 84.0
		var body := Rect2(c + Vector2(-17, -9) * u, Vector2(34, 22) * u)
		draw_rect(Rect2(c + Vector2(-7, -14) * u, Vector2(14, 6) * u), INK)
		draw_rect(body, INK)
		draw_circle(c + Vector2(0, 2) * u, 7.5 * u, Color(0.22, 0.17, 0.13))
		draw_circle(c + Vector2(0, 2) * u, 4.5 * u, INK)
		draw_rect(Rect2(c + Vector2(9, -6) * u, Vector2(4, 3) * u), Color(0.22, 0.17, 0.13))
		# A circular arrow around the camera, running clockwise with its head at the top right.
		var r := 31.0 * u
		var start := deg_to_rad(-60.0)
		var finish := deg_to_rad(230.0)
		draw_arc(c, r, start, finish, 40, INK, 3.5 * u, true)
		var tip := c + Vector2(cos(start), sin(start)) * r
		var along := Vector2(sin(start), -cos(start))
		var out := Vector2(cos(start), sin(start))
		var head := PackedVector2Array([tip + along * 9.0 * u, tip + out * 7.0 * u - along * 2.0 * u, tip - out * 7.0 * u - along * 2.0 * u])
		draw_colored_polygon(head, INK)
