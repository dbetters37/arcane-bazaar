extends SceneTree

## Ten days of shopkeeping through the same session calls the UI uses.
## Prints one DAY line per day plus NOTE lines for anything odd.

const DAYS := 10

var shop
var seen := {}
var tally := {}
var notes: Array = []
var still := {}

func _init() -> void:
	call_deferred("_run")

func _note(text: String) -> void:
	if notes.has(text):
		return
	notes.append(text)
	print("NOTE ", text)

func _run() -> void:
	var session_script = load("res://scripts/sim/session.gd")
	shop = session_script.new()
	shop.new_game("kitsune")
	print("START gold %d level %d rep %d" % [shop.ledger.gold, shop.shop_level, shop.reputation])
	_setup_floor()
	var reg: Dictionary = shop._first_kind("register")
	for day in range(1, DAYS + 1):
		_reset_tally()
		_morning(day)
		shop.player_pos = (reg["pos"] as Vector3) + Vector3(0, 0, -1.4)
		shop.start_day()
		var guard := 0
		var hour_spawns := {}
		while shop.day_running and guard < 3000:
			shop.tick(1.0)
			guard += 1
			_watch(hour_spawns)
			if int(shop.grants_pending) > 0 and shop.owned.size() == 1:
				print("HIRE day %d hour %.1f level %d" % [day, shop.hour(), shop.shop_level])
				shop.choose_spirit("oni")
				var hand: Dictionary = shop.get_worker_by_spirit("oni")
				print("HIRE oni job %s role %s area %s" % [hand.get("job"), hand.get("role"), hand.get("area")])
			if day == 4 and guard == 300:
				_try_return()
		for _i in 40:
			shop.tick(1.0)
			_watch(hour_spawns)
		_report(day, hour_spawns, guard)
		if day == 3 and shop.shop_level < 2:
			print("LEVEL button pressed on day 3 (level %d)" % shop.shop_level)
			shop.raise_level()
		if day == 7:
			_save_round_trip(session_script)
	var audit: Dictionary = shop.audit()
	print("AUDIT ", audit.get("ok"), " ", str(audit).substr(0, 300))
	print("END gold %d earned %d spent %d level %d xp %d/%d rep %d owned %s" % [shop.ledger.gold, shop.gold_earned, shop.gold_spent, shop.shop_level, shop.shop_xp, shop._xp_need(), shop.reputation, str(shop.owned)])
	print("SOLD ", shop.stats["sold"])
	print("PROBLEMS ", shop.problems)
	print("MESSAGES ", shop.messages.slice(maxi(0, shop.messages.size() - 6)))
	quit(0)

func _setup_floor() -> void:
	var placements := [
		["short_shelf", Vector3(0, 0, 3)],
		["display", Vector3(4, 0, 2)],
	]
	for row in placements:
		var bought: Dictionary = shop.order_box(str(row[0]), 1)
		shop.tick(2.0)
		if shop.grab_box(str(bought["id"])) != "ok":
			_note("could not grab the %s box" % row[0])
			continue
		var placed: Dictionary = shop.place_from_box(str(bought["id"]), "shop", row[1], 0, 0)
		print("PLACE %s %s %s" % [row[0], placed.get("ok"), placed.get("error", "")])
		if not bool(placed.get("ok", false)):
			_note("placing a %s at %s failed: %s" % [row[0], str(row[1]), placed.get("error", "")])
			if shop.carried_box != "":
				shop.drop_carried(Vector3(1, 0, -3))
	var plan := {
		shop.shelf_id: ["wooden_charm", "healing_potion", "lantern"],
	}
	for piece in shop.pieces:
		if str(piece.get("kind", "")) == "short_shelf":
			plan[str(piece["id"])] = ["iron_blade", "wooden_charm"]
			shop.set_display(str(piece["id"]), "iron_blade", 8)
		elif str(piece.get("kind", "")) == "display":
			plan[str(piece["id"])] = ["spirit_staff"]
			shop.set_display(str(piece["id"]), "spirit_staff", 6)
	shop.set_meta("plan", plan)
	print("SETUP gold after fixtures %d" % shop.ledger.gold)

