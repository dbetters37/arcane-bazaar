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
var level_button: Button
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
var spirit_grid: GridContainer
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
var board_drag := false
var board_drag_accum := 0.0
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
	_bar()
	_clock()
	_level_button()
	_leave_button()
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
	_menu_scrim()
	toast_label = Label.new()
	toast_label.position = Vector2(24 + MoveStick.WIDE + 16, 640)
	toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_label.add_theme_color_override("font_color", Color(0.98, 0.86, 0.55))
	toast_label.add_theme_font_size_override("font_size", 18)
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
	panel.size = Vector2(760, 32)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	bar = Label.new()
	bar.position = Vector2(16, 12)
	bar.size = Vector2(740, 24)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	add_child(bar)
	var row := HBoxContainer.new()
	row.position = Vector2(8, 46)
	row.add_theme_constant_override("separation", 6)
	add_child(row)
	row.add_child(_small("Order", func() -> void: _toggle_catalog()))
	row.add_child(_small("Gather", func() -> void: toggle_gather()))
	row.add_child(_small("Kitchen", func() -> void: toggle_kitchen()))
	row.add_child(_small("Craft", func() -> void: toggle_craft()))
	row.add_child(_small("Spirits", func() -> void: toggle_profiles()))
	row.add_child(_small("Ledger", func() -> void: _toggle_book()))
	board_button = _small("Board", func() -> void: toggle_board())
	board_button.clip_contents = false
	row.add_child(board_button)
	board_badge_panel = Panel.new()
	board_badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_badge_panel.position = Vector2(54, -8)
	board_badge_panel.size = Vector2(22, 22)
	board_badge_panel.visible = false
	board_badge_panel.z_index = 2
	var badge_style := StyleBoxFlat.new()
	badge_style.bg_color = Color(0.75, 0.16, 0.14)
	badge_style.set_corner_radius_all(11)
	board_badge_panel.add_theme_stylebox_override("panel", badge_style)
	board_button.add_child(board_badge_panel)
	board_badge = Label.new()
	board_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_badge.set_anchors_preset(Control.PRESET_FULL_RECT)
	board_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	board_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	board_badge.add_theme_font_size_override("font_size", 13)
	board_badge.add_theme_color_override("font_color", Color.WHITE)
	board_badge_panel.add_child(board_badge)
	row.add_child(_small("Map", func() -> void: toggle_map()))
	edit_button = _small("Edit", func() -> void: world.toggle_edit())
	row.add_child(edit_button)

func _clock() -> void:
	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	panel.offset_left = -196
	panel.offset_top = 8
	panel.offset_right = -8
	panel.offset_bottom = 92
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	leave_button = Button.new()
	leave_button.name = "LeaveButton"
	leave_button.text = "Leave"
	leave_button.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	leave_button.offset_left = -132
	leave_button.offset_top = -10
	leave_button.offset_right = -16
	leave_button.offset_bottom = 46
	leave_button.custom_minimum_size = Vector2(116, 56)
	leave_button.visible = false
	leave_button.pressed.connect(func() -> void:
		world.leave_spirit_world()
	)
	add_child(leave_button)

func _level_button() -> void:
	level_button = Button.new()
	level_button.text = "Level"
	level_button.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	level_button.offset_left = -132
	level_button.offset_top = 60
	level_button.offset_right = -16
	level_button.offset_bottom = 116
	level_button.custom_minimum_size = Vector2(116, 56)
	level_button.pressed.connect(func() -> void:
		var level: int = session.raise_level()
		toast("Shop level %d." % level)
	)
	add_child(level_button)
	spirit_button = Button.new()
	spirit_button.text = "Choose spirit"
	spirit_button.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	spirit_button.offset_left = -172
	spirit_button.offset_top = 124
	spirit_button.offset_right = -16
	spirit_button.offset_bottom = 172
	spirit_button.visible = false
	spirit_button.modulate = Color(1.0, 0.86, 0.5)
	spirit_button.pressed.connect(open_spirit_picker)
	add_child(spirit_button)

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
		storage_box.add_child(_chest_section(title, list, CHEST_GROUP_COLORS[group], "Take 1 carries a single item to the circle."))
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
	about.add_theme_font_size_override("font_size", 13)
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
	one.tooltip_text = "Carry a single one to the summoning circle."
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
	gather_panel.offset_top = 92
	gather_panel.offset_right = -16
	gather_panel.offset_bottom = -116
	gather_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.09, 0.08, 1)
	style.set_corner_radius_all(8)
	gather_panel.add_theme_stylebox_override("panel", style)
	add_child(gather_panel)
	var title := Label.new()
	title.text = "Gathering"
	title.position = Vector2(16, 8)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	gather_panel.add_child(title)
	var blurb := Label.new()
	blurb.text = "Send spirits through the otherworld door. They pick what a product needs and carry it back to the shop chest."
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
	gather_grid.columns = 2 if width < 1100.0 else 3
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
	var products: Array = session.forage_products()
	var pick := str(gather_pick.get(wid, ""))
	if pick == "" and products.has("healing_potion"):
		pick = "healing_potion"
	elif pick == "" and not products.is_empty():
		pick = str(products[0])
	return pick

func _gather_keep(w: Dictionary) -> int:
	if str(w.get("role", "")) == "forage":
		return int(w["forage"].get("keep", session.FORAGE_KEEP))
	return int(gather_keep.get(str(w["id"]), session.FORAGE_KEEP))

func _gather_needs_text(w: Dictionary) -> String:
	var product := _gather_product(w)
	var need: Dictionary = session.product_ingredients(product)
	var keep := _gather_keep(w)
	var lines: Array = []
	for item in need.keys():
		var spec: Dictionary = session.content["items"].get(str(item), {})
		lines.append("%s ×%d  —  %s  ·  chest %d/%d" % [str(spec.get("name", item)), int(need[item]), session.plant_for(str(item)), session.chest_count(str(item)), keep * int(need[item])])
	return "\n".join(lines)

func _gather_card(w: Dictionary) -> Panel:
	var wid := str(w["id"])
	var out := str(w.get("role", "")) == "forage"
	var defn: Dictionary = session.spirits[str(w["spirit_id"])]
	var card := Panel.new()
	card.custom_minimum_size = Vector2(440, 390)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.16, 0.12, 1) if out else Color(0.16, 0.13, 0.11, 1)
	style.border_color = Color(0.55, 0.78, 0.45) if out else Color(0.42, 0.34, 0.26)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	card.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 12
	box.offset_top = 10
	box.offset_right = -12
	box.offset_bottom = -10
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
	box.add_child(_caption("Gather for"))
	var picks := GridContainer.new()
	picks.columns = 3
	picks.add_theme_constant_override("h_separation", 6)
	picks.add_theme_constant_override("v_separation", 6)
	box.add_child(picks)
	var current := _gather_product(w)
	for product in session.forage_products():
		var pid := str(product)
		var label := str(session.content["items"][pid]["name"])
		var b := _small(label, _pick_gather.bind(wid, pid))
		b.custom_minimum_size = Vector2(128, 40)
		b.toggle_mode = true
		b.set_pressed_no_signal(pid == current)
		b.modulate = Color(1.0, 0.94, 0.7) if pid == current else Color(0.86, 0.82, 0.76)
		b.tooltip_text = label
		b.disabled = bool(w["suspended"])
		picks.add_child(b)
	var needs := Label.new()
	needs.add_theme_font_size_override("font_size", 13)
	needs.add_theme_color_override("font_color", Color(0.86, 0.8, 0.7))
	needs.text = _gather_needs_text(w)
	box.add_child(needs)
	gather_needs[wid] = needs
	var keep_row := HBoxContainer.new()
	keep_row.add_theme_constant_override("separation", 8)
	var keep_label := Label.new()
	keep_label.text = "Keep in chest, each"
	keep_label.add_theme_color_override("font_color", Color(0.86, 0.8, 0.7))
	keep_row.add_child(keep_label)
	var keep := SpinBox.new()
	keep.min_value = 1
	keep.max_value = 48
	keep.value = _gather_keep(w)
	keep.custom_minimum_size = Vector2(96, 36)
	keep.value_changed.connect(_set_gather_keep.bind(wid))
	keep_row.add_child(keep)
	box.add_child(keep_row)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var act: Button
	if bool(w["suspended"]):
		act = _small("Away on an expedition", func() -> void: pass)
		act.disabled = true
	elif out and bool(w["forage"].get("recall", false)):
		act = _small("Heading home…", func() -> void: pass)
		act.disabled = true
	elif out:
		act = _small("Call back", _recall_gatherer.bind(wid))
	else:
		act = _small("Send through the door", _send_gatherer.bind(wid))
		act.modulate = Color(0.75, 1.0, 0.7)
	act.custom_minimum_size = Vector2(0, 46)
	box.add_child(act)
	return card

