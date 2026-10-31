extends SceneTree

## A long run through the same session calls the UI uses. The player stocks
## shelves from boxes each morning, takes every spirit the shop earns, keeps a
## gatherer and a cook on potions, and adds shelves for new goods as gold allows.
## Prints a DAY line each day and a TEN line every ten days, then a summary.

var DAYS := 100
const PICKS := ["oni", "owl", "kappa"]
const EXPANSION := [
	["shelf", Vector3(-4, 0, 3), ["bramble_pie", "forest_stew", "orchard_basket"]],
	["shelf", Vector3(-4, 0, 5.5), ["marsh_salve", "reed_flute", "blossom_wreath"]],
	["short_shelf", Vector3(2, 0, 5.5), ["willow_bow", "spirit_totem"]],
	["display", Vector3(-1, 0, 6), ["starglass_incense"]],
	["short_shelf", Vector3(5, 0, 5.5), ["river_charm", "marsh_salve"]],
]

var shop
var session_script
var notes := {}
var plan := {}
var built := 0
var labels := {}
var day_ms: Array = []
var seen := {}
var day_tally := {}
var run := {"spawned": 0, "paid": 0, "walkouts": 0, "angry": 0, "stuck_w": 0, "boxes": 0, "box_gold": 0, "noshop": 0}
var ten := {}
var msg_kinds := {}
var farm_ids: Array = []
var farmer_id := ""
var hand_tended := 0

func _init() -> void:
	call_deferred("_run")

func _note(text: String) -> void:
	notes[text] = int(notes.get(text, 0)) + 1
	if int(notes[text]) == 1:
		print("NOTE ", text)

func _run() -> void:
	if OS.get_environment("LONG_DAYS") != "":
		DAYS = int(OS.get_environment("LONG_DAYS"))
	session_script = load("res://scripts/sim/session.gd")
	shop = session_script.new()
	shop.new_game("kitsune")
	_setup_floor()
	var reg: Dictionary = shop._first_kind("register")
	_reset_ten()
	for day in range(1, DAYS + 1):
		var t0 := Time.get_ticks_msec()
		day_tally = {"spawned": 0, "paid": 0, "angry": 0}
		_hire()
		_morning(day)
		shop.player_pos = (reg["pos"] as Vector3) + Vector3(0, 0, -1.4)
		var msg_mark: int = shop.messages.size()
		shop.start_day()
		var guard := 0
		while shop.day_running and guard < 3000:
			shop.tick(1.0)
			guard += 1
			_watch()
			if day == int(OS.get_environment("LONG_TRACE")) if OS.get_environment("LONG_TRACE") != "" else false:
				_trace(guard)
			if guard % 120 == 0:
				_hire()
		for _i in 40:
			shop.tick(1.0)
			_watch()
		day_ms.append(Time.get_ticks_msec() - t0)
		if shop.customers.size() > 0:
			for c in shop.customers:
				print("   LINGER %s phase %s pos (%.1f,%.1f) dest (%.1f,%.1f) path %d patience %.0f basket %d gone %s" % [c["id"], c["phase"], c["pos"].x, c["pos"].z, c["dest"].x, c["dest"].z, (c.get("path", []) as Array).size(), float(c["patience"]), (c.get("basket", []) as Array).size(), c.get("gone")])
		_report(day)
		_farm_report(day)
		if day % 10 == 0:
			_ten_report(day)
			_reset_ten()
	print("SUMMARY")
	print("   days %d  gold %d  earned %d  spent %d  level %d  rep %d  spirits %d/%d  pending picks %d" % [DAYS, shop.ledger.gold, shop.gold_earned, shop.gold_spent, shop.shop_level, shop.reputation, shop.owned.size(), shop.spirits.size(), shop.grants_pending])
	print("   customers %d  paid %d  walked out %d  impatient %d" % [run["spawned"], run["paid"], run["walkouts"], run["angry"]])
	print("   boxes bought %d for %d gold" % [run["boxes"], run["box_gold"]])
	var sold: Dictionary = shop.stats["sold"]
	var keys: Array = sold.keys()
	keys.sort_custom(func(a, b): return int(sold[a]) > int(sold[b]))
	print("   sold ", ", ".join(keys.map(func(k): return "%s %d" % [k, sold[k]])))
	var made := {}
	for stove in shop.stoves():
		made[str(stove["id"])] = int(stove["stove"].get("made", 0))
	print("   cooked ", made, "  harvested ", shop.stats.get("harvested", {}))
	var top: Array = labels.keys()
	top.sort_custom(func(a, b): return int(labels[a]) > int(labels[b]))
	print("   spirit time ", ", ".join(top.slice(0, 16).map(func(k): return "%s %d" % [k, labels[k]])))
	var mk: Array = msg_kinds.keys()
	mk.sort_custom(func(a, b): return int(msg_kinds[a]) > int(msg_kinds[b]))
	print("   messages ", ", ".join(mk.slice(0, 14).map(func(k): return "%s ×%d" % [k, msg_kinds[k]])))
	print("   ms per day first10 %d last10 %d max %d" % [_avg(day_ms.slice(0, 10)), _avg(day_ms.slice(day_ms.size() - 10)), day_ms.max()])
	print("   problems ", shop.problems.slice(0, 10))
	print("   notes ", notes)
	quit(0)