func _morning(day: int) -> void:
	var plan: Dictionary = shop.get_meta("plan")
	var helper: bool = not shop.get_worker_by_spirit("oni").is_empty()
	var bought := 0
	for shelf_id in plan.keys():
		var piece: Dictionary = shop.get_piece(str(shelf_id))
		if piece.is_empty():
			continue
		shop._ensure_boards(piece)
		var items: Array = plan[shelf_id]
		for i in items.size():
			var board: Dictionary = piece["display"]["boards"][i]
			var item := str(items[i])
			var have := int(board.get("qty", 0))
			if have >= 6:
				continue
			if _box_of(item).is_empty() and shop.ledger.gold >= shop.box_price(item) + 60:
				shop.order_stock_boxes(item, 1)
				bought += 1
			if helper and day > 1:
				continue
			_hand_stock(piece, i, item)
	shop.tick(3.0)
	print("MORNING day %d boxes bought %d helper %s gold %d boxes on floor %d" % [day, bought, helper, shop.ledger.gold, shop.deliveries.size()])

func _box_of(item: String) -> Dictionary:
	for box in shop.deliveries:
		if str(box.get("kind", "")) == "stock" and str(box.get("item", "")) == item and int(box.get("qty", 0)) > 0 and not bool(box.get("carried", false)):
			return box
	return {}

func _hand_stock(piece: Dictionary, board_i: int, item: String) -> void:
	shop.tick(2.0)
	var box := _box_of(item)
	if box.is_empty():
		return
	if shop.grab_box(str(box["id"])) != "ok":
		_note("grab failed for a %s box" % item)
		return
	var moved := 0
	for _i in 12:
		if shop.carried_box == "":
			break
		var res: Dictionary = shop.stock_board(shop.carried_box, str(piece["id"]), board_i)
		if not bool(res.get("ok", false)):
			if str(res.get("error", "")) != "That shelf is full." and str(res.get("error", "")) != "empty":
				_note("stock_board refused %s on board %d: %s" % [item, board_i + 1, res.get("error", "")])
			break
		shop.land_stock(str(res["token"]))
		moved += 1
	if shop.carried_box != "":
		shop.drop_carried((piece["pos"] as Vector3) + Vector3(0, 0, 1.6))

func _try_return() -> void:
	var piece: Dictionary = shop.get_piece(shop.shelf_id)
	if shop.carried_box != "":
		return
	var before := int(piece["display"]["boards"][0]["qty"])
	var res: Dictionary = shop.return_board(shop.shelf_id, 0)
	print("RETURN board 1 had %d ok %s qty %s" % [before, res.get("ok"), res.get("qty")])
	if bool(res.get("ok", false)):
		for _i in 12:
			var back: Dictionary = shop.stock_board(shop.carried_box, shop.shelf_id, 0)
			if not bool(back.get("ok", false)):
				break
			shop.land_stock(str(back["token"]))
		print("RETURN restocked board 1 to %d, carried %s" % [int(piece["display"]["boards"][0]["qty"]), shop.carried_box])

func _reset_tally() -> void:
	tally = {"spawned": 0, "paid": 0, "empty": 0, "angry": 0, "checkout_wait": 0.0, "checkout_n": 0, "stuck_c": 0, "stuck_w": 0, "stockout_s": 0, "boards": 0}

func _watch(hour_spawns: Dictionary) -> void:
	var alive := {}
	for c in shop.customers:
		var id := str(c["id"])
		alive[id] = true
		if not seen.has(id):
			seen[id] = {"paid": false, "angry": false, "max_basket": 0, "checkout": 0.0, "pos": c["pos"], "idle": 0.0}
			tally["spawned"] += 1
			var h := int(shop.hour())
			hour_spawns[h] = int(hour_spawns.get(h, 0)) + 1
		var row: Dictionary = seen[id]
		if float(c.get("coin", 0.0)) > 0.0:
			row["paid"] = true
		if float(c.get("patience", 1.0)) <= 0.0:
			row["angry"] = true
		row["max_basket"] = maxi(int(row["max_basket"]), (c.get("basket", []) as Array).size())
		var phase := str(c["phase"])
		if phase == "checkout":
			row["checkout"] = float(row["checkout"]) + 1.0
		var pos: Vector3 = c["pos"]
		if pos.distance_to(row["pos"]) < 0.05 and phase in ["approach", "enter", "to_shelf", "leave"]:
			row["idle"] = float(row["idle"]) + 1.0
			if float(row["idle"]) == 12.0:
				tally["stuck_c"] += 1
				_note("a customer stood still for 12s in phase %s at (%.1f, %.1f)" % [phase, pos.x, pos.z])
		else:
			row["idle"] = 0.0
		row["pos"] = pos
	for id in seen.keys():
		var row: Dictionary = seen[id]
		if alive.has(id) or bool(row.get("done", false)):
			continue
		row["done"] = true
		if bool(row["paid"]):
			tally["paid"] += 1
		elif bool(row["angry"]):
			tally["angry"] += 1
		else:
			tally["empty"] += 1
		if float(row["checkout"]) > 0.0:
			tally["checkout_wait"] += float(row["checkout"])
			tally["checkout_n"] += 1
	for w in shop.workers:
		if str(w.get("phase", "")) == "stuck":
			tally["stuck_w"] += 1
			_note("%s got stuck: %s (job %s)" % [w["name"], w.get("error", ""), w.get("job", "")])
	if shop.day_running:
		var plan: Dictionary = shop.get_meta("plan")
		for shelf_id in plan.keys():
			var piece: Dictionary = shop.get_piece(str(shelf_id))
			if piece.is_empty():
				continue
			for i in (plan[shelf_id] as Array).size():
				tally["boards"] += 1
				if int(piece["display"]["boards"][i].get("qty", 0)) <= 0:
					tally["stockout_s"] += 1