func _pick_gather(wid: String, product: String) -> void:
	var w: Dictionary = session.get_worker(wid)
	if w.is_empty():
		return
	gather_pick[wid] = product
	if str(w.get("role", "")) == "forage":
		session.send_forager(wid, product, _gather_keep(w))
		toast("%s now gathers for %s." % [w["name"], session.content["items"][product]["name"]])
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
		toast("%s heads for the otherworld door." % w["name"])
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
	stove_panel.offset_top = 92
	stove_panel.offset_right = -16
	stove_panel.offset_bottom = -116
	stove_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.09, 0.08, 1)
	style.set_corner_radius_all(8)
	stove_panel.add_theme_stylebox_override("panel", style)
	add_child(stove_panel)
	var scroll := ScrollContainer.new()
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
	for wid in stove_rows.keys():
		var w: Dictionary = session.get_worker(str(wid))
		if not w.is_empty():
			(stove_rows[wid] as Label).text = session.forage_status(w)

func _stove_status_text(stove: Dictionary, cook: Dictionary) -> String:
	var product := str(stove["stove"]["recipe"])
	var name := str(session.content["items"].get(product, {}).get("name", product))
	var lines: Array = []
	if cook.is_empty():
		lines.append("No cook yet. Assign a spirit below.")
	else:
		lines.append("%s  ·  %s" % [cook["name"], session.forage_status(cook)])
	lines.append("%s stored: %d of %d (%d boxed by the kitchen door)   ·   ingredients in the chest for %d more   ·   made here: %d" % [name, session.cook_stock(product), int(stove["stove"].get("keep", session.COOK_KEEP)), session.pack_box_count(product), session._chest_batches(product), int(stove["stove"].get("made", 0))])
	var prep: Dictionary = session.prep_table()
	if not prep.is_empty():
		var bag: Dictionary = session.ledger.locations.get(session.prep_loc(prep), {})
		var parts: Array = []
		for item in bag.keys():
			parts.append("%d %s" % [int(bag[item]), str(session.content["items"].get(str(item), {}).get("name", item))])
		parts.sort()
		lines.append("Prep counter: " + (", ".join(parts) if not parts.is_empty() else "empty"))
		if not session._hauler_present():
			lines.append("No hauler yet, so the cook fetches ingredients from the chest. Give a spirit the Hauler job to keep the prep counter filled.")
	if not session.shelf_takes(product):
		lines.append("No shelf holds %s yet. Stock a board with them once and the restocker keeps it full." % name)
	return "\n".join(lines)

func _build_stove_panel(stove: Dictionary, cook: Dictionary) -> void:
	for child in stove_box.get_children():
		stove_box.remove_child(child)
		child.queue_free()
	stove_rows.clear()
	var head := HBoxContainer.new()
	var title := Label.new()
	title.text = "%s  ·  Kitchen" % str(stove.get("name", "Stove"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	head.add_child(title)
	var close := _small("Close", close_stove)
	close.custom_minimum_size = Vector2(92, 44)
	head.add_child(close)
	stove_box.add_child(head)
	var blurb := _caption("The hauler sets ingredients on the prep counter. The cook takes whatever it can cook from there, cooks it here, and stacks the results in boxes by the kitchen door for the restocker.")
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	blurb.custom_minimum_size = Vector2(600, 0)
	stove_box.add_child(blurb)
	stove_status = Label.new()
	stove_status.add_theme_color_override("font_color", Color(0.65, 0.86, 0.55))
	stove_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stove_status.custom_minimum_size = Vector2(600, 0)
	stove_box.add_child(stove_status)
	stove_box.add_child(_caption("Recipe"))
	var grid := GridContainer.new()
	grid.columns = 3 if get_viewport().get_visible_rect().size.x >= 1100.0 else 2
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
	keep_label.text = "Cook until the chest holds"
	keep_label.add_theme_color_override("font_color", Color(0.86, 0.8, 0.7))
	keep_row.add_child(keep_label)
	var keep := SpinBox.new()
	keep.min_value = 1
	keep.max_value = 96
	keep.value = int(stove["stove"].get("keep", session.COOK_KEEP))
	keep.custom_minimum_size = Vector2(100, 36)
	keep.value_changed.connect(func(v: float) -> void:
		var st: Dictionary = session.get_piece(stove_id)
		if not st.is_empty():
			st["stove"]["keep"] = int(v)
	)
	keep_row.add_child(keep)
	stove_box.add_child(keep_row)
	stove_box.add_child(_caption("Cook"))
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

func _craft_panel() -> void:
	craft_panel = Panel.new()
	craft_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	craft_panel.offset_left = 24 + MoveStick.WIDE + 16
	craft_panel.offset_top = 92
	craft_panel.offset_right = -16
	craft_panel.offset_bottom = -116
	craft_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.09, 0.07, 1)
	style.set_corner_radius_all(8)
	craft_panel.add_theme_stylebox_override("panel", style)
	add_child(craft_panel)
	var scroll := ScrollContainer.new()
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
	for wid in craft_rows.keys():
		var who: Dictionary = session.get_worker(str(wid))
		if not who.is_empty():
			(craft_rows[wid] as Label).text = session.forage_status(who)

func _craft_status_text(table: Dictionary, maker: Dictionary) -> String:
	var product := str(table["craft"]["recipe"])
	var name := str(session.content["items"].get(product, {}).get("name", product))
	var lines: Array = []
	if maker.is_empty():
		lines.append("No one at the table yet. Assign a spirit below.")
	else:
		lines.append("%s  ·  %s" % [maker["name"], session.forage_status(maker)])
	lines.append("%s stored: %d of %d (%d boxed by the craft door)   ·   ingredients in the chest for %d more   ·   made here: %d" % [name, session.craft_stock(product), int(table["craft"].get("keep", session.COOK_KEEP)), session.craft_pack_box_count(product), session._chest_batches(product), int(table["craft"].get("made", 0))])
	var bench: Dictionary = session.craft_bench()
	if not bench.is_empty():
		var bag: Dictionary = session.ledger.locations.get(session.bench_loc(bench), {})
		var parts: Array = []
		for item in bag.keys():
			parts.append("%d %s" % [int(bag[item]), str(session.content["items"].get(str(item), {}).get("name", item))])
		parts.sort()
		lines.append("Bench: " + (", ".join(parts) if not parts.is_empty() else "empty"))
		if not session._hauler_present():
			lines.append("No hauler yet, so the maker fetches ingredients from the chest. Give a spirit the Hauler job to keep the bench filled.")
	if not session.shelf_takes(product):
		lines.append("No shelf holds %s yet. Stock a board with them once and the restocker keeps it full." % name)
	return "\n".join(lines)

func _build_craft_panel(table: Dictionary, maker: Dictionary) -> void:
	for child in craft_box.get_children():
		craft_box.remove_child(child)
		child.queue_free()
	craft_rows.clear()
	var head := HBoxContainer.new()
	var title := Label.new()
	title.text = "%s  ·  Workshop" % str(table.get("name", "Crafting table"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	head.add_child(title)
	var close := _small("Close", close_craft)
	close.custom_minimum_size = Vector2(92, 44)
	head.add_child(close)
	craft_box.add_child(head)
	var blurb := _caption("The hauler sets ingredients on the bench. The assigned spirit takes them, works them at this table, and stacks the results in boxes by the craft door for the restocker.")
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	blurb.custom_minimum_size = Vector2(600, 0)
	craft_box.add_child(blurb)
	craft_status = Label.new()
	craft_status.add_theme_color_override("font_color", Color(0.78, 0.7, 0.48))
	craft_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	craft_status.custom_minimum_size = Vector2(600, 0)
	craft_box.add_child(craft_status)
	craft_box.add_child(_caption("Recipe"))
	var grid := GridContainer.new()
	grid.columns = 3 if get_viewport().get_visible_rect().size.x >= 1100.0 else 2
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
	keep_label.text = "Make until the chest holds"
	keep_label.add_theme_color_override("font_color", Color(0.86, 0.8, 0.7))
	keep_row.add_child(keep_label)
	var keep := SpinBox.new()
	keep.min_value = 1
	keep.max_value = 96
	keep.value = int(table["craft"].get("keep", session.COOK_KEEP))
	keep.custom_minimum_size = Vector2(100, 36)
	keep.value_changed.connect(func(v: float) -> void:
		var st: Dictionary = session.get_piece(craft_id)
		if not st.is_empty():
			st["craft"]["keep"] = int(v)
	)
	keep_row.add_child(keep)
	craft_box.add_child(keep_row)
	craft_box.add_child(_caption("At the table"))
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
	farm_panel.offset_top = 92
	farm_panel.offset_right = -16
	farm_panel.offset_bottom = -116
	farm_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.09, 0.08, 1)
	style.set_corner_radius_all(8)
	farm_panel.add_theme_stylebox_override("panel", style)
	add_child(farm_panel)
	var scroll := ScrollContainer.new()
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
	grid.columns = 3 if get_viewport().get_visible_rect().size.x >= 1100.0 else 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	farm_box.add_child(grid)
	var current := str(bed.get("crop", ""))
	for crop in session.crop_ids():
		var cid := str(crop)
		if not session.crop_unlocked(cid) and cid != current and session.seed_count(cid) <= 0:
			continue
		var spec: Dictionary = session.crop_spec(cid)
		var text := "%s  ·  %d in the tin\n%d a harvest  ·  ripe in %s" % [str(spec["name"]), session.seed_count(cid), int(bed["slots"]) * int(spec.get("yield", 1)), _days_text(session.crop_days(cid))]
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
		short.text = "Not enough %s seeds. Buy a packet on the Seeds tab of the shop." % session.crop_spec(current)["name"]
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
				toast("Planted %d seeds from the seed tin." % int(res.get("used", 0)))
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
	spirit_picker.offset_left = 24 + MoveStick.WIDE + 16
	spirit_picker.offset_top = 92
	spirit_picker.offset_right = -16
	spirit_picker.offset_bottom = -116
	spirit_picker.visible = false
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.11, 0.09, 0.08, 1)
	panel_style.set_corner_radius_all(8)
	spirit_picker.add_theme_stylebox_override("panel", panel_style)
	add_child(spirit_picker)
	spirit_title = Label.new()
	spirit_title.position = Vector2(16, 8)
	spirit_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spirit_title.add_theme_font_size_override("font_size", 22)
	spirit_title.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	spirit_picker.add_child(spirit_title)
	spirit_blurb = Label.new()
	spirit_blurb.position = Vector2(16, 44)
	spirit_blurb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spirit_blurb.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	spirit_picker.add_child(spirit_blurb)
	var later := _small("Later", close_spirit_picker)
	later.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	later.offset_left = -108
	later.offset_top = 12
	later.offset_right = -16
	later.offset_bottom = 56
	spirit_picker.add_child(later)
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 12
	scroll.offset_top = 76
	scroll.offset_right = -12
	scroll.offset_bottom = -12
	spirit_picker.add_child(scroll)
	spirit_grid = GridContainer.new()
	spirit_grid.columns = 4
	spirit_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spirit_grid.add_theme_constant_override("h_separation", 12)
	spirit_grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(spirit_grid)

func open_spirit_picker() -> void:
	if session.grants_pending <= 0:
		return
	catalog.visible = false
	close_shelf_numbers()
	spirit_sig = ""
	spirit_picker.visible = true
	_refresh_spirit_picker()

func close_spirit_picker() -> void:
	spirit_later_level = int(session.shop_level)
	spirit_picker.visible = false

func _refresh_spirit_picker() -> void:
	if spirit_picker == null:
		return
	var pending := int(session.grants_pending)
	if pending > 0 and not spirit_picker.visible and int(session.shop_level) != spirit_later_level:
		open_spirit_picker()
		return
	spirit_button.visible = pending > 0 and not spirit_picker.visible
	if spirit_button.visible:
		spirit_button.text = "Choose spirit" if pending == 1 else "Choose spirits (%d)" % pending
	if not spirit_picker.visible:
		return
	if pending <= 0:
		spirit_picker.visible = false
		return
	var width := get_viewport().get_visible_rect().size.x
	spirit_grid.columns = 2 if width < 900.0 else 4
	var sig := "%d:%d:%d" % [pending, session.owned.size(), int(session.shop_level)]
	if sig == spirit_sig:
		return
	spirit_sig = sig
	spirit_title.text = "Shop level %d. Choose a spirit to join you." % int(session.shop_level)
	if session.owned.size() == 1:
		spirit_blurb.text = "Your second spirit works in the shop and restocks the displays from boxes."
	else:
		spirit_blurb.text = "New spirits join you in the spirit world. You can change their job in the Ledger."
	if pending > 1:
		spirit_blurb.text += "  %d choices waiting." % pending
	for child in spirit_grid.get_children():
		spirit_grid.remove_child(child)
		child.queue_free()
	for id in session.spirits.keys():
		if session.owned.has(id):
			continue
		spirit_grid.add_child(_spirit_card(str(id)))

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
	profile_panel.offset_top = 92
	profile_panel.offset_right = -16
	profile_panel.offset_bottom = -116
	profile_panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.09, 0.1, 1)
	style.set_corner_radius_all(8)
	profile_panel.add_theme_stylebox_override("panel", style)
	add_child(profile_panel)
	var scroll := ScrollContainer.new()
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
	summary.text = str(spec.get("summary", ""))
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
		grid.columns = 3 if get_viewport().get_visible_rect().size.x >= 1100.0 else 2
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 8)
		var current: String = session.job_of(w)
		var staffed := job_counts()
		for choice in session.job_choices(w):
			var jid := str(choice["id"])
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
		blurb.add_theme_font_size_override("font_size", 13)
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
		xp.add_theme_font_size_override("font_size", 13)
		xp.add_theme_color_override("font_color", Color(0.78, 0.74, 0.68))
		mid.add_child(xp)
		grid.add_child(mid)
		var speed := Label.new()
		speed.add_theme_color_override("font_color", Color(0.65, 0.86, 0.55))
		speed.custom_minimum_size = Vector2(110, 0)
		grid.add_child(speed)
		profile_live[str(row["id"])] = {"level": level, "bar": bar, "xp": xp, "speed": speed}
	var note := _caption("Every spirit has the same ten skills, each from 1 to 99. The work skills speed that job. Charisma raises commission pay, Speed shortens the walk and the task, Health and Strength grow in battle, and Strength also helps a spirit carry more. Press and hold any spirit in the world to open its profile.")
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