func _avg(rows: Array) -> int:
	var n := 0
	for r in rows:
		n += int(r)
	return n / maxi(1, rows.size())

func _place(kind: String, at: Vector3) -> String:
	var bought: Dictionary = shop.order_box(kind, 1)
	if not bool(bought.get("ok", false)):
		_note("could not buy a %s: %s" % [kind, bought.get("error", "")])
		return ""
	shop.tick(2.0)
	if shop.grab_box(str(bought["id"])) != "ok":
		_note("could not grab the %s box" % kind)
		return ""
	var placed: Dictionary = {}
	for nudge in [Vector3.ZERO, Vector3(0, 0, 1), Vector3(0, 0, 2), Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, -1)]:
		placed = shop.place_from_box(str(bought["id"]), "shop", at + nudge, 0, 0)
		if bool(placed.get("ok", false)):
			if nudge != Vector3.ZERO:
				_note("a %s at %s was refused (%s), so it went at %s" % [kind, str(at), "front blocked", str(at + nudge)])
			break
	if not bool(placed.get("ok", false)):
		_note("placing a %s at %s failed: %s" % [kind, str(at), placed.get("error", "")])
		if shop.carried_box != "":
			shop.drop_carried(Vector3(1, 0, -3))
		return ""
	return str(placed.get("id", ""))

func _setup_floor() -> void:
	plan[shop.shelf_id] = ["wooden_charm", "healing_potion", "lantern"]
	var short := _place("short_shelf", Vector3(0, 0, 3))
	if short != "":
		plan[short] = ["iron_blade", "wooden_charm"]
	var plinth := _place("display", Vector3(4, 0, 2))
	if plinth != "":
		plan[plinth] = ["spirit_staff"]
	for shelf_id in plan.keys():
		var piece: Dictionary = shop.get_piece(str(shelf_id))
		shop._ensure_boards(piece)
		var items: Array = plan[shelf_id]
		for i in items.size():
			piece["display"]["boards"][i]["item"] = str(items[i])

func _hire() -> void:
	while int(shop.grants_pending) > 0:
		var pick := ""
		for sid in PICKS:
			if not shop.owned.has(sid):
				pick = sid
				break
		if pick == "":
			for sid in shop.spirits.keys():
				if not shop.owned.has(str(sid)):
					pick = str(sid)
					break
		if pick == "" or shop.choose_spirit(pick) != "ok":
			break
		var w: Dictionary = shop.get_worker_by_spirit(pick)
		if pick == "owl":
			var res: Dictionary = shop.send_forager(str(w["id"]), "healing_potion", 24)
			if not bool(res.get("ok", false)):
				_note("forager refused: %s" % res.get("error", ""))
		elif pick not in PICKS and farmer_id == "" and not farm_ids.is_empty():
			var fres: Dictionary = shop.assign_farmer(str(w["id"]))
			if bool(fres.get("ok", false)):
				farmer_id = str(w["id"])
				print("FARMER %s" % w["name"])
			else:
				_note("farmer refused: %s" % fres.get("error", ""))
		elif pick == "kappa":
			var res2: Dictionary = shop.assign_cook(str(w["id"]), str(shop.stoves()[0]["id"]))
			if not bool(res2.get("ok", false)):
				_note("cook refused: %s" % res2.get("error", ""))

