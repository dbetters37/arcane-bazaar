extends CanvasLayer

var world
var session
var bar: Label
var alerts: Label
var toast: Label
var notebook: Panel
var pages := {}
var page_box: VBoxContainer
var build_rail: VBoxContainer
var pause_panel: Panel
var map_panel: Panel
var combat_box: VBoxContainer
var touch_row: HBoxContainer
var current_page := "overview"
var build_sig := ""
var map_dirty := true

func setup(owner) -> void:
	world = owner
	session = world.session
	layer = 10
	_bar()
	_alerts()
	_notebook()
	_build_rail()
	_pause()
	_map()
	_combat()
	_touch()
	toast = Label.new()
	toast.position = Vector2(24, 640)
	toast.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	toast.add_theme_font_size_override("font_size", 18)
	add_child(toast)

func _bar() -> void:
	var panel := Panel.new()
	panel.position = Vector2(8, 8)
	panel.size = Vector2(1264, 36)
	add_child(panel)
	bar = Label.new()
	bar.position = Vector2(16, 14)
	bar.size = Vector2(1100, 24)
	bar.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	add_child(bar)
	var row := HBoxContainer.new()
	row.position = Vector2(820, 12)
	row.add_theme_constant_override("separation", 6)
	add_child(row)
	row.add_child(_small("Build", func() -> void: world.build_mode = not world.build_mode))
	row.add_child(_small("Ledger", func() -> void: _toggle_book()))
	row.add_child(_small("Map", func() -> void: map_panel.visible = not map_panel.visible))
	row.add_child(_small("Camera", func() -> void:
		session.camera_mode = "iso" if session.camera_mode == "third" else "third"
	))

func _alerts() -> void:
	alerts = Label.new()
	alerts.position = Vector2(900, 52)
	alerts.size = Vector2(360, 160)
	alerts.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	alerts.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	add_child(alerts)

func _notebook() -> void:
	notebook = Panel.new()
	notebook.position = Vector2(180, 70)
	notebook.size = Vector2(760, 560)
	notebook.visible = false
	add_child(notebook)
	var tabs := HBoxContainer.new()
	tabs.position = Vector2(12, 8)
	notebook.add_child(tabs)
	for page in ["overview", "stock", "spirits", "craft", "research", "contracts", "prices"]:
		var title: String = str(page)
		tabs.add_child(_small(title.capitalize(), func() -> void: _show_page(title)))
	tabs.add_child(_small("Refresh", func() -> void: _show_page(current_page)))
	page_box = VBoxContainer.new()
	page_box.position = Vector2(12, 48)
	page_box.size = Vector2(730, 490)
	notebook.add_child(page_box)

func _build_rail() -> void:
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(8, 52)
	scroll.size = Vector2(168, 520)
	add_child(scroll)
	build_rail = VBoxContainer.new()
	build_rail.custom_minimum_size.x = 150
	scroll.add_child(build_rail)

func _pause() -> void:
	pause_panel = Panel.new()
	pause_panel.position = Vector2(460, 180)
	pause_panel.size = Vector2(320, 280)
	pause_panel.visible = false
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
	add_child(map_panel)

func _combat() -> void:
	combat_box = VBoxContainer.new()
	combat_box.position = Vector2(220, 420)
	combat_box.visible = false
	add_child(combat_box)

func _touch() -> void:
	var stick := MoveStick.new()
	stick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	stick.offset_left = 24
	stick.offset_top = -210
	stick.offset_right = 184
	stick.offset_bottom = -50
	add_child(stick)
	touch_row = HBoxContainer.new()
	touch_row.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	touch_row.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	touch_row.offset_left = -820
	touch_row.offset_top = -58
	touch_row.offset_right = -12
	touch_row.offset_bottom = -8
	touch_row.alignment = BoxContainer.ALIGNMENT_END
	touch_row.add_theme_constant_override("separation", 4)
	add_child(touch_row)
	for pair in [["Jump", "jump"], ["Door", "interact"], ["Dodge", "dodge"], ["Attack", "attack"], ["1", "ability_1"], ["2", "ability_2"], ["3", "ability_3"], ["Switch", "switch_spirit"]]:
		touch_row.add_child(_hold(str(pair[0]), str(pair[1])))
	touch_row.add_child(_small("Menu", func() -> void: show_pause(true)))

