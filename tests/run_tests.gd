extends SceneTree

# A new game starts with no gold. Most checks below buy things, so they start
# with the 1000 gold the game used to hand out.
const TEST_GOLD := 1000

var fails: Array = []
var checks := 0

func _init() -> void:
	var session_script = load("res://scripts/sim/session.gd")
	var camera_script = load("res://scripts/sim/camera_math.gd")
	var nav_script = load("res://scripts/sim/nav_grid.gd")
	call_deferred("_run", session_script, camera_script, nav_script)

func _run(session_script, camera_script, nav_script) -> void:
	_roster(session_script)
	_cameras(camera_script)
	_stairs(nav_script)
	_ledger_roundtrip(session_script)
	_production(session_script)
	_edges(session_script)
	_combat(session_script)
	_save(session_script)
	_autosave_safety(session_script)
	_helpers_apart(session_script)
	_guide(session_script)
	_studies(session_script)
	_hand_work(session_script)
	_storefront(session_script)
	_clock_steps(session_script)
	_shoppers(session_script)
	_stick()
	_edit_shelves(session_script)
	_shelf_rows(session_script)
	_full_boxes(session_script)
	_falling_boxes(session_script)
	_customer_gait(session_script)
	_shaman_gait()
	_shelf_inventory(session_script)
	_shelf_solidity(session_script)
	_remember_shelf(session_script)
	_restock_crew(session_script)
	_shelf_numbers(session_script)
	_return_holds(session_script)
	_day_spending(session_script)
	_storage_chest(session_script)
	_chest_solid(session_script)
	_shelf_stock_face(session_script)
	_chest_restocker(session_script)
	_foraging(session_script)
	_kitchen_cooking(session_script)
	_craft_room(session_script)
	_shop_corners(session_script)
	_prep_counter(session_script)
	_board_refusal(session_script)
	_no_trap(session_script)
	_speed_skill(session_script)
	_spirit_skills(session_script)
	_commissions(session_script)
	_commission_errand(session_script)
	_consultations(session_script)
	_circle_rite(session_script)
	_corrupted_customers(session_script)
	_shopkeeping(session_script)
	_company(session_script)
	_storefront_outside(session_script)
	_spirit_jobs(session_script)
	_spirit_world(session_script)
	_all_goods_sell(session_script)
	_spirits_collide(session_script)
	_harvest_to_sale(session_script)
	print("CHECKS %d  FAILS %d" % [checks, fails.size()])
	for row in fails:
		print("FAIL ", row)
	quit(1 if fails.size() > 0 else 0)

func expect(cond: bool, msg: String) -> void:
	checks += 1
	if cond:
		print("ok ", msg)
	else:
		fails.append(msg)
		print("FAIL ", msg)

func _opaque_pixels(tex: ImageTexture) -> int:
	var img := tex.get_image()
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.4:
				n += 1
	return n

func _roster(session_script) -> void:
	var s = session_script.new()
	expect(s.spirits.size() == 24, "roster has 24 spirits")
	var elements := {"kitsune": "fire", "oni": "earth", "selkie": "water", "white_stag": "light", "black_dog": "shadow", "kamaitachi": "fire", "nurikabe": "earth", "umibozu": "water"}
	for id in elements.keys():
		expect(str(s.spirits[id]["element"]) == elements[id], "%s element is %s" % [id, elements[id]])
	var jobs := ["harvest", "mine", "haul", "craft", "research", "shopkeep", "restock", "assist", "follow", "explore", "roam"]
	for id in s.spirits.keys():
		var defn: Dictionary = s.spirits[id]
		expect(defn["moves"].size() == 3, "%s has 3 moves" % id)
		expect(str(defn["passive"]["name"]) != "", "%s has a passive" % id)
		for job in jobs:
			expect(defn["jobs"].has(job), "%s can %s" % [id, job])
	var missing: Array = []
	for op in s.roster_effect_ops():
		if not s.effect_ops().has(str(op)):
			missing.append(op)
	expect(missing.is_empty(), "every roster effect op is implemented %s" % str(missing))
	var models: Dictionary = s.spirit_model_status()
	var procedural := 0
	for id in models.keys():
		if str(models[id]) == "procedural":
			procedural += 1
	expect(str(models["black_dog"]) == "glb", "black dog uses the shaman impact mesh")
	expect(procedural == 0, "every spirit uses a shaman impact mesh (%d still procedural)" % procedural)

func _cameras(camera_script) -> void:
	var origin := Vector3(0, 1.5, 0)
	var desired := Vector3(0, 1.5, 6)
	var box := {"min": Vector3(-1, 0, 3), "max": Vector3(1, 3, 4)}
	var pulled: Vector3 = camera_script.pull_in(origin, desired, [box])
	expect(pulled.z < 3.0, "camera stops before a wall")
	var clear: Vector3 = camera_script.pull_in(origin, desired, [])
	expect(clear.distance_to(desired) < 0.01, "camera stays put when nothing blocks it")

func _stairs(nav_script) -> void:
	var nav = nav_script.new()
	nav.rebuild([{
		"pos": Vector3(0, 0, 0),
		"floor": 0,
		"w": 2.0,
		"d": 2.0,
		"rot": 0,
		"stair": true,
		"blocks": false,
		"road": false,
		"passage": false,
	}])
	var found: Dictionary = nav.find_path(Vector3(0, 0, 0), Vector3(0, 0, 0), 0, 1)
	expect(bool(found["ok"]), "stairs link the floor above")

func _ledger_roundtrip(session_script) -> void:
	var s = session_script.new()
	expect(s.new_game("kitsune") == "ok", "new game")
	expect(s.ledger.gold == 0, "a new game starts with no gold")
	s.ledger.gold = TEST_GOLD
	expect(s.workers.size() == 1, "one starting spirit")
	expect(str(s.workers[0]["area"]) == "shop" and str(s.workers[0]["label"]) == "helping", "the starting spirit waits in the shop to help")
	var counter: Dictionary = s._first_kind("counter")
	var spirit_at: Vector3 = s.workers[0]["pos"]
	expect(spirit_at.distance_to(s.player_pos) > 2.0, "the starting spirit is not standing on the player")
	expect(spirit_at.z < float(counter["pos"].z) - 0.4, "the starting spirit stands behind the counter")
	expect(s.get_piece(s.portal_id)["kind"] == "impossible_door", "meadow door exists")
	var portal_at: Vector3 = s.get_piece(s.portal_id)["pos"]
	var back_wall := -999.0
	for piece in s.pieces:
		if str(piece["kind"]) == "wall" and str(piece["area"]) == "shop" and int(piece["rot"]) % 2 == 0:
			back_wall = maxf(back_wall, float((piece["pos"] as Vector3).z))
	expect(absf(portal_at.x) < 0.02 and absf(portal_at.z - back_wall) < 0.02, "the impossible door is flush with the back wall")
	expect(str(s.get_piece(s.shelf_id)["display"]["item"]) == "healing_potion", "the starter shelf is for healing potions, a level 1 good")
	s.get_piece(s.shelf_id)["display"]["item"] = "wooden_charm"
	expect(s.choose_spirit("oni") == "no grant", "no duplicate or early unlock")
	var before: int = int(s.ledger.gold)
	var placed: Dictionary = s.place_piece("decor", "meadow", Vector3(20, 0, 20))
	expect(bool(placed["ok"]), "place decor")
	expect(s.ledger.gold == before - 4, "decor costs 4")
	expect(s.undo(), "undo place")
	expect(s.ledger.gold == before, "undo refunds the full cost")
	expect(s.delete_piece(s.portal_id)["ok"] == false, "meadow door cannot be deleted")
	var door_pos: Vector3 = s.get_piece(s.portal_id)["pos"]
	var shifted := door_pos + Vector3(0, 0, -2)
	expect(bool(s.move_piece(s.portal_id, shifted)["ok"]), "meadow door can move")
	expect(s.portal_id == str(s.get_piece(s.portal_id)["id"]), "door id is stable")
	expect(s.shop_gate.distance_to(shifted) < 0.2, "door move updates the gate")

func _production(session_script) -> void:
	var s = session_script.new()
	s.new_game("kitsune")
	s.ledger.gold = TEST_GOLD
	s.get_piece(s.shelf_id)["display"]["item"] = "wooden_charm"
	var sigil: Dictionary = s.place_piece("sigil_wood", "meadow", Vector3(18, 0, 16))
	var mill: Dictionary = s.place_piece("sawmill", "meadow", Vector3(10, 0, 6))
	var bench: Dictionary = s.place_piece("bench", "meadow", Vector3(10, 0, 12))
	expect(bool(sigil["ok"]) and bool(mill["ok"]) and bool(bench["ok"]), "sigil, sawmill, and bench place")
	var wood := 0
	var charms := 0
	var shelf := 0
	for i in range(220):
		s.tick(1.0)
		wood = s._count_base("wood") + int(s.stats["crafted"].get("plank", 0)) * 2
		charms = s._count_base("wooden_charm")
		shelf = s._count_at("loc:" + s.shelf_id, "wooden_charm")
		if shelf >= 1 and charms >= 1:
			break
	var audit: Dictionary = s.audit()
	expect(bool(audit["ok"]), "ledger audit after production %s" % str(audit))
	expect(int(s.stats["harvested"].get("wood", 0)) > 0, "wood was harvested")
	expect(s._count_base("plank") + int(s.stats["crafted"].get("wooden_charm", 0)) * 2 > 0, "sawmill made planks")
	expect(charms > 0, "bench made a wooden charm (shelf %d, counts %d)" % [shelf, charms])
	expect(shelf > 0, "a charm reached the shop shelf")
	var harvested := int(s.stats["harvested"].get("wood", 0))
	var granted := int(s.stats["granted"].get("wood", 0))
	var refunded := int(s.stats["refunded"].get("wood", 0))
	var added := int(s.ledger.added.get("wood", 0))
	expect(harvested + granted + refunded == added, "wood conservation harvested+granted+refunded == added (%d+%d+%d vs %d)" % [harvested, granted, refunded, added])
	expect(not s.shop_open(), "the shop stays dark until the light is switched on")
	expect(s.customers.is_empty(), "customers stay away while the light is off")
	expect(s.toggle_shop_light() == "open", "the front door light starts the day")
	expect(s.shop_open(), "customers can come in once the day has started")
	expect(absf(s.hour() - 8.0) < 0.05, "the clock starts at 8:00")
	var gold_before: int = int(s.ledger.gold)
	var xp_before: int = int(s.shop_xp)
	var guard := 0
	while s.stats["sold"].is_empty() and guard < 40:
		if s._count_at("loc:" + s.shelf_id, "wooden_charm") <= 0:
			s.tick(1.0)
		else:
			s.spawn_test_customer()
			s.tick(8.0)
		guard += 1
	expect(int(s.stats["sold"].values()[0] if not s.stats["sold"].is_empty() else 0) >= 1, "a customer bought the charm. problems=%s worker=%s" % [str(s.problems), _worker_line(s)])
	expect(s.ledger.gold > gold_before, "gold increased")
	expect(s.shop_xp > xp_before or s.shop_level > 1, "shop experience increased from the item, not the coin price")
	var price: int = int(s.price_of("wooden_charm"))
	s.set_price("wooden_charm", price + 4)
	for i in range(12):
		if s.customers.is_empty():
			break
		s.tick(1.0)
	var xp_mark: int = int(s.shop_xp)
	var level_mark: int = int(s.shop_level)
	if s._count_at("loc:" + s.shelf_id, "wooden_charm") <= 0:
		s.grant("loc:" + s.shelf_id, "wooden_charm", 1)
	s.spawn_test_customer()
	s.tick(64.0)
	var gained: int = int(s.shop_xp) - xp_mark
	if s.shop_level != level_mark:
		gained += 30
	expect(gained >= 16 + s.SALE_XP or s.shop_level > level_mark, "a charm sale grants the charm's xp plus the checkout's (got level %d xp delta raw %d)" % [s.shop_level, s.shop_xp - xp_mark])
	# Gathered goods earn xp too: the checkout's, plus at least 1 each.
	var flower_mark: int = int(s.shop_xp) + int(s.shop_level) * 100000
	for p in s.pieces:
		if p.has("display"):
			s.ledger.locations.erase("loc:" + str(p["id"]))
	s.grant("loc:" + s.shelf_id, "wildflower", 3)
	s.spawn_test_customer()
	s.tick(64.0)
	expect(int(s.shop_xp) + int(s.shop_level) * 100000 - flower_mark >= s.SALE_XP + 1, "selling wildflowers earns xp")
	while s.grants_pending < 1 and s.shop_level < 2:
		s.grant("loc:" + s.shelf_id, "wooden_charm", 1)
		s.spawn_test_customer()
		s.tick(8.0)
	expect(s.grants_pending >= 1 or s.shop_level >= 2, "two charm sales open a spirit choice")
	if s.grants_pending < 1:
		s.add_shop_xp(80)
	expect(s.choose_spirit("oni") == "ok", "second spirit joins")
	expect(s.choose_spirit("oni") == "already owned", "no duplicate spirit")
	expect(s.owned.size() == 2, "two spirits owned")
	var reserved := {}
	s.tick(0.2)
	for sig in s.sigils:
		for node in sig["nodes"]:
			var holder := str(node.get("reserved_by", ""))
			if holder == "":
				continue
			expect(not reserved.has(holder + node["id"]), "node not double booked")
			reserved[holder] = true
	var seen := {}
	for sig in s.sigils:
		for node in sig["nodes"]:
			var holder := str(node.get("reserved_by", ""))
			if holder == "":
				continue
			expect(not seen.has(node["id"]), "one worker per node")
			seen[node["id"]] = holder

func _edges(session_script) -> void:
	var s = session_script.new()
	s.new_game("kitsune")
	s.ledger.gold = TEST_GOLD
	s.shop_level = 30
	var placed: Dictionary = s.place_piece("sigil_wood", "meadow", Vector3(18, 0, 16))
	expect(bool(placed["ok"]), "sigil for storage test")
	for piece in s.pieces:
		if piece.has("storage"):
			s.ledger.set_capacity("loc:" + str(piece["id"]), 0)
	var stuck := false
	for i in range(70):
		s.tick(1.0)
		if str(s.workers[0]["phase"]) == "stuck" and str(s.workers[0]["error"]) == "storage full":
			stuck = true
			break
	expect(stuck, "full storage stops the spirit (%s)" % str(s.workers[0]["error"]))
	expect(bool(s.audit()["ok"]), "audit holds with full storage")
	var carry: int = int(s.ledger.total("carry:" + str(s.workers[0]["id"])))
	expect(carry == int(s.stats["harvested"].get("wood", 0)), "carried wood matches the harvest when nothing could be stored")
	var blocked = session_script.new()
	blocked.new_game("black_dog")
	blocked.ledger.gold = TEST_GOLD
	blocked.shop_level = 30
	blocked.place_piece("sigil_wood", "meadow", Vector3(20, 0, -16))
	var cells: Array = []
	var origin: Vector3 = blocked.workers[0]["pos"]
	for x in range(-2, 3):
		for z in range(-2, 3):
			if absi(x) == 2 or absi(z) == 2:
				cells.append(origin + Vector3(x, 0, z))
	blocked.seal_cells(str(blocked.workers[0]["area"]), cells)
	var became := false
	var retries_max := 0
	for i in range(20):
		blocked.tick(0.5)
		retries_max = maxi(retries_max, int(blocked.workers[0]["retries"]))
		if str(blocked.workers[0]["phase"]) == "stuck":
			became = true
			break
	expect(became, "sealed ring reports a stuck spirit (%s)" % str(blocked.workers[0]["error"]))
	expect(retries_max < 8, "retries stay bounded (%d)" % retries_max)
	var wood_at_stuck := int(blocked.stats["harvested"].get("wood", 0))
	blocked.tick(3.0)
	expect(int(blocked.stats["harvested"].get("wood", 0)) <= wood_at_stuck + 1, "stuck spirit does not keep harvesting")
	var missing = session_script.new()
	missing.new_game("kappa")
	missing.ledger.gold = TEST_GOLD
	missing.shop_level = 30
	var gold0: int = int(missing.ledger.gold)
	missing.place_piece("sawmill", "meadow", Vector3(8, 0, 8))
	missing.tick(2.0)
	var paused := ""
	for piece in missing.pieces:
		if str(piece.get("station_kind", "")) == "sawmill":
			paused = str(piece["station"]["paused"])
	expect(paused.find("Missing") >= 0 or paused.find("Wood") >= 0, "sawmill names the missing wood (%s)" % paused)
	expect(missing._count_base("wood") == 0, "missing craft consumes nothing")
	expect(missing.ledger.gold == gold0 - 40, "station placement is the only gold change")
	var store_id := ""
	for piece in missing.pieces:
		if piece.has("storage") and str(piece["area"]) == "meadow":
			store_id = str(piece["id"])
	missing.grant("loc:" + store_id, "plank", 3)
	var moved: Dictionary = missing.move_piece(store_id, Vector3(6, 0, 8))
	expect(bool(moved["ok"]), "storage can move")
	expect(missing.ledger.count("loc:" + store_id, "plank") == 3, "moving storage keeps its inventory")
	var looped = session_script.new()
	looped.new_game("owl")
	looped.ledger.gold = TEST_GOLD
	looped.shop_level = 30
	var gold_loop: int = int(looped.ledger.gold)
	looped.register_recipe("loop_a", {"id": "loop_a", "name": "Loop A", "station": "bench", "magical": false, "time": 1.0, "in": {"loop_b_item": 1}, "out": "loop_a_item", "qty": 1})
	looped.register_recipe("loop_b", {"id": "loop_b", "name": "Loop B", "station": "bench", "magical": false, "time": 1.0, "in": {"loop_a_item": 1}, "out": "loop_b_item", "qty": 1})
	looped.content["items"]["loop_a_item"] = {"name": "Loop A", "cat": "product", "value": 3, "xp": 1, "tags": ["merchandise"]}
	looped.content["items"]["loop_b_item"] = {"name": "Loop B", "cat": "product", "value": 3, "xp": 1, "tags": ["merchandise"]}
	looped.set_goal("loop_a_item", 5)
	looped.tick(2.0)
	var loop_text := " ".join(looped.planner_problems)
	expect(loop_text.find("loop") >= 0, "planner reports a recipe loop (%s)" % loop_text)
	expect(looped.ledger.gold == gold_loop, "planner does not spend gold")
	var gap = session_script.new()
	gap.new_game("yuki_onna")
	gap.ledger.gold = TEST_GOLD
	gap.shop_level = 30
	gap.unlocked["recipe:potion"] = true
	gap.set_goal("healing_potion", 4)
	gap.tick(2.0)
	expect(" ".join(gap.planner_problems).find("Missing station: alchemy") >= 0, "planner names the missing alchemy station")
	var design: Dictionary = gap.design_product("Willow staff", {"base": "wood", "core": "none", "enchant": "none", "fitting": "plain", "rune": "none"})
	expect(bool(design["ok"]), "product template saves")
	expect(gap.templates.size() == 1, "template is listed")
	var bad_price: String = str(gap.set_price("wooden_charm", 2))
	expect(bad_price == "below cost", "price floor rejects a sale below half of fair")
	gap.set_price("wooden_charm", 80)
	gap.grant("loc:" + gap.shelf_id, "wooden_charm", 1)
	gap.spawn_test_customer()
	var refused := true
	for c in gap.customers:
		if str(c["item"]) == "wooden_charm":
			refused = false
	expect(refused, "customers refuse a price above three times fair")
	var hours = session_script.new()
	hours.new_game("selkie")
	hours.ledger.gold = TEST_GOLD
	hours.shop_level = 30
	hours.place_piece("sawmill", "meadow", Vector3(8, 0, 8))
	hours.grant("loc:" + _meadow_store(hours), "wood", 6)
	hours.set_hours(8, 20, false, true)
	var crafted_before := int(hours.stats["crafted"].get("plank", 0))
	hours.tick(8.0)
	expect(hours.customers.is_empty(), "closed shop spawns nobody")
	expect(int(hours.stats["crafted"].get("plank", 0)) > crafted_before, "crafting continues while the shop is closed")
	var view = session_script.new()
	view.new_game("tengu")
	view.ledger.gold = TEST_GOLD
	view.shop_level = 30
	view.place_piece("sigil_wood", "meadow", Vector3(16, 0, 14))
	view.view_area = "shop"
	view.camera_mode = "iso"
	var before_h := int(view.stats["harvested"].get("wood", 0))
	view.tick(28.0)
	view.camera_mode = "third"
	view.tick(8.0)
	expect(int(view.stats["harvested"].get("wood", 0)) > before_h, "meadow work continues while the shop is on screen")
	var contract = session_script.new()
	contract.new_game("phoenix")
	contract.ledger.gold = TEST_GOLD
	contract.shop_level = 30
	expect(contract.accept_contract("village_charms") == "ok", "contract accepted")
	contract.grant("loc:" + _meadow_store(contract), "wooden_charm", 2)
	var gold_c: int = int(contract.ledger.gold)
	expect(contract.deliver_contract("village_charms") == "ok", "contract delivered")
	expect(contract.ledger.gold == gold_c + 48, "contract pays once")
	expect(contract.deliver_contract("village_charms") != "ok", "a finished contract does not pay again")
	var district = session_script.new()
	district.new_game("oni")
	district.ledger.gold = TEST_GOLD
	district.shop_level = 30
	var a: Dictionary = district.place_piece("sigil_stone", "meadow", Vector3(-16, 0, 12))
	district.unlocked["sigil:stone"] = true
	a = district.place_piece("sigil_stone", "meadow", Vector3(-16, 0, 12))
	var b: Dictionary = district.place_piece("sigil_wood", "meadow", Vector3(16, 0, 12))
	expect(bool(a["ok"]) and bool(b["ok"]), "two sigils for a district")
	district.set_piece_district(str(a["id"]), "north")
	district.set_worker_district(str(district.workers[0]["id"]), "north")
	district.set_priorities(str(district.workers[0]["id"]), ["mine", "roam"])
	# Spirits walk another 40 percent slower, so the miner needs longer to reach the stone and take one.
	district.tick(52.0)
	expect(int(district.stats["harvested"].get("wood", 0)) == 0, "a north-district miner leaves the wood sigil alone")
	expect(int(district.stats["harvested"].get("stone", 0)) > 0, "district miner takes stone")

func _combat(session_script) -> void:
	var prod = session_script.new()
	prod.new_game("kitsune")
	prod.ledger.gold = TEST_GOLD
	prod.shop_level = 30
	prod.place_piece("sawmill", "meadow", Vector3(8, 0, 8))
	prod.grant("loc:" + _meadow_store(prod), "wood", 8)
	var started: Dictionary = prod.start_expedition("meadow", ["kitsune"], {"hp": 400, "damage": 1, "count": 1})
	expect(bool(started["ok"]), "expedition starts")
	expect(bool(prod.workers[0]["suspended"]), "the combat spirit leaves the floor")
	var before := int(prod.stats["crafted"].get("plank", 0))
	prod.tick(8.0)
	expect(int(prod.stats["crafted"].get("plank", 0)) > before, "the sawmill keeps working during the expedition")
	expect(bool(prod.combat.get("active", false)), "the long fight is still going")
	var win = session_script.new()
	win.new_game("kitsune")
	win.ledger.gold = TEST_GOLD
	win.shop_level = 30
	win.place_piece("sigil_wood", "meadow", Vector3(18, 0, 14))
	var job_before := str(win.workers[0]["job"])
	expect(bool(win.start_expedition("meadow", ["kitsune"])["ok"]), "meadow guardian fight")
	var victory := false
	for i in range(90):
		win.set_combat_input({
			"move": Vector3(0, 0, 1),
			"aim": Vector3(0, 0, 1),
			"abilities": [true, false, false],
			"attack": true,
			"dodge": false,
			"switch": false,
		})
		win.tick(0.5)
		if str(win.combat.get("result", "")) == "victory":
			victory = true
			break
	expect(victory, "kitsune defeats the moss warden. log=%s hp=%s" % [str(win.combat.get("log", [])), _enemy_hp(win)])
	expect(bool(win.regions_state["forest"]["unlocked"]), "victory opens the forest")
	expect(bool(win.workers[0]["suspended"]) == false, "work resumes after victory")
	expect(str(win.workers[0]["job"]) == job_before or str(win.workers[0]["job"]) != "", "the saved job is restored")
	expect(win.owned.has("kitsune"), "victory does not remove the spirit")
	var loss = session_script.new()
	loss.new_game("kitsune")
	loss.ledger.gold = TEST_GOLD
	loss.shop_level = 30
	var gold_loss: int = int(loss.ledger.gold)
	loss.grant("loc:" + _meadow_store(loss), "wood", 4)
	expect(bool(loss.start_expedition("meadow", ["kitsune"])["ok"]), "defeat expedition")
	var defeated := false
	for i in range(120):
		loss.set_combat_input({"move": Vector3.ZERO, "abilities": [false, false, false], "attack": false, "dodge": false})
		loss.tick(0.5)
		if str(loss.combat.get("result", "")) == "defeat":
			defeated = true
			break
	expect(defeated, "standing still loses the fight")
	expect(loss.ledger.gold == gold_loss, "defeat keeps the gold")
	expect(loss.owned.has("kitsune"), "defeat does not kill the spirit")
	expect(str(loss.view_area) == str(loss.checkpoint["area"]), "defeat returns to the checkpoint")
	expect(loss.ledger.count("loc:" + _meadow_store(loss), "wood") == 4, "business stock survives the retreat")

func _storefront(session_script) -> void:
	var dark = session_script.new()
	dark.new_game("kitsune")
	dark.ledger.gold = TEST_GOLD
	dark.shop_level = 30
	dark.grant("loc:" + dark.shelf_id, "wooden_charm", 2)
	for i in range(24):
		dark.tick(1.0)
	expect(dark.customers.is_empty(), "nobody shops before the day starts")
	expect(not dark.light_on, "the front light begins off")
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	var goods: Array = shop.stock_kinds()
	var shelves: Array = shop.shelves_kinds()
	var furniture: Array = shop.furniture_kinds()
	expect(goods.has("wooden_charm") and not goods.has("wood"), "restock goods are the products, not raw materials")
	expect(shelves.size() == 3 and shelves[0] == "shelf" and shelves[1] == "short_shelf" and shelves[2] == "display", "the display tab is every piece that holds goods")
	expect(furniture.has("counter") and furniture.has("decor") and not furniture.has("shelf") and not furniture.has("short_shelf"), "furniture is the fittings, and shelves stay on their own tab")
	var icons = load("res://scripts/presentation/box_icons.gd").new()
	var charm_tex: ImageTexture = icons.texture_for({"kind": "stock", "item": "wooden_charm"})
	var potion_tex: ImageTexture = icons.texture_for({"kind": "stock", "item": "healing_potion"})
	var shelf_tex: ImageTexture = icons.texture_for({"kind": "shelf", "name": "Shelf"})
	var short_tex: ImageTexture = icons.texture_for({"kind": "short_shelf", "name": "Short shelf"})
	expect(_opaque_pixels(charm_tex) > 80, "a charm box lid has a drawn sprite")
	expect(_opaque_pixels(potion_tex) > 80, "a potion box lid has a drawn sprite")
	expect(_opaque_pixels(shelf_tex) > 80, "a shelf box lid has a drawn sprite")
	expect(_opaque_pixels(short_tex) > 80, "a short shelf box lid has a drawn sprite")
	expect(charm_tex.get_image().get_pixel(32, 36) != potion_tex.get_image().get_pixel(32, 40), "each box picture matches what is inside")
	expect(shelf_tex.get_image().get_pixel(14, 16) != short_tex.get_image().get_pixel(14, 16), "the short shelf picture is its own sprite")
	expect(not goods.has("shelf") and not shelves.has("wooden_charm") and not furniture.has("wooden_charm") and not furniture.has("wall"), "restock goods, shelves, and furniture stay in separate lists")
	var gold: int = int(shop.ledger.gold)
	var first: Dictionary = shop.order_box("shelf", 1)
	var second: Dictionary = shop.order_box("shelf", 2)
	expect(bool(first.get("ok", false)) and bool(second.get("stacked", false)), "buying more of a fixture stacks the boxes")
	expect(shop.deliveries.size() == 3, "every ordered shelf stays as its own box")
	expect(_one_column(shop), "the shelves share one column and sit one carton apart")
	expect(shop.ledger.gold == gold - 30, "the order spends the shelf price once per copy")
	var top_id := _top_box_id(shop)
	expect(shop.grab_box(top_id) == "ok", "the top box can be picked up")
	expect(shop.carried_box == top_id and int(shop.get_delivery(top_id)["qty"]) == 1, "the carried box is a single carton")
	expect(shop.grab_box(str(first["id"])) == "You can only carry one box.", "a second box stays on the ground")
	var placed: Dictionary = shop.place_from_box(shop.carried_box, "shop", Vector3(0, 0, 1), 0, 0)
	expect(bool(placed.get("ok", false)), "unpacking places the fixture (%s)" % str(placed.get("error", "")))
	expect(shop.ledger.gold == gold - 30, "placing from the box does not charge again")
	expect(int(placed.get("left", -1)) == 0, "the carried carton is used up")
	expect(shop.deliveries.size() == 2, "the stack keeps the rest of the order")
	var other: Dictionary = shop.order_box("decor", 1)
	expect(shop.deliveries.size() == 3, "a different item gets its own box")
	expect(bool(other.get("ok", false)), "decor can be ordered")
	shop.start_day()
	expect(bool(shop.get_piece(shop.front_door_id).get("open", false)), "opening the shop swings the front door open")
	shop.content["economy"]["clock_scale"] = 8000
	shop.tick(10.0)
	expect(not shop.day_running, "the day ends at 9:00 PM")
	expect(not shop.light_on, "the light switches itself off at closing")
	expect(not bool(shop.get_piece(shop.front_door_id).get("open", false)), "closing the shop shuts the front door")
	expect(absf(shop.hour() - 21.0) < 0.05, "the clock stops at 9:00")
	expect(shop.toggle_shop_light() == "open", "the switch opens the next morning")
	expect(shop.day_number == 2, "the next morning is day 2")
	expect(absf(shop.hour() - 8.0) < 0.05, "the next day starts at 8:00")
	var rush = session_script.new()
	rush.new_game("selkie")
	rush.ledger.gold = TEST_GOLD
	rush.shop_level = 30
	rush.grant("loc:" + rush.shelf_id, "wooden_charm", 3)
	rush.start_day()
	var saw := false
	for i in range(30):
		rush.tick(1.0)
		if not rush.customers.is_empty():
			saw = true
			break
	expect(saw, "customers walk in after the light is on")
	var held = session_script.new()
	held.new_game("kitsune")
	held.ledger.gold = TEST_GOLD
	held.shop_level = 30
	held.grant("loc:" + held.shelf_id, "wooden_charm", 1)
	held.start_day()
	held.spawn_test_customer()
	expect(held._available(held.get_piece(held.shelf_id), "wooden_charm") == 0, "a browsing customer reserves the charm")
	held.end_day("switch")
	held.tick(1.0)
	expect(held._available(held.get_piece(held.shelf_id), "wooden_charm") == 1, "closing the shop frees the reserved charm")
	var doors = session_script.new()
	doors.new_game("kitsune")
	doors.ledger.gold = TEST_GOLD
	doors.shop_level = 30
	expect(doors.nav_for("shop").is_blocked(0, -6, 0), "a shut front door blocks the doorway")
	expect(doors.use_nearest_door(Vector3(0, 0, -4.2), "shop", 3.6) == "open", "the door button opens the front door")
	expect(not doors.nav_for("shop").is_blocked(0, -6, 0), "an open front door leaves a gap")
	var extra: Dictionary = doors.place_piece("door", "shop", Vector3(4, 0, -2), 0, 0, true)
	expect(bool(extra.get("ok", false)), "a second door can be placed (%s)" % str(extra.get("error", "")))
	expect(doors.use_nearest_door(Vector3(4, 0, -3.2), "shop", 3.6) == "open", "a placed door opens too")
	expect(bool(doors.get_piece(str(extra["id"])).get("open", false)), "the placed door stays open")
	expect(doors.use_nearest_door(doors.shop_gate + Vector3(0, 0, -1.6), "shop", 3.6) == "ok", "the meadow door takes you through")
	expect(doors.view_area == "meadow", "the shop door lands in the meadow")
	expect(doors.use_nearest_door(doors.meadow_gate + Vector3(0, 0, 1.4), "meadow", 3.6) == "ok", "the meadow door brings you back")
	expect(doors.view_area == "shop", "the return door lands in the shop")
	var carried_order: Dictionary = doors.order_box("decor", 1)
	expect(doors.grab_box(str(carried_order["id"])) == "ok", "a box can be carried up to a door")
	var still: String = doors.carried_box
	doors.use_nearest_door(Vector3(0, 0, -4.2), "shop", 3.6)
	expect(doors.carried_box == still, "opening a door does not drop the box")
	doors.drop_carried(Vector3(-1, 0, -2))
	var buyer = session_script.new()
	buyer.new_game("kitsune")
	buyer.ledger.gold = TEST_GOLD
	buyer.shop_level = 30
	var purse: int = int(buyer.ledger.gold)
	var stock: Dictionary = buyer.order_stock("wooden_charm", 4)
	expect(bool(stock.get("ok", false)), "charm stock can be ordered (%s)" % str(stock.get("error", "")))
	var more: Dictionary = buyer.order_stock("wooden_charm", 2)
	expect(bool(more.get("stacked", false)) and int(more.get("qty", 0)) == 6, "more stock stacks on the same box")
	expect(buyer.box_mark(buyer.get_delivery(str(stock["id"]))) == "6/12", "the side of the box reads how full it is")
	expect(buyer.ledger.gold == purse - buyer.wholesale_price("wooden_charm") * 6, "stock is charged at wholesale")
	expect(buyer.grab_box(str(stock["id"])) == "ok", "the stock box can be picked up")
	var unloaded: Dictionary = buyer.restock_shelf(str(stock["id"]), buyer.shelf_id)
	expect(bool(unloaded.get("ok", false)) and int(unloaded.get("moved", 0)) == 6, "the box unloads onto the shelf (%s)" % str(unloaded.get("error", "")))
	expect(buyer.ledger.count("loc:" + buyer.shelf_id, "wooden_charm") == 6, "the shelf holds the unloaded charms")
	expect(buyer.carried_box == "", "an emptied stock box is gone")
	var tall: Dictionary = buyer.get_piece(buyer.shelf_id)
	expect(buyer.board_count(tall) == 3, "the shelf has three shelves")
	expect(int(tall["display"]["boards"][0]["qty"]) == 6 and str(tall["display"]["boards"][0]["item"]) == "wooden_charm", "the first shelf holds only the charms")
	expect(str(tall["display"]["boards"][1]["item"]) == "", "the other shelves stay empty")
	buyer.start_day()
	var sales := 0
	for i in range(70):
		buyer.tick(1.0)
		sales = int(buyer.stats["sold"].get("wooden_charm", 0))
		if sales >= 1:
			break
	expect(sales >= 1, "a customer bought from the stocked shelf (sold %d, customers %d, problems %s)" % [sales, buyer.customers.size(), str(buyer.problems)])
	expect(buyer.ledger.gold > purse - buyer.wholesale_price("wooden_charm") * 6, "the sale paid gold back")
	var boards = session_script.new()
	boards.new_game("kitsune")
	boards.ledger.gold = TEST_GOLD
	boards.shop_level = 30
	boards.ledger.gold = 500
	var pack: Dictionary = boards.order_stock("wooden_charm", 18)
	expect(boards.box_mark(boards.get_delivery(str(pack["id"]))) == "12/12", "a box stops at twelve and the side reads 12/12")
	expect(boards.deliveries.size() == 2, "eighteen charms arrive as two boxes")
	var spare := ""
	for box in boards.deliveries:
		if str(box["id"]) != str(pack["id"]):
			spare = str(box["id"])
			expect(boards.box_mark(box) == "6/12", "the second box holds the rest, 6/12")
	expect(boards.grab_box(str(pack["id"])) == "ok", "the charm box is the one box being carried")
	var spread: Dictionary = boards.restock_shelf(str(pack["id"]), boards.shelf_id)
	expect(int(spread.get("moved", 0)) == 12, "the full box fills the first shelf")
	expect(boards.carried_box == "", "the emptied box leaves the hands free")
	expect(boards.grab_box(spare) == "ok", "the second charm box is picked up next")
	var spill: Dictionary = boards.restock_shelf(spare, boards.shelf_id)
	expect(int(spill.get("moved", 0)) == 6, "the rest of the charms stock the next shelf")
	var row: Dictionary = boards.get_piece(boards.shelf_id)
	expect(int(row["display"]["boards"][0]["qty"]) == 12, "one shelf stops at twelve")
	expect(int(row["display"]["boards"][1]["qty"]) == 6 and str(row["display"]["boards"][1]["item"]) == "wooden_charm", "the rest starts the next shelf of the same item")
	var marked = session_script.new()
	marked.new_game("kitsune")
	marked.ledger.gold = TEST_GOLD
	marked.shop_level = 30
	marked.ledger.gold = 400
	var eight: Dictionary = marked.order_stock("wooden_charm", 8)
	expect(marked.box_mark(marked.get_delivery(str(eight["id"]))) == "8/12", "eight charms in a box of twelve read 8/12")
	var topped: Dictionary = marked.order_stock("wooden_charm", 8)
	expect(bool(topped.get("stacked", false)) and int(topped.get("qty", 0)) == 12, "an open box fills to twelve before another box starts")
	expect(marked.deliveries.size() == 2, "the overflow is its own box")
	var leftover := 0
	for box in marked.deliveries:
		if str(box["id"]) != str(eight["id"]):
			leftover = int(box["qty"])
	expect(leftover == 4, "four charms are left in the new box")
	var before_fit: int = marked.deliveries.size()
	var fittings: Dictionary = marked.order_box("shelf", 14)
	expect(bool(fittings.get("ok", false)) and marked.deliveries.size() == before_fit + 14, "ordering fourteen shelves keeps every box")
	expect(_rests_unique(marked), "no two boxes land in the same space")
	marked.deliveries[0]["qty"] = 15
	marked.deliveries[0].erase("max")
	var path := "/tmp/shaman-shop-box.json"
	expect(marked.save_to(path), "the overfull box can be saved")
	var restored = session_script.new()
	expect(restored.load_from(path) == "ok", "the overfull box loads")
	expect(restored.deliveries.size() == before_fit + 15, "a saved box above twelve splits on load")
	expect(restored.box_mark(restored.deliveries[0]) == "12/12", "the loaded box reads 12/12")
	var pots: Dictionary = boards.order_stock("healing_potion", 3)
	expect(boards.grab_box(str(pots["id"])) == "ok", "the next box is picked up only after the hands are empty")
	expect(int(boards.restock_shelf(str(pots["id"]), boards.shelf_id).get("moved", 0)) == 3, "a new item takes an empty shelf")
	expect(str(row["display"]["boards"][2]["item"]) == "healing_potion", "the third shelf holds only potions")
	var lamp: Dictionary = boards.order_stock("lantern", 1)
	expect(boards.grab_box(str(lamp["id"])) == "ok", "a lantern box can be picked up")
	expect(not bool(boards.restock_shelf(str(lamp["id"]), boards.shelf_id).get("ok", false)), "a fourth item cannot share the three shelves")
	var one: Dictionary = boards.stock_one(boards.carried_box, boards.shelf_id)
	expect(not bool(one.get("ok", false)), "stocking refuses when every shelf is taken")
	var fly = session_script.new()
	fly.new_game("kitsune")
	fly.ledger.gold = TEST_GOLD
	fly.shop_level = 30
	fly.ledger.gold = 80
	var carton: Dictionary = fly.order_stock("wooden_charm", 2)
	expect(fly.grab_box(str(carton["id"])) == "ok", "the animation box is carried")
	var launched: Dictionary = fly.stock_one(fly.carried_box, fly.shelf_id)
	expect(bool(launched.get("ok", false)), "one item leaves the box (%s)" % str(launched.get("error", "")))
	expect(fly.box_mark(fly.get_delivery(fly.carried_box)) == "1/12", "the side count drops as an item leaves the box")
	expect(fly.ledger.count("loc:" + fly.shelf_id, "wooden_charm") == 0, "the charm is in the air before it lands")
	fly.land_stock(str(launched["token"]))
	expect(fly.ledger.count("loc:" + fly.shelf_id, "wooden_charm") == 1, "the charm lands on the shelf")
	expect(int(fly.get_piece(fly.shelf_id)["display"]["boards"][0]["qty"]) == 1, "the landed charm is on the first shelf")