func _box_of(item: String) -> Dictionary:
	for box in shop.deliveries:
		if str(box.get("kind", "")) == "stock" and str(box.get("item", "")) == item and int(box.get("qty", 0)) > 0 and not bool(box.get("carried", false)):
			return box
	return {}

func _morning(day: int) -> void:
	if built < EXPANSION.size() and shop.ledger.gold > 2500 + built * 1500:
		var row: Array = EXPANSION[built]
		var id := _place(str(row[0]), row[1])
		built += 1
		if id != "":
			plan[id] = row[2]
			var piece: Dictionary = shop.get_piece(id)
			shop._ensure_boards(piece)
			for i in (row[2] as Array).size():
				piece["display"]["boards"][i]["item"] = str(row[2][i])
			print("BUILD day %d %s for %s" % [day, row[0], row[2]])
	_farm_morning(day)
	var restocker: bool = not shop.get_worker_by_spirit("oni").is_empty()
	for shelf_id in plan.keys():
		var piece: Dictionary = shop.get_piece(str(shelf_id))
		if piece.is_empty():
			continue
		shop._ensure_boards(piece)
		var items: Array = plan[shelf_id]
		for i in items.size():
			var item := str(items[i])
			var board: Dictionary = piece["display"]["boards"][i]
			if int(board.get("qty", 0)) >= 6:
				continue
			if item == "healing_potion" and shop.chest_count("healing_potion") >= 6:
				continue
			if _box_of(item).is_empty() and shop.ledger.gold >= shop.box_price(item) + 100:
				var cost: int = shop.box_price(item)
				if bool(shop.order_stock_boxes(item, 1).get("ok", false)):
					run["boxes"] += 1
					run["box_gold"] += cost
			if not restocker:
				_hand_stock(piece, i, item)
	shop.tick(3.0)

func _farm_morning(day: int) -> void:
	if OS.get_environment("LONG_FARM") == "":
		return
	if farm_ids.is_empty() and day >= 2:
		var spots: Array = []
		for x in [-6, -3, 0, 3, 6]:
			for z in [-6, -3, 3, 6]:
				spots.append(Vector3(x, 0, z))
		for kind in ["crop_plot_medium", "crop_plot_medium", "crop_plot_large", "compost_bin"]:
			for at in spots:
				var res: Dictionary = shop.place_piece(kind, "meadow", at)
				if bool(res.get("ok", false)):
					spots.erase(at)
					if kind != "compost_bin":
						farm_ids.append(str(res["id"]))
					break
		print("FARM BUILT day %d plots %d gold %d" % [day, farm_ids.size(), shop.ledger.gold])
		var crops := ["wheat", "pumpkin", "brambleberry"]
		for i in farm_ids.size():
			shop.set_plot_crop(str(farm_ids[i]), crops[i % crops.size()])
		if farmer_id == "":
			for w in shop.workers:
				if str(w.get("role", "")) == "" and str(w["spirit_id"]) not in PICKS and str(w["spirit_id"]) != "kitsune":
					if bool(shop.assign_farmer(str(w["id"])).get("ok", false)):
						farmer_id = str(w["id"])
						print("FARMER %s" % w["name"])
						break
	if farm_ids.is_empty():
		return
	for id in farm_ids:
		var plot: Dictionary = shop.get_piece(str(id))
		var crop := str(plot["plot"]["crop"])
		if shop.seed_count(crop) < shop.seeds_needed(plot) * 2 and shop.ledger.gold > shop.packet_price(crop) + 200:
			shop.buy_seeds(crop, 2)
		if farmer_id == "":
			if shop.plot_stage(plot) == "ripe":
				shop.harvest_plot(str(id))
			if shop.plot_stage(plot) == "empty":
				shop.plant_plot(str(id))
			elif shop.needs_tending(plot) and OS.get_environment("LONG_NO_HAND") == "":
				shop.tend_plot(str(id))
				hand_tended += 1
	if shop.fertilizer_count() > 0:
		for id in farm_ids:
			shop.fertilize_plot(str(id))
	var cands: Array = shop.compost_candidates()
	var bins: Array = shop.compost_bins()
	if not bins.is_empty():
		for row in cands:
			if str(row["item"]) in ["herb", "wildflower", "sweetgrass"] and int(row["qty"]) > 12:
				shop.compost_add(str(bins[0]["id"]), str(row["item"]), int(row["qty"]) - 12)