func _spirit_card(spirit_id: String) -> Panel:
	var spec: Dictionary = session.spirits[spirit_id]
	var card := _order_card()
	card.custom_minimum_size = Vector2(212, 252)
	var box := VBoxContainer.new()
	box.position = Vector2(10, 8)
	box.custom_minimum_size = Vector2(192, 236)
	box.size = Vector2(192, 236)
	box.add_theme_constant_override("separation", 4)
	card.add_child(box)
	var name_label := Label.new()
	name_label.text = str(spec.get("name", spirit_id))
	name_label.add_theme_font_size_override("font_size", 19)
	name_label.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	box.add_child(name_label)
	var kind := Label.new()
	kind.text = "%s  ·  %s" % [str(spec.get("element", "")).capitalize(), str(spec.get("role", "")).capitalize()]
	kind.add_theme_font_size_override("font_size", 13)
	kind.add_theme_color_override("font_color", _element_color(str(spec.get("element", ""))))
	box.add_child(kind)
	var summary := Label.new()
	summary.text = str(spec.get("summary", ""))
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.custom_minimum_size = Vector2(192, 0)
	summary.max_lines_visible = 4
	summary.size_flags_vertical = Control.SIZE_EXPAND_FILL
	summary.add_theme_font_size_override("font_size", 13)
	summary.add_theme_color_override("font_color", Color(0.78, 0.74, 0.68))
	box.add_child(summary)
	var perks := Label.new()
	perks.text = spirit_perks(spirit_id)
	perks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	perks.custom_minimum_size = Vector2(192, 0)
	perks.add_theme_font_size_override("font_size", 13)
	perks.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	box.add_child(perks)
	var best := Label.new()
	best.text = best_skills_text(session.start_levels(spirit_id), 2)
	best.add_theme_font_size_override("font_size", 13)
	best.add_theme_color_override("font_color", Color(0.65, 0.86, 0.55))
	box.add_child(best)
	var choose := _small("Choose", _pick_spirit.bind(spirit_id))
	choose.custom_minimum_size = Vector2(192, 40)
	box.add_child(choose)
	return card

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
	var gap := 60.0
	var x := clampf(sum_x / placed.size() - 26.0, 8.0, view.x - 170.0)
	var mid := 0.0
	for entry in placed:
		mid += float(entry["y"])
	mid /= placed.size()
	var top := clampf(mid - gap * (placed.size() - 1) * 0.5 - 26.0, 8.0, maxf(8.0, view.y - gap * placed.size() - 8.0))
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
			back.position = number.position + Vector2(60, 0)
		var note: Label = row["note"]
		note.visible = note.text != ""
		if carrying:
			note.position = number.position + Vector2(60, 9)
		else:
			note.position = number.position + Vector2(0, -28)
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
		number.custom_minimum_size = Vector2(52, 52)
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
		elif not carrying:
			var listed := str(boards[i].get("item", ""))
			var qty := int(boards[i].get("qty", 0))
			if listed != "" and qty > 0:
				var name := str(session.content["items"].get(session._base(listed), {}).get("name", listed))
				note.text = "%d/%d %s" % [qty, session.BOARD_LIMIT, name]
				note.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
				note_box.bg_color = Color(0.11, 0.09, 0.08, 0.9)
				number.tooltip_text = note.text
		shelf_numbers.add_child(note)
		var back := Button.new()
		back.text = "Return"
		back.custom_minimum_size = Vector2(96, 52)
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
		"Costs %dg each to order (%dg a box)" % [cost, session.box_price(session._base(item))],
		"Fair price %dg" % fair,
		"Profit %dg each at your price" % (price - cost),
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
		toast(str(res.get("error", "cannot box that shelf")))
	shelf_number_sig = ""

func _counter_card() -> void:
	counter_card = PanelContainer.new()
	counter_card.visible = false
	counter_card.position = Vector2(24, 148)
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
	company_card.position = Vector2(24, 148)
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
	var show: bool = session.view_area != "expedition" and not world.edit_mode and session.nearest_spirit() != ""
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
	if str(w.get("say", "")) != "" and float(w.get("say_t", 0.0)) > 0.0:
		text += "\n" + str(w["say"])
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
	counter_card.visible = show and not world.edit_mode
	if not counter_card.visible:
		return
	counter_label.text = session.checkout_text()

