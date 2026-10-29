extends SceneTree

## Three shop days with the whole ingredient chain running: a gatherer in the
## otherworld, a cook in the kitchen, a restocker on the floor, the counter open.
## Prints one DAY line per day plus NOTE lines for anything odd.

var shop
var notes: Array = []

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
	for pick in ["oni", "owl", "kappa"]:
		shop.raise_level()
		shop.choose_spirit(pick)
	var oni: Dictionary = shop.get_worker_by_spirit("oni")
	var owl: Dictionary = shop.get_worker_by_spirit("owl")
	var kappa: Dictionary = shop.get_worker_by_spirit("kappa")
	print("CREW oni %s/%s owl %s/%s kappa %s/%s" % [oni["role"], oni["area"], owl["role"], owl["area"], kappa["role"], kappa["area"]])
	var g: Dictionary = shop.send_forager(str(owl["id"]), "healing_potion", 12)
	if not bool(g.get("ok", false)):
		_note("send forager failed: %s" % g.get("error", ""))
	var stove: Dictionary = shop.stoves()[0]
	var c: Dictionary = shop.assign_cook(str(kappa["id"]), str(stove["id"]))
	if not bool(c.get("ok", false)):
		_note("assign cook failed: %s" % c.get("error", ""))
	for piece in shop.pieces:
		if piece.has("display"):
			piece["display"]["boards"][1]["item"] = "healing_potion"
			break
	var reg: Dictionary = shop._first_kind("register")
	var last_pos := {}
	var still := {}
	for day in range(1, 4):
		var sold_before := int(shop.stats["sold"].get("healing_potion", 0))
		var made_before := int(stove["stove"]["made"])
		var in_kitchen_c := 0
		var labels := {}
		shop.player_pos = (reg["pos"] as Vector3) + Vector3(0, 0, -1.4)
		shop.start_day()
		var guard := 0
		while shop.day_running and guard < 3000:
			shop.tick(1.0)
			guard += 1
			for cust in shop.customers:
				if shop.in_kitchen(cust["pos"]):
					in_kitchen_c += 1
			for w in [oni, owl, kappa]:
				var key := str(w["id"])
				labels[str(w["name"]) + ": " + str(w["label"])] = int(labels.get(str(w["name"]) + ": " + str(w["label"]), 0)) + 1
				var moving := str(w["phase"]) == "goto"
				if moving and last_pos.has(key) and (last_pos[key] as Vector3).distance_to(w["pos"]) < 0.01:
					still[key] = int(still.get(key, 0)) + 1
					if int(still[key]) == 30:
						_note("%s stuck on day %d at %s heading %s (%s)" % [w["name"], day, str(w["pos"]), str(w["dest"]), w["label"]])
				else:
					still[key] = 0
				last_pos[key] = w["pos"]
				if str(w.get("error", "")) != "":
					_note("%s error: %s" % [w["name"], w["error"]])
		for _i in 40:
			shop.tick(1.0)
		var shelf_potions := 0
		for piece in shop.pieces:
			if piece.has("display"):
				shelf_potions += shop.ledger.count("loc:" + str(piece["id"]), "healing_potion")
		print("DAY %d cooked %d sold potions %d | chest herb %d wildflower %d potion %d | shelf potions %d | customers in kitchen %d | owl %s | kappa %s | oni %s" % [day, int(stove["stove"]["made"]) - made_before, int(shop.stats["sold"].get("healing_potion", 0)) - sold_before, shop.chest_count("herb"), shop.chest_count("wildflower"), shop.chest_count("healing_potion"), shelf_potions, in_kitchen_c, shop.forage_status(owl), shop.forage_status(kappa), shop.forage_status(oni)])
		var top: Array = labels.keys()
		top.sort_custom(func(a, b): return int(labels[a]) > int(labels[b]))
		print("   time spent: ", ", ".join(top.slice(0, 9).map(func(k): return "%s %d" % [k, labels[k]])))
		if in_kitchen_c > 0:
			_note("customers walked into the kitchen on day %d" % day)
	var audit: Dictionary = shop.audit()
	print("AUDIT ", audit.get("ok"))
	print("PROBLEMS ", shop.problems)
	quit(0)