func _farm_report(day: int) -> void:
	if farm_ids.is_empty():
		return
	var bits: Array = []
	for id in farm_ids:
		var plot: Dictionary = shop.get_piece(str(id))
		var bed: Dictionary = plot["plot"]
		bits.append("%s:%s d%d dry%d%s" % [bed["crop"], shop.plot_stage(plot), int(bed.get("days", 0)), int(bed.get("dry", 0)), " F" if bool(bed.get("fert", false)) else ""])
	var fw: Dictionary = shop.get_worker(farmer_id) if farmer_id != "" else {}
	print("FARM day %d | %s | harvested %s lost %d | seeds %s | fert %d | farmer %s %s lvl %d | hand-tended %d" % [day, ", ".join(bits), shop.stats.get("harvested", {}), int(shop.stats.get("crops_lost", 0)), shop.seeds, shop.fertilizer_count(), fw.get("name", "-"), fw.get("farm", {}), shop.skill_level(fw, "farming") if not fw.is_empty() else 0, hand_tended])

func _hand_stock(piece: Dictionary, board_i: int, item: String) -> void:
	shop.tick(2.0)
	var box := _box_of(item)
	if box.is_empty() or shop.grab_box(str(box["id"])) != "ok":
		return
	for _i in 12:
		if shop.carried_box == "":
			break
		var res: Dictionary = shop.stock_board(shop.carried_box, str(piece["id"]), board_i)
		if not bool(res.get("ok", false)):
			break
		shop.land_stock(str(res["token"]))
	if shop.carried_box != "":
		shop.drop_carried((piece["pos"] as Vector3) + Vector3(0, 0, 1.6))

func _watch() -> void:
	var alive := {}
	for c in shop.customers:
		var id := str(c["id"])
		alive[id] = true
		if not seen.has(id):
			seen[id] = {"paid": false, "angry": false}
			day_tally["spawned"] += 1
		if float(c.get("coin", 0.0)) > 0.0:
			seen[id]["paid"] = true
		if float(c.get("patience", 1.0)) <= 0.0:
			seen[id]["angry"] = true
	for id in seen.keys():
		var row: Dictionary = seen[id]
		if alive.has(id) or bool(row.get("done", false)):
			continue
		row["done"] = true
		if bool(row["paid"]):
			day_tally["paid"] += 1
		elif bool(row["angry"]):
			day_tally["angry"] += 1
	for w in shop.workers:
		var key := "%s: %s" % [w["name"], w["label"]]
		labels[key] = int(labels.get(key, 0)) + 1
		if str(w.get("phase", "")) == "stuck":
			run["stuck_w"] += 1
			_note("%s got stuck: %s (job %s)" % [w["name"], w.get("error", ""), w.get("job", "")])

func _shape(text: String) -> String:
	var out := ""
	var digit := false
	for ch in text:
		var is_d: bool = ch >= "0" and ch <= "9"
		if is_d:
			if not digit:
				out += "#"
		else:
			out += ch
		digit = is_d
	return out.substr(0, 70)