func _alerts() -> void:
	# The log sits on a dark backdrop that grows with the text, so it reads over a bright floor.
	alerts_box = PanelContainer.new()
	alerts_box.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	alerts_box.offset_left = -300
	alerts_box.offset_top = 100
	alerts_box.offset_right = -12
	alerts_box.offset_bottom = 100
	alerts_box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	alerts_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var alert_style := StyleBoxFlat.new()
	alert_style.bg_color = Color(0.11, 0.09, 0.08, 0.55)
	alert_style.set_corner_radius_all(6)
	alert_style.content_margin_left = 8
	alert_style.content_margin_right = 8
	alert_style.content_margin_top = 4
	alert_style.content_margin_bottom = 4
	alerts_box.add_theme_stylebox_override("panel", alert_style)
	add_child(alerts_box)
	alerts = Label.new()
	alerts.custom_minimum_size.x = 272
	alerts.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	alerts.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	alerts.max_lines_visible = 8
	alerts.add_theme_font_size_override("font_size", 15)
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
	notebook.position = Vector2(180, 92)
	notebook.size = Vector2(760, 538)
	notebook.visible = false
	_dark_panel(notebook)
	add_child(notebook)
	var tabs := HBoxContainer.new()
	tabs.position = Vector2(12, 8)
	notebook.add_child(tabs)
	for page in ["overview", "stock", "spirits", "craft", "research", "contracts", "prices"]:
		tabs.add_child(_small(str(page).capitalize(), _show_page.bind(str(page))))
	tabs.add_child(_small("Refresh", func() -> void: _show_page(current_page)))
	var page_scroll := ScrollContainer.new()
	page_scroll.position = Vector2(12, 52)
	page_scroll.size = Vector2(736, 476)
	page_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	notebook.add_child(page_scroll)
	page_box = VBoxContainer.new()
	page_box.custom_minimum_size.x = 720
	page_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
	pause_panel.position = Vector2(460, 180)
	pause_panel.size = Vector2(320, 280)
	pause_panel.visible = false
	_dark_panel(pause_panel)
	add_child(pause_panel)
	var box := VBoxContainer.new()
	box.position = Vector2(16, 16)
	box.custom_minimum_size = Vector2(280, 240)
	pause_panel.add_child(box)
	box.add_child(_caption("Paused"))
	box.add_child(_small("Resume", func() -> void: show_pause(false)))
	box.add_child(_small("Save", func() -> void:
		if session.save_to(Game.save_path):
			toast_text("Saved.")
	))
	box.add_child(_small("Load", func() -> void:
		var result := str(session.load_from(Game.save_path))
		toast_text("Load: " + result)
	))
	box.add_child(_small("Main menu", func() -> void: world.leave_to_menu()))
	box.add_child(_small("Quit", func() -> void: world.get_tree().quit()))

func _map() -> void:
	map_panel = Panel.new()
	map_panel.position = Vector2(360, 80)
	map_panel.size = Vector2(520, 420)
	map_panel.visible = false
	_dark_panel(map_panel)
	add_child(map_panel)

func _combat() -> void:
	combat_box = VBoxContainer.new()
	combat_box.position = Vector2(220, 420)
	# The lines wrap, so without a width of its own the box shrinks to one
	# letter across and the fight status runs down the screen.
	combat_box.custom_minimum_size = Vector2(COMBAT_BOX_WIDE, 0)
	combat_box.visible = false
	combat_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(combat_box)

func _touch() -> void:
	var stick := MoveStick.new()
	stick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	stick.offset_left = 24
	stick.offset_bottom = -50
	stick.offset_right = 24 + MoveStick.WIDE
	stick.offset_top = -50 - MoveStick.REACH
	add_child(stick)
	var pad := VBoxContainer.new()
	pad.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	pad.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	pad.offset_left = -420
	pad.offset_top = -112
	pad.offset_right = -8
	pad.offset_bottom = -8
	pad.alignment = BoxContainer.ALIGNMENT_END
	pad.add_theme_constant_override("separation", 4)
	add_child(pad)
	var top := HBoxContainer.new()
	var bottom := HBoxContainer.new()
	top.alignment = BoxContainer.ALIGNMENT_END
	bottom.alignment = BoxContainer.ALIGNMENT_END
	top.add_theme_constant_override("separation", 4)
	bottom.add_theme_constant_override("separation", 4)
	pad.add_child(top)
	pad.add_child(bottom)
	touch_row = top
	top.add_child(_hold("Jump", "jump"))
	var door_b := _small("Door", func() -> void: world.press_door())
	door_b.custom_minimum_size = Vector2(84, 44)
	top.add_child(door_b)
	# Use is the E key for a finger. The summoning circle, the deposit square,
	# a customer's question and the end of a fight have no other touch control.
	top.add_child(_hold("Use", "interact"))
	purify_button = _hold("Purify", "purify")
	purify_button.visible = false
	top.add_child(purify_button)
	top.add_child(_hold("Dodge", "dodge"))
	top.add_child(_hold("Attack", "attack"))
	for pair in [["1", "ability_1"], ["2", "ability_2"], ["3", "ability_3"], ["Switch", "switch_spirit"]]:
		bottom.add_child(_hold(str(pair[0]), str(pair[1])))
	var menu := _small("Menu", func() -> void: show_pause(true))
	menu.custom_minimum_size = Vector2(84, 44)
	bottom.add_child(menu)

func _hold(text: String, action: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(78, 44)
	b.button_down.connect(func() -> void: Game.set_touch(action, true))
	b.button_up.connect(func() -> void: Game.set_touch(action, false))
	return b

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
	if toast_label != null:
		toast_label.text = text
		toast_label.visible = text != ""
		toast_label.reset_size()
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
		return "Expedition"
	return str(session.content.get("regions", {}).get(area, {}).get("name", area.capitalize()))

func refresh() -> void:
	leave_button.visible = str(session.view_area) == "meadow" and not bool(session.combat.get("active", false)) and not world.edit_mode
	bar.text = "v%s   Gold %d   Lv %d  xp %d/%d   Rep %d   %s" % [
		ProjectSettings.get_setting("application/config/version"),
		session.ledger.gold,
		session.shop_level,
		session.shop_xp,
		session._xp_need(),
		session.reputation,
		_area_name(session.view_area),
	]
	if clock_label != null:
		clock_label.text = session.clock_label()
		clock_label.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38) if session.light_on else Color(0.95, 0.91, 0.84))
	var lines: Array = []
	for row in session.problems.slice(0, 2):
		lines.append(str(row))
	if world.edit_mode:
		lines.append("Editing. Shop paused. Hold a shelf to drag it.")
	if edit_button != null:
		edit_button.modulate = Color(1.0, 0.78, 0.28) if world.edit_mode else Color(1, 1, 1)
	_refresh_board_badge()
	if session.carried_box != "":
		var carried: Dictionary = session.get_delivery(session.carried_box)
		if world.near_circle == "set":
			lines.append("Use (E) sets this on the circle.")
		elif world.near_deposit:
			lines.append("Use (E) sends this from the deposit square.")
		elif str(carried.get("kind")) == "stock" and world.near_chest:
			lines.append("Tap the chest to store this box.")
		elif str(carried.get("kind")) == "stock" and session.view_area == "meadow":
			if session._bought_in_boxes(str(carried.get("item", ""))):
				lines.append("%d/12 in the box. Keep going, or take it back through the door and stock a shelf." % int(carried.get("qty", 0)))
			else:
				lines.append("%d/12 in the box. The shop does not sell this; store it in a chest for crafting." % int(carried.get("qty", 0)))
		elif str(carried.get("kind")) == "stock" and not session._bought_in_boxes(str(carried.get("item", ""))):
			lines.append("The shop does not sell this. Tap a chest to store it for crafting.")
		elif str(carried.get("kind")) == "stock":
			lines.append("Tap a shelf, then a number to stock it. Use (E) sets the box down.")
		else:
			lines.append("Tap the floor to place the box. Use (E) sets it down.")
	elif world.near_circle == "take":
		lines.append("Use (E) takes the hallowed item.")
	elif world.near_circle == "lift":
		lines.append("Use (E) picks this back up.")
	elif world.near_box:
		lines.append("Tap a box to pick it up.")
	elif world.near_chest:
		lines.append("Tap the chest to see what is inside.")
	elif world.near_switch:
		lines.append("Tap the light switch, or press Use (E).")
	elif world.near_door:
		lines.append("Door opens the nearest door.")
	if not session.day_running and session.view_area == "shop":
		lines.append("Turn the light on to let customers in.")
	if str(session.combat.get("result", "")) != "":
		lines.append("Fight over. Use (E) returns to work.")
	if str(session.omen.get("state", "")) == "open":
		lines.append("Disturbance: %s. Open the board." % str(session.omen.get("name", "the shop")))
	if session.view_area == "shop" and session.checkout_waiting() and not session.player_at_counter():
		lines.append("A customer is waiting at the counter.")
	if session.view_area == "shop" and str(session.nearest_corrupted()) != "":
		lines.append("Hold to purify the corrupted customer.")
	_refresh_purify()
	if session.view_area == "shop" and session.shop_mess > 0:
		lines.append("The floor needs a sweep.")
	for msg in session.messages.slice(maxi(0, session.messages.size() - 2), session.messages.size()):
		lines.append(str(msg))
	alerts.text = "\n".join(lines)
	alerts_box.visible = alerts.text != ""
	alerts_box.reset_size()
	_refresh_build()
	_refresh_map()
	_refresh_combat()
	_refresh_catalog()
	_refresh_report()
	_layout_shelf_numbers()
	_refresh_counter()
	_refresh_company()
	_refresh_spirit_picker()
	refresh_storage()
	refresh_gather()
	refresh_board()
	refresh_farm()
	refresh_craft()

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
	for child in page_box.get_children():
		child.queue_free()
	if page == "overview":
		_page_overview()
	elif page == "stock":
		_page_stock()
	elif page == "spirits":
		_page_spirits()
	elif page == "craft":
		_page_craft()
	elif page == "research":
		_page_research()
	elif page == "contracts":
		_page_contracts()
	elif page == "prices":
		_page_prices()