func _report(day: int, hour_spawns: Dictionary, ticks: int) -> void:
	var rep: Dictionary = shop.day_reports.back() if not shop.day_reports.is_empty() else {}
	var faces := []
	var plan: Dictionary = shop.get_meta("plan")
	for shelf_id in plan.keys():
		var piece: Dictionary = shop.get_piece(str(shelf_id))
		if not piece.is_empty():
			faces.append("%s[%s]" % [piece["kind"], shop.shelf_face(piece)])
	var wait := 0.0
	if int(tally["checkout_n"]) > 0:
		wait = float(tally["checkout_wait"]) / float(tally["checkout_n"])
	var stockout := 0.0
	if int(tally["boards"]) > 0:
		stockout = 100.0 * float(tally["stockout_s"]) / float(tally["boards"])
	var hours := []
	var keys: Array = hour_spawns.keys()
	keys.sort()
	for h in keys:
		hours.append("%d:%d" % [h, hour_spawns[h]])
	print("DAY %d earned %d spent %d gold %d level %d xp %d/%d rep %d | customers %d paid %d empty %d angry %d | checkout wait %.1fs | stockout %.0f%% | stuck customers %d spirits %d | ticks %d" % [
		day, int(rep.get("earned", 0)), int(rep.get("spent", 0)), shop.ledger.gold, shop.shop_level, shop.shop_xp, shop._xp_need(), shop.reputation,
		tally["spawned"], tally["paid"], tally["empty"], tally["angry"], wait, stockout, tally["stuck_c"], tally["stuck_w"], ticks,
	])
	print("   arrivals by hour ", ", ".join(hours))
	print("   shelves ", " ".join(faces))
	var boxes := []
	for box in shop.deliveries:
		var at: Vector3 = box["pos"]
		boxes.append("%s %d/%d @(%.1f,%.2f,%.1f)%s" % [box.get("item", box.get("kind")), int(box.get("qty", 0)), int(box.get("max", 12)), at.x, at.y, at.z, " carried" if bool(box.get("carried", false)) else ""])
	print("   boxes ", boxes)
	for w in shop.workers:
		print("   spirit %s job %s role %s phase %s label %s area %s box %s err %s" % [w["name"], w.get("job"), w.get("role", ""), w.get("phase"), w.get("label"), w.get("area"), w.get("box_id", ""), w.get("error", "")])
	_check_boxes()

func _check_boxes() -> void:
	var rests := {}
	for box in shop.deliveries:
		if bool(box.get("carried", false)) and str(box.get("carrier", "")) == "" and str(box["id"]) != shop.carried_box:
			_note("box %s is marked carried but nobody holds it" % box["id"])
		if not box.has("rest") or bool(box.get("carried", false)):
			continue
		var r: Vector3 = box["rest"]
		var key := "%.1f,%.2f,%.1f" % [r.x, r.y, r.z]
		if rests.has(key):
			_note("two boxes share the same spot %s" % key)
		rests[key] = true
		for piece in shop.pieces:
			if str(piece.get("area", "")) == "shop" and piece.has("display") and shop._in_footprint(piece, r):
				_note("a box was set down inside a %s at (%.1f, %.1f)" % [piece["kind"], r.x, r.z])

func _save_round_trip(session_script) -> void:
	var path := "/tmp/shaman-playtest.json"
	var ok: bool = shop.save_to(path)
	var copy = session_script.new()
	var res: String = copy.load_from(path)
	var same: bool = ok and res == "ok" and copy.ledger.gold == shop.ledger.gold and copy.workers.size() == shop.workers.size() and copy.deliveries.size() == shop.deliveries.size()
	var hand: Dictionary = copy.get_worker_by_spirit("oni")
	print("SAVE day 7 ok %s load %s same %s restocker role after load '%s'" % [ok, res, same, hand.get("role", "missing")])
	if not same:
		_note("save and load did not match")