func _report(day: int) -> void:
	var rep: Dictionary = shop.day_reports.back() if not shop.day_reports.is_empty() else {}
	for line in shop.messages:
		pass
	var walked := int(rep.get("walkouts", 0))
	run["spawned"] += int(day_tally["spawned"])
	run["paid"] += int(day_tally["paid"])
	run["angry"] += int(day_tally["angry"])
	run["walkouts"] += walked
	ten["earned"] += int(rep.get("earned", 0))
	ten["spent"] += int(rep.get("spent", 0))
	ten["spawned"] += int(day_tally["spawned"])
	ten["paid"] += int(day_tally["paid"])
	ten["walkouts"] += walked
	for item in rep.get("sold_out", []):
		ten["sold_out"][str(item)] = int(ten["sold_out"].get(str(item), 0)) + 1
	print("DAY %d earned %d spent %d gold %d lv %d rep %d | cust %d paid %d walked %d | spirits %d pending %d | ms %d" % [
		day, int(rep.get("earned", 0)), int(rep.get("spent", 0)), shop.ledger.gold, shop.shop_level, shop.reputation,
		day_tally["spawned"], day_tally["paid"], walked, shop.owned.size(), shop.grants_pending, day_ms.back()])

func _reset_ten() -> void:
	ten = {"earned": 0, "spent": 0, "spawned": 0, "paid": 0, "walkouts": 0, "sold_out": {}}

func _ten_report(day: int) -> void:
	var audit: Dictionary = shop.audit()
	var path := "/tmp/shaman-long.json"
	var ok: bool = shop.save_to(path)
	var copy = session_script.new()
	var res: String = copy.load_from(path)
	var same: bool = ok and res == "ok" and copy.ledger.gold == shop.ledger.gold and copy.workers.size() == shop.workers.size()
	if not same:
		_note("save on day %d did not load back the same" % day)
	if not bool(audit.get("ok", false)):
		_note("audit failed on day %d: %s" % [day, str(audit).substr(0, 200)])
	var jobs := {}
	for w in shop.workers:
		var key := "%s/%s" % [w.get("job", ""), w.get("role", "")]
		jobs[key] = int(jobs.get(key, 0)) + 1
	var chest := {}
	for piece in shop.pieces:
		if str(piece.get("area", "")) == "shop" and piece.has("storage"):
			for item in shop.ledger.locations.get("loc:" + str(piece["id"]), {}).keys():
				chest[str(item)] = int(chest.get(str(item), 0)) + int(shop.ledger.locations["loc:" + str(piece["id"])][item])
	print("TEN days %d-%d earned %d spent %d profit %d | cust %d paid %d (%.0f%%) walked %d | sold out %s | audit %s save %s | floor boxes %d customers now %d" % [
		day - 9, day, ten["earned"], ten["spent"], int(ten["earned"]) - int(ten["spent"]), ten["spawned"], ten["paid"],
		100.0 * float(ten["paid"]) / float(maxi(1, int(ten["spawned"]))), ten["walkouts"], ten["sold_out"], audit.get("ok"), same,
		shop.deliveries.size(), shop.customers.size()])
	print("   jobs ", jobs, "  chest ", chest)
	for line in shop.messages:
		var k := _shape(str(line))
		msg_kinds[k] = int(msg_kinds.get(k, 0)) + 1

var trace_last := {}

func _trace(t: int) -> void:
	for c in shop.customers:
		var key := str(c["id"])
		var line := "%s pos (%.2f,%.2f) dest (%.1f,%.1f) path %s/%d disp %s item %s" % [c["phase"], c["pos"].x, c["pos"].z, c["dest"].x, c["dest"].z, c.get("path_i"), (c.get("path", []) as Array).size(), c.get("display_id"), c.get("item")]
		var sig := "%s %.1f %.1f" % [c["phase"], c["pos"].x, c["pos"].z]
		if str(trace_last.get(key, "")) != str(c["phase"]) or (t % 30 == 0 and t < 400):
			print("   TRACE t%d %s %s" % [t, key, line])
			trace_last[key] = str(c["phase"])