func _page_overview() -> void:
	page_box.add_child(_caption("Ledger"))
	var counts := {}
	for loc in session.ledger.locations.keys():
		for item in session.ledger.locations[loc].keys():
			var base: String = str(session._base(str(item)))
			counts[base] = int(counts.get(base, 0)) + int(session.ledger.locations[loc][item])
	var keys: Array = counts.keys()
	keys.sort()
	for key in keys:
		if int(counts[key]) <= 0:
			continue
		page_box.add_child(_line("%s  %d" % [_item_name(str(key)), int(counts[key])]))
	page_box.add_child(_caption("Goals"))
	for goal in session.goals:
		page_box.add_child(_line("Keep %d %s" % [int(goal["qty"]), _item_name(str(goal["item"]))]))
	page_box.add_child(_caption("Hours"))
	var open_box := SpinBox.new()
	open_box.min_value = 0
	open_box.max_value = 23
	open_box.value = float(session.hours["open"])
	var close_box := SpinBox.new()
	close_box.min_value = 0
	close_box.max_value = 24
	close_box.value = float(session.hours["close"])
	page_box.add_child(_labelled("Opens at (hour, 0 to 23)", open_box))
	page_box.add_child(_labelled("Closes at (hour, 1 to 24)", close_box))
	var always := CheckButton.new()
	always.text = "Open all day"
	always.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	always.button_pressed = bool(session.hours["always"])
	var closed := CheckButton.new()
	closed.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	closed.text = "Closed for now"
	closed.button_pressed = bool(session.hours["closed"])
	page_box.add_child(always)
	page_box.add_child(closed)
	page_box.add_child(_small("Apply hours", func() -> void:
		session.set_hours(int(open_box.value), int(close_box.value), always.button_pressed, closed.button_pressed)
	))
	page_box.add_child(_small("Expand this territory", func() -> void:
		var res: Dictionary = session.expand_territory(session.view_area)
		toast_text(str(res.get("error", "territory expanded")) if not bool(res.get("ok", false)) else "Territory expanded.")
	))

func _page_stock() -> void:
	page_box.add_child(_caption("Displays and stations"))
	for piece in session.pieces:
		if piece.has("display"):
			var id := str(piece["id"])
			var current := str(piece["display"].get("item", ""))
			var pick := OptionButton.new()
			var goods: Array = session.shelf_goods()
			if current != "" and not goods.has(current):
				goods.append(current)
			for i in goods.size():
				pick.add_item(_item_name(str(goods[i])))
				pick.set_item_metadata(i, str(goods[i]))
				if str(goods[i]) == current:
					pick.select(i)
			var qty := SpinBox.new()
			qty.min_value = 0
			qty.max_value = 24
			qty.value = float(piece["display"].get("target", 0))
			page_box.add_child(_line("%s holds %d" % [piece["name"], session._count_at("loc:" + id, current)]))
			page_box.add_child(_labelled("Restock with", pick))
			page_box.add_child(_labelled("Keep this many on it", qty))
			page_box.add_child(_small("Set shelf", _apply_shelf.bind(id, pick, qty)))
		if piece.has("station"):
			page_box.add_child(_line("%s  %s  %s" % [piece["name"], piece["station"].get("repeat", ""), piece["station"].get("paused", "")]))

func _page_spirits() -> void:
	page_box.add_child(_caption("Sanctuary  —  choices waiting: %d" % session.grants_pending))
	for w in session.workers:
		var wid := str(w["id"])
		var defn: Dictionary = session.spirits[str(w["spirit_id"])]
		page_box.add_child(_line("%s  %s  %s  work %d  combat %d  %s" % [w["name"], defn["element"], w["phase"], int(w["work_xp"]), int(w["combat_xp"]), w["error"]]))
		var row := HBoxContainer.new()
		page_box.add_child(row)
		for job in ["harvest", "mine", "haul", "craft", "research", "shopkeep", "restock", "follow", "roam"]:
			row.add_child(_small(str(job), _assign_job.bind(wid, str(job))))
		var district := LineEdit.new()
		district.placeholder_text = "district"
		district.text = str(w.get("district", ""))
		page_box.add_child(district)
		page_box.add_child(_small("Set district", _set_district.bind(wid, district)))
	if session.grants_pending > 0:
		page_box.add_child(_caption("Choose one"))
		for id in session.spirits.keys():
			if session.owned.has(id):
				continue
			var sid := str(id)
			page_box.add_child(_small(str(session.spirits[id]["name"]), _pick_spirit.bind(sid)))

func _page_craft() -> void:
	page_box.add_child(_caption("Design a product"))
	var name_edit := LineEdit.new()
	name_edit.placeholder_text = "Product name"
	page_box.add_child(name_edit)
	var picks := {}
	for slot in ["base", "core", "enchant", "fitting", "rune"]:
		var opt := OptionButton.new()
		var i := 0
		for choice in session.content["components"][slot]:
			opt.add_item(str(choice["name"]))
			opt.set_item_metadata(i, str(choice["id"]))
			i += 1
		picks[slot] = opt
		page_box.add_child(_line(slot))
		page_box.add_child(opt)
	page_box.add_child(_small("Save template", func() -> void:
		var parts := {}
		for slot in picks.keys():
			var opt: OptionButton = picks[slot]
			parts[slot] = str(opt.get_item_metadata(opt.selected))
		var res: Dictionary = session.design_product(name_edit.text.strip_edges() if name_edit.text.strip_edges() != "" else "Untitled charm", parts)
		toast_text("saved" if bool(res.get("ok", false)) else str(res.get("error", "")))
	))
	for tpl in session.templates:
		page_box.add_child(_line("%s  recipe %s" % [tpl["name"], tpl["recipe_id"]]))
	page_box.add_child(_caption("Station jobs"))
	for piece in session.pieces:
		if not piece.has("station"):
			continue
		var pid := str(piece["id"])
		var recipe := LineEdit.new()
		recipe.text = str(piece["station"].get("repeat", ""))
		var cap := SpinBox.new()
		cap.min_value = 0
		cap.max_value = 200
		cap.value = float(piece["station"].get("cap", 0))
		page_box.add_child(_line(str(piece["name"])))
		page_box.add_child(recipe)
		page_box.add_child(cap)
		page_box.add_child(_small("Apply", _apply_station.bind(pid, recipe, cap)))

func _page_research() -> void:
	page_box.add_child(_caption("Research"))
	if not session.research_active.is_empty():
		page_box.add_child(_line("Working on %s  %.0f/%.0f" % [session.research_active["id"], float(session.research_active["progress"]), float(session.research_active["time"])]))
	for id in session.content["research"].keys():
		if session.research_done.has(id):
			continue
		var node: Dictionary = session.content["research"][id]
		var rid := str(id)
		page_box.add_child(_line("%s — %s (%dg)" % [node["name"], node["branch"], int(node.get("gold", 0))]))
		page_box.add_child(_small("Queue", _queue_research.bind(rid)))

func _board_panel() -> void:
	board_panel = Panel.new()
	board_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	board_panel.offset_left = 24 + MoveStick.WIDE + 16
	board_panel.offset_top = 92
	board_panel.offset_right = -16
	board_panel.offset_bottom = -116
	board_panel.visible = false
	board_panel.clip_contents = true
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.11, 0.09, 0.08, 1)
	style.set_corner_radius_all(8)
	board_panel.add_theme_stylebox_override("panel", style)
	add_child(board_panel)
	var title := Label.new()
	title.text = "Commission board"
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
	scroll.gui_input.connect(_board_drag)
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
	_omen_card()
	var consults := 0
	for c in session.commissions:
		if session.is_consultation(c) and str(c["state"]) in ["offered", "accepted"]:
			consults += 1
	var intro := _board_line("Open a request to work it. Commissions are gathered into a chest and handed over. Consultations are read, then set on the summoning circle with a spirit beside you. Decline is free. A disturbance, when one happens, sits at the top.")
	intro.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	board_box.add_child(intro)
	if board_focus != "":
		board_box.add_child(_work_button("All requests", _board_back, true))
		var focused: Dictionary = session._find_commission(board_focus)
		if not focused.is_empty():
			_board_sheet(focused)
	else:
		if offered == 0 and active == 0 and consults == 0 and str(session.omen.get("state", "")) == "":
			board_box.add_child(_board_line("The board is empty. Customers pin a new request every few hours the shop is open."))
		if consults > 0:
			board_box.add_child(_board_caption("Consultations"))
		for c in session.commissions:
			if session.is_consultation(c) and str(c["state"]) in ["offered", "accepted"]:
				_board_row(c)
		if offered > 0:
			board_box.add_child(_board_caption("Offered"))
		for c in session.commissions:
			if str(c["state"]) == "offered" and not session.is_consultation(c):
				_board_row(c)
		if active > 0:
			board_box.add_child(_board_caption("Active"))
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
		board_box.add_child(_board_line("Last: %s — %s.%s" % [past["name"], session.commission_time_text(past), pay]))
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