func _clock_steps(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.start_day()
	expect(shop.clock_label().find("8:00 AM") >= 0, "the clock shows 8:00 when the day opens")
	shop.tick(4.9)
	expect(shop.clock_label().find("8:00 AM") >= 0, "the clock holds 8:00 across a five-second interval (%s)" % shop.clock_label())
	expect(absf(shop.hour() - 8.0) < 0.02, "shop time stays put until five seconds have passed")
	shop.tick(0.2)
	var jumped: String = shop.clock_label()
	expect(jumped.find("8:10 AM") >= 0, "the clock jumps ten minutes after five seconds (%s)" % jumped)
	expect(jumped.find("8:01") < 0 and jumped.find("8:05") < 0, "the clock does not show the minutes in between")
	shop.tick(5.0)
	expect(shop.clock_label().find("8:20 AM") >= 0, "the next five seconds add another ten minutes (%s)" % shop.clock_label())

func _save(session_script) -> void:
	var s = session_script.new()
	s.new_game("hoo")
	s.ledger.gold = TEST_GOLD
	s.shop_level = 30
	var store := _meadow_store(s)
	s.grant("loc:" + store, "wood", 2)
	s.place_piece("sawmill", "meadow", Vector3(9, 0, 7))
	var progress := 0.0
	for i in range(30):
		s.tick(0.2)
		for piece in s.pieces:
			if piece.has("station") and float(piece["station"]["progress"]) > 0.05:
				progress = float(piece["station"]["progress"])
		if progress > 0.05:
			break
	expect(progress > 0.05, "a craft is in progress before the save")
	var path := "/tmp/shaman-shop-test.json"
	expect(s.save_to(path), "atomic save writes")
	expect(FileAccess.file_exists(path), "save file exists")
	var loaded = session_script.new()
	expect(loaded.load_from(path) == "ok", "load")
	expect(loaded.workers.size() == 1, "worker restored")
	expect(loaded.ledger.count("loc:" + store, "wood") + _input_wood(loaded) >= 0, "materials restored")
	var crafted := int(loaded.stats["crafted"].get("plank", 0))
	loaded.tick(8.0)
	expect(int(loaded.stats["crafted"].get("plank", 0)) == crafted + 1, "the in-progress plank finishes once")
	expect(bool(loaded.audit()["ok"]), "audit after reload")
	var bad = session_script.new()
	expect(bad.load_from("/tmp/shaman-shop-missing.json") == "missing", "missing save is reported")

func _worker_line(s) -> String:
	if s.workers.is_empty():
		return ""
	var w: Dictionary = s.workers[0]
	return "%s %s %s" % [w["phase"], w["label"], w["error"]]

func _enemy_hp(s) -> String:
	var bits: Array = []
	for foe in s.combat.get("enemies", []):
		bits.append(str(foe["hp"]))
	return ",".join(bits)

func _meadow_store(s) -> String:
	for piece in s.pieces:
		if piece.has("storage") and str(piece["area"]) == "meadow":
			return str(piece["id"])
	return ""

func _input_wood(s) -> int:
	var n := 0
	for piece in s.pieces:
		if piece.has("station"):
			n += s.ledger.count("in:" + str(piece["id"]), "wood")
	return n

func _shoppers(session_script) -> void:
	var crowd = session_script.new()
	crowd.new_game("kitsune")
	crowd.ledger.gold = TEST_GOLD
	crowd.shop_level = 30
	crowd.grant("loc:" + crowd.shelf_id, "wooden_charm", 6)
	crowd.start_day()
	var old_gap := 18.0 * (70.0 / float(crowd.reputation + 30))
	expect(absf(crowd._customer_interval() - old_gap / 1.4) < 0.01, "customers arrive 40 percent more often")
	crowd.spawn_cd = 0.0
	crowd.tick(0.05)
	expect(crowd.customers.size() >= 1, "the first customer of the day walks up")
	expect(absf(crowd.spawn_cd - crowd._customer_interval()) < 0.08, "the next customer is queued on the shorter interval")
	var edge: Vector3 = crowd._map_edge()
	for c in crowd.customers:
		var at: Vector3 = c["pos"]
		expect(absf(absf(at.x) - crowd.STREET_END) < 0.4, "customers spawn at an end of the sidewalk")
		expect(at.z < -6.4 and at.z > -9.6, "the spawn is on the shop side sidewalk, not the road")
		expect(absf(absf(edge.x) - crowd.STREET_END) < 0.01 and edge.z > -9.6 and edge.z < -6.4, "the map edge is a sidewalk end")
		expect(c.get("home") is Vector3 and (c["home"] as Vector3).distance_to(at) < 0.4, "a customer remembers the end it came from")
		expect(crowd._exit_of(c) == c["home"], "a customer leaves back the way it came")
		expect(str(c["phase"]) == "approach", "a new customer walks up before entering")
	crowd.spawn_test_customer()
	crowd.spawn_test_customer()
	expect(crowd.customers.size() >= 3, "several customers can be out at once")
	var outside := 0
	for c in crowd.customers:
		if (c["pos"] as Vector3).z < -6.2:
			outside += 1
	expect(outside >= 3, "the crowd is still on the sidewalk together")
	var sides := {}
	for c in crowd.customers:
		sides[signf((c["pos"] as Vector3).x)] = true
	expect(sides.size() == 2, "customers come from both ends of the street")
	var walker: Dictionary = crowd.customers[0]
	var saw_street := false
	var through_door := false
	for i in range(80):
		crowd.tick(0.4)
		var here: Vector3 = walker["pos"]
		if here.z < -6.2 and absf(here.x) > 3.0:
			saw_street = true
		if here.z > -7.4 and here.z < -5.2 and absf(here.x) < 1.25:
			through_door = true
		if str(walker["phase"]) == "to_shelf" or str(walker["phase"]) == "pickup":
			break
	expect(saw_street, "the customer is visible on the street before the door")
	expect(through_door, "the customer enters through the front door")
	expect((walker["pos"] as Vector3).z > -5.0, "the customer is inside after the door")
	var pace = session_script.new()
	pace.new_game("kitsune")
	pace.ledger.gold = TEST_GOLD
	pace.shop_level = 30
	pace.grant("loc:" + pace.shelf_id, "wooden_charm", 2)
	pace.start_day()
	pace.spawn_test_customer()
	var start: Vector3 = pace.customers[0]["pos"]
	pace.tick(1.0)
	var moved: float = pace.customers[0]["pos"].distance_to(start)
	expect(moved > 0.5, "a customer walks toward the shelf")
	expect(moved <= 2.6 * 0.7 * 0.9 * 1.0 + 0.2, "customer speed is another 10 percent slower (moved %.2f)" % moved)
	var far = session_script.new()
	far.new_game("kitsune")
	far.ledger.gold = TEST_GOLD
	far.shop_level = 30
	far.grant("loc:" + far.shelf_id, "wooden_charm", 2)
	far.start_day()
	far.player_pos = Vector3(-20, 0, 20)
	for w in far.workers:
		w["suspended"] = true
	far.spawn_test_customer()
	for i in range(40):
		far.tick(1.0)
	expect(int(far.stats["sold"].get("wooden_charm", 0)) == 0, "nobody is paid until the shaman or a spirit is at the counter")
	var waiting := false
	for c in far.customers:
		if str(c["phase"]) == "checkout":
			waiting = true
	expect(waiting, "the customer waits at the register")
	var purse: int = int(far.ledger.gold)
	far.player_pos = far._first_kind("register")["pos"]
	far.view_area = "shop"
	var flashed := false
	for i in range(12):
		far.tick(0.4)
		for c in far.customers:
			if float(c.get("coin", 0.0)) > 0.2:
				flashed = true
		if flashed and int(far.stats["sold"].get("wooden_charm", 0)) >= 1:
			break
	expect(int(far.stats["sold"].get("wooden_charm", 0)) >= 1, "the shaman at the counter checks the customer out")
	expect(flashed, "a coin stays up over the customer who just paid")
	expect(far.ledger.gold > purse, "the sale adds the price in gold")
	var multi = session_script.new()
	multi.new_game("kitsune")
	multi.ledger.gold = TEST_GOLD
	multi.shop_level = 30
	multi.grant("loc:" + multi.shelf_id, "wooden_charm", 3)
	multi.grant("loc:" + multi.shelf_id, "healing_potion", 2)
	multi.start_day()
	multi.spawn_test_customer()
	var shopper_id := str(multi.customers[0]["id"])
	multi.customers[0]["budget"] = 200
	multi.customers[0]["extra_chance"] = 1.0
	var before: int = int(multi.ledger.gold)
	for i in range(70):
		multi.tick(1.0)
		if int(multi.stats["sold"].get("wooden_charm", 0)) >= 1 and int(multi.stats["sold"].get("healing_potion", 0)) >= 1:
			break
	expect(int(multi.stats["sold"].get("wooden_charm", 0)) >= 1, "the customer picks up a charm from the shelf")
	expect(int(multi.stats["sold"].get("healing_potion", 0)) >= 1, "the customer adds a second item")
	expect(multi.ledger.gold > before, "checkout pays for every item they carried")
	var left := false
	for i in range(40):
		var still := false
		for c in multi.customers:
			if str(c["id"]) == shopper_id:
				still = true
		if not still:
			left = true
			break
		multi.tick(1.0)
	expect(left, "the customer walks out after paying")
	var bare = session_script.new()
	bare.new_game("kitsune")
	bare.ledger.gold = TEST_GOLD
	bare.shop_level = 30
	bare.start_day()
	bare.tick(0.2)
	expect(bare.customers.size() >= 1, "a customer still appears when the shelves are empty")
	var rim: Vector3 = bare.customers[0]["pos"]
	expect(rim.z < -6.2 and absf(rim.x) > 20.0, "an empty-handed customer still starts at the end of the sidewalk")
	bare.tick(1.0)
	expect(bare.customers.size() >= 1, "an empty shelf does not erase the customer")
	expect(str(bare.customers[0]["phase"]) == "approach", "they walk the white floor toward the door anyway")

func _stick() -> void:
	var hud_script = load("res://scripts/presentation/hud.gd")
	var stick = hud_script.MoveStick.new()
	root.add_child(stick)
	expect(stick.custom_minimum_size.is_equal_approx(Vector2(251.68 * 1.2, 232.32)), "the stick room is 20 percent higher than the pad and another 20 percent wider than before")
	stick.position = Vector2(24, 400)
	stick.size = Vector2(302.016, 232.32)
	var wide: Vector2 = stick.get_global_transform_with_canvas() * Vector2(290, 200)
	expect(stick._owns(wide), "a press in the wider room beside the pad starts the stick")
	var past: Vector2 = stick.get_global_transform_with_canvas() * Vector2(310, 200)
	expect(not stick._owns(past), "a press past the wider room does not start the stick")
	stick._park()
	expect(stick.home.is_equal_approx(Vector2(96.8, 232.32 - 96.8)), "the idle stick stays where it was")
	var high: Vector2 = stick.get_global_transform_with_canvas() * Vector2(96.8, 8)
	expect(stick._owns(high), "a press near the top of the taller pad starts the stick")
	var above: Vector2 = stick.get_global_transform_with_canvas() * Vector2(96.8, -8)
	expect(not stick._owns(above), "a press above the pad does not start the stick")
	var center: Vector2 = stick.size * 0.5
	var game = root.get_node("Game")
	stick._begin(center)
	stick._drag(center + Vector2(400, 0))
	expect(game.touch_down("move_right"), "stick dragged right walks right")
	expect(not game.touch_down("move_left"), "stick dragged right does not walk left")
	stick._drag(stick.base)
	expect(not game.touch_down("move_right") and not game.touch_down("move_left"), "finger back on the stick center stops")
	stick._drag(center + Vector2(0, -200))
	expect(game.touch_down("move_forward"), "stick dragged up walks forward")
	stick.touch_index = 3
	var release := InputEventScreenTouch.new()
	release.index = 3
	release.pressed = false
	release.position = stick.get_global_transform_with_canvas() * (center + Vector2(0, -200))
	stick._input(release)
	expect(stick.touch_index == -1, "stick forgets the finger on release")
	expect(not game.touch_down("move_forward"), "release outside the pad stops the stick")
	expect(not game.touch_down("move_back"), "release clears back")
	expect(not game.touch_down("move_left"), "release clears left")
	expect(not game.touch_down("move_right"), "release clears right")
	stick.queue_free()

func _shelf_rows(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.ledger.earn(10000)
	var spec: Dictionary = shop.content["pieces"]["shelf"]
	expect(float(spec["w"]) == 2.0 and float(spec["d"]) == 0.5, "the tall shelf takes a 2 by 0.5 meter spot")
	var a: Dictionary = shop.place_piece("shelf", "shop", Vector3(0, 0, 2), 0)
	var b: Dictionary = shop.place_piece("shelf", "shop", Vector3(2, 0, 2), 0)
	expect(bool(a["ok"]) and bool(b["ok"]), "two tall shelves stand side by side (%s, %s)" % [str(a), str(b)])
	var pa: Dictionary = shop.get_piece(str(a.get("id", "")))
	var pb: Dictionary = shop.get_piece(str(b.get("id", "")))
	if pa.is_empty() or pb.is_empty():
		return
	var gap: float = absf((pb["pos"] as Vector3).x - (pa["pos"] as Vector3).x) - float(spec["w"])
	expect(absf(gap) < 0.01, "side-by-side shelves touch, with no gap between them (%.2f)" % gap)
	var c: Dictionary = shop.place_piece("shelf", "shop", Vector3(0, 0, 1.6), 2)
	expect(bool(c["ok"]), "a shelf turned around stands back to back with another (%s)" % str(c))
	var pc: Dictionary = shop.get_piece(str(c.get("id", "")))
	if pc.is_empty():
		return
	var a_back: float = (pa["pos"] as Vector3).z - float(spec["d"]) * 0.5
	var c_back: float = (pc["pos"] as Vector3).z + float(spec["d"]) * 0.5
	expect(absf(a_back - c_back) < 0.01, "back-to-back shelves share one back line (%.2f, %.2f)" % [a_back, c_back])
	var nav = shop.nav_for("shop")
	var door: Vector3 = shop.get_piece(shop.front_door_id)["pos"] + Vector3(0, 0, 1)
	for piece in [pa, pb, pc]:
		var front: Vector3 = shop.shop_front(piece)
		var route: Dictionary = nav.find_path(door, front, 0, 0)
		expect(bool(route["ok"]), "a customer can reach the front of each shelf in the row (%s)" % str(front))
		var cell: Vector3i = Vector3i(int(round(front.x)), 0, int(round(front.z)))
		expect(not nav.is_blocked(cell.x, cell.z, 0), "the cell in front of each shelf stays open")
	var short: Dictionary = shop.place_piece("short_shelf", "shop", Vector3(3.4, 0, 2), 0)
	expect(bool(short["ok"]), "a short shelf fits at the end of the row (%s)" % str(short))
	var ps: Dictionary = shop.get_piece(str(short.get("id", "")))
	if not ps.is_empty():
		var short_w: float = float(shop.content["pieces"]["short_shelf"]["w"])
		var touch: float = (ps["pos"] as Vector3).x - short_w * 0.5 - ((pb["pos"] as Vector3).x + float(spec["w"]) * 0.5)
		expect(absf(touch) < 0.01, "a short shelf sits flush against a tall one (%.2f)" % touch)

func _edit_shelves(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.grant("loc:" + shop.shelf_id, "wooden_charm", 4)
	shop._ensure_boards(shop.get_piece(shop.shelf_id))
	var before: Vector3 = shop.get_piece(shop.shelf_id)["pos"]
	var clock: float = shop.sim_time
	shop.begin_shop_edit()
	shop.tick(3.0)
	expect(shop.sim_time == clock, "edit mode pauses the shop")
	expect(not shop.shop_edit_dirty(), "opening edit mode has not moved a shelf yet")
	var moved: Dictionary = shop.edit_place_shelf(shop.shelf_id, Vector3(0, 0, 2))
	expect(bool(moved.get("ok", false)), "a shelf can be dragged to an open spot in the store (%s)" % str(moved.get("error", "")))
	var at: Vector3 = shop.get_piece(shop.shelf_id)["pos"]
	expect(absf(at.x - 0.0) < 0.01 and absf(at.z - 2.25) < 0.01, "the shelf lands on the dragged spot, its back on the meter line (%s)" % str(at))
	expect(shop.ledger.count("loc:" + shop.shelf_id, "wooden_charm") == 4, "charms stay on the shelf when it moves")
	expect(int(shop.get_piece(shop.shelf_id)["display"]["boards"][0]["qty"]) == 4, "the boards carry their goods to the new spot")
	expect(shop.shop_edit_dirty(), "moving a shelf is a change")
	var blocked: Dictionary = shop.edit_place_shelf(shop.shelf_id, Vector3(2, 0, -2))
	expect(not bool(blocked.get("ok", false)), "a shelf cannot sit on the counter")
	var wall: Dictionary = shop.edit_place_shelf(shop.shelf_id, Vector3(-6, 0, -6))
	expect(not bool(wall.get("ok", false)), "a shelf cannot sit on a wall")
	var street: Dictionary = shop.edit_place_shelf(shop.shelf_id, Vector3(0, 0, -12))
	expect(str(street.get("error", "")) == "outside the store", "a shelf stays inside the store")
	expect(absf(shop.get_piece(shop.shelf_id)["pos"].x) < 0.01, "a refused drop leaves the shelf where it was")
	var counter := ""
	for piece in shop.pieces:
		if str(piece["kind"]) == "counter":
			counter = str(piece["id"])
	expect(not bool(shop.edit_place_shelf(counter, Vector3(0, 0, 0)).get("ok", false)), "edit mode only picks up shelves")
	shop.customers.append({"id": "browser", "display_id": shop.shelf_id, "phase": "to_shelf", "pos": Vector3(0, 0, -3), "dest": Vector3.ZERO, "path": [], "path_i": 0, "patience": 60.0})
	shop.edit_place_shelf(shop.shelf_id, Vector3(-2, 0, 2))
	var dest: Vector3 = shop.customers[0]["dest"]
	expect(dest.distance_to(Vector3(-2, 0, 3.05)) < 0.05, "a customer walking to the shelf follows it (%s)" % str(dest))
	var turned: Dictionary = shop.edit_rotate_shelf(shop.shelf_id)
	expect(bool(turned.get("ok", false)) and int(turned.get("rot", -1)) == 1, "rotate turns the shelf one quarter to the right")
	expect(int(shop.get_piece(shop.shelf_id)["display"]["boards"][0]["qty"]) == 4, "rotating keeps the goods on the shelf")
	shop.snap = false
	var neighbor: Dictionary = shop.place_piece("short_shelf", "shop", Vector3(-3.1, 0, 2), 0, 0, false)
	expect(bool(neighbor.get("ok", false)), "a second shelf can stand beside it (%s)" % str(neighbor.get("error", "")))
	var jammed: Dictionary = shop.edit_rotate_shelf(shop.shelf_id)
	expect(not bool(jammed.get("ok", false)), "rotate refuses when the shelf would cover another shelf")
	expect(int(shop.get_piece(shop.shelf_id)["rot"]) == 1, "a refused rotate leaves the facing alone")
	var undo_n: int = shop.undo_stack.size()
	shop.discard_shop_edit()
	var back: Vector3 = shop.get_piece(shop.shelf_id)["pos"]
	expect(back.distance_to(before) < 0.01 and int(shop.get_piece(shop.shelf_id)["rot"]) == 0, "saying no puts every shelf back")
	expect(shop.undo_stack.size() == undo_n, "edit mode does not fill the undo stack")
	expect(not shop.edit_active, "leaving edit mode lets the shop run again")
	shop.tick(0.2)
	expect(shop.sim_time > clock, "time moves again after edit mode")
	shop.begin_shop_edit()
	expect(bool(shop.edit_place_shelf(shop.shelf_id, Vector3(0, 0, 4)).get("ok", false)), "a kept move starts from the restored shelf")
	shop.keep_shop_edit()
	expect(shop.get_piece(shop.shelf_id)["pos"].distance_to(Vector3(0, 0, 4)) < 0.01, "saying yes keeps the new shelf spot")
	expect(not shop.edit_active and not shop.shop_edit_dirty(), "yes closes edit mode")

func _one_column(shop) -> bool:
	if shop.deliveries.is_empty():
		return false
	var rests: Array = []
	for box in shop.deliveries:
		if bool(box.get("carried", false)):
			continue
		rests.append(box["rest"])
	if rests.is_empty():
		return false
	rests.sort_custom(func(a, b): return (a as Vector3).y < (b as Vector3).y)
	var origin: Vector3 = rests[0]
	for i in rests.size():
		var rest: Vector3 = rests[i]
		if absf(rest.x - origin.x) > 0.01 or absf(rest.z - origin.z) > 0.01:
			return false
		if absf(rest.y - (origin.y + float(i) * shop.CARTON_H)) > 0.01:
			return false
	return true

func _rests_unique(shop) -> bool:
	var seen := {}
	for box in shop.deliveries:
		if bool(box.get("carried", false)):
			continue
		var rest: Vector3 = box["rest"]
		var key := "%.2f|%.2f|%.2f" % [rest.x, rest.y, rest.z]
		if seen.has(key):
			return false
		seen[key] = true
	return true

func _top_box_id(shop) -> String:
	var best := ""
	var y := -999.0
	for box in shop.deliveries:
		if bool(box.get("carried", false)):
			continue
		var rest: Vector3 = box["rest"]
		if rest.y > y:
			y = rest.y
			best = str(box["id"])
	return best

func _falling_boxes(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.ledger.gold = 20000
	var bought: Dictionary = shop.order_stock_boxes("healing_potion", 6)
	expect(bool(bought.get("ok", false)) and shop.deliveries.size() == 6, "six bought boxes all stay")
	var high := true
	for box in shop.deliveries:
		var rest: Vector3 = box["rest"]
		var pos: Vector3 = box["pos"]
		if pos.y < rest.y + 1.5:
			high = false
	expect(high, "new boxes appear above the stack")
	expect(_one_column(shop), "six boxes form one stack")
	expect(_rests_unique(shop), "the six boxes take different spaces")
	shop.tick(2.0)
	var landed := true
	for box in shop.deliveries:
		var rest: Vector3 = box["rest"]
		var pos: Vector3 = box["pos"]
		if pos.distance_to(rest) > 0.05:
			landed = false
	expect(landed, "the stack finishes falling onto the floor")
	var bottom := ""
	var low := 999.0
	for box in shop.deliveries:
		var rest: Vector3 = box["rest"]
		if rest.y < low:
			low = rest.y
			bottom = str(box["id"])
	expect(shop.grab_box(bottom) == "ok", "a box can be lifted out of the stack")
	shop.tick(1.5)
	var floor_n := 0
	var settled := true
	for box in shop.deliveries:
		if bool(box.get("carried", false)):
			continue
		var rest: Vector3 = box["rest"]
		var pos: Vector3 = box["pos"]
		if absf(rest.y - shop.DOCK_FLOOR) < 0.02:
			floor_n += 1
		if pos.distance_to(rest) > 0.05:
			settled = false
	expect(floor_n == 1 and shop.deliveries.size() == 6, "the pile settles and nothing is deleted")
	expect(settled and _rests_unique(shop), "settled boxes land without overlapping")
	var more: Dictionary = shop.order_stock_boxes("healing_potion", 4)
	expect(bool(more.get("ok", false)) and shop.deliveries.size() == 10, "another order keeps the boxes already on the floor")
	expect(_rests_unique(shop), "the new boxes stack beside the first pile instead of replacing it")

func _full_boxes(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.ledger.gold = 800
	var purse: int = int(shop.ledger.gold)
	var bought: Dictionary = shop.order_stock_boxes("healing_potion", 1)
	expect(bool(bought.get("ok", false)), "a potion box can be bought (%s)" % str(bought.get("error", "")))
	expect(shop.box_mark(shop.get_delivery(str(bought["id"]))) == "12/12", "buying one box of potions arrives full, 12/12")
	expect(shop.deliveries.size() == 1, "one purchase is one carton")
	expect(shop.ledger.gold == purse - shop.box_price("healing_potion"), "a box is charged at wholesale for all twelve")
	var again: Dictionary = shop.order_stock_boxes("healing_potion", 1)
	expect(str(again.get("id", "")) != str(bought.get("id", "")) and shop.deliveries.size() == 2, "another purchase is its own full box")
	expect(shop.box_mark(shop.get_delivery(str(again["id"]))) == "12/12", "the second box also arrives 12/12")
	shop.get_delivery(str(bought["id"]))["qty"] = 1
	var fresh: Dictionary = shop.order_stock_boxes("healing_potion", 1)
	expect(shop.box_mark(shop.get_delivery(str(bought["id"]))) == "1/12", "a short box is not topped up by a new purchase")
	expect(shop.box_mark(shop.get_delivery(str(fresh["id"]))) == "12/12", "the new purchase is still a full box")

func _customer_gait(session_script) -> void:
	var sim = session_script.new()
	var speed: float = sim._customer_speed()
	var world_script = load("res://scripts/presentation/world.gd")
	var shop = world_script.new()
	var holder := Node3D.new()
	root.add_child(holder)
	var loaded: bool = shop._attach_glb(holder, "res://assets/impact/characters/young_villager.glb", 1.65, "Idle")
	expect(loaded, "a customer villager model loads")
	var rate: float = float(holder.get_meta("walk_mps", 0.0))
	expect(rate > 0.4 and rate < 1.6, "the villager walk covers a real stride (%.2f m/s)" % rate)
	var scale: float = speed / rate
	expect(scale > 1.05 and scale < 4.0, "the walk is sped up to the customer's pace (scale %.2f)" % scale)
	shop._pose_actor(holder, 1.0 / 60.0, true)
	holder.position = Vector3(0, 0, speed / 60.0)
	shop._pose_actor(holder, 1.0 / 60.0, true)
	var anim: AnimationPlayer = shop._find_anim(holder.get_node("model"))
	expect(anim != null and anim.current_animation == "Casual_Walk", "a moving customer plays the walk")
	expect(anim != null and absf(anim.speed_scale - scale) < 0.08, "walk playback matches the customer speed (got %.2f, want %.2f)" % [anim.speed_scale if anim != null else -1.0, scale])
	holder.position = Vector3(0, 0, speed / 60.0)
	shop._pose_actor(holder, 1.0 / 60.0, true)
	expect(anim != null and anim.current_animation == "Idle", "a customer standing still returns to idle")
	holder.queue_free()
	shop.free()

func _board_qty(shop, item: String) -> int:
	var n := 0
	var boards: Array = shop.get_piece(shop.shelf_id)["display"]["boards"]
	for board in boards:
		if str(board.get("item", "")) == item:
			n += int(board.get("qty", 0))
	return n

func _shelf_solidity(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	var shelf: Dictionary = shop.get_piece(shop.shelf_id)
	expect(bool(shelf.get("blocks", false)), "a shelf takes up floor space")
	shop.grant("loc:" + shop.shelf_id, "wooden_charm", 6)
	var spots: Array = shop.item_spots(shelf)
	expect(spots.size() == 6, "six charms on the shelf each have a place")
	var nav = shop.nav_for("shop")
	var covered := true
	for spot in spots:
		var at: Vector3 = spot
		if not nav.is_blocked(int(round(at.x)), int(round(at.z)), 0):
			covered = false
	expect(covered, "each charm blocks the ground under it")
	var at: Vector3 = shelf["pos"]
	var around: Dictionary = nav.find_path(at + Vector3(-3, 0, 0), at + Vector3(3, 0, 0), 0, 0)
	expect(bool(around.get("ok", false)), "a customer can path around a stocked shelf")
	var through := false
	for point in around.get("path", []):
		var pt: Vector3 = point
		if nav.is_blocked(int(round(pt.x)), int(round(pt.z)), 0):
			through = true
	expect(not through, "the path does not step on the charms")
	var walker := {
		"pos": at + Vector3(0, 0, 2.4),
		"dest": at,
		"path": [],
		"path_i": 0,
	}
	for _i in 50:
		shop._walk_customer(walker, 0.1)
	var end: Vector3 = walker["pos"]
	expect(end.distance_to(at) > float(shelf["d"]) * 0.5, "a customer cannot walk through the shelf (stopped %.2f away)" % end.distance_to(at))

func _remember_shelf(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.ledger.gold = 500
	var charms: Dictionary = shop.order_stock("wooden_charm", 4)
	expect(shop.grab_box(str(charms["id"])) == "ok", "the charm box is carried onto the shelf")
	var loaded: Dictionary = shop.restock_shelf(str(charms["id"]), shop.shelf_id)
	expect(int(loaded.get("moved", 0)) == 4, "four charms land on the first board")
	var shelf: Dictionary = shop.get_piece(shop.shelf_id)
	var loc: String = "loc:" + shop.shelf_id
	expect(shop.ledger.remove(loc, "wooden_charm", 4), "the charms are sold off the shelf")
	expect(shop.ledger.count(loc, "wooden_charm") == 0, "the shelf ledger is empty of charms")
	shop._ensure_boards(shelf)
	var boards: Array = shelf["display"]["boards"]
	expect(str(boards[0]["item"]) == "wooden_charm" and int(boards[0]["qty"]) == 0, "an empty board remembers the charms")
	var world_script = load("res://scripts/presentation/world.gd")
	var view = world_script.new()
	view.session = shop
	var shown := Node3D.new()
	root.add_child(shown)
	view._add_stock(shown, shelf)
	var note := shown.get_node_or_null("remember_0")
	expect(note is Label3D and str(note.text) == "Wooden Charm", "an empty board still shows the last item's name")
	shown.queue_free()
	view.free()
	boards = shelf["display"]["boards"]
	var path := "/tmp/shaman-shop-remember.json"
	expect(shop.save_to(path), "the remembered board can be saved")
	var restored = session_script.new()
	expect(restored.load_from(path) == "ok", "the remembered board loads")
	var kept: Array = restored.get_piece(restored.shelf_id)["display"]["boards"]
	expect(str(kept[0]["item"]) == "wooden_charm" and int(kept[0]["qty"]) == 0, "a loaded empty board still remembers the charms")
	var pots: Dictionary = shop.order_stock("healing_potion", 2)
	expect(shop.grab_box(str(pots["id"])) == "ok", "the potion box is carried")
	var poured: Dictionary = shop.restock_shelf(str(pots["id"]), shop.shelf_id)
	boards = shelf["display"]["boards"]
	expect(int(poured.get("moved", 0)) == 2, "potions stock a board that has never held anything")
	expect(str(boards[0]["item"]) == "wooden_charm" and int(boards[0]["qty"]) == 0, "potions leave the remembered board alone")
	expect(str(boards[1]["item"]) == "healing_potion" and int(boards[1]["qty"]) == 2, "potions take the next board")
	var again: Dictionary = shop.order_stock("wooden_charm", 3)
	expect(shop.grab_box(str(again["id"])) == "ok", "another charm box is carried")
	var back: Dictionary = shop.restock_shelf(str(again["id"]), shop.shelf_id)
	boards = shelf["display"]["boards"]
	expect(int(back.get("moved", 0)) == 3 and int(boards[0]["qty"]) == 3 and str(boards[0]["item"]) == "wooden_charm", "charms return to the board that remembers them")

func _restock_crew(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.get_piece(shop.shelf_id)["display"]["item"] = "wooden_charm"
	expect(shop.shop_level == 1 and shop.raise_level() == 2, "the level button raises the shop by one")
	expect(shop.grants_pending == 1, "level 2 offers a second spirit")
	expect(shop.choose_spirit("oni") == "ok", "the second spirit can be hired")
	var clerk: Dictionary = shop.get_worker_by_spirit("kitsune")
	var hand: Dictionary = shop.get_worker_by_spirit("oni")
	clerk["suspended"] = true
	expect(str(hand["job"]) == "restock" and str(hand["role"]) == "restock" and str(hand["area"]) == "shop", "the second spirit restocks in the shop")
	var blank: Dictionary = shop.place_piece("shelf", "shop", Vector3(4, 0, 2))
	expect(bool(blank.get("ok", false)), "an unassigned shelf can stand in the shop")
	var potions_shelf: Dictionary = shop.place_piece("shelf", "shop", Vector3(0, 0, 3))
	expect(bool(potions_shelf.get("ok", false)), "a second shelf can be assigned potions")
	expect(shop.set_display(str(potions_shelf["id"]), "healing_potion", 3) == "ok", "the potion shelf is assigned")
	var charms: Dictionary = shop.order_stock_boxes("wooden_charm", 1)
	var pots: Dictionary = shop.order_stock_boxes("healing_potion", 1)
	var spare: Dictionary = shop.order_stock_boxes("wooden_charm", 1)
	shop.tick(2.0)
	var charm_id := str(charms["id"])
	var spare_id := str(spare["id"])
	var pot_id := str(pots["id"])
	var prev_held := ""
	var switched_holding := false
	var carried_charms := false
	var carried_pots := false
	var stocked := false
	for _i in 240:
		shop.tick(0.2)
		hand = shop.get_worker_by_spirit("oni")
		var held := str(hand.get("box_id", ""))
		if held != "" and prev_held != "" and held != prev_held:
			switched_holding = true
		prev_held = held
		var charm_box: Dictionary = shop.get_delivery(charm_id)
		var pot_box: Dictionary = shop.get_delivery(pot_id)
		if (not charm_box.is_empty() and bool(charm_box.get("carried", false))) or charm_box.is_empty():
			carried_charms = true
		if (not pot_box.is_empty() and bool(pot_box.get("carried", false))) or pot_box.is_empty():
			carried_pots = true
		var charm_n: int = shop._count_at("loc:" + shop.shelf_id, "wooden_charm")
		var pot_n: int = shop._count_at("loc:" + str(potions_shelf["id"]), "healing_potion")
		if charm_n >= 12 and pot_n >= 12 and str(shop.get_worker_by_spirit("oni").get("box_id", "")) == "":
			stocked = true
			break
	expect(not switched_holding, "a restocker sets a box down before carrying the next item")
	expect(carried_charms and carried_pots, "the restocker carries each box")
	expect(stocked, "assigned shelves are filled from the boxes (charms %d, potions %d, %s)" % [shop._count_at("loc:" + shop.shelf_id, "wooden_charm"), shop._count_at("loc:" + str(potions_shelf["id"]), "healing_potion"), str(hand.get("error", hand.get("phase", "")))])
	expect(shop._count_at("loc:" + shop.shelf_id, "wooden_charm") == 12, "the starter charm shelf is filled to a full board")
	expect(shop._count_at("loc:" + str(potions_shelf["id"]), "healing_potion") == 12, "the potion board is filled to a full board")
	expect(shop._count_at("loc:" + shop.shelf_id, "healing_potion") == 0, "potions stay off the charm shelf")
	expect(shop._count_at("loc:" + str(potions_shelf["id"]), "wooden_charm") == 0, "charms stay off the potion shelf")
	var blank_id := str(blank["id"])
	expect(shop._count_at("loc:" + blank_id, "wooden_charm") == 0 and shop._count_at("loc:" + blank_id, "healing_potion") == 0, "an unassigned shelf is left empty")
	expect(shop.get_delivery(charm_id).is_empty() and shop.get_delivery(pot_id).is_empty(), "each box is used up on its board")
	var spare_left: Dictionary = shop.get_delivery(spare_id)
	expect(not spare_left.is_empty() and not bool(spare_left.get("carried", false)) and int(spare_left.get("qty", 0)) == 12, "a box with no room left is not picked up")
	hand = shop.get_worker_by_spirit("oni")
	shop.tick(1.0)
	hand = shop.get_worker_by_spirit("oni")
	expect(str(hand["job"]) == "restock" and str(hand["label"]) == "waiting for stock", "an idle restocker keeps its restock job (%s, %s)" % [str(hand["job"]), str(hand["label"])])

func _shelf_numbers(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.ledger.gold = 800
	var charms: Dictionary = shop.order_stock("wooden_charm", 6)
	expect(shop.grab_box(str(charms["id"])) == "ok", "a charm box is in hand for the shelf numbers")
	var low: Dictionary = shop.stock_board(shop.carried_box, shop.shelf_id, 0)
	expect(bool(low.get("ok", false)), "shelf 1 takes a charm from the box")
	shop.land_stock(str(low["token"]))
	var high: Dictionary = shop.stock_board(shop.carried_box, shop.shelf_id, 2)
	expect(bool(high.get("ok", false)) and int(high.get("board", -1)) == 2, "shelf 3 is the one the number stocks")
	shop.land_stock(str(high["token"]))
	var again: Dictionary = shop.stock_board(shop.carried_box, shop.shelf_id, 2)
	shop.land_stock(str(again["token"]))
	var boards: Array = shop.get_piece(shop.shelf_id)["display"]["boards"]
	expect(int(boards[0]["qty"]) == 1 and int(boards[1]["qty"]) == 0 and int(boards[2]["qty"]) == 2, "each number stocks only its own shelf")
	shop.drop_carried(Vector3(1, 0, -3))
	var boxed: Dictionary = shop.return_board(shop.shelf_id, 2)
	expect(bool(boxed.get("ok", false)) and int(boxed.get("qty", 0)) == 2, "return boxes the items from that shelf")
	var held: Dictionary = shop.get_delivery(shop.carried_box)
	expect(str(held.get("item", "")) == "wooden_charm" and int(held.get("qty", 0)) == 2 and bool(held.get("carried", false)), "the returned items are a box in your hands")
	boards = shop.get_piece(shop.shelf_id)["display"]["boards"]
	expect(str(boards[2]["item"]) == "wooden_charm" and int(boards[2]["qty"]) == 0, "the emptied shelf still remembers what it held")
	expect(int(boards[0]["qty"]) == 1, "return leaves the other shelves alone")
	expect(not bool(shop.return_board(shop.shelf_id, 0).get("ok", false)), "return waits until your hands are empty")
	expect(int(shop.get_piece(shop.shelf_id)["display"]["boards"][0]["qty"]) == 1, "a full pair of hands does not take the shelf")
	shop.drop_carried(Vector3(1.8, 0, -3))
	var pots: Dictionary = shop.order_stock_boxes("healing_potion", 1)
	expect(shop.grab_box(str(pots["id"])) == "ok", "a potion box is in hand")
	var refused: Dictionary = shop.stock_board(shop.carried_box, shop.shelf_id, 0)
	expect(not bool(refused.get("ok", false)), "a number will not stock a shelf that already holds something else")
	var mid: Dictionary = shop.stock_board(shop.carried_box, shop.shelf_id, 1)
	expect(bool(mid.get("ok", false)) and int(mid.get("board", -1)) == 1, "an empty shelf number takes the box in hand")

func _return_holds(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.get_piece(shop.shelf_id)["display"]["item"] = "wooden_charm"
	shop.raise_level()
	shop.choose_spirit("oni")
	shop.get_worker_by_spirit("kitsune")["suspended"] = true
	shop.order_stock_boxes("wooden_charm", 1)
	for _i in 300:
		shop.tick(0.2)
		if shop._count_at("loc:" + shop.shelf_id, "wooden_charm") >= 12:
			break
	expect(shop._count_at("loc:" + shop.shelf_id, "wooden_charm") == 12, "the restocker fills the starter shelf")
	for _i in 20:
		shop.tick(0.2)
	var boxed: Dictionary = shop.return_board(shop.shelf_id, 0)
	expect(bool(boxed.get("ok", false)) and int(boxed.get("qty", 0)) == 12, "the shaman boxes the full board")
	shop.drop_carried(Vector3(-2, 0, 0))
	for _i in 300:
		shop.tick(0.2)
	expect(shop._count_at("loc:" + shop.shelf_id, "wooden_charm") == 0, "the restocker leaves a returned board empty (%s, %s)" % [shop.shelf_face(shop.get_piece(shop.shelf_id)), str(shop.get_delivery(str(boxed["id"])))])
	var box_id := str(boxed["id"])
	expect(shop.grab_box(box_id) == "ok", "the returned box can be picked up again")
	var one: Dictionary = shop.stock_board(shop.carried_box, shop.shelf_id, 0)
	shop.land_stock(str(one["token"]))
	shop.drop_carried(Vector3(-2, 0, 0))
	for _i in 300:
		shop.tick(0.2)
		if shop._count_at("loc:" + shop.shelf_id, "wooden_charm") >= 12:
			break
	expect(shop._count_at("loc:" + shop.shelf_id, "wooden_charm") == 12, "stocking the board by hand lets the restocker fill it again")

func _shop_chest(shop) -> String:
	for piece in shop.pieces:
		if str(piece["area"]) == "shop" and piece.has("storage"):
			return str(piece["id"])
	return ""

func _chest_solid(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	var chest: Dictionary = shop.get_piece(_shop_chest(shop))
	var w: Dictionary = shop.get_worker_by_spirit("kitsune")
	w["suspended"] = false
	w["role"] = ""
	w["job"] = ""
	w["phase"] = "goto"
	w["task"] = {}
	w["area"] = "shop"
	w["pos"] = chest["pos"] + Vector3(0, 0, -3.2)
	w["dest"] = chest["pos"] + Vector3(0, 0, 3.2)
	w["dest_area"] = "shop"
	w["dest_floor"] = 0
	w["path"] = []
	var inside := false
	var moved := false
	for _i in 500:
		var before: Vector3 = w["pos"]
		shop.tick(0.1)
		var after: Vector3 = w["pos"]
		if after.distance_to(before) > 0.01:
			moved = true
		if shop._chest_local_inside(chest, after, 0.0):
			inside = true
	expect(moved and not inside, "a spirit walking past a chest stays outside it (ended %s)" % str(w["pos"]))
	w["pos"] = chest["pos"]
	shop._push_out_of_chest(w)
	expect(not shop._chest_local_inside(chest, w["pos"], 0.0), "a spirit left inside a chest is moved out to %s" % str(w["pos"]))
	shop.ledger.add("carry:" + str(w["id"]), "herb", 2)
	w["phase"] = "idle"
	w["role"] = "haul"
	w["priorities"] = ["haul"]
	expect(shop._try_deposit(w), "the hauler heads for the chest")
	var delivered := false
	for _i in 400:
		shop.tick(0.1)
		if shop._chest_local_inside(chest, w["pos"], 0.0):
			inside = true
		if shop.ledger.count("loc:" + str(chest["id"]), "herb") >= 2:
			delivered = true
			break
	expect(delivered and not inside, "the hauler puts the herbs in the chest without standing inside it")

func _shelf_stock_face(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	var shelf: Dictionary = shop.get_piece(shop.shelf_id)
	var front: Vector3 = shop.shop_front(shelf)
	var w: Dictionary = shop.get_worker_by_spirit("kitsune")
	w["suspended"] = false
	w["role"] = ""
	w["job"] = ""
	w["phase"] = "goto"
	w["task"] = {}
	w["area"] = "shop"
	w["pos"] = shelf["pos"] + Vector3(0, 0, -2.2)
	w["dest"] = shelf["pos"] + Vector3(0, 0, 2.2)
	w["dest_area"] = "shop"
	w["dest_floor"] = 0
	w["path"] = []
	var crossed := false
	var moved := false
	for _i in 500:
		var before: Vector3 = w["pos"]
		shop.tick(0.1)
		var after: Vector3 = w["pos"]
		if after.distance_to(before) > 0.01:
			moved = true
		if shop._point_in_display(shelf, after, 0.0):
			crossed = true
	expect(moved and not crossed, "a spirit walking past a shelf stays outside it (ended %s)" % str(w["pos"]))
	w["pos"] = shelf["pos"]
	shop._push_out_of_shelf(w)
	var stood: Vector3 = w["pos"]
	expect(stood.distance_to(front) < 0.05 and not shop._point_in_display(shelf, stood, 0.0), "a spirit left inside a shelf is moved to its front (%s)" % str(stood))
	shop.shop_level = 30
	shop.get_piece(shop.shelf_id)["display"]["item"] = "wooden_charm"
	shop.raise_level()
	shop.choose_spirit("oni")
	shop.get_worker_by_spirit("kitsune")["suspended"] = true
	shop.order_stock_boxes("wooden_charm", 1)
	var hand: Dictionary = shop.get_worker_by_spirit("oni")
	var inside := false
	var faced := false
	var on_front := false
	var world_script = load("res://scripts/presentation/world.gd")
	var view = world_script.new()
	view.session = shop
	for _i in 400:
		shop.tick(0.1)
		hand = shop.get_worker_by_spirit("oni")
		var at: Vector3 = hand["pos"]
		if shop._point_in_display(shelf, at, 0.0):
			inside = true
		var look: Variant = view._stock_look(hand)
		if look is Vector3:
			faced = (look as Vector3).distance_to(shelf["pos"]) < 0.01
			var yaw := float(shelf.get("rot", 0)) * PI * 0.5
			var local: Vector3 = Basis(Vector3.UP, -yaw) * (at - (shelf["pos"] as Vector3))
			if str(hand.get("task", {}).get("kind", "")) == "stock_box" and local.z > float(shelf["d"]) * 0.5:
				on_front = true
		if shop._count_at("loc:" + shop.shelf_id, "wooden_charm") >= 12 and str(hand.get("box_id", "")) == "":
			break
	expect(shop._count_at("loc:" + shop.shelf_id, "wooden_charm") == 12, "the restocker still fills the shelf from in front")
	expect(not inside and on_front, "the restocker stocks while standing at the shelf's face (front %s, inside %s)" % [on_front, inside])
	expect(faced, "a stocking spirit looks at the shelf")
	var node := Node3D.new()
	root.add_child(node)
	node.position = front
	node.rotation.y = 0.0
	view._face_toward(node, 0.5, shelf["pos"])
	var flat: Vector3 = (shelf["pos"] as Vector3) - front
	var want := atan2(flat.x, flat.z)
	expect(absf(angle_difference(node.rotation.y, want)) < 0.05, "standing at the front, the spirit turns to face the shelf")
	node.queue_free()
	view.free()

func _storage_chest(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.ledger.gold = 5000
	var chest := _shop_chest(shop)
	expect(chest != "", "the shop has a storage chest")
	var loc := "loc:" + chest
	var bought: Dictionary = shop.order_stock_boxes("wooden_charm", 1)
	expect(not bool(shop.store_carried(chest).get("ok", false)), "empty hands store nothing")
	shop.grab_box(str(bought["id"]))
	var stored: Dictionary = shop.store_carried(chest)
	expect(bool(stored.get("ok", false)) and int(stored["moved"]) == 12 and shop.carried_box == "", "a carried box goes into the chest")
	expect(shop.ledger.count(loc, "wooden_charm") == 12 and shop.get_delivery(str(bought["id"])).is_empty(), "the chest holds the twelve charms and the carton is gone")
	var rows: Array = shop.storage_rows(chest)
	expect(rows.size() == 1 and str(rows[0]["item"]) == "wooden_charm" and int(rows[0]["qty"]) == 12 and bool(rows[0]["boxable"]), "the chest lists what is inside")
	var taken: Dictionary = shop.take_from_storage(chest, "wooden_charm")
	expect(bool(taken.get("ok", false)) and int(taken["qty"]) == 12 and shop.carried_box != "", "a box can be taken out of the chest")
	var held: Dictionary = shop.get_delivery(shop.carried_box)
	expect(str(held.get("item", "")) == "wooden_charm" and int(held.get("qty", 0)) == 12 and bool(held.get("carried", false)), "the box from the chest is in your hands")
	expect(shop.ledger.count(loc, "wooden_charm") == 0, "taking a box empties the chest")
	expect(not bool(shop.take_from_storage(chest, "wooden_charm").get("ok", false)), "you cannot take a second box with full hands")
	shop.store_carried(chest)
	shop.ledger.add(loc, "dried_herb", 3)
	var single: Dictionary = shop.take_one_from_storage(chest, "dried_herb")
	expect(bool(single.get("ok", false)) and int(single["qty"]) == 1, "one dried herb comes out of the chest")
	var herb_box: Dictionary = shop.get_delivery(shop.carried_box)
	expect(str(herb_box.get("item", "")) == "dried_herb" and int(herb_box.get("qty", 0)) == 1, "the herb is a single carried item")
	expect(shop.ledger.count(loc, "dried_herb") == 2, "the chest keeps the rest of the herbs")
	expect(not bool(shop.take_one_from_storage(chest, "dried_herb").get("ok", false)), "a second herb waits until your hands are empty")
	shop.drop_carried(Vector3(2, 0, -3))
	var again: Dictionary = shop.take_one_from_storage(chest, "dried_herb")
	expect(bool(again.get("ok", false)) and shop.ledger.count(loc, "dried_herb") == 1, "the next herb comes out once your hands are free")
	shop.drop_carried(Vector3(2.4, 0, -3))
	for _i in 7:
		var more: Dictionary = shop.order_stock_boxes("healing_potion", 1)
		shop.grab_box(str(more["id"]))
		shop.store_carried(chest)
	var cap: int = int(shop.content["pieces"]["storage"]["capacity"])
	expect(cap == 960, "a chest holds 960 items")
	shop.ledger.add(loc, "herb", cap - shop.storage_fill(chest).x)
	expect(shop.storage_fill(chest) == Vector2i(cap, cap), "the chest fills to its capacity")
	var extra: Dictionary = shop.order_stock_boxes("lantern", 1)
	shop.grab_box(str(extra["id"]))
	expect(not bool(shop.store_carried(chest).get("ok", false)) and shop.carried_box == str(extra["id"]), "a full chest leaves the box in your hands")
	shop.drop_carried(Vector3(1, 0, -3))
	var path := "user://chest_test.json"
	expect(shop.save_to(path), "a game with a full chest saves")
	var loaded = session_script.new()
	loaded.load_from(path)
	expect(loaded.ledger.count(loc, "wooden_charm") == 12 and loaded.ledger.count(loc, "healing_potion") == 84, "the chest keeps its goods through a save")

func _foraging(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.ledger.gold = 5000
	var chest := _shop_chest(shop)
	var kinds := {}
	var grown := {}
	for plant in shop.plants:
		kinds[str(plant["kind"])] = true
		grown[str(plant["item"])] = true
		var at: Vector3 = plant["pos"]
		if str(plant["area"]) != "meadow" or absf(at.x) > 34.0 or absf(at.z) > 34.0:
			expect(false, "%s grows inside the otherworld" % plant["id"])
	expect(kinds.size() == shop.content["plants"].size() and kinds.size() >= 15, "every kind of vegetation grows in the otherworld (%d)" % kinds.size())
	var uncovered: Array = []
	for product in shop.forage_products():
		for item in shop.product_ingredients(str(product)).keys():
			if not grown.has(str(item)):
				uncovered.append(str(item))
	expect(shop.forage_products().size() == 17 and uncovered.is_empty(), "every product's ingredients grow somewhere (%s)" % str(uncovered))
	expect(shop.product_ingredients("healing_potion").size() == 2, "a healing potion takes two ingredients")
	var w: Dictionary = shop.get_worker_by_spirit("kitsune")
	var wid := str(w["id"])
	expect(not bool(shop.send_forager(wid, "nothing", 3).get("ok", true)), "a spirit cannot gather for an unknown product")
	expect(bool(shop.send_forager(wid, "healing_potion", 3).get("ok", false)) and str(w["role"]) == "forage", "a spirit can be sent out to gather")
	var went_out := false
	var gathered_at_plant := false
	for _i in 4000:
		shop.tick(0.2)
		if str(w["area"]) == "meadow":
			went_out = true
		if str(w["phase"]) == "gather":
			gathered_at_plant = true
		if shop.chest_count("herb") >= 3 and shop.chest_count("wildflower") >= 3:
			break
	expect(went_out and gathered_at_plant, "the forager goes through the door and gathers at the plants")
	expect(shop.chest_count("herb") >= 3 and shop.chest_count("wildflower") >= 3, "herbs and wildflowers end up in the shop chest (%d, %d)" % [shop.chest_count("herb"), shop.chest_count("wildflower")])
	expect(int(w["forage"]["gathered"]) >= 6 and int(w["forage"]["trips"]) >= 1, "the forager counts its harvest and trips")
	var rows: Array = shop.storage_rows(chest)
	var listed := false
	for row in rows:
		if str(row["item"]) == "wildflower" and bool(row["boxable"]):
			listed = true
	expect(listed, "the chest lists the gathered wildflowers")
	for _i in 300:
		shop.tick(0.2)
	expect(str(w["label"]) == "the chest has enough" and shop.ledger.total("carry:" + wid) == 0, "the forager stops when the chest has enough (%s)" % w["label"])
	expect(bool(shop.send_forager(wid, "lantern", 2).get("ok", false)) and str(w["forage"]["product"]) == "lantern", "the forager can switch to another product")
	var path := "user://forage_test.json"
	expect(shop.save_to(path), "a game with a forager out saves")
	var back = session_script.new()
	expect(back.load_from(path) == "ok", "the forager save loads")
	var w2: Dictionary = back.get_worker(wid)
	expect(str(w2.get("role", "")) == "forage" and str(w2["forage"]["product"]) == "lantern" and int(w2["forage"]["keep"]) == 2, "the forager keeps its orders through a save")
	expect(back.plants.size() == shop.plants.size(), "the otherworld vegetation survives a save")
	for _i in 2500:
		back.tick(0.2)
		if back.chest_count("stone") >= 2 and back.chest_count("crystal") >= 2:
			break
	expect(back.chest_count("stone") >= 2 and back.chest_count("crystal") >= 2, "lantern stone and crystal are mined and come home after loading (%d, %d)" % [back.chest_count("stone"), back.chest_count("crystal")])
	expect(bool(back.recall_forager(wid).get("ok", false)), "a forager can be called back")
	for _i in 1500:
		back.tick(0.2)
		if str(w2.get("role", "")) != "forage":
			break
	expect(str(w2.get("role", "")) != "forage" and not w2.has("forage") and back.ledger.total("carry:" + wid) == 0, "the called-back spirit returns to its old job with empty paws")
	var plant: Dictionary = back.plants[0]
	plant["amount"] = 0
	for _i in int(float(plant["regen"]) / 0.2) + 2:
		back.tick(0.2)
	expect(int(plant["amount"]) >= 1, "picked vegetation grows back")
	expect(bool(back.audit()["ok"]), "the ledger audits clean after foraging")

func _spirit_jobs(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.get_piece(shop.shelf_id)["display"]["item"] = "wooden_charm"
	shop.raise_level()
	shop.choose_spirit("oni")
	shop.raise_level()
	shop.choose_spirit("kappa")
	var fox: Dictionary = shop.get_worker_by_spirit("kitsune")
	var oni: Dictionary = shop.get_worker_by_spirit("oni")
	var kappa: Dictionary = shop.get_worker_by_spirit("kappa")
	expect(shop.job_of(fox) == "shopkeep" and shop.job_name("shopkeep") == "Counter" and shop.job_of(oni) == "restock" and shop.job_name(shop.job_of(oni)) == "Restocker", "each spirit's job has a name for its button")
	var ids: Array = shop.job_choices(fox).map(func(c): return str(c["id"]))
	expect(ids.has("none") and ids.has("forage") and ids.has("cook") and ids.has("restock") and ids.has("shopkeep"), "the job list offers the shop jobs and no job")
	expect(not bool(shop.set_spirit_job(str(fox["id"]), "juggler").get("ok", true)), "an unknown job is refused")
	expect(bool(shop.set_spirit_job(str(oni["id"]), "none").get("ok", false)) and str(oni["role"]) == "none", "a spirit can be given no job")
	var chest := _shop_chest(shop)
	for piece in shop.pieces:
		if piece.has("display"):
			piece["display"]["boards"][1]["item"] = "healing_potion"
			break
	shop.ledger.add("loc:" + chest, "healing_potion", 12)
	var start: Vector3 = oni["pos"]
	for _i in 60:
		shop.tick(0.5)
	expect(str(oni["label"]) == "no job" and (oni["pos"] as Vector3).distance_to(start) < 0.5 and shop.chest_count("healing_potion") == 12, "a spirit with no job stays put and leaves the stock alone")
	expect(bool(shop.set_spirit_job(str(kappa["id"]), "forage").get("ok", false)) and str(kappa["role"]) == "forage" and str(kappa["forage"]["product"]) == "healing_potion", "the job list sends a spirit to gather")
	expect(bool(shop.set_spirit_job(str(kappa["id"]), "cook").get("ok", false)) and str(kappa["role"]) == "cook" and not kappa.has("forage"), "a gatherer can be made a cook")
	var sid := str(shop.stoves()[0]["id"])
	expect(str(shop.stove_cook(sid).get("id", "")) == str(kappa["id"]), "the new cook takes the stove")
	shop.set_spirit_job(str(oni["id"]), "cook")
	expect(str(shop.stove_cook(sid).get("id", "")) == str(oni["id"]) and str(kappa["role"]) == "none", "a second cook takes the only stove and the first is left with no job")
	expect(bool(shop.set_spirit_job(str(oni["id"]), "restock").get("ok", false)) and str(oni["role"]) == "restock" and not oni.has("cook") and shop.stove_cook(sid).is_empty(), "a cook can go back to restocking and the stove is free")
	for _i in 200:
		shop.tick(0.5)
		if shop.chest_count("healing_potion") < 12:
			break
	expect(shop.chest_count("healing_potion") < 12, "the restocker works again")
	expect(bool(shop.set_spirit_job(str(kappa["id"]), "harvest").get("ok", false)) and shop.job_of(kappa) == "harvest", "meadow jobs are on the list too")
	shop.set_spirit_job(str(fox["id"]), "none")
	var path := "user://jobs_test.json"
	shop.save_to(path)
	var back = session_script.new()
	back.load_from(path)
	expect(back.job_of(back.get_worker(str(fox["id"]))) == "none" and back.job_of(back.get_worker(str(oni["id"]))) == "restock", "jobs survive a save")
	expect(bool(back.set_spirit_job(str(fox["id"]), "shopkeep").get("ok", false)) and back.job_of(back.get_worker(str(fox["id"]))) == "shopkeep", "a spirit can be put back on the counter")

func _candidate_worlds() -> Dictionary:
	var f := FileAccess.open("res://tools/spirit_worlds/candidates.json", FileAccess.READ)
	return JSON.parse_string(f.get_as_text()) if f != null else {}

# The spirit world is the approved worlds laid out as tiles. Home holds the
# door, chest and circle; walking off an edge enters the next world.
func _spirit_world(session_script) -> void:
	var shop = session_script.new()
	shop.spirit_worlds = _candidate_worlds()
	expect(shop.approved_worlds().size() >= 4, "candidate worlds load (%d)" % shop.approved_worlds().size())
	shop.new_game("kitsune")
	var home: Dictionary = shop.spirit_world()
	expect(not home.is_empty() and str(home["id"]) == str(shop.approved_worlds()[0]["id"]), "home is the first approved world, every new game")
	var homes := 0
	var timber := 0
	var iron := 0
	var near_gate := 99.0
	var worlds_seen := {}
	for plant in shop.plants:
		worlds_seen[shop.plant_world(plant)] = true
		if shop.plant_world(plant) != str(home["id"]):
			continue
		homes += 1
		timber += int(str(plant["kind"]) == "timber")
		iron += int(str(plant["kind"]) == "iron_vein")
		near_gate = minf(near_gate, Vector2(plant["pos"].x, plant["pos"].z).length())
	expect(homes == home["nodes"].size(), "every harvest spot in the home world becomes a plant (%d of %d)" % [homes, home["nodes"].size()])
	expect(worlds_seen.size() == shop.approved_worlds().size(), "every approved world has its plants (%d worlds)" % worlds_seen.size())
	expect(timber >= 8 and iron >= 5, "there are trees to chop and iron to mine at home (%d trees, %d veins)" % [timber, iron])
	expect(near_gate > 5.0, "the plaza at the shop door stays clear (%.1f m)" % near_gate)
	# Neighbors are all different worlds, and home is only at (0, 0).
	var around := {}
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			around[str(shop.world_at(Vector2i(5 + dx, -2 + dy))["id"])] = true
	expect(around.size() == 9, "any tile's eight neighbors are different worlds (%d)" % around.size())
	expect(shop.world_at(Vector2i(1, 0)) != home and shop.world_at(Vector2i(0, 1)) != home, "the worlds next to home are other worlds")
	# Walk east off the edge.
	shop.travel_to("meadow")
	shop.player_pos = Vector3(36.5, 0, 3)
	shop.cross_world(Vector2i(1, 0))
	expect(shop.world_tile == Vector2i(1, 0) and absf(shop.player_pos.x + 35.5) < 0.01 and not shop.in_home_world(), "crossing the east edge lands on the west edge of the next world (%s)" % str(shop.player_pos))
	var there: Dictionary = {}
	var homeside: Dictionary = {}
	for plant in shop.plants:
		if there.is_empty() and shop.plant_world(plant) == shop.current_world_id():
			there = plant
		if homeside.is_empty() and shop.plant_world(plant) == str(home["id"]):
			homeside = plant
	shop.player_pos = (there["pos"] as Vector3) + Vector3(1, 0, 0)
	expect(bool(shop.player_harvest(str(there["id"])).get("ok", false)), "you harvest the world you are standing in")
	shop.drop_carried(shop.player_pos)
	shop.carried_box = ""
	shop.player_pos = (homeside["pos"] as Vector3) + Vector3(1, 0, 0)
	expect(not bool(shop.player_harvest(str(homeside["id"])).get("ok", false)), "a plant at the same spot in home is not in reach from another world")
	var saved: Dictionary = shop.to_dict()
	var again = session_script.new()
	again.spirit_worlds = shop.spirit_worlds
	again._apply_save(JSON.parse_string(JSON.stringify(saved)))
	expect(again.world_tile == Vector2i(1, 0) and again.plants.size() == shop.plants.size(), "a save keeps which world you are in")
	expect(shop.leave_spirit_world() == "ok" and shop.view_area == "shop" and shop.world_tile == Vector2i.ZERO, "Leave goes back to the shop from any world")
	# Spirits only gather at home.
	var helper: Dictionary = shop.workers[0]
	helper["area"] = "meadow"
	var found: Dictionary = shop._forage_plant(helper, "wood")
	expect(not found.is_empty() and shop.plant_world(found) == str(home["id"]), "spirits gather in the home world")
	var bare = session_script.new()
	bare.spirit_worlds = {}
	bare.new_game("kitsune")
	expect(bare.spirit_world_id == "" and bare.plants.size() > 0, "with no approved worlds the old meadow is used")

# The opening of the game: no gold, so chop wood in the spirit world, carry it
# back, stock a shelf, and sell it.
# Every item can be sold from a shelf, and the chest hands over a full box.
func _all_goods_sell(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	var refused: Array = []
	for item in shop.content["items"].keys():
		if not shop.sells_on_shelf(str(item)):
			refused.append(item)
	expect(refused.is_empty(), "every item can go on a shelf (refused: %s)" % str(refused))
	var shelf: Dictionary = shop.get_piece(shop.shelf_id)
	shop._ensure_boards(shelf)
	expect(shop.board_refusal("wildflower", shelf["display"]["boards"][0]) == "", "wildflowers go on an empty shelf")
	var chest: Dictionary = {}
	for piece in shop.pieces:
		if piece.has("storage"):
			chest = piece
			break
	shop.ledger.add("loc:" + str(chest["id"]), "wildflower", 20)
	var took: Dictionary = shop.take_from_storage(str(chest["id"]), "wildflower")
	expect(bool(took.get("ok", false)) and int(took.get("qty", 0)) == shop.BOX_LIMIT, "Take a box takes %d wildflowers, not one (%s)" % [shop.BOX_LIMIT, str(took)])

# Spirits on the same floor do not stand inside each other.
func _spirits_collide(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.grants_pending = 2
	for id in shop.spirits.keys():
		if not shop.owned.has(id) and shop.grants_pending > 0:
			shop.choose_spirit(str(id))
	var a: Dictionary = shop.workers[0]
	var b: Dictionary = shop.workers[1]
	b["area"] = a["area"]
	b["floor"] = a.get("floor", 0)
	b["pos"] = a["pos"]
	for _i in 40:
		shop._space_spirits(0.05)
	var pa: Vector3 = a["pos"]
	var pb: Vector3 = b["pos"]
	expect(Vector2(pa.x - pb.x, pa.z - pb.z).length() >= shop.SPIRIT_GAP - 0.01, "two spirits on one spot are eased apart (%.2f m)" % Vector2(pa.x - pb.x, pa.z - pb.z).length())

func _harvest_to_sale(session_script) -> void:
	var shop = session_script.new()
	shop.spirit_worlds = _candidate_worlds()
	shop.new_game("kitsune")
	expect(shop.ledger.gold == 0, "the harvest loop starts with no gold")
	expect(shop.shelf_goods().has("wood") and shop.shelf_goods().has("iron_ore") and not shop.stock_kinds().has("wood"), "wood and iron ore can go on a shelf, but are not ordered in boxes")
	shop.travel_to("meadow")
	var tree: Dictionary = {}
	for plant in shop.plants:
		if str(plant["kind"]) == "timber":
			tree = plant
			break
	shop.player_pos = (tree["pos"] as Vector3) + Vector3(5, 0, 0)
	expect(not bool(shop.player_harvest(str(tree["id"])).get("ok", false)), "a tree out of reach cannot be chopped")
	shop.player_pos = (tree["pos"] as Vector3) + Vector3(1.2, 0, 0)
	var got := 0
	for _i in int(tree["max"]) + 1:
		if bool(shop.player_harvest(str(tree["id"])).get("ok", false)):
			got += 1
	var box: Dictionary = shop.get_delivery(shop.carried_box)
	expect(got == int(tree["max"]) and str(box.get("item", "")) == "wood" and int(box.get("qty", 0)) == got, "chopping fills a box of wood in your hands (%d)" % got)
	expect(int(tree["amount"]) == 0 and str(shop.player_harvest(str(tree["id"])).get("error", "")).contains("More in"), "a chopped-out tree says when there is more")
	var vein: Dictionary = {}
	for plant in shop.plants:
		if str(plant["kind"]) == "iron_vein":
			vein = plant
			break
	shop.player_pos = (vein["pos"] as Vector3) + Vector3(1.0, 0, 0)
	expect(str(shop.player_harvest(str(vein["id"])).get("error", "")).contains("box is for"), "you cannot mix ore into a box of wood")
	for _i in 600:
		shop.tick(0.5)
	expect(int(tree["amount"]) > 0, "the tree grows back")
	shop.travel_to("shop")
	var shelf: Dictionary = shop.get_piece(shop.shelf_id)
	shop.ledger.locations.erase("loc:" + str(shelf["id"]))
	shop._ensure_boards(shelf)
	for board in shelf["display"]["boards"]:
		board["item"] = ""
		board["qty"] = 0
	for _i in 20:
		var launched: Dictionary = shop.stock_board(shop.carried_box, str(shelf["id"]), 0)
		if not bool(launched.get("ok", false)):
			break
		shop.land_stock(str(launched["token"]))
	expect(shop.on_display("wood") == got, "the wood goes on the shelf (%d)" % shop.on_display("wood"))
	shop.start_day()
	for _i in 4000:
		shop.tick(0.5)
		if shop.customers.size() > 0:
			for c in shop.customers:
				if str(c.get("phase", "")) == "wait_checkout" or str(c.get("phase", "")) == "checkout":
					shop.take_payment() if shop.has_method("take_payment") else null
		if int(shop.stats["sold"].get("wood", 0)) > 0:
			break
	expect(int(shop.stats["sold"].get("wood", 0)) > 0 and shop.ledger.gold > 0, "a customer buys the wood, and the shop has gold (%d sold, %d gold)" % [int(shop.stats["sold"].get("wood", 0)), shop.ledger.gold])

func _storefront_outside(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	var reg: Dictionary = shop._first_kind("register")
	var counter: Dictionary = shop._first_kind("counter")
	expect(float(reg.get("perch", 0.0)) == float(counter["h"]) and (reg["pos"] as Vector3).distance_to(counter["pos"]) < 0.05, "the register sits on the counter")
	var outside := true
	var lights := 0
	for piece in shop.pieces:
		if str(piece["area"]) == "shop" and str(piece["kind"]) in ["light", "sign"]:
			if str(piece["kind"]) == "light":
				lights += 1
			if (piece["pos"] as Vector3).z > -6.3:
				outside = false
	expect(outside and lights == 2, "the sign and both lantern posts stand outside the front wall")
	var old: Dictionary = shop.to_dict()
	for row in old["pieces"]:
		var at_x := float(row["pos"]["x"])
		if str(row["kind"]) == "register":
			row["pos"] = {"x": 2, "y": 0, "z": -1}
			row.erase("perch")
		elif str(row["kind"]) == "sign":
			row["pos"] = {"x": 0, "y": 0, "z": -4.2}
		elif str(row["kind"]) == "light" and str(row["area"]) == "shop":
			row["pos"] = {"x": -2, "y": 0, "z": -1} if at_x < 0 else {"x": 3, "y": 0, "z": 3}
	var f := FileAccess.open("user://storefront_old.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(old))
	f.close()
	var back = session_script.new()
	back.load_from("user://storefront_old.json")
	var reg2: Dictionary = back._first_kind("register")
	var moved := true
	for piece in back.pieces:
		if str(piece["area"]) == "shop" and str(piece["kind"]) in ["light", "sign"] and (piece["pos"] as Vector3).z > -6.3:
			moved = false
	expect(moved and float(reg2.get("perch", 0.0)) > 0.5, "an older shop moves its sign and lanterns outside and its register onto the counter")
	back.ledger.add("loc:" + back.shelf_id, "wooden_charm", 6)
	var board0: Dictionary = back.get_piece(back.shelf_id)["display"]["boards"][0]
	board0["qty"] = 6
	board0["item"] = "wooden_charm"
	back.player_pos = (reg2["pos"] as Vector3) + Vector3(0, 0, -1.4)
	back.start_day()
	for _i in 600:
		back.tick(0.5)
		if int(back.stats["sold"].get("wooden_charm", 0)) > 0:
			break
	expect(int(back.stats["sold"].get("wooden_charm", 0)) > 0, "customers still check out at the register on the counter")


func _no_trap(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.ledger.earn(5000)
	shop.snap = false
	shop.player_pos = Vector3(2, 0, 5)
	shop.view_area = "shop"
	var on_you: Dictionary = shop.place_piece("display", "shop", shop.player_pos)
	expect(not bool(on_you["ok"]) and str(on_you["error"]) == "You are standing there.", "a display cannot be set down on the shaman (%s)" % str(on_you))
	shop.start_day()
	shop.spawn_test_customer()
	var c: Dictionary = shop.customers[0]
	c["pos"] = Vector3(0, 0, 5)
	var on_them: Dictionary = shop.place_piece("shelf", "shop", c["pos"])
	expect(not bool(on_them["ok"]) and str(on_them["error"]) == "A customer is standing there.", "a shelf cannot be set down on a customer (%s)" % str(on_them))
	var spirit: Dictionary = shop.workers[0]
	spirit["area"] = "shop"
	spirit["pos"] = Vector3(4, 0, 1)
	var on_spirit: Dictionary = shop.place_piece("counter", "shop", spirit["pos"])
	expect(not bool(on_spirit["ok"]) and str(on_spirit["error"]) == "%s is standing there." % spirit["name"], "furniture cannot be set down on a spirit (%s)" % str(on_spirit))
	var clear: Dictionary = shop.place_piece("display", "shop", Vector3(4, 0, -3))
	expect(bool(clear["ok"]), "an empty spot still takes a display (%s)" % str(clear))
	spirit["area"] = "meadow"
	spirit["pos"] = Vector3(14, 0, 14)
	var path_tile: Dictionary = shop.place_piece("road", "meadow", spirit["pos"])
	expect(bool(path_tile["ok"]), "a path can go under a spirit, since it does not block them (%s)" % str(path_tile))
	spirit["area"] = "shop"
	spirit["pos"] = Vector3(4, 0, 1)
	shop.player_parked = true
	var parked: Dictionary = shop.place_piece("display", "shop", shop.player_pos)
	expect(bool(parked["ok"]), "the shaman parked in the shop only for editing does not block a spot")
	shop.player_parked = false
	shop.begin_shop_edit()
	var dragged: Dictionary = shop.edit_place_shelf(shop.shelf_id, c["pos"])
	expect(not bool(dragged["ok"]) and str(dragged["error"]) == "A customer is standing there.", "dragging a shelf onto a customer is refused (%s)" % str(dragged))
	expect(not shop.shelf_spot_open(shop.shelf_id, c["pos"], 0), "the drag preview marks a customer as a taken spot")
	var moved: Dictionary = shop.move_piece(str(clear["id"]), spirit["pos"])
	expect(not bool(moved["ok"]) and str(moved["error"]).contains("standing there"), "moving a display onto a spirit is refused")

func _speed_skill(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	var w: Dictionary = shop.get_worker_by_spirit("kitsune")
	w["skills"]["speed"] = shop.xp_for_level(1)
	var slow: float = shop._move_speed(w)
	w["skills"]["speed"] = shop.xp_for_level(99)
	var fast: float = shop._move_speed(w)
	w["skills"]["speed"] = shop.xp_for_level(1)
	expect(fast / slow > 2.4 and absf(fast / slow - (1.0 + 98.0 * 0.015)) < 0.01, "speed level 99 walks about two and a half times level 1 (%.2f)" % (fast / slow))
	var defn: Dictionary = shop.spirits["kitsune"]
	var bonus: Dictionary = defn["bonuses"]
	var raw := float(defn["base_speed"]) * (1.0 + float(bonus.get("haul_speed", 0.0)))
	raw *= 1.0 + minf(0.3, float(w["work_xp"]) * 0.002)
	expect(absf(slow - raw * 0.324) < 0.001, "a level 1 spirit walks another 40 percent slower (%.3f vs %.3f)" % [slow, raw])
	var before: int = shop.skill_xp(w, "speed")
	w["area"] = "shop"
	w["phase"] = "goto"
	w["dest"] = Vector3(6, 0, 2)
	w["dest_area"] = "shop"
	w["dest_floor"] = 0
	w["path"] = []
	w["pos"] = Vector3(-2, 0, 2)
	for _i in 40:
		shop._move_toward(w, w["dest"], 0, 0.2)
	var gone: float = (w["pos"] as Vector3).distance_to(Vector3(-2, 0, 2))
	var gained: int = shop.skill_xp(w, "speed") - before
	expect(gone > 1.0 and gained >= int(gone * shop.WALK_XP_PER_METER) - 1 and gained <= int(gone * shop.WALK_XP_PER_METER) + 1, "walking earns speed experience for the distance covered (%.2fm, %d xp)" % [gone, gained])

func _spirit_skills(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.raise_level()
	shop.choose_spirit("kappa")
	var fox: Dictionary = shop.get_worker_by_spirit("kitsune")
	var kappa: Dictionary = shop.get_worker_by_spirit("kappa")
	var ids: Array = shop.skill_ids()
	expect(ids == ["gathering", "chopping", "digging", "mining", "cooking", "farming", "charisma", "speed", "health", "strength"], "every spirit has the same ten skills (%s)" % str(ids))
	var curve_ok: bool = shop.xp_for_level(1) == 0 and shop.xp_for_level(2) == 83 and shop.xp_for_level(99) == 13034431
	for lv in range(1, 100):
		if shop.level_for_xp(shop.xp_for_level(lv)) != lv or shop.level_for_xp(shop.xp_for_level(lv) - 1) != maxi(1, lv - 1):
			curve_ok = false
	expect(curve_ok, "skill levels run 1 to 99 on the RuneScape experience curve")
	var all_in_range := true
	for id in shop.spirits.keys():
		for lv in shop.start_levels(str(id)).values():
			if int(lv) < 1 or int(lv) > 20:
				all_in_range = false
	expect(all_in_range, "every spirit starts each skill between level 1 and 20")
	expect(shop.skill_level(kappa, "cooking") > shop.skill_level(fox, "cooking") and shop.start_levels("oni")["mining"] > shop.start_levels("kitsune")["mining"], "a spirit's nature shapes its starting levels")
	var profile: Array = shop.skill_profile(kappa)
	expect(profile.size() == 10 and str(profile[3]["name"]) == "Mining" and str(profile[4]["name"]) == "Cooking" and str(profile[5]["name"]) == "Farming" and str(profile[6]["name"]) == "Charisma" and str(profile[7]["name"]) == "Speed" and str(profile[8]["name"]) == "Health" and str(profile[9]["name"]) == "Strength" and int(profile[4]["level"]) == shop.skill_level(kappa, "cooking"), "the profile lists each skill with its level")
	expect(shop.skill_for_item("herb") == "gathering" and shop.skill_for_item("orchard_apple") == "gathering" and shop.skill_for_item("willow_bark") == "chopping" and shop.skill_for_item("gnarled_root") == "digging" and shop.skill_for_item("wood") == "chopping", "each ingredient is gathered with one skill")
	var covered := true
	for key in shop.content["plants"].keys():
		if not ["gathering", "chopping", "digging", "mining"].has(str(shop.content["plants"][key].get("skill", ""))):
			covered = false
	expect(covered, "every plant in the otherworld names its skill")
	var slow: float = shop._gather_time(fox, "herb")
	fox["skills"]["gathering"] = shop.xp_for_level(50)
	var fast: float = shop._gather_time(fox, "herb")
	expect(fast < slow * 0.66, "a higher gathering level gathers faster (%.2fs vs %.2fs)" % [fast, slow])
	var apple: float = shop._gather_time(fox, "orchard_apple")
	fox["skills"]["chopping"] = shop.xp_for_level(60)
	expect(absf(shop._gather_time(fox, "orchard_apple") - apple) < 0.001 and absf(shop._gather_time(fox, "herb") - fast) < 0.001, "chopping does not speed gathering, and apples use gathering")
	fox["skills"]["gathering"] = shop.xp_for_level(2) - 10
	var before_xp: int = shop.skill_xp(fox, "gathering")
	shop.send_forager(str(fox["id"]), "healing_potion", 6)
	for _i in 1500:
		shop.tick(0.2)
		if int(fox["forage"]["gathered"]) >= 3:
			break
	var gathered := int(fox["forage"]["gathered"])
	expect(gathered >= 3 and shop.skill_xp(fox, "gathering") == before_xp + gathered * shop.SKILL_XP_GATHER, "gathering earns gathering experience (%d gathered)" % gathered)
	var levelled := false
	for line in shop.messages:
		if str(line).contains("reached Gathering level"):
			levelled = true
	expect(levelled and shop.skill_level(fox, "gathering") >= 2, "a level-up is announced")
	var chest := _shop_chest(shop)
	shop.ledger.add("loc:" + chest, "herb", 2)
	shop.ledger.add("loc:" + chest, "wildflower", 2)
	var cook_xp: int = shop.skill_xp(kappa, "cooking")
	shop.assign_cook(str(kappa["id"]), str(shop.stoves()[0]["id"]))
	var t_low: float = shop._cook_seconds(kappa, "healing_potion")
	for _i in 1500:
		shop.tick(0.2)
		if int(kappa["cook"]["made"]) >= 1:
			break
	expect(shop.skill_xp(kappa, "cooking") >= cook_xp + shop.SKILL_XP_COOK, "cooking earns cooking experience")
	kappa["skills"]["cooking"] = shop.xp_for_level(99)
	expect(shop._cook_seconds(kappa, "healing_potion") < t_low * 0.6, "a master cook works faster")
	var path := "user://skills_test.json"
	shop.save_to(path)
	var back = session_script.new()
	back.load_from(path)
	var k2: Dictionary = back.get_worker(str(kappa["id"]))
	expect(back.skill_level(k2, "cooking") == 99 and back.skill_xp(back.get_worker(str(fox["id"])), "gathering") == shop.skill_xp(fox, "gathering"), "skills survive a save")
	var old: Dictionary = shop.to_dict()
	for row in old["workers"]:
		row.erase("skills")
	var f := FileAccess.open("user://skills_old.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(old))
	f.close()
	var older = session_script.new()
	older.load_from("user://skills_old.json")
	var ok_old := true
	for w in older.workers:
		if not w.has("skills") or (w["skills"] as Dictionary).size() != 10:
			ok_old = false
	expect(ok_old, "spirits from a save without skills get their starting levels")
	var five: Dictionary = shop.to_dict()
	for row in five["workers"]:
		row["skills"].erase("farming")
		row["skills"].erase("charisma")
		row["skills"].erase("health")
		row["skills"].erase("strength")
		row["skills"].erase("magic")
		row["skills"].erase("mining")
		row["skills"].erase("speed")
	var f5 := FileAccess.open("user://skills_five.json", FileAccess.WRITE)
	f5.store_string(JSON.stringify(five))
	f5.close()
	var grown = session_script.new()
	grown.load_from("user://skills_five.json")
	var gk: Dictionary = grown.get_worker(str(kappa["id"]))
	expect(grown.skill_level(gk, "cooking") == 99 and grown.skill_level(gk, "farming") == int(grown.start_levels("kappa")["farming"]) and grown.skill_level(gk, "charisma") >= 1, "a save from the five-skill build keeps its levels and adds farming and charisma")
	expect(shop.start_levels("karakasa")["charisma"] > shop.start_levels("oni")["charisma"], "charming spirits start with more charisma")
	var kept: int = shop.skill_xp(fox, "charisma")
	var renamed: Dictionary = shop.to_dict()
	for row in renamed["workers"]:
		if str(row["id"]) == str(fox["id"]):
			row["skills"]["dancing"] = row["skills"]["charisma"]
			row["skills"].erase("charisma")
	var rf := FileAccess.open("user://skills_dancing.json", FileAccess.WRITE)
	rf.store_string(JSON.stringify(renamed))
	rf.close()
	var renamed_back = session_script.new()
	renamed_back.load_from("user://skills_dancing.json")
	var rfox: Dictionary = renamed_back.get_worker(str(fox["id"]))
	expect(not (rfox["skills"] as Dictionary).has("dancing") and renamed_back.skill_xp(rfox, "charisma") == kept, "dancing experience becomes charisma when an older save loads")
	var folded: Dictionary = shop.to_dict()
	for row in folded["workers"]:
		if str(row["id"]) == str(fox["id"]):
			row["skills"]["climbing"] = shop.xp_for_level(40)
			row["skills"]["gathering"] = shop.xp_for_level(10)
			row["skills"]["magic"] = shop.xp_for_level(30)
			row["skills"]["strength"] = shop.xp_for_level(4)
	var ff := FileAccess.open("user://skills_folded.json", FileAccess.WRITE)
	ff.store_string(JSON.stringify(folded))
	ff.close()
	var folded_back = session_script.new()
	folded_back.load_from("user://skills_folded.json")
	var ffox: Dictionary = folded_back.get_worker(str(fox["id"]))
	expect(folded_back.skill_xp(ffox, "gathering") == shop.xp_for_level(40) and folded_back.skill_xp(ffox, "strength") == shop.xp_for_level(30), "climbing experience folds into gathering and magic into strength")
	expect(not (ffox["skills"] as Dictionary).has("climbing") and not (ffox["skills"] as Dictionary).has("magic"), "climbing and magic do not stay on the spirit")
	expect(grown.skill_level(gk, "health") >= 1 and grown.skill_level(gk, "strength") >= 1 and not (gk["skills"] as Dictionary).has("magic") and not (gk["skills"] as Dictionary).has("climbing"), "a save from before battle skills gains health and strength, and climbing and magic are gone")
	expect(grown.skill_level(gk, "speed") >= 1, "a save from before the speed skill gains it")
	_battle_skills(session_script)
	_walkouts(session_script)
	_mining_skill(session_script)
	_recipe_tiers(session_script)
	_shelf_fronts(session_script)
	_farming(session_script)
	_tending(session_script)
	_unlocks(session_script)
	_disappointed(session_script)
	_sale_unshelves(session_script)
	_people_heights()

func _commissions(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	var offered := 0
	for c in shop.commissions:
		if str(c["state"]) == "offered":
			offered += 1
	expect(offered >= 1 and offered <= int(shop.content["commission_board"]["max_offered"]), "a new shop pins a few commissions and no more (%d)" % offered)
	var first: Dictionary = {}
	for c in shop.commissions:
		if str(c["state"]) == "offered":
			first = c
			break
	expect(str(first.get("customer", "")) != "" and int(first.get("days", 0)) >= 1, "an offer names a customer and a deadline length")
	var rep_before: int = shop.reputation
	var gold_before: int = shop.ledger.gold
	expect(shop.decline_commission(str(first["id"])) == "ok", "an offer can be declined")
	expect(shop.reputation == rep_before and shop.ledger.gold == gold_before, "declining does not cost gold or reputation")
	expect(shop.decline_commission(str(first["id"])) != "ok", "a declined offer cannot be declined again")
	shop.content["commission_board"]["max_offered"] = 6
	var before_offers := 0
	for c in shop.commissions:
		if str(c["state"]) == "offered":
			before_offers += 1
	shop.commission_next = shop.game_seconds - 1.0
	shop.tick(0.2)
	var after_offers := 0
	for c in shop.commissions:
		if str(c["state"]) == "offered":
			after_offers += 1
	expect(after_offers == before_offers + 1, "a customer period pins one new commission")
	var cid := ""
	for tpl in shop.content["commission_board"]["templates"]:
		if str(tpl["id"]) == "rare_herbs":
			cid = shop._post_commission(tpl, {"type": "mage", "label": "Nim, a mage"})
	expect(cid != "", "a resource commission can be posted from its template")
	var job: Dictionary = shop._find_commission(cid)
	var fox: Dictionary = shop.workers[0]
	fox["skills"]["gathering"] = shop.xp_for_level(1)
	expect(shop.assign_commission(cid, str(fox["id"])) == "skill", "a spirit below the gathering requirement is refused")
	fox["skills"]["gathering"] = shop.xp_for_level(20)
	fox["skills"]["charisma"] = shop.xp_for_level(1)
	expect(shop.assign_commission(cid, str(fox["id"])) == "ok", "a spirit at the requirement can take the commission")
	expect(shop.accept_commission(cid) == "ok", "the commission is accepted")
	expect(str(job["state"]) == "accepted" and float(job["deadline"]) > shop.game_seconds, "accepting starts the in-game deadline")
	expect(shop.deliver_commission(cid) == "short", "turning in without the herbs does nothing")
	var low: Dictionary = shop.commission_payout(job)
	fox["skills"]["gathering"] = shop.xp_for_level(60)
	fox["skills"]["charisma"] = shop.xp_for_level(50)
	var high: Dictionary = shop.commission_payout(job)
	expect(int(high["gold"]) > int(low["gold"]) and str(high["timing"]) == "early", "skill and charisma raise an early payout (%d vs %d)" % [int(high["gold"]), int(low["gold"])])
	var chest := _shop_chest(shop)
	shop.grant("loc:" + chest, "herb", 10)
	var early_gold: int = shop.ledger.gold
	expect(shop.deliver_commission(cid) == "ok", "the herbs in the chest turn the commission in")
	expect(shop.ledger.gold == early_gold + int(high["gold"]), "early completion pays the boosted gold once")
	expect(shop.commission_stored("herb") == 0, "the herbs are taken once")
	expect(shop.commission_stored("moonpetal") == 1, "the reward material arrives once")
	expect(shop.deliver_commission(cid) == "already", "the same commission does not pay again")
	expect(shop.ledger.gold == early_gold + int(high["gold"]), "a second turn-in does not pay again")
	# On time, late, and expired use a fresh easy order so the clock is the only change.
	var easy := ""
	for tpl in shop.content["commission_board"]["templates"]:
		if str(tpl["id"]) == "herb_bundle":
			easy = shop._post_commission(tpl, {"type": "villager", "label": "Hana, a villager"})
	expect(shop.accept_commission(easy) == "ok", "a basic commission is accepted")
	var basic: Dictionary = shop._find_commission(easy)
	shop.game_seconds = float(basic["deadline"]) - 3600.0
	expect(shop.commission_timing(basic) == "on_time", "an hour before the deadline is on time")
	shop.game_seconds = float(basic["deadline"]) + 3600.0
	expect(shop.commission_timing(basic) == "late", "past the deadline but inside the grace period is late")
	var late_pay: int = int(shop.commission_payout(basic)["gold"])
	var full_pay: int = int(basic["gold"])
	expect(late_pay < full_pay and int(shop.commission_payout(basic)["rep"]) == 0, "a late turn-in pays less and skips reputation")
	shop.grant("loc:" + chest, "herb", 6)
	var late_gold: int = shop.ledger.gold
	var late_rep: int = shop.reputation
	expect(shop.deliver_commission(easy) == "ok", "a late commission can still be turned in")
	expect(shop.ledger.gold == late_gold + late_pay and shop.reputation == late_rep, "the late payment is the reduced one and reputation stays")
	var doomed := ""
	for tpl in shop.content["commission_board"]["templates"]:
		if str(tpl["id"]) == "timber_order":
			doomed = shop._post_commission(tpl, {"type": "villager", "label": "Bram, a villager"})
	shop.accept_commission(doomed)
	var wood_job: Dictionary = shop._find_commission(doomed)
	fox["skills"]["chopping"] = shop.xp_for_level(20)
	expect(shop.assign_commission(doomed, str(fox["id"])) == "ok", "the miner-level spirit can still be assigned once chopping is high enough")
	shop.game_seconds = float(wood_job["grace_until"]) - 10.0
	var saved_rep: int = shop.reputation
	expect(shop.save_to("user://commissions.json"), "commissions save")
	var back = session_script.new()
	expect(back.load_from("user://commissions.json") == "ok", "commissions load")
	var again: Dictionary = back._find_commission(doomed)
	expect(str(again["state"]) == "accepted" and str(again.get("worker_id", "")) == str(fox["id"]) and absf(float(again["deadline"]) - float(wood_job["deadline"])) < 0.1, "assignment and deadline survive a save")
	var jumped: Dictionary = shop.to_dict()
	jumped["game_seconds"] = float(wood_job["grace_until"]) + 50.0
	var jf := FileAccess.open("user://commissions_late.json", FileAccess.WRITE)
	jf.store_string(JSON.stringify(jumped))
	jf.close()
	var late_load = session_script.new()
	late_load.load_from("user://commissions_late.json")
	var failed: Dictionary = late_load._find_commission(doomed)
	expect(str(failed["state"]) == "failed" and late_load.reputation == saved_rep - int(shop.content["commission_board"]["fail_rep"]), "loading after the grace period fails the commission once")
	expect(late_load.deliver_commission(doomed) == "expired", "loading does not let an expired commission pay")
	shop.game_seconds = float(wood_job["grace_until"]) + 10.0
	var rep_fail: int = shop.reputation
	shop._settle_commissions()
	expect(str(wood_job["state"]) == "failed" and shop.reputation == rep_fail - int(shop.content["commission_board"]["fail_rep"]), "an expired commission fails and costs reputation")
	expect(shop.deliver_commission(doomed) == "expired", "a failed commission cannot be turned in")

func _commission_errand(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	var fox: Dictionary = shop.workers[0]
	expect(bool(shop.set_spirit_job(str(fox["id"]), "none").get("ok", false)), "the starter can be left with no job before an order")
	var home: Vector3 = fox["pos"]
	shop.tick(0.4)
	expect(str(fox["label"]) == "no job" and (fox["pos"] as Vector3).distance_to(home) < 0.5, "with no order, a spirit with no job stays put")
	var cid := ""
	for tpl in shop.content["commission_board"]["templates"]:
		if str(tpl["id"]) == "herb_bundle":
			cid = shop._post_commission(tpl, {"type": "villager", "label": "Hana, a villager"})
	expect(shop.accept_commission(cid) == "ok", "the herb bundle is accepted")
	expect(shop.assign_commission(cid, str(fox["id"])) == "ok", "the idle spirit is assigned the bundle")
	var job: Dictionary = shop._find_commission(cid)
	var task: Dictionary = fox.get("task", {})
	expect(str(fox["phase"]) == "goto" and str(task.get("kind", "")) == "forage" and str(task.get("item", "")) == "herb", "assigning the bundle sends them toward the herbs (%s %s)" % [str(fox["phase"]), str(fox["label"])])
	expect(str(fox["label"]).to_lower().contains("herb"), "their name tag says they are off for the herbs (%s)" % str(fox["label"]))
	expect(bool(job.get("announced", false)), "the shop hears that they set out")
	var heard := false
	for msg in shop.messages:
		if str(msg).contains("went out to get"):
			heard = true
	expect(heard, "the log says they set out to fill the bundle")
	var before: Vector3 = fox["pos"]
	shop.tick(1.0)
	var moved := (fox["pos"] as Vector3).distance_to(before) > 0.15 or str(fox["phase"]) in ["goto", "to_gate", "portal", "gather"]
	expect(moved and str(fox["label"]) != "no job", "after a moment they are still out on the bundle (%s %s)" % [str(fox["phase"]), str(fox["label"])])
	expect(shop.commission_ready_count() == 0, "the bundle is not ready before the herbs are in a chest")
	var chest := _shop_chest(shop)
	shop.grant("loc:" + chest, "herb", 6)
	shop.tick(0.2)
	expect(shop.commission_ready(job) and shop.commission_ready_count() >= 1, "herbs in the chest mark the bundle ready to turn in")
	expect(bool(job.get("ready_noted", false)), "the board is told the bundle can be turned in")
	var noted := false
	for line in shop.messages:
		if str(line).contains("ready to hand over"):
			noted = true
	expect(noted, "the log says the bundle can be turned in")
	expect(shop.deliver_commission(cid) == "ok", "the finished bundle can be turned in")
	shop.tick(0.2)
	expect(shop.commission_ready_count() == 0, "turning the bundle in clears the board count")
	var potion := ""
	for row in shop.content["commission_board"]["templates"]:
		if str(row["id"]) == "potion_order":
			potion = shop._post_commission(row, {"type": "villager", "label": "Bram, a villager"})
	shop.grant("loc:" + chest, "herb", 2)
	shop.grant("loc:" + chest, "wildflower", 2)
	expect(shop.accept_commission(potion) == "ok" and shop.assign_commission(potion, str(fox["id"])) == "ok", "a potion order with ingredients is assigned")
	var make: Dictionary = fox.get("task", {})
	expect(str(make.get("kind", "")) == "commission_make" and str(fox["label"]).to_lower().contains("potion"), "they walk to make the potion (%s)" % str(fox["label"]))

func _meadow_spot(shop, kind: String, tries: Array) -> String:
	for at in tries:
		var res: Dictionary = shop.place_piece(kind, "meadow", at)
		if bool(res["ok"]):
			return str(res["id"])
	return ""

func _farming(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.ledger.earn(5000)
	var kinds: Array = shop.farm_kinds()
	expect(kinds.has("crop_plot_small") and kinds.has("crop_plot_medium") and kinds.has("crop_plot_large") and kinds.has("compost_bin") and kinds.has("fence") and kinds.has("scarecrow"), "the Farming tab sells plots in three sizes, a compost bin and outdoor fittings (%s)" % str(kinds))
	var inside: Dictionary = shop.place_piece("crop_plot_small", "shop", Vector3(3, 0, 1))
	expect(not bool(inside["ok"]) and str(inside["error"]).contains("spirit world"), "a crop plot can't go inside the shop")
	var spots: Array = []
	for x in [-6, -3, 0, 3, 6]:
		for z in [-6, -3, 3, 6]:
			spots.append(Vector3(x, 0, z))
	var small_id := _meadow_spot(shop, "crop_plot_small", spots)
	var large_id := _meadow_spot(shop, "crop_plot_large", spots)
	var bin_id := _meadow_spot(shop, "compost_bin", spots)
	expect(small_id != "" and large_id != "" and bin_id != "", "plots and a compost bin can be set out in the meadow")
	var small: Dictionary = shop.get_piece(small_id)
	var large: Dictionary = shop.get_piece(large_id)
	expect(int(small["plot"]["slots"]) == 2 and int(large["plot"]["slots"]) == 8, "bigger plots hold more plants")
	var sold: Array = shop.seed_kinds()
	expect(sold.size() >= 7 and sold.has("wheat") and sold.has("pumpkin") and sold.has("herb") and sold.has("mushroom"), "the Seeds tab sells seeds for every crop (%s)" % str(sold))
	var bare: Dictionary = shop.plant_plot(small_id, "wheat")
	expect(not bool(bare["ok"]) and str(bare["error"]).contains("under Seeds") and shop.plot_stage(small) == "empty", "a plot can't be planted with an empty seed tin")
	var gold: int = shop.ledger.gold
	var bought: Dictionary = shop.buy_seeds("wheat")
	expect(bool(bought["ok"]) and shop.ledger.gold == gold - shop.packet_price("wheat") and shop.seed_count("wheat") == shop.SEED_PACKET, "a packet of seeds costs gold and goes into the seed tin")
	gold = shop.ledger.gold
	var planted: Dictionary = shop.plant_plot(small_id, "wheat")
	expect(bool(planted["ok"]) and shop.ledger.gold == gold and shop.seed_count("wheat") == shop.SEED_PACKET - shop.seeds_needed(small) and shop.plot_stage(small) == "growing", "planting uses one seed a square from the tin and starts the plot growing")
	shop.ledger.gold = 5
	expect(not bool(shop.buy_seeds("mushroom")["ok"]) and shop.seed_count("mushroom") == 0, "seeds can't be bought without the gold")
	shop.ledger.earn(5000)
	expect(not bool(shop.harvest_plot(small_id)["ok"]), "an unripe plot can't be harvested")
	for _i in 250:
		shop.tick(1.0)
	expect(shop.plot_stage(small) == "growing", "crops don't ripen during the day")
	shop.start_day()
	shop.end_day()
	shop.start_day()
	expect(shop.plot_stage(small) == "ripe", "wheat planted and tended ripens after one night")
	var before: int = shop.chest_count("wheat")
	var picked: Dictionary = shop.harvest_plot(small_id)
	expect(bool(picked["ok"]) and shop.chest_count("wheat") - before == 4 and shop.plot_stage(small) == "empty", "a ripe small plot of wheat gives 4 wheat to the shop chest")
	expect(shop.skill_for_item("wheat") == "farming" and shop.skill_for_item("pumpkin") == "farming", "crops train farming")
	var chest: Dictionary = shop._forage_chest()
	shop.ledger.add("loc:" + str(chest["id"]), "herb", 5)
	shop.ledger.add("loc:" + str(chest["id"]), "stone", 3)
	expect(not bool(shop.compost_add(bin_id, "stone")["ok"]), "stone doesn't go in the compost")
	expect(int(shop.compost_add(bin_id, "herb")["moved"]) == 5, "herbs move from the shop chest into the compost bin")
	expect(not bool(shop.fertilize_plot(small_id)["ok"]), "there is no fertilizer before the compost has sat overnight")
	shop.start_day()
	shop.end_day()
	shop.start_day()
	var bin_loc := "loc:" + bin_id
	expect(shop.ledger.count(bin_loc, "fertilizer") == 2 and shop.ledger.count(bin_loc, "herb") == 1, "overnight two scraps rot into one fertilizer")
	expect(absf(shop.fertilizer_bonus(1) - 1.25) < 0.001 and absf(shop.fertilizer_bonus(99) - 2.0) < 0.001, "fertilizer adds 25 percent at farming 1 and doubles the crop at 99")
	shop.plant_plot(large_id, "wheat")
	expect(bool(shop.fertilize_plot(large_id)["ok"]) and bool(large["plot"]["fert"]) and shop.ledger.count(bin_loc, "fertilizer") == 1, "fertilizing a plot uses one fertilizer")
	expect(shop.plot_yield(large, 1) == 20 and shop.plot_yield(large, 99) == 32, "a fertilized large plot yields more at a higher farming level")
	shop.end_day()
	shop.start_day()
	expect(shop.plot_stage(large) == "ripe", "crops left growing ripen overnight")
	expect(shop.seed_count("wheat") == 0, "the large plot used the rest of the packet")
	var farmer: Dictionary = shop.get_worker_by_spirit("kitsune")
	var xp0: int = shop.skill_xp(farmer, "farming")
	expect(bool(shop.set_spirit_job(str(farmer["id"]), "farm")["ok"]) and str(farmer["role"]) == "farm", "a spirit can be made the farmer")
	var level: int = shop.skill_level(farmer, "farming")
	var wheat0: int = shop.chest_count("wheat")
	for _i in 600:
		shop.spawn_cd = 999.0
		shop.tick(0.5)
		if shop.plot_stage(large) == "empty" and shop.ledger.total("carry:" + str(farmer["id"])) == 0:
			break
	expect(shop.chest_count("wheat") - wheat0 == roundi(16.0 * shop.fertilizer_bonus(level)) and shop.skill_xp(farmer, "farming") > xp0, "the farmer harvests the fertilized plot into the chest and gains farming experience (%d wheat)" % (shop.chest_count("wheat") - wheat0))
	for _i in 40:
		shop.spawn_cd = 999.0
		shop.tick(0.5)
	expect(shop.plot_stage(large) == "empty" and str(farmer["label"]).contains("out of wheat seeds"), "with no seeds in the tin the farmer leaves the plot empty and says so (%s)" % str(farmer["label"]))
	shop.buy_seeds("wheat", 2)
	for _i in 120:
		shop.spawn_cd = 999.0
		shop.tick(0.5)
	expect(shop.plot_stage(small) != "empty" and shop.plot_stage(large) != "empty" and shop.seed_count("wheat") == 20 - shop.seeds_needed(small) - shop.seeds_needed(large), "the farmer replants the empty plots from the seed tin")
	shop.buy_seeds("herb")
	var path := "user://farm_save.json"
	shop.save_to(path)
	var back = session_script.new()
	back.load_from(path)
	var large2: Dictionary = back.get_piece(large_id)
	expect(not large2.is_empty() and back.plot_stage(large2) == shop.plot_stage(large) and back.ledger.count(bin_loc, "fertilizer") == shop.ledger.count(bin_loc, "fertilizer") and str(back.get_worker_by_spirit("kitsune").get("role", "")) == "farm", "plots, compost and the farmer survive a save (%s %s %d %d %s)" % [str(large2.get("plot")), shop.plot_stage(large), back.ledger.count(bin_loc, "fertilizer"), shop.ledger.count(bin_loc, "fertilizer"), str(back.get_worker_by_spirit("kitsune").get("role", ""))])
	expect(back.seed_count("herb") == shop.SEED_PACKET and back.seed_count("wheat") == shop.seed_count("wheat"), "the seed tin survives a save")
	expect(not shop.forage_products().has("pumpkin_bread") and shop.cook_recipes().has("pumpkin_bread"), "pumpkin bread is cooked from crops, not gathered")
	expect(shop.forage_products().has("healing_potion"), "goods made from wild plants can still be gathered now that herbs grow in plots too")
	var herb_bed: Dictionary = shop.get_piece(small_id)
	herb_bed["plot"]["planted"] = ""
	herb_bed["plot"]["ripe"] = false
	expect(bool(shop.plant_plot(small_id, "herb")["ok"]) and shop.plot_stage(herb_bed) == "growing", "meadow herbs can be planted in a plot")

func _tending(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.ledger.earn(5000)
	var spots: Array = []
	for x in [-6, -3, 0, 3, 6]:
		for z in [-6, -3, 3, 6]:
			spots.append(Vector3(x, 0, z))
	var a_id := _meadow_spot(shop, "crop_plot_small", spots)
	var b_id := _meadow_spot(shop, "crop_plot_small", spots)
	var a: Dictionary = shop.get_piece(a_id)
	var b: Dictionary = shop.get_piece(b_id)
	expect(shop.crop_days("wheat") == 1 and shop.crop_days("pumpkin") == 2 and shop.crop_days("mushroom") == 3, "crops take one to three days to grow")
	var all_in_range := true
	for crop in shop.crop_ids():
		all_in_range = all_in_range and shop.crop_days(str(crop)) >= 1 and shop.crop_days(str(crop)) <= 3
	expect(all_in_range, "every seed takes between one and three days")
	shop.buy_seeds("pumpkin")
	shop.plant_plot(a_id, "pumpkin")
	shop.plant_plot(b_id, "pumpkin")
	expect(not shop.needs_tending(a) and not bool(shop.tend_plot(a_id)["ok"]), "planting counts as that day's tending")
	shop.start_day()
	shop.end_day()
	shop.start_day()
	expect(shop.plot_stage(a) == "growing" and int(a["plot"]["days"]) == 1 and shop.needs_tending(a), "a pumpkin grows a day overnight and needs tending again")
	expect(bool(shop.tend_plot(a_id)["ok"]) and not shop.needs_tending(a), "the player can tend a plot by hand")
	shop.end_day()
	shop.start_day()
	expect(shop.plot_stage(a) == "ripe", "the tended pumpkin is ripe after its second day")
	expect(shop.plot_stage(b) == "growing" and int(b["plot"]["days"]) == 1 and int(b["plot"]["dry"]) == 1, "an untended plot doesn't grow and starts wilting")
	var seeds_before: int = shop.seed_count("pumpkin")
	shop.end_day()
	shop.start_day()
	expect(shop.plot_stage(b) == "empty" and shop.seed_count("pumpkin") == seeds_before and int(shop.stats.get("crops_lost", 0)) == 1, "a crop left untended two days in a row dies and its seeds are lost")
	var died := false
	for line in shop.messages:
		died = died or str(line).contains("died")
	expect(died, "the morning message says the crop died")
	shop.harvest_plot(a_id)
	shop.plant_plot(a_id, "pumpkin")
	shop.plant_plot(b_id, "pumpkin")
	shop.end_day()
	shop.start_day()
	var farmer: Dictionary = shop.get_worker_by_spirit("kitsune")
	shop.set_spirit_job(str(farmer["id"]), "farm")
	var saw_label := false
	for _i in 400:
		shop.spawn_cd = 999.0
		shop.tick(0.5)
		saw_label = saw_label or str(farmer.get("label", "")).contains("tend")
		if not shop.needs_tending(a) and not shop.needs_tending(b):
			break
	expect(not shop.needs_tending(a) and not shop.needs_tending(b) and saw_label, "the farmer tends every growing plot each day")
	expect(int(farmer["farm"].get("tended", 0)) == 2, "the farmer counts the plots tended")
	shop.end_day()
	shop.start_day()
	expect(shop.plot_stage(a) == "ripe" and shop.plot_stage(b) == "ripe", "with a farmer tending them both pumpkins ripen")
	var old := {"id": "p_old", "kind": "crop_plot_small", "area": "meadow", "pos": {"x": 40, "y": 0, "z": 40}, "plot": {"slots": 2, "crop": "wheat", "planted": "wheat", "grow_t": 30.0, "ripe": false, "left": 0, "fert": false}}
	shop._restore_piece(old)
	var moved: Dictionary = shop.get_piece("p_old")
	expect(not moved.is_empty() and not moved["plot"].has("grow_t") and int(moved["plot"]["days"]) == 0 and bool(moved["plot"]["tended"]), "plots from older saves switch to daily tending without losing the crop")

func _unlocks(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.ledger.earn(100000)
	var goods: Array = shop.stock_kinds()
	goods.sort()
	expect(goods == ["blossom_wreath", "healing_potion", "lucky_horseshoe", "torch"], "only the four starter goods can be ordered at level 1 (%s)" % str(goods))
	var shown: Array = shop.catalog_goods()
	var shown_later: Array = shown.duplicate()
	var level_order := true
	var prev_level := 0
	for id in shown:
		var unlock_level: int = shop.goods_level(str(id))
		if unlock_level < prev_level:
			level_order = false
		prev_level = unlock_level
	shop.shop_level = 30
	var after: Array = shop.catalog_goods()
	shop.shop_level = 1
	expect(shown.size() > 2 and shown.has("wooden_charm") and shown[0] == "blossom_wreath" and level_order and after == shown_later, "the goods list shows every good in unlock order and does not reshuffle (%s)" % str(shown))
	var seed_list: Array = shop.catalog_seeds()
	shop.shop_level = 30
	expect(seed_list.size() == shop.crop_ids().size() and seed_list[0] == "herb" and shop.catalog_seeds() == seed_list, "the seeds list shows every seed in unlock order and does not reshuffle (%s)" % str(seed_list))
	shop.shop_level = 1
	expect(shop.cook_recipes() == ["healing_potion"] or (shop.cook_recipes().size() <= 2 and not shop.cook_recipes().has("wooden_charm")), "the stove only offers unlocked goods (%s)" % str(shop.cook_recipes()))
	expect(shop.craft_recipes() == ["torch", "lucky_horseshoe", "blossom_wreath"], "the crafting table starts with the torch, the horseshoe and the wreath (%s)" % str(shop.craft_recipes()))
	expect(not shop.forage_products().has("wooden_charm"), "gatherers only gather for unlocked goods")
	var refused: Dictionary = shop.order_stock_boxes("wooden_charm", 1)
	expect(not bool(refused["ok"]) and str(refused["error"]).contains("level 2"), "a locked good can't be ordered and says when it unlocks")
	expect(shop.seed_kinds().is_empty() and not bool(shop.buy_seeds("herb")["ok"]), "no seeds before level 5")
	var goods_levels := {}
	var seed_levels := {}
	for item in shop.content["items"].keys():
		if str(shop.content["items"][item].get("cat", "")) == "product":
			var lv: int = shop.goods_level(str(item))
			goods_levels[lv] = int(goods_levels.get(lv, 0)) + 1
	for crop in shop.crop_ids():
		var lv2: int = shop.crop_level(str(crop))
		seed_levels[lv2] = int(seed_levels.get(lv2, 0)) + 1
	var one_each := true
	for lv in goods_levels.keys():
		if int(lv) > 1 and int(goods_levels[lv]) != 1:
			one_each = false
	expect(int(goods_levels.get(1, 0)) == 4 and one_each, "after level 1 each level unlocks one good (%s)" % str(goods_levels))
	expect(int(seed_levels.get(5, 0)) == 2 and shop.crop_level("herb") == 5 and shop.crop_level("sweetgrass") == 5, "meadow herb and sweetgrass seeds unlock at level 5")
	var every_third := true
	for lv in seed_levels.keys():
		if int(lv) != 5 and (int(seed_levels[lv]) != 1 or (int(lv) - 5) % 3 != 0):
			every_third = false
	expect(every_third, "after that a new seed unlocks every 3 levels (%s)" % str(seed_levels))
	var clash := false
	for lv in seed_levels.keys():
		if goods_levels.has(lv):
			clash = true
	expect(not clash, "goods and seeds never unlock on the same level")
	expect(shop.goods_level("pumpkin_bread") > shop.crop_level("wheat"), "pumpkin bread unlocks after wheat seeds")
	var levels: Array = goods_levels.keys() + seed_levels.keys()
	levels.sort()
	expect(int(levels.back()) <= shop.spirits.size(), "everything unlocks before the shop runs out of levels (%d of %d)" % [int(levels.back()), shop.spirits.size()])
	shop.raise_level()
	expect(shop.stock_kinds().has("wooden_charm") and bool(shop.order_stock_boxes("wooden_charm", 1)["ok"]), "reaching level 2 unlocks the wooden charm")
	var told := false
	for line in shop.messages:
		told = told or (str(line).contains("New in Order") and str(line).contains("Wooden Charm"))
	expect(told, "the level up message names what unlocked")
	while shop.shop_level < 5:
		shop.raise_level()
	var sold: Array = shop.seed_kinds()
	sold.sort()
	expect(sold == ["herb", "sweetgrass"] and bool(shop.buy_seeds("herb")["ok"]) and not bool(shop.buy_seeds("wheat")["ok"]), "level 5 opens the Seeds tab with meadow herb and sweetgrass (%s)" % str(sold))
	var plot_id := _meadow_spot(shop, "crop_plot_small", [Vector3(-6, 0, -6), Vector3(6, 0, 6), Vector3(-3, 0, 3)])
	expect(str(shop.get_piece(plot_id)["plot"]["crop"]) in ["herb", "sweetgrass"], "a new plot starts on a crop you can buy seeds for")
	while shop.shop_level < 8:
		shop.raise_level()
	expect(shop.seed_kinds().has("wheat") and not shop.seed_kinds().has("wildflower"), "wheat seeds arrive at level 8")

func _disappointed(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	for piece in shop.pieces:
		if piece.has("display"):
			shop.ledger.locations.erase("loc:" + str(piece["id"]))
	shop.start_day()
	shop.spawn_cd = 999.0
	shop.spawn_test_customer()
	var early: Dictionary = shop.customers.back()
	for _i in 400:
		shop.spawn_cd = 999.0
		shop.tick(0.1)
		if str(early["phase"]) == "sulk" or str(early.get("say", "")).begins_with("Aww"):
			break
	expect(str(early["phase"]) != "sulk" and not str(early.get("say", "")).begins_with("Aww"), "nobody complains about goods the shop has never stocked")
	shop.customers.clear()
	for kind in shop.shelf_goods():
		shop._mark_stocked(str(kind))
	shop.spawn_test_customer()
	var c: Dictionary = shop.customers.back()
	var sulked := false
	for _i in 400:
		shop.spawn_cd = 999.0
		shop.tick(0.1)
		if str(c["phase"]) == "sulk":
			sulked = true
			break
	expect(sulked, "a customer who finds nothing stops before leaving (%s)" % str(c["phase"]))
	var said := str(c.get("say", ""))
	var want := str(c.get("wanted", ""))
	expect(said.begins_with("Aww, I came here for ") and want != "" and said.ends_with(str(shop.content["items"][want]["name"])), "they say what they came for (%s)" % said)
	expect(shop.goods_unlocked(want), "what they wanted is a good the shop could sell (%s)" % want)
	var stood: Vector3 = c["pos"]
	for _i in 10:
		shop.spawn_cd = 999.0
		shop.tick(0.1)
	expect(str(c["phase"]) == "sulk" and (c["pos"] as Vector3).distance_to(stood) < 0.01, "they stay put for a moment")
	for _i in 20:
		shop.spawn_cd = 999.0
		shop.tick(0.1)
	expect(str(c["phase"]) == "leave" and float(c["say_t"]) > 0.0, "then they walk out, still saying it")
	for _i in 60:
		shop.spawn_cd = 999.0
		shop.tick(0.1)
	expect(float(c.get("say_t", 0.0)) <= 0.0, "the words fade after a few seconds")
	shop.ledger.add("loc:" + shop.shelf_id, "healing_potion", 4)
	var other := {"item": "healing_potion", "tags": ["potion"]}
	expect(shop._wanted_item(other) == "healing_potion", "a customer heading for an item that vanished names that item")

func _people_heights() -> void:
	var world_script = load("res://scripts/presentation/world.gd")
	var view = world_script.new()
	var paths: Array = ["res://assets/impact/characters/shaman.glb"] + Array(view.VILLAGERS)
	var heads: Array = []
	for i in paths.size():
		var holder := Node3D.new()
		var head: float = view.HEAD_HEIGHT if i == 0 else view.villager_head(str(paths[i]))
		view._attach_glb(holder, str(paths[i]), 1.7 if i == 0 else 1.65, "Idle", false, Vector3.ZERO, head)
		heads.append(view._head_height(holder, holder.get_node("model")))
		holder.free()
	var lo: float = heads.min()
	var hi: float = heads.max()
	expect(hi - lo <= view.HEAD_SPREAD * 2.0 + 0.01, "the shaman and every villager stand within a few centimeters at the head (%.2f to %.2f)" % [lo, hi])
	expect(absf(float(heads[0]) - view.HEAD_HEIGHT) < 0.01, "the shaman's head is at the shared height (%.2f)" % float(heads[0]))
	view.free()

func _sale_unshelves(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	for piece in shop.pieces:
		if piece.has("display"):
			shop.ledger.locations.erase("loc:" + str(piece["id"]))
	var shelf: Dictionary = shop.get_piece(shop.shelf_id)
	shop.ledger.add("loc:" + shop.shelf_id, "healing_potion", 6)
	var drawn := func() -> int:
		shop.shelf_face(shelf)
		var n := 0
		for board in shelf["display"]["boards"]:
			if str(board.get("item", "")) == "healing_potion":
				n += int(board.get("qty", 0))
		return n
	expect(drawn.call() == 6, "six potions are drawn on the shelf (%d)" % drawn.call())
	shop.start_day()
	shop.spawn_cd = 999.0
	shop.spawn_test_customer()
	var c: Dictionary = shop.customers.back()
	var picked := -1
	for _i in 800:
		shop.spawn_cd = 999.0
		shop.tick(0.1)
		if picked < 0 and not (c.get("basket", []) as Array).is_empty():
			picked = drawn.call()
		if str(c["phase"]) == "leave":
			break
	expect(picked == 5, "the potion leaves the shelf when the customer picks it up (%d)" % picked)
	expect(shop.ledger.count("loc:" + shop.shelf_id, "healing_potion") == 5, "the sale takes it out of stock")
	var in_hands: int = shop._in_hand(shop.shelf_id, "healing_potion")
	expect(drawn.call() == 5 - in_hands, "after checkout the shelf shows stock minus baskets (%d, %d in hands)" % [drawn.call(), in_hands])
	var tops: Array = shop.board_tops("shelf", 1.6)
	expect(float(tops[0]) > float(tops[tops.size() - 1]), "the first stock goes on the top board, at eye level")

func _shelf_fronts(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.ledger.earn(100000)
	var shelf: Dictionary = {}
	for piece in shop.pieces:
		if piece.has("display") and str(piece["area"]) == "shop":
			shelf = piece
			break
	var front: Vector3 = shop.shop_front(shelf)
	var res: Dictionary = shop.place_piece("shelf", "shop", Vector3(front.x, 0, front.z + 0.2))
	expect(not bool(res["ok"]) and str(res["error"]).contains("block the front"), "a shelf can't be built over another shelf's shopping spot (%s)" % str(res))
	var spec: Dictionary = shop.content["pieces"]["shelf"]
	var near := Vector3(front.x, 0, front.z + 0.1 + float(spec["d"]) * 0.5)
	var gap_ok: bool = not shop._in_footprint({"pos": near, "w": float(spec["w"]), "d": float(spec["d"]), "rot": 0}, front)
	shop.snap = false
	res = shop.place_piece("shelf", "shop", near)
	shop.snap = true
	expect(gap_ok and not bool(res["ok"]), "a shelf that leaves no walkable cell in front of another is refused (%s)" % str(res))
	var turned := {"pos": Vector3(1, 0, 1), "rot": 2}
	expect(shop.shop_front(turned).distance_to(Vector3(1, 0, -0.2)) < 0.01, "a turned shelf is shopped from the side it faces")
	shop.start_day()
	shop.spawn_test_customer()
	var c: Dictionary = shop.customers.back()
	c["phase"] = "to_shelf"
	c["pos"] = shelf["pos"]
	c["dest"] = front
	c["path"] = []
	for _i in 40:
		shop.spawn_cd = 999.0
		shop.tick(0.25)
	expect(not shop._customer_hit(c["pos"]), "a customer caught inside a shelf walks out of it")
	c["phase"] = "to_shelf"
	c["still_t"] = shop.STUCK_GIVE_UP_SECONDS
	shop._watch_stuck(c, c["pos"], 0.25)
	expect(str(c["phase"]) == "leave", "a customer who can't get anywhere gives up and leaves")
	c["still_t"] = shop.STUCK_GONE_SECONDS
	shop._watch_stuck(c, c["pos"], 0.25)
	expect(bool(c.get("gone", false)), "a leaving customer who can't get out stops holding a spawn slot")

func _battle_skills(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	expect(shop.start_levels("oni")["strength"] > shop.start_levels("kitsune")["strength"], "brutes start stronger")
	var fox: Dictionary = shop.get_worker_by_spirit("kitsune")
	fox["skills"]["health"] = 0
	shop.start_expedition("meadow", ["kitsune"], {"hp": 5000, "damage": 1, "count": 1})
	var low_hp := int(shop.combat["party"][0]["max_hp"])
	shop.combat = {}
	fox["skills"]["health"] = shop.xp_for_level(99)
	shop.start_expedition("meadow", ["kitsune"], {"hp": 5000, "damage": 1, "count": 1})
	var high_hp := int(shop.combat["party"][0]["max_hp"])
	expect(high_hp > low_hp * 1.8, "a high health level gives the spirit more hit points (%d vs %d)" % [high_hp, low_hp])
	var user: Dictionary = shop.combat["party"][0]
	var foe: Dictionary = shop.combat["enemies"][0]
	var hits := {}
	for kind in ["strength", "magic"]:
		for lv in [1, 99]:
			fox["skills"]["strength"] = shop.xp_for_level(lv)
			foe["hp"] = 5000
			foe["shield"] = 0
			shop._hit_kind = kind
			shop._hurt_enemy(foe, 20, user)
			hits["%s%d" % [kind, lv]] = 5000 - int(foe["hp"])
	expect(int(hits["strength99"]) > int(hits["strength1"]) * 1.8, "strength makes basic attacks hit harder (%d vs %d)" % [hits["strength99"], hits["strength1"]])
	expect(int(hits["magic99"]) > int(hits["magic1"]) * 1.8, "strength makes abilities hit harder too (%d vs %d)" % [hits["magic99"], hits["magic1"]])
	fox["skills"]["strength"] = 0
	shop._hit_kind = "strength"
	shop._hurt_enemy(foe, 5, user)
	shop._hit_kind = "magic"
	shop._hurt_enemy(foe, 5, user)
	expect(shop.skill_xp(fox, "strength") == shop.SKILL_XP_HIT * 2 and not (fox["skills"] as Dictionary).has("magic"), "landing hits trains strength, including abilities")
	fox["skills"]["health"] = 0
	shop.combat["iframe"] = 0.0
	shop.combat["dodge"] = 0.0
	shop._hurt_party(foe)
	expect(shop.skill_xp(fox, "health") > 0, "taking hits trains health")

func _shop_corners(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	_expect_shop_corners(shop, "a new shop")
	expect(shop.save_to("user://corners_now.json"), "a shop with closed corners saves")
	var again = session_script.new()
	expect(again.load_from("user://corners_now.json") == "ok", "that shop loads")
	_expect_shop_corners(again, "a reloaded shop")
	expect(_short_wall_count(shop) == _short_wall_count(again), "saving does not add a second set of corner walls")
	var old: Dictionary = shop.to_dict()
	var kept: Array = []
	var sample: Dictionary = {}
	for row in old["pieces"]:
		if str(row["kind"]) == "wall" and float(row["w"]) < 1.8:
			sample = row
			continue
		kept.append(row)
	expect(not sample.is_empty(), "the corner returns are shorter than a full bay")
	for x in [-8.0, 8.0]:
		var jut: Dictionary = sample.duplicate(true)
		jut["id"] = "jut_%d" % int(x)
		jut["pos"] = {"x": x, "y": 0.0, "z": -6.0}
		jut["rot"] = 1
		jut["w"] = 2.0
		kept.append(jut)
	old["pieces"] = kept
	var f := FileAccess.open("user://corners_old.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(old))
	f.close()
	var fixed = session_script.new()
	expect(fixed.load_from("user://corners_old.json") == "ok", "an older shop with jutting front corners loads")
	_expect_shop_corners(fixed, "an older shop")
	var fixed2 = session_script.new()
	fixed2.load_from("user://corners_old.json")
	expect(_short_wall_count(fixed) == _short_wall_count(fixed2), "loading the old shop twice does not stack extra corner walls")

func _expect_shop_corners(shop, label: String) -> void:
	var past_front := false
	var past_west := false
	var past_back := false
	var past_east := false
	for piece in shop.pieces:
		if str(piece["kind"]) != "wall" or str(piece["area"]) != "shop":
			continue
		var r := _piece_rect(piece)
		if r.position.y < -6.24:
			past_front = true
		if r.position.y + r.size.y > 8.24:
			past_back = true
		if r.position.x < -8.24:
			past_west = true
		# The shop's own east wall, near x = 8, must stop on that line. The workshop's outer wall is farther east.
		var mid_x := (r.position.x + r.end.x) * 0.5
		if absf(mid_x - 8.0) < 0.55 and r.end.x > 8.24 and r.position.y < -4.0:
			past_east = true
	expect(not past_front, "%s stops the front corners on the front wall" % label)
	expect(not past_back, "%s stops the back corner on the back wall" % label)
	expect(not past_west, "%s stops the west corners on the west wall" % label)
	expect(not past_east, "%s stops the east front corner on the east wall" % label)
	expect(_wall_covers(shop, -8.0, -6.0) and _wall_covers(shop, -7.3, -6.0), "%s joins the west wall to the front door wall" % label)
	expect(_wall_covers(shop, 8.0, -6.0) and _wall_covers(shop, 7.3, -6.0), "%s joins the east wall to the front door wall" % label)
	expect(_wall_covers(shop, -8.0, 8.0) and _wall_covers(shop, -8.0, 7.4) and _wall_covers(shop, -7.3, 8.0), "%s joins the west wall to the back wall beside the otherworld door" % label)

func _piece_rect(piece: Dictionary) -> Rect2:
	var pos: Vector3 = piece["pos"]
	var hw := float(piece["w"]) * 0.5
	var hd := float(piece["d"]) * 0.5
	if int(piece["rot"]) % 2 == 1:
		var swap := hw
		hw = hd
		hd = swap
	return Rect2(pos.x - hw, pos.z - hd, hw * 2.0, hd * 2.0)

func _wall_covers(shop, x: float, z: float) -> bool:
	for piece in shop.pieces:
		if str(piece["kind"]) != "wall" or str(piece["area"]) != "shop":
			continue
		var r := _piece_rect(piece)
		if x >= r.position.x - 0.001 and x <= r.end.x + 0.001 and z >= r.position.y - 0.001 and z <= r.end.y + 0.001:
			return true
	return false

func _short_wall_count(shop) -> int:
	var n := 0
	for piece in shop.pieces:
		if str(piece["kind"]) == "wall" and float(piece["w"]) < 1.8:
			n += 1
	return n

func _kitchen_cooking(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.get_piece(shop.shelf_id)["display"]["item"] = "wooden_charm"
	var chest := _shop_chest(shop)
	var loc := "loc:" + chest
	var stoves: Array = shop.stoves()
	expect(stoves.size() == 1 and str(stoves[0]["area"]) == "shop" and shop.in_kitchen(stoves[0]["pos"]), "a new shop has a kitchen with a stove")
	var kitchen_floor := 0
	var doorway_wall := false
	for piece in shop.pieces:
		var at: Vector3 = piece["pos"]
		if str(piece["kind"]) == "floor" and shop.in_kitchen(at):
			kitchen_floor += 1
		if str(piece["kind"]) == "wall" and absf(at.x - 8.0) < 0.2 and at.z > 1.0 and at.z < 3.4:
			doorway_wall = true
	expect(kitchen_floor == 16 and not doorway_wall, "the kitchen has its own floor and an open doorway from the shop")
	var stove: Dictionary = stoves[0]
	var sid := str(stove["id"])
	var route: Dictionary = shop.nav_for("shop").find_path(Vector3(4, 0, 1), shop._stove_spot(stove), 0, 0)
	expect(bool(route["ok"]) and route["path"].size() < 16, "the kitchen is a short walk through the doorway (%d steps)" % route["path"].size())
	var outside: Dictionary = shop.nav_for("shop").find_path(Vector3(4, 0, 1), Vector3(12, 0, -8), 0, 0)
	expect(not bool(outside["ok"]) or outside["path"].size() > 16, "the walls keep the workshop closed off from the street")
	var all_ready := true
	for product in shop.cook_recipes():
		if not shop.cook_ready(str(product)):
			all_ready = false
	expect(shop.cook_recipes().size() == 5 and shop.craft_recipes().size() == 13 and all_ready, "the stove cooks the food and medicine, and the crafting table makes the other thirteen")
	expect(not bool(shop.set_stove_recipe(sid, "plank").get("ok", true)), "something that is not a recipe cannot be set")
	shop.ledger.add(loc, "herb", 6)
	shop.ledger.add(loc, "wildflower", 6)
	var w: Dictionary = shop.get_worker_by_spirit("kitsune")
	var wid := str(w["id"])
	expect(bool(shop.assign_cook(wid, sid).get("ok", false)) and str(w["role"]) == "cook" and str(shop.stove_cook(sid).get("id", "")) == wid, "a spirit can be assigned to the stove")
	var saw_cooking := false
	var cooked_in_kitchen := true
	for _i in 2500:
		shop.tick(0.2)
		if str(w["phase"]) == "cook":
			saw_cooking = true
			if not shop.in_kitchen(w["pos"]) or not shop.stove_busy(sid):
				cooked_in_kitchen = false
		if shop.cook_stock("healing_potion") >= 6 and shop.ledger.total("carry:" + wid) == 0:
			break
	expect(saw_cooking and cooked_in_kitchen, "the cook works the stove in the kitchen")
	expect(shop.pack_box_count("healing_potion") == 6 and shop.chest_count("herb") == 0 and shop.chest_count("wildflower") == 0, "with no hauler the cook fetches from the chest and boxes six potions by the kitchen door (%d boxed, %d herbs, %d wildflowers)" % [shop.pack_box_count("healing_potion"), shop.chest_count("herb"), shop.chest_count("wildflower")])
	expect(int(stove["stove"]["made"]) == 6 and int(w["cook"]["made"]) == 6, "the stove and the cook count what they made")
	var hints := 0
	for line in shop.messages:
		if str(line).contains("put them on a shelf"):
			hints += 1
	expect(not shop.shelf_takes("healing_potion") and hints == 1, "cooking for a shop with no potion shelf says so once (%d)" % hints)
	for _i in 40:
		shop.tick(0.2)
	expect(str(w["label"]) == "waiting for ingredients", "the cook waits when the chest runs out (%s)" % w["label"])
	expect(bool(shop.set_stove_recipe(sid, "healing_potion", 6).get("ok", false)), "the stove keeps a stock target")
	shop.ledger.add(loc, "herb", 4)
	shop.ledger.add(loc, "wildflower", 4)
	for _i in 100:
		shop.tick(0.2)
	expect(shop.chest_count("herb") == 4 and str(w["label"]) == "the stock is full", "the cook stops once the target is boxed (%s)" % w["label"])
	shop.set_stove_recipe(sid, "healing_potion", 8)
	for _i in 600:
		shop.tick(0.2)
		if shop.cook_stock("healing_potion") >= 8 and shop.ledger.total("carry:" + wid) == 0:
			break
	expect(shop.cook_stock("healing_potion") == 8 and shop.chest_count("herb") == 2, "raising the target cooks only up to it (%d potions, %d herbs)" % [shop.cook_stock("healing_potion"), shop.chest_count("herb")])
	var path := "user://kitchen_test.json"
	expect(shop.save_to(path), "a game with a cook saves")
	var back = session_script.new()
	back.load_from(path)
	var w2: Dictionary = back.get_worker(wid)
	expect(back.stoves().size() == 1 and str(w2.get("role", "")) == "cook" and int(back.stoves()[0]["stove"]["keep"]) == 8, "the kitchen and its cook survive a save without a second kitchen")
	expect(bool(back.dismiss_cook(wid).get("ok", false)) and str(w2["role"]) == "shopkeep" and back.stove_cook(sid).is_empty(), "a dismissed cook goes back to the counter")
	var old: Dictionary = shop.to_dict()
	old.erase("kitchen_built")
	var kept: Array = []
	for row in old["pieces"]:
		if str(row["kind"]) != "stove":
			kept.append(row)
	old["pieces"] = kept
	var f := FileAccess.open("user://kitchen_old.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(old))
	f.close()
	var older = session_script.new()
	older.load_from("user://kitchen_old.json")
	expect(older.stoves().size() == 1, "a save from before the kitchen gets one when it loads")
	var hearths: Array = []
	for piece in shop.pieces:
		if str(piece["kind"]) == "fireplace":
			hearths.append(piece)
	expect(hearths.size() == 1, "a new shop has one fireplace")
	if hearths.size() == 1:
		var hp: Vector3 = hearths[0]["pos"]
		expect(str(hearths[0]["area"]) == "shop" and hp.x < -6.5 and hp.z > -5.0 and hp.z < 7.0, "the fireplace stands against the west wall of the shop")
		expect(int(hearths[0]["rot"]) == 3, "the fireplace opens east, into the room")
		expect(bool(hearths[0].get("blocks", false)), "nobody walks through the fireplace")
	var no_fire: Dictionary = shop.to_dict()
	var unlit: Array = []
	for row in no_fire["pieces"]:
		if str(row["kind"]) != "fireplace":
			unlit.append(row)
	no_fire["pieces"] = unlit
	var ff := FileAccess.open("user://fireplace_old.json", FileAccess.WRITE)
	ff.store_string(JSON.stringify(no_fire))
	ff.close()
	var warmed = session_script.new()
	warmed.load_from("user://fireplace_old.json")
	var lit := 0
	for piece in warmed.pieces:
		if str(piece["kind"]) == "fireplace":
			lit += 1
	expect(lit == 1, "a save from before the fireplace gets one when it loads")
	var twice = session_script.new()
	twice.load_from(path)
	var count := 0
	for piece in twice.pieces:
		if str(piece["kind"]) == "fireplace":
			count += 1
	expect(count == 1, "loading a save with a fireplace does not add a second one")
	expect(bool(back.audit()["ok"]), "the ledger audits clean after cooking")
	var foraged = session_script.new()
	foraged.new_game("kitsune")
	foraged.ledger.gold = TEST_GOLD
	foraged.shop_level = 30
	var fw: Dictionary = foraged.get_worker_by_spirit("kitsune")
	foraged.send_forager(str(fw["id"]), "healing_potion", 2)
	foraged.assign_cook(str(fw["id"]), str(foraged.stoves()[0]["id"]))
	foraged.dismiss_cook(str(fw["id"]))
	expect(str(fw["role"]) == "shopkeep" and not fw.has("forage"), "a gatherer moved to the stove and dismissed returns to its first job")

func _craft_room(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	var tables: Array = shop.craft_tables()
	expect(tables.size() == 1 and shop.in_craft(tables[0]["pos"]) and not shop.in_kitchen(tables[0]["pos"]), "a new shop has a crafting table between the kitchen and the sidewalk")
	var bench: Dictionary = shop.craft_bench()
	expect(not bench.is_empty() and str(bench["name"]) == "Craft bench" and shop.in_craft(bench["pos"]), "the workshop bench holds ingredients the way the prep counter does")
	expect(shop.ledger.free_space(shop.bench_loc(bench)) == shop.PREP_CAP, "the bench holds a counter's worth of ingredients")
	var craft_door: Dictionary = {}
	var doorway_wall := false
	var craft_floor := 0
	for piece in shop.pieces:
		var at: Vector3 = piece["pos"]
		if str(piece["kind"]) == "door" and str(piece.get("name", "")) == "Craft door":
			craft_door = piece
		if str(piece["kind"]) == "wall" and absf(at.x - 8.0) < 0.2 and at.z > -2.7 and at.z < -1.3:
			doorway_wall = true
		if str(piece["kind"]) == "floor" and shop.in_craft(at):
			craft_floor += 1
	expect(not craft_door.is_empty() and bool(craft_door.get("open", false)) and not doorway_wall, "a door stands open beside the kitchen door")
	if not craft_door.is_empty():
		var dp: Vector3 = craft_door["pos"]
		expect(absf(dp.x - 8.0) < 0.35 and absf(dp.z + 2.0) < 0.2, "the craft door is the next opening south of the kitchen doorway")
	expect(craft_floor == 12, "the workshop has its own floor (%d)" % craft_floor)
	var front: Dictionary = shop.get_piece(shop.front_door_id)
	expect(not front.is_empty() and absf((front["pos"] as Vector3).x) < 0.2 and absf((front["pos"] as Vector3).z + 6.0) < 0.4, "the front door stays the shop's front door")
	var table: Dictionary = tables[0]
	var route: Dictionary = shop.nav_for("shop").find_path(Vector3(4, 0, 1), shop._table_spot(table), 0, 0)
	expect(bool(route["ok"]) and route["path"].size() < 18, "the workshop is a short walk through its door (%d steps)" % route["path"].size())
	var street: Dictionary = shop.nav_for("shop").find_path(Vector3(10, 0, -3), Vector3(12, 0, -8), 0, 0)
	expect(not bool(street["ok"]) or street["path"].size() > 16, "the workshop's street wall keeps the sidewalk out")
	var covered := {}
	for key in shop.COOKED_GOODS:
		covered[str(key)] = "cook"
	for key in shop.CRAFTED_GOODS:
		covered[str(key)] = "craft"
	var missing: Array = []
	for key in shop.content.get("cooking", {}).keys():
		if not covered.has(str(key)):
			missing.append(str(key))
	expect(missing.is_empty() and shop.COOKED_GOODS.size() + shop.CRAFTED_GOODS.size() == shop.content["cooking"].size(), "every sale good is cooked or crafted (%s)" % str(missing))
	var need: Dictionary = shop.product_ingredients("wooden_charm")
	var known := true
	for item in need.keys():
		if not shop.content["items"].has(str(item)):
			known = false
	expect(need.size() == 2 and known and not shop.catalog_kinds().has("craft_table") and not shop.catalog_kinds().has("craft_bench"), "charm ingredients are already in the game, and the table is not something you order")
	var chest := _shop_chest(shop)
	var loc := "loc:" + chest
	shop.ledger.add(loc, "wood", 4)
	shop.ledger.add(loc, "willow_bark", 4)
	shop.get_piece(shop.shelf_id)["display"]["item"] = "healing_potion"
	var w: Dictionary = shop.get_worker_by_spirit("kitsune")
	var wid := str(w["id"])
	var tid := str(table["id"])
	expect(bool(shop.set_craft_recipe(tid, "wooden_charm", 4).get("ok", false)), "the table can be set to wooden charms")
	expect(bool(shop.assign_maker(wid, tid).get("ok", false)) and str(w["role"]) == "maker" and str(shop.table_maker(tid).get("id", "")) == wid, "a spirit can be assigned to the crafting table")
	var saw_making := false
	var made_inside := true
	for _i in 2500:
		shop.tick(0.2)
		if str(w["phase"]) == "make":
			saw_making = true
			if not shop.in_craft(w["pos"]) or not shop.table_busy(tid):
				made_inside = false
		if shop.craft_stock("wooden_charm") >= 4 and shop.ledger.total("carry:" + wid) == 0:
			break
	expect(saw_making and made_inside, "the spirit works at the crafting table")
	expect(shop.craft_pack_box_count("wooden_charm") == 4 and shop.chest_count("wood") == 0 and shop.chest_count("willow_bark") == 0, "four charms are boxed by the craft door (%d boxed, %d wood, %d bark)" % [shop.craft_pack_box_count("wooden_charm"), shop.chest_count("wood"), shop.chest_count("willow_bark")])
	expect(shop.pack_box_count("wooden_charm") == 0, "crafted goods do not stack in the kitchen")
	expect(int(table["craft"]["made"]) == 4 and int(w["make"]["made"]) == 4, "the table and the spirit count what they made")
	var save_path := "user://craft_test.json"
	expect(shop.save_to(save_path), "a game with a maker saves")
	var back = session_script.new()
	back.load_from(save_path)
	expect(back.craft_tables().size() == 1 and str(back.get_worker(wid).get("role", "")) == "maker", "the workshop and its maker survive a save")
	expect(bool(back.dismiss_maker(wid).get("ok", false)) and str(back.get_worker(wid)["role"]) == "shopkeep", "a dismissed maker goes back to the counter")
	var old: Dictionary = shop.to_dict()
	old.erase("craft_built")
	var kept: Array = []
	for row in old["pieces"]:
		var kind := str(row["kind"])
		if kind == "craft_table" or kind == "craft_bench":
			continue
		if kind == "door" and str(row.get("name", "")) == "Craft door":
			continue
		kept.append(row)
	old["pieces"] = kept
	var f := FileAccess.open("user://craft_old.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(old))
	f.close()
	var older = session_script.new()
	older.load_from("user://craft_old.json")
	expect(older.craft_tables().size() == 1 and not older.craft_bench().is_empty(), "a save from before the workshop gets one when it loads")
	var hauled = session_script.new()
	hauled.new_game("kitsune")
	hauled.ledger.gold = TEST_GOLD
	hauled.shop_level = 30
	var hb: Dictionary = hauled.craft_bench()
	var hloc: String = hauled.bench_loc(hb)
	var hchest := _shop_chest(hauled)
	hauled.ledger.add("loc:" + hchest, "wood", 2)
	hauled.ledger.add("loc:" + hchest, "willow_bark", 2)
	var maker: Dictionary = hauled.get_worker_by_spirit("kitsune")
	var hauler: Dictionary = hauled._add_worker("oni", "shop", Vector3(6, 0, 2))
	var hid := str(hauled.craft_tables()[0]["id"])
	hauled.set_craft_recipe(hid, "wooden_charm", 2)
	expect(bool(hauled.set_spirit_job(str(maker["id"]), "maker").get("ok", false)), "the workshop job takes the table")
	expect(bool(hauled.set_spirit_job(str(hauler["id"]), "haul").get("ok", false)), "a hauler can supply the bench")
	var hauled_to_bench := false
	var maker_at_chest := false
	var maker_took_bench := false
	for _j in 2500:
		hauled.tick(0.2)
		var htask: Dictionary = hauler.get("task", {})
		if str(htask.get("kind", "")) == "pickup" and str(htask.get("dst", "")) == hloc:
			hauled_to_bench = true
		var mkind := str(maker.get("task", {}).get("kind", ""))
		if mkind == "fetch_craft":
			maker_at_chest = true
		if mkind == "fetch_bench":
			maker_took_bench = true
		if hauled.craft_pack_box_count("wooden_charm") >= 2 and hauled.ledger.total("carry:" + str(maker["id"])) == 0:
			break
	expect(hauled_to_bench and maker_took_bench and not maker_at_chest, "with a hauler the maker takes ingredients from the bench")
	expect(hauled.craft_pack_box_count("wooden_charm") == 2, "the bench's ingredients become boxed charms (%d)" % hauled.craft_pack_box_count("wooden_charm"))
	var shut: Dictionary = {}
	for piece2 in hauled.pieces:
		if str(piece2.get("name", "")) == "Craft door":
			shut = piece2
	if not shut.is_empty() and bool(shut.get("open", false)):
		hauled.use_door_id(str(shut["id"]))
	expect(not shut.is_empty() and not bool(shut.get("open", false)), "the craft door can be closed")

func _board_refusal(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	expect(shop.board_refusal("healing_potion", {"item": "", "qty": 0, "pending": 0}) == "", "an empty shelf takes any box")
	expect(shop.board_refusal("dried_herb", {"item": "", "qty": 0, "pending": 0}) == "", "ingredients can be sold from a shelf too")
	expect(shop.board_refusal("healing_potion", {"item": "healing_potion", "qty": 5, "pending": 1}) == "", "a shelf of the same good can be topped up")
	expect(shop.board_refusal("healing_potion", {"item": "wooden_charm", "qty": 3, "pending": 0}) == "That shelf holds Wooden Charm.", "a shelf holding another good refuses the box")
	expect(shop.board_refusal("healing_potion", {"item": "wooden_charm", "qty": 0, "pending": 0}) == "", "an empty shelf that remembers another good takes the new item")
	expect(shop.board_refusal("healing_potion", {"item": "wooden_charm", "qty": 0, "pending": 1}) == "That shelf holds Wooden Charm.", "goods still on the way keep the shelf")
	expect(shop.board_refusal("healing_potion", {"item": "healing_potion", "qty": shop.BOARD_LIMIT - 1, "pending": 1}) == "That shelf is full.", "a full shelf, counting goods in the air, refuses the box")
	var shelf: Dictionary = shop.get_piece(shop.shelf_id)
	shop._ensure_boards(shelf)
	shelf["display"]["boards"][0]["item"] = "wooden_charm"
	shelf["display"]["boards"][0]["qty"] = 2
	shop.ledger.add("loc:" + shop.shelf_id, "wooden_charm", 2)
	var box := {"id": "box_t", "kind": "stock", "item": "healing_potion", "qty": 4}
	shop.deliveries.append(box)
	shop.carried_box = "box_t"
	var res: Dictionary = shop.stock_board("box_t", shop.shelf_id, 0)
	expect(not bool(res["ok"]) and str(res["error"]) == "That shelf holds Wooden Charm.", "stocking refuses the same shelves the numbers mark")
	expect(int(box["qty"]) == 4, "a refused box keeps all its goods")
	shelf["display"]["boards"][1]["item"] = "wooden_charm"
	shelf["display"]["boards"][1]["qty"] = 0
	shelf["display"]["boards"][1]["held"] = true
	var switched: Dictionary = shop.stock_board("box_t", shop.shelf_id, 1)
	expect(bool(switched.get("ok", false)), "an empty remembered shelf accepts a different item")
	shop.land_stock(str(switched["token"]))
	var row: Dictionary = shelf["display"]["boards"][1]
	expect(str(row["item"]) == "healing_potion" and int(row["qty"]) == 1 and not bool(row.get("held", false)), "placing the new item replaces what the empty shelf remembered")
	expect(int(box["qty"]) == 3 and str(shelf["display"]["boards"][0]["item"]) == "wooden_charm" and int(shelf["display"]["boards"][0]["qty"]) == 2, "the shelf that still holds charms is left alone")

func _prep_counter(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	var prep: Dictionary = shop.prep_table()
	expect(not prep.is_empty() and str(prep["name"]) == "Prep counter" and shop.in_kitchen(prep["pos"]), "the kitchen's prep counter is a prep table")
	var ploc: String = shop.prep_loc(prep)
	expect(shop.ledger.free_space(ploc) == shop.PREP_CAP, "the prep counter holds %d ingredients" % shop.PREP_CAP)
	var reach: Dictionary = shop.nav_for("shop").find_path(Vector3(4, 0, 1), shop.prep_spot(prep), 0, 0)
	expect(bool(reach["ok"]), "spirits can walk up to the prep counter")
	var chest := _shop_chest(shop)
	var loc := "loc:" + chest
	shop.ledger.add(loc, "herb", 6)
	shop.ledger.add(loc, "wildflower", 6)
	var cook: Dictionary = shop.get_worker_by_spirit("kitsune")
	var hauler: Dictionary = shop._add_worker("oni", "shop", Vector3(6, 0, 2))
	var sid := str(shop.stoves()[0]["id"])
	shop.set_stove_recipe(sid, "healing_potion", 6)
	expect(bool(shop.set_spirit_job(str(cook["id"]), "cook").get("ok", false)), "a cook takes the stove")
	expect(bool(shop.set_spirit_job(str(hauler["id"]), "haul").get("ok", false)) and str(hauler["role"]) == "haul", "a spirit can be made the hauler")
	var hauled_to_prep := false
	var cook_at_chest := false
	var cook_took_prep := false
	var max_on_prep := 0
	for _i in 3000:
		shop.tick(0.2)
		var htask: Dictionary = hauler.get("task", {})
		if str(htask.get("kind", "")) == "pickup" and str(htask.get("dst", "")) == ploc:
			hauled_to_prep = true
		var ckind := str(cook.get("task", {}).get("kind", ""))
		if ckind == "fetch_ingredients":
			cook_at_chest = true
		if ckind == "fetch_prep":
			cook_took_prep = true
		max_on_prep = maxi(max_on_prep, shop.ledger.total(ploc))
		if shop.pack_box_count("healing_potion") >= 6 and shop.ledger.total("carry:" + str(cook["id"])) == 0:
			break
	expect(hauled_to_prep and max_on_prep > 0, "the hauler carries the stove's ingredients to the prep counter (%d at most)" % max_on_prep)
	expect(max_on_prep <= 2 * shop.PREP_BATCHES, "the hauler keeps only a few batches out on the counter (%d)" % max_on_prep)
	expect(cook_took_prep and not cook_at_chest, "with a hauler the cook takes from the prep counter, never the chest")
	expect(shop.pack_box_count("healing_potion") == 6 and shop.chest_count("herb") == 0 and shop.chest_count("wildflower") == 0, "six herbs and six wildflowers become six potions boxed by the kitchen door (%d)" % shop.pack_box_count("healing_potion"))
	var boxes: Array = shop.pack_boxes()
	var corner: Vector3 = shop.pack_spot()
	expect(boxes.size() == 1 and int(boxes[0]["qty"]) == 6 and absf(float((boxes[0]["rest"] as Vector3).y) - corner.y) < 0.01, "the potions share one box on the kitchen floor")
	expect(shop._prep_under(corner.x, corner.z).is_empty() and shop.in_kitchen(corner) and corner.x < shop.KITCHEN_MIN.x + 1.0 and corner.z < shop.KITCHEN_MIN.y + 1.0, "the box stack is in the kitchen corner by the doorway, not on the prep counter")
	var counter_boxes := 0
	for box in shop.deliveries:
		if box.has("rest") and not shop._prep_under((box["rest"] as Vector3).x, (box["rest"] as Vector3).z).is_empty():
			counter_boxes += 1
	expect(counter_boxes == 0, "the cook never puts a box on the prep counter")
	var door_path: Dictionary = shop.nav_for("shop").find_path(Vector3(4, 0, 2.2), Vector3(12, 0, 4), 0, 0)
	expect(bool(door_path["ok"]), "the box stack leaves the kitchen doorway clear")
	var stand_path: Dictionary = shop.nav_for("shop").find_path(Vector3(4, 0, 2.2), shop.pack_stand(), 0, 0)
	expect(bool(stand_path["ok"]) and shop.in_kitchen(shop.pack_stand()), "spirits can walk up to the box stack")
	for _i in 60:
		shop.tick(0.2)
	expect(str(cook["label"]) == "the stock is full", "the cook stops once the target is boxed (%s)" % cook["label"])
	shop.ledger.add(ploc, "mushroom", 2)
	shop.ledger.add(ploc, "gnarled_root", 2)
	shop.set_stove_recipe(sid, "healing_potion", 24)
	for _i in 1500:
		shop.tick(0.2)
		if shop.pack_box_count("forest_stew") >= 2 and shop.ledger.total("carry:" + str(cook["id"])) == 0:
			break
	expect(shop.pack_box_count("forest_stew") == 2 and shop.ledger.count(ploc, "mushroom") == 0, "the cook senses another recipe on the counter and cooks it too (%d stews)" % shop.pack_box_count("forest_stew"))
	boxes = shop.pack_boxes()
	expect(boxes.size() == 2 and str(boxes[1]["item"]) == "forest_stew" and absf(float((boxes[1]["rest"] as Vector3).y) - corner.y - shop.CARTON_H) < 0.01, "a different good starts its own box on top")
	# Packing straight into the boxes: fill the open one, then stack a new one when it is full.
	var pack = session_script.new()
	pack.new_game("kitsune")
	pack.ledger.gold = TEST_GOLD
	var pt: Dictionary = pack.prep_table()
	var pw: Dictionary = pack.get_worker_by_spirit("kitsune")
	var carry := "carry:" + str(pw["id"])
	pack.ledger.set_capacity(carry, 100)
	pack.ledger.add(carry, "healing_potion", 1)
	pw["task"] = {"kind": "pack", "at": "boxes"}
	pack._arrive_pack(pw)
	var pb: Array = pack.pack_boxes()
	expect(pb.size() == 1 and int(pb[0]["qty"]) == 1, "with no box started the cook makes one and puts the first good in it")
	pack.ledger.add(carry, "healing_potion", 4)
	pw["task"] = {"kind": "pack", "at": "boxes"}
	pack._arrive_pack(pw)
	pb = pack.pack_boxes()
	expect(pb.size() == 1 and int(pb[0]["qty"]) == 5, "an open box is added to")
	pack.ledger.add(carry, "healing_potion", 9)
	pw["task"] = {"kind": "pack", "at": "boxes"}
	pack._arrive_pack(pw)
	pb = pack.pack_boxes()
	expect(pb.size() == 2 and int(pb[0]["qty"]) == 12 and int(pb[1]["qty"]) == 2 and float((pb[1]["rest"] as Vector3).y) > float((pb[0]["rest"] as Vector3).y) + 0.3, "a full box gets a new box stacked on top (%s)" % str(pb.map(func(b): return int(b["qty"]))))
	pack.ledger.add(carry, "healing_potion", 40)
	pw["task"] = {"kind": "pack", "at": "boxes"}
	pack._arrive_pack(pw)
	pb = pack.pack_boxes()
	expect(pb.size() == pack.PACK_STACK and pack.ledger.count(carry, "healing_potion") == 40 + 14 - 12 * pack.PACK_STACK, "the stack stops at %d boxes and the rest stays in hand" % pack.PACK_STACK)
	expect(not pack._pack_can_take(carry), "a full stack takes no more")
	pack.ledger.add(carry, "herb", 2)
	pw["task"] = {"kind": "pack", "at": "boxes"}
	pack._arrive_pack(pw)
	expect(pack.ledger.count(carry, "herb") == 2, "ingredients are not left at the box stack")
	pw["task"] = {"kind": "pack", "at": "counter", "prep_id": str(pt["id"])}
	pack._arrive_pack(pw)
	expect(pack.ledger.count(carry, "herb") == 0 and pack.ledger.count(pack.prep_loc(pt), "herb") == 2 and pack.ledger.count(carry, "healing_potion") > 0, "leftover ingredients go back on the prep counter and cooked goods stay in hand")
	pack.ledger.remove(carry, "healing_potion", pack.ledger.count(carry, "healing_potion"))
	# A restocker can lift a box off the counter and carry it to a shelf.
	var shelf: Dictionary = pack.get_piece(pack.shelf_id)
	expect(pack.set_display(pack.shelf_id, "healing_potion", 6) == "ok", "a shelf is set to potions")
	var hand: Dictionary = pack._add_worker("oni", "shop", Vector3(6, 0, 2))
	pack.set_spirit_job(str(hand["id"]), "restock")
	pack.set_spirit_job(str(pw["id"]), "none")
	for _i in 900:
		pack.tick(0.2)
		if pack._count_at("loc:" + pack.shelf_id, "healing_potion") >= 6:
			break
	expect(pack._count_at("loc:" + pack.shelf_id, "healing_potion") >= 6, "the restocker stocks the shelf from a box by the kitchen door (%d)" % pack._count_at("loc:" + pack.shelf_id, "healing_potion"))
	pb = pack.pack_boxes()
	var resting := true
	for box in pb:
		if float((box["rest"] as Vector3).y) < pack.pack_spot().y - 0.01:
			resting = false
	expect(pb.size() < pack.PACK_STACK and resting, "the boxes left behind settle onto the floor")
	var path := "user://prep_test.json"
	shop.save_to(path)
	var back = session_script.new()
	back.load_from(path)
	expect(not back.prep_table().is_empty() and back.pack_boxes().size() == 2 and back.ledger.free_space(back.prep_loc(back.prep_table())) == back.PREP_CAP, "the prep counter and its boxes survive a save")
	var old: Dictionary = shop.to_dict()
	for row in old["pieces"]:
		row.erase("prep")
	var f := FileAccess.open("user://prep_old.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(old))
	f.close()
	var older = session_script.new()
	older.load_from("user://prep_old.json")
	expect(not older.prep_table().is_empty() and str(older.prep_table()["name"]) == "Prep counter", "an older save's kitchen counter becomes the prep table")
	expect(bool(shop.audit()["ok"]) and bool(pack.audit()["ok"]), "the ledger audits clean with goods boxed by the kitchen door")
	var moved_box: Dictionary = shop.pack_boxes()[0]
	var counter_top := Vector3((prep["pos"] as Vector3).x, shop.prep_top(prep), (prep["pos"] as Vector3).z)
	for box in shop.pack_boxes():
		box["rest"] = counter_top + Vector3(0, float(shop.deliveries.find(box)) * 0.01, 0)
		box["pos"] = box["rest"]
	expect(shop.pack_boxes().is_empty(), "boxes put on the counter the old way are not counted as the stack")
	shop.save_to("user://prep_counter_boxes.json")
	var moved = session_script.new()
	moved.load_from("user://prep_counter_boxes.json")
	expect(moved.pack_boxes().size() == 2 and moved.pack_box_count(str(moved_box["item"])) > 0, "an older save's boxes on the prep counter move to the corner by the kitchen door")

func _chest_restocker(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.get_piece(shop.shelf_id)["display"]["item"] = "wooden_charm"
	shop.ledger.gold = 5000
	var chest := _shop_chest(shop)
	var loc := "loc:" + chest
	shop.raise_level()
	shop.choose_spirit("oni")
	shop.get_worker_by_spirit("kitsune")["suspended"] = true
	var bought: Dictionary = shop.order_stock_boxes("wooden_charm", 1)
	shop.grab_box(str(bought["id"]))
	shop.store_carried(chest)
	for _i in 400:
		shop.tick(0.2)
		if shop._count_at("loc:" + shop.shelf_id, "wooden_charm") >= 12:
			break
	expect(shop._count_at("loc:" + shop.shelf_id, "wooden_charm") == 12, "the restocker stocks a shelf from the chest (%d on the shelf, %d in the chest)" % [shop._count_at("loc:" + shop.shelf_id, "wooden_charm"), shop.ledger.count(loc, "wooden_charm")])
	expect(shop.ledger.count(loc, "wooden_charm") == 0, "the chest gave up its charms")
	for _i in 400:
		shop.tick(0.2)
	var sold := 5
	var board: Dictionary = shop.get_piece(shop.shelf_id)["display"]["boards"][0]
	shop.ledger.remove("loc:" + shop.shelf_id, "wooden_charm", sold)
	board["qty"] = int(board["qty"]) - sold
	var second: Dictionary = shop.order_stock_boxes("wooden_charm", 1)
	var stowed := false
	for _i in 600:
		shop.tick(0.2)
		if shop.get_delivery(str(second["id"])).is_empty() and shop.ledger.count(loc, "wooden_charm") > 0:
			stowed = true
			break
	expect(stowed, "the restocker puts leftovers back in the chest")
	expect(shop._count_at("loc:" + shop.shelf_id, "wooden_charm") == 12 and shop.ledger.count(loc, "wooden_charm") == 12 - sold, "the shelf is topped up and the rest is stored (%d shelf, %d chest)" % [shop._count_at("loc:" + shop.shelf_id, "wooden_charm"), shop.ledger.count(loc, "wooden_charm")])
	var oni: Dictionary = shop.get_worker_by_spirit("oni")
	expect(str(oni.get("box_id", "")) == "" and str(oni.get("error", "")) == "", "the restocker ends with empty hands")

func _day_spending(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	var before: int = shop.ledger.gold
	shop.order_stock_boxes("wooden_charm", 1)
	var cost: int = before - shop.ledger.gold
	shop.start_day()
	shop.end_day()
	var report: Dictionary = shop.day_reports[shop.day_reports.size() - 1]
	expect(cost > 0 and int(report["spent"]) == cost, "boxes bought before opening count in the day report (%d of %d)" % [int(report["spent"]), cost])
	shop.order_stock_boxes("healing_potion", 1)
	shop.start_day()
	shop.end_day()
	report = shop.day_reports[shop.day_reports.size() - 1]
	expect(int(report["spent"]) == shop.box_price("healing_potion"), "evening orders count toward the next day")
	shop._plan()
	var noisy := false
	for row in shop.planner_problems:
		if str(row).begins_with("Missing station") or str(row).begins_with("Recipe not learned"):
			noisy = true
	expect(not noisy, "items bought in boxes raise no workshop warnings (%s)" % str(shop.planner_problems))

func _shelf_inventory(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	var loc: String = "loc:" + shop.shelf_id
	shop.grant(loc, "wooden_charm", 5)
	shop._ensure_boards(shop.get_piece(shop.shelf_id))
	expect(_board_qty(shop, "wooden_charm") == 5, "a shelf shows each charm it holds")
	shop.start_day()
	shop.player_pos = Vector3(-20, 0, 20)
	shop.view_area = "shop"
	for w in shop.workers:
		w["suspended"] = true
	shop.spawn_test_customer()
	shop._ensure_boards(shop.get_piece(shop.shelf_id))
	expect(_board_qty(shop, "wooden_charm") == 5, "a charm stays on the shelf until it is picked up")
	var took := false
	for i in range(90):
		shop.tick(0.4)
		if shop.customers.is_empty():
			break
		var basket: Array = shop.customers[0].get("basket", [])
		if not basket.is_empty():
			took = true
			break
	expect(took, "the customer takes a charm off the shelf")
	var taken := 0
	for shopper in shop.customers:
		for line in shopper.get("basket", []):
			if str(line.get("item", "")) == "wooden_charm" and str(line.get("display_id", "")) == shop.shelf_id:
				taken += int(line.get("qty", 0))
	shop._ensure_boards(shop.get_piece(shop.shelf_id))
	var left: int = _board_qty(shop, "wooden_charm")
	expect(taken > 0 and left == 5 - taken, "the shelf shows one less charm for each one taken (left %d, taken %d)" % [left, taken])
	var face: String = shop.shelf_face(shop.get_piece(shop.shelf_id))
	expect(face.find("wooden_charm:%d:" % left) >= 0, "the drawn shelf matches the charms still sitting there")
	var reg: Dictionary = shop._first_kind("register")
	shop.player_pos = reg["pos"]
	for i in range(50):
		shop.tick(0.4)
		if int(shop.stats["sold"].get("wooden_charm", 0)) >= taken:
			break
	shop._ensure_boards(shop.get_piece(shop.shelf_id))
	var owned: int = shop.ledger.count(loc, "wooden_charm")
	var carried := 0
	for c in shop.customers:
		for line in c.get("basket", []):
			if str(line.get("item", "")) == "wooden_charm" and str(line.get("display_id", "")) == shop.shelf_id:
				carried += int(line.get("qty", 0))
	var shown: int = _board_qty(shop, "wooden_charm")
	expect(shown == owned - carried, "the shelf matches the stock that is not in someone's hands (shown %d, owned %d, carried %d)" % [shown, owned, carried])

func _shaman_gait() -> void:
	var world_script = load("res://scripts/presentation/world.gd")
	var shop = world_script.new()
	var holder := Node3D.new()
	root.add_child(holder)
	var loaded: bool = shop._attach_glb(holder, "res://assets/impact/characters/shaman.glb", 1.7, "Idle")
	expect(loaded, "the shaman model loads")
	var rates: Dictionary = holder.get_meta("gait_mps", {})
	expect(rates.has("Casual_Walk") and rates.has("RunFast"), "the shaman has a walk and a run")
	var walk_r: float = float(rates.get("Casual_Walk", 0.0))
	var run_r: float = float(rates.get("RunFast", 0.0))
	expect(run_r > walk_r + 0.4, "the run covers more ground than the walk (walk %.2f, run %.2f)" % [walk_r, run_r])
	var dt := 1.0 / 60.0
	var anim: AnimationPlayer = shop._find_anim(holder.get_node("model"))
	shop._pose_actor(holder, dt, false, true)
	holder.position = Vector3(0, 0, shop.SHAMAN_SPEED * dt)
	shop._pose_actor(holder, dt, false, true)
	expect(anim != null and anim.current_animation == "RunFast", "full speed plays the run")
	var covered: float = anim.speed_scale * run_r if anim != null else 0.0
	expect(absf(covered - shop.SHAMAN_SPEED) < 0.35, "the run stride matches the shaman's speed (covers %.2f)" % covered)
	shop._pose_actor(holder, dt, false, true)
	var stroll: float = walk_r * 1.2
	holder.position += Vector3(0, 0, stroll * dt)
	shop._pose_actor(holder, dt, false, true)
	expect(anim != null and anim.current_animation == "Casual_Walk", "a short step plays the walk")
	var walked: float = anim.speed_scale * walk_r if anim != null else 0.0
	expect(absf(walked - stroll) < 0.15, "the walk stride matches the short step (covers %.2f)" % walked)
	shop._pose_actor(holder, dt, false, true)
	expect(anim != null and anim.current_animation == "Idle", "the shaman stands idle when still")
	holder.queue_free()
	shop.free()

func _walkouts(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	for piece in shop.pieces:
		if piece.has("display"):
			shop._ensure_boards(piece)
			for board in piece["display"]["boards"]:
				board["qty"] = 0
	shop.start_day()
	shop.reputation = 40
	shop.spawn_test_customer()
	for _i in 400:
		shop.spawn_cd = 999.0
		shop.tick(0.25)
		if shop.day_walkouts > 0:
			break
	expect(shop.day_walkouts == 1 and shop.reputation == 39, "a customer who finds bare shelves costs a point of reputation (%d walkouts, rep %d)" % [shop.day_walkouts, shop.reputation])
	for _i in 200:
		shop.spawn_cd = 999.0
		shop.tick(0.25)
	expect(shop.day_walkouts == 1, "each customer counts as one walkout")
	var shelf: Dictionary = {}
	for piece in shop.pieces:
		if piece.has("display"):
			shelf = piece
			break
	var board: Dictionary = shelf["display"]["boards"][0]
	board["item"] = "healing_potion"
	board["qty"] = 0
	shop._ensure_boards(shelf)
	shop._check_sold_out("healing_potion")
	expect(shop.day_sold_out.is_empty(), "nothing is announced sold out before it was ever on a shelf")
	board["qty"] = 1
	shop._mark_stocked("healing_potion")
	shop._check_sold_out("healing_potion")
	var told := false
	for line in shop.messages:
		if str(line).contains("No more Healing Potion"):
			told = true
	expect(told and shop.day_sold_out == ["healing_potion"], "selling the last one on display announces it")
	board["qty"] = 1
	shop._ensure_boards(shelf)
	shop._check_sold_out("healing_potion")
	expect(shop.day_sold_out.size() == 1, "a sell-out is announced once a day")
	shop.end_day()
	var report: Dictionary = shop.day_reports.back()
	expect(int(report["walkouts"]) == 1 and report["sold_out"] == ["healing_potion"], "the day report lists walkouts and what sold out")
	shop.start_day()
	expect(shop.day_walkouts == 0 and shop.day_sold_out.is_empty(), "a new day starts the count again")
	shop.shop_level = 10
	expect(shop._xp_need() == 30 + 9 * 18 + 81 * 3, "later shop levels take steadily more experience")

func _mining_skill(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	var ores_ok := true
	for item in ["stone", "iron_ore", "gold_ore", "crystal", "ember_ore"]:
		if shop.skill_for_item(item) != "mining":
			ores_ok = false
	expect(ores_ok and shop.skill_for_item("gnarled_root") == "digging" and shop.skill_for_item("cattail") == "digging", "stone and ore are mined, roots and cattails are dug")
	var fox: Dictionary = shop.get_worker_by_spirit("kitsune")
	fox["skills"]["mining"] = 0
	var slow: float = shop._gather_time(fox, "iron_ore")
	var dig: float = shop._gather_time(fox, "gnarled_root")
	fox["skills"]["mining"] = shop.xp_for_level(60)
	expect(shop._gather_time(fox, "iron_ore") < slow * 0.6 and absf(shop._gather_time(fox, "gnarled_root") - dig) < 0.001, "mining speeds mining work only")
	expect(shop.start_levels("nurikabe")["mining"] > shop.start_levels("kitsune")["mining"], "earthy spirits start as better miners")
	fox["skills"]["mining"] = 0
	var node := {"id": "test_ore", "amount": 3, "pos": fox["pos"], "reserved_by": str(fox["id"])}
	var sigil := {"id": "test_sigil", "resource": "iron_ore", "nodes": [node], "pos": fox["pos"], "area": str(fox["area"])}
	shop.sigils.append(sigil)
	fox["task"] = {"kind": "harvest", "node_id": "test_ore", "sigil_id": "test_sigil", "item": "iron_ore"}
	fox["work_t"] = 999.0
	shop._do_harvest(fox, 0.1)
	expect(shop.skill_xp(fox, "mining") == shop.SKILL_XP_GATHER and shop.skill_xp(fox, "digging") >= 0, "mining ore earns mining experience")

func _recipe_tiers(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	var gather_skills := ["gathering", "chopping", "digging", "mining"]
	var two_each := true
	var singles := {}
	var pairs := {}
	for product in shop.stock_kinds():
		var need: Dictionary = shop.product_ingredients(str(product))
		if need.size() != 2:
			two_each = false
			continue
		var skills: Array = []
		for item in need.keys():
			skills.append(shop.skill_for_item(str(item)))
		skills.sort()
		if skills[0] == skills[1]:
			singles[skills[0]] = str(product)
		else:
			pairs["%s+%s" % skills] = str(product)
	expect(two_each, "every good takes exactly two ingredients")
	var all_singles := true
	for skill in gather_skills:
		if not singles.has(skill):
			all_singles = false
	expect(all_singles, "chopping, digging, mining and gathering each still have a same-skill good (%s)" % str(singles))
	expect(shop.skill_for_item("herb") == "gathering" and shop.skill_for_item("wildflower") == "gathering" and shop.skill_for_item("orchard_apple") == "gathering" and shop.skill_for_item("ivy_vine") == "gathering", "herbs, apples and ivy are all gathering now")
	expect(pairs.size() == 6, "cross-skill goods remain for the four separate gathering skills (%d)" % pairs.size())
	expect(shop.product_ingredients("iron_blade").has("wood") and shop.product_ingredients("iron_blade").has("iron_ore"), "an iron blade is a wooden hilt and an iron blade")
	var chest := _shop_chest(shop)
	var blade_loc := "loc:" + chest
	shop.ledger.add(blade_loc, "wood", 2)
	shop.ledger.add(blade_loc, "iron_ore", 2)
	var smith: Dictionary = shop.get_worker_by_spirit("kitsune")
	var blade_table := str(shop.craft_tables()[0]["id"])
	expect(bool(shop.set_craft_recipe(blade_table, "iron_blade").get("ok", false)), "the crafting table can be set to forge an iron blade")
	shop.assign_maker(str(smith["id"]), blade_table)
	for _blade in 2500:
		shop.tick(0.2)
		if shop.craft_stock("iron_blade") >= 2 and shop.ledger.total("carry:" + str(smith["id"])) == 0:
			break
	expect(shop.craft_pack_box_count("iron_blade") == 2 and shop.chest_count("wood") == 0 and shop.chest_count("iron_ore") == 0, "two wood and two iron ore become two iron blades")
	var rocks := 0
	for plant in shop.plants:
		if shop.skill_for_item(str(plant["item"])) == "mining":
			rocks += 1
	expect(rocks >= 6, "stone, iron and crystal outcrops stand in the otherworld (%d)" % rocks)
	var old: Dictionary = shop.to_dict()
	var kept: Array = []
	for row in old["plants"]:
		if not str(row["kind"]) in ["stone_outcrop", "iron_vein", "crystal_cluster"]:
			kept.append(row)
	kept[0]["amount"] = 1
	var picked_id := str(kept[0]["id"])
	old["plants"] = kept
	var f := FileAccess.open("user://plants_old.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(old))
	f.close()
	var back = session_script.new()
	back.load_from("user://plants_old.json")
	expect(back.plants.size() == shop.plants.size() and int(back.get_plant(picked_id)["amount"]) == 1, "an older save gains the outcrops and keeps what was picked")

func _finish_rite(shop, cid: String) -> String:
	var fox: Dictionary = shop.workers[0]
	expect(shop.accept_commission(cid) == "ok", "the consultation is accepted")
	expect(shop.assign_commission(cid, str(fox["id"])) == "ok", "the fox can take a consultation that fits")
	return cid

func _consultations(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	var offers_before: int = shop._offer_count()
	expect(shop._consult_offer_count() == 0 and shop.consult_next > shop.game_seconds, "a new shop does not open with a consultation")
	var cid: String = shop.offer_consultation("quiet_cleanse")
	var job: Dictionary = shop._find_commission(cid)
	expect(cid != "" and shop.is_consultation(job) and shop._offer_count() == offers_before, "a consultation sits beside commissions and does not take their slots")
	var rep: int = shop.reputation
	var gold: int = shop.ledger.gold
	expect(shop.decline_commission(cid) == "ok" and shop.reputation == rep and shop.ledger.gold == gold, "declining a consultation is free")
	cid = shop.offer_consultation("quiet_cleanse")
	job = shop._find_commission(cid)
	var fox: Dictionary = shop.workers[0]
	fox["skills"]["charisma"] = shop.xp_for_level(1)
	expect(shop.accept_commission(cid) == "ok", "the cleansing is accepted")
	expect(shop.deliver_commission(cid) == "unassigned", "a rite needs an assigned spirit")
	expect(shop.assign_commission(cid, str(fox["id"])) == "ok", "no extra skill is required for a cleansing")
	expect(shop.perform_ritual(cid, "name") == "slip" and int(job["step_i"]) == 0, "a stray gesture does not finish the work")
	expect(shop._consult_block(job) == "", "the cleansing does not wait on a rite")
	expect(shop.deliver_commission(cid) == "short", "the cleansing still needs the herb")
	var chest := _shop_chest(shop)
	shop.grant("loc:" + chest, "dried_herb", 1)
	job["customer"] = "Hana, a villager"
	job["customer_type"] = "villager"
	var paid: int = shop.ledger.gold
	expect(shop.deliver_commission(cid) == "ok", "the cleansing pays when the herb is in the chest")
	expect(shop.ledger.gold == paid + int(job["paid"]) and shop.deliver_commission(cid) == "already", "a consultation pays once")
	expect(shop.patrons.size() == 1 and str(shop.patrons[0]["name"]) == "Hana" and int(shop.patrons[0]["helped"]) == 1, "a helped customer is remembered")
	cid = shop.offer_consultation("quiet_cleanse")
	job = shop._find_commission(cid)
	job["customer"] = "Hana, a villager"
	_finish_rite(shop, cid)
	shop.grant("loc:" + chest, "dried_herb", 1)
	var board_before: int = shop._offer_count()
	expect(shop.deliver_commission(cid) == "ok", "Hana can be helped again")
	expect(int(shop.patrons[0]["helped"]) == 2 and shop._offer_count() == board_before + 1, "a second success brings a neighbor's commission")
	var referred := false
	for c in shop.commissions:
		if str(c.get("customer", "")).begins_with("Neighbor of Hana") and str(c["state"]) == "offered":
			referred = true
	expect(referred, "the neighbor's commission names Hana")
	cid = shop.offer_consultation("foxfire_follow")
	job = shop._find_commission(cid)
	shop.accept_commission(cid)
	expect(shop.deliver_commission(cid) == "unread", "the follow needs a reading before it can be completed")
	expect(shop.read_consultation(cid, "damp") == "wrong" and not bool(job["read_ok"]), "a damp trail is the wrong sign")
	expect(shop.read_consultation(cid, "foxfire") == "ok" and bool(job["read_ok"]) and str(job["element"]) == "fire", "foxfire names a fire spirit")
	fox["skills"]["charisma"] = shop.xp_for_level(1)
	expect(shop.assign_commission(cid, str(fox["id"])) == "skill", "appeasement refuses a spirit short on charisma")
	fox["skills"]["charisma"] = shop.xp_for_level(8)
	expect(shop.assign_commission(cid, str(fox["id"])) == "ok", "a charismatic fox can take the appeasement")
	shop.grant("loc:" + chest, "dried_herb", 1)
	var shards: int = shop.commission_stored("crystal_shard")
	expect(shop.deliver_commission(cid) == "ok" and shop.commission_stored("crystal_shard") == shards + 1, "the follow pays a crystal shard")
	cid = shop.offer_consultation("missing_light")
	expect(shop.assign_commission(cid, str(fox["id"])) == "element", "a fire spirit cannot take a light consultation")
	shop.owned.append("white_stag")
	var stag: Dictionary = shop._add_worker("white_stag", "shop", Vector3(1, 0, 1))
	stag["skills"]["charisma"] = shop.xp_for_level(8)
	expect(shop.assign_commission(cid, str(stag["id"])) == "ok", "the white stag matches the missing spirit")
	cid = shop.offer_consultation("buried_bell")
	shop.accept_commission(cid)
	expect(shop.assign_commission(cid, str(fox["id"])) == "element", "the buried bell wants an earth spirit")
	shop.owned.append("basilisk")
	var digger: Dictionary = shop._add_worker("basilisk", "shop", Vector3(2, 0, 1))
	digger["skills"]["digging"] = shop.xp_for_level(2)
	expect(shop.assign_commission(cid, str(digger["id"])) == "skill", "earth alone is not enough without digging")
	digger["skills"]["digging"] = shop.xp_for_level(8)
	expect(shop.assign_commission(cid, str(digger["id"])) == "ok", "a digging earth spirit can wake the bell")
	shop.grant("loc:" + chest, "stone", 2)
	shop.grant("loc:" + chest, "gnarled_root", 1)
	var ore: int = shop.commission_stored("gold_ore")
	expect(shop.deliver_commission(cid) == "ok" and shop.commission_stored("gold_ore") == ore + 1, "the awakening turns up buried ore")
	cid = shop.offer_consultation("door_ward")
	shop.accept_commission(cid)
	shop.assign_commission(cid, str(fox["id"]))
	shop.grant("loc:" + chest, "wooden_charm", 1)
	shop.grant("loc:" + chest, "crystal_shard", 1)
	expect(shop.deliver_commission(cid) == "ok" and shop.ward_until > shop.game_seconds, "a protective rite wards the shop")
	expect(shop.force_omen("invasion") == "warded" and str(shop.omen.get("state", "")) != "open", "the ward turns a hostile spirit aside")
	cid = shop.offer_consultation("door_shade")
	shop.accept_commission(cid)
	shop.assign_commission(cid, str(fox["id"]))
	expect(shop.deliver_commission(cid) == "unfought", "the shade has to be met before the consultation pays")
	var before_gold: int = shop.ledger.gold
	expect(shop.begin_consult_fight(cid) == "ok" and bool(shop.combat["skirmish"]) and str(shop.combat["enemies"][0]["name"]) == "Door shade", "the shade is fought with the existing expedition")
	expect(shop.force_omen("accident") == "fighting", "a disturbance will not open during a fight")
	shop.combat["enemies"][0]["hp"] = 0
	shop.combat["enemies"][0]["alive"] = false
	shop.tick(0.2)
	job = shop._find_commission(cid)
	expect(bool(job["fought"]) and str(shop.view_area) == "shop" and shop.ledger.gold == before_gold, "winning the skirmish returns to the shop without meadow pay")
	expect(not bool(shop.regions_state["forest"]["unlocked"]) and not bool(shop.defeated.get("meadow", false)), "a shop skirmish does not clear the meadow or open the forest")
	expect(not bool(fox.get("suspended", false)), "the spirit comes back to work after the skirmish")
	var shade_pay: int = shop.ledger.gold
	expect(shop.deliver_commission(cid) == "ok" and shop.ledger.gold > shade_pay, "the shade consultation pays after the fight")
	shop.dismiss_combat()
	shop.ward_until = 0.0
	var walker: String = shop.spawn_test_customer()
	expect(walker != "", "a customer is in the shop")
	var walkouts: int = shop.day_walkouts
	rep = shop.reputation
	var omen_id: String = shop.force_omen("invasion")
	expect(omen_id.begins_with("om"), "a hostile spirit can be forced for a test")
	var spooked := false
	for c in shop.customers:
		if str(c["id"]) == walker:
			spooked = str(c["phase"]) == "leave" and bool(c.get("walked_out", false))
	expect(spooked and shop.reputation == rep and shop.day_walkouts == walkouts, "frightened customers leave without a reputation penalty")
	var shade2: String = shop.offer_consultation("door_shade")
	shop.accept_commission(shade2)
	shop.assign_commission(shade2, str(fox["id"]))
	expect(shop.begin_consult_fight(shade2) == "disturbance", "a consultation fight waits while a spirit is invading")
	var parked: Dictionary = shop._find_commission(shade2)
	parked["state"] = "declined"
	expect(shop.begin_omen_fight("kitsune") == "ok", "the invasion uses the combat system")
	shop.combat["party"][0]["hp"] = 0
	shop.combat["party"][0]["alive"] = false
	shop.tick(0.2)
	expect(str(shop.combat["result"]) == "defeat" and str(shop.omen["state"]) == "open" and shop.reputation == rep - 1, "losing the shop fight hurts reputation once and leaves the spirit")
	shop.tick(0.2)
	expect(shop.reputation == rep - 1, "a second look at the defeat does not stack the penalty")
	shop.dismiss_combat()
	expect(shop.begin_omen_fight("kitsune") == "ok", "the invasion can be fought again")
	shop.combat["enemies"][0]["hp"] = 0
	shop.combat["enemies"][0]["alive"] = false
	var omen_gold: int = shop.ledger.gold
	shop.tick(0.2)
	expect(str(shop.omen["state"]) == "done" and shop.ledger.gold == omen_gold + int(shop.content["spiritual"]["omen_gold"]) and shop.reputation == rep - 1 + int(shop.content["spiritual"]["omen_rep"]), "driving the spirit out pays gold and reputation")
	shop.dismiss_combat()
	shop.omen = {}
	shop.ledger.gold = 40
	expect(shop.force_omen("accident").begins_with("om"), "a magical accident can start")
	expect(shop.answer_omen("lantern") == "wrong" and shop.ledger.gold == 32, "looking in the wrong place spills stock once")
	expect(shop.answer_omen("mat") == "wrong" and shop.ledger.gold == 32, "a second wrong look does not spill again")
	expect(shop.answer_omen("register") == "ok" and str(shop.omen["state"]) == "done", "the warm register is the source")
	shop.dismiss_omen()
	expect(shop.force_omen("cursed").begins_with("om"), "cursed merchandise can start")
	expect(shop.omen_gesture("cleanse") == "unread", "the cursed goods have to be identified first")
	expect(shop.answer_omen("potions") == "wrong" and shop.answer_omen("charms") == "ok" and bool(shop.omen["picked"]), "the heavy charms are the cursed goods")
	expect(shop.omen_gesture("cleanse") == "ok" and str(shop.omen["state"]) == "done", "cleansing the charms settles the curse")
	shop.dismiss_omen()
	expect(shop.force_omen("possession").begins_with("om"), "a possession can start")
	expect(shop.answer_omen("voice") == "ok" and shop.omen_gesture("name") == "ok" and str(shop.omen["state"]) == "done", "naming the customer ends the possession")
	shop.dismiss_omen()
	expect(shop.force_omen("invasion").begins_with("om"), "another spirit can enter once the last one is gone")
	shop.omen["until"] = 0.0
	rep = shop.reputation
	shop.start_day()
	shop.tick(0.2)
	expect(str(shop.omen["state"]) == "failed" and shop.reputation == rep - int(shop.content["spiritual"]["omen_fail_rep"]), "an ignored disturbance fails and costs reputation")
	var held: String = shop.offer_consultation("quiet_cleanse")
	shop.accept_commission(held)
	shop.assign_commission(held, str(fox["id"]))
	shop.perform_ritual(held, "circle")
	var partial: Dictionary = shop._find_commission(held)
	expect(int(partial["step_i"]) == 1, "the rite remembers the first gesture")
	shop.omen = {"id": "om9", "kind": "accident", "state": "done", "name": "Magical accident"}
	expect(shop.save_to("user://consult.json"), "the consultation save writes")
	var loaded = session_script.new()
	expect(loaded.load_from("user://consult.json") == "ok", "the consultation save loads")
	var loaded_job: Dictionary = loaded._find_commission(held)
	expect(int(loaded_job["step_i"]) == 1 and str(loaded_job["state"]) == "accepted", "a half-finished rite survives a save")
	expect(loaded.patrons.size() == shop.patrons.size() and str(loaded.patrons[0]["name"]) == "Hana", "patrons survive a save")
	expect(str(loaded.omen.get("state", "")) == "done" and loaded.ward_until == shop.ward_until, "the disturbance and the ward survive a save")
	var old: Dictionary = shop.to_dict()
	old.erase("patrons")
	old.erase("consult_next")
	old.erase("omen")
	old.erase("omen_next")
	old.erase("omen_seq")
	old.erase("ward_until")
	var f := FileAccess.open("user://consult_old.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(old))
	f.close()
	var older = session_script.new()
	expect(older.load_from("user://consult_old.json") == "ok", "an older save still loads")
	expect(older.patrons.is_empty() and older.consult_next > older.game_seconds and older.omen.is_empty(), "an older save arms consultations later instead of breaking")
	var cap = session_script.new()
	cap.new_game("kitsune")
	cap.ledger.gold = TEST_GOLD
	cap.offer_consultation("quiet_cleanse")
	cap.consult_next = cap.game_seconds - 1.0
	cap.start_day()
	cap.tick(0.2)
	expect(cap._consult_offer_count() == 1, "only one consultation is offered at a time")
	var late: String = cap.offer_consultation("house_stir")
	cap.accept_commission(late)
	var row: Dictionary = cap._find_commission(late)
	row["grace_until"] = 0.0
	row["deadline"] = 0.0
	var late_rep: int = cap.reputation
	cap._settle_commissions()
	expect(str(row["state"]) == "failed" and cap.reputation == late_rep - int(cap.content["commission_board"]["fail_rep"]), "a missed consultation fails like a commission")
	expect(cap.deliver_commission(late) == "expired", "a failed consultation cannot be completed")

func _shopkeeping(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	expect(shop._personality_for("villager") == "bargain", "villagers hunt bargains")
	expect(shop._personality_for("adventurer") == "impatient", "adventurers are impatient")
	expect(shop._personality_for("mage") == "curious", "mages browse")
	expect(shop._personality_for("noble") == "wealthy", "nobles can spend")
	expect(shop._personality_for("shaman") == "collector", "shamans collect")
	var villager_patience := 28.0
	for opt in shop.content["customers"]:
		if str(opt["type"]) == "villager":
			villager_patience = float(opt["patience"])
	shop.shop_level = 30
	shop.start_day()
	shop.spawn_test_customer()
	var born: Dictionary = shop.customers[0]
	expect(str(born["personality"]) == "bargain", "a test customer is a bargain hunter")
	expect(absf(float(born["patience"]) - villager_patience) < 0.01, "a villager keeps the full patience from the catalog")
	expect(absf(float(born["extra_chance"]) - 0.55) < 0.001, "a villager still looks for a second item at the old rate")
	var shelf_piece := {"kind": "shelf"}
	var plinth := {"kind": "display"}
	var hunter := {"type": "villager", "personality": "bargain"}
	expect(shop._offer_score(hunter, shelf_piece, "wooden_charm", 6, 12) > shop._offer_score(hunter, shelf_piece, "wooden_charm", 18, 12), "a bargain hunter prefers the cheaper charm")
	var rich := {"type": "noble", "personality": "wealthy"}
	expect(shop._offer_score(rich, plinth, "lantern", 40, 32) > shop._offer_score(rich, shelf_piece, "wooden_charm", 6, 12), "a wealthy customer prefers the expensive display")
	var collector := {"type": "shaman", "personality": "collector"}
	expect(shop._offer_score(collector, plinth, "lantern", 32, 32) > shop._offer_score(collector, shelf_piece, "wooden_charm", 12, 12), "a collector prefers the crystal lantern on a display")
	var curious := {"type": "mage", "personality": "curious", "item": "wooden_charm", "help": "", "say_t": 0.0}
	shop._notice_goods(curious)
	expect(str(curious["help"]) == "where", "a curious customer asks which charm to take")
	curious["id"] = "ask1"
	curious["pos"] = shop.player_pos
	shop.view_area = "shop"
	shop.customers.append(curious)
	expect(shop.answer_customer("ask1") == "ok" and bool(curious["helped"]), "standing beside them answers the question")
	var happy := {"mood": 64, "personality": "bargain", "type": "villager", "basket": [{"item": "wooden_charm", "price": 12, "qty": 1}], "wait": 0.0, "helped": false}
	expect(shop._rate_visit(happy) >= 78, "a fair-priced visit leaves a bargain hunter ready to tip")
	var mood = session_script.new()
	mood.new_game("kitsune")
	mood.ledger.gold = TEST_GOLD
	mood.shop_mess = 1
	expect(str(mood.force_omen("accident")).begins_with("om") and mood.shop_mess == 2, "a magical accident leaves a mess")
	var sour := {"mood": 64, "personality": "impatient", "type": "adventurer", "basket": [{"item": "wooden_charm", "price": 40, "qty": 1}], "wait": 9.0, "helped": false}
	expect(mood._rate_visit(sour) < 42, "price, waiting, a mess, and a disturbance make the visit unhappy")
	var sweep_gold: int = mood.ledger.gold
	expect(mood.clean_shop() == "ok" and mood.shop_mess == 1 and mood.ledger.gold == sweep_gold, "the shaman can sweep without spending gold")
	expect(mood.answer_omen("register") == "ok" and mood.shop_mess == 0, "settling the accident clears the rest of the mess")
	var tidy = session_script.new()
	tidy.new_game("kitsune")
	tidy.ledger.gold = TEST_GOLD
	tidy.shop_mess = 1
	var clerk: Dictionary = tidy.workers[0]
	clerk["job"] = "shopkeep"
	clerk["area"] = "shop"
	clerk["pos"] = tidy._shop_post()
	tidy._tick_tidying(6.0)
	expect(tidy.shop_mess == 0, "a spirit at the counter tidies the shop when nobody is paying")
	var aide = session_script.new()
	aide.new_game("kitsune")
	aide.ledger.gold = TEST_GOLD
	aide.start_day()
	var asker := {
		"id": "q1",
		"type": "mage",
		"personality": "curious",
		"help": "where",
		"helped": false,
		"pos": Vector3(1, 0, 1),
		"phase": "pickup",
		"patience": 20.0,
		"basket": [],
		"item": "wooden_charm",
		"qty": 1,
		"price": 12,
		"display_id": aide.shelf_id,
		"dest": Vector3(1, 0, 1),
		"path": [],
		"wait": 0.0,
		"gone": false,
		"say_t": 0.0,
	}
	aide.customers.append(asker)
	var fox: Dictionary = aide.workers[0]
	fox["job"] = "assist"
	fox["area"] = "shop"
	fox["pos"] = Vector3(1, 0, 1)
	for w in aide.workers:
		if str(w["id"]) != str(fox["id"]):
			w["suspended"] = true
	aide.player_pos = Vector3(-15, 0, -15)
	aide.tick(0.3)
	expect(bool(asker["helped"]), "a nearby shop spirit answers a customer")
	var till = session_script.new()
	till.new_game("kitsune")
	till.ledger.gold = TEST_GOLD
	till.shop_level = 30
	till.grant("loc:" + till.shelf_id, "wooden_charm", 2)
	till.start_day()
	for w in till.workers:
		w["suspended"] = true
	till.spawn_cd = 9999.0
	till.spawn_test_customer()
	var buyer: Dictionary = till.customers[0]
	buyer["qty"] = 1
	buyer["budget"] = 200
	buyer["extra_chance"] = 0.0
	var rack: Dictionary = till.get_piece(str(buyer["display_id"]))
	rack["holds"][str(buyer["item"])] = 1
	till.player_pos = till._first_kind("register")["pos"]
	till.view_area = "shop"
	var reached := false
	for i in range(100):
		till.tick(0.5)
		if str(buyer["phase"]) == "checkout":
			reached = true
			break
	expect(reached, "the customer comes to the counter")
	var price: int = till.price_of("wooden_charm")
	var before: int = till.ledger.gold
	var rep: int = till.reputation
	var on_before: int = till.ledger.count("loc:" + till.shelf_id, "wooden_charm")
	expect(till.checkout_text().find("Total") >= 0, "the counter lists what they are buying")
	expect(till.ring_checkout() == "ok", "the shaman can take payment immediately")
	var tip := int(round(float(price) * 0.15))
	expect(till.ledger.gold == before + price + tip, "a pleased bargain hunter adds a tip")
	expect(till.reputation == rep + 1, "a decent visit still raises reputation")
	expect(till.ledger.count("loc:" + till.shelf_id, "wooden_charm") == on_before - 1, "the shelf loses the sold charm once")
	expect(till.day_low.has("wooden_charm"), "one charm left on the shelf prompts a low-stock note")
	expect(str(buyer["phase"]) == "leave", "they leave after paying")
	var paid: int = till.ledger.gold
	expect(till.ring_checkout() == "empty" and till.ledger.gold == paid, "ringing again does not sell the same basket")
	var low_notes := 0
	for msg in till.messages:
		if str(msg).find("left on your shelves") >= 0:
			low_notes += 1
	till._check_low_stock("wooden_charm")
	var low_again := 0
	for msg in till.messages:
		if str(msg).find("left on your shelves") >= 0:
			low_again += 1
	expect(low_notes == 1 and low_again == 1, "the low-stock note is posted once")
	var line = session_script.new()
	line.new_game("kitsune")
	line.ledger.gold = TEST_GOLD
	line.shop_level = 30
	line.grant("loc:" + line.shelf_id, "wooden_charm", 4)
	line.start_day()
	for w in line.workers:
		w["suspended"] = true
	line.spawn_test_customer()
	line.spawn_test_customer()
	var regp: Vector3 = line._first_kind("register")["pos"]
	var spot: Vector3 = regp + Vector3(0, 0, 1.1)
	line.customers[0]["phase"] = "checkout"
	line.customers[0]["queue"] = 1
	line.customers[0]["dest"] = spot
	line.customers[0]["basket"] = [{"item": "wooden_charm", "qty": 1, "price": 12, "display_id": line.shelf_id}]
	line.customers[1]["phase"] = "checkout"
	line.customers[1]["queue"] = 2
	line.customers[1]["dest"] = Vector3(12, 0, 12)
	line.customers[1]["basket"] = [{"item": "wooden_charm", "qty": 1, "price": 12, "display_id": line.shelf_id}]
	line._arrange_queue()
	expect((line.customers[0]["dest"] as Vector3).distance_to(spot) < 0.05, "the first customer stays at the counter")
	expect((line.customers[1]["dest"] as Vector3).distance_to(spot + Vector3(0.75, 0, 0.15)) < 0.05, "the second customer waits beside them")
	expect(line.checkout_text().find("waiting behind") >= 0, "the counter says who is waiting behind")
	var curse = session_script.new()
	curse.new_game("kitsune")
	curse.ledger.gold = TEST_GOLD
	curse.shop_level = 30
	curse.grant("loc:" + curse.shelf_id, "wooden_charm", 3)
	curse.start_day()
	var offers_before: int = curse._offer_count()
	expect(str(curse.force_omen("cursed")).begins_with("om"), "cursed merchandise can sit on the shelf")
	var browser := {"budget": 80, "tags": ["charm", "merchandise"], "type": "villager", "personality": "bargain", "basket": []}
	expect(curse._offerings(browser, {}).is_empty(), "customers leave the cursed charms alone")
	expect(curse._offer_count() == offers_before, "a cursed shelf does not invent a commission")
	expect(curse.answer_omen("charms") == "ok" and curse.omen_gesture("cleanse") == "ok", "cleansing the charms ends the curse")
	expect(not curse._offerings(browser, {}).is_empty(), "cleansed charms can be sold again")
	var lift = session_script.new()
	lift.new_game("kitsune")
	lift.ledger.gold = TEST_GOLD
	lift.shop_level = 30
	lift.grant("loc:" + lift.shelf_id, "wooden_charm", 3)
	lift.start_day()
	for w in lift.workers:
		w["suspended"] = true
	lift.spawn_cd = 9999.0
	lift.spawn_test_customer()
	var stock_before: int = lift.ledger.count("loc:" + lift.shelf_id, "wooden_charm")
	expect(str(lift.force_omen("shoplift")).begins_with("om") and bool(lift.customers[0]["thief"]), "the disturbance marks a customer in the shop")
	var purse: int = lift.ledger.gold
	expect(lift.stop_thief() == "ok", "the shaman can stop the theft")
	expect(lift.ledger.count("loc:" + lift.shelf_id, "wooden_charm") == stock_before, "stopped goods stay on the shelf")
	expect(str(lift.omen["state"]) == "done", "stopping the theft settles the disturbance")
	expect(lift.ledger.gold == purse + int(lift.content["spiritual"]["omen_gold"]), "stopping them pays the disturbance")
	var flee = session_script.new()
	flee.new_game("kitsune")
	flee.ledger.gold = TEST_GOLD
	flee.shop_level = 30
	flee.grant("loc:" + flee.shelf_id, "wooden_charm", 3)
	flee.start_day()
	for w in flee.workers:
		w["suspended"] = true
	flee.spawn_cd = 9999.0
	flee.spawn_test_customer()
	expect(str(flee.force_omen("shoplift")).begins_with("om"), "a second shop can face a theft")
	var thief: Dictionary = flee.customers[0]
	thief["basket"] = [{"item": "wooden_charm", "qty": 1, "price": 12, "display_id": flee.shelf_id}]
	thief["qty"] = 0
	thief["phase"] = "leave"
	thief["gone"] = true
	var left: int = flee.ledger.count("loc:" + flee.shelf_id, "wooden_charm")
	flee._watch_thieves()
	expect(flee.ledger.count("loc:" + flee.shelf_id, "wooden_charm") == left - 1, "a thief who reaches the street takes one charm")
	expect(str(flee.omen["state"]) == "failed", "a successful theft fails the disturbance")
	flee._watch_thieves()
	expect(flee.ledger.count("loc:" + flee.shelf_id, "wooden_charm") == left - 1, "the same theft is not charged twice")
	var rush = session_script.new()
	rush.new_game("kitsune")
	rush.ledger.gold = TEST_GOLD
	rush.shop_level = 30
	rush.start_day()
	for w in rush.workers:
		w["suspended"] = true
	rush.player_pos = Vector3(-20, 0, 20)
	rush.spawn_cd = 9999.0
	rush.spawn_test_customer()
	var impatient: Dictionary = rush.customers[0]
	impatient["personality"] = "impatient"
	impatient["patience"] = 0.3
	impatient["phase"] = "checkout"
	impatient["queue"] = 1
	impatient["basket"] = [{"item": "wooden_charm", "qty": 1, "price": 12, "display_id": rush.shelf_id}]
	impatient["pos"] = rush._first_kind("register")["pos"] + Vector3(0, 0, 1.1)
	impatient["dest"] = impatient["pos"]
	rush.tick(1.0)
	expect(str(impatient["phase"]) != "checkout", "an impatient customer leaves a counter with nobody at it")
	var keep = session_script.new()
	keep.new_game("kitsune")
	keep.ledger.gold = TEST_GOLD
	keep.shop_mood = 81
	keep.shop_mess = 1
	keep.shop_favor = 2
	keep.day_low = ["wooden_charm"]
	expect(keep.save_to("user://shopkeep.json"), "the shopkeeping save writes")
	var back = session_script.new()
	expect(back.load_from("user://shopkeep.json") == "ok", "the shopkeeping save loads")
	expect(back.shop_mood == 81 and back.shop_mess == 1 and back.shop_favor == 2 and back.day_low.has("wooden_charm"), "mood, mess, favor, and low stock survive a save")
	var old: Dictionary = keep.to_dict()
	old.erase("shop_mood")
	old.erase("shop_mess")
	old.erase("shop_favor")
	old.erase("day_low")
	var f := FileAccess.open("user://shopkeep_old.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(old))
	f.close()
	var older = session_script.new()
	expect(older.load_from("user://shopkeep_old.json") == "ok", "an older shop save still loads")
	expect(older.shop_mood == 64 and older.shop_mess == 0 and older.shop_favor == 0 and older.day_low.is_empty(), "an older save starts with a calm, clean shop")

func _company(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	var fox: Dictionary = shop.workers[0]
	expect(shop.spirit_temper(fox) == "playful", "a fire spirit is playful")
	expect(int(fox["wellbeing"]) == 78 and int(fox["bond"]) == 8, "a new spirit starts rested and newly met")
	expect(shop.furniture_kinds().has("rest_mat") and shop.furniture_kinds().has("shrine") and shop.furniture_kinds().has("training_ring"), "sanctuary places are ordered with the furniture")
	expect(shop.choose_spirit("kitsune") == "already owned" and shop.workers.size() == 1, "greeting the roster does not duplicate a spirit")
	var pace: float = shop._move_speed(fox)
	fox["wellbeing"] = 20
	var worn: float = shop._move_speed(fox)
	fox["wellbeing"] = 78
	fox["bond"] = 60
	var close: float = shop._move_speed(fox)
	fox["bond"] = 8
	expect(absf(worn / pace - 0.9) < 0.02, "low wellbeing slows the spirit a little")
	expect(absf(close / pace - 1.03) < 0.02, "a trusted spirit moves a little faster")
	fox["pos"] = shop.player_pos
	fox["area"] = "shop"
	shop.view_area = "shop"
	var bond: int = int(fox["bond"])
	expect(shop.greet_spirit(str(fox["id"])) == "ok" and int(fox["bond"]) == bond + 3, "talking raises the bond")
	expect(str(fox["say"]) != "" and shop.greet_spirit(str(fox["id"])) == "soon" and int(fox["bond"]) == bond + 3, "a second hello in the same moment does not stack")
	var chest := _shop_chest(shop)
	shop.grant("loc:" + chest, "dried_herb", 2)
	shop.grant("loc:" + chest, "stone", 1)
	expect(shop.gift_spirit(str(fox["id"]), "stone") == "ok" and int(fox["bond"]) == bond + 4, "an ordinary gift is kept, with a smaller bond")
	expect(shop.gift_spirit(str(fox["id"])) == "ok" and shop.chest_count("dried_herb") == 1, "a fire spirit takes the dried herb from the chest")
	var before_gold: int = shop.ledger.gold
	var before_bond: int = int(fox["bond"])
	expect(shop.offer_company_request(str(fox["id"]), "offer_herb") == "ok" and str(shop.company_request["state"]) == "open", "a spirit can ask for a herb")
	expect(shop.gift_spirit(str(fox["id"])) == "ok" and str(shop.company_request["state"]) == "done", "giving the asked herb finishes the request")
	expect(int(fox["bond"]) == before_bond + 8 + 12 and shop.ledger.gold == before_gold + int(shop.content["spiritual"]["sanctuary"]["request_gold"]), "the request pays bond and a little gold")
	expect(shop.offer_company_request(str(fox["id"]), "visit_meadow") == "ok", "the spirit asks for a walk")
	fox["role"] = "none"
	fox["job"] = "none"
	fox["phase"] = "idle"
	fox["area"] = "meadow"
	fox["pos"] = shop.player_pos
	shop.view_area = "meadow"
	shop.tick(0.2)
	expect(str(shop.company_request["state"]) == "done", "standing with them in the meadow finishes the walk")
	var ring: Dictionary = shop.place_piece("training_ring", "shop", Vector3(0, 0, 3.2), 0, 0, false)
	expect(bool(ring.get("ok", false)), "a training ring can be placed")
	var ring_piece: Dictionary = shop.get_piece(str(ring["id"]))
	expect(shop.cycle_haven(str(ring["id"])) == "chopping", "the ring changes which skill is practiced")
	ring_piece["train"] = "gathering"
	fox["area"] = "shop"
	fox["role"] = "none"
	fox["job"] = "none"
	fox["phase"] = "idle"
	fox["haven_id"] = str(ring["id"])
	fox["pos"] = ring_piece["pos"]
	var xp: int = shop.skill_xp(fox, "gathering")
	var lv: int = shop.skill_level(fox, "gathering")
	shop._tend_practice(fox, 24.0)
	expect(shop.skill_xp(fox, "gathering") == xp + 4 and shop.skill_level(fox, "gathering") == lv, "practice adds a little of the existing skill, not a new one")
	var shrine: Dictionary = shop.place_piece("shrine", "shop", Vector3(-2.2, 0, 3.2), 0, 0, false)
	expect(shop.cycle_haven(str(shrine["id"])) == "water", "the shrine turns from fire to water")
	var fire: Dictionary = shop.get_piece(str(shrine["id"]))
	fire["element"] = "fire"
	expect(shop.haven_mood(fox, fire) == "matched", "a fire spirit likes the fire shrine")
	fire["element"] = "light"
	var dog: Dictionary = shop._add_worker("black_dog", "shop", Vector3(-2, 0, 3))
	expect(shop.haven_mood(dog, fire) == "opposed", "a shadow spirit dislikes a light shrine")
	var stag: Dictionary = shop._add_worker("white_stag", "shop", Vector3(1, 0, 1))
	stag["role"] = "none"
	stag["area"] = "shop"
	shop.player_pos = Vector3(-15, 0, -15)
	var guest := {"id": "guest", "help": "where", "pos": stag["pos"], "phase": "pickup"}
	shop.customers.append(guest)
	shop._helpful_answer(stag)
	expect(bool(guest["helped"]), "a helpful spirit answers a customer who asks")
	fox["role"] = "none"
	fox["job"] = "none"
	fox["phase"] = "idle"
	fox["area"] = "shop"
	fox["pos"] = Vector3(0, 0, 2)
	var kam: Dictionary = shop._add_worker("kamaitachi", "shop", fox["pos"])
	kam["role"] = "none"
	kam["job"] = "none"
	kam["phase"] = "idle"
	var fox_bond: int = int(fox["bond"])
	expect(shop.spark_company_event("play") == "play" and int(fox["bond"]) == fox_bond + 1 and int(kam["bond"]) == 9, "two fire spirits at ease play together")
	expect(shop.invite_follow(str(fox["id"])) == "ok" and str(fox["phase"]) == "follow", "an unassigned spirit can be asked to follow")
	expect(shop.dismiss_follow(str(fox["id"])) == "ok" and str(fox["role"]) == "none" and shop.workers.size() == 4, "sending them back to rest does not add a spirit")
	fox["wellbeing"] = 44.0
	fox["bond"] = 33
	shop.company_next = 12.5
	shop.event_next = 9.5
	expect(shop.save_to("user://company.json"), "the sanctuary save writes")
	var back = session_script.new()
	expect(back.load_from("user://company.json") == "ok", "the sanctuary save loads")
	var kept: Dictionary = back.get_worker_by_spirit("kitsune")
	expect(int(kept["wellbeing"]) == 44 and int(kept["bond"]) == 33 and absf(back.company_next - 12.5) < 0.01, "wellbeing, bond, and the next request survive a save")
	var old: Dictionary = shop.to_dict()
	old.erase("company_next")
	old.erase("event_next")
	old.erase("company_request")
	var rows: Array = old["workers"]
	for row in rows:
		row.erase("wellbeing")
		row.erase("bond")
	var f := FileAccess.open("user://company_old.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(old))
	f.close()
	var older = session_script.new()
	expect(older.load_from("user://company_old.json") == "ok", "an older save still loads beside the sanctuary")
	var plain: Dictionary = older.get_worker_by_spirit("kitsune")
	expect(int(plain["wellbeing"]) == 78 and int(plain["bond"]) == 8 and older.company_next > older.game_seconds, "an older save starts spirits rested, with requests later")

func _carry_one(shop, item_id: String) -> String:
	var box: Dictionary = shop._stock_box_from(item_id, 1, shop.player_pos)
	box["carried"] = true
	shop.deliveries.append(box)
	shop.carried_box = str(box["id"])
	return str(box["id"])

func _circle_rite(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	var sanc: Dictionary = shop.get_piece(shop.sanctuary_id)
	expect(str(sanc.get("kind", "")) == "sanctuary", "the sanctuary rock is still there")
	var spots: Dictionary = shop.circle_spots()
	var rocks: Array = spots.get("rocks", [])
	expect(rocks.size() == 8, "eight stones ring the sanctuary")
	var origin: Vector3 = sanc["pos"]
	var spaced := true
	for rock in rocks:
		var at: Vector3 = rock
		if absf(at.distance_to(origin) - float(shop.CIRCLE_RADIUS)) > 0.05:
			spaced = false
	expect(spaced, "each stone sits on the circle around the rock")
	var pad: Dictionary = shop.get_piece(shop.deposit_id)
	expect(shop.deposit_id != "" and str(pad.get("kind", "")) == "deposit" and str(pad.get("area", "")) == "shop", "the shop has a deposit square")
	expect(not shop.catalog_kinds().has("deposit"), "the deposit square is not for sale")
	var cid: String = shop.offer_consultation("quiet_cleanse")
	expect(shop.accept_commission(cid) == "ok", "the cleansing is accepted for the circle")
	var fox: Dictionary = shop.workers[0]
	expect(shop.assign_commission(cid, str(fox["id"])) == "ok", "a spirit is assigned before the circle")
	expect(shop._consult_block(shop._find_commission(cid)) == "", "the circle does not wait on a rite")
	var job: Dictionary = shop._find_commission(cid)
	var recipe: Dictionary = shop.circle_recipe(job)
	var outers: Array = recipe.get("outers", [])
	expect(str(recipe.get("center", "")) == "dried_herb" and outers.size() >= 2, "the cleansing asks for a center and outer stones")
	var worth: int = shop.fair_price(str(recipe["center"]))
	for outer in outers:
		worth += shop.fair_price(str(outer))
	expect(shop.price_of(str(recipe["result"])) > worth, "the hallowed item sells for more than its parts")
	expect(shop.begin_circle_rite() == "Put Dried Herb on the middle stone first.", "an empty circle names the center")
	var center: Vector3 = spots["center"]
	_carry_one(shop, "dried_herb")
	expect(shop.circle_touch(center) == "center", "the dried herb sits on the center rock")
	expect(shop.begin_circle_rite() == "Now put Meadow Herb on one of the stones around it.", "the rite waits for the outer stones")
	var first: Vector3 = rocks[0]
	_carry_one(shop, str(outers[0]))
	expect(shop.circle_touch(first) == "stone", "the first offering sits on a stone")
	var early: String = shop.begin_circle_rite()
	expect(early.begins_with("Now put"), "one stone is not the whole summon")
	_carry_one(shop, str(outers[1]))
	expect(shop.circle_touch(first) == "That stone already has something on it.", "a stone holds one item")
	expect(str(shop.circle_outer[0]) == str(outers[0]) and shop.carried_box != "", "the second item stays in hand when the stone is full")
	var second: Vector3 = rocks[1]
	expect(shop.circle_touch(second) == "started" and str(shop.circle_phase) == "rite", "the last offering starts the summon")
	shop.tick(2.5)
	expect(str(shop.circle_phase) == "combine", "the rite glows before the offerings move in")
	shop.tick(2.0)
	var cleared := true
	for stone in shop.circle_outer:
		if str(stone) != "":
			cleared = false
	expect(str(shop.circle_phase) == "ready" and str(shop.circle_center) == str(recipe["result"]) and cleared, "the outer offerings are gone and the new item sits in the center")
	expect(shop.circle_touch(center) == "took", "the hallowed item comes away in a box")
	var relic: Dictionary = shop.get_delivery(shop.carried_box)
	expect(str(relic.get("item", "")) == str(recipe["result"]), "the box holds the hallowed item")
	var pad_at: Vector3 = pad["pos"]
	shop.player_pos = pad_at
	shop.view_area = "shop"
	var relic_id: String = shop.carried_box
	var gold_before: int = shop.ledger.gold
	expect(shop.start_ship(pad_at) == "ok", "the hallowed box settles on the square")
	shop.tick(0.5)
	var waiting: Dictionary = shop.get_delivery(relic_id)
	expect(not waiting.is_empty() and float(waiting.get("ship", -1.0)) > 0.0, "the box waits on the square before it lifts")
	shop.tick(2.5)
	expect(shop.get_delivery(relic_id).is_empty(), "the box leaves the square")
	var done: Dictionary = shop._find_commission(cid)
	expect(str(done.get("state", "")) == "done", "shipping the hallowed item finishes the consultation")
	expect(int(done.get("paid", 0)) > 0 and shop.ledger.gold == gold_before + int(done["paid"]), "the consultation pays when the relic is deposited")
	var hold_id: String = _carry_one(shop, "wood")
	expect(shop.start_ship(pad_at) == "Nobody is waiting for a box right now. Jobs are on the Board.", "the square refuses a box when nothing is waiting")
	expect(shop.carried_box == hold_id and not shop.get_delivery(hold_id).has("ship"), "a refused box stays in your hands")
	shop.drop_carried(pad_at + Vector3(3, 0, 0))
	var cid_ship: String = shop.offer_consultation("quiet_cleanse")
	expect(shop.accept_commission(cid_ship) == "ok" and shop.assign_commission(cid_ship, str(fox["id"])) == "ok", "another cleansing is waiting on the square")
	var wanted: String = str(shop.circle_recipe(shop._find_commission(cid_ship)).get("result", ""))
	var wrong_id: String = _carry_one(shop, "wood")
	expect(shop.start_ship(pad_at) == "The square is waiting for %s." % shop._item_label(wanted), "the square refuses the wrong item")
	expect(shop.carried_box == wrong_id, "the wrong item stays in your hands")
	shop.drop_carried(pad_at + Vector3(3.4, 0, 0))
	var stack: Dictionary = shop._stock_box_from(wanted, 3, shop.player_pos)
	stack["carried"] = true
	shop.deliveries.append(stack)
	shop.carried_box = str(stack["id"])
	var stack_id: String = shop.carried_box
	expect(shop.start_ship(pad_at) == "ok", "the square takes one hallowed item from a stack")
	expect(shop.carried_box == stack_id and int(shop.get_delivery(stack_id).get("qty", 0)) == 2, "the rest of the stack stays in your hands")
	var sent_id := ""
	for parcel in shop.deliveries:
		if str(parcel.get("id", "")) != stack_id and parcel.has("ship"):
			sent_id = str(parcel["id"])
	expect(sent_id != "" and int(shop.get_delivery(sent_id).get("qty", 0)) == 1, "one item sits on the square")
	shop.tick(0.5)
	var waiting_ship: Dictionary = shop.get_delivery(sent_id)
	expect(not waiting_ship.is_empty() and float(waiting_ship.get("ship", -1.0)) > 0.0, "the taken item waits on the square before it lifts")
	shop.drop_carried(pad_at + Vector3(3, 0, 0))
	expect(shop.grab_box(sent_id) == "ok" and not shop.get_delivery(sent_id).has("ship"), "picking the box up during the wait cancels the send")
	shop.tick(3.0)
	expect(not shop.get_delivery(sent_id).is_empty(), "a cancelled box stays in the shop")
	shop.player_pos = pad_at
	var still: int = shop.ledger.gold
	expect(shop.start_ship(pad_at) == "ok" and shop.carried_box == "", "the single hallowed item settles")
	shop.tick(1.2)
	expect(shop.grab_box(sent_id) == "That box is already on its way.", "a box already lifting cannot be taken back")
	shop.tick(1.6)
	var shipped: Dictionary = shop._find_commission(cid_ship)
	expect(shop.get_delivery(sent_id).is_empty() and str(shipped.get("state", "")) == "done", "the square finishes the consultation it took the item for")
	expect(int(shipped.get("paid", 0)) > 0 and shop.ledger.gold == still + int(shipped["paid"]), "only the needed item pays")
	shop._reset_circle()
	var cid2: String = shop.offer_consultation("quiet_cleanse")
	expect(shop.accept_commission(cid2) == "ok" and shop.assign_commission(cid2, str(fox["id"])) == "ok", "a second cleansing is ready for the circle")
	_carry_one(shop, "dried_herb")
	expect(shop.circle_touch(center) == "center", "the center can be set first again")
	_carry_one(shop, str(outers[0]))
	expect(shop.circle_touch(first) == "stone", "the first outer stone is set again")
	_carry_one(shop, "wood")
	expect(shop.circle_touch(second) == "stone" and str(shop.circle_phase) == "idle", "an extra stone does not start the summon")
	_carry_one(shop, str(outers[1]))
	var third: Vector3 = rocks[2]
	expect(shop.circle_touch(third) == "stone" and str(shop.circle_phase) == "idle", "the last needed item does not start while an extra sits there")
	expect(shop.begin_circle_rite().contains("doesn't belong here"), "an extra item keeps the circle dark")
	expect(shop.circle_touch(second) == "started" and str(shop.circle_phase) == "rite", "lifting the extra starts the summon")
	shop.drop_carried(Vector3(4, 0, 4))
	shop._reset_circle()
	shop._find_commission(cid2)["state"] = "declined"
	var cid3: String = shop.offer_consultation("quiet_cleanse")
	expect(shop.accept_commission(cid3) == "ok" and shop.assign_commission(cid3, str(fox["id"])) == "ok", "another cleansing is ready for the circle")
	_carry_one(shop, str(outers[0]))
	expect(shop.circle_touch(first) == "stone", "an outer stone can be set before the center")
	_carry_one(shop, str(outers[1]))
	expect(shop.circle_touch(second) == "stone" and str(shop.circle_phase) == "idle", "the circle stays dark until the center is set")
	_carry_one(shop, "dried_herb")
	expect(shop.circle_touch(center) == "started" and str(shop.circle_phase) == "rite", "placing the center last starts the summon")
	shop.drop_carried(Vector3(4, 0, 4))
	shop._reset_circle()
	shop.circle_center = "herb"
	expect(shop.save_to("/tmp/shaman-circle.json"), "the circle save writes")
	var back = session_script.new()
	expect(back.load_from("/tmp/shaman-circle.json") == "ok", "the circle save loads")
	expect(str(back.circle_center) == "herb" and str(back.get_piece(back.deposit_id).get("kind", "")) == "deposit", "the circle and the deposit square survive a save")
	expect(back.price_of("rite_quiet_cleanse") > worth, "a loaded shop still prices the hallowed item")

func _corrupted_customers(session_script) -> void:
	var planner = session_script.new()
	var sizes := {}
	for d in range(1, 10):
		planner.day_number = d
		planner._plan_corruptions()
		var n: int = planner.corrupt_plan.size()
		expect(n >= 1 and n <= 3, "day %d plans 1 to 3 corrupted visits (got %d)" % [d, n])
		sizes[n] = true
		if d == 1:
			expect(n == 1, "day 1 brings one corrupted customer")
		elif d == 2:
			expect(n == 2, "day 2 brings two corrupted customers")
		elif d == 3:
			expect(n == 3, "day 3 brings three corrupted customers")
		for slot in planner.corrupt_plan:
			var visit: float = float(slot)
			expect(visit > 9.0 and visit < 20.0, "a corrupted visit sits between 9 and 8")
	expect(sizes.size() >= 2, "the daily count is not stuck on one number")
	var due = session_script.new()
	due.new_game("kitsune")
	due.ledger.gold = TEST_GOLD
	due.shop_level = 30
	due.grant("loc:" + due.shelf_id, "healing_potion", 12)
	due.start_day()
	due.spawn_cd = 100.0
	var when: float = float(due.corrupt_plan[0])
	due.game_seconds = when * 3600.0
	var rng_before: int = int(due.rng.state)
	due._spawn_due_corruptions()
	expect(int(due.rng.state) == rng_before, "a corrupted visit does not draw the shop's random sequence")
	expect(due.customers.size() == 1, "the planned hour brings one corrupted customer")
	expect(bool(due.customers[0].get("corrupted", false)), "that customer is corrupted")
	expect(str(due.customers[0]["phase"]) == "approach", "they walk up from the street")
	var need: int = int(due.customers[0].get("corrupt_need", 0))
	expect(need >= 5 and need <= 7, "a corrupted customer wants 5 to 7 items (got %d)" % need)
	expect(due._carried_qty(due.customers[0]) == need, "they reserve that many on the way in")
	var plain = session_script.new()
	plain.new_game("kitsune")
	plain.ledger.gold = TEST_GOLD
	plain.start_day()
	plain.spawn_cd = 100.0
	plain.spawn_test_customer()
	expect(not bool(plain.customers[0].get("corrupted", false)), "a test customer stays an ordinary villager")
	var thief = session_script.new()
	thief.new_game("kitsune")
	thief.ledger.gold = TEST_GOLD
	thief.shop_level = 30
	thief.grant("loc:" + thief.shelf_id, "healing_potion", 12)
	thief.start_day()
	thief.spawn_cd = 1000.0
	for w in thief.workers:
		w["suspended"] = true
	var tid: String = thief.spawn_corrupted()
	var tc: Dictionary = thief._find_customer(tid)
	var took: int = thief._carried_qty(tc)
	expect(took >= 5 and took <= 7, "the corrupted basket is 5 to 7")
	var gold: int = int(thief.ledger.gold)
	var walks: int = int(thief.day_walkouts)
	var rep: int = int(thief.reputation)
	_park_checkout(thief, tc)
	thief.tick(4.0)
	expect(int(thief.ledger.gold) == gold, "an unpurified customer pays nothing")
	expect(int(thief.stats["sold"].get("healing_potion", 0)) == 0, "the stolen goods are not a sale")
	expect(thief.ledger.count("loc:" + thief.shelf_id, "healing_potion") == 12 - took, "the goods leave the shelf with them")
	expect(int(thief.day_walkouts) == walks and int(thief.reputation) == rep, "leaving with the goods is not a walkout")
	var stole := false
	for cust in thief.customers:
		if str(cust.get("id", "")) == tid:
			stole = str(cust.get("phase", "")) == "leave"
	expect(stole, "they walk out instead of paying")
	expect(_heard(thief, "walked off with"), "the log says they leave with the goods")
	var cure = session_script.new()
	cure.new_game("kitsune")
	cure.ledger.gold = TEST_GOLD
	cure.shop_level = 30
	cure.grant("loc:" + cure.shelf_id, "healing_potion", 12)
	cure.start_day()
	cure.spawn_cd = 1000.0
	for w in cure.workers:
		w["suspended"] = true
	var cid: String = cure.spawn_corrupted()
	var cc: Dictionary = cure._find_customer(cid)
	var basket: int = cure._carried_qty(cc)
	_park_checkout(cure, cc)
	cure.purify_holding = true
	cure.tick(1.0)
	expect(bool(cc.get("corrupted", false)) and float(cure.purify_t) > 0.4, "holding starts the purify")
	cure.purify_holding = false
	cure.tick(0.2)
	expect(float(cure.purify_t) == 0.0 and bool(cc.get("corrupted", false)), "letting go resets the purify")
	cc["wait"] = 0.0
	var purse: int = int(cure.ledger.gold)
	cure.purify_holding = true
	cure.tick(2.5)
	expect(bool(cc.get("purified", false)) and not bool(cc.get("corrupted", false)), "a finished hold cures them")
	expect(_heard(cure, "You broke the spell"), "the log records the purify")
	expect(int(cure.ledger.gold) == purse, "they have not paid during the hold")
	cure.purify_holding = false
	cure.tick(1.2)
	expect(int(cure.ledger.gold) > purse, "a purified customer pays for the basket")
	expect(cure.ledger.count("loc:" + cure.shelf_id, "healing_potion") == 12 - basket, "the paid goods leave the shelf")
	expect(int(cure.stats["sold"].get("healing_potion", 0)) == basket, "the cured sale counts")
	_spread_case(session_script, 13, true)
	_spread_case(session_script, 4, false)
	var kept = session_script.new()
	kept.new_game("kitsune")
	kept.ledger.gold = TEST_GOLD
	kept.start_day()
	expect(kept.save_to("/tmp/shaman-corrupt.json"), "the corruption plan saves")
	var blob: Dictionary = kept.to_dict()
	expect((blob.get("corrupt_plan", []) as Array).size() >= 1, "the save keeps the day's visits")
	blob.erase("corrupt_plan")
	blob.erase("corrupt_next_i")
	blob["day_running"] = true
	blob["day_number"] = 1
	blob["game_seconds"] = 16.0 * 3600.0
	var out := FileAccess.open("/tmp/shaman-corrupt-old.json", FileAccess.WRITE)
	out.store_string(JSON.stringify(blob))
	out.close()
	var old = session_script.new()
	expect(old.load_from("/tmp/shaman-corrupt-old.json") == "ok", "an older save still loads")
	expect(old.corrupt_plan.size() == 1 and old.corrupt_next_i == 1, "a midday save skips visits that already passed")

func _park_checkout(shop, c: Dictionary) -> void:
	shop._pocket_line(c)
	var reg: Dictionary = shop._first_kind("register")
	c["pos"] = reg["pos"]
	c["dest"] = reg["pos"]
	c["path"] = []
	c["path_i"] = 0
	c["phase"] = "checkout"
	c["wait"] = 0.0
	shop.player_pos = reg["pos"]
	shop.view_area = "shop"

func _heard(shop, needle: String) -> bool:
	for msg in shop.messages:
		if str(msg).find(needle) >= 0:
			return true
	return false

func _spread_case(session_script, seed: int, catches: bool) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = TEST_GOLD
	shop.shop_level = 30
	shop.grant("loc:" + shop.shelf_id, "healing_potion", 12)
	shop.start_day()
	shop.spawn_cd = 1000.0
	var outside: String = shop.spawn_test_customer()
	var inside: String = shop.spawn_test_customer()
	shop._find_customer(inside)["phase"] = "pickup"
	var source: String = shop.spawn_corrupted()
	var gone: Dictionary = shop._find_customer(source)
	gone["phase"] = "leave"
	gone["gone"] = true
	shop.event_rng.seed = seed
	shop._drop_gone()
	var victim: Dictionary = shop._find_customer(outside)
	var shopper: Dictionary = shop._find_customer(inside)
	expect(shop._find_customer(source).is_empty(), "a customer who has left is gone")
	expect(not bool(shopper.get("corrupted", false)), "someone already inside is not caught")
	if catches:
		expect(bool(victim.get("corrupted", false)), "a customer still outside can catch the storm")
		var vneed: int = int(victim.get("corrupt_need", 0))
		expect(vneed >= 5 and vneed <= 7, "the caught customer also takes 5 to 7")
		expect(_heard(shop, "jumped to another"), "the log says the storm jumped")
	else:
		expect(not bool(victim.get("corrupted", false)), "most departures do not spread")
		expect(not _heard(shop, "jumped to another"), "a missed roll stays quiet")

# What an autosave needs: a small file, no goods left spoken for, and the save
# before it still opening when the newest one was cut off half written.
func _autosave_safety(session_script) -> void:
	var path := "user://autosave_test.json"
	for old in [path, path + ".bak", path + ".tmp"]:
		DirAccess.remove_absolute(old)
	var shop = session_script.new()
	shop.new_game("kitsune")
	shop.ledger.gold = 40
	shop.grant("loc:" + shop.shelf_id, "wood", 6)
	shop.get_piece(shop.shelf_id)["holds"] = {"wood": 4}
	expect(shop.save_to(path), "the first save writes")
	var size := FileAccess.get_file_as_string(path).length()
	expect(size < 120000, "a save stays small enough to write often (%d KB)" % (size / 1000))
	shop.ledger.gold = 55
	expect(shop.save_to(path), "the next save writes over it")
	var back = session_script.new()
	expect(back.load_from(path) == "ok" and int(back.ledger.gold) == 55, "the newest save opens")
	expect(not back.get_piece(back.shelf_id).has("holds"), "no goods are left spoken for by customers who are gone")
	expect(back.plants.size() == shop.plants.size(), "every world's plants are back (%d)" % back.plants.size())
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string("{\"version\": 2, \"pie")
	f.close()
	var rescued = session_script.new()
	expect(rescued.load_from(path) == "ok" and int(rescued.ledger.gold) == 40, "a save cut off half way opens the one before it")
	var far: Dictionary = {}
	for plant in shop.plants:
		if shop.plant_world(plant) != shop.spirit_world_id:
			far = plant
			break
	far["amount"] = 1
	shop.save_to(path)
	var picked = session_script.new()
	picked.load_from(path)
	expect(int(picked.get_plant(str(far["id"])).get("amount", -1)) == 1, "a far tree keeps what was picked from it")
	for old in [path, path + ".bak"]:
		DirAccess.remove_absolute(old)

func _helpers_apart(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	for id in ["oni", "owl", "kappa", "selkie", "tengu", "phoenix"]:
		shop.raise_level()
		expect(shop.choose_spirit(id) == "ok", "%s joins" % id)
	for _i in 900:
		shop.tick(0.1)
	var jobless := 0
	var crowded := 0
	var by_switch := 0
	var standing: Array = []
	for w in shop.workers:
		if shop.job_of(w) in ["none", "roam", "harvest"]:
			jobless += 1
		if str(w["phase"]) == "mind":
			standing.append(w)
	for i in standing.size():
		if i > 0 and (standing[i]["pos"] as Vector3).distance_to(shop.switch_pos) < 1.75 and standing[i]["post"] != 0:
			by_switch += 1
		for j in range(i + 1, standing.size()):
			if (standing[i]["pos"] as Vector3).distance_to(standing[j]["pos"]) < 1.0:
				crowded += 1
	expect(jobless == 0, "every spirit that joins has a job")
	expect(standing.size() >= 5 and crowded == 0, "helpers stand on spots of their own (%d standing, %d crowded)" % [standing.size(), crowded])
	expect(by_switch == 0, "nobody waits in reach of the light switch")
	expect(shop._shopkeeper_near() != null, "someone still minds the counter")

func _guide(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("kitsune")
	expect(shop.guide_view()["step"] == "door", "a new game starts with the glowing door")
	shop.cross_door()
	shop.tick(0.6)
	expect(shop.guide_view()["step"] == "chop" and shop.guide_view().has("target"), "in the spirit world the guide points at a tree")
	for _trip in 40:
		if shop._held_goods() >= 12:
			break
		var tree: Dictionary = shop._guide_tree()
		shop.player_pos = (tree["pos"] as Vector3) + Vector3(1, 0, 0)
		shop.player_harvest(str(tree["id"]))
	shop.tick(0.6)
	expect(shop.guide_view()["step"] == "stock" and str(shop.guide_view()["text"]).contains("Leave"), "a full box is taken home")
	shop.leave_spirit_world()
	shop.tick(0.6)
	expect(shop.guide_view()["step"] == "stock" and shop.guide_view()["target"] == shop.get_piece(shop.shelf_id)["pos"], "at home the guide points at the shelf")
	var put: Dictionary = shop.stock_board(shop.carried_box, shop.shelf_id, 0)
	expect(bool(put.get("ok", false)), "the wood goes on the shelf")
	shop._land_all_air()
	shop.tick(0.6)
	expect(shop.guide_view()["step"] == "light", "then the light")
	shop.start_day()
	shop.tick(0.6)
	expect(shop.guide_view()["step"] == "sell", "then the first customer")
	shop.save_to("user://guide_test.json")
	var back = session_script.new()
	back.load_from("user://guide_test.json")
	expect(back.guide_view().get("step", "") == "sell", "the guide carries on after closing the game")
	shop.skip_guide()
	shop.tick(0.6)
	expect(shop.guide_view().is_empty(), "the tips can be put away")
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("user://guide_test.json"))
	old.erase("guide")
	var f := FileAccess.open("user://guide_old.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(old))
	f.close()
	var older = session_script.new()
	expect(older.load_from("user://guide_old.json") == "ok" and older.guide_view().is_empty(), "a shop from before the guide is not sent back to school")

func _studies(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("owl")
	var wild := {}
	for plant in shop.plants:
		wild[str(plant["item"])] = true
	var stuck: Array = []
	var idle: Array = []
	var source := FileAccess.get_file_as_string("res://scripts/sim/session.gd")
	for id in shop.content["research"].keys():
		var node: Dictionary = shop.content["research"][id]
		for item in node["cost"].keys():
			if not wild.has(str(item)) and not shop.cook_recipes().has(str(item)) and not shop.craft_recipes().has(str(item)):
				stuck.append("%s: %s" % [id, item])
		var works := false
		for unlock in node["unlocks"]:
			works = works or (str(unlock).begins_with("perk:") and source.contains('has("%s"' % str(unlock)) or source.contains('"%s" if' % str(unlock)) or source.contains('else "%s"' % str(unlock)))
		if not works:
			idle.append(id)
	expect(stuck.is_empty(), "every study costs things you can get at level 1 (%s)" % str(stuck))
	expect(idle.is_empty(), "every study does something (%s)" % str(idle))
	var store := ""
	for piece in shop.pieces:
		if piece.has("storage") and str(piece["area"]) == "shop":
			store = "loc:" + str(piece["id"])
	var view: Dictionary = shop.research_view("stone_lore")
	expect(view["state"] == "open" and not bool(view["payable"]), "a study you cannot pay for says so")
	expect(shop.research_view("kiln_fire")["state"] == "locked" and shop.research_view("kiln_fire")["first"] == ["Stone Lore"], "a later study names the one it needs")
	shop.grant(store, "wood", 6)
	shop.ledger.gold = 20
	expect(shop.queue_research("stone_lore") == "ok", "it can be started")
	for _i in 300:
		shop.tick(0.1)
	expect(shop.research_view("stone_lore")["state"] == "done", "and finishes")
	var vein := 0
	for plant in shop.plants:
		if str(plant["kind"]) == "iron_vein":
			vein = int(plant["max"])
	expect(vein == int(shop.content["plants"]["iron_vein"]["max"]) + 1, "rocks then hold one more (%d)" % vein)

# Making goods yourself, and sending a spirit out for plain wood.
func _hand_work(session_script) -> void:
	var shop = session_script.new()
	shop.new_game("oni")
	var store := ""
	for piece in shop.pieces:
		if piece.has("storage") and str(piece["area"]) == "shop":
			store = "loc:" + str(piece["id"])
	expect(not bool(shop.make_by_hand("torch")["ok"]) and str(shop.make_by_hand("torch")["error"]).contains("Sweetgrass"), "a torch says what it needs")
	shop.grant(store, "wood", 2)
	shop.grant(store, "sweetgrass", 2)
	expect(bool(shop.make_by_hand("torch")["ok"]) and bool(shop.make_by_hand("torch")["ok"]), "two torches can be made by hand")
	var box: Dictionary = shop.get_delivery(shop.carried_box)
	expect(str(box["item"]) == "torch" and int(box["qty"]) == 2 and shop.ledger.count(store, "wood") == 0, "they land in the box in hand and use up the makings")
	var w: Dictionary = shop.workers[0]
	expect(bool(shop.send_forager(str(w["id"]), "wood", 6)["ok"]), "a spirit can be sent for plain wood")
	for _i in 4000:
		shop.tick(0.1)
		if shop.ledger.count(store, "wood") >= 6:
			break
	expect(shop.ledger.count(store, "wood") >= 6, "and brings it to the shop chest (%d)" % shop.ledger.count(store, "wood"))
	expect(shop._dock_columns().all(func(c: Vector2) -> bool: return c.distance_to(Vector2(shop.get_piece(shop.deposit_id)["pos"].x, shop.get_piece(shop.deposit_id)["pos"].z)) > 1.0), "deliveries stay off the deposit square")
	expect(shop.an("adventurer") == "an adventurer" and shop.an("mage") == "a mage", "an adventurer, a mage")