func _hold(text: String, action: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(72, 32)
	b.button_down.connect(func() -> void: Game.set_touch(action, true))
	b.button_up.connect(func() -> void: Game.set_touch(action, false))
	return b

func _small(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(cb)
	return b

func _caption(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", Color(0.93, 0.76, 0.38))
	return l

func show_pause(on: bool) -> void:
	world.paused = on
	pause_panel.visible = on
	if on:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func toggle_map() -> void:
	map_panel.visible = not map_panel.visible
	map_dirty = true

func toast_text(text: String) -> void:
	toast.text = text

func _toggle_book() -> void:
	notebook.visible = not notebook.visible
	if notebook.visible:
		_show_page(current_page)

func refresh() -> void:
	var hour: float = float(session.hour())
	var open_txt := "open" if session.shop_open() else "closed"
	bar.text = "Gold %d   Lv %d  xp %d/%d   Rep %d   %02d:%02d %s   %s   %s" % [
		session.ledger.gold,
		session.shop_level,
		session.shop_xp,
		session._xp_need(),
		session.reputation,
		int(hour),
		int(fmod(hour, 1.0) * 60.0),
		open_txt,
		session.view_area,
		session.camera_mode,
	]
	var lines: Array = []
	for row in session.problems.slice(0, 4):
		lines.append(str(row))
	if world.near_door:
		lines.append("E — step through the meadow door")
	if str(session.combat.get("result", "")) != "":
		lines.append("The fight is over. E returns you to work.")
	for msg in session.messages.slice(maxi(0, session.messages.size() - 2), session.messages.size()):
		lines.append(str(msg))
	alerts.text = "\n".join(lines)
	_refresh_build()
	_refresh_map()
	_refresh_combat()

func _refresh_build() -> void:
	build_rail.visible = world.build_mode
	if not world.build_mode:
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
		var spec: Dictionary = session.content["pieces"][kind]
		var areas: Array = spec.get("areas", [])
		if not areas.has(world._build_area()):
			continue
		if spec.has("unlock") and not session.unlocked.has(str(spec["unlock"])):
			continue
		var label := "%s (%d)" % [spec["name"], int(spec.get("cost", 0))]
		var picked := str(kind)
		var b := _small(label, func() -> void: world.build_kind = picked)
		build_rail.add_child(b)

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
		page_box.add_child(_line("%s  %d" % [key, int(counts[key])]))
	page_box.add_child(_caption("Goals"))
	for goal in session.goals:
		page_box.add_child(_line("Keep %d %s" % [int(goal["qty"]), goal["item"]]))
	page_box.add_child(_caption("Hours"))
	var open_box := SpinBox.new()
	open_box.min_value = 0
	open_box.max_value = 23
	open_box.value = float(session.hours["open"])
	var close_box := SpinBox.new()
	close_box.min_value = 0
	close_box.max_value = 24
	close_box.value = float(session.hours["close"])
	page_box.add_child(open_box)
	page_box.add_child(close_box)
	var always := CheckButton.new()
	always.text = "Open all day"
	always.button_pressed = bool(session.hours["always"])
	var closed := CheckButton.new()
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
			var item_edit := LineEdit.new()
			item_edit.text = str(piece["display"].get("item", ""))
			item_edit.placeholder_text = "item id"
			var qty := SpinBox.new()
			qty.min_value = 0
			qty.max_value = 24
			qty.value = float(piece["display"].get("target", 0))
			page_box.add_child(_line("%s holds %d" % [piece["name"], session._count_at("loc:" + id, str(piece["display"].get("item", "")))]))
			page_box.add_child(item_edit)
			page_box.add_child(qty)
			page_box.add_child(_small("Set shelf " + id, func() -> void:
				toast_text(session.set_display(id, item_edit.text.strip_edges(), int(qty.value)))
			))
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
			var picked: String = str(job)
			row.add_child(_small(picked, func() -> void:
				var res: Dictionary = session.assign_job(wid, picked)
				toast_text(str(res.get("error", "assigned")))
			))
		var district := LineEdit.new()
		district.placeholder_text = "district"
		district.text = str(w.get("district", ""))
		page_box.add_child(district)
		page_box.add_child(_small("Set district", func() -> void: session.set_worker_district(wid, district.text.strip_edges())))
	if session.grants_pending > 0:
		page_box.add_child(_caption("Choose one"))
		for id in session.spirits.keys():
			if session.owned.has(id):
				continue
			var sid := str(id)
			page_box.add_child(_small(str(session.spirits[id]["name"]), func() -> void: toast_text(session.choose_spirit(sid))))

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
		page_box.add_child(_small("Apply", func() -> void:
			toast_text(session.set_station_job(pid, recipe.text.strip_edges(), int(cap.value)))
		))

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
		page_box.add_child(_small("Queue", func() -> void: toast_text(session.queue_research(rid))))

func _page_contracts() -> void:
	for c in session.contracts:
		var cid := str(c["id"])
		page_box.add_child(_line("%s  %s x%d %s  %s" % [c["title"], c["item"], int(c["qty"]), c["quality"], c["state"]]))
		if str(c["state"]) == "offered":
			page_box.add_child(_small("Accept", func() -> void: toast_text(session.accept_contract(cid))))
		elif str(c["state"]) == "accepted":
			page_box.add_child(_small("Deliver", func() -> void: toast_text(session.deliver_contract(cid))))

func _page_prices() -> void:
	page_box.add_child(_caption("Prices follow ingredients, quality, and your markup. The floor is half of fair. Customers walk away above triple."))
	for item_id in ["wooden_charm", "plank", "healing_potion", "iron_blade", "lantern", "spirit_staff"]:
		if not session.content["items"].has(item_id):
			continue
		var iid: String = str(item_id)
		var edit := SpinBox.new()
		edit.min_value = 1
		edit.max_value = 999
		edit.value = float(session.price_of(iid))
		page_box.add_child(_line("%s fair %d now %d" % [session.content["items"][iid]["name"], session.fair_price(iid), session.price_of(iid)]))
		page_box.add_child(edit)
		page_box.add_child(_small("Set " + iid, func() -> void: toast_text(session.set_price(iid, int(edit.value)))))
	var markup := SpinBox.new()
	markup.min_value = 0.5
	markup.max_value = 2.5
	markup.step = 0.05
	markup.value = float(session.markups.get("product", 1.0))
	page_box.add_child(_line("Product markup"))
	page_box.add_child(markup)
	page_box.add_child(_small("Apply product markup", func() -> void: session.set_markup("product", float(markup.value))))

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
	box.add_child(_small("Meadow door", func() -> void: toast_text(session.travel_to("meadow"))))
	for id in ["meadow", "forest", "crystal", "ember", "grove"]:
		var reg: Dictionary = session.content["regions"][id]
		var open := bool(session.regions_state.get(id, {}).get("unlocked", false))
		var rid: String = str(id)
		box.add_child(_line("%s — %s" % [reg["name"], "open" if open else "sealed"]))
		if open:
			box.add_child(_small("Walk " + str(reg["name"]), func() -> void: toast_text(session.travel_to(rid))))
			box.add_child(_small("Face " + str(reg["guardian"]), func() -> void:
				var party: Array = []
				if not session.owned.is_empty():
					party.append(session.owned[0])
				var res: Dictionary = session.start_expedition(rid, party)
				toast_text("ok" if bool(res.get("ok", false)) else str(res.get("error", "")))
				map_panel.visible = false
			))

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

func _line(text: String) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_color_override("font_color", Color(0.95, 0.91, 0.84))
	return l

class MoveStick extends Control:
	var origin := Vector2(80, 80)
	var knob := Vector2(80, 80)
	var dragging := false

	func _ready() -> void:
		custom_minimum_size = Vector2(160, 160)
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _gui_input(event: InputEvent) -> void:
		var pressed := false
		var local := Vector2.ZERO
		if event is InputEventScreenTouch:
			pressed = event.pressed
			local = event.position
		elif event is InputEventScreenDrag:
			pressed = true
			local = event.position
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			pressed = event.pressed
			local = event.position
		elif event is InputEventMouseMotion and dragging:
			pressed = true
			local = event.position
		else:
			return
		accept_event()
		if not pressed:
			dragging = false
			knob = origin
			Game.set_stick(Vector2.ZERO)
			queue_redraw()
			return
		dragging = true
		var delta := local - origin
		if delta.length() > 64.0:
			delta = delta.normalized() * 64.0
		knob = origin + delta
		Game.set_stick(delta / 64.0)
		queue_redraw()

	func _draw() -> void:
		draw_circle(origin, 68.0, Color(0.95, 0.91, 0.84, 0.16))
		draw_arc(origin, 68.0, 0, TAU, 32, Color(0.93, 0.76, 0.38, 0.7), 2.0)
		draw_circle(knob, 26.0, Color(0.93, 0.76, 0.38, 0.9))