func _board_drag(event: InputEvent) -> void:
	# Godot only drags a ScrollContainer when the device reports a touchscreen, and it skips the drag if a card eats the press.
	var scroller := board_box.get_parent() as ScrollContainer
	if scroller == null:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		board_drag = mb.pressed
		board_drag_accum = 0.0
		if mb.pressed:
			scroller.accept_event()
		return
	if not board_drag or not (event is InputEventMouseMotion):
		return
	var motion := event as InputEventMouseMotion
	board_drag_accum += motion.relative.y
	if absf(board_drag_accum) < 6.0:
		return
	scroller.scroll_vertical -= motion.relative.y
	scroller.accept_event()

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
			(node as Label).text = "A ward lies over the shop for about %d hours." % maxi(1, hours)
		else:
			var job: Dictionary = session._find_commission(key)
			if not job.is_empty():
				(node as Label).text = session.commission_time_text(job)
	for child in node.get_children():
		_stamp_board_clock(child)

func _board_row(c: Dictionary) -> void:
	var card := _board_shell()
	var box := card.get_child(0) as VBoxContainer
	var kind := "Consultation" if session.is_consultation(c) else "Commission"
	var title := _board_line("%s  ·  %s" % [c["name"], kind])
	title.add_theme_font_size_override("font_size", 18)
	box.add_child(title)
	box.add_child(_board_line(str(c.get("customer", ""))))
	var stage := _board_line(_stage_text(c))
	stage.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(stage)
	var when := _board_line(session.commission_time_text(c))
	when.set_meta("board_clock", str(c["id"]))
	box.add_child(when)
	box.add_child(_work_button("Open", _open_job.bind(str(c["id"])), true))
	board_box.add_child(card)

func _board_sheet(c: Dictionary) -> void:
	var card := _board_shell()
	var box := card.get_child(0) as VBoxContainer
	var kind := "Consultation" if session.is_consultation(c) else "Commission"
	var title := _board_line("%s  ·  %s  ·  %s" % [c["name"], kind, str(c["difficulty"]).capitalize()])
	title.add_theme_font_size_override("font_size", 18)
	box.add_child(title)
	box.add_child(_board_line(str(c.get("customer", ""))))
	var blurb := _board_line(str(c.get("blurb", "")))
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(blurb)
	var stage := _board_line(_stage_text(c))
	stage.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(stage)
	var when := _board_line(session.commission_time_text(c))
	when.set_meta("board_clock", str(c["id"]))
	box.add_child(when)
	box.add_child(_board_line(_pay_text(c)))
	var cid := str(c["id"])
	if str(c["state"]) == "offered":
		box.add_child(_work_button("Accept", _board_accept.bind(cid), true))
		box.add_child(_board_action("Decline", _board_decline.bind(cid)))
		_skill_lines(box, c)
		_need_bars(box, c)
		if session.is_consultation(c):
			var offered_hint := _board_line(session.circle_hint(c))
			offered_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			box.add_child(offered_hint)
		board_box.add_child(card)
		return
	if session.is_consultation(c):
		var circle_note := _board_line(session.circle_hint(c))
		circle_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(circle_note)
		_reading_block(box, c)
		_spirit_block(box, c)
		_rite_block(box, c)
	else:
		_skill_lines(box, c)
		_spirit_block(box, c)
	_need_bars(box, c)
	var wait := _job_wait(c)
	if wait == "":
		var verb := "Turn the goods over to %s" % _customer_short(c)
		if session.is_consultation(c):
			verb = "Hand the work to %s" % _customer_short(c)
		box.add_child(_work_button(verb, _board_deliver.bind(cid), true))
	else:
		box.add_child(_work_button(wait, _board_deliver.bind(cid), false))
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
		if session.is_consultation(c):
			return "Pinned. Open it to read the trouble and decide."
		return "Pinned. Open it, then gather the goods into a chest."
	if not session.is_consultation(c):
		var prog: Dictionary = session.commission_progress(c)
		if int(prog["need"]) <= 0 or bool(prog["done"]):
			return "The goods are ready to hand over."
		var who: Dictionary = session._assigned_worker(c)
		if str(c.get("state", "")) == "accepted" and not who.is_empty():
			return "%s is out filling this. In the chests: %d/%d." % [str(who.get("name", "A spirit")), int(prog["have"]), int(prog["need"])]
		return "In the chests: %d/%d." % [int(prog["have"]), int(prog["need"])]
	var parts: Array = []
	var reading: Dictionary = {}
	if c.get("reading", {}) is Dictionary:
		reading = c["reading"]
	if not reading.is_empty():
		if bool(c.get("read_ok", false)):
			parts.append("Reading done")
		else:
			parts.append("Reading")
	if bool(c.get("fight", false)):
		if bool(c.get("fought", false)):
			parts.append("Met")
		else:
			parts.append("Still here")
	var goods: Dictionary = session.commission_progress(c)
	if int(goods["need"]) > 0:
		parts.append("Goods %d/%d" % [int(goods["have"]), int(goods["need"])])
	if parts.is_empty():
		return "Work it with a spirit, then hand it over."
	return " · ".join(parts)

func _pay_text(c: Dictionary) -> String:
	var extras: Array = []
	for item in c.get("rewards", []):
		extras.append("%s ×%d" % [session._item_label(str(item.get("item", ""))), int(item.get("qty", 0))])
	var extra := ""
	if not extras.is_empty():
		extra = "  ·  " + ", ".join(extras)
	if str(c.get("state", "")) != "accepted":
		return "%d gold, +%d reputation, %d shop xp%s" % [int(c["gold"]), int(c["rep"]), int(c["xp"]), extra]
	var pay: Dictionary = session.commission_payout(c)
	var line := "%d gold if handed over now, +%d reputation, %d shop xp%s" % [int(pay["gold"]), int(pay["rep"]), int(c["xp"]), extra]
	if str(c.get("worker_id", "")) == "" and not session.is_consultation(c):
		line += "  Assigning a spirit raises the gold."
	return line

func _job_wait(c: Dictionary) -> String:
	if session.is_consultation(c):
		var blocked: String = session._consult_block(c)
		if blocked == "unread":
			return "Read the signs first."
		if blocked == "unassigned":
			return "Assign a spirit first."
		if blocked == "element":
			return "That spirit does not match."
		if blocked == "unfought":
			return "Meet them before you hand the work over."
		if blocked == "unfinished":
			return "Finish the rite first."
	var skills: Array = c.get("skills", [])
	if not skills.is_empty():
		var w: Dictionary = session.get_worker(str(c.get("worker_id", "")))
		if w.is_empty():
			return "Assign a spirit who can do this."
		if not session._spirit_meets(w, c):
			return "The assigned spirit is short on skill."
	var prog: Dictionary = session.commission_progress(c)
	for row in prog["lines"]:
		if int(row["have"]) < int(row["qty"]):
			return "The chest is short of %s." % str(row["name"])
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

func _gesture_text(c: Dictionary, label: String) -> String:
	var spoken := label.to_lower()
	if not _reading_done(c):
		return "Read the signs, then %s" % spoken
	var w: Dictionary = session.get_worker(str(c.get("worker_id", "")))
	if w.is_empty():
		return "Assign a spirit, then %s" % spoken
	var el := str(c.get("element", ""))
	if el != "" and session.spirit_element(w) != el:
		return "Needs a %s spirit before %s" % [el, spoken]
	return "With %s: %s" % [str(w["name"]), label]

func _skill_lines(box: VBoxContainer, c: Dictionary) -> void:
	var skills: Array = session.commission_skill_lines(c)
	if skills.is_empty():
		return
	for row in skills:
		var met := int(row["best"]) >= int(row["level"])
		var who := str(row["who"])
		var best := who if who != "" else "nobody"
		var short := ""
		if not met:
			short = "  (short)"
		box.add_child(_board_line("%s %d or higher  ·  best %s %d%s" % [row["name"], int(row["level"]), best, int(row["best"]), short]))

func _need_bars(box: VBoxContainer, c: Dictionary) -> void:
	var prog: Dictionary = session.commission_progress(c)
	var lines: Array = prog["lines"]
	if lines.is_empty():
		return
	box.add_child(_board_caption("In the chests"))
	for row in lines:
		var have := int(row["have"])
		var qty := int(row["qty"])
		box.add_child(_board_line("%s  %d/%d" % [str(row["name"]), have, qty]))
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
	box.add_child(_board_caption("Read the signs"))
	var prompt := _board_line(str(reading.get("prompt", "Which sign do you trust?")))
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(prompt)
	var cid := str(c["id"])
	for choice in reading.get("choices", []):
		var choice_id := str(choice.get("id", ""))
		box.add_child(_work_button(str(choice.get("label", choice_id)), _board_read.bind(cid, choice_id), true))

func _rite_block(box: VBoxContainer, c: Dictionary) -> void:
	if not bool(c.get("fight", false)):
		return
	var cid := str(c["id"])
	if not bool(c.get("fought", false)):
		var enemy := str(c.get("enemy", "the shade"))
		var meet := "Meet %s" % enemy
		if not _reading_done(c):
			meet = "Read the signs, then meet %s" % enemy
		elif session.get_worker(str(c.get("worker_id", ""))).is_empty():
			meet = "Assign a spirit, then meet %s" % enemy
		box.add_child(_work_button(meet, _board_fight.bind(cid), _rite_ready(c)))
	else:
		box.add_child(_board_line("The entity has yielded."))

func _spirit_block(box: VBoxContainer, c: Dictionary) -> void:
	var cid := str(c["id"])
	box.add_child(_board_caption("Who stands with you"))
	var worker: Dictionary = session.get_worker(str(c.get("worker_id", "")))
	if worker.is_empty():
		box.add_child(_board_line("Nobody is assigned."))
	else:
		var standing := "Assigned: %s" % str(worker["name"])
		var el: String = session.spirit_element(worker)
		if el != "":
			standing += "  (%s)" % el
		box.add_child(_board_line(standing))
		box.add_child(_board_action("Unassign", _board_assign.bind(cid, "")))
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
		box.add_child(_board_line("No spirit here matches this work yet."))

func _assign_row(detail: String, cb: Callable) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 8)
	var who := _board_line(detail)
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(who)
	row.add_child(_small("Assign", cb))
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
		var ward := _board_line("A ward lies over the shop for about %d hours." % maxi(1, hours))
		ward.set_meta("board_clock", "ward")
		board_box.add_child(ward)
	var o: Dictionary = session.omen
	var state := str(o.get("state", ""))
	if state == "":
		return
	board_box.add_child(_board_caption(str(o.get("name", "Disturbance"))))
	var blurb := _board_line(str(o.get("blurb", "")))
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	board_box.add_child(blurb)
	if state != "open":
		var word := "settled" if state == "done" else "ran on"
		board_box.add_child(_board_line("The disturbance %s." % word))
		board_box.add_child(_small("Dismiss", _board_omen_dismiss))
		return
	if str(o.get("kind", "")) == "invasion":
		board_box.add_child(_board_line("Summon a spirit and drive it out."))
		var shown := 0
		for w in session.workers:
			if shown >= 6:
				break
			board_box.add_child(_board_action("Repel with %s" % str(w["name"]), _board_repel.bind(str(w.get("spirit_id", "")))))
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
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.clip_text = true
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b

func _rite_toast(res: String) -> void:
	match res:
		"ok":
			toast("That holds.")
		"wrong":
			toast("That is not the sign.")
		"slip":
			toast("The gesture slips. Begin again.")
		"unread":
			toast("Read the signs first.")
		"unassigned":
			toast("Assign a spirit first.")
		"element":
			toast("That spirit does not match.")
		"unfought":
			toast("The entity is still here.")
		"unfinished":
			toast("The rite is not finished.")
		"short":
			toast("The chests are short.")
		"skill":
			toast("The assigned spirit is short on skill.")
		"disturbance":
			toast("Deal with the spirit in the shop first.")
		"done":
			toast("Already finished.")
		_:
			toast(res)

func _board_accept(cid: String) -> void:
	var res: String = session.accept_commission(cid)
	toast("Accepted." if res == "ok" else res)
	board_sig = ""
	refresh_board()

func _board_decline(cid: String) -> void:
	var res: String = session.decline_commission(cid)
	toast("Declined." if res == "ok" else res)
	board_sig = ""
	refresh_board()

func _board_deliver(cid: String) -> void:
	var res: String = session.deliver_commission(cid)
	if res == "ok":
		toast("Turned in.")
	else:
		_rite_toast(res)
	board_sig = ""
	refresh_board()

func _board_read(cid: String, choice_id: String) -> void:
	var res: String = session.read_consultation(cid, choice_id)
	if res == "ok":
		toast("The reading holds.")
	else:
		_rite_toast(res)
	board_sig = ""
	refresh_board()

func _board_rite(cid: String, gesture: String) -> void:
	var res: String = session.perform_ritual(cid, gesture)
	if res == "ok":
		var job: Dictionary = session._find_commission(cid)
		if int(job.get("step_i", 0)) >= session.ritual_steps(job).size():
			toast("The rite holds.")
		else:
			toast("That gesture holds.")
	else:
		_rite_toast(res)
	board_sig = ""
	refresh_board()

func _board_fight(cid: String) -> void:
	var res: String = session.begin_consult_fight(cid)
	if res == "ok":
		toast("The entity turns to face you.")
		board_panel.visible = false
	else:
		_rite_toast(res)
	board_sig = ""
	refresh_board()

func _board_repel(spirit_id: String) -> void:
	var res: String = session.begin_omen_fight(spirit_id)
	if res == "ok":
		toast("You step between the customers and the spirit.")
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
	toast("Assigned." if res == "ok" else res)
	board_sig = ""
	refresh_board()

func _page_contracts() -> void:
	page_box.add_child(_line("Customer commissions are on the Board, in the top row."))
	for c in session.contracts:
		var cid := str(c["id"])
		page_box.add_child(_line("%s: %d %s, %s quality (%s)" % [c["title"], int(c["qty"]), _item_name(str(c["item"])), c["quality"], c["state"]]))
		if str(c["state"]) == "offered":
			page_box.add_child(_small("Accept", _accept_contract.bind(cid)))
		elif str(c["state"]) == "accepted":
			page_box.add_child(_small("Deliver", _deliver_contract.bind(cid)))

func _page_prices() -> void:
	var note := _caption("Prices follow ingredients, quality, and your markup. The floor is half of fair. Customers walk away above triple.")
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page_box.add_child(note)
	for item_id in session.shelf_goods():
		if not session.content["items"].has(item_id):
			continue
		var iid: String = str(item_id)
		var edit := SpinBox.new()
		edit.min_value = 1
		edit.max_value = 999
		edit.value = float(session.price_of(iid))
		var row := _labelled("%s  (fair %d, now %d)" % [session.content["items"][iid]["name"], session.fair_price(iid), session.price_of(iid)], edit)
		row.add_child(_small("Set price", _set_item_price.bind(iid, edit)))
		page_box.add_child(row)
	var markup := SpinBox.new()
	markup.min_value = 0.5
	markup.max_value = 2.5
	markup.step = 0.05
	markup.value = float(session.markups.get("product", 1.0))
	page_box.add_child(_line("Product markup"))
	page_box.add_child(markup)
	page_box.add_child(_small("Apply product markup", _apply_markup.bind(markup)))

func _refresh_map() -> void:
	if not map_panel.visible or not map_dirty:
		return
	map_dirty = false
	for child in map_panel.get_children():
		child.queue_free()
	var box := VBoxContainer.new()
	box.position = Vector2(12, 12)
	box.size = Vector2(490, 390)
	map_panel.add_child(box)
	box.add_child(_caption("Regions"))
	box.add_child(_small("Shop", func() -> void: toast_text(session.travel_to("shop"))))
	box.add_child(_small("Spirit world door", func() -> void: toast_text(session.travel_to("meadow"))))
	for id in ["meadow", "forest", "crystal", "ember", "grove"]:
		var reg: Dictionary = session.content["regions"][id]
		var open := bool(session.regions_state.get(id, {}).get("unlocked", false))
		var rid: String = str(id)
		box.add_child(_line("%s — %s" % [reg["name"], "open" if open else "sealed"]))
		if open:
			box.add_child(_small("Walk " + str(reg["name"]), _walk_region.bind(rid)))
			box.add_child(_small("Face " + str(reg["guardian"]), _face_region.bind(rid)))

func _refresh_combat() -> void:
	var active := bool(session.combat.get("active", false))
	combat_box.visible = active
	if not active:
		return
	for child in combat_box.get_children():
		child.queue_free()
	var party: Array = session.combat.get("party", [])
	var idx := int(session.combat.get("active_index", 0))
	if idx >= 0 and idx < party.size():
		var member: Dictionary = party[idx]
		var defn: Dictionary = session.spirits[str(member["spirit_id"])]
		combat_box.add_child(_line("%s  %d/%d  shield %d" % [defn["name"], int(member["hp"]), int(member["max_hp"]), int(member.get("shield", 0))]))
		var moves: Array = defn["moves"]
		for i in range(mini(3, moves.size())):
			var cd := float(member["cds"].get(str(moves[i]["id"]), 0.0))
			combat_box.add_child(_line("%d %s  %.1f" % [i + 1, moves[i]["name"], cd]))
	for foe in session.combat.get("enemies", []):
		if bool(foe.get("alive", false)):
			combat_box.add_child(_line("%s  %d" % [foe["name"], int(foe["hp"])]))

func _item_name(item: String) -> String:
	return str(session.content["items"].get(session._base(item), {}).get("name", item.replace("_", " ").capitalize()))

func _labelled(text: String, field: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	var label := _line(text)
	label.custom_minimum_size.x = 260
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	row.add_child(label)
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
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
	catalog.offset_top = 92
	catalog.offset_right = -16
	catalog.offset_bottom = -116
	catalog.visible = false
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.11, 0.09, 0.08, 1)
	panel_style.set_corner_radius_all(8)
	catalog.add_theme_stylebox_override("panel", panel_style)
	add_child(catalog)
	catalog_blurb = Label.new()
	catalog_blurb.position = Vector2(16, 8)
	catalog_blurb.size = Vector2(980, 28)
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
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 12
	scroll.offset_top = 92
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
		catalog_blurb.text = "Goods. These arrive in a box. Carry it to a shelf and unload it." + _next_unlock_text("goods")
	elif catalog_tab == "shelves":
		catalog_blurb.text = "Display. These hold goods, and stock sits on the boards."
	elif catalog_tab == "farming":
		catalog_blurb.text = "Farming. Carry the box through the otherworld door and set it down in the spirit world."
	elif catalog_tab == "seeds":
		catalog_blurb.text = "Seeds go in the seed tin, one per plot square. Tend crops daily." + _next_unlock_text("seeds")
	else:
		catalog_blurb.text = "Furniture. Counters and fittings. Display is its own tab."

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
	catalog_grid.columns = 2 if width < 900.0 else 4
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
	card.custom_minimum_size = Vector2(176, 256)
	var box := VBoxContainer.new()
	box.position = Vector2(8, 6)
	box.custom_minimum_size = Vector2(160, 244)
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
		card.custom_minimum_size = Vector2(176, 296)
		box.custom_minimum_size = Vector2(160, 284)
		var about := Label.new()
		about.text = str(spec["blurb"])
		about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		about.custom_minimum_size = Vector2(160, 0)
		about.add_theme_font_size_override("font_size", 13)
		about.add_theme_color_override("font_color", Color(0.78, 0.74, 0.68))
		box.add_child(about)
	var qty := SpinBox.new()
	qty.min_value = 1
	qty.max_value = 20
	qty.value = 1
	qty.custom_minimum_size = Vector2(140, 28)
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
	card.custom_minimum_size = Vector2(176, 296)
	var box := VBoxContainer.new()
	box.position = Vector2(8, 6)
	box.custom_minimum_size = Vector2(160, 284)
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
	about.text = "In the tin: %d\n%d a square  ·  ripe in %s" % [session.seed_count(crop), int(spec.get("yield", 1)), _days_text(session.crop_days(crop))]
	about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	about.custom_minimum_size = Vector2(160, 0)
	about.add_theme_font_size_override("font_size", 13)
	about.add_theme_color_override("font_color", Color(0.78, 0.74, 0.68))
	box.add_child(about)
	var qty := SpinBox.new()
	qty.min_value = 1
	qty.max_value = 20
	qty.value = 1
	qty.custom_minimum_size = Vector2(140, 28)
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
		var spin := node as SpinBox
		if spin != null:
			spin.editable = false
	var buy := faded.back() as Button
	if buy != null:
		buy.disabled = true

func _buy_seeds(crop: String, qty: SpinBox) -> void:
	var res: Dictionary = session.buy_seeds(crop, int(qty.value))
	if bool(res.get("ok", false)):
		toast("Bought %d %s seeds for %d gold. They are in the seed tin." % [int(res["qty"]), session.crop_spec(crop)["name"], int(res["cost"])])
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

func _order_card() -> Panel:
	var card := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.17, 0.15, 1)
	style.set_corner_radius_all(6)
	card.add_theme_stylebox_override("panel", style)
	return card

func _stock_card(item: String) -> Panel:
	var spec: Dictionary = session.content["items"][item]
	var card := _order_card()
	card.custom_minimum_size = Vector2(176, 256)
	var box := VBoxContainer.new()
	box.position = Vector2(8, 6)
	box.custom_minimum_size = Vector2(160, 244)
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
	var qty := SpinBox.new()
	qty.min_value = 1
	qty.max_value = 20
	qty.value = 1
	qty.custom_minimum_size = Vector2(140, 28)
	box.add_child(qty)
	var buy := _small("Buy", _buy_stock.bind(item, qty))
	box.add_child(buy)
	var thumb: Control = box.get_child(0)
	if session.goods_unlocked(item):
		price.text = "%d gold a box" % session.box_price(item)
	else:
		_mark_order_locked(card, [thumb, title_label, qty, buy], price, session.goods_level(item))
	return card

func _buy_fixture(kind: String, qty: SpinBox) -> void:
	var res: Dictionary = session.order_box(kind, int(qty.value))
	var spec: Dictionary = session.content["pieces"][kind]
	if bool(res.get("ok", false)):
		var n := int(qty.value)
		if n > 1:
			toast("Bought %d boxes of %s. They drop into a stack by the front door." % [n, spec["name"]])
		elif bool(res.get("stacked", false)):
			toast("Bought %s. It drops onto the stack by the front door." % spec["name"])
		else:
			toast("Bought %s. It drops in a box by the front door." % spec["name"])
		catalog_sig = ""
	else:
		toast(str(res.get("error", "cannot buy")))

func _buy_stock(item: String, qty: SpinBox) -> void:
	var boxes := int(qty.value)
	var res: Dictionary = session.order_stock_boxes(item, boxes)
	var spec: Dictionary = session.content["items"][item]
	if bool(res.get("ok", false)):
		if boxes == 1:
			toast("Bought a box of %s. It drops by the front door, %d/%d." % [spec["name"], session.BOX_LIMIT, session.BOX_LIMIT])
		else:
			toast("Bought %d boxes of %s. They drop into a stack, each %d/%d." % [boxes, spec["name"], session.BOX_LIMIT, session.BOX_LIMIT])
		catalog_sig = ""
	else:
		toast(str(res.get("error", "cannot buy")))

func _pick_build(kind: String) -> void:
	world.build_kind = kind

func _apply_shelf(id: String, pick: OptionButton, qty: SpinBox) -> void:
	if pick.selected < 0:
		return
	var res: String = session.set_display(id, str(pick.get_item_metadata(pick.selected)), int(qty.value))
	toast_text("Shelf set: %s, keep %d." % [pick.get_item_text(pick.selected), int(qty.value)] if res == "ok" else res)

func _assign_job(wid: String, job: String) -> void:
	var res: Dictionary = session.assign_job(wid, job)
	toast_text(str(res.get("error", "assigned")))

func _set_district(wid: String, district: LineEdit) -> void:
	session.set_worker_district(wid, district.text.strip_edges())

func _pick_spirit(sid: String) -> void:
	var second: bool = session.owned.size() == 1
	var res: String = session.choose_spirit(sid)
	var name := str(session.spirits.get(sid, {}).get("name", sid))
	if res != "ok":
		toast(res)
	elif second:
		toast("%s joins the shop and restocks the displays." % name)
	else:
		toast("%s joins you in the spirit world." % name)
	spirit_sig = ""
	_refresh_spirit_picker()

func _apply_station(pid: String, recipe: LineEdit, cap: SpinBox) -> void:
	toast_text(session.set_station_job(pid, recipe.text.strip_edges(), int(cap.value)))

func _queue_research(rid: String) -> void:
	toast_text(session.queue_research(rid))

func _accept_contract(cid: String) -> void:
	toast_text(session.accept_contract(cid))

func _deliver_contract(cid: String) -> void:
	toast_text(session.deliver_contract(cid))

func _set_item_price(item_id: String, edit: SpinBox) -> void:
	toast_text(session.set_price(item_id, int(edit.value)))

func _apply_markup(markup: SpinBox) -> void:
	session.set_markup("product", float(markup.value))

func _walk_region(area: String) -> void:
	toast_text(session.travel_to(area))

func _face_region(area: String) -> void:
	var party: Array = []
	if not session.owned.is_empty():
		party.append(session.owned[0])
	var res: Dictionary = session.start_expedition(area, party)
	toast_text("" if bool(res.get("ok", false)) else str(res.get("error", "")))
	map_panel.visible = false

func _day_report() -> void:
	report_panel = Panel.new()
	report_panel.position = Vector2(390, 160)
	report_panel.size = Vector2(420, 220)
	report_panel.visible = false
	add_child(report_panel)

func _refresh_report() -> void:
	if session.day_reports.size() <= seen_reports:
		return
	seen_reports = session.day_reports.size()
	var report: Dictionary = session.day_reports.back()
	for child in report_panel.get_children():
		child.queue_free()
	var box := VBoxContainer.new()
	box.position = Vector2(16, 12)
	box.custom_minimum_size = Vector2(388, 190)
	report_panel.add_child(box)
	box.add_child(_caption("Day %d closed" % int(report["day"])))
	box.add_child(_line("Took in %d gold" % int(report["earned"])))
	box.add_child(_line("Spent %d gold on orders" % int(report["spent"])))
	box.add_child(_line("Day profit %d    cash %d" % [int(report["profit"]), int(report["gold"])]))
	box.add_child(_line("Career profit %d" % session.net_profit()))
	var walked := int(report.get("walkouts", 0))
	if walked > 0:
		box.add_child(_line("%d customer%s left with nothing" % [walked, "" if walked == 1 else "s"]))
	var gone: Array = report.get("sold_out", [])
	if not gone.is_empty():
		var names: Array = []
		for item in gone:
			names.append(str(session.content["items"].get(str(item), {}).get("name", item)))
		var sold := _line("Sold out: %s" % ", ".join(names))
		sold.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sold.custom_minimum_size = Vector2(388, 0)
		box.add_child(sold)
	box.add_child(_small("Close", func() -> void: report_panel.visible = false))
	report_panel.size = Vector2(420, 220 + (24 if walked > 0 else 0) + (26 if not gone.is_empty() else 0))
	report_panel.visible = true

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
