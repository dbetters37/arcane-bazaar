class_name GameSession
extends RefCounted

## Persistent shop simulation. Presentation reads this state.
## Ticking does not depend on which area is on screen.

const SAVE_VERSION := 2
const SHOP_FLOOR_HALF := 22.0
const DAY_OPEN_HOUR := 8.0
const DAY_CLOSE_HOUR := 21.0
const CHECKOUT_SECONDS := 3.2
const PURIFY_SECONDS := 2.4
const CORRUPT_SPREAD := 0.25
const STUCK_GIVE_UP_SECONDS := 30.0
const STUCK_GONE_SECONDS := 20.0
const COIN_SECONDS := 3.0

var content: Dictionary = {}
var spirits: Dictionary = {}
var ledger: ItemLedger = ItemLedger.new()
var rng := RandomNumberGenerator.new()

var pieces: Array = []
var sigils: Array = []
var plants: Array = []
# The spirit world behind the otherworld door is made of the approved worlds
# in data/spirit_worlds.json, laid side by side like tiles. The first one is
# home: it holds the door, the chest and the sanctuary. Walking off any edge
# of a world walks into the next one, so the spirit world seems endless.
# world_tile is which tile the shaman is in; home is (0, 0). With no approved
# worlds the old fixed meadow layout is used.
var spirit_world_id := ""
var spirit_worlds: Dictionary = {}
var world_tile := Vector2i.ZERO
var kitchen_built := false
var craft_built := false
var craft_hints := {}
var _hit_kind := "magic"
var cook_hints := {}
var seeds := {}
var workers: Array = []
var customers: Array = []
var goals: Array = []
var rules: Array = []
var contracts: Array = []
var commissions: Array = []
var commission_next := 0.0
var commission_seq := 1
var _fresh_board := false
var patrons: Array = []
var consult_next := 0.0
var omen: Dictionary = {}
var omen_next := 0.0
var omen_seq := 1
var ward_until := 0.0
var company_next := 0.0
var event_next := 0.0
var event_seq := 1
var company_request: Dictionary = {}
var templates: Array = []
var research_queue: Array = []
var research_done: Array = []
var research_active: Dictionary = {}
var sales: Array = []
var problems: Array = []
var planner_problems: Array = []
var messages: Array = []
var selection: Array = []
var undo_stack: Array = []
var redo_stack: Array = []
var blueprints: Array = []

var unlocked: Dictionary = {}
var owned: Array = []
var grants_pending: int = 0
var shop_level: int = 1
var shop_xp: int = 0
var reputation: int = 12
var hours := {"open": 8, "close": 21, "always": false, "closed": false}
var day_running := false
var light_on := false
var day_number := 0
var day_earned := 0
var day_spent := 0
var day_walkouts := 0
var day_sold_out: Array = []
# Items that have been on a shelf at least once. Until then nobody complains
# that the shop is out of them.
var ever_stocked: Array = []
var day_low: Array = []
var shop_mood := 64
var shop_mess := 0
var shop_favor := 0
var tidy_t := 0.0
var queue_seq := 1
var gold_earned := 0
var gold_spent := 0
var deliveries: Array = []
var carried_box := ""
var air_stock: Array = []
var edit_active := false
# The shaman was set down in the shop only to edit it, so their spot there is not real.
var player_parked := false
var edit_snapshot: Array = []
const BOARD_LIMIT := 12
const BOX_LIMIT := 12
const FORAGE_KEEP := 12
const COOK_KEEP := 24
# The prep counter holds the hauler's deliveries for the cook and a short stack of boxed results.
const PREP_CAP := 48
const PACK_STACK := 3
const PREP_BATCHES := 3
# One carton is 0.40 tall and rests on the shop floor (the floor tile tops out at 0.20).
# A column holds six, which fills the wall height, then the next column starts beside it.
const CARTON_H := 0.40
const CARTON_DROP := 2.4
const DOCK_FLOOR := 0.012
const STACK_MAX := 6
const FALL_GAP := 0.08
# A good on a shelf occupies this much floor space, so a customer has to step around it.
const ITEM_RADIUS := 0.28
# How far in front of a display's face a customer stands to shop it.
const SHOP_STEP_BACK := 0.55
var day_reports: Array = []
var switch_pos := Vector3(1.55, 0, -5.45)
var price_overrides: Dictionary = {}
var markups: Dictionary = {}
var perks: Dictionary = {}

var view_area: String = "shop"
var player_pos := Vector3.ZERO
var player_floor: int = 0
var camera_mode: String = "third"
var show_routes: bool = false
var snap: bool = true
var visual_loaded: bool = true

var meadow_gate := Vector3(0, 0, 0)
var shop_gate := Vector3(0, 0, 4)
var street_inside := Vector3(0, 0, -3)
# The first-day guide: which step the player is on, or "done".
var guide := {"step": "done"}
var checkpoint := {"area": "shop", "pos": Vector3(0, 0, 0), "floor": 0}
var bounds := {
	"shop": {"min": Vector2(-22, -22), "max": Vector2(22, 22)},
	"meadow": {"min": Vector2(-36, -36), "max": Vector2(36, 36)},
	"forest": {"min": Vector2(-28, -28), "max": Vector2(28, 28)},
	"crystal": {"min": Vector2(-28, -28), "max": Vector2(28, 28)},
	"ember": {"min": Vector2(-28, -28), "max": Vector2(28, 28)},
	"grove": {"min": Vector2(-28, -28), "max": Vector2(28, 28)},
}

var navs: Dictionary = {}
var extra_blocked: Dictionary = {}
var next_id: int = 1
var sim_time: float = 0.0
var game_seconds: float = 8.0 * 3600.0
# Shop time waits here until a full ten minutes is due, then the clock jumps.
var clock_bank: float = 0.0
var spawn_cd: float = 8.0
var corrupt_plan: Array = []
var corrupt_next_i: int = 0
var event_rng := RandomNumberGenerator.new()
var purify_id := ""
var purify_t := 0.0
var purify_holding := false
var purify_pointer := ""
var research_pause: String = ""
var planner_cd: float = 0.0
var access_cd: float = 0.0
var started: bool = false
var portal_id: String = ""
var front_door_id: String = ""
var meadow_portal_id: String = ""
var sanctuary_id: String = ""
var deposit_id: String = ""
var circle_center := ""
var circle_outer: Array = ["", "", "", "", "", "", "", ""]
var circle_phase := "idle"
var circle_t := 0.0
var circle_result := ""
var circle_job := ""
var circle_pop := -2
var circle_pop_t := 0.0
const CIRCLE_ROCKS := 8
const CIRCLE_RADIUS := 2.6
const RITE_SECONDS := 2.4
const COMBINE_SECONDS := 1.8
const SHIP_HOLD := 1.15
const SHIP_LIFT := 1.45
var shelf_id: String = ""
var stats := {
	"harvested": {},
	"granted": {},
	"refunded": {},
	"crafted": {},
	"sold": {},
	"ticks": 0,
}
var combat: Dictionary = {}
var combat_input: Dictionary = {}
var unknown_ops: Array = []

const EFFECT_OPS: PackedStringArray = [
	"damage", "damage_aoe", "damage_if", "damage_if_shield", "damage_if_self_below",
	"damage_if_unhurt", "damage_per_stack", "damage_per_negative", "aoe_if_stack",
	"apply", "stack", "shield", "shield_per_stack", "shield_if_revived",
	"heal", "heal_if_stack", "heal_if_revived", "stun", "stun_if_stack",
	"thorns", "dot", "weaken", "self_damage", "shield_steal", "buff", "summon",
	"aura", "cleanse", "silence", "reveal", "revive", "copy_fallen",
	"spread_negative", "pierce_if_idle", "pride_on_counter",
]
var defeated: Dictionary = {}
var last_tick_us: int = 0
var regions_state: Dictionary = {}
var chute_t: float = 0.0

func _init() -> void:
	rng.seed = 14021
	_load_content()
	if FileAccess.file_exists("res://data/spirit_worlds.json"):
		spirit_worlds = _read_json("res://data/spirit_worlds.json")

func _load_content() -> void:
	content = _read_json("res://data/content.json")
	content["commission_board"] = _read_json("res://data/commissions.json")
	content["spiritual"] = _read_json("res://data/spiritual.json")
	var sanctuary: Dictionary = content["spiritual"].get("sanctuary", {})
	var places: Array = sanctuary.get("places", [])
	for row in places:
		if not (row is Dictionary):
			continue
		var kind := str(row.get("id", ""))
		if kind == "":
			continue
		content["pieces"][kind] = row
	var roster := _read_json("res://data/spirits.json")
	spirits = {}
	for row in roster.get("spirits", []):
		spirits[str(row["id"])] = row
	_ensure_craft_specs()

func _read_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("Missing data file %s" % path)
		return {}
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed

func new_game(spirit_id: String) -> String:
	if not spirits.has(spirit_id):
		return "unknown spirit"
	_reset()
	for entry in content.get("start_unlocked", []):
		unlocked[str(entry)] = true
	for key in content.get("regions", {}).keys():
		var reg: Dictionary = content["regions"][key]
		regions_state[str(key)] = {"unlocked": bool(reg.get("unlocked", false))}
	ledger.gold = int(content["economy"]["start_gold"])
	reputation = int(content["economy"]["start_reputation"])
	spirit_world_id = _pick_spirit_world()
	game_seconds = DAY_OPEN_HOUR * 3600.0
	clock_bank = 0.0
	day_running = false
	light_on = false
	day_number = 0
	owned = [spirit_id]
	_build_starter()
	var post := _shop_post()
	var helper := _add_worker(spirit_id, "shop", post)
	helper["job"] = "shopkeep"
	helper["role"] = "shopkeep"
	helper["phase"] = "mind"
	helper["label"] = "helping"
	helper["dest"] = post
	helper["dest_area"] = "shop"
	helper["dest_floor"] = 0
	goals = []
	rules = []
	contracts = [_make_contract("village_charms", "Village charm order", "wooden_charm", 2, "common", 48, 24, 3, false)]
	guide = {"step": "door"}
	started = true
	_rebuild_nav()
	_seed_commissions()
	_arm_spiritual()
	return "ok"

func _reset() -> void:
	pieces.clear()
	sigils.clear()
	plants.clear()
	spirit_world_id = ""
	world_tile = Vector2i.ZERO
	kitchen_built = false
	craft_built = false
	cook_hints.clear()
	craft_hints.clear()
	seeds.clear()
	workers.clear()
	customers.clear()
	goals.clear()
	rules.clear()
	contracts.clear()
	commissions.clear()
	commission_next = 0.0
	commission_seq = 1
	_fresh_board = false
	patrons.clear()
	consult_next = 0.0
	omen = {}
	omen_next = 0.0
	omen_seq = 1
	ward_until = 0.0
	company_next = 0.0
	event_next = 0.0
	event_seq = 1
	company_request = {}
	templates.clear()
	research_queue.clear()
	research_done.clear()
	research_active = {}
	sales.clear()
	problems.clear()
	planner_problems.clear()
	messages.clear()
	research_pause = ""
	selection.clear()
	undo_stack.clear()
	redo_stack.clear()
	blueprints.clear()
	unlocked.clear()
	owned.clear()
	perks.clear()
	price_overrides.clear()
	markups.clear()
	defeated.clear()
	extra_blocked.clear()
	combat = {}
	combat_input = {}
	ledger = ItemLedger.new()
	ledger.gold = 0
	grants_pending = 0
	shop_level = 1
	shop_xp = 0
	next_id = 1
	sim_time = 0.0
	spawn_cd = 0.0
	corrupt_plan.clear()
	corrupt_next_i = 0
	purify_id = ""
	purify_t = 0.0
	purify_holding = false
	purify_pointer = ""
	planner_cd = 0.0
	stats = {"harvested": {}, "granted": {}, "refunded": {}, "crafted": {}, "sold": {}, "ticks": 0}
	portal_id = ""
	front_door_id = ""
	meadow_portal_id = ""
	sanctuary_id = ""
	deposit_id = ""
	_reset_circle()
	shelf_id = ""
	day_running = false
	light_on = false
	day_number = 0
	day_earned = 0
	day_spent = 0
	day_walkouts = 0
	day_sold_out.clear()
	ever_stocked.clear()
	day_low.clear()
	shop_mood = 64
	shop_mess = 0
	shop_favor = 0
	tidy_t = 0.0
	queue_seq = 1
	gold_earned = 0
	gold_spent = 0
	deliveries.clear()
	carried_box = ""
	air_stock.clear()
	edit_active = false
	edit_snapshot.clear()
	day_reports.clear()

func _build_starter() -> void:
	for x in range(-6, 8, 2):
		for z in range(-4, 8, 2):
			_spawn("floor", "shop", Vector3(x, 0, z), 0, 0, true)
	for x in [-6, -4, -2, 2, 4, 6]:
		_spawn("wall", "shop", Vector3(x, 0, -6), 0, 0, true)
		_spawn("wall", "shop", Vector3(x, 0, 8), 0, 0, true)
	for z in [-4, -2, 0, 2, 4, 6]:
		_spawn("wall", "shop", Vector3(-8, 0, z), 1, 0, true)
		_spawn("wall", "shop", Vector3(8, 0, z), 1, 0, true)
	var front := _spawn("door", "shop", Vector3(0, 0, -6), 0, 0, true)
	front["name"] = "Front door"
	front["open"] = false
	front_door_id = str(front["id"])
	for x in [-2, 0, 2]:
		_spawn("floor", "shop", Vector3(x, 0, -8), 0, 0, true)
	for z in [-16, -14, -12, -10]:
		for x in [-2, 0, 2]:
			_spawn("floor", "shop", Vector3(x, 0, z), 0, 0, true)
	var door := _spawn("impossible_door", "shop", Vector3(0, 0, 8), 0, 0, true)
	portal_id = str(door["id"])
	shop_gate = door["pos"]
	var back := _spawn("impossible_door", "meadow", meadow_gate, 0, 0, true)
	back["name"] = "Shop door"
	meadow_portal_id = str(back["id"])
	var shelf := _spawn("shelf", "shop", snap_spot("shelf", Vector3(-4, 0, 2), 0), 0, 0, true)
	shelf_id = str(shelf["id"])
	shelf["display"]["item"] = "healing_potion"
	shelf["display"]["target"] = BOARD_LIMIT
	_spawn("counter", "shop", Vector3(2, 0, -2), 0, 0, true)
	_spawn("register", "shop", Vector3(2, 0, -2), 0, 0, true)
	_spawn("storage", "shop", Vector3(5, 0, 4), 0, 0, true)
	for spot in STREET_LANTERNS:
		_spawn("light", "shop", spot, 0, 0, true)
	_spawn("sign", "shop", STREET_SIGN, 0, 0, true)
	_perch_registers()
	var store := _spawn("storage", "meadow", Vector3(2, 0, 4), 0, 0, true)
	store["label"] = "Spirit world chest"
	var sanc := _spawn("sanctuary", "meadow", Vector3(-10, 0, -8), 0, 0, true)
	sanctuary_id = str(sanc["id"])
	_ensure_deposit()
	_ensure_rite_items()
	_spawn("research_desk", "meadow", Vector3(-6, 0, -8), 0, 0, true)
	_spawn("light", "meadow", Vector3(0, 0, 2), 0, 0, true)
	for i in range(-4, 6, 2):
		_spawn("road", "meadow", Vector3(i, 0, 1), 0, 0, true)
	checkpoint = {"area": "meadow", "pos": Vector3(-10, 0, -6), "floor": 0}
	player_pos = Vector3(0, 0, 0)
	view_area = "shop"
	_seed_plants()
	_build_kitchen()
	_build_craft_room()
	_ensure_fireplace()
	_ensure_shop_corners()

func tick(dt: float) -> void:
	if not started or edit_active:
		return
	var start_us := Time.get_ticks_usec()
	var left := dt
	var guard := 0
	while left > 0.0001 and guard < 800:
		var step := minf(left, 0.2)
		_substep(step)
		left -= step
		guard += 1
	stats["ticks"] = int(stats["ticks"]) + 1
	last_tick_us = Time.get_ticks_usec() - start_us

func _substep(dt: float) -> void:
	sim_time += dt
	_rebuild_nav(dt)
	_advance_clock(dt)
	_tick_guide(dt)
	regen_acc += dt
	if regen_acc >= REGEN_EVERY:
		_regen(regen_acc)
		regen_acc = 0.0
	_tick_workers(dt)
	_tick_company(dt)
	_tick_stations(dt)
	_tick_research(dt)
	_tick_contracts(dt)
	_tick_commissions(dt)
	_tick_consults(dt)
	_tick_circle(dt)
	_tick_omens(dt)
	planner_cd -= dt
	if planner_cd <= 0.0:
		planner_cd = 1.5
		_plan()
	_tick_customers(dt)
	_tick_tidying(dt)
	_tick_chute(dt)
	_tick_boxes(dt)
	if bool(combat.get("active", false)):
		_tick_combat(dt)
	access_cd -= dt
	if access_cd <= 0.0:
		access_cd = 2.0
		_refresh_problems()

# --- ids, pieces, building -------------------------------------------------

func _nid(prefix: String) -> String:
	next_id += 1
	return "%s%d" % [prefix, next_id]

func _spawn(kind: String, area: String, pos: Vector3, rot: int, floor: int, free: bool) -> Dictionary:
	var spec: Dictionary = content["pieces"][kind]
	var piece := {
		"id": _nid("p"),
		"kind": kind,
		"name": str(spec["name"]),
		"area": area,
		"pos": pos,
		"rot": rot,
		"floor": floor,
		"w": float(spec["w"]),
		"d": float(spec["d"]),
		"h": float(spec["h"]),
		"blocks": bool(spec.get("blocks", false)),
		"passage": bool(spec.get("passage", false)),
		"stair": bool(spec.get("stair", false)),
		"road": bool(spec.get("road", false)),
		"magical": bool(spec.get("magical", false)),
	}
	if spec.has("haven"):
		piece["haven"] = str(spec["haven"])
	if spec.has("element"):
		piece["element"] = str(spec["element"])
	if spec.has("train"):
		piece["train"] = str(spec["train"])
	if spec.has("storage"):
		piece["storage"] = {"accept": ["*"], "capacity": int(spec["capacity"])}
		ledger.set_capacity("loc:" + piece["id"], int(spec["capacity"]))
	if spec.has("display"):
		piece["display"] = {"item": "", "target": 0, "capacity": int(spec["capacity"]), "boards": []}
		_ensure_boards(piece)
	if spec.has("station"):
		piece["station_kind"] = str(spec["station"])
		piece["station"] = {"repeat": _default_recipe(str(spec["station"])), "cap": _default_cap(str(spec["station"])), "progress": 0.0, "active_recipe": "", "paused": ""}
		ledger.set_capacity("in:" + piece["id"], 24)
		ledger.set_capacity("out:" + piece["id"], 24)
	if spec.has("sigil"):
		_attach_sigil(piece, str(spec["sigil"]))
	if spec.has("stove"):
		piece["stove"] = {"recipe": "healing_potion", "keep": COOK_KEEP, "made": 0}
	if spec.has("craft"):
		piece["craft"] = {"recipe": "torch", "keep": COOK_KEEP, "made": 0}
	if spec.has("plot"):
		piece["plot"] = {"slots": int(spec.get("slots", 2)), "crop": _default_crop(), "planted": "", "days": 0, "tended": false, "dry": 0, "ripe": false, "left": 0, "fert": false}
	if spec.has("compost"):
		piece["compost"] = {"capacity": int(spec["capacity"]), "made": 0}
		ledger.set_capacity("loc:" + piece["id"], int(spec["capacity"]))
	pieces.append(piece)
	if not free:
		var cost := int(spec.get("cost", 0))
		if ledger.spend(cost):
			day_spent += cost
	return piece

func _default_recipe(station: String) -> String:
	match station:
		"sawmill":
			return "planks"
		"bench":
			return "charms"
		"stonecutter":
			return "cut_stone"
		"kiln":
			return "charcoal"
		"forge":
			return "blade"
		"alchemy":
			return "potion"
		"workshop":
			return "staff_basic"
		_:
			return ""

func _default_cap(station: String) -> int:
	match station:
		"sawmill":
			return 12
		"bench":
			return 4
		_:
			return 8

func place_piece(kind: String, area: String, pos: Vector3, rot: int = 0, floor: int = 0, charge: bool = true) -> Dictionary:
	if not content["pieces"].has(kind):
		return {"ok": false, "error": "unknown piece"}
	var spec: Dictionary = content["pieces"][kind]
	if spec.has("unlock") and not unlocked.has(str(spec["unlock"])):
		return {"ok": false, "error": "locked"}
	var areas: Array = spec.get("areas", [])
	if not areas.has(area):
		if bool(spec.get("farm", false)):
			return {"ok": false, "error": "%s goes outside. Carry it through the glowing door into the spirit world." % str(spec["name"])}
		return {"ok": false, "error": "wrong area"}
	if not _in_bounds(area, pos):
		return {"ok": false, "error": "outside territory"}
	if snap:
		pos = snap_spot(kind, pos, rot)
	var ghost := {"pos": pos, "w": float(spec["w"]), "d": float(spec["d"]), "floor": floor, "kind": kind, "rot": rot, "area": area}
	if rot % 2 == 1:
		ghost["w"] = float(spec["d"])
		ghost["d"] = float(spec["w"])
	if _hits_piece(ghost, ""):
		return {"ok": false, "error": "blocked"}
	if bool(spec.get("blocks", false)):
		var under := _body_under(area, floor, pos, float(ghost["w"]), float(ghost["d"]))
		if under != "":
			return {"ok": false, "error": under}
	var buried := _front_blocker(kind, area, pos, rot, floor, "")
	if buried != "":
		return {"ok": false, "error": "That would block the front of the %s." % buried}
	var cost := int(spec.get("cost", 0)) if charge else 0
	if charge and ledger.gold < cost:
		return {"ok": false, "error": "not enough gold"}
	var piece := _spawn(kind, area, pos, rot, floor, not charge)
	if spec.has("sigil"):
		pass
	_rebuild_nav()
	_clear_stuck()
	undo_stack.append({"op": "place", "id": piece["id"], "gold": cost})
	if undo_stack.size() > 50:
		undo_stack.pop_front()
	redo_stack.clear()
	return {"ok": true, "id": piece["id"], "error": ""}

func delete_piece(id: String, refund_ratio: float = 0.5) -> Dictionary:
	var piece := get_piece(id)
	if piece.is_empty():
		return {"ok": false, "error": "missing"}
	if str(piece["kind"]) == "impossible_door":
		return {"ok": false, "error": "You can move the glowing door, but not sell it."}
	if str(piece["kind"]) == "sanctuary" and _count_kind("sanctuary") <= 1:
		return {"ok": false, "error": "The ring of stones stays here."}
	if str(piece["kind"]) == "deposit" and _count_kind("deposit") <= 1:
		return {"ok": false, "error": "The yellow square stays here."}
	var snapshot := _snapshot_piece(piece)
	_relocate_contents(piece)
	_remove_piece(piece)
	var spec: Dictionary = content["pieces"][str(piece["kind"])]
	var refund := int(floor(float(spec.get("cost", 0)) * refund_ratio))
	if refund > 0:
		ledger.earn(refund)
	_rebuild_nav()
	_clear_stuck()
	undo_stack.append({"op": "delete", "snapshot": snapshot, "refund": refund})
	redo_stack.clear()
	return {"ok": true, "error": ""}

func move_piece(id: String, pos: Vector3, rot: int = -1, floor: int = -1) -> Dictionary:
	var piece := get_piece(id)
	if piece.is_empty():
		return {"ok": false, "error": "missing"}
	var rot_use := int(piece["rot"]) if rot < 0 else rot
	if snap:
		pos = snap_spot(str(piece["kind"]), pos, rot_use)
	if not _in_bounds(str(piece["area"]), pos):
		return {"ok": false, "error": "outside territory"}
	var before := {"pos": piece["pos"], "rot": int(piece["rot"]), "floor": int(piece["floor"])}
	var floor_use := int(piece["floor"]) if floor < 0 else floor
	var ghost := {"pos": pos, "w": float(piece["w"]), "d": float(piece["d"]), "floor": floor_use, "kind": piece["kind"], "rot": rot_use, "area": str(piece["area"])}
	if rot_use % 2 == 1:
		ghost["w"] = float(piece["d"])
		ghost["d"] = float(piece["w"])
	if _hits_piece(ghost, id):
		return {"ok": false, "error": "blocked"}
	if bool(piece.get("blocks", false)):
		var under := _body_under(str(piece["area"]), floor_use, pos, float(ghost["w"]), float(ghost["d"]))
		if under != "":
			return {"ok": false, "error": under}
	var buried := _front_blocker(str(piece["kind"]), str(piece["area"]), pos, rot_use, floor_use, id)
	if buried != "":
		return {"ok": false, "error": "That would block the front of the %s." % buried}
	var delta: Vector3 = pos - piece["pos"]
	piece["pos"] = pos
	piece["rot"] = rot_use
	piece["floor"] = floor_use
	if str(piece["id"]) == portal_id:
		shop_gate = pos
	elif str(piece["id"]) == meadow_portal_id:
		meadow_gate = pos
	for sigil in sigils:
		if str(sigil.get("piece_id", "")) == id:
			sigil["pos"] = pos
			for node in sigil["nodes"]:
				node["pos"] = node["pos"] + delta
	_rebuild_nav()
	_clear_stuck()
	undo_stack.append({"op": "move", "id": id, "before": before, "after": {"pos": pos, "rot": rot_use, "floor": floor_use}})
	redo_stack.clear()
	return {"ok": true, "error": ""}

func begin_shop_edit() -> void:
	edit_active = true
	edit_snapshot.clear()
	for piece in pieces:
		if str(piece.get("area", "")) != "shop" or not piece.has("display"):
			continue
		var at: Vector3 = piece["pos"]
		edit_snapshot.append({
			"id": str(piece["id"]),
			"pos": Vector3(at.x, at.y, at.z),
			"rot": int(piece["rot"]),
			"floor": int(piece["floor"]),
		})

func shop_edit_dirty() -> bool:
	for row in edit_snapshot:
		var piece := get_piece(str(row["id"]))
		if piece.is_empty():
			return true
		var at: Vector3 = piece["pos"]
		var was: Vector3 = row["pos"]
		if at.distance_to(was) > 0.02:
			return true
		if int(piece["rot"]) != int(row["rot"]) or int(piece["floor"]) != int(row["floor"]):
			return true
	return false

func keep_shop_edit() -> void:
	edit_active = false
	edit_snapshot.clear()

func discard_shop_edit() -> void:
	for row in edit_snapshot:
		var piece := get_piece(str(row["id"]))
		if piece.is_empty():
			continue
		piece["pos"] = row["pos"]
		piece["rot"] = int(row["rot"])
		piece["floor"] = int(row["floor"])
		_retarget_display(str(row["id"]))
	edit_active = false
	edit_snapshot.clear()
	_rebuild_nav()

func edit_place_shelf(id: String, pos: Vector3) -> Dictionary:
	if not edit_active:
		return {"ok": false, "error": "not editing"}
	var piece := get_piece(id)
	if piece.is_empty() or not piece.has("display") or str(piece.get("area", "")) != "shop":
		return {"ok": false, "error": "not a shelf"}
	pos = shelf_drop_spot(id, pos, int(piece["rot"]))
	var ghost := _shelf_ghost(piece, pos, int(piece["rot"]))
	if not _inside_store(ghost):
		return {"ok": false, "error": "outside the store"}
	if _hits_piece(_for_hit(ghost), id):
		return {"ok": false, "error": "blocked"}
	var under := _shelf_body_under(piece, ghost)
	if under != "":
		return {"ok": false, "error": under}
	var buried := _front_blocker(str(piece["kind"]), "shop", pos, int(piece["rot"]), int(piece["floor"]), id)
	if buried != "":
		return {"ok": false, "error": "That would block the front of the %s." % buried}
	piece["pos"] = pos
	_retarget_display(id)
	_rebuild_nav()
	return {"ok": true, "error": "", "pos": pos}

func edit_rotate_shelf(id: String) -> Dictionary:
	if not edit_active:
		return {"ok": false, "error": "not editing"}
	var piece := get_piece(id)
	if piece.is_empty() or not piece.has("display") or str(piece.get("area", "")) != "shop":
		return {"ok": false, "error": "not a shelf"}
	var turned := (int(piece["rot"]) + 1) % 4
	var at: Vector3 = shelf_drop_spot(id, piece["pos"], turned)
	var ghost := _shelf_ghost(piece, at, turned)
	if not _inside_store(ghost):
		return {"ok": false, "error": "outside the store"}
	if _hits_piece(_for_hit(ghost), id):
		return {"ok": false, "error": "blocked"}
	var under := _shelf_body_under(piece, ghost)
	if under != "":
		return {"ok": false, "error": under}
	if _front_blocker(str(piece["kind"]), "shop", at, turned, int(piece["floor"]), id) != "":
		return {"ok": false, "error": "blocked"}
	piece["pos"] = at
	piece["rot"] = turned
	_retarget_display(id)
	_rebuild_nav()
	return {"ok": true, "error": "", "rot": turned}

func shelf_spot_open(id: String, pos: Vector3, rot: int) -> bool:
	var piece := get_piece(id)
	if piece.is_empty() or not piece.has("display"):
		return false
	pos = shelf_drop_spot(id, pos, rot)
	var ghost := _shelf_ghost(piece, pos, rot)
	return _inside_store(ghost) and not _hits_piece(_for_hit(ghost), id) \
		and _shelf_body_under(piece, ghost) == "" \
		and _front_blocker(str(piece["kind"]), "shop", pos, rot, int(piece["floor"]), id) == ""

# Where a dragged shelf lands: snapped like a new one, or exactly where it was let go.
func shelf_drop_spot(id: String, pos: Vector3, rot: int) -> Vector3:
	var piece := get_piece(id)
	var at := Vector3(pos.x, 0.0, pos.z)
	if piece.is_empty() or not snap:
		return at
	return snap_spot(str(piece["kind"]), at, rot)

# Grid snap for a piece. A shallow display snaps its back and side edges to meter
# lines, so shelves of any width sit edge to edge or back to back.
func snap_spot(kind: String, pos: Vector3, rot: int) -> Vector3:
	var spec: Dictionary = content["pieces"].get(kind, {})
	var d := float(spec.get("d", 1.0))
	if not bool(spec.get("display", false)) or d >= 1.0:
		return Vector3(round(pos.x), pos.y, round(pos.z))
	var turn := int(rot) % 4
	var facing := Vector3(0, 0, 1) if turn == 0 else Vector3(1, 0, 0) if turn == 1 else Vector3(0, 0, -1) if turn == 2 else Vector3(-1, 0, 0)
	var half := d * 0.5
	var side := float(spec.get("w", 1.0)) * 0.5
	if turn % 2 == 0:
		return Vector3(round(pos.x - side) + side, pos.y, round(pos.z - facing.z * half) + facing.z * half)
	return Vector3(round(pos.x - facing.x * half) + facing.x * half, pos.y, round(pos.z - side) + side)

const BODY_RADIUS := 0.3

# Who would be shut inside a solid piece set down here, as a sentence; empty when nobody.
# w and d are the footprint as it lies in the world, already turned.
func _body_under(area: String, floor: int, pos: Vector3, w: float, d: float) -> String:
	var hx := w * 0.5 + BODY_RADIUS
	var hz := d * 0.5 + BODY_RADIUS
	var inside := func(at: Vector3) -> bool:
		return absf(at.x - pos.x) < hx and absf(at.z - pos.z) < hz
	if str(view_area) == area and player_floor == floor and not player_parked and inside.call(player_pos):
		return "You are standing there."
	for w2 in workers:
		if str(w2.get("area", "")) == area and int(w2.get("floor", 0)) == floor and not bool(w2.get("suspended", false)) and inside.call(w2["pos"]):
			return "%s is standing there." % str(w2.get("name", "A spirit"))
	if area == "shop":
		for c in customers:
			if int(c.get("floor", 0)) == floor and inside.call(c["pos"]):
				return "A customer is standing there."
	return ""

func _shelf_body_under(piece: Dictionary, ghost: Dictionary) -> String:
	var flat := _for_hit(ghost)
	return _body_under("shop", int(piece["floor"]), ghost["pos"], float(flat["w"]), float(flat["d"]))

func _for_hit(ghost: Dictionary) -> Dictionary:
	var copy: Dictionary = ghost.duplicate()
	if int(copy.get("rot", 0)) % 2 == 1:
		var w: float = float(copy["w"])
		copy["w"] = copy["d"]
		copy["d"] = w
	return copy

func _shelf_ghost(piece: Dictionary, pos: Vector3, rot: int) -> Dictionary:
	return {
		"pos": pos,
		"w": float(piece["w"]),
		"d": float(piece["d"]),
		"floor": int(piece["floor"]),
		"kind": str(piece["kind"]),
		"rot": rot,
		"area": "shop",
	}

func _footprint(ghost: Dictionary) -> Vector2:
	var hw := float(ghost["w"]) * 0.5
	var hd := float(ghost["d"]) * 0.5
	if int(ghost.get("rot", 0)) % 2 == 1:
		hw = float(ghost["d"]) * 0.5
		hd = float(ghost["w"]) * 0.5
	return Vector2(hw, hd)

func _inside_store(ghost: Dictionary) -> bool:
	var pos: Vector3 = ghost["pos"]
	if not _in_bounds("shop", pos):
		return false
	var half := _footprint(ghost)
	var hw := half.x
	var hd := half.y
	var corners: Array = [
		Vector2(pos.x - hw, pos.z - hd),
		Vector2(pos.x + hw, pos.z - hd),
		Vector2(pos.x - hw, pos.z + hd),
		Vector2(pos.x + hw, pos.z + hd),
	]
	for corner in corners:
		var at: Vector2 = corner
		if not _on_interior_floor(at.x, at.y):
			return false
	return true

func _on_interior_floor(x: float, z: float) -> bool:
	for piece in pieces:
		if str(piece.get("kind", "")) != "floor" or str(piece.get("area", "")) != "shop":
			continue
		var at: Vector3 = piece["pos"]
		# The porch and the street sit south of the shop walls. Shelves stay in the room.
		if at.z < -5.0:
			continue
		if absf(x - at.x) <= float(piece["w"]) * 0.5 + 0.04 and absf(z - at.z) <= float(piece["d"]) * 0.5 + 0.04:
			return true
	return false

func _retarget_display(id: String) -> void:
	var piece := get_piece(id)
	if piece.is_empty():
		return
	var front := shop_front(piece)
	for c in customers:
		if str(c.get("display_id", "")) != id:
			continue
		if str(c.get("phase", "")) == "to_shelf":
			c["dest"] = front
			c["path"] = []
			c["path_i"] = 0
	for w in workers:
		var task: Dictionary = w.get("task", {})
		if not task.has("shelf_pos"):
			continue
		if str(task.get("dst", "")) != "loc:" + id and str(task.get("loc", "")) != "loc:" + id:
			continue
		var old: Vector3 = task["shelf_pos"]
		var stand := shop_front(piece)
		task["shelf_pos"] = stand
		w["task"] = task
		var dest: Vector3 = w.get("dest", Vector3.ZERO)
		if dest.distance_to(old) < 0.75 or _point_in_display(piece, dest, 0.0):
			w["dest"] = stand
			w["path"] = []

func undo() -> bool:
	if undo_stack.is_empty():
		return false
	var cmd: Dictionary = undo_stack.pop_back()
	if str(cmd["op"]) == "place":
		var piece := get_piece(str(cmd["id"]))
		if not piece.is_empty():
			cmd["snapshot"] = _snapshot_piece(piece)
			_relocate_contents(piece)
			_remove_piece(piece)
		ledger.earn(int(cmd.get("gold", 0)))
		_rebuild_nav()
	elif str(cmd["op"]) == "delete":
		var snap: Dictionary = cmd["snapshot"]
		ledger.spend(int(cmd.get("refund", 0)))
		_restore_piece(snap)
		_rebuild_nav()
	elif str(cmd["op"]) == "move":
		var piece := get_piece(str(cmd["id"]))
		if not piece.is_empty():
			var b: Dictionary = cmd["before"]
			var delta: Vector3 = b["pos"] - piece["pos"]
			piece["pos"] = b["pos"]
			piece["rot"] = int(b["rot"])
			piece["floor"] = int(b["floor"])
			if str(piece["id"]) == portal_id:
				shop_gate = b["pos"]
			elif str(piece["id"]) == meadow_portal_id:
				meadow_gate = b["pos"]
			for sigil in sigils:
				if str(sigil.get("piece_id", "")) == str(piece["id"]):
					sigil["pos"] = b["pos"]
					for node in sigil["nodes"]:
						node["pos"] = node["pos"] + delta
			_rebuild_nav()
	redo_stack.append(cmd)
	return true

func redo() -> bool:
	if redo_stack.is_empty():
		return false
	var cmd: Dictionary = redo_stack.pop_back()
	if str(cmd["op"]) == "place" and cmd.has("snapshot"):
		if not ledger.spend(int(cmd.get("gold", 0))):
			redo_stack.append(cmd)
			return false
		_restore_piece(cmd["snapshot"])
		_rebuild_nav()
		undo_stack.append({"op": "place", "id": str(cmd["snapshot"]["id"]), "gold": int(cmd.get("gold", 0))})
		return true
	if str(cmd["op"]) == "delete":
		var piece := get_piece(str(cmd["snapshot"]["id"]))
		if piece.is_empty():
			return false
		delete_piece(str(piece["id"]), 0.5)
		return true
	if str(cmd["op"]) == "move":
		var after: Dictionary = cmd["after"]
		move_piece(str(cmd["id"]), after["pos"], int(after["rot"]), int(after["floor"]))
		return true
	return false

func copy_selection() -> Dictionary:
	var rows: Array = []
	for id in selection:
		var piece := get_piece(str(id))
		if piece.is_empty():
			continue
		rows.append(_snapshot_piece(piece))
	var bp := {"id": _nid("bp"), "pieces": rows}
	blueprints.append(bp)
	return bp

func paste_blueprint(bp: Dictionary, offset: Vector3) -> int:
	var n := 0
	for snap in bp.get("pieces", []):
		var pos: Vector3 = _v3(snap["pos"]) + offset
		var res := place_piece(str(snap["kind"]), str(snap["area"]), pos, int(snap["rot"]), int(snap["floor"]), true)
		if bool(res["ok"]):
			n += 1
	return n

func _hits_piece(ghost: Dictionary, ignore_id: String) -> bool:
	for piece in pieces:
		if str(piece["id"]) == ignore_id:
			continue
		if int(piece["floor"]) != int(ghost["floor"]):
			continue
		if str(piece["area"]) != str(ghost.get("area", "")):
			continue
		if _floorish(str(piece["kind"])) != _floorish(str(ghost["kind"])):
			if _floorish(str(piece["kind"])) or _floorish(str(ghost["kind"])):
				continue
		if _overlap(piece, ghost):
			return true
	return false

func _floorish(kind: String) -> bool:
	return kind in ["floor", "road", "roof", "balcony"]

func _overlap(a: Dictionary, b: Dictionary) -> bool:
	var aw := float(a["w"])
	var ad := float(a["d"])
	if int(a.get("rot", 0)) % 2 == 1 and a.has("kind"):
		aw = float(a["d"])
		ad = float(a["w"])
	var bw := float(b["w"])
	var bd := float(b["d"])
	var ap: Vector3 = a["pos"]
	var bp: Vector3 = b["pos"]
	return absf(ap.x - bp.x) < (aw + bw) * 0.5 - 0.05 and absf(ap.z - bp.z) < (ad + bd) * 0.5 - 0.05

func _in_bounds(area: String, pos: Vector3) -> bool:
	if not bounds.has(area):
		return false
	var b: Dictionary = bounds[area]
	var mn: Vector2 = b["min"]
	var mx: Vector2 = b["max"]
	return pos.x >= mn.x and pos.x <= mx.x and pos.z >= mn.y and pos.z <= mx.y

func expand_territory(area: String) -> Dictionary:
	if not bounds.has(area):
		return {"ok": false, "error": "unknown territory"}
	var cost := 80 + int(bounds[area]["max"].x)
	if not ledger.spend(cost):
		return {"ok": false, "error": "not enough gold"}
	day_spent += cost
	var b: Dictionary = bounds[area]
	var mn: Vector2 = b["min"]
	var mx: Vector2 = b["max"]
	bounds[area] = {"min": mn - Vector2(8, 8), "max": mx + Vector2(8, 8)}
	_post("You opened up new land.")
	return {"ok": true, "error": ""}

func get_piece(id: String) -> Dictionary:
	for piece in pieces:
		if str(piece["id"]) == id:
			return piece
	return {}

func _count_kind(kind: String) -> int:
	var n := 0
	for piece in pieces:
		if str(piece["kind"]) == kind:
			n += 1
	return n

func _remove_piece(piece: Dictionary) -> void:
	var id := str(piece["id"])
	for i in range(sigils.size() - 1, -1, -1):
		if str(sigils[i].get("piece_id", "")) == id:
			sigils.remove_at(i)
	for i in range(pieces.size() - 1, -1, -1):
		if str(pieces[i]["id"]) == id:
			pieces.remove_at(i)
			return

func _relocate_contents(piece: Dictionary) -> void:
	var id := str(piece["id"])
	for loc in ["loc:" + id, "in:" + id, "out:" + id]:
		if not ledger.locations.has(loc):
			continue
		var items: Dictionary = ledger.locations[loc].duplicate()
		for item in items.keys():
			var qty := int(items[item])
			ledger.transfer(loc, "overflow", str(item), qty)
	ledger.set_capacity("overflow", -1)

func _snapshot_piece(piece: Dictionary) -> Dictionary:
	var snap := piece.duplicate(true)
	snap["pos"] = _v3_to(piece["pos"])
	return snap

func _restore_piece(snap: Dictionary) -> void:
	var piece := snap.duplicate(true)
	piece["pos"] = _v3(snap["pos"])
	pieces.append(piece)
	if piece.has("storage"):
		ledger.set_capacity("loc:" + str(piece["id"]), int(piece["storage"]["capacity"]))
	if piece.has("compost"):
		ledger.set_capacity("loc:" + str(piece["id"]), int(piece["compost"]["capacity"]))
	if piece.has("prep") or piece.has("bench"):
		ledger.set_capacity("loc:" + str(piece["id"]), PREP_CAP)
	if piece.has("plot") and not piece["plot"].has("days"):
		piece["plot"].erase("grow_t")
		piece["plot"]["days"] = 0
		piece["plot"]["tended"] = str(piece["plot"].get("planted", "")) != ""
		piece["plot"]["dry"] = 0
	if piece.has("display"):
		_ensure_boards(piece)
	if piece.has("station"):
		ledger.set_capacity("in:" + str(piece["id"]), 24)
		ledger.set_capacity("out:" + str(piece["id"]), 24)
	if piece.has("sigil_id"):
		pass

# The walking grid only changes when furniture or shelf stock moves, so it is
# rebuilt when that layout changes instead of on every simulation step.
var nav_sig := ""
var nav_check_t := 0.0
const NAV_CHECK_EVERY := 0.25
# Plants regrow on a slow clock, so they are stepped a few times a second.
var regen_acc := 0.0
const REGEN_EVERY := 0.5

func _nav_signature() -> String:
	var parts := PackedStringArray()
	for piece in pieces:
		var bit := "%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s" % [piece["id"], piece["area"], piece["kind"], piece["pos"], piece.get("rot", 0), piece.get("floor", 0), piece.get("w", 0), piece.get("d", 0), piece.get("blocks", false), piece.get("open", false), piece.get("passage", true)]
		if piece.has("display"):
			for board in piece["display"].get("boards", []):
				bit += "|%s%d" % [str(board.get("item", "")), int(board.get("qty", 0))]
		parts.append(bit)
	parts.append(str(extra_blocked))
	return "#".join(parts)

# Called with no time after an edit, to check at once; the simulation step
# passes its time and only checks NAV_CHECK_EVERY seconds.
func _rebuild_nav(dt: float = -1.0) -> void:
	if dt >= 0.0:
		nav_check_t -= dt
		if nav_check_t > 0.0 and not navs.is_empty():
			return
	nav_check_t = NAV_CHECK_EVERY
	_perch_registers()
	var sig := _nav_signature()
	if sig == nav_sig and not navs.is_empty():
		return
	nav_sig = sig
	navs.clear()
	var areas: Dictionary = {}
	for piece in pieces:
		areas[str(piece["area"])] = true
	for area in areas.keys():
		var nav := NavGrid.new()
		var subset: Array = []
		for piece in pieces:
			if str(piece["area"]) == str(area):
				subset.append(_nav_stamp(piece))
		nav.rebuild(subset)
		for piece in pieces:
			if str(piece.get("area", "")) != str(area) or not piece.has("display"):
				continue
			piece["blocks"] = true
			for spot in item_spots(piece):
				nav.block_disc(spot, ITEM_RADIUS, int(piece.get("floor", 0)))
		if extra_blocked.has(area):
			for key in extra_blocked[area]:
				nav.blocked[str(key)] = true
		navs[str(area)] = nav

func seal_cells(area: String, cells: Array) -> void:
	var keys: Array = []
	for c in cells:
		var v: Vector3 = c
		keys.append("%d,%d,%d" % [int(round(v.x)), int(round(v.z)), 0])
	extra_blocked[area] = keys
	_rebuild_nav()

func nav_for(area: String) -> NavGrid:
	if not navs.has(area):
		_rebuild_nav()
	return navs.get(area, NavGrid.new())

func _nav_stamp(piece: Dictionary) -> Dictionary:
	if piece.has("storage"):
		# The chest body, plus enough floor that a spirit's feet cannot step into it.
		var chest := piece.duplicate()
		chest["blocks"] = true
		chest["w"] = float(piece.get("w", 1.6)) + 0.7
		chest["d"] = float(piece.get("d", 1.2)) + 0.7
		return chest
	if piece.has("display"):
		var solid := piece.duplicate()
		solid["blocks"] = true
		solid["tight"] = true
		return solid
	if str(piece.get("kind", "")) == "door" and not bool(piece.get("open", false)):
		var copy := piece.duplicate()
		copy["passage"] = false
		copy["blocks"] = true
		return copy
	return piece

func board_tops(kind: String, h: float) -> Array:
	# Measured from the upward faces of the shelf models, so goods stand on the wood instead of inside it.
	# Highest board first: the first stock goes at eye level, where a sale is easy to see.
	var fractions: Array = [0.96]
	if kind == "short_shelf":
		fractions = [0.54, 0.08]
	elif kind == "shelf":
		fractions = [0.68, 0.35, 0.07]
	elif kind == "display":
		fractions = [1.0]
	var tops: Array = []
	for fraction in fractions:
		tops.append(h * float(fraction))
	return tops

func good_local(piece: Dictionary, board_i: int, slot_i: int) -> Vector3:
	var w := float(piece["w"])
	var h := float(piece["h"])
	var d := float(piece["d"])
	var tops: Array = board_tops(str(piece["kind"]), h)
	var y := float(tops[mini(board_i, tops.size() - 1)])
	var cols := 6
	var span := w * (0.72 if str(piece["kind"]) in ["shelf", "short_shelf"] else 0.36)
	var col := slot_i % cols
	var row := int(float(slot_i) / float(cols))
	var x := lerpf(-span * 0.5, span * 0.5, float(col) / float(cols - 1))
	var z := lerpf(d * 0.02, d * 0.1, float(row))
	return Vector3(x, y, z)

func item_spots(piece: Dictionary) -> Array:
	var out: Array = []
	if not piece.has("display"):
		return out
	_ensure_boards(piece)
	var boards: Array = piece["display"].get("boards", [])
	for i in boards.size():
		var board: Dictionary = boards[i]
		var qty := int(board.get("qty", 0))
		if str(board.get("item", "")) == "" or qty <= 0:
			continue
		for s in qty:
			out.append(_good_world(piece, good_local(piece, i, s)))
	return out

func _good_world(piece: Dictionary, local: Vector3) -> Vector3:
	var yaw := float(piece.get("rot", 0)) * PI * 0.5
	return (piece["pos"] as Vector3) + Basis(Vector3.UP, yaw) * local

func _customer_hit(pos: Vector3) -> bool:
	for piece in pieces:
		if str(piece.get("area", "")) != "shop" or not piece.has("display"):
			continue
		if _in_footprint(piece, pos):
			return true
		for spot in item_spots(piece):
			var at: Vector3 = spot
			if Vector2(pos.x, pos.z).distance_to(Vector2(at.x, at.z)) < ITEM_RADIUS:
				return true
	return false

func shop_front(piece: Dictionary) -> Vector3:
	var yaw := float(piece.get("rot", 0)) * PI * 0.5
	var reach := float(piece.get("d", 1.3)) * 0.5 + SHOP_STEP_BACK
	return (piece["pos"] as Vector3) + Basis(Vector3.UP, yaw) * Vector3(0, 0, reach)

# Name of the display whose shopping spot this layout would bury, or "".
func _front_blocker(kind: String, area: String, pos: Vector3, rot: int, floor: int, ignore_id: String) -> String:
	if area != "shop" or _floorish(kind):
		return ""
	var spec: Dictionary = content["pieces"][kind]
	var ghost_display := bool(spec.get("display", false))
	var ghost := {"pos": pos, "w": float(spec["w"]), "d": float(spec["d"]), "rot": rot, "tight": ghost_display}
	for piece in pieces:
		if str(piece["id"]) == ignore_id or str(piece.get("area", "")) != "shop":
			continue
		if int(piece["floor"]) != floor:
			continue
		var name := str(content["pieces"][str(piece["kind"])].get("name", piece["kind"]))
		if piece.has("display"):
			var front := shop_front(piece)
			if _in_footprint(ghost, front) or _nav_covers(ghost, front):
				return name
		if ghost_display and bool(_nav_stamp(piece).get("blocks", false)):
			var own := shop_front(ghost)
			if _in_footprint(piece, own) or (piece.has("display") and _nav_covers(piece, own)):
				return name
	return ""

# Customers path on whole cells, so a front whose cell is stamped solid can
# only be reached by walking through the shelf behind it.
func _nav_covers(piece: Dictionary, at: Vector3) -> bool:
	var pos: Vector3 = piece["pos"]
	var w := float(piece["w"])
	var d := float(piece["d"])
	if int(piece.get("rot", 0)) % 2 == 1:
		var tmp := w
		w = d
		d = tmp
	var cx := int(round(at.x))
	var cz := int(round(at.z))
	var xs: Vector2i = NavGrid.cells_under(pos.x - w * 0.5, pos.x + w * 0.5, piece.has("display") or bool(piece.get("tight", false)))
	var zs: Vector2i = NavGrid.cells_under(pos.z - d * 0.5, pos.z + d * 0.5, piece.has("display") or bool(piece.get("tight", false)))
	return cx >= xs.x and cx <= xs.y and cz >= zs.x and cz <= zs.y

func _in_footprint(piece: Dictionary, pos: Vector3) -> bool:
	var yaw := float(piece.get("rot", 0)) * PI * 0.5
	var local: Vector3 = Basis(Vector3.UP, -yaw) * (pos - (piece["pos"] as Vector3))
	return absf(local.x) < float(piece["w"]) * 0.5 - 0.02 and absf(local.z) < float(piece["d"]) * 0.5 - 0.02

# --- sigils ----------------------------------------------------------------

func _attach_sigil(piece: Dictionary, sigil_kind: String) -> void:
	var spec: Dictionary = content["sigils"][sigil_kind]
	var sigil := {
		"id": _nid("s"),
		"kind": sigil_kind,
		"resource": str(spec["resource"]),
		"area": str(piece["area"]),
		"pos": piece["pos"],
		"level": 1,
		"regen": float(spec["regen"]),
		"radius": float(spec["radius"]),
		"piece_id": str(piece["id"]),
		"nodes": [],
	}
	piece["sigil_id"] = sigil["id"]
	var count := int(spec["nodes"])
	var node_max := int(spec["node_max"])
	for i in range(count):
		var ang := float(i) / float(count) * TAU
		var ring := 2.2 + float(i % 2) * 1.4
		var npos: Vector3 = (piece["pos"] as Vector3) + Vector3(cos(ang) * ring, 0, sin(ang) * ring)
		sigil["nodes"].append({
			"id": "%s_n%d" % [sigil["id"], i],
			"pos": npos,
			"amount": node_max,
			"max": node_max,
			"regen_t": 0.0,
			"reserved_by": "",
			"taken": 0,
		})
	sigils.append(sigil)

func upgrade_sigil(sigil_id: String) -> Dictionary:
	var sigil := get_sigil(sigil_id)
	if sigil.is_empty():
		return {"ok": false, "error": "missing"}
	if int(sigil["level"]) >= 3:
		return {"ok": false, "error": "max level"}
	var cost := 25 * int(sigil["level"])
	if not ledger.spend(cost):
		return {"ok": false, "error": "not enough gold"}
	day_spent += cost
	sigil["level"] = int(sigil["level"]) + 1
	sigil["regen"] = float(sigil["regen"]) * 0.85
	for node in sigil["nodes"]:
		node["max"] = int(node["max"]) + 1
	var spec: Dictionary = content["sigils"][str(sigil["kind"])]
	var have: int = sigil["nodes"].size()
	var want: int = int(spec["nodes"]) + int(sigil["level"])
	for i in range(have, want):
		var ang := float(i) * 0.9
		sigil["nodes"].append({
			"id": "%s_n%d" % [sigil["id"], i],
			"pos": sigil["pos"] + Vector3(cos(ang) * 3.5, 0, sin(ang) * 3.5),
			"amount": 0,
			"max": int(spec["node_max"]) + int(sigil["level"]),
			"regen_t": 0.0,
			"reserved_by": "",
			"taken": 0,
		})
	return {"ok": true, "error": ""}

func get_sigil(id: String) -> Dictionary:
	for sigil in sigils:
		if str(sigil["id"]) == id:
			return sigil
	return {}

func _regen(dt: float) -> void:
	for sigil in sigils:
		var bonus := 1.0
		if str(sigil["resource"]) in ["herb", "mushroom", "moonpetal"]:
			for w in workers:
				if str(w.get("sigil_id", "")) == str(sigil["id"]) and not bool(w["suspended"]):
					var b: Dictionary = spirits[str(w["spirit_id"])]["bonuses"]
					bonus = minf(bonus, 1.0 / (1.0 + float(b.get("herb_speed", 0.0)) * 0.25))
		if str(sigil["area"]) == "forest":
			bonus *= 0.85
		if str(sigil["area"]) == "crystal" and str(sigil["resource"]) == "crystal":
			bonus *= 0.8
		for node in sigil["nodes"]:
			if int(node["amount"]) >= int(node["max"]):
				node["regen_t"] = 0.0
				continue
			node["regen_t"] = float(node["regen_t"]) + dt / bonus
			if float(node["regen_t"]) >= float(sigil["regen"]):
				node["regen_t"] = 0.0
				node["amount"] = int(node["amount"]) + 1
	for plant in plants:
		if int(plant["amount"]) >= int(plant["max"]):
			plant["regen_t"] = 0.0
			continue
		plant["regen_t"] = float(plant["regen_t"]) + dt * _growth_speed()
		if float(plant["regen_t"]) >= float(plant["regen"]):
			plant["regen_t"] = 0.0
			plant["amount"] = int(plant["amount"]) + 1

# --- spirits / workforce ---------------------------------------------------

func _add_worker(spirit_id: String, area: String, pos: Vector3) -> Dictionary:
	var defn: Dictionary = spirits[spirit_id]
	var w := {
		"id": _nid("w"),
		"spirit_id": spirit_id,
		"name": str(defn["name"]),
		"area": area,
		"floor": 0,
		"pos": pos,
		"job": "harvest",
		"role": "",
		"box_id": "",
		"priorities": ["restock", "haul", "craft", "research", "shopkeep", "assist", "harvest", "mine", "follow", "roam"],
		"phase": "idle",
		"task": {},
		"path": [],
		"path_i": 0,
		"work_t": 0.0,
		"stuck_t": 0.0,
		"progress_t": 0.0,
		"last_pos": pos,
		"retries": 0,
		"error": "",
		"label": "idle",
		"suspended": false,
		"saved_job": "",
		"work_xp": 0,
		"combat_xp": 0,
		"portal_t": 0.0,
		"dest": pos,
		"dest_area": area,
		"dest_floor": 0,
		"sigil_id": "",
		"station_id": "",
		"district": "",
	}
	ledger.set_capacity("carry:" + w["id"], _carry_cap(w))
	_ensure_skills(w)
	_ensure_company(w)
	workers.append(w)
	return w

func set_priorities(worker_id: String, prios: Array) -> void:
	var w := get_worker(worker_id)
	if w.is_empty():
		return
	w["priorities"] = prios.duplicate()
	w["phase"] = "idle"
	w["task"] = {}
	_release_worker(w)

func assign_job(worker_id: String, job: String, target_id: String = "") -> Dictionary:
	var w := get_worker(worker_id)
	if w.is_empty():
		return {"ok": false, "error": "missing spirit"}
	var jobs: Array = spirits[str(w["spirit_id"])]["jobs"]
	if not jobs.has(job):
		return {"ok": false, "error": "unknown job"}
	_release_worker(w)
	w["job"] = job
	w["role"] = job
	var prios: Array = w["priorities"]
	prios.erase(job)
	prios.push_front(job)
	w["priorities"] = prios
	w["sigil_id"] = ""
	w["station_id"] = ""
	w["district"] = ""
	if target_id.begins_with("s") and not get_sigil(target_id).is_empty():
		w["sigil_id"] = target_id
	elif not get_piece(target_id).is_empty():
		var piece := get_piece(target_id)
		if piece.has("station"):
			w["station_id"] = target_id
		elif piece.has("sigil_id"):
			w["sigil_id"] = str(piece["sigil_id"])
	w["phase"] = "idle"
	w["error"] = ""
	w["retries"] = 0
	return {"ok": true, "error": ""}

const JOB_MENU := [
	{"id": "shopkeep", "name": "Counter", "hint": "Minds the register and helps around the shop between customers."},
	{"id": "restock", "name": "Restocker", "hint": "Carries boxes to shelves that need stock."},
	{"id": "forage", "name": "Gatherer", "hint": "Gathers materials in the spirit world."},
	{"id": "cook", "name": "Cook", "hint": "Cooks food in the kitchen and boxes it."},
	{"id": "maker", "name": "Workshop", "hint": "Makes things in the workshop and boxes them."},
	{"id": "farm", "name": "Farmer", "hint": "Tends the crop plots in the spirit world every day so they grow, and plants, fertilizes and harvests them."},
	{"id": "harvest", "name": "Harvester", "hint": "Harvests wood and herbs in the spirit world."},
	{"id": "mine", "name": "Miner", "hint": "Mines stone and ore in the spirit world."},
	{"id": "haul", "name": "Hauler", "hint": "Brings materials to the kitchen and the workshop."},
	{"id": "craft", "name": "Crafter", "hint": "Works the crafting stations."},
	{"id": "research", "name": "Researcher", "hint": "Studies at the research desk."},
	{"id": "none", "name": "No job", "hint": "Rests in the shop or a sanctuary spot, and wanders only now and then."},
]

func job_of(w: Dictionary) -> String:
	var role := str(w.get("role", ""))
	if role != "":
		return role
	var job := str(w.get("job", ""))
	return "harvest" if job in ["", "idle"] else job

func job_name(job: String) -> String:
	for row in JOB_MENU:
		if str(row["id"]) == job:
			return str(row["name"])
	match job:
		"assist":
			return "Counter helper"
		"follow":
			return "Following you"
		"roam", "explore":
			return "Roaming"
	return job.capitalize()

# Some jobs only have work when the shop has the place for it.
func job_has_work(job: String) -> bool:
	match job:
		"harvest", "mine":
			return not sigils.is_empty()
		"craft":
			for piece in pieces:
				if piece.has("station"):
					return true
			return false
		"farm":
			return not plots().is_empty()
	return true

func job_choices(w: Dictionary) -> Array:
	var allowed: Array = spirits[str(w["spirit_id"])].get("jobs", [])
	var out: Array = []
	for row in JOB_MENU:
		var id := str(row["id"])
		var choice: Dictionary = row.duplicate()
		choice["ok"] = true
		choice["why"] = ""
		if id in ["harvest", "mine", "haul", "craft", "research", "shopkeep", "restock"] and not allowed.has(id):
			choice["ok"] = false
			choice["why"] = "%s cannot do this." % w["name"]
		if id == "cook" and stoves().is_empty():
			choice["ok"] = false
			choice["why"] = "There is no stove."
		if id == "maker" and craft_tables().is_empty():
			choice["ok"] = false
			choice["why"] = "There is no crafting table."
		if id == "farm" and plots().is_empty():
			choice["ok"] = false
			choice["why"] = "There are no crop plots yet."
		out.append(choice)
	return out

func set_spirit_job(worker_id: String, job: String) -> Dictionary:
	var w := get_worker(worker_id)
	if w.is_empty():
		return {"ok": false, "error": "That spirit is not here."}
	if bool(w["suspended"]):
		return {"ok": false, "error": "%s is away on an expedition." % w["name"]}
	var choice: Dictionary = {}
	for row in job_choices(w):
		if str(row["id"]) == job:
			choice = row
	if choice.is_empty():
		return {"ok": false, "error": "unknown job"}
	if not bool(choice["ok"]):
		return {"ok": false, "error": str(choice["why"])}
	if job_of(w) == job:
		return {"ok": true, "error": ""}
	var product := "healing_potion"
	if str(w.get("role", "")) == "forage":
		product = str(w["forage"].get("product", product))
	_release_worker(w)
	w.erase("forage")
	w.erase("forage_prev")
	w.erase("cook")
	w.erase("cook_prev")
	w.erase("make")
	w.erase("make_prev")
	w.erase("farm")
	w.erase("farm_prev")
	w["role"] = "none"
	w["job"] = "none"
	w["phase"] = "idle"
	w["task"] = {}
	w["path"] = []
	w["error"] = ""
	w["retries"] = 0
	w["label"] = "no job"
	match job:
		"none":
			return {"ok": true, "error": ""}
		"forage":
			return send_forager(worker_id, product)
		"cook":
			var pick: Dictionary = {}
			for stove in stoves():
				if stove_cook(str(stove["id"])).is_empty():
					pick = stove
					break
			if pick.is_empty():
				pick = stoves()[0]
				var before := stove_cook(str(pick["id"]))
				if not before.is_empty():
					set_spirit_job(str(before["id"]), "none")
			return assign_cook(worker_id, str(pick["id"]))
		"maker":
			var table_pick: Dictionary = {}
			for table in craft_tables():
				if table_maker(str(table["id"])).is_empty():
					table_pick = table
					break
			if table_pick.is_empty():
				table_pick = craft_tables()[0]
				var seated := table_maker(str(table_pick["id"]))
				if not seated.is_empty():
					set_spirit_job(str(seated["id"]), "none")
			return assign_maker(worker_id, str(table_pick["id"]))
		"farm":
			return assign_farmer(worker_id)
	var res := assign_job(worker_id, job)
	if job == "shopkeep" and bool(res.get("ok", false)):
		w["dest"] = _shop_post()
		w["dest_area"] = "shop"
		w["dest_floor"] = 0
	return res

func get_worker(id: String) -> Dictionary:
	for w in workers:
		if str(w["id"]) == id:
			return w
	return {}

func get_worker_by_spirit(spirit_id: String) -> Dictionary:
	for w in workers:
		if str(w["spirit_id"]) == spirit_id:
			return w
	return {}

func _carry_cap(w: Dictionary) -> int:
	var defn: Dictionary = spirits[str(w["spirit_id"])]
	var bonus: Dictionary = defn["bonuses"]
	var cap := int(defn["base_carry"]) + int(bonus.get("carry_bonus", 0))
	if perks.has("perk:carry"):
		cap += 2
	# Strength adds a slot at levels 26, 51 and 76.
	cap += (skill_level(w, "strength") - 1) / 25
	return cap

func _move_speed(w: Dictionary) -> float:
	var defn: Dictionary = spirits[str(w["spirit_id"])]
	var bonus: Dictionary = defn["bonuses"]
	var sp := float(defn["base_speed"]) * (1.0 + float(bonus.get("haul_speed", 0.0)))
	sp *= 1.0 + minf(0.3, float(w["work_xp"]) * 0.002)
	# Every spirit walks 40 percent slower, then another 10 percent, then another
	# 40 percent (0.324 of the original pace). Its Speed skill brings that back.
	sp *= 0.324 * skill_factor(w, "speed")
	if perks.has("perk:haste"):
		sp *= 1.12
	if int(w.get("wellbeing", 78)) < int(_company_cfg().get("well_low", 35)):
		sp *= float(_company_cfg().get("well_slow", 0.9))
	if int(w.get("bond", 0)) >= int(_company_cfg().get("bond_speed_at", 60)):
		sp *= float(_company_cfg().get("bond_speed", 1.03))
	var nav := nav_for(str(w["area"]))
	if nav.road_at(w["pos"], int(w["floor"])):
		sp *= 1.22
	return sp

func _tick_workers(dt: float) -> void:
	for w in workers:
		if bool(w["suspended"]):
			w["label"] = "on expedition"
			continue
		_step_worker(w, dt)
		_carry_box_along(w)
	_space_spirits(dt)

# Spirits bump into each other instead of walking through: any two closer than
# SPIRIT_GAP on the same floor are eased apart, each by half the overlap, a
# little per tick so the motion stays smooth. Displays still block the push.
const SPIRIT_GAP := 0.75
const SPIRIT_PUSH_SPEED := 2.5

func _space_spirits(dt: float) -> void:
	var limit := SPIRIT_PUSH_SPEED * dt
	for i in workers.size():
		var a: Dictionary = workers[i]
		if bool(a["suspended"]) or str(a.get("phase", "")) == "portal":
			continue
		for j in range(i + 1, workers.size()):
			var b: Dictionary = workers[j]
			if bool(b["suspended"]) or str(b.get("phase", "")) == "portal":
				continue
			if str(a["area"]) != str(b["area"]) or int(a.get("floor", 0)) != int(b.get("floor", 0)):
				continue
			var pa: Vector3 = a["pos"]
			var pb: Vector3 = b["pos"]
			var gap := Vector2(pb.x - pa.x, pb.z - pa.z)
			var d := gap.length()
			if d >= SPIRIT_GAP:
				continue
			if d < 0.001:
				# Standing on the same spot: split them on a fixed side.
				var ang := float(absi(str(a["id"]).hash()) % 628) / 100.0
				gap = Vector2(cos(ang), sin(ang))
				d = 0.0
			else:
				gap /= d
			var shove := minf((SPIRIT_GAP - d) * 0.5, limit)
			var step := Vector3(gap.x, 0, gap.y) * shove
			var area := str(a["area"])
			a["pos"] = _slide_off_displays(area, pa, pa - step)
			b["pos"] = _slide_off_displays(area, pb, pb + step)

func _step_worker(w: Dictionary, dt: float) -> void:
	_push_out_of_chest(w)
	_push_out_of_shelf(w)
	_drop_stale_commission(w)
	var phase := str(w["phase"])
	if phase == "stuck":
		w["stuck_t"] = float(w["stuck_t"]) + dt
		w["label"] = "stuck"
		if float(w["stuck_t"]) > 6.0:
			w["stuck_t"] = 0.0
			w["retries"] = 0
			w["phase"] = "idle"
			w["path"] = []
			_release_worker(w)
		return
	if phase == "portal":
		w["portal_t"] = float(w["portal_t"]) - dt
		_show_commission_label(w, "crossing")
		if float(w["portal_t"]) <= 0.0:
			var task: Dictionary = w["task"]
			w["area"] = str(task.get("final_area", w["dest_area"]))
			w["pos"] = _arrival(str(w["area"]))
			w["floor"] = int(task.get("final_floor", 0))
			w["dest"] = task.get("final_dest", w["dest"])
			w["dest_area"] = str(w["area"])
			w["dest_floor"] = int(w["floor"])
			task.erase("final_area")
			task.erase("final_dest")
			task.erase("final_floor")
			w["task"] = task
			w["path"] = []
			w["phase"] = "goto"
		return
	if phase == "to_gate":
		var gate := _local_gate(str(w["area"]))
		_show_commission_label(w, "to the door")
		if _move_toward(w, gate, int(w["floor"]), dt):
			w["phase"] = "portal"
			w["portal_t"] = _portal_seconds()
			_show_commission_label(w, "crossing")
		return
	if phase == "errand":
		_assign_task(w)
		if str(w.get("phase", "")) != "errand":
			return
		_show_commission_label(w, "looking")
		return
	if phase != "portal" and str(w["area"]) != str(w["dest_area"]):
		_begin_portal(w)
		return
	if phase == "mind":
		w["label"] = "helping"
		w["work_t"] = float(w["work_t"]) + dt
		if float(w["work_t"]) >= 0.75:
			w["work_t"] = 0.0
			_assign_task(w)
		return
	if phase == "idle" or phase == "roam" or phase == "follow":
		if str(w.get("role", "")) == "none" and phase != "follow":
			_assign_task(w)
			if str(w.get("phase", "")) != "idle" and str(w.get("phase", "")) != "roam":
				return
			_idle_spirit(w, dt)
			return
		if phase == "follow":
			if str(w["priorities"][0]) != "follow":
				_assign_task(w)
				if str(w["phase"]) != "follow":
					return
			var aim: Vector3 = player_pos
			if str(view_area) == str(w["area"]):
				_move_toward(w, aim, int(w["floor"]), dt)
			w["label"] = "following"
			return
		if phase == "roam":
			w["work_t"] = float(w["work_t"]) + dt
			if float(w["work_t"]) > 3.5:
				w["work_t"] = 0.0
				w["dest"] = w["pos"] + Vector3(rng.randf_range(-4, 4), 0, rng.randf_range(-4, 4))
			_move_toward(w, w["dest"], int(w["floor"]), dt)
			w["label"] = "roaming"
		_assign_task(w)
		return
	if str(w["area"]) != str(w["dest_area"]):
		_begin_portal(w)
		return
	if phase == "goto" and str(w.get("task", {}).get("kind", "")) == "fetch_box":
		var chased := get_delivery(str(w["task"].get("box_id", "")))
		if chased.is_empty() or (bool(chased.get("carried", false)) and str(chased.get("carrier", "")) != str(w["id"])):
			if not chased.is_empty() and str(chased.get("reserved_by", "")) == str(w["id"]):
				chased["reserved_by"] = ""
			w["phase"] = "idle"
			w["task"] = {}
			return
		w["dest"] = _box_reach(w, chased)
		w["dest_area"] = "shop"
		w["dest_floor"] = 0
	var arrived := _move_toward(w, w["dest"], int(w["dest_floor"]), dt)
	if not arrived:
		_show_commission_label(w, "walking")
		return
	if phase == "goto":
		var task: Dictionary = w["task"]
		var kind := str(task.get("kind", ""))
		if kind == "harvest":
			w["phase"] = "work"
			w["work_t"] = 0.0
		elif kind == "forage":
			w["phase"] = "gather"
			w["work_t"] = 0.0
		elif kind == "cook_at":
			w["phase"] = "cook"
			w["work_t"] = 0.0
		elif kind == "make_at":
			w["phase"] = "make"
			w["work_t"] = 0.0
		elif kind == "fetch_craft":
			_arrive_fetch_craft(w)
		elif kind == "fetch_bench":
			_arrive_fetch_bench(w)
		elif kind == "craft_pack":
			_arrive_craft_pack(w)
		elif kind == "fetch_ingredients":
			_arrive_fetch_ingredients(w)
		elif kind == "fetch_prep":
			_arrive_fetch_prep(w)
		elif kind == "pack":
			_arrive_pack(w)
		elif kind in ["farm_harvest", "farm_plant", "farm_fertilize", "farm_tend"]:
			w["phase"] = "farm"
			w["work_t"] = 0.0
		elif kind == "farm_fetch":
			_arrive_farm_fetch(w)
		elif kind == "fetch_box":
			_arrive_fetch_box(w)
		elif kind == "stock_box":
			_arrive_stock_box(w)
		elif kind == "fetch_storage":
			_arrive_fetch_storage(w)
		elif kind == "store_box":
			_arrive_store_box(w)
		elif kind == "pickup":
			_do_pickup(w)
		elif kind == "deposit":
			_do_deposit(w)
		elif kind == "operate":
			w["phase"] = "operate"
			w["label"] = "crafting"
		elif kind == "research":
			w["phase"] = "operate"
			w["label"] = "researching"
		elif kind == "shop":
			w["phase"] = "operate"
			w["label"] = "shopkeeping"
		elif kind == "commission_make":
			var made := "making %s for the order" % _item_label(str(task.get("item", ""))).to_lower()
			task["label"] = made
			w["task"] = task
			w["phase"] = "order"
			w["work_t"] = 0.0
			w["label"] = made
		elif kind == "mind":
			w["phase"] = "mind"
			w["task"] = {}
			w["label"] = "helping"
		else:
			w["phase"] = "idle"
	elif phase == "work":
		_do_harvest(w, dt)
	elif phase == "gather":
		_do_forage(w, dt)
	elif phase == "cook":
		_do_cook(w, dt)
	elif phase == "make":
		_do_make(w, dt)
	elif phase == "farm":
		_do_farm(w, dt)
	elif phase == "operate":
		if _operate_finished(w):
			w["phase"] = "idle"
			w["task"] = {}
			w["label"] = "idle"
			return
		w["label"] = str(w["job"])
		w["progress_t"] = 0.0
	elif phase == "order":
		_do_commission_make(w, dt)

func _assign_task(w: Dictionary) -> void:
	if _try_commission_work(w):
		return
	if str(w.get("role", "")) == "none":
		_release_box(w)
		if ledger.total("carry:" + str(w["id"])) > 0 and _try_deposit(w):
			return
		w["job"] = "none"
		w["phase"] = "idle"
		w["task"] = {}
		w["label"] = "no job"
		return
	if str(w.get("role", "")) == "forage":
		if str(w.get("box_id", "")) != "":
			_release_box(w)
		_forage_step(w)
		return
	if str(w.get("role", "")) == "cook":
		if str(w.get("box_id", "")) != "":
			_release_box(w)
		_cook_step(w)
		return
	if str(w.get("role", "")) == "maker":
		if str(w.get("box_id", "")) != "":
			_release_box(w)
		_make_step(w)
		return
	if str(w.get("role", "")) == "farm":
		if str(w.get("box_id", "")) != "":
			_release_box(w)
		_farm_step(w)
		return
	if str(w.get("box_id", "")) != "":
		if _try_box_restock(w):
			return
		_release_box(w)
	if ledger.total("carry:" + str(w["id"])) > 0:
		if _try_deposit(w):
			return
		_stick(w, "storage full")
		return
	var restocker := str(w.get("role", "")) == "restock"
	for job in w["priorities"]:
		var j := str(job)
		if restocker and j in ["shopkeep", "assist", "follow", "roam", "explore"]:
			continue
		if j == "restock" and restocker and _try_box_restock(w):
			return
		if j == "restock" and not restocker and _try_restock(w):
			return
		if j == "haul" and (_try_prep_supply(w) or _try_craft_supply(w) or _try_haul(w)):
			return
		if j == "craft" and _try_craft_task(w):
			return
		if j == "research" and _try_research_task(w):
			return
		if (j == "shopkeep" or j == "assist") and _try_shop_task(w):
			return
		if j == "harvest" and _try_gather(w, ["wood", "herb", "mushroom", "rare_wood", "moonpetal", "dried_herb"]):
			return
		if j == "mine" and _try_gather(w, ["stone", "iron_ore", "gold_ore", "crystal", "ember_ore"]):
			return
		if j == "follow":
			if _mind_counter(w):
				return
			w["job"] = "follow"
			w["phase"] = "follow"
			w["label"] = "following"
			return
		if j == "roam" or j == "explore":
			w["job"] = j
			w["phase"] = "roam"
			w["label"] = "roaming"
			return
	if restocker:
		w["job"] = "restock"
		w["phase"] = "idle"
		w["task"] = {}
		w["label"] = "waiting for stock"
		return
	if str(w["area"]) == "shop" and _mind_counter(w):
		return
	w["phase"] = "roam"
	w["job"] = "roam"

func _show_commission_label(w: Dictionary, fallback: String) -> void:
	var task: Dictionary = w.get("task", {})
	if bool(task.get("commission", false)) and str(task.get("label", "")) != "":
		w["label"] = str(task["label"])
	else:
		w["label"] = fallback

func _drop_stale_commission(w: Dictionary) -> void:
	if not _commission_task_stale(w):
		return
	_release_worker(w)
	w["phase"] = "idle"
	w["task"] = {}
	w["path"] = []

func _commission_task_stale(w: Dictionary) -> bool:
	var task: Dictionary = w.get("task", {})
	if not bool(task.get("commission", false)):
		return false
	var order := _worker_order(w)
	if order.is_empty():
		return true
	return str(order.get("id", "")) != str(task.get("order", ""))

func _worker_order(w: Dictionary) -> Dictionary:
	for c in commissions:
		if str(c.get("state", "")) != "accepted" or bool(c.get("claimed", false)):
			continue
		if str(c.get("worker_id", "")) != str(w.get("id", "")):
			continue
		if _commission_short_item(c) == "":
			continue
		return c
	return {}

func _commission_short_item(c: Dictionary) -> String:
	for row in c.get("needs", []):
		var item := str(row.get("item", ""))
		if item != "" and commission_stored(item) < int(row.get("qty", 0)):
			return item
	return ""

func _try_commission_work(w: Dictionary) -> bool:
	var order := _worker_order(w)
	if order.is_empty():
		return false
	var carry := "carry:" + str(w["id"])
	if ledger.total(carry) > 0:
		if _try_deposit(w):
			var task: Dictionary = w["task"]
			task["commission"] = true
			task["order"] = str(order["id"])
			task["label"] = "bringing the order home"
			w["task"] = task
			w["label"] = "bringing the order home"
			return true
		w["phase"] = "idle"
		w["task"] = {"commission": true, "order": str(order["id"]), "label": "the chest is full"}
		w["label"] = "the chest is full"
		return true
	_release_box(w)
	var item := _commission_short_item(order)
	if item == "":
		return false
	var fetch := _next_gather(order, item, 0)
	if fetch != "":
		return _send_for_item(w, order, fetch)
	if _batch_ready(item):
		return _send_to_make(w, order, item)
	_hold_for_order(w, order, item)
	return true

func _hold_for_order(w: Dictionary, order: Dictionary, item: String) -> void:
	var label := "looking for %s" % _item_label(item).to_lower()
	w["phase"] = "errand"
	w["task"] = {"kind": "commission_hold", "commission": true, "order": str(order["id"]), "item": item, "label": label}
	w["dest"] = w["pos"]
	w["dest_area"] = str(w.get("area", ""))
	w["dest_floor"] = int(w.get("floor", 0))
	w["path"] = []
	w["label"] = label

func _send_for_item(w: Dictionary, order: Dictionary, item: String) -> bool:
	var want := _still_needed(order, item)
	if want <= 0:
		_hold_for_order(w, order, _commission_short_item(order))
		return true
	var plant := _forage_plant(w, item)
	if not plant.is_empty():
		_release_worker(w)
		plant["reserved_by"] = str(w["id"])
		var label := "off for %s" % _item_label(item).to_lower()
		w["job"] = "forage"
		w["phase"] = "goto"
		w["task"] = {"kind": "forage", "plant_id": str(plant["id"]), "item": item, "commission": true, "order": str(order["id"]), "want": want, "label": label}
		w["dest"] = plant["pos"]
		w["dest_area"] = str(plant.get("area", "meadow"))
		w["dest_floor"] = 0
		w["path"] = []
		w["error"] = ""
		w["label"] = label
		_announce_order(w, order)
		return true
	var picked := _pick_sigil_node(w, item)
	if not picked.is_empty():
		var node: Dictionary = picked["node"]
		var sigil: Dictionary = picked["sigil"]
		_release_worker(w)
		node["reserved_by"] = str(w["id"])
		var label := "off for %s" % _item_label(item).to_lower()
		w["job"] = "harvest"
		w["phase"] = "goto"
		w["task"] = {"kind": "harvest", "node_id": str(node["id"]), "sigil_id": str(sigil["id"]), "item": item, "commission": true, "order": str(order["id"]), "want": want, "label": label}
		w["dest"] = node["pos"]
		w["dest_area"] = str(sigil.get("area", "meadow"))
		w["dest_floor"] = 0
		w["path"] = []
		w["error"] = ""
		w["label"] = label
		_announce_order(w, order)
		return true
	_hold_for_order(w, order, item)
	return true

func _send_to_make(w: Dictionary, order: Dictionary, item: String) -> bool:
	var station := _commission_station(item)
	if station.is_empty():
		_hold_for_order(w, order, item)
		return true
	var plan := _make_plan(item)
	var secs := float(plan.get("seconds", 0.0))
	if secs <= 0.0:
		secs = _cook_seconds(w, item)
	secs = maxf(1.5, secs)
	var label := "to make %s" % _item_label(item).to_lower()
	_release_worker(w)
	w["job"] = "craft"
	w["phase"] = "goto"
	w["task"] = {"kind": "commission_make", "item": item, "commission": true, "order": str(order["id"]), "seconds": secs, "label": label}
	w["dest"] = station["pos"]
	w["dest_area"] = str(station.get("area", "shop"))
	w["dest_floor"] = int(station.get("floor", 0))
	w["path"] = []
	w["error"] = ""
	w["label"] = label
	_announce_order(w, order)
	return true

func _do_commission_make(w: Dictionary, dt: float) -> void:
	var task: Dictionary = w["task"]
	var item := str(task.get("item", ""))
	var order := _find_commission(str(task.get("order", "")))
	if order.is_empty() or str(order.get("state", "")) != "accepted" or str(order.get("worker_id", "")) != str(w["id"]):
		w["phase"] = "idle"
		w["task"] = {}
		return
	if _commission_short_item(order) != item:
		w["phase"] = "idle"
		w["task"] = {}
		return
	if not _batch_ready(item):
		w["phase"] = "idle"
		w["task"] = {}
		w["label"] = "looking for %s" % _item_label(item).to_lower()
		return
	var label := "making %s for the order" % _item_label(item).to_lower()
	task["label"] = label
	w["label"] = label
	w["work_t"] = float(w["work_t"]) + dt
	var secs := float(task.get("seconds", 0.0))
	if secs <= 0.0:
		secs = maxf(1.5, _cook_seconds(w, item))
	if float(w["work_t"]) < secs:
		return
	var plan := _make_plan(item)
	var ing := _plan_ingredients(plan)
	for key in ing.keys():
		var took := _consume_base(str(key), int(ing[key]))
		if took < int(ing[key]):
			w["phase"] = "idle"
			w["task"] = {}
			return
	var made := maxi(1, int(plan.get("qty", 1)))
	_grant_commission_item(item, made)
	var skill := "cooking" if str(plan.get("station", "")) == "stove" or str(plan.get("station", "")) == "craft_table" else skill_for_item(item)
	var xp := SKILL_XP_COOK if skill == "cooking" else SKILL_XP_GATHER
	add_skill_xp(w, skill, xp)
	w["work_xp"] = int(w["work_xp"]) + 1
	w["phase"] = "idle"
	w["task"] = {}
	w["work_t"] = 0.0

func _commission_station(item: String) -> Dictionary:
	var plan := _make_plan(item)
	var kind := str(plan.get("station", "stove"))
	var piece := _first_kind(kind)
	if piece.is_empty() and kind != "stove":
		piece = _first_kind("stove")
	if piece.is_empty():
		piece = _best_storage("shop", item, 1)
		if piece.is_empty():
			piece = _any_storage(item, 1)
	if piece.is_empty():
		return {}
	var spot := piece.duplicate()
	spot["pos"] = shop_front(piece)
	return spot

func _make_plan(item: String) -> Dictionary:
	var ing: Dictionary = product_ingredients(item)
	if not ing.is_empty():
		var station := "craft_table" if is_crafted(item) else "stove"
		return {"ingredients": ing, "station": station, "seconds": 0.0, "qty": 1}
	var recipes: Dictionary = content.get("recipes", {})
	for id in recipes.keys():
		var recipe: Dictionary = recipes[id]
		if str(recipe.get("out", "")) != item:
			continue
		var incoming := _as_dict(recipe.get("in", {}))
		if incoming.is_empty():
			continue
		return {"ingredients": incoming, "station": str(recipe.get("station", "bench")), "seconds": float(recipe.get("time", 3.0)), "qty": maxi(1, int(recipe.get("qty", 1)))}
	return {}

func _plan_ingredients(plan: Dictionary) -> Dictionary:
	return _as_dict(plan.get("ingredients", {}))

func _as_dict(raw: Variant) -> Dictionary:
	if raw is Dictionary:
		return raw
	return {}

func _batch_ready(item: String) -> bool:
	var plan := _make_plan(item)
	var ing := _plan_ingredients(plan)
	if ing.is_empty():
		return false
	for key in ing.keys():
		if commission_stored(str(key)) < int(ing[key]):
			return false
	return true

func _item_grows(item: String) -> bool:
	if item == "":
		return false
	if plant_for(item) != "":
		return true
	for sigil in sigils:
		if str(sigil.get("resource", "")) == item:
			return true
	return false

func _units_short(c: Dictionary, item: String) -> int:
	for row in c.get("needs", []):
		if str(row.get("item", "")) == item:
			return maxi(0, int(row.get("qty", 0)) - commission_stored(item))
	return 0

func _target_qty(c: Dictionary, item: String) -> int:
	for row in c.get("needs", []):
		if str(row.get("item", "")) == item:
			return int(row.get("qty", 0))
	var product := _commission_short_item(c)
	if product == "" or product == item:
		return 0
	return _ingredient_target(product, item, _units_short(c, product), 0)

func _ingredient_target(product: String, item: String, units: int, depth: int) -> int:
	if depth > 3 or units <= 0 or item == "" or product == "":
		return 0
	var plan := _make_plan(product)
	var ing := _plan_ingredients(plan)
	if ing.is_empty():
		return 0
	var out_qty := maxi(1, int(plan.get("qty", 1)))
	var batches := ceili(float(units) / float(out_qty))
	if ing.has(item):
		return batches * maxi(1, int(ing[item]))
	for key in ing.keys():
		var sub := str(key)
		var per := maxi(1, int(ing[key]))
		var sub_units := batches * per - commission_stored(sub)
		if sub_units <= 0:
			continue
		var nested := _ingredient_target(sub, item, sub_units, depth + 1)
		if nested > 0:
			return nested
	return 0

func _still_needed(c: Dictionary, item: String) -> int:
	return maxi(0, _target_qty(c, item) - commission_stored(item))

func _next_gather(c: Dictionary, item: String, depth: int) -> String:
	if depth > 3 or item == "":
		return ""
	if _item_grows(item) and _still_needed(c, item) > 0:
		return item
	var plan := _make_plan(item)
	var ing := _plan_ingredients(plan)
	for key in ing.keys():
		var sub := str(key)
		if _still_needed(c, sub) <= 0:
			continue
		var found := _next_gather(c, sub, depth + 1)
		if found != "":
			return found
	return ""

func _gather_goal(w: Dictionary, item: String) -> int:
	var task: Dictionary = w.get("task", {})
	if not bool(task.get("commission", false)):
		return 999999
	var order := _find_commission(str(task.get("order", "")))
	if order.is_empty():
		return 0
	return _still_needed(order, item)

func _pick_sigil_node(w: Dictionary, item: String) -> Dictionary:
	var best_node: Dictionary = {}
	var best_sigil: Dictionary = {}
	var best_d := 100000.0
	for sigil in sigils:
		if str(sigil.get("resource", "")) != item:
			continue
		if not _sigil_ok(w, sigil):
			continue
		for node in sigil["nodes"]:
			if int(node.get("amount", 0)) <= 0:
				continue
			var holder := str(node.get("reserved_by", ""))
			if holder != "" and holder != str(w["id"]):
				continue
			var node_pos: Vector3 = node["pos"]
			var dist := 8.0 + meadow_gate.distance_to(node_pos)
			if str(w.get("area", "")) == str(sigil.get("area", "")):
				dist = (w["pos"] as Vector3).distance_to(node_pos)
			if dist < best_d:
				best_d = dist
				best_node = node
				best_sigil = sigil
	if best_node.is_empty():
		return {}
	return {"node": best_node, "sigil": best_sigil}

func _announce_order(w: Dictionary, c: Dictionary) -> void:
	if bool(c.get("announced", false)):
		return
	c["announced"] = true
	_post("%s went out to get what %s needs." % [str(w.get("name", "A spirit")), str(c.get("name", "the order"))])

func _stop_commission_worker(worker_id: String, order_id: String) -> void:
	if worker_id == "":
		return
	var w := get_worker(worker_id)
	if w.is_empty():
		return
	var task: Dictionary = w.get("task", {})
	if not bool(task.get("commission", false)) or str(task.get("order", "")) != order_id:
		return
	_release_worker(w)
	w["phase"] = "idle"
	w["task"] = {}
	w["path"] = []
	w["label"] = "idle"

func _wake_commission(worker_id: String) -> void:
	if worker_id == "":
		return
	var w := get_worker(worker_id)
	if w.is_empty() or bool(w.get("suspended", false)):
		return
	if _worker_order(w).is_empty():
		return
	var phase := str(w.get("phase", ""))
	if phase in ["stuck", "portal", "to_gate"]:
		return
	var task: Dictionary = w.get("task", {})
	if bool(task.get("commission", false)) and phase in ["goto", "gather", "work", "order", "errand"]:
		return
	_release_worker(w)
	w["phase"] = "idle"
	w["task"] = {}
	w["path"] = []
	w["error"] = ""
	_assign_task(w)

func _try_gather(w: Dictionary, resources: Array) -> bool:
	var best: Dictionary = {}
	var best_sigil: Dictionary = {}
	var best_d := 100000.0
	for sigil in sigils:
		if not _sigil_ok(w, sigil):
			continue
		if not resources.has(str(sigil["resource"])):
			continue
		if _maintain_met(str(sigil["resource"])):
			continue
		for node in sigil["nodes"]:
			if int(node["amount"]) <= 0:
				continue
			var holder := str(node.get("reserved_by", ""))
			if holder != "" and holder != str(w["id"]):
				continue
			var dist := _travel_dist(w, sigil["pos"])
			dist += w["pos"].distance_to(node["pos"]) if str(w["area"]) == str(sigil["area"]) else 8.0
			if dist < best_d:
				best_d = dist
				best = node
				best_sigil = sigil
	if best.is_empty():
		return false
	best["reserved_by"] = str(w["id"])
	w["job"] = "mine" if resources.has("stone") and not resources.has("wood") else "harvest"
	w["phase"] = "goto"
	w["task"] = {"kind": "harvest", "node_id": str(best["id"]), "sigil_id": str(best_sigil["id"]), "item": str(best_sigil["resource"])}
	w["dest"] = best["pos"]
	w["dest_area"] = str(best_sigil["area"])
	w["dest_floor"] = 0
	w["path"] = []
	w["error"] = ""
	w["label"] = "gathering"
	return true

func _do_harvest(w: Dictionary, dt: float) -> void:
	var task: Dictionary = w["task"]
	var node := _find_node(str(task.get("node_id", "")))
	if node.is_empty() or int(node["amount"]) <= 0:
		if not node.is_empty():
			node["reserved_by"] = ""
		w["phase"] = "idle"
		return
	var item := str(task.get("item", ""))
	var carry := "carry:" + str(w["id"])
	if bool(task.get("commission", false)) and ledger.count(carry, item) >= _gather_goal(w, item):
		node["reserved_by"] = ""
		w["phase"] = "idle"
		return
	if w["pos"].distance_to(node["pos"]) > 1.45:
		w["phase"] = "goto"
		w["dest"] = node["pos"]
		return
	w["work_t"] = float(w["work_t"]) + dt
	var need := _gather_time(w, item)
	if bool(task.get("commission", false)):
		w["label"] = "gathering %s for the order" % _item_label(item).to_lower()
	else:
		w["label"] = "harvesting"
	if float(w["work_t"]) < need:
		return
	w["work_t"] = 0.0
	if ledger.total(carry) >= _carry_cap(w):
		node["reserved_by"] = ""
		w["phase"] = "idle"
		return
	node["amount"] = int(node["amount"]) - 1
	node["taken"] = int(node.get("taken", 0)) + 1
	stats["harvested"][item] = int(stats["harvested"].get(item, 0)) + 1
	ledger.add(carry, item, 1)
	w["work_xp"] = int(w["work_xp"]) + 1
	add_skill_xp(w, skill_for_item(item), SKILL_XP_GATHER)
	w["progress_t"] = 0.0
	w["retries"] = 0
	var capped := int(node["amount"]) <= 0 or ledger.total(carry) >= _carry_cap(w)
	if bool(task.get("commission", false)):
		capped = capped or ledger.count(carry, item) >= _gather_goal(w, item)
	if capped:
		node["reserved_by"] = ""
		w["phase"] = "idle"

func _gather_time(w: Dictionary, item: String) -> float:
	var skill := skill_for_item(item)
	var t := float(content.get("skills", {}).get(skill, {}).get("base", 1.15))
	if perks.has("perk:haste"):
		t *= 0.85
	t /= skill_factor(w, skill)
	t /= _pace(w)
	return maxf(0.35, t)

func _pace(w: Dictionary) -> float:
	# Speed shortens the work a little, on top of the skill that does the job.
	return 1.0 + float(skill_level(w, "speed") - 1) * 0.002

# --- spirit skills -----------------------------------------------------------

const SKILL_MAX := 99
const SKILL_XP_GATHER := 25
const SKILL_XP_COOK := 30
var _xp_table: Array = []

func skill_ids() -> Array:
	return content.get("skills", {}).keys()

func skill_name(skill: String) -> String:
	return str(content.get("skills", {}).get(skill, {}).get("name", skill.capitalize()))

func xp_for_level(level: int) -> int:
	# The RuneScape curve: each level asks about a tenth more than the last.
	if _xp_table.is_empty():
		var points := 0.0
		_xp_table = [0, 0]
		for l in range(1, SKILL_MAX):
			points += floorf(l + 300.0 * pow(2.0, l / 7.0))
			_xp_table.append(int(floorf(points / 4.0)))
	return int(_xp_table[clampi(level, 1, SKILL_MAX)])

func level_for_xp(xp: int) -> int:
	var level := 1
	while level < SKILL_MAX and xp >= xp_for_level(level + 1):
		level += 1
	return level

func skill_xp(w: Dictionary, skill: String) -> int:
	_ensure_skills(w)
	return int(w["skills"].get(skill, 0))

func skill_level(w: Dictionary, skill: String) -> int:
	return level_for_xp(skill_xp(w, skill))

func skill_factor(w: Dictionary, skill: String) -> float:
	# Level 1 works at base speed and level 99 at two and a half times it.
	return 1.0 + float(skill_level(w, skill) - 1) * 0.015

const SKILL_XP_HIT := 10
const BATTLE_SKILLS := {"health": "health", "strength": "damage"}

func fighter_factor(spirit_id: String, skill: String) -> float:
	# Battle skills add 1 percent a level, so level 99 nearly doubles the base.
	var w := get_worker_by_spirit(spirit_id)
	if w.is_empty():
		return 1.0
	return 1.0 + float(skill_level(w, skill) - 1) * 0.01

func _train_fighter(spirit_id: String, skill: String, xp: int) -> void:
	var w := get_worker_by_spirit(spirit_id)
	if not w.is_empty() and xp > 0:
		add_skill_xp(w, skill, xp)

func skill_for_item(item: String) -> String:
	for key in content.get("plants", {}).keys():
		var spec: Dictionary = content["plants"][key]
		if str(spec.get("item", "")) == item:
			return str(spec.get("skill", "gathering"))
	if item in ["stone", "iron_ore", "gold_ore", "crystal", "ember_ore"]:
		return "mining"
	if is_crop(item):
		return "farming"
	if item in ["wood", "rare_wood"]:
		return "chopping"
	return "gathering"

func start_levels(spirit_id: String) -> Dictionary:
	var defn: Dictionary = spirits.get(spirit_id, {})
	var bonus: Dictionary = defn.get("bonuses", {})
	var out := {}
	for skill in skill_ids():
		var lv := 1 + (absi(hash(str(skill) + "@" + spirit_id)) >> 7) % 5 + int(content.get("skill_bias", {}).get(spirit_id, {}).get(str(skill), 0))
		match str(skill):
			"gathering":
				lv += roundi(float(bonus.get("herb_speed", 0.0)) * 30.0 + float(bonus.get("harvest_speed", 0.0)) * 20.0)
			"chopping":
				lv += roundi(float(bonus.get("harvest_speed", 0.0)) * 40.0 + float(bonus.get("forge_speed", 0.0)) * 10.0 + float(bonus.get("carry_bonus", 0)) * 1.2)
			"digging":
				lv += roundi(float(bonus.get("harvest_speed", 0.0)) * 15.0 + float(bonus.get("mine_speed", 0.0)) * 8.0 + float(bonus.get("carry_bonus", 0)) * 0.6)
			"mining":
				lv += roundi(float(bonus.get("mine_speed", 0.0)) * 30.0 + float(bonus.get("carry_bonus", 0)) * 0.8)
			"cooking":
				lv += roundi(float(bonus.get("alchemy_speed", 0.0)) * 26.0 + float(bonus.get("forge_speed", 0.0)) * 8.0)
			"farming":
				lv += roundi(float(bonus.get("herb_speed", 0.0)) * 18.0 + float(bonus.get("harvest_speed", 0.0)) * 25.0 + float(bonus.get("carry_bonus", 0)) * 0.6)
			"charisma":
				lv += roundi(float(bonus.get("shop_charm", 0.0)) * 30.0 + float(bonus.get("shop_speed", 0.0)) * 10.0)
			"health":
				lv += roundi(maxf(0.0, float(defn.get("max_health", 100)) - 80.0) / 6.0)
			"strength":
				lv += roundi(float(bonus.get("combat_damage", 0.0)) * 40.0 + float(bonus.get("carry_bonus", 0)) * 0.8)
		out[str(skill)] = clampi(lv, 1, 20)
	return out

func _ensure_skills(w: Dictionary) -> void:
	var rows: Dictionary = w.get("skills", {}) if w.get("skills", null) is Dictionary else {}
	var cap := xp_for_level(SKILL_MAX) * 2
	# Dancing was renamed to Charisma. The experience moves with it.
	if rows.has("dancing"):
		if not rows.has("charisma"):
			rows["charisma"] = int(rows["dancing"])
		rows.erase("dancing")
	# Climbing folded into Gathering, and Magic into Strength, keeping the higher total.
	if rows.has("climbing"):
		rows["gathering"] = mini(cap, maxi(int(rows.get("gathering", 0)), int(rows["climbing"])))
		rows.erase("climbing")
	if rows.has("magic"):
		rows["strength"] = mini(cap, maxi(int(rows.get("strength", 0)), int(rows["magic"])))
		rows.erase("magic")
	var known := {}
	for skill in skill_ids():
		known[str(skill)] = true
	var stray: Array = []
	for key in rows.keys():
		if not known.has(str(key)):
			stray.append(str(key))
	for key in stray:
		rows.erase(key)
	w["skills"] = rows
	if rows.size() == skill_ids().size():
		var complete := true
		for skill in skill_ids():
			if not rows.has(str(skill)):
				complete = false
				break
		if complete:
			return
	var start := start_levels(str(w["spirit_id"]))
	for skill in skill_ids():
		if not rows.has(skill):
			rows[skill] = xp_for_level(int(start[skill]))
		else:
			rows[skill] = int(rows[skill])
	w["skills"] = rows

func add_skill_xp(w: Dictionary, skill: String, xp: int) -> int:
	_ensure_skills(w)
	var before := level_for_xp(int(w["skills"][skill]))
	w["skills"][skill] = mini(int(w["skills"][skill]) + xp, xp_for_level(SKILL_MAX) * 2)
	var after := level_for_xp(int(w["skills"][skill]))
	if after > before:
		_post("%s reached %s level %d." % [w["name"], skill_name(skill), after])
	return after

func skill_profile(w: Dictionary) -> Array:
	var rows: Array = []
	for skill in skill_ids():
		var xp := skill_xp(w, str(skill))
		var lv := level_for_xp(xp)
		var floor_xp := xp_for_level(lv)
		var next_xp := xp_for_level(mini(SKILL_MAX, lv + 1))
		var effect := "speed"
		var shown := skill_factor(w, str(skill))
		if BATTLE_SKILLS.has(skill):
			effect = str(BATTLE_SKILLS[skill])
			shown = 1.0 + float(lv - 1) * 0.01
		elif str(skill) == "charisma":
			effect = "pay"
			var rate := float(_board_cfg().get("charisma_pay", 0.004))
			var pay_cap := float(_board_cfg().get("charisma_pay_cap", 0.4))
			shown = 1.0 + minf(pay_cap, float(lv - 1) * rate)
		rows.append({
			"id": str(skill),
			"name": skill_name(str(skill)),
			"blurb": str(content["skills"][skill].get("blurb", "")),
			"level": lv,
			"xp": xp,
			"floor": floor_xp,
			"next": next_xp,
			"progress": 1.0 if lv >= SKILL_MAX else clampf(float(xp - floor_xp) / float(maxi(1, next_xp - floor_xp)), 0.0, 1.0),
			"speed": shown,
			"effect": effect,
		})
	return rows

func total_level(w: Dictionary) -> int:
	var n := 0
	for skill in skill_ids():
		n += skill_level(w, str(skill))
	return n

func _try_deposit(w: Dictionary) -> bool:
	var carry := "carry:" + str(w["id"])
	if ledger.total(carry) <= 0:
		return false
	var item := ""
	for k in ledger.locations.get(carry, {}).keys():
		item = str(k)
		break
	var dest := _best_storage(str(w["area"]), item, 1)
	var dest_area := str(w["area"])
	if dest.is_empty():
		dest = _any_storage(item, 1)
		if dest.is_empty():
			return false
		dest_area = str(dest["area"])
	w["phase"] = "goto"
	w["task"] = {"kind": "deposit", "loc": "loc:" + str(dest["id"]), "item": item}
	w["dest"] = dest["pos"]
	w["dest_area"] = dest_area
	w["dest_floor"] = int(dest["floor"])
	w["path"] = []
	w["label"] = "hauling"
	w["job"] = "haul"
	return true

func _do_deposit(w: Dictionary) -> void:
	var task: Dictionary = w["task"]
	var carry := "carry:" + str(w["id"])
	var moved := 0
	var items: Dictionary = ledger.locations.get(carry, {}).duplicate()
	for item in items.keys():
		moved += ledger.transfer(carry, str(task["loc"]), str(item), int(items[item]))
	if moved <= 0:
		_stick(w, "storage full")
		return
	if bool(task.get("forage", false)) and w.has("forage"):
		w["forage"]["trips"] = int(w["forage"].get("trips", 0)) + 1
	w["phase"] = "idle"
	w["task"] = {}
	w["error"] = ""
	w["retries"] = 0

func _try_restock(w: Dictionary) -> bool:
	for piece in pieces:
		if not piece.has("display"):
			continue
		var want := str(piece["display"].get("item", ""))
		var target := int(piece["display"].get("target", 0))
		if want == "" or target <= 0:
			continue
		var room := _restock_room(piece, want)
		if room <= 0:
			continue
		var src := _storage_with(want)
		if src.is_empty():
			continue
		w["phase"] = "goto"
		w["job"] = "restock"
		w["task"] = {"kind": "pickup", "src": "loc:" + str(src["id"]), "dst": "loc:" + str(piece["id"]), "item": want, "qty": room, "next": "shelf", "shelf_pos": shop_front(piece), "shelf_area": str(piece["area"]), "shelf_floor": int(piece["floor"])}
		w["dest"] = src["pos"]
		w["dest_area"] = str(src["area"])
		w["dest_floor"] = int(src["floor"])
		w["path"] = []
		w["label"] = "restocking"
		return true
	return false

func _restock_room(piece: Dictionary, item: String) -> int:
	# How many of this item still belong on the piece. An unassigned shelf takes none.
	if not piece.has("display") or item == "":
		return 0
	_ensure_boards(piece)
	var display: Dictionary = piece["display"]
	var boards: Array = display.get("boards", [])
	var have := _count_at("loc:" + str(piece["id"]), item)
	var match_room := 0
	var empty_room := 0
	var remembered := false
	var returned := false
	for board in boards:
		var listed := str(board.get("item", ""))
		# A board the shaman emptied with Return stays empty until stocked by hand.
		if bool(board.get("held", false)):
			if listed == item:
				returned = true
			continue
		var used := int(board.get("qty", 0)) + int(board.get("pending", 0))
		if listed == item:
			remembered = true
			have += int(board.get("pending", 0))
			match_room += maxi(0, BOARD_LIMIT - used)
		elif listed == "" and used == 0:
			empty_room += BOARD_LIMIT
	if remembered:
		return match_room
	if returned:
		return 0
	if str(display.get("item", "")) == item and int(display.get("target", 0)) > 0:
		var gap := maxi(0, int(display.get("target", 0)) - have)
		return mini(gap, empty_room)
	return 0

func _next_shelf_for_box(w: Dictionary, box: Dictionary) -> Dictionary:
	var item := str(box.get("item", ""))
	var best: Dictionary = {}
	var best_d := 100000.0
	var from: Vector3 = w["pos"]
	for piece in pieces:
		if not piece.has("display") or str(piece.get("area", "")) != "shop":
			continue
		if _restock_room(piece, item) <= 0:
			continue
		var d: float = from.distance_to(piece["pos"])
		if d < best_d:
			best_d = d
			best = piece
	return best

func _next_free_stock_box(w: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	var best_d := 100000.0
	var from: Vector3 = w["pos"]
	for box in deliveries:
		if str(box.get("kind", "")) != "stock" or int(box.get("qty", 0)) <= 0:
			continue
		if bool(box.get("carried", false)):
			continue
		var holder := str(box.get("reserved_by", ""))
		if holder != "" and holder != str(w["id"]):
			continue
		if _next_shelf_for_box(w, box).is_empty():
			continue
		var at: Vector3 = box["pos"]
		var d: float = from.distance_to(Vector3(at.x, from.y, at.z))
		if d < best_d:
			best_d = d
			best = box
	return best

func _try_box_restock(w: Dictionary) -> bool:
	var holding := str(w.get("box_id", "")) != ""
	if not holding and str(w.get("role", "")) != "restock":
		return false
	if holding:
		var box := get_delivery(str(w["box_id"]))
		if box.is_empty() or int(box.get("qty", 0)) <= 0:
			w["box_id"] = ""
			if not box.is_empty():
				_remove_delivery(str(box.get("id", "")))
		else:
			var shelf := _next_shelf_for_box(w, box)
			w["job"] = "restock"
			w["label"] = "restocking"
			if shelf.is_empty():
				_stow_box(w)
			else:
				_walk_box_to_shelf(w, box, shelf)
			return true
	var found := _next_free_stock_box(w)
	if found.is_empty():
		return _try_storage_restock(w)
	found["reserved_by"] = str(w["id"])
	w["job"] = "restock"
	w["phase"] = "goto"
	w["task"] = {"kind": "fetch_box", "box_id": str(found["id"])}
	w["dest"] = _box_reach(w, found)
	w["dest_area"] = "shop"
	w["dest_floor"] = 0
	w["path"] = []
	w["label"] = "restocking"
	return true

func _walk_box_to_shelf(w: Dictionary, box: Dictionary, piece: Dictionary) -> void:
	w["phase"] = "goto"
	w["job"] = "restock"
	var stand := shop_front(piece)
	w["task"] = {
		"kind": "stock_box",
		"box_id": str(box["id"]),
		"shelf_id": str(piece["id"]),
		"shelf_pos": stand,
		"dst": "loc:" + str(piece["id"]),
	}
	w["dest"] = stand
	w["dest_area"] = str(piece["area"])
	w["dest_floor"] = int(piece["floor"])
	w["path"] = []
	w["label"] = "restocking"

func _arrive_fetch_box(w: Dictionary) -> void:
	var box := get_delivery(str(w["task"].get("box_id", "")))
	if box.is_empty() or not _worker_take_box(w, box):
		w["phase"] = "idle"
		w["task"] = {}
		return
	var shelf := _next_shelf_for_box(w, box)
	if shelf.is_empty():
		_stow_box(w)
		return
	_walk_box_to_shelf(w, box, shelf)

func _arrive_stock_box(w: Dictionary) -> void:
	var piece := get_piece(str(w["task"].get("shelf_id", "")))
	var box := get_delivery(str(w.get("box_id", "")))
	if piece.is_empty() or box.is_empty():
		_put_box_down(w)
		return
	var name := str(box.get("name", "goods"))
	var moved := _unload_carried_box(w, piece)
	if moved > 0:
		_post("%s put %d %s on the shelf." % [str(w["name"]), moved, name])
	if str(w.get("box_id", "")) == "":
		w["phase"] = "idle"
		w["task"] = {}
		w["label"] = "restocking"
		return
	box = get_delivery(str(w["box_id"]))
	if box.is_empty():
		w["box_id"] = ""
		w["phase"] = "idle"
		w["task"] = {}
		return
	var nxt := _next_shelf_for_box(w, box)
	if nxt.is_empty():
		_stow_box(w)
		return
	_walk_box_to_shelf(w, box, nxt)

func _shop_chest_for(item: String, need_room: bool) -> Dictionary:
	# need_room looks for a chest with space; otherwise one holding the item.
	var best: Dictionary = {}
	for piece in pieces:
		if str(piece.get("area", "")) != "shop" or not piece.has("storage"):
			continue
		var loc := "loc:" + str(piece["id"])
		if need_room and ledger.free_space(loc) > 0:
			return piece
		if not need_room and ledger.count(loc, item) > 0:
			return piece
	return best

func _try_storage_restock(w: Dictionary) -> bool:
	for piece in pieces:
		if str(piece.get("area", "")) != "shop" or not piece.has("storage"):
			continue
		var bag: Dictionary = ledger.locations.get("loc:" + str(piece["id"]), {})
		for key in bag.keys():
			var item := str(key)
			if int(bag[key]) <= 0 or not _bought_in_boxes(item):
				continue
			if _next_shelf_for_box(w, {"item": item}).is_empty():
				continue
			w["job"] = "restock"
			w["phase"] = "goto"
			w["task"] = {"kind": "fetch_storage", "storage_id": str(piece["id"]), "item": item}
			w["dest"] = piece["pos"]
			w["dest_area"] = "shop"
			w["dest_floor"] = int(piece["floor"])
			w["path"] = []
			w["label"] = "restocking"
			return true
	return false

func _arrive_fetch_storage(w: Dictionary) -> void:
	var task: Dictionary = w["task"]
	var piece := get_piece(str(task.get("storage_id", "")))
	var item := str(task.get("item", ""))
	w["phase"] = "idle"
	w["task"] = {}
	if piece.is_empty() or str(w.get("box_id", "")) != "":
		return
	var loc := "loc:" + str(piece["id"])
	var qty := mini(BOX_LIMIT, ledger.count(loc, item))
	if qty <= 0 or not ledger.remove(loc, item, qty):
		return
	var box := _stock_box_from(item, qty, (w["pos"] as Vector3) + Vector3(0, 0.9, 0))
	box["carried"] = true
	box["carrier"] = str(w["id"])
	deliveries.append(box)
	w["box_id"] = str(box["id"])
	_post("%s took %d %s from the chest." % [str(w["name"]), qty, str(box["name"])])
	var shelf := _next_shelf_for_box(w, box)
	if shelf.is_empty():
		_stow_box(w)
		return
	_walk_box_to_shelf(w, box, shelf)

func _stow_box(w: Dictionary) -> void:
	# Leftovers go back in a shop chest when one has room; otherwise the box is set down.
	var box := get_delivery(str(w.get("box_id", "")))
	if box.is_empty() or int(box.get("qty", 0)) <= 0:
		_put_box_down(w)
		return
	var chest := _shop_chest_for(str(box.get("item", "")), true)
	if chest.is_empty():
		_put_box_down(w)
		return
	w["job"] = "restock"
	w["phase"] = "goto"
	w["task"] = {"kind": "store_box", "box_id": str(box["id"]), "storage_id": str(chest["id"])}
	w["dest"] = chest["pos"]
	w["dest_area"] = "shop"
	w["dest_floor"] = int(chest["floor"])
	w["path"] = []
	w["label"] = "restocking"

func _arrive_store_box(w: Dictionary) -> void:
	var chest := get_piece(str(w["task"].get("storage_id", "")))
	var box := get_delivery(str(w.get("box_id", "")))
	if chest.is_empty() or box.is_empty():
		_put_box_down(w)
		return
	var item := str(box.get("item", ""))
	var added := ledger.add("loc:" + str(chest["id"]), item, int(box.get("qty", 0)))
	if added > 0:
		box["qty"] = int(box["qty"]) - added
		_post("%s put %d %s in the chest." % [str(w["name"]), added, str(box.get("name", item))])
	if int(box.get("qty", 0)) <= 0:
		w["box_id"] = ""
		_remove_delivery(str(box["id"]))
		w["phase"] = "idle"
		w["task"] = {}
		w["label"] = "restocking"
		return
	_put_box_down(w)

func _unload_carried_box(w: Dictionary, piece: Dictionary) -> int:
	var box := get_delivery(str(w.get("box_id", "")))
	if box.is_empty() or str(box.get("kind", "")) != "stock":
		return 0
	var item := str(box.get("item", ""))
	var moved := 0
	while int(box.get("qty", 0)) > 0 and _restock_room(piece, item) > 0:
		if not _commit_shelf_item(piece, item, true):
			break
		box["qty"] = int(box["qty"]) - 1
		moved += 1
	if int(box.get("qty", 0)) <= 0:
		var id := str(box["id"])
		w["box_id"] = ""
		_remove_delivery(id)
	return moved

func _worker_take_box(w: Dictionary, box: Dictionary) -> bool:
	if bool(box.get("carried", false)) and str(box.get("carrier", "")) != str(w["id"]):
		return false
	var holder := str(box.get("reserved_by", ""))
	if holder != "" and holder != str(w["id"]):
		return false
	if str(box.get("kind", "")) != "stock" or int(box.get("qty", 0)) <= 0:
		return false
	var left: Vector3 = box["rest"] if box.has("rest") else box["pos"]
	box["carried"] = true
	box["carrier"] = str(w["id"])
	box["reserved_by"] = ""
	box["fall_delay"] = 0.0
	w["box_id"] = str(box["id"])
	_resettle_column(left.x, left.z)
	return true

func _put_box_down(w: Dictionary) -> void:
	_release_box(w)
	w["phase"] = "idle"
	w["task"] = {}
	w["label"] = "restocking"

func _release_box(w: Dictionary) -> void:
	var task: Dictionary = w.get("task", {})
	var reserved_id := str(task.get("box_id", ""))
	if reserved_id != "" and reserved_id != str(w.get("box_id", "")):
		var waiting := get_delivery(reserved_id)
		if not waiting.is_empty() and str(waiting.get("reserved_by", "")) == str(w["id"]) and not bool(waiting.get("carried", false)):
			waiting["reserved_by"] = ""
	var id := str(w.get("box_id", ""))
	if id == "":
		return
	w["box_id"] = ""
	var box := get_delivery(id)
	if box.is_empty():
		return
	var mine := str(box.get("carrier", "")) == str(w["id"]) or str(box.get("carrier", "")) == ""
	if str(box.get("reserved_by", "")) == str(w["id"]):
		box["reserved_by"] = ""
	if not mine:
		return
	box["carrier"] = ""
	box["carried"] = false
	var at: Vector3 = w["pos"]
	var land := _land_at(at.x + 0.85, at.z + 0.35, id)
	box["rest"] = land
	box["vy"] = 0.0
	box["fall_delay"] = 0.0
	box["pos"] = land

func _carry_box_along(w: Dictionary) -> void:
	var id := str(w.get("box_id", ""))
	if id == "":
		return
	var box := get_delivery(id)
	if box.is_empty():
		w["box_id"] = ""
		return
	var at: Vector3 = w["pos"]
	box["pos"] = Vector3(at.x + 0.5, at.y + 0.9, at.z + 0.15)
	box["carried"] = true
	box["carrier"] = str(w["id"])

func _do_pickup(w: Dictionary) -> void:
	var task: Dictionary = w["task"]
	var qty := mini(int(task.get("qty", 1)), _carry_cap(w))
	var item := str(task["item"])
	var got := _take_base(str(task["src"]), "carry:" + str(w["id"]), item, qty)
	if got <= 0:
		w["phase"] = "idle"
		w["error"] = "missing ingredients" if str(task.get("next", "")) == "station" else ""
		return
	if str(task.get("next", "")) == "shelf":
		w["task"]["kind"] = "deposit"
		w["task"]["loc"] = str(task["dst"])
		w["dest"] = task["shelf_pos"]
		w["dest_area"] = str(task["shelf_area"])
		w["dest_floor"] = int(task["shelf_floor"])
		w["phase"] = "goto"
		w["path"] = []
	elif str(task.get("next", "")) == "station":
		w["task"]["kind"] = "deposit"
		w["task"]["loc"] = str(task["dst"])
		w["dest"] = task["station_pos"]
		w["dest_area"] = str(task["station_area"])
		w["dest_floor"] = int(task["station_floor"])
		w["phase"] = "goto"
		w["path"] = []
		w["task"]["after"] = "operate"
	else:
		w["phase"] = "idle"

func _try_haul(w: Dictionary) -> bool:
	for piece in pieces:
		if not piece.has("station"):
			continue
		var out := "out:" + str(piece["id"])
		if ledger.total(out) <= 0:
			continue
		var item := ""
		for k in ledger.locations[out].keys():
			item = str(k)
			break
		var dest := _best_storage(str(piece["area"]), item, 1)
		if dest.is_empty():
			continue
		w["phase"] = "goto"
		w["job"] = "haul"
		w["task"] = {"kind": "pickup", "src": out, "dst": "loc:" + str(dest["id"]), "item": _base(item), "qty": ledger.count(out, item), "next": "shelf", "shelf_pos": dest["pos"], "shelf_area": str(dest["area"]), "shelf_floor": int(dest["floor"])}
		# pickup uses base match; exact item is in the out loc. _take_base handles suffix.
		w["dest"] = piece["pos"]
		w["dest_area"] = str(piece["area"])
		w["dest_floor"] = int(piece["floor"])
		w["path"] = []
		return true
	return false

func _try_craft_task(w: Dictionary) -> bool:
	for piece in pieces:
		if not piece.has("station"):
			continue
		if str(w.get("station_id", "")) != "" and str(w["station_id"]) != str(piece["id"]):
			continue
		var recipe := _recipe_of(str(piece["station"].get("repeat", "")))
		if recipe.is_empty():
			continue
		var magical := bool(recipe.get("magical", false)) or bool(piece.get("magical", false))
		if not magical and str(w.get("station_id", "")) == "":
			continue
		if not _recipe_unlocked(recipe):
			continue
		if str(w.get("district", "")) != "" and str(piece.get("district", "")) != str(w["district"]):
			continue
		if _count_base(str(recipe["out"])) + _pending(str(recipe["out"])) >= int(piece["station"].get("cap", 8)) and _has_inputs(piece, recipe):
			continue
		if not _has_inputs(piece, recipe):
			var missing := _first_missing(piece, recipe)
			if missing != "":
				var src := _storage_with(missing)
				if not src.is_empty():
					w["station_id"] = str(piece["id"])
					w["job"] = "craft"
					w["phase"] = "goto"
					w["task"] = {
						"kind": "pickup",
						"src": "loc:" + str(src["id"]),
						"dst": "in:" + str(piece["id"]),
						"item": missing,
						"qty": int(recipe["in"][missing]),
						"next": "station",
						"station_pos": piece["pos"],
						"station_area": str(piece["area"]),
						"station_floor": int(piece["floor"]),
					}
					w["dest"] = src["pos"]
					w["dest_area"] = str(src["area"])
					w["dest_floor"] = int(src["floor"])
					w["path"] = []
					w["label"] = "supplying"
					return true
		w["station_id"] = str(piece["id"])
		w["job"] = "craft"
		w["phase"] = "goto"
		w["task"] = {"kind": "operate", "station_id": str(piece["id"])}
		w["dest"] = piece["pos"]
		w["dest_area"] = str(piece["area"])
		w["dest_floor"] = int(piece["floor"])
		w["path"] = []
		w["label"] = "crafting"
		return true
	return false

func _try_research_task(w: Dictionary) -> bool:
	if research_active.is_empty():
		if research_queue.is_empty():
			return false
		var node: Dictionary = content["research"][str(research_queue[0])]
		var ready := true
		for req in node.get("requires", []):
			if not research_done.has(str(req)):
				ready = false
		if not ready or not _can_pay_research(node):
			return false
	var desk := _first_kind("research_desk")
	w["job"] = "research"
	w["phase"] = "goto"
	w["task"] = {"kind": "research"}
	w["label"] = "researching"
	if desk.is_empty():
		w["dest"] = meadow_gate
		w["dest_area"] = "meadow"
	else:
		w["dest"] = desk["pos"]
		w["dest_area"] = str(desk["area"])
	w["dest_floor"] = 0
	w["path"] = []
	return true

func _shop_post() -> Vector3:
	# Customers stand on the register's near side. The clerk stands on the far side of the counter.
	var counter := _first_kind("counter")
	if not counter.is_empty():
		var yaw := float(counter["rot"]) * PI * 0.5
		var depth := float(counter["d"])
		if int(counter["rot"]) % 2 == 1:
			depth = float(counter["w"])
		# Stand a full open cell past the counter so the clerk is behind it, not inside it.
		var reach := depth * 0.5 + 1.15
		var local_z := -reach
		var back := Vector3(local_z * sin(yaw), 0, local_z * cos(yaw))
		return (counter["pos"] as Vector3) + back
	var reg := _first_kind("register")
	if reg.is_empty():
		return Vector3(2.0, 0, -3.1)
	return (reg["pos"] as Vector3) + Vector3(0, 0, -2.1)

# Which waiting spot is this spirit's: the lowest one nobody else is using.
# Spot 0 is the counter itself.
func _free_post(w: Dictionary) -> int:
	var taken := {}
	for other in workers:
		if str(other["id"]) == str(w["id"]) or bool(other["suspended"]) or not other.has("post"):
			continue
		if str(other["phase"]) == "mind" or str(other.get("task", {}).get("kind", "")) == "mind":
			taken[int(other["post"])] = true
	var n := 0
	while taken.has(n):
		n += 1
	w["post"] = n
	return n

const POST_GAP := 2.2
const SWITCH_CLEAR := 2.6
var _post_cache: Array = []
var _post_cache_t := -1.0

func _post_spot(n: int) -> Vector3:
	if n <= 0:
		return _shop_post()
	# Shelves can move, so the spots are worked out again now and then.
	if _post_cache_t < 0.0 or absf(sim_time - _post_cache_t) > 5.0:
		_post_cache_t = sim_time
		_post_cache = _find_posts()
	if _post_cache.is_empty():
		return _shop_post()
	return _post_cache[(n - 1) % _post_cache.size()]

# Open floor for spirits with nothing to do: near the counter first, never in
# reach of the light switch, in front of a door or on top of each other.
func _find_posts() -> Array:
	var nav := nav_for("shop")
	var home := _shop_post()
	var cells: Array = []
	for x in range(-6, 8):
		for z in range(-4, 7):
			if nav.is_blocked(x, z, 0):
				continue
			var at := Vector3(x, 0, z)
			if at.distance_to(switch_pos) < SWITCH_CLEAR or at.distance_to(home) < POST_GAP:
				continue
			# The way in from both doors stays clear.
			if absf(at.x) < 1.6:
				continue
			var crowded := false
			# Customers line up on their side of the counter.
			for i in 4:
				if at.distance_to(_line_spot(i)) < 1.4:
					crowded = true
			for piece in pieces:
				if str(piece.get("area", "")) != "shop":
					continue
				var kind := str(piece.get("kind", ""))
				if piece.has("display") or piece.has("storage") or kind in ["register", "deposit", "door", "impossible_door", "fireplace"]:
					if at.distance_to(piece["pos"]) < 1.7:
						crowded = true
						break
			if not crowded:
				cells.append(at)
	cells.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(home) < b.distance_squared_to(home))
	var out: Array = []
	for at in cells:
		var room := true
		for other in out:
			if (other as Vector3).distance_to(at) < POST_GAP:
				room = false
				break
		if room:
			out.append(at)
	return out

func _mind_counter(w: Dictionary) -> bool:
	var jobs: Array = spirits[str(w["spirit_id"])]["jobs"]
	if not jobs.has("shopkeep") and not jobs.has("assist"):
		return false
	# One spirit stands at the counter; the rest wait their turn on spots of
	# their own around the shop.
	var spot := _post_spot(_free_post(w))
	if str(w["phase"]) == "mind" and (w["pos"] as Vector3).distance_to(spot) < 0.9:
		w["label"] = "helping"
		w["job"] = "shopkeep"
		return true
	w["job"] = "shopkeep"
	w["phase"] = "goto"
	w["task"] = {"kind": "mind"}
	w["dest"] = spot
	w["dest_area"] = "shop"
	w["dest_floor"] = 0
	w["path"] = []
	w["label"] = "helping"
	return true

func _try_shop_task(w: Dictionary) -> bool:
	# One spirit takes the money. The others stay where they are, so the
	# counter never fills up with helpers.
	for other in workers:
		if str(other["id"]) != str(w["id"]) and not bool(other["suspended"]) and str(other.get("task", {}).get("kind", "")) == "shop":
			return false
	for c in customers:
		if str(c["phase"]) == "checkout":
			var reg := _first_kind("register")
			if reg.is_empty():
				return false
			w["job"] = "shopkeep"
			w["phase"] = "goto"
			w["task"] = {"kind": "shop"}
			w["dest"] = _shop_post()
			w["dest_area"] = "shop"
			w["dest_floor"] = int(reg["floor"])
			w["path"] = []
			return true
	return false

# A place to stand and use the chest, on an open cell just outside the body.
func chest_spot(piece: Dictionary) -> Vector3:
	var center: Vector3 = piece["pos"]
	var yaw := float(piece.get("rot", 0)) * PI * 0.5
	var basis := Basis(Vector3.UP, yaw)
	var hw := float(piece.get("w", 1.6)) * 0.5
	var hd := float(piece.get("d", 1.2)) * 0.5
	var nav := nav_for(str(piece.get("area", "shop")))
	var floor := int(piece.get("floor", 0))
	var reach := 0.9
	var pads: Array = [
		Vector3(0, 0, hd + reach),
		Vector3(0, 0, -(hd + reach)),
		Vector3(hw + reach, 0, 0),
		Vector3(-(hw + reach), 0, 0),
	]
	for local in pads:
		var at: Vector3 = center + basis * (local as Vector3)
		if nav.is_blocked(int(round(at.x)), int(round(at.z)), floor):
			continue
		if _chest_local_inside(piece, at, 0.2):
			continue
		return at
	return center + basis * Vector3(0, 0, hd + reach)

func _storage_hit(area: String, pos: Vector3, margin: float) -> Dictionary:
	for piece in pieces:
		if str(piece.get("area", "")) != area or not piece.has("storage"):
			continue
		if _chest_local_inside(piece, pos, margin):
			return piece
	return {}

func _chest_local_inside(piece: Dictionary, pos: Vector3, margin: float) -> bool:
	var yaw := float(piece.get("rot", 0)) * PI * 0.5
	var local: Vector3 = Basis(Vector3.UP, -yaw) * (pos - (piece["pos"] as Vector3))
	return absf(local.x) < float(piece.get("w", 1.6)) * 0.5 + margin and absf(local.z) < float(piece.get("d", 1.2)) * 0.5 + margin

func _push_out_of_chest(w: Dictionary) -> void:
	var hit := _storage_hit(str(w.get("area", "")), w["pos"], 0.0)
	if hit.is_empty():
		return
	w["pos"] = chest_spot(hit)
	w["path"] = []

func _slide_off_chests(area: String, from: Vector3, to: Vector3) -> Vector3:
	if _storage_hit(area, to, 0.08).is_empty():
		return to
	var along_x := Vector3(to.x, from.y, from.z)
	if along_x.distance_to(from) > 0.001 and _storage_hit(area, along_x, 0.08).is_empty():
		return along_x
	var along_z := Vector3(from.x, from.y, to.z)
	if along_z.distance_to(from) > 0.001 and _storage_hit(area, along_z, 0.08).is_empty():
		return along_z
	return from

func _point_in_display(piece: Dictionary, pos: Vector3, margin: float) -> bool:
	return _segment_in_display(piece, pos, pos, margin)

func _display_holding(area: String, pos: Vector3, margin: float) -> Dictionary:
	for piece in pieces:
		if str(piece.get("area", "")) != area or not piece.has("display"):
			continue
		if _point_in_display(piece, pos, margin):
			return piece
	return {}

func _segment_hits_display(area: String, a: Vector3, b: Vector3, margin: float) -> bool:
	for piece in pieces:
		if str(piece.get("area", "")) != area or not piece.has("display"):
			continue
		if _segment_in_display(piece, a, b, margin):
			return true
	return false

func _segment_in_display(piece: Dictionary, a: Vector3, b: Vector3, margin: float) -> bool:
	var yaw := float(piece.get("rot", 0)) * PI * 0.5
	var origin: Vector3 = piece["pos"]
	var la: Vector3 = Basis(Vector3.UP, -yaw) * (a - origin)
	var lb: Vector3 = Basis(Vector3.UP, -yaw) * (b - origin)
	var hx := float(piece.get("w", 1.0)) * 0.5 + margin
	var hz := float(piece.get("d", 0.5)) * 0.5 + margin
	return _seg_hits_box(la.x, la.z, lb.x, lb.z, hx, hz)

func _seg_hits_box(x0: float, z0: float, x1: float, z1: float, hx: float, hz: float) -> bool:
	var dx := x1 - x0
	var dz := z1 - z0
	var t0 := 0.0
	var t1 := 1.0
	var ps: Array = [-dx, dx, -dz, dz]
	var qs: Array = [x0 + hx, hx - x0, z0 + hz, hz - z0]
	for i in 4:
		var p: float = ps[i]
		var q: float = qs[i]
		if absf(p) < 0.0000001:
			if q < 0.0:
				return false
		else:
			var t := q / p
			if p < 0.0:
				if t > t1:
					return false
				if t > t0:
					t0 = t
			else:
				if t < t0:
					return false
				if t < t1:
					t1 = t
	return t0 <= t1

func _push_out_of_shelf(w: Dictionary) -> void:
	var hit := _display_holding(str(w.get("area", "")), w["pos"], 0.0)
	if hit.is_empty():
		return
	w["pos"] = shop_front(hit)
	w["path"] = []

func _slide_off_displays(area: String, from: Vector3, to: Vector3) -> Vector3:
	if not _segment_hits_display(area, from, to, 0.0):
		return to
	var along_x := Vector3(to.x, from.y, from.z)
	if along_x.distance_to(from) > 0.001 and not _segment_hits_display(area, from, along_x, 0.0):
		return along_x
	var along_z := Vector3(from.x, from.y, to.z)
	if along_z.distance_to(from) > 0.001 and not _segment_hits_display(area, from, along_z, 0.0):
		return along_z
	return from

func _move_toward(w: Dictionary, dest: Vector3, floor: int, dt: float) -> bool:
	var from_pos: Vector3 = w["pos"]
	var arrived := _move_along(w, dest, floor, dt)
	var walked := from_pos.distance_to(w["pos"])
	if walked > 0.001 and walked < 4.0:
		_grant_walk_xp(w, walked)
	return arrived

const WALK_XP_PER_METER := 4.0

func _grant_walk_xp(w: Dictionary, meters: float) -> void:
	var bank := float(w.get("walk_bank", 0.0)) + meters * WALK_XP_PER_METER
	var whole := int(bank)
	w["walk_bank"] = bank - float(whole)
	if whole > 0:
		add_skill_xp(w, "speed", whole)

func _move_along(w: Dictionary, dest: Vector3, floor: int, dt: float) -> bool:
	var area := str(w.get("area", ""))
	var inside := _storage_hit(area, dest, -0.02)
	if not inside.is_empty():
		dest = chest_spot(inside)
		w["dest"] = dest
	var rack := _display_holding(area, dest, 0.0)
	if not rack.is_empty():
		dest = shop_front(rack)
		w["dest"] = dest
	var same := int(w["floor"]) == floor and str(w["area"]) == str(w["dest_area"])
	var clear := not _segment_hits_display(area, w["pos"], dest, 0.0)
	if w["pos"].distance_to(dest) < 1.15 and same and clear:
		w["pos"] = dest
		w["floor"] = floor
		_push_out_of_chest(w)
		_push_out_of_shelf(w)
		return true
	var path: Array = w["path"]
	if path.is_empty():
		var nav := nav_for(str(w["area"]))
		var found: Dictionary = nav.find_path(w["pos"], dest, int(w["floor"]), floor)
		if not bool(found["ok"]):
			w["retries"] = int(w["retries"]) + 1
			w["error"] = "blocked route"
			if int(w["retries"]) >= 3:
				_stick(w, "blocked route")
			else:
				w["path"] = []
			return false
		w["path"] = found["path"]
		w["path_i"] = 0
		path = w["path"]
	if path.is_empty():
		return false
	var idx := int(w["path_i"])
	if idx >= path.size():
		w["path"] = []
		return true
	var target: Vector3 = path[idx]
	var delta: Vector3 = target - (w["pos"] as Vector3)
	delta.y = 0
	var step := _move_speed(w) * dt
	var next := w["pos"] as Vector3
	if delta.length() <= step + 0.001:
		next = Vector3(target.x, w["pos"].y, target.z)
		w["path_i"] = idx + 1
	else:
		next = (w["pos"] as Vector3) + delta.normalized() * step
	var stepped := _slide_off_chests(area, w["pos"], next)
	w["pos"] = _slide_off_displays(area, w["pos"], stepped)
	if w["pos"].distance_to(w["last_pos"]) > 0.2:
		w["last_pos"] = w["pos"]
		w["progress_t"] = 0.0
	else:
		w["progress_t"] = float(w["progress_t"]) + dt
		if float(w["progress_t"]) > 5.0:
			w["retries"] = int(w["retries"]) + 1
			w["path"] = []
			w["progress_t"] = 0.0
			if int(w["retries"]) >= 4:
				_stick(w, "no progress")
	return false

func _portal_seconds() -> float:
	if perks.has("perk:fast_portal"):
		return float(content["economy"]["fast_portal_seconds"])
	return float(content["economy"]["portal_seconds"])

func _local_gate(area: String) -> Vector3:
	if area == "shop":
		return shop_gate
	return meadow_gate

func _arrival(area: String) -> Vector3:
	if area == "shop":
		return shop_gate
	if area == "meadow":
		return meadow_gate
	return Vector3.ZERO

func _begin_portal(w: Dictionary) -> void:
	var task: Dictionary = w["task"]
	if not task.has("final_area"):
		task["final_area"] = str(w["dest_area"])
		task["final_dest"] = w["dest"]
		task["final_floor"] = int(w["dest_floor"])
		w["task"] = task
	w["phase"] = "to_gate"
	w["dest"] = _local_gate(str(w["area"]))
	w["dest_area"] = str(w["area"])
	w["dest_floor"] = int(w["floor"])
	w["path"] = []

func _stick(w: Dictionary, reason: String) -> void:
	_release_worker(w)
	w["phase"] = "stuck"
	w["error"] = reason
	w["stuck_t"] = 0.0
	w["label"] = "stuck"
	w["path"] = []

func _release_worker(w: Dictionary) -> void:
	var task: Dictionary = w.get("task", {})
	if task.has("node_id"):
		var node := _find_node(str(task["node_id"]))
		if not node.is_empty() and str(node.get("reserved_by", "")) == str(w["id"]):
			node["reserved_by"] = ""
	if task.has("plant_id"):
		var plant := get_plant(str(task["plant_id"]))
		if not plant.is_empty() and str(plant.get("reserved_by", "")) == str(w["id"]):
			plant["reserved_by"] = ""
	_release_box(w)

func _clear_stuck() -> void:
	for w in workers:
		if str(w["phase"]) == "stuck":
			w["phase"] = "idle"
			w["retries"] = 0
			w["error"] = ""
			w["path"] = []

func _sigil_ok(w: Dictionary, sigil: Dictionary) -> bool:
	if str(w.get("sigil_id", "")) != "" and str(w["sigil_id"]) != str(sigil["id"]):
		return false
	if str(w.get("district", "")) != "":
		var piece := get_piece(str(sigil.get("piece_id", "")))
		if piece.is_empty() or str(piece.get("district", "")) != str(w["district"]):
			return false
	return true

func set_worker_district(worker_id: String, district: String) -> void:
	var w := get_worker(worker_id)
	if w.is_empty():
		return
	w["district"] = district
	w["phase"] = "idle"
	w["task"] = {}

func set_piece_district(piece_id: String, district: String) -> void:
	var piece := get_piece(piece_id)
	if piece.is_empty():
		return
	piece["district"] = district

func set_rule(rule_id: String, kind: String, item: String, qty: int) -> void:
	for rule in rules:
		if str(rule.get("id", "")) == rule_id:
			rule["kind"] = kind
			rule["item"] = item
			rule["qty"] = qty
			return
	rules.append({"id": rule_id, "kind": kind, "item": item, "qty": qty})

func _operate_finished(w: Dictionary) -> bool:
	var task: Dictionary = w.get("task", {})
	var kind := str(task.get("kind", ""))
	if _higher_priority_waiting(w):
		return true
	if kind == "shop":
		for c in customers:
			if str(c["phase"]) == "checkout":
				return false
		return true
	if kind == "research":
		return research_active.is_empty() and research_queue.is_empty()
	if kind == "operate":
		var piece := get_piece(str(task.get("station_id", "")))
		if piece.is_empty() or not piece.has("station"):
			return true
		var paused := str(piece["station"].get("paused", ""))
		if paused in ["at target", "recipe locked"]:
			return true
	return false

func _higher_priority_waiting(w: Dictionary) -> bool:
	var current := str(w.get("job", ""))
	var prios: Array = w["priorities"]
	var current_i := prios.find(current)
	if current_i < 0:
		current_i = prios.size()
	for i in range(current_i):
		if str(prios[i]) == "restock" and _restock_waiting():
			return true
	return false

func _restock_waiting() -> bool:
	for piece in pieces:
		if not piece.has("display"):
			continue
		var want := str(piece["display"].get("item", ""))
		var target := int(piece["display"].get("target", 0))
		if want == "" or target <= 0:
			continue
		if _count_at("loc:" + str(piece["id"]), want) >= target:
			continue
		if not _storage_with(want).is_empty():
			return true
	return false

func _maintain_met(item: String) -> bool:
	for rule in rules:
		if str(rule.get("kind", "")) == "maintain" and str(rule.get("item", "")) == item:
			if _count_base(item) >= int(rule["qty"]):
				return true
	return false

func _travel_dist(w: Dictionary, pos: Vector3) -> float:
	return 0.0

# --- kitchen and cooking ---------------------------------------------------

const STREET_LANTERNS := [Vector3(-3.8, 0, -7.4), Vector3(3.8, 0, -7.4)]
const STREET_SIGN := Vector3(2.4, 0, -6.45)
const REGISTER_ON_COUNTER_H := 0.45

func _perch_registers() -> void:
	# A register whose footprint sits over a counter is drawn on the counter top.
	for reg in pieces:
		if str(reg["kind"]) != "register" or str(reg["area"]) != "shop":
			continue
		var at: Vector3 = reg["pos"]
		reg.erase("perch")
		reg["h"] = float(content["pieces"]["register"]["h"])
		for counter in pieces:
			if str(counter["kind"]) != "counter" or str(counter["area"]) != str(reg["area"]):
				continue
			var c: Vector3 = counter["pos"]
			var half := Vector2(float(counter["w"]), float(counter["d"])) * 0.5
			if int(counter["rot"]) % 2 == 1:
				half = Vector2(half.y, half.x)
			if absf(at.x - c.x) <= half.x and absf(at.z - c.z) <= half.y:
				reg["perch"] = float(counter["h"])
				reg["h"] = REGISTER_ON_COUNTER_H
				break

func _tidy_storefront() -> void:
	# Shops from older builds kept the sign and lantern posts indoors and the register on the floor.
	var lanterns: Array = STREET_LANTERNS.duplicate()
	for piece in pieces.duplicate():
		if str(piece["area"]) != "shop":
			continue
		var at: Vector3 = piece["pos"]
		match str(piece["kind"]):
			"register":
				if at.distance_to(Vector3(2, 0, -1)) < 0.05:
					piece["pos"] = Vector3(2, 0, -2)
			"sign":
				if at.distance_to(Vector3(0, 0, -4.2)) < 0.05:
					piece["pos"] = STREET_SIGN
			"light":
				if at.distance_to(Vector3(10.5, 0, 6.8)) < 0.05:
					_remove_piece(piece)
				elif (at.distance_to(Vector3(-2, 0, -1)) < 0.05 or at.distance_to(Vector3(3, 0, 3)) < 0.05) and not lanterns.is_empty():
					piece["pos"] = lanterns.pop_front()
	_perch_registers()

const KITCHEN_MIN := Vector2(8.0, 0.0)
const KITCHEN_MAX := Vector2(16.0, 8.0)
# The workshop is the street side of the kitchen wing: same east wall, south to the sidewalk.
const CRAFT_MIN := Vector2(8.0, -6.0)
const CRAFT_MAX := Vector2(16.0, 0.0)
# Food and medicine stay on the stove. Everything else the shop sells is made at the crafting table.
const COOKED_GOODS: Array = ["healing_potion", "marsh_salve", "bramble_pie", "forest_stew", "pumpkin_bread"]
const CRAFTED_GOODS: Array = ["torch", "lucky_horseshoe", "wooden_charm", "orchard_basket", "lantern", "blossom_wreath", "willow_bow", "reed_flute", "spirit_staff", "spirit_totem", "iron_blade", "river_charm", "starglass_incense"]

func _build_kitchen() -> void:
	kitchen_built = true
	for piece in pieces.duplicate():
		if str(piece["area"]) != "shop" or str(piece["kind"]) != "wall":
			continue
		var at: Vector3 = piece["pos"]
		if absf(at.x - 8.0) < 0.2 and at.z > 1.5 and at.z < 6.5:
			_remove_piece(piece)
	for x in [9, 11, 13, 15]:
		for z in [1, 3, 5, 7]:
			var tile := _spawn("floor", "shop", Vector3(x, 0, z), 0, 0, true)
			tile["skin"] = "roadStone"
	for x in [9, 11, 13, 15]:
		_spawn("wall", "shop", Vector3(x, 0, 8), 0, 0, true)
		_spawn("wall", "shop", Vector3(x, 0, 0), 0, 0, true)
	for z in [1, 3, 5, 7]:
		_spawn("wall", "shop", Vector3(16, 0, z), 1, 0, true)
	_spawn("wall", "shop", Vector3(8, 0, 4.5), 1, 0, true)
	_spawn("wall", "shop", Vector3(8, 0, 6.5), 1, 0, true)
	var stove := _spawn("stove", "shop", Vector3(12, 0, 7.2), 0, 0, true)
	stove["name"] = "Stove"
	var prep := _spawn("counter", "shop", Vector3(15.2, 0, 4.5), 1, 0, true)
	prep["name"] = "Prep counter"
	_ensure_prep()

# --- prep counter ------------------------------------------------------------

func _ensure_prep() -> void:
	var found := false
	for piece in pieces:
		if piece.has("prep"):
			ledger.set_capacity("loc:" + str(piece["id"]), PREP_CAP)
			found = true
	if found:
		return
	for piece in pieces:
		if str(piece.get("area", "")) == "shop" and str(piece.get("kind", "")) == "counter" and str(piece.get("name", "")) == "Prep counter":
			piece["prep"] = {"capacity": PREP_CAP}
			ledger.set_capacity("loc:" + str(piece["id"]), PREP_CAP)
			return

func prep_table() -> Dictionary:
	for piece in pieces:
		if piece.has("prep") and str(piece.get("area", "")) == "shop":
			return piece
	return {}

func prep_loc(piece: Dictionary) -> String:
	return "loc:" + str(piece["id"])

func prep_spot(piece: Dictionary) -> Vector3:
	var yaw := float(piece.get("rot", 0)) * PI * 0.5
	return (piece["pos"] as Vector3) + Basis(Vector3.UP, yaw) * Vector3(0, 0, -(float(piece["d"]) * 0.5 + 0.55))

func prep_top(piece: Dictionary) -> float:
	return float(piece["h"])

# The cook stacks finished boxes on the floor in the corner beside the kitchen
# doorway, out of the way of anyone walking through it.
func pack_spot() -> Vector3:
	var x := KITCHEN_MIN.x + 0.55
	var z := KITCHEN_MIN.y + 0.55
	return Vector3(x, _surface_y(x, z), z)

func pack_stand() -> Vector3:
	return Vector3(KITCHEN_MIN.x + 1.3, 0, KITCHEN_MIN.y + 1.35)

func _at_pack(at: Vector3) -> bool:
	var spot := pack_spot()
	return absf(at.x - spot.x) < 0.25 and absf(at.z - spot.z) < 0.25

func _prep_under(x: float, z: float) -> Dictionary:
	for piece in pieces:
		if not piece.has("prep"):
			continue
		var yaw := float(piece.get("rot", 0)) * PI * 0.5
		var local := Basis(Vector3.UP, -yaw) * (Vector3(x, 0, z) - (piece["pos"] as Vector3))
		if absf(local.x) <= float(piece["w"]) * 0.5 and absf(local.z) <= float(piece["d"]) * 0.5:
			return piece
	return {}

func pack_boxes() -> Array:
	var out: Array = []
	for box in deliveries:
		if bool(box.get("carried", false)) or not box.has("rest") or str(box.get("kind", "")) != "stock":
			continue
		if _at_pack(box["rest"]):
			out.append(box)
	out.sort_custom(func(a, b): return float((a["rest"] as Vector3).y) < float((b["rest"] as Vector3).y))
	return out

func pack_box_count(item: String) -> int:
	var n := 0
	for box in pack_boxes():
		if str(box.get("item", "")) == item:
			n += int(box.get("qty", 0))
	return n

func is_cooked(item: String) -> bool:
	return COOKED_GOODS.has(item)

func is_crafted(item: String) -> bool:
	return CRAFTED_GOODS.has(item)

# What the cook has made and put by: the chest plus the boxes by the kitchen door.
func cook_stock(product: String) -> int:
	return chest_count(product) + pack_box_count(product)

func _hauler_present() -> bool:
	for w in workers:
		if str(w.get("role", "")) == "haul" and not bool(w.get("suspended", false)):
			return true
	return false

func _prep_inbound(loc: String, item: String) -> int:
	var n := 0
	for w in workers:
		var task: Dictionary = w.get("task", {})
		var kind := str(task.get("kind", ""))
		if kind == "pickup" and str(task.get("dst", "")) == loc and str(task.get("item", "")) == item:
			n += int(task.get("qty", 0))
		elif kind == "deposit" and str(task.get("loc", "")) == loc:
			n += ledger.count("carry:" + str(w["id"]), item)
	return n

func _prep_inbound_total(loc: String) -> int:
	var n := 0
	for w in workers:
		var task: Dictionary = w.get("task", {})
		var kind := str(task.get("kind", ""))
		if kind == "pickup" and str(task.get("dst", "")) == loc:
			n += int(task.get("qty", 0))
		elif kind == "deposit" and str(task.get("loc", "")) == loc:
			n += ledger.total("carry:" + str(w["id"]))
	return n

# A hauler keeps a few batches of each cook's recipe on the prep counter.
func _try_prep_supply(w: Dictionary) -> bool:
	if str(w.get("role", "")) != "haul":
		return false
	var prep := prep_table()
	if prep.is_empty():
		return false
	var loc := prep_loc(prep)
	var room := ledger.free_space(loc) - _prep_inbound_total(loc)
	if room <= 0:
		return false
	for stove in stoves():
		if stove_cook(str(stove["id"])).is_empty():
			continue
		var product := str(stove["stove"].get("recipe", ""))
		if not cook_ready(product):
			continue
		var gap := int(stove["stove"].get("keep", COOK_KEEP)) - cook_stock(product)
		if gap <= 0:
			continue
		var want := mini(PREP_BATCHES, gap)
		var need := product_ingredients(product)
		var best_item := ""
		var best_short := 0
		var best_src: Dictionary = {}
		for key in need.keys():
			var item := str(key)
			var short := want * int(need[key]) - ledger.count(loc, item) - _prep_inbound(loc, item)
			if short <= best_short:
				continue
			var src := _shop_chest_for(item, false)
			if src.is_empty():
				continue
			best_item = item
			best_short = short
			best_src = src
		if best_item == "":
			continue
		var qty := mini(mini(best_short, _carry_cap(w)), mini(room, ledger.count("loc:" + str(best_src["id"]), best_item)))
		if qty <= 0:
			continue
		w["job"] = "haul"
		w["phase"] = "goto"
		w["task"] = {"kind": "pickup", "src": "loc:" + str(best_src["id"]), "dst": loc, "item": best_item, "qty": qty, "next": "shelf", "shelf_pos": prep_spot(prep), "shelf_area": str(prep["area"]), "shelf_floor": int(prep["floor"])}
		w["dest"] = best_src["pos"]
		w["dest_area"] = str(best_src["area"])
		w["dest_floor"] = int(best_src["floor"])
		w["path"] = []
		w["error"] = ""
		w["label"] = "bringing ingredients to the prep counter"
		return true
	return false

func _prep_pick(prep: Dictionary, stove: Dictionary) -> String:
	var loc := prep_loc(prep)
	var keep := int(stove["stove"].get("keep", COOK_KEEP))
	var order: Array = [str(stove["stove"].get("recipe", ""))]
	order.append_array(cook_recipes())
	for key in order:
		var product := str(key)
		if not cook_ready(product) or _cook_batches(loc, product) < 1:
			continue
		if cook_stock(product) >= keep:
			continue
		return product
	return ""

func _pack_can_take(carry: String) -> bool:
	var boxes := pack_boxes()
	for key in ledger.locations.get(carry, {}).keys():
		var item := str(key)
		if not is_cooked(item):
			continue
		if boxes.size() < PACK_STACK:
			return true
		for box in boxes:
			if str(box.get("item", "")) == item and int(box.get("qty", 0)) < int(box.get("max", BOX_LIMIT)):
				return true
	return false

func _counter_can_take(prep: Dictionary, carry: String) -> bool:
	for key in ledger.locations.get(carry, {}).keys():
		if not is_cooked(str(key)) and ledger.free_space(prep_loc(prep)) > 0:
			return true
	return false

func _go_prep(w: Dictionary, prep: Dictionary, task: Dictionary, label: String) -> void:
	w["phase"] = "goto"
	w["task"] = task
	w["dest"] = prep_spot(prep)
	w["dest_area"] = str(prep["area"])
	w["dest_floor"] = int(prep["floor"])
	w["path"] = []
	w["label"] = label

func _arrive_fetch_prep(w: Dictionary) -> void:
	var task: Dictionary = w["task"]
	var prep := get_piece(str(task.get("prep_id", "")))
	var product := str(task.get("item", ""))
	w["phase"] = "idle"
	w["task"] = {}
	if prep.is_empty() or not w.has("cook"):
		return
	var loc := prep_loc(prep)
	var carry := "carry:" + str(w["id"])
	var need := product_ingredients(product)
	var per := 0
	for item in need.keys():
		per += int(need[item])
	var batches := mini(_cook_batches(loc, product), _carry_cap(w) / maxi(1, per))
	var stove := get_piece(str(w["cook"].get("stove_id", "")))
	if not stove.is_empty():
		batches = mini(batches, maxi(1, int(stove["stove"].get("keep", COOK_KEEP)) - cook_stock(product)))
	for _b in batches:
		for item in need.keys():
			ledger.transfer(loc, carry, str(item), int(need[item]))
	if batches > 0:
		w["cook"]["making"] = product

# At the box stack each finished good goes into an open box of the same kind;
# with none open, a new box starts on top. At the counter leftover ingredients go back.
func _arrive_pack(w: Dictionary) -> void:
	var task: Dictionary = w["task"]
	var prep := get_piece(str(task.get("prep_id", "")))
	var at_counter := str(task.get("at", "boxes")) == "counter"
	w["phase"] = "idle"
	w["task"] = {}
	var carry := "carry:" + str(w["id"])
	var packed := 0
	var bag: Dictionary = ledger.locations.get(carry, {}).duplicate()
	for key in bag.keys():
		var item := str(key)
		if at_counter:
			if not is_cooked(item) and not prep.is_empty():
				ledger.transfer(carry, prep_loc(prep), item, int(bag[key]))
			continue
		if not is_cooked(item):
			continue
		while ledger.count(carry, item) > 0:
			var box := _open_pack_box(item)
			if box.is_empty():
				box = _start_pack_box(item)
				if box.is_empty():
					break
			var n := mini(ledger.count(carry, item), int(box.get("max", BOX_LIMIT)) - int(box.get("qty", 0)))
			if n <= 0 or not ledger.remove(carry, item, n):
				break
			box["qty"] = int(box.get("qty", 0)) + n
			packed += n
	if packed > 0:
		w["label"] = "packing boxes"

# Saves from when the cook stacked boxes on the prep counter move them to the doorway corner.
func _move_counter_boxes() -> void:
	for box in deliveries:
		if bool(box.get("carried", false)) or not box.has("rest") or str(box.get("kind", "")) != "stock":
			continue
		var rest: Vector3 = box["rest"]
		if _prep_under(rest.x, rest.z).is_empty():
			continue
		var level := pack_boxes().size()
		if level >= PACK_STACK:
			return
		var spot := pack_spot()
		box["rest"] = Vector3(spot.x, spot.y + float(level) * CARTON_H, spot.z)
		box["pos"] = box["rest"]

func _open_pack_box(item: String) -> Dictionary:
	for box in pack_boxes():
		if str(box.get("item", "")) == item and int(box.get("qty", 0)) < int(box.get("max", BOX_LIMIT)):
			return box
	return {}

func _start_pack_box(item: String) -> Dictionary:
	var level := pack_boxes().size()
	if level >= PACK_STACK:
		return {}
	var spot := pack_spot()
	var rest := Vector3(spot.x, spot.y + float(level) * CARTON_H, spot.z)
	var box := _stock_box_from(item, 0, rest + Vector3(0, 0.3, 0))
	box["rest"] = rest
	box["vy"] = 0.0
	box["fall_delay"] = 0.0
	box["reserved_by"] = ""
	box["carrier"] = ""
	deliveries.append(box)
	return box

func _box_reach(w: Dictionary, box: Dictionary) -> Vector3:
	var at: Vector3 = box["rest"] if box.has("rest") else box["pos"]
	if _at_pack(at):
		return pack_stand()
	if _at_craft_pack(at):
		return craft_pack_stand()
	var prep := _prep_under(at.x, at.z)
	if not prep.is_empty():
		return prep_spot(prep)
	var bench := _bench_under(at.x, at.z)
	if not bench.is_empty():
		return bench_spot(bench)
	return Vector3(at.x, (w["pos"] as Vector3).y, at.z)

func shelf_takes(item: String) -> bool:
	for piece in pieces:
		if not piece.has("display"):
			continue
		var display: Dictionary = piece["display"]
		if str(display.get("item", "")) == item and int(display.get("target", 0)) > 0:
			return true
		for board in display.get("boards", []):
			if str(board.get("item", "")) == item and not bool(board.get("held", false)):
				return true
	return false

func in_kitchen(pos: Vector3) -> bool:
	return pos.x > KITCHEN_MIN.x + 0.2 and pos.x < KITCHEN_MAX.x and pos.z > KITCHEN_MIN.y and pos.z < KITCHEN_MAX.y

func stoves() -> Array:
	var out: Array = []
	for piece in pieces:
		if piece.has("stove"):
			out.append(piece)
	return out

func cook_recipes() -> Array:
	var out: Array = []
	for key in COOKED_GOODS:
		if cook_ready(str(key)):
			out.append(str(key))
	return out

func cook_ready(product: String) -> bool:
	return is_cooked(product) and bool(content.get("cooking", {}).get(product, {}).get("ready", false)) and not product_ingredients(product).is_empty() and goods_unlocked(product)

func stove_cook(stove_id: String) -> Dictionary:
	for w in workers:
		if str(w.get("role", "")) == "cook" and str(w.get("cook", {}).get("stove_id", "")) == stove_id:
			return w
	return {}

func stove_busy(stove_id: String) -> bool:
	var w := stove_cook(stove_id)
	return not w.is_empty() and str(w["phase"]) == "cook"

func set_stove_recipe(stove_id: String, product: String, keep: int = -1) -> Dictionary:
	var stove := get_piece(stove_id)
	if stove.is_empty() or not stove.has("stove"):
		return {"ok": false, "error": "That is not a stove."}
	if not cook_ready(product):
		return {"ok": false, "error": "That recipe is not ready yet."}
	stove["stove"]["recipe"] = product
	if keep > 0:
		stove["stove"]["keep"] = clampi(keep, 1, 96)
	return {"ok": true, "error": ""}

func assign_cook(worker_id: String, stove_id: String) -> Dictionary:
	var w := get_worker(worker_id)
	var stove := get_piece(stove_id)
	if w.is_empty():
		return {"ok": false, "error": "That spirit is not here."}
	if stove.is_empty() or not stove.has("stove"):
		return {"ok": false, "error": "That is not a stove."}
	if bool(w["suspended"]):
		return {"ok": false, "error": "%s is away on an expedition." % w["name"]}
	var current := stove_cook(stove_id)
	if not current.is_empty() and str(current["id"]) == worker_id:
		return {"ok": true, "error": ""}
	if not current.is_empty():
		dismiss_cook(str(current["id"]))
	if str(w.get("role", "")) == "cook":
		dismiss_cook(worker_id)
	if str(w.get("role", "")) == "maker":
		dismiss_maker(worker_id)
	var prev: Dictionary = w.get("forage_prev", {}) if str(w.get("role", "")) == "forage" else {"role": str(w.get("role", "")), "job": str(w["job"]), "priorities": (w["priorities"] as Array).duplicate()}
	_release_worker(w)
	w.erase("forage")
	w.erase("forage_prev")
	w["cook_prev"] = prev
	w["cook"] = {"stove_id": stove_id, "made": 0}
	w["role"] = "cook"
	w["job"] = "cook"
	w["phase"] = "idle"
	w["task"] = {}
	w["path"] = []
	w["error"] = ""
	_post("%s is cooking in the kitchen now." % w["name"])
	return {"ok": true, "error": ""}

func dismiss_cook(worker_id: String) -> Dictionary:
	var w := get_worker(worker_id)
	if w.is_empty() or str(w.get("role", "")) != "cook":
		return {"ok": false, "error": "That spirit is not cooking."}
	_release_worker(w)
	var prev: Dictionary = w.get("cook_prev", {})
	w["role"] = str(prev.get("role", ""))
	w["job"] = str(prev.get("job", "roam"))
	if prev.has("priorities"):
		w["priorities"] = (prev["priorities"] as Array).duplicate()
	w.erase("cook")
	w.erase("cook_prev")
	w["phase"] = "idle"
	w["task"] = {}
	w["path"] = []
	return {"ok": true, "error": ""}

func _cook_batches(loc: String, product: String) -> int:
	var need := product_ingredients(product)
	if need.is_empty():
		return 0
	var n := 100000
	for item in need.keys():
		n = mini(n, ledger.count(loc, str(item)) / maxi(1, int(need[item])))
	return n

func _chest_batches(product: String) -> int:
	var n := 0
	for piece in pieces:
		if str(piece.get("area", "")) == "shop" and piece.has("storage"):
			n += _cook_batches("loc:" + str(piece["id"]), product)
	return n

func _cook_seconds(w: Dictionary, product: String) -> float:
	var t := float(content.get("cooking", {}).get(product, {}).get("time", 5.0))
	t /= skill_factor(w, "cooking")
	t /= _pace(w)
	if perks.has("perk:cook" if is_cooked(product) else "perk:craft"):
		t /= 1.25
	return maxf(1.5, t)

# How many of this the shop's chests have the makings for.
func can_make(product: String) -> int:
	if not (cook_ready(product) or craft_ready(product)):
		return 0
	return _chest_batches(product)

# The shaman makes one with their own hands at the stove or the table. The
# makings come out of the shop's chests and the finished good goes into the
# box in hand.
func make_by_hand(product: String) -> Dictionary:
	if not (cook_ready(product) or craft_ready(product)):
		return {"ok": false, "error": "You can't make that yet."}
	var name := str(content["items"][product]["name"])
	var box: Dictionary = {}
	if carried_box != "":
		box = get_delivery(carried_box)
		if str(box.get("kind", "")) != "stock" or str(box.get("item", "")) != product:
			return {"ok": false, "error": "Put your box down first."}
		if int(box.get("qty", 0)) >= BOX_LIMIT:
			return {"ok": false, "error": "The box is full. Put it on a shelf."}
	var from := ""
	for piece in pieces:
		if str(piece.get("area", "")) == "shop" and piece.has("storage") and _cook_batches("loc:" + str(piece["id"]), product) > 0:
			from = "loc:" + str(piece["id"])
			break
	if from == "":
		return {"ok": false, "error": "The chest needs %s." % makings_text(product)}
	var need := product_ingredients(product)
	for item in need.keys():
		ledger.remove(from, str(item), int(need[item]))
	if box.is_empty():
		box = _stock_box_from(product, 1, player_pos + Vector3(0.55, 0.9, 0.15))
		box["carried"] = true
		deliveries.append(box)
		carried_box = str(box["id"])
	else:
		box["qty"] = int(box["qty"]) + 1
	stats["crafted"][product] = int(stats["crafted"].get(product, 0)) + 1
	return {"ok": true, "qty": int(box["qty"]), "text": "Made 1 %s. %d/%d in the box." % [name, int(box["qty"]), BOX_LIMIT], "error": ""}

func makings_text(product: String) -> String:
	var bits: Array = []
	var need := product_ingredients(product)
	for item in need.keys():
		bits.append("%d %s" % [int(need[item]), str(content["items"].get(str(item), {}).get("name", item))])
	return " and ".join(bits)

func _cook_step(w: Dictionary) -> void:
	var cfg: Dictionary = w["cook"]
	var stove := get_piece(str(cfg.get("stove_id", "")))
	if stove.is_empty():
		dismiss_cook(str(w["id"]))
		return
	var product := str(stove["stove"].get("recipe", "healing_potion"))
	var carry := "carry:" + str(w["id"])
	w["job"] = "cook"
	var making := str(cfg.get("making", ""))
	if making == "" or _cook_batches(carry, making) < 1:
		making = product
	if _cook_batches(carry, making) >= 1:
		cfg["making"] = making
		w["phase"] = "goto"
		w["task"] = {"kind": "cook_at", "stove_id": str(stove["id"]), "item": making}
		w["dest"] = _stove_spot(stove)
		w["dest_area"] = str(stove["area"])
		w["dest_floor"] = int(stove["floor"])
		w["path"] = []
		w["label"] = "to the stove"
		return
	cfg.erase("making")
	var prep := prep_table()
	if ledger.total(carry) > 0:
		if _pack_can_take(carry):
			w["phase"] = "goto"
			w["task"] = {"kind": "pack", "at": "boxes"}
			w["dest"] = pack_stand()
			w["dest_area"] = "shop"
			w["dest_floor"] = 0
			w["path"] = []
			w["label"] = "boxing what was cooked"
			return
		if not prep.is_empty() and _counter_can_take(prep, carry):
			_go_prep(w, prep, {"kind": "pack", "at": "counter", "prep_id": str(prep["id"])}, "putting things back")
			return
		if _forage_deposit(w):
			w["job"] = "cook"
			w["label"] = "taking goods to the chest" if ledger.count(carry, product) > 0 else "putting things away"
			return
		_cook_wait(w, stove, "the chest is full")
		return
	if not prep.is_empty():
		var pick := _prep_pick(prep, stove)
		if pick != "":
			_go_prep(w, prep, {"kind": "fetch_prep", "prep_id": str(prep["id"]), "item": pick}, "taking ingredients from the prep counter")
			return
	if cook_stock(product) >= int(stove["stove"].get("keep", COOK_KEEP)):
		_cook_wait(w, stove, "the stock is full")
		return
	if not prep.is_empty() and _hauler_present():
		_cook_wait(w, stove, "waiting for the hauler")
		return
	var src: Dictionary = {}
	for piece in pieces:
		if str(piece.get("area", "")) == "shop" and piece.has("storage") and _cook_batches("loc:" + str(piece["id"]), product) >= 1:
			src = piece
			break
	if src.is_empty():
		_cook_wait(w, stove, "waiting for ingredients")
		return
	w["phase"] = "goto"
	w["task"] = {"kind": "fetch_ingredients", "storage_id": str(src["id"]), "item": product}
	w["dest"] = src["pos"]
	w["dest_area"] = str(src["area"])
	w["dest_floor"] = int(src["floor"])
	w["path"] = []
	w["label"] = "fetching ingredients"

func _stove_spot(stove: Dictionary) -> Vector3:
	var yaw := float(stove.get("rot", 0)) * PI * 0.5
	return (stove["pos"] as Vector3) + Basis(Vector3.UP, yaw) * Vector3(0, 0, -(float(stove["d"]) * 0.5 + 0.55))

func _cook_wait(w: Dictionary, stove: Dictionary, why: String) -> void:
	w["phase"] = "idle"
	w["task"] = {}
	w["label"] = why
	var spot := _stove_spot(stove)
	if str(w["area"]) == str(stove["area"]) and w["pos"].distance_to(spot) > 1.2:
		w["phase"] = "goto"
		w["task"] = {"kind": "cook_idle"}
		w["dest"] = spot
		w["dest_area"] = str(stove["area"])
		w["dest_floor"] = int(stove["floor"])
		w["path"] = []
	elif str(w["area"]) != str(stove["area"]):
		w["phase"] = "goto"
		w["task"] = {"kind": "cook_idle"}
		w["dest"] = spot
		w["dest_area"] = str(stove["area"])
		w["dest_floor"] = int(stove["floor"])
		w["path"] = []

func _arrive_fetch_ingredients(w: Dictionary) -> void:
	var task: Dictionary = w["task"]
	var product := str(task.get("item", ""))
	var loc := "loc:" + str(task.get("storage_id", ""))
	var carry := "carry:" + str(w["id"])
	var need := product_ingredients(product)
	var per := 0
	for item in need.keys():
		per += int(need[item])
	var batches := mini(_cook_batches(loc, product), _carry_cap(w) / maxi(1, per))
	var stove := get_piece(str(w["cook"].get("stove_id", "")))
	if not stove.is_empty():
		batches = mini(batches, maxi(1, int(stove["stove"].get("keep", COOK_KEEP)) - cook_stock(product)))
	for _b in batches:
		for item in need.keys():
			ledger.transfer(loc, carry, str(item), int(need[item]))
	if batches > 0:
		w["cook"]["making"] = product
	w["phase"] = "idle"
	w["task"] = {}

func _do_cook(w: Dictionary, dt: float) -> void:
	var task: Dictionary = w["task"]
	var product := str(task.get("item", ""))
	var carry := "carry:" + str(w["id"])
	if _cook_batches(carry, product) < 1:
		w["phase"] = "idle"
		w["task"] = {}
		return
	var name := str(content["items"].get(product, {}).get("name", product))
	w["label"] = "cooking %s" % name.to_lower()
	w["work_t"] = float(w["work_t"]) + dt
	w["progress_t"] = 0.0
	if float(w["work_t"]) < _cook_seconds(w, product):
		return
	w["work_t"] = 0.0
	var need := product_ingredients(product)
	for item in need.keys():
		ledger.remove(carry, str(item), int(need[item]))
	ledger.add(carry, product, 1)
	stats["crafted"][product] = int(stats["crafted"].get(product, 0)) + 1
	w["cook"]["made"] = int(w["cook"].get("made", 0)) + 1
	w["work_xp"] = int(w["work_xp"]) + 1
	add_skill_xp(w, "cooking", SKILL_XP_COOK)
	var stove := get_piece(str(task.get("stove_id", "")))
	if not stove.is_empty():
		stove["stove"]["made"] = int(stove["stove"].get("made", 0)) + 1
	if not shelf_takes(product) and not cook_hints.has(product):
		cook_hints[product] = true
		if prep_table().is_empty():
			_post("%s cooked %s. Take them from the chest and put them on a shelf." % [w["name"], an(name)])
		else:
			_post("%s cooked %s. Take the box by the kitchen door and put them on a shelf." % [w["name"], an(name)])
	if _cook_batches(carry, product) < 1:
		w["phase"] = "idle"
		w["task"] = {}

# --- crafting room ---------------------------------------------------------

# The table and bench are fittings of the room, not things you order.
func _ensure_craft_specs() -> void:
	if content["pieces"].has("craft_table"):
		return
	content["pieces"]["craft_table"] = {
		"name": "Crafting table",
		"cost": 0,
		"blocks": true,
		"craft": true,
		"w": 1.6,
		"d": 1.0,
		"h": 0.92,
		"areas": ["shop"],
	}
	content["pieces"]["craft_bench"] = {
		"name": "Craft bench",
		"cost": 0,
		"blocks": true,
		"w": 2.0,
		"d": 0.8,
		"h": 0.78,
		"areas": ["shop"],
	}

func _build_craft_room() -> void:
	craft_built = true
	for piece in pieces.duplicate():
		if str(piece["area"]) != "shop" or str(piece["kind"]) != "wall":
			continue
		var at: Vector3 = piece["pos"]
		# The bay just south of the kitchen doorway becomes the workshop door.
		if absf(at.x - 8.0) < 0.2 and at.z > -3.2 and at.z < -0.8:
			_remove_piece(piece)
	for fx in [9, 11, 13, 15]:
		for fz in [-5, -3, -1]:
			var tile := _spawn("floor", "shop", Vector3(fx, 0, fz), 0, 0, true)
			tile["skin"] = "timber_old"
	for wx in [10, 12, 14]:
		_spawn("wall", "shop", Vector3(wx, 0, -6), 0, 0, true)
	# Close the street side from the shop's east corner out to the wing's outer wall.
	_ensure_wall_span(true, -6.0, 8.15, 9.05)
	_ensure_wall_span(true, -6.0, 14.95, 16.05)
	for ez in [-5, -3, -1]:
		_spawn("wall", "shop", Vector3(16, 0, ez), 1, 0, true)
	# Sit the door just inside the opening. A door centered on the wall line
	# stamps the shop-side cell and seals the room even while it is open.
	var door := _spawn("door", "shop", Vector3(8.2, 0, -2), 1, 0, true)
	door["name"] = "Craft door"
	door["open"] = true
	var table := _spawn("craft_table", "shop", Vector3(12, 0, -1.15), 0, 0, true)
	table["name"] = "Crafting table"
	var bench := _spawn("craft_bench", "shop", Vector3(15.15, 0, -3.4), 1, 0, true)
	bench["name"] = "Craft bench"
	bench["bench"] = {"capacity": PREP_CAP}
	ledger.set_capacity("loc:" + str(bench["id"]), PREP_CAP)

func _ensure_bench() -> void:
	var found := false
	for piece in pieces:
		if piece.has("bench"):
			ledger.set_capacity("loc:" + str(piece["id"]), PREP_CAP)
			found = true
	if found:
		return
	for piece in pieces:
		if str(piece.get("kind", "")) == "craft_bench":
			piece["bench"] = {"capacity": PREP_CAP}
			ledger.set_capacity("loc:" + str(piece["id"]), PREP_CAP)
			return

func craft_bench() -> Dictionary:
	for piece in pieces:
		if piece.has("bench") and str(piece.get("area", "")) == "shop":
			return piece
	return {}

func bench_loc(piece: Dictionary) -> String:
	return "loc:" + str(piece["id"])

func bench_spot(piece: Dictionary) -> Vector3:
	var yaw := float(piece.get("rot", 0)) * PI * 0.5
	return (piece["pos"] as Vector3) + Basis(Vector3.UP, yaw) * Vector3(0, 0, -(float(piece["d"]) * 0.5 + 0.55))

func in_craft(pos: Vector3) -> bool:
	return pos.x > CRAFT_MIN.x + 0.2 and pos.x < CRAFT_MAX.x and pos.z > CRAFT_MIN.y and pos.z < CRAFT_MAX.y

func craft_tables() -> Array:
	var out: Array = []
	for piece in pieces:
		if piece.has("craft"):
			out.append(piece)
	return out

func craft_recipes() -> Array:
	var out: Array = []
	for key in CRAFTED_GOODS:
		if craft_ready(str(key)):
			out.append(str(key))
	return out

func craft_ready(product: String) -> bool:
	return is_crafted(product) and bool(content.get("cooking", {}).get(product, {}).get("ready", false)) and not product_ingredients(product).is_empty() and goods_unlocked(product)

func craft_pack_spot() -> Vector3:
	var x := 9.15
	var z := -4.7
	return Vector3(x, _surface_y(x, z), z)

func craft_pack_stand() -> Vector3:
	return Vector3(10.2, 0, -3.8)

func _at_craft_pack(at: Vector3) -> bool:
	var spot := craft_pack_spot()
	return absf(at.x - spot.x) < 0.25 and absf(at.z - spot.z) < 0.25

func _bench_under(x: float, z: float) -> Dictionary:
	for piece in pieces:
		if not piece.has("bench"):
			continue
		var yaw := float(piece.get("rot", 0)) * PI * 0.5
		var local := Basis(Vector3.UP, -yaw) * (Vector3(x, 0, z) - (piece["pos"] as Vector3))
		if absf(local.x) <= float(piece["w"]) * 0.5 and absf(local.z) <= float(piece["d"]) * 0.5:
			return piece
	return {}

func craft_pack_boxes() -> Array:
	var out: Array = []
	for box in deliveries:
		if bool(box.get("carried", false)) or not box.has("rest") or str(box.get("kind", "")) != "stock":
			continue
		if _at_craft_pack(box["rest"]):
			out.append(box)
	out.sort_custom(func(a, b): return float((a["rest"] as Vector3).y) < float((b["rest"] as Vector3).y))
	return out

func craft_pack_box_count(item: String) -> int:
	var n := 0
	for box in craft_pack_boxes():
		if str(box.get("item", "")) == item:
			n += int(box.get("qty", 0))
	return n

func craft_stock(product: String) -> int:
	return chest_count(product) + craft_pack_box_count(product)

func _try_craft_supply(w: Dictionary) -> bool:
	if str(w.get("role", "")) != "haul":
		return false
	var bench := craft_bench()
	if bench.is_empty():
		return false
	var loc := bench_loc(bench)
	var room := ledger.free_space(loc) - _prep_inbound_total(loc)
	if room <= 0:
		return false
	for table in craft_tables():
		if table_maker(str(table["id"])).is_empty():
			continue
		var product := str(table["craft"].get("recipe", ""))
		if not craft_ready(product):
			continue
		var gap := int(table["craft"].get("keep", COOK_KEEP)) - craft_stock(product)
		if gap <= 0:
			continue
		var want := mini(PREP_BATCHES, gap)
		var need := product_ingredients(product)
		var best_item := ""
		var best_short := 0
		var best_src: Dictionary = {}
		for key in need.keys():
			var item := str(key)
			var short := want * int(need[key]) - ledger.count(loc, item) - _prep_inbound(loc, item)
			if short <= best_short:
				continue
			var src := _shop_chest_for(item, false)
			if src.is_empty():
				continue
			best_item = item
			best_short = short
			best_src = src
		if best_item == "":
			continue
		var qty := mini(mini(best_short, _carry_cap(w)), mini(room, ledger.count("loc:" + str(best_src["id"]), best_item)))
		if qty <= 0:
			continue
		w["job"] = "haul"
		w["phase"] = "goto"
		w["task"] = {"kind": "pickup", "src": "loc:" + str(best_src["id"]), "dst": loc, "item": best_item, "qty": qty, "next": "shelf", "shelf_pos": bench_spot(bench), "shelf_area": str(bench["area"]), "shelf_floor": int(bench["floor"])}
		w["dest"] = best_src["pos"]
		w["dest_area"] = str(best_src["area"])
		w["dest_floor"] = int(best_src["floor"])
		w["path"] = []
		w["error"] = ""
		w["label"] = "bringing ingredients to the bench"
		return true
	return false

func table_maker(table_id: String) -> Dictionary:
	for w in workers:
		if str(w.get("role", "")) == "maker" and str(w.get("make", {}).get("table_id", "")) == table_id:
			return w
	return {}

func table_busy(table_id: String) -> bool:
	var w := table_maker(table_id)
	return not w.is_empty() and str(w["phase"]) == "make"

func set_craft_recipe(table_id: String, product: String, keep: int = -1) -> Dictionary:
	var table := get_piece(table_id)
	if table.is_empty() or not table.has("craft"):
		return {"ok": false, "error": "That is not a crafting table."}
	if not craft_ready(product):
		return {"ok": false, "error": "That recipe is not ready yet."}
	table["craft"]["recipe"] = product
	if keep > 0:
		table["craft"]["keep"] = clampi(keep, 1, 96)
	return {"ok": true, "error": ""}

func assign_maker(worker_id: String, table_id: String) -> Dictionary:
	var w := get_worker(worker_id)
	var table := get_piece(table_id)
	if w.is_empty():
		return {"ok": false, "error": "That spirit is not here."}
	if table.is_empty() or not table.has("craft"):
		return {"ok": false, "error": "That is not a crafting table."}
	if bool(w["suspended"]):
		return {"ok": false, "error": "%s is away on an expedition." % w["name"]}
	var current := table_maker(table_id)
	if not current.is_empty() and str(current["id"]) == worker_id:
		return {"ok": true, "error": ""}
	if not current.is_empty():
		dismiss_maker(str(current["id"]))
	if str(w.get("role", "")) == "maker":
		dismiss_maker(worker_id)
	if str(w.get("role", "")) == "cook":
		dismiss_cook(worker_id)
	if str(w.get("role", "")) == "farm":
		dismiss_farmer(worker_id)
	var prev: Dictionary = w.get("forage_prev", {}) if str(w.get("role", "")) == "forage" else {"role": str(w.get("role", "")), "job": str(w["job"]), "priorities": (w["priorities"] as Array).duplicate()}
	_release_worker(w)
	w.erase("forage")
	w.erase("forage_prev")
	w["make_prev"] = prev
	w["make"] = {"table_id": table_id, "made": 0}
	w["role"] = "maker"
	w["job"] = "maker"
	w["phase"] = "idle"
	w["task"] = {}
	w["path"] = []
	w["error"] = ""
	_post("%s is working in the workshop now." % w["name"])
	return {"ok": true, "error": ""}

func dismiss_maker(worker_id: String) -> Dictionary:
	var w := get_worker(worker_id)
	if w.is_empty() or str(w.get("role", "")) != "maker":
		return {"ok": false, "error": "That spirit is not crafting."}
	_release_worker(w)
	var prev: Dictionary = w.get("make_prev", {})
	w["role"] = str(prev.get("role", ""))
	w["job"] = str(prev.get("job", "roam"))
	if prev.has("priorities"):
		w["priorities"] = (prev["priorities"] as Array).duplicate()
	w.erase("make")
	w.erase("make_prev")
	w["phase"] = "idle"
	w["task"] = {}
	w["path"] = []
	return {"ok": true, "error": ""}

func _bench_pick(bench: Dictionary, table: Dictionary) -> String:
	var loc := bench_loc(bench)
	var keep := int(table["craft"].get("keep", COOK_KEEP))
	var order: Array = [str(table["craft"].get("recipe", ""))]
	order.append_array(craft_recipes())
	for key in order:
		var product := str(key)
		if not craft_ready(product) or _cook_batches(loc, product) < 1:
			continue
		if craft_stock(product) >= keep:
			continue
		return product
	return ""

func _craft_pack_can_take(carry: String) -> bool:
	var boxes := craft_pack_boxes()
	for key in ledger.locations.get(carry, {}).keys():
		var item := str(key)
		if not is_crafted(item):
			continue
		if boxes.size() < PACK_STACK:
			return true
		for box in boxes:
			if str(box.get("item", "")) == item and int(box.get("qty", 0)) < int(box.get("max", BOX_LIMIT)):
				return true
	return false

func _bench_can_take(bench: Dictionary, carry: String) -> bool:
	for key in ledger.locations.get(carry, {}).keys():
		if not is_crafted(str(key)) and ledger.free_space(bench_loc(bench)) > 0:
			return true
	return false

func _go_bench(w: Dictionary, bench: Dictionary, task: Dictionary, label: String) -> void:
	w["phase"] = "goto"
	w["task"] = task
	w["dest"] = bench_spot(bench)
	w["dest_area"] = str(bench["area"])
	w["dest_floor"] = int(bench["floor"])
	w["path"] = []
	w["label"] = label

func _table_spot(table: Dictionary) -> Vector3:
	var yaw := float(table.get("rot", 0)) * PI * 0.5
	return (table["pos"] as Vector3) + Basis(Vector3.UP, yaw) * Vector3(0, 0, -(float(table["d"]) * 0.5 + 0.55))

func _make_wait(w: Dictionary, table: Dictionary, why: String) -> void:
	w["phase"] = "idle"
	w["task"] = {}
	w["label"] = why
	var spot := _table_spot(table)
	if w["pos"].distance_to(spot) > 1.2 or str(w["area"]) != str(table["area"]):
		w["phase"] = "goto"
		w["task"] = {"kind": "make_idle"}
		w["dest"] = spot
		w["dest_area"] = str(table["area"])
		w["dest_floor"] = int(table["floor"])
		w["path"] = []

func _make_step(w: Dictionary) -> void:
	var cfg: Dictionary = w["make"]
	var table := get_piece(str(cfg.get("table_id", "")))
	if table.is_empty():
		dismiss_maker(str(w["id"]))
		return
	var product := str(table["craft"].get("recipe", "blossom_wreath"))
	var carry := "carry:" + str(w["id"])
	w["job"] = "maker"
	var making := str(cfg.get("making", ""))
	if making == "" or _cook_batches(carry, making) < 1:
		making = product
	if _cook_batches(carry, making) >= 1 and is_crafted(making):
		cfg["making"] = making
		w["phase"] = "goto"
		w["task"] = {"kind": "make_at", "table_id": str(table["id"]), "item": making}
		w["dest"] = _table_spot(table)
		w["dest_area"] = str(table["area"])
		w["dest_floor"] = int(table["floor"])
		w["path"] = []
		w["label"] = "to the crafting table"
		return
	cfg.erase("making")
	var bench := craft_bench()
	if ledger.total(carry) > 0:
		if _craft_pack_can_take(carry):
			w["phase"] = "goto"
			w["task"] = {"kind": "craft_pack", "at": "boxes"}
			w["dest"] = craft_pack_stand()
			w["dest_area"] = "shop"
			w["dest_floor"] = 0
			w["path"] = []
			w["label"] = "boxing what was made"
			return
		if not bench.is_empty() and _bench_can_take(bench, carry):
			_go_bench(w, bench, {"kind": "craft_pack", "at": "bench", "bench_id": str(bench["id"])}, "putting things back")
			return
		if _forage_deposit(w):
			w["job"] = "maker"
			w["label"] = "taking goods to the chest" if ledger.count(carry, product) > 0 else "putting things away"
			return
		_make_wait(w, table, "the chest is full")
		return
	if not bench.is_empty():
		var pick := _bench_pick(bench, table)
		if pick != "":
			_go_bench(w, bench, {"kind": "fetch_bench", "bench_id": str(bench["id"]), "item": pick}, "taking ingredients from the bench")
			return
	if craft_stock(product) >= int(table["craft"].get("keep", COOK_KEEP)):
		_make_wait(w, table, "the stock is full")
		return
	if not bench.is_empty() and _hauler_present():
		_make_wait(w, table, "waiting for the hauler")
		return
	var src: Dictionary = {}
	for piece in pieces:
		if str(piece.get("area", "")) == "shop" and piece.has("storage") and _cook_batches("loc:" + str(piece["id"]), product) >= 1:
			src = piece
			break
	if src.is_empty():
		_make_wait(w, table, "waiting for ingredients")
		return
	w["phase"] = "goto"
	w["task"] = {"kind": "fetch_craft", "storage_id": str(src["id"]), "item": product}
	w["dest"] = src["pos"]
	w["dest_area"] = str(src["area"])
	w["dest_floor"] = int(src["floor"])
	w["path"] = []
	w["label"] = "fetching ingredients"

func _arrive_fetch_bench(w: Dictionary) -> void:
	var task: Dictionary = w["task"]
	var bench := get_piece(str(task.get("bench_id", "")))
	var product := str(task.get("item", ""))
	w["phase"] = "idle"
	w["task"] = {}
	if bench.is_empty() or not w.has("make"):
		return
	var loc := bench_loc(bench)
	var carry := "carry:" + str(w["id"])
	var need := product_ingredients(product)
	var per := 0
	for item in need.keys():
		per += int(need[item])
	var batches := mini(_cook_batches(loc, product), _carry_cap(w) / maxi(1, per))
	var table := get_piece(str(w["make"].get("table_id", "")))
	if not table.is_empty():
		batches = mini(batches, maxi(1, int(table["craft"].get("keep", COOK_KEEP)) - craft_stock(product)))
	for _b in batches:
		for item in need.keys():
			ledger.transfer(loc, carry, str(item), int(need[item]))
	if batches > 0:
		w["make"]["making"] = product

func _arrive_fetch_craft(w: Dictionary) -> void:
	var task: Dictionary = w["task"]
	var product := str(task.get("item", ""))
	var loc := "loc:" + str(task.get("storage_id", ""))
	var carry := "carry:" + str(w["id"])
	var need := product_ingredients(product)
	var per := 0
	for item in need.keys():
		per += int(need[item])
	var batches := mini(_cook_batches(loc, product), _carry_cap(w) / maxi(1, per))
	var table := get_piece(str(w.get("make", {}).get("table_id", "")))
	if not table.is_empty():
		batches = mini(batches, maxi(1, int(table["craft"].get("keep", COOK_KEEP)) - craft_stock(product)))
	for _b in batches:
		for item in need.keys():
			ledger.transfer(loc, carry, str(item), int(need[item]))
	if batches > 0 and w.has("make"):
		w["make"]["making"] = product
	w["phase"] = "idle"
	w["task"] = {}

func _arrive_craft_pack(w: Dictionary) -> void:
	var task: Dictionary = w["task"]
	var bench := get_piece(str(task.get("bench_id", "")))
	var at_bench := str(task.get("at", "boxes")) == "bench"
	w["phase"] = "idle"
	w["task"] = {}
	var carry := "carry:" + str(w["id"])
	var packed := 0
	var bag: Dictionary = ledger.locations.get(carry, {}).duplicate()
	for key in bag.keys():
		var item := str(key)
		if at_bench:
			if not is_crafted(item) and not bench.is_empty():
				ledger.transfer(carry, bench_loc(bench), item, int(bag[key]))
			continue
		if not is_crafted(item):
			continue
		while ledger.count(carry, item) > 0:
			var box := _open_craft_box(item)
			if box.is_empty():
				box = _start_craft_box(item)
				if box.is_empty():
					break
			var n := mini(ledger.count(carry, item), int(box.get("max", BOX_LIMIT)) - int(box.get("qty", 0)))
			if n <= 0 or not ledger.remove(carry, item, n):
				break
			box["qty"] = int(box.get("qty", 0)) + n
			packed += n
	if packed > 0:
		w["label"] = "packing boxes"

func _open_craft_box(item: String) -> Dictionary:
	for box in craft_pack_boxes():
		if str(box.get("item", "")) == item and int(box.get("qty", 0)) < int(box.get("max", BOX_LIMIT)):
			return box
	return {}

func _start_craft_box(item: String) -> Dictionary:
	var level := craft_pack_boxes().size()
	if level >= PACK_STACK:
		return {}
	var spot := craft_pack_spot()
	var rest := Vector3(spot.x, spot.y + float(level) * CARTON_H, spot.z)
	var box := _stock_box_from(item, 0, rest + Vector3(0, 0.3, 0))
	box["rest"] = rest
	box["vy"] = 0.0
	box["fall_delay"] = 0.0
	box["reserved_by"] = ""
	box["carrier"] = ""
	deliveries.append(box)
	return box

func _do_make(w: Dictionary, dt: float) -> void:
	var task: Dictionary = w["task"]
	var product := str(task.get("item", ""))
	var carry := "carry:" + str(w["id"])
	if _cook_batches(carry, product) < 1 or not is_crafted(product):
		w["phase"] = "idle"
		w["task"] = {}
		return
	var name := str(content["items"].get(product, {}).get("name", product))
	w["label"] = "making %s" % name.to_lower()
	w["work_t"] = float(w["work_t"]) + dt
	w["progress_t"] = 0.0
	if float(w["work_t"]) < _cook_seconds(w, product):
		return
	w["work_t"] = 0.0
	var need := product_ingredients(product)
	for item in need.keys():
		ledger.remove(carry, str(item), int(need[item]))
	ledger.add(carry, product, 1)
	stats["crafted"][product] = int(stats["crafted"].get(product, 0)) + 1
	w["make"]["made"] = int(w["make"].get("made", 0)) + 1
	w["work_xp"] = int(w["work_xp"]) + 1
	add_skill_xp(w, "cooking", SKILL_XP_COOK)
	var table := get_piece(str(task.get("table_id", "")))
	if not table.is_empty():
		table["craft"]["made"] = int(table["craft"].get("made", 0)) + 1
	if not shelf_takes(product) and not craft_hints.has(product):
		craft_hints[product] = true
		_post("%s made %s. Take the box by the workshop door and put them on a shelf." % [w["name"], an(name)])
	if _cook_batches(carry, product) < 1:
		w["phase"] = "idle"
		w["task"] = {}

# --- farming ---------------------------------------------------------------

func farm_kinds() -> Array:
	var allowed := {}
	for kind in catalog_kinds():
		allowed[str(kind)] = true
	var out: Array = []
	for kind in content["pieces"].keys():
		if allowed.has(str(kind)) and bool(content["pieces"][kind].get("farm", false)):
			out.append(str(kind))
	# Outdoor fittings that also suit a shop floor are listed on both tabs.
	for kind in ["furniture", "light"]:
		if allowed.has(kind):
			out.append(kind)
	return out

func plots() -> Array:
	var out: Array = []
	for piece in pieces:
		if piece.has("plot"):
			out.append(piece)
	return out

func compost_bins() -> Array:
	var out: Array = []
	for piece in pieces:
		if piece.has("compost"):
			out.append(piece)
	return out

func crop_ids() -> Array:
	return content.get("farming", {}).get("crops", {}).keys()

func crop_spec(crop: String) -> Dictionary:
	return content.get("farming", {}).get("crops", {}).get(crop, {})

func is_crop(item: String) -> bool:
	return not crop_spec(item).is_empty()

func is_organic(item: String) -> bool:
	if item == "fertilizer":
		return false
	var tags: Array = content["items"].get(item, {}).get("tags", [])
	for tag in content.get("farming", {}).get("organic_tags", []):
		if tags.has(tag):
			return true
	return false

func fertilizer_bonus(level: int) -> float:
	var cfg: Dictionary = content.get("farming", {})
	var lo := float(cfg.get("fertilizer_min", 1.25))
	var hi := float(cfg.get("fertilizer_max", 2.0))
	return lo + (hi - lo) * float(clampi(level, 1, 99) - 1) / 98.0

const SEED_PACKET := 10

func seeds_needed(plot: Dictionary) -> int:
	return int(plot["plot"]["slots"])

func seed_count(crop: String) -> int:
	return int(seeds.get(crop, 0))

func packet_price(crop: String) -> int:
	return int(crop_spec(crop).get("seed_cost", 1)) * SEED_PACKET

func seed_kinds() -> Array:
	var out: Array = crop_ids().filter(func(c) -> bool: return crop_unlocked(str(c)))
	out.sort_custom(func(a, b) -> bool: return packet_price(str(a)) < packet_price(str(b)) or (packet_price(str(a)) == packet_price(str(b)) and str(crop_spec(str(a))["name"]) < str(crop_spec(str(b))["name"])))
	return out

func buy_seeds(crop: String, packets: int = 1) -> Dictionary:
	if not is_crop(crop):
		return {"ok": false, "error": "Nobody sells seeds for that."}
	if not crop_unlocked(crop):
		return {"ok": false, "error": "%s seeds unlock at shop level %d." % [crop_spec(crop)["name"], crop_level(crop)]}
	if packets < 1:
		return {"ok": false, "error": "nothing to order"}
	var cost := packet_price(crop) * packets
	if ledger.gold < cost:
		return {"ok": false, "error": "not enough gold"}
	if cost > 0:
		ledger.spend(cost)
		gold_spent += cost
		day_spent += cost
	var qty := packets * SEED_PACKET
	seeds[crop] = seed_count(crop) + qty
	_post("You got %d %s seeds." % [qty, str(crop_spec(crop)["name"])])
	return {"ok": true, "qty": qty, "cost": cost, "error": ""}

func plot_stage(plot: Dictionary) -> String:
	var bed: Dictionary = plot["plot"]
	if str(bed.get("planted", "")) == "":
		return "empty"
	if bool(bed.get("ripe", false)):
		return "ripe"
	return "growing"

func plot_progress(plot: Dictionary) -> float:
	var bed: Dictionary = plot["plot"]
	if str(bed.get("planted", "")) == "":
		return 0.0
	if bool(bed.get("ripe", false)):
		return 1.0
	var done := float(bed.get("days", 0)) + (0.5 if bool(bed.get("tended", false)) else 0.0)
	return clampf(done / float(crop_days(str(bed["planted"]))), 0.0, 0.99)

func crop_days(crop: String) -> int:
	return maxi(1, int(crop_spec(crop).get("days", 1)))

func dies_after() -> int:
	return maxi(1, int(content.get("farming", {}).get("dies_after", 2)))

func needs_tending(plot: Dictionary) -> bool:
	return plot_stage(plot) == "growing" and not bool(plot["plot"].get("tended", false))

func tend_plot(plot_id: String) -> Dictionary:
	var plot := get_piece(plot_id)
	if plot.is_empty() or not plot.has("plot"):
		return {"ok": false, "error": "That is not a crop plot."}
	if plot_stage(plot) != "growing":
		return {"ok": false, "error": "Nothing is growing there to tend."}
	if bool(plot["plot"].get("tended", false)):
		return {"ok": false, "error": "That plot has been tended today."}
	plot["plot"]["tended"] = true
	return {"ok": true, "error": ""}

func plot_yield(plot: Dictionary, level: int) -> int:
	var bed: Dictionary = plot["plot"]
	var base := int(bed["slots"]) * int(crop_spec(str(bed["planted"])).get("yield", 1))
	if not bool(bed.get("fert", false)):
		return base
	return maxi(base + 1, roundi(float(base) * fertilizer_bonus(level)))

func set_plot_crop(plot_id: String, crop: String) -> Dictionary:
	var plot := get_piece(plot_id)
	if plot.is_empty() or not plot.has("plot"):
		return {"ok": false, "error": "That is not a crop plot."}
	if not is_crop(crop):
		return {"ok": false, "error": "Nothing like that grows here."}
	plot["plot"]["crop"] = crop
	return {"ok": true, "error": ""}

func plant_plot(plot_id: String, crop: String = "") -> Dictionary:
	var plot := get_piece(plot_id)
	if plot.is_empty() or not plot.has("plot"):
		return {"ok": false, "error": "That is not a crop plot."}
	var bed: Dictionary = plot["plot"]
	if crop == "":
		crop = str(bed.get("crop", ""))
	if not is_crop(crop):
		return {"ok": false, "error": "Pick a crop first."}
	if plot_stage(plot) != "empty":
		return {"ok": false, "error": "Something is already growing there."}
	var need := seeds_needed(plot)
	if seed_count(crop) < need:
		return {"ok": false, "error": "This plot needs %d %s seeds and you have %d. Buy more in Order, under Seeds." % [need, str(crop_spec(crop)["name"]), seed_count(crop)]}
	seeds[crop] = seed_count(crop) - need
	bed["crop"] = crop
	bed["planted"] = crop
	bed["days"] = 0
	bed["tended"] = true
	bed["dry"] = 0
	bed["ripe"] = false
	bed["left"] = 0
	return {"ok": true, "used": need, "error": ""}

# The player has no farming level, so hand picking gets the level 1 fertilizer bonus.
func harvest_plot(plot_id: String) -> Dictionary:
	var plot := get_piece(plot_id)
	if plot.is_empty() or not plot.has("plot"):
		return {"ok": false, "error": "That is not a crop plot.", "qty": 0}
	if plot_stage(plot) != "ripe":
		return {"ok": false, "error": "Nothing is ripe yet.", "qty": 0}
	var bed: Dictionary = plot["plot"]
	var crop := str(bed["planted"])
	if int(bed.get("left", 0)) <= 0:
		bed["left"] = plot_yield(plot, 1)
	var chest := _forage_chest()
	if chest.is_empty():
		return {"ok": false, "error": "There is no room in a shop chest.", "qty": 0}
	var moved := ledger.add("loc:" + str(chest["id"]), crop, int(bed["left"]))
	if moved <= 0:
		return {"ok": false, "error": "The shop chests are full.", "qty": 0}
	stats["harvested"][crop] = int(stats["harvested"].get(crop, 0)) + moved
	bed["left"] = int(bed["left"]) - moved
	if int(bed["left"]) <= 0:
		_clear_plot(plot)
	return {"ok": true, "qty": moved, "item": crop, "error": ""}

func _clear_plot(plot: Dictionary) -> void:
	var bed: Dictionary = plot["plot"]
	bed["planted"] = ""
	bed["days"] = 0
	bed["tended"] = false
	bed["dry"] = 0
	bed["ripe"] = false
	bed["left"] = 0
	bed["fert"] = false

func fertilizer_count() -> int:
	var n := 0
	for bin in compost_bins():
		n += ledger.count("loc:" + str(bin["id"]), "fertilizer")
	return n + chest_count("fertilizer")

func _fertilizer_source() -> String:
	for bin in compost_bins():
		if ledger.count("loc:" + str(bin["id"]), "fertilizer") > 0:
			return "loc:" + str(bin["id"])
	for piece in pieces:
		if str(piece.get("area", "")) == "shop" and piece.has("storage") and ledger.count("loc:" + str(piece["id"]), "fertilizer") > 0:
			return "loc:" + str(piece["id"])
	return ""

func fertilize_plot(plot_id: String) -> Dictionary:
	var plot := get_piece(plot_id)
	if plot.is_empty() or not plot.has("plot"):
		return {"ok": false, "error": "That is not a crop plot."}
	if bool(plot["plot"].get("fert", false)):
		return {"ok": false, "error": "That plot is already fertilized."}
	if plot_stage(plot) == "ripe":
		return {"ok": false, "error": "Fertilize before the crop ripens."}
	var src := _fertilizer_source()
	if src == "" or not ledger.remove(src, "fertilizer", 1):
		return {"ok": false, "error": "You have no fertilizer. Fill a compost bin and wait until morning."}
	plot["plot"]["fert"] = true
	return {"ok": true, "error": ""}

func compost_candidates() -> Array:
	var have := {}
	for piece in pieces:
		if str(piece.get("area", "")) != "shop" or not piece.has("storage"):
			continue
		for item in ledger.locations.get("loc:" + str(piece["id"]), {}).keys():
			if is_organic(str(item)):
				have[str(item)] = int(have.get(str(item), 0)) + ledger.count("loc:" + str(piece["id"]), str(item))
	var out: Array = []
	for item in have.keys():
		if int(have[item]) > 0:
			out.append({"item": str(item), "name": str(content["items"][item]["name"]), "qty": int(have[item])})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["name"]) < str(b["name"]))
	return out

func compost_add(bin_id: String, item: String, qty: int = -1) -> Dictionary:
	var bin := get_piece(bin_id)
	if bin.is_empty() or not bin.has("compost"):
		return {"ok": false, "error": "That is not a compost bin.", "moved": 0}
	if not is_organic(item):
		return {"ok": false, "error": "Only plants and food can go in.", "moved": 0}
	var dst := "loc:" + bin_id
	var want := qty if qty > 0 else 100000
	var moved := 0
	for piece in pieces:
		if want - moved <= 0 or ledger.free_space(dst) <= 0:
			break
		if str(piece.get("area", "")) != "shop" or not piece.has("storage"):
			continue
		var src := "loc:" + str(piece["id"])
		var take := mini(want - moved, mini(ledger.count(src, item), ledger.free_space(dst)))
		if take > 0:
			moved += ledger.transfer(src, dst, item, take)
	if moved <= 0:
		return {"ok": false, "error": "The bin is full." if ledger.free_space(dst) <= 0 else "None in the shop chests.", "moved": 0}
	return {"ok": true, "moved": moved, "error": ""}

func compost_add_carried(bin_id: String) -> Dictionary:
	var bin := get_piece(bin_id)
	if bin.is_empty() or not bin.has("compost"):
		return {"ok": false, "error": "That is not a compost bin.", "moved": 0}
	var box := get_delivery(carried_box) if carried_box != "" else {}
	if str(box.get("kind", "")) != "stock":
		return {"ok": false, "error": "Carry a box of food here to compost it.", "moved": 0}
	var item := str(box.get("item", ""))
	if not is_organic(item):
		return {"ok": false, "error": "Only plants and food can go in.", "moved": 0}
	var added := ledger.add("loc:" + bin_id, item, int(box.get("qty", 0)))
	if added <= 0:
		return {"ok": false, "error": "The bin is full.", "moved": 0}
	box["qty"] = int(box["qty"]) - added
	var left := int(box["qty"])
	if left <= 0:
		_remove_delivery(str(box["id"]))
	return {"ok": true, "moved": added, "left": left, "error": ""}

func take_fertilizer(bin_id: String) -> Dictionary:
	var loc := "loc:" + bin_id
	var have := ledger.count(loc, "fertilizer")
	if have <= 0:
		return {"ok": false, "error": "No fertilizer yet. It forms overnight.", "qty": 0}
	var chest := _forage_chest()
	if chest.is_empty():
		return {"ok": false, "error": "There is no room in a shop chest.", "qty": 0}
	var moved := ledger.transfer(loc, "loc:" + str(chest["id"]), "fertilizer", have)
	return {"ok": moved > 0, "qty": moved, "error": "" if moved > 0 else "The shop chests are full."}

# A growing plot only advances on a day someone tended it. Left untended for
# dies_after days in a row, the crop dies and its seeds are gone.
func _farm_overnight() -> void:
	var ripened := 0
	var wilted: Array = []
	var died: Array = []
	for plot in plots():
		var bed: Dictionary = plot["plot"]
		if plot_stage(plot) != "growing":
			bed["tended"] = false
			continue
		var crop := str(bed["planted"])
		if bool(bed.get("tended", false)):
			bed["days"] = int(bed.get("days", 0)) + 1
			bed["dry"] = 0
			if int(bed["days"]) >= crop_days(crop):
				bed["ripe"] = true
				ripened += 1
		else:
			bed["dry"] = int(bed.get("dry", 0)) + 1
			var name := str(crop_spec(crop).get("name", crop))
			if int(bed["dry"]) >= dies_after():
				stats["crops_lost"] = int(stats.get("crops_lost", 0)) + 1
				_clear_plot(plot)
				died.append(name)
			else:
				wilted.append(name)
		bed["tended"] = false
	var per := maxi(1, int(content.get("farming", {}).get("per_fertilizer", 2)))
	var rotted := 0
	var made := 0
	for bin in compost_bins():
		var loc := "loc:" + str(bin["id"])
		var scraps := 0
		for item in ledger.locations.get(loc, {}).keys():
			if is_organic(str(item)):
				scraps += ledger.count(loc, str(item))
		var batches := scraps / per
		var need := batches * per
		for item in ledger.locations.get(loc, {}).keys().duplicate():
			if need <= 0:
				break
			if not is_organic(str(item)):
				continue
			var take := mini(need, ledger.count(loc, str(item)))
			if take > 0 and ledger.remove(loc, str(item), take):
				need -= take
		if batches > 0:
			ledger.add(loc, "fertilizer", batches)
			bin["compost"]["made"] = int(bin["compost"].get("made", 0)) + batches
		rotted += batches * per
		made += batches
	if made > 0:
		_post("Overnight, %d scraps in the compost bin became %d fertilizer." % [rotted, made])
	if ripened > 0:
		_post("%d crop plot%s ripened overnight." % [ripened, "" if ripened == 1 else "s"])
	if not wilted.is_empty():
		_post("Nobody tended the %s yesterday, so %s wilting. Tend %s today or %s." % [", ".join(wilted), "it is" if wilted.size() == 1 else "they are", "it" if wilted.size() == 1 else "them", "it dies" if wilted.size() == 1 else "they die"])
	if not died.is_empty():
		_post("The %s died after going untended, and the seeds are lost." % ", ".join(died))

func farmers() -> Array:
	var out: Array = []
	for w in workers:
		if str(w.get("role", "")) == "farm":
			out.append(w)
	return out

func assign_farmer(worker_id: String) -> Dictionary:
	var w := get_worker(worker_id)
	if w.is_empty():
		return {"ok": false, "error": "That spirit is not here."}
	if bool(w["suspended"]):
		return {"ok": false, "error": "%s is away on an expedition." % w["name"]}
	if plots().is_empty():
		return {"ok": false, "error": "There are no crop plots yet."}
	if str(w.get("role", "")) == "farm":
		return {"ok": true, "error": ""}
	if str(w.get("role", "")) == "cook":
		dismiss_cook(worker_id)
	if str(w.get("role", "")) == "maker":
		dismiss_maker(worker_id)
	var prev: Dictionary = w.get("forage_prev", {}) if str(w.get("role", "")) == "forage" else {"role": str(w.get("role", "")), "job": str(w["job"]), "priorities": (w["priorities"] as Array).duplicate()}
	_release_worker(w)
	w.erase("forage")
	w.erase("forage_prev")
	w["farm_prev"] = prev
	w["farm"] = {"harvested": 0, "planted": 0}
	w["role"] = "farm"
	w["job"] = "farm"
	w["phase"] = "idle"
	w["task"] = {}
	w["path"] = []
	w["error"] = ""
	_post("%s went to look after the crops." % w["name"])
	return {"ok": true, "error": ""}

func dismiss_farmer(worker_id: String) -> Dictionary:
	var w := get_worker(worker_id)
	if w.is_empty() or str(w.get("role", "")) != "farm":
		return {"ok": false, "error": "That spirit is not farming."}
	_release_worker(w)
	var prev: Dictionary = w.get("farm_prev", {})
	w["role"] = str(prev.get("role", ""))
	w["job"] = str(prev.get("job", "roam"))
	if prev.has("priorities"):
		w["priorities"] = (prev["priorities"] as Array).duplicate()
	w.erase("farm")
	w.erase("farm_prev")
	w["phase"] = "idle"
	w["task"] = {}
	w["path"] = []
	return {"ok": true, "error": ""}

func _plot_claimed(plot: Dictionary, w: Dictionary) -> bool:
	for other in farmers():
		if str(other["id"]) == str(w["id"]):
			continue
		if str(other.get("task", {}).get("plot_id", "")) == str(plot["id"]):
			return true
	return false

func _farm_pick(w: Dictionary, want: String) -> Dictionary:
	var best: Dictionary = {}
	var best_d := 100000.0
	var from: Vector3 = w["pos"] if str(w["area"]) == "meadow" else meadow_gate
	for plot in plots():
		if _plot_claimed(plot, w):
			continue
		var stage := plot_stage(plot)
		var ok := false
		match want:
			"ripe":
				ok = stage == "ripe"
			"tend":
				ok = needs_tending(plot)
			"plant":
				ok = stage == "empty" and is_crop(str(plot["plot"].get("crop", ""))) and seed_count(str(plot["plot"]["crop"])) >= seeds_needed(plot)
			"fert":
				ok = stage != "ripe" and not bool(plot["plot"].get("fert", false))
		if not ok:
			continue
		var d := from.distance_to(plot["pos"])
		if d < best_d:
			best_d = d
			best = plot
	return best

func _farm_goto(w: Dictionary, kind: String, plot: Dictionary, label: String) -> void:
	w["job"] = "farm"
	w["phase"] = "goto"
	w["task"] = {"kind": kind, "plot_id": str(plot["id"])}
	w["dest"] = plot["pos"]
	w["dest_area"] = str(plot["area"])
	w["dest_floor"] = int(plot["floor"])
	w["path"] = []
	w["error"] = ""
	w["label"] = label

func _farm_step(w: Dictionary) -> void:
	var carry := "carry:" + str(w["id"])
	var held := ledger.total(carry)
	var fert_held := ledger.count(carry, "fertilizer")
	var crops_held := held - fert_held
	if held >= _carry_cap(w) and crops_held > 0:
		if _forage_deposit(w):
			w["job"] = "farm"
			return
	var plot := _farm_pick(w, "tend")
	if not plot.is_empty():
		_farm_goto(w, "farm_tend", plot, "off to tend the %s" % str(crop_spec(str(plot["plot"]["planted"])).get("name", "crops")).to_lower())
		return
	plot = _farm_pick(w, "ripe")
	if not plot.is_empty():
		_farm_goto(w, "farm_harvest", plot, "off to harvest")
		return
	plot = _farm_pick(w, "plant")
	if not plot.is_empty():
		_farm_goto(w, "farm_plant", plot, "off to plant %s" % str(crop_spec(str(plot["plot"]["crop"])).get("name", "seeds")).to_lower())
		return
	plot = _farm_pick(w, "fert")
	if not plot.is_empty():
		if fert_held > 0:
			_farm_goto(w, "farm_fertilize", plot, "off to fertilize")
			return
		var src := _fertilizer_source()
		if src != "" and held < _carry_cap(w):
			var piece := get_piece(src.substr(4))
			w["job"] = "farm"
			w["phase"] = "goto"
			w["task"] = {"kind": "farm_fetch", "loc": src}
			w["dest"] = piece["pos"]
			w["dest_area"] = str(piece["area"])
			w["dest_floor"] = int(piece["floor"])
			w["path"] = []
			w["label"] = "fetching fertilizer"
			return
	if crops_held > 0 and _forage_deposit(w):
		w["job"] = "farm"
		w["label"] = "bringing the harvest in"
		return
	w["job"] = "farm"
	w["phase"] = "idle"
	w["task"] = {}
	w["label"] = "no crop plots" if plots().is_empty() else "the crops are tended for today"
	for bed in plots():
		var crop := str(bed["plot"].get("crop", ""))
		if plot_stage(bed) == "empty" and is_crop(crop) and seed_count(crop) < seeds_needed(bed):
			w["label"] = "out of %s seeds" % str(crop_spec(crop)["name"]).to_lower()
			break

func _arrive_farm_fetch(w: Dictionary) -> void:
	var loc := str(w["task"].get("loc", ""))
	var carry := "carry:" + str(w["id"])
	var need := 0
	for plot in plots():
		if plot_stage(plot) != "ripe" and not bool(plot["plot"].get("fert", false)):
			need += 1
	var room := _carry_cap(w) - ledger.total(carry)
	var take := mini(mini(need, room), ledger.count(loc, "fertilizer"))
	if take > 0:
		ledger.transfer(loc, carry, "fertilizer", take)
	w["phase"] = "idle"
	w["task"] = {}

func _farm_seconds(w: Dictionary, kind: String, plot: Dictionary) -> float:
	var t := 1.6
	if kind == "farm_plant":
		t = 0.6 * float(plot["plot"]["slots"])
	elif kind == "farm_fertilize":
		t = 1.2
	elif kind == "farm_tend":
		t = 0.5 * float(plot["plot"]["slots"])
	return maxf(0.4, t / skill_factor(w, "farming"))

func _do_farm(w: Dictionary, dt: float) -> void:
	var task: Dictionary = w["task"]
	var kind := str(task.get("kind", ""))
	var plot := get_piece(str(task.get("plot_id", "")))
	if plot.is_empty() or not plot.has("plot"):
		w["phase"] = "idle"
		w["task"] = {}
		return
	var bed: Dictionary = plot["plot"]
	var carry := "carry:" + str(w["id"])
	var stage := plot_stage(plot)
	if (kind == "farm_harvest" and stage != "ripe") or (kind == "farm_plant" and stage != "empty") or (kind == "farm_fertilize" and (stage == "ripe" or bool(bed.get("fert", false)))) or (kind == "farm_tend" and not needs_tending(plot)):
		w["phase"] = "idle"
		w["task"] = {}
		return
	w["label"] = {"farm_harvest": "harvesting", "farm_plant": "planting", "farm_fertilize": "spreading fertilizer", "farm_tend": "tending"}.get(kind, "farming")
	w["work_t"] = float(w["work_t"]) + dt
	w["progress_t"] = 0.0
	if float(w["work_t"]) < _farm_seconds(w, kind, plot):
		return
	w["work_t"] = 0.0
	w["work_xp"] = int(w["work_xp"]) + 1
	match kind:
		"farm_tend":
			bed["tended"] = true
			w["farm"]["tended"] = int(w["farm"].get("tended", 0)) + 1
			add_skill_xp(w, "farming", SKILL_XP_GATHER)
			w["phase"] = "idle"
			w["task"] = {}
		"farm_plant":
			if not bool(plant_plot(str(plot["id"])).get("ok", false)):
				w["phase"] = "idle"
				w["task"] = {}
				return
			w["farm"]["planted"] = int(w["farm"].get("planted", 0)) + 1
			add_skill_xp(w, "farming", SKILL_XP_GATHER)
			w["phase"] = "idle"
			w["task"] = {}
		"farm_fertilize":
			if ledger.remove(carry, "fertilizer", 1):
				bed["fert"] = true
				add_skill_xp(w, "farming", SKILL_XP_GATHER)
			w["phase"] = "idle"
			w["task"] = {}
		"farm_harvest":
			var crop := str(bed["planted"])
			if int(bed.get("left", 0)) <= 0:
				bed["left"] = plot_yield(plot, skill_level(w, "farming"))
			if ledger.total(carry) >= _carry_cap(w) or ledger.add(carry, crop, 1) <= 0:
				w["phase"] = "idle"
				w["task"] = {}
				return
			bed["left"] = int(bed["left"]) - 1
			stats["harvested"][crop] = int(stats["harvested"].get(crop, 0)) + 1
			w["farm"]["harvested"] = int(w["farm"].get("harvested", 0)) + 1
			add_skill_xp(w, "farming", SKILL_XP_GATHER)
			if int(bed["left"]) <= 0:
				_clear_plot(plot)
				w["phase"] = "idle"
				w["task"] = {}
			elif ledger.total(carry) >= _carry_cap(w):
				w["phase"] = "idle"
				w["task"] = {}

# --- foraging in the otherworld --------------------------------------------

func approved_worlds() -> Array:
	return spirit_worlds.get("worlds", [])

func _pick_spirit_world() -> String:
	var worlds := approved_worlds()
	if worlds.is_empty():
		return ""
	return str(worlds[0].get("id", ""))

# The home world, with the door and the sanctuary, or {} for the old meadow.
func spirit_world() -> Dictionary:
	if spirit_world_id == "":
		return {}
	for w in approved_worlds():
		if str(w.get("id", "")) == spirit_world_id:
			return w
	return {}

func world_span() -> float:
	return float(spirit_worlds.get("half", 36.0)) * 2.0

# Which world lies at a tile. Home is at (0, 0). The others repeat in a 4 by 3
# pattern, so with 12 or more approved worlds any tile's eight neighbors are
# all different worlds.
func world_at(tile: Vector2i) -> Dictionary:
	var worlds := approved_worlds()
	if worlds.is_empty():
		return {}
	if tile == Vector2i.ZERO:
		return spirit_world()
	var idx := posmod(tile.x, 4) + 4 * posmod(tile.y, 3)
	var home_idx := 0
	for i in worlds.size():
		if str(worlds[i].get("id", "")) == spirit_world_id:
			home_idx = i
	return worlds[(home_idx + idx) % worlds.size()]

func current_world_id() -> String:
	return str(world_at(world_tile).get("id", spirit_world_id))

func in_home_world() -> bool:
	return world_tile == Vector2i.ZERO

# The shaman walked off an edge into the next world. Their spot moves to the
# matching edge of the new tile.
func cross_world(step: Vector2i) -> void:
	if spirit_world().is_empty() or step == Vector2i.ZERO:
		return
	world_tile += step
	player_pos -= Vector3(float(step.x), 0.0, float(step.y)) * world_span()
	if carried_box != "":
		var box := get_delivery(carried_box)
		if not box.is_empty():
			box["pos"] = player_pos + Vector3(0.55, 0.9, 0.15)

# The Leave button: back through the otherworld door from anywhere in the
# spirit world.
func leave_spirit_world() -> String:
	if view_area != "meadow":
		return "not in the spirit world"
	return travel_to("shop")

# Which chunk of the spirit world a spot is in, as Vector2i(cx, cz).
func spirit_chunk_of(at: Vector3) -> Vector2i:
	var size := float(spirit_worlds.get("chunk_size", 36.0))
	var half := float(spirit_worlds.get("half", 36.0))
	var nx := int(spirit_worlds.get("chunks_x", 2))
	var nz := int(spirit_worlds.get("chunks_z", 2))
	return Vector2i(clampi(int(floor((at.x + half) / size)), 0, nx - 1), clampi(int(floor((at.z + half) / size)), 0, nz - 1))

func _seed_plants() -> void:
	plants.clear()
	var world := spirit_world()
	if not world.is_empty():
		for node in world.get("nodes", []):
			var kind := str(node.get("kind", ""))
			if content.get("plants", {}).has(kind):
				_add_plant(kind, int(node.get("v", 0)), Vector3(float(node["x"]), 0, float(node["z"])))
		_seed_far_worlds()
		return
	var specs: Dictionary = content.get("plants", {})
	var small: Array = []
	var tall: Array = []
	for kind in specs.keys():
		var spec: Dictionary = specs[kind]
		if float(spec.get("height", 1.0)) >= 2.5:
			for i in int(spec.get("count", 2)):
				tall.append([str(kind), i])
		else:
			small.append(str(kind))
	for k in small.size():
		var kind := str(small[k])
		var spec: Dictionary = specs[kind]
		var ang := float(k) / float(small.size()) * TAU + 0.25
		var ring := 11.5 + float(k % 2) * 3.0
		var count := int(spec.get("count", 2))
		for i in count:
			var side := float(i) - float(count - 1) * 0.5
			var a2 := ang + side * 0.15
			var r2 := ring + float(i % 2) * 1.1
			_add_plant(kind, i, Vector3(cos(a2) * r2, 0, sin(a2) * r2))
	for j in tall.size():
		var ang := float(j) / float(tall.size()) * TAU + 0.5
		var ring := 19.5 + float(j % 2) * 1.5
		_add_plant(str(tall[j][0]), int(tall[j][1]), Vector3(cos(ang) * ring, 0, sin(ang) * ring))

# Every other approved world's trees, ore and plants, kept apart by world id.
# Only the home world's plants are worked by spirits.
func _seed_far_worlds() -> void:
	var have := {}
	for plant in plants:
		have[str(plant["id"])] = true
	for world in approved_worlds():
		var wid := str(world.get("id", ""))
		if wid == spirit_world_id:
			continue
		for node in world.get("nodes", []):
			var kind := str(node.get("kind", ""))
			if not content.get("plants", {}).has(kind):
				continue
			var id := "plant_%s_%s_%d" % [wid, kind, int(node.get("v", 0))]
			if have.has(id):
				continue
			var spec: Dictionary = content["plants"][kind]
			plants.append({
				"id": id,
				"kind": kind,
				"item": str(spec["item"]),
				"name": str(spec["name"]),
				"area": "meadow",
				"world": wid,
				"pos": Vector3(float(node["x"]), 0, float(node["z"])),
				"amount": int(spec["max"]),
				"max": int(spec["max"]),
				"regen": float(spec["regen"]),
				"regen_t": 0.0,
				"reserved_by": "",
				"variant": int(node.get("v", 0)),
			})

func plant_world(plant: Dictionary) -> String:
	return str(plant.get("world", spirit_world_id))

func _add_plant(kind: String, variant: int, pos: Vector3) -> void:
	var spec: Dictionary = content["plants"][kind]
	for _try in 4:
		var clear := true
		for piece in pieces:
			if str(piece.get("area", "")) == "meadow" and Vector2(pos.x, pos.z).distance_to(Vector2(piece["pos"].x, piece["pos"].z)) < 2.4:
				clear = false
				break
		if clear:
			break
		pos += Vector3(pos.x, 0, pos.z).normalized() * 2.5
	var item := str(spec["item"])
	plants.append({
		"id": "plant_%s_%d" % [kind, variant],
		"kind": kind,
		"item": item,
		"name": str(spec["name"]),
		"area": "meadow",
		"world": spirit_world_id,
		"pos": pos,
		"amount": plant_max(kind),
		"max": plant_max(kind),
		"regen": float(spec["regen"]),
		"regen_t": 0.0,
		"reserved_by": "",
		"variant": variant,
	})

func _grow_new_plants() -> void:
	# A save from before a plant kind existed re-seeds the layout and keeps what was picked.
	var have := {}
	for plant in plants:
		have[str(plant["kind"])] = true
	var missing := false
	for kind in content.get("plants", {}).keys():
		if not have.has(str(kind)):
			missing = true
	if not missing:
		return
	var old := {}
	for plant in plants:
		old[str(plant["id"])] = plant
	_seed_plants()
	for plant in plants:
		var was: Dictionary = old.get(str(plant["id"]), {})
		if not was.is_empty():
			plant["amount"] = mini(int(was["amount"]), int(plant["max"]))
			plant["regen_t"] = float(was.get("regen_t", 0.0))

const HAND_REACH := 2.8

# The shaman chops, mines or picks one unit from a plant in the spirit world.
# It goes into the box in their hands, which starts a new box when the hands
# are empty, so a trip ends with a box to stock on a shelf or put in a chest.
func player_harvest(plant_id: String) -> Dictionary:
	var plant := get_plant(plant_id)
	if plant.is_empty() or view_area != str(plant.get("area", "meadow")) or (not spirit_world().is_empty() and plant_world(plant) != current_world_id()):
		return {"ok": false, "error": "Nothing to harvest there."}
	var at: Vector3 = plant["pos"]
	if Vector2(player_pos.x, player_pos.z).distance_to(Vector2(at.x, at.z)) > HAND_REACH:
		return {"ok": false, "error": "Walk up to the %s." % str(plant["name"]).to_lower()}
	if int(plant["amount"]) <= 0:
		return {"ok": false, "error": "Nothing left here. More in %d seconds." % regrow_seconds(plant)}
	var item := str(plant["item"])
	var name := str(content["items"].get(item, {}).get("name", item))
	var box: Dictionary = {}
	if carried_box != "":
		box = get_delivery(carried_box)
		if str(box.get("kind", "")) != "stock" or str(box.get("item", "")) != item:
			return {"ok": false, "error": "Your box is for %s. Step away and press Use to put it down first." % str(box.get("name", "something else"))}
		if int(box.get("qty", 0)) >= BOX_LIMIT:
			return {"ok": false, "error": "The box is full. Press Leave to take it to the shop."}
		box["qty"] = int(box["qty"]) + 1
	else:
		box = _stock_box_from(item, 1, player_pos + Vector3(0.55, 0.9, 0.15))
		box["carried"] = true
		deliveries.append(box)
		carried_box = str(box["id"])
	plant["amount"] = int(plant["amount"]) - 1
	stats["harvested"][item] = int(stats["harvested"].get(item, 0)) + 1
	var verb: String = {"chopping": "Chopped", "mining": "Mined", "digging": "Dug up"}.get(str(content["plants"].get(str(plant["kind"]), {}).get("skill", "")), "Picked")
	return {"ok": true, "item": item, "qty": int(box["qty"]), "box": str(box["id"]), "text": "%s 1 %s. %d/%d in the box." % [verb, name, int(box["qty"]), BOX_LIMIT], "error": ""}

# How long until a picked-bare plant has something on it again.
func regrow_seconds(plant: Dictionary) -> int:
	var left := float(plant["regen"]) - float(plant.get("regen_t", 0.0)) - regen_acc
	return maxi(1, ceili(left / _growth_speed()))

func _growth_speed() -> float:
	return 1.25 if perks.has("perk:regrow") else 1.0

# How much one plant can hold, with what the shop has studied.
func plant_max(kind: String) -> int:
	var spec: Dictionary = content.get("plants", {}).get(kind, {})
	var most := int(spec.get("max", 3))
	var skill := str(spec.get("skill", ""))
	if kind == "timber":
		most += 2 if perks.has("perk:trees") else 0
	elif skill == "mining":
		most += 1 if perks.has("perk:rocks") else 0
	elif perks.has("perk:herbs"):
		most += 1
	return most

func _refresh_plant_max() -> void:
	for plant in plants:
		plant["max"] = plant_max(str(plant["kind"]))
		plant["amount"] = mini(int(plant["amount"]), int(plant["max"]))

func get_plant(id: String) -> Dictionary:
	for plant in plants:
		if str(plant["id"]) == id:
			return plant
	return {}

func product_ingredients(product: String) -> Dictionary:
	return content["items"].get(product, {}).get("ingredients", {})

# Things a spirit can be sent to fetch just as they are.
const RAW_GATHER: Array = ["wood", "stone", "iron_ore"]

# What a gatherer brings home for this pick: the item itself, or everything
# one of that product is made from.
func gather_need(pick: String) -> Dictionary:
	if RAW_GATHER.has(pick):
		return {pick: 1}
	return product_ingredients(pick)

func gather_choices() -> Array:
	return RAW_GATHER + forage_products()

func forage_products() -> Array:
	var out: Array = []
	for key in content["items"].keys():
		var need := product_ingredients(str(key))
		if need.is_empty() or not goods_unlocked(str(key)):
			continue
		# Plot-only crops like wheat have no wild plant, so a gatherer could never fill these.
		var wild := true
		for item in need.keys():
			if is_crop(str(item)) and plant_for(str(item)) == "":
				wild = false
		if wild:
			out.append(str(key))
	out.sort_custom(func(a: String, b: String) -> bool: return int(content["items"][a]["value"]) < int(content["items"][b]["value"]))
	return out

func plant_for(item: String) -> String:
	for kind in content.get("plants", {}).keys():
		if str(content["plants"][kind]["item"]) == item:
			return str(content["plants"][kind]["name"])
	return ""

func chest_count(item: String) -> int:
	var n := 0
	for piece in pieces:
		if str(piece.get("area", "")) == "shop" and piece.has("storage"):
			n += ledger.count("loc:" + str(piece["id"]), item)
	return n

func foragers() -> Array:
	var out: Array = []
	for w in workers:
		if str(w.get("role", "")) == "forage":
			out.append(w)
	return out

func send_forager(worker_id: String, product: String, keep: int = FORAGE_KEEP) -> Dictionary:
	var w := get_worker(worker_id)
	if w.is_empty():
		return {"ok": false, "error": "That spirit is not here."}
	if bool(w["suspended"]):
		return {"ok": false, "error": "%s is away on an expedition." % w["name"]}
	if gather_need(product).is_empty():
		return {"ok": false, "error": "Nothing grows for that."}
	keep = clampi(keep, 1, 99)
	if str(w.get("role", "")) == "forage":
		var cfg: Dictionary = w["forage"]
		var changed := str(cfg.get("product", "")) != product
		cfg["product"] = product
		cfg["keep"] = keep
		cfg["recall"] = false
		if changed and str(w["phase"]) in ["goto", "gather"] and str(w["task"].get("kind", "")) == "forage":
			_release_worker(w)
			w["phase"] = "idle"
			w["task"] = {}
		return {"ok": true, "error": ""}
	_release_worker(w)
	w["forage_prev"] = {"role": str(w.get("role", "")), "job": str(w["job"]), "priorities": (w["priorities"] as Array).duplicate()}
	w["forage"] = {"product": product, "keep": keep, "gathered": 0, "trips": 0, "recall": false}
	w["role"] = "forage"
	w["job"] = "forage"
	w["phase"] = "idle"
	w["task"] = {}
	w["path"] = []
	w["error"] = ""
	w["retries"] = 0
	_post("%s goes to gather %s." % [w["name"], gather_text(product)])
	return {"ok": true, "error": ""}

func gather_text(pick: String) -> String:
	var name := str(content["items"].get(pick, {}).get("name", pick))
	return name if RAW_GATHER.has(pick) else "for " + name

func recall_forager(worker_id: String) -> Dictionary:
	var w := get_worker(worker_id)
	if w.is_empty() or str(w.get("role", "")) != "forage":
		return {"ok": false, "error": "That spirit is not out gathering."}
	_release_worker(w)
	w["forage"]["recall"] = true
	w["phase"] = "idle"
	w["task"] = {}
	w["path"] = []
	_forage_step(w)
	return {"ok": true, "error": ""}

func _finish_recall(w: Dictionary) -> void:
	var prev: Dictionary = w.get("forage_prev", {})
	w["role"] = str(prev.get("role", ""))
	w["job"] = str(prev.get("job", "roam"))
	if prev.has("priorities"):
		w["priorities"] = (prev["priorities"] as Array).duplicate()
	w.erase("forage")
	w.erase("forage_prev")
	w["phase"] = "idle"
	w["task"] = {}
	w["path"] = []
	_post("%s is back from the spirit world." % w["name"])

func forage_wants(w: Dictionary) -> Array:
	var cfg: Dictionary = w.get("forage", {})
	var need := gather_need(str(cfg.get("product", "")))
	var keep := int(cfg.get("keep", FORAGE_KEEP))
	var rows: Array = []
	for key in need.keys():
		var item := str(key)
		var have := chest_count(item)
		for other in foragers():
			have += ledger.count("carry:" + str(other["id"]), item)
		var per := maxi(1, int(need[key]))
		if have < keep * per:
			rows.append({"item": item, "score": float(have) / float(per)})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["score"]) < float(b["score"]))
	var out: Array = []
	for row in rows:
		out.append(str(row["item"]))
	return out

func _forage_chest() -> Dictionary:
	var best: Dictionary = {}
	var room := 0
	for piece in pieces:
		if str(piece.get("area", "")) != "shop" or not piece.has("storage"):
			continue
		var free := ledger.free_space("loc:" + str(piece["id"]))
		if free > room:
			room = free
			best = piece
	return best

func _forage_plant(w: Dictionary, item: String) -> Dictionary:
	var best: Dictionary = {}
	var best_d := 100000.0
	var from: Vector3 = w["pos"] if str(w["area"]) == "meadow" else meadow_gate
	for plant in plants:
		if str(plant["item"]) != item or int(plant["amount"]) <= 0:
			continue
		if plant_world(plant) != spirit_world_id:
			continue
		var holder := str(plant.get("reserved_by", ""))
		if holder != "" and holder != str(w["id"]):
			continue
		var d := from.distance_to(plant["pos"])
		if d < best_d:
			best_d = d
			best = plant
	return best

func _forage_step(w: Dictionary) -> void:
	var cfg: Dictionary = w.get("forage", {})
	var carry := "carry:" + str(w["id"])
	var held := ledger.total(carry)
	if bool(cfg.get("recall", false)):
		if held > 0 and _forage_deposit(w):
			return
		_finish_recall(w)
		return
	var wants := forage_wants(w)
	if held >= _carry_cap(w) or (held > 0 and wants.is_empty()):
		if _forage_deposit(w):
			return
		_forage_wait(w, "the chest is full")
		return
	if wants.is_empty():
		_forage_wait(w, "the chest has enough")
		return
	for item in wants:
		var plant := _forage_plant(w, str(item))
		if plant.is_empty():
			continue
		plant["reserved_by"] = str(w["id"])
		w["job"] = "forage"
		w["phase"] = "goto"
		w["task"] = {"kind": "forage", "plant_id": str(plant["id"]), "item": str(item)}
		w["dest"] = plant["pos"]
		w["dest_area"] = str(plant["area"])
		w["dest_floor"] = 0
		w["path"] = []
		w["error"] = ""
		w["label"] = "off to the %s" % str(plant["name"]).to_lower()
		return
	if held > 0 and _forage_deposit(w):
		return
	_forage_wait(w, "waiting for regrowth")

func _forage_wait(w: Dictionary, why: String) -> void:
	w["job"] = "forage"
	w["phase"] = "idle"
	w["task"] = {}
	w["label"] = why

func _forage_deposit(w: Dictionary) -> bool:
	var chest := _forage_chest()
	if chest.is_empty():
		return false
	var carry := "carry:" + str(w["id"])
	var item := ""
	for k in ledger.locations.get(carry, {}).keys():
		item = str(k)
		break
	w["job"] = "forage"
	w["phase"] = "goto"
	w["task"] = {"kind": "deposit", "loc": "loc:" + str(chest["id"]), "item": item, "forage": true}
	w["dest"] = chest["pos"]
	w["dest_area"] = str(chest["area"])
	w["dest_floor"] = int(chest["floor"])
	w["path"] = []
	w["label"] = "bringing ingredients home"
	return true

func _do_forage(w: Dictionary, dt: float) -> void:
	var task: Dictionary = w["task"]
	var plant := get_plant(str(task.get("plant_id", "")))
	if plant.is_empty() or int(plant["amount"]) <= 0:
		if not plant.is_empty() and str(plant.get("reserved_by", "")) == str(w["id"]):
			plant["reserved_by"] = ""
		w["phase"] = "idle"
		return
	if w["pos"].distance_to(plant["pos"]) > 1.6:
		w["phase"] = "goto"
		w["dest"] = plant["pos"]
		return
	var item := str(task.get("item", ""))
	var name := str(content["items"].get(item, {}).get("name", item))
	var carry := "carry:" + str(w["id"])
	var for_order := bool(task.get("commission", false))
	if for_order and ledger.count(carry, item) >= _gather_goal(w, item):
		plant["reserved_by"] = ""
		w["phase"] = "idle"
		return
	if for_order:
		w["label"] = "gathering %s for the order" % name.to_lower()
	else:
		w["label"] = "gathering %s" % name.to_lower()
	w["work_t"] = float(w["work_t"]) + dt
	if float(w["work_t"]) < _gather_time(w, item) * 1.3:
		return
	w["work_t"] = 0.0
	if ledger.total(carry) >= _carry_cap(w) or ledger.add(carry, item, 1) <= 0:
		plant["reserved_by"] = ""
		w["phase"] = "idle"
		return
	plant["amount"] = int(plant["amount"]) - 1
	stats["harvested"][item] = int(stats["harvested"].get(item, 0)) + 1
	if not for_order:
		w["forage"]["gathered"] = int(w["forage"].get("gathered", 0)) + 1
	w["work_xp"] = int(w["work_xp"]) + 1
	add_skill_xp(w, skill_for_item(item), SKILL_XP_GATHER)
	w["progress_t"] = 0.0
	w["retries"] = 0
	var capped := int(plant["amount"]) <= 0 or ledger.total(carry) >= _carry_cap(w)
	if for_order:
		capped = capped or ledger.count(carry, item) >= _gather_goal(w, item)
	elif not forage_wants(w).has(item):
		capped = true
	if capped:
		plant["reserved_by"] = ""
		w["phase"] = "idle"

func forage_status(w: Dictionary) -> String:
	if bool(w["suspended"]):
		return "Away fighting with you"
	var held := ledger.total("carry:" + str(w["id"]))
	var where := "In the spirit world" if str(w["area"]) == "meadow" else ("In the shop" if str(w["area"]) == "shop" else str(w["area"]).capitalize())
	if str(w["area"]) == "shop" and in_kitchen(w["pos"]):
		where = "In the kitchen"
	elif str(w["area"]) == "shop" and in_craft(w["pos"]):
		where = "In the workshop"
	if str(w["phase"]) == "portal" or str(w["phase"]) == "to_gate":
		where = "At the door"
	var text := "%s · %s" % [where, str(w["label"])]
	if str(w.get("role", "")) == "forage" and held > 0:
		text += " · carrying %d/%d" % [held, _carry_cap(w)]
	elif (str(w.get("role", "")) == "cook" or str(w.get("role", "")) == "maker" or str(w.get("role", "")) == "farm") and held > 0:
		text += " · %d in hand" % held
	return text

func _find_node(node_id: String) -> Dictionary:
	for sigil in sigils:
		for node in sigil["nodes"]:
			if str(node["id"]) == node_id:
				return node
	return {}

# --- stations, recipes, planner -------------------------------------------

func _recipe_of(id: String) -> Dictionary:
	if id == "" or not content["recipes"].has(id) and not _extra_recipes().has(id):
		if _extra_recipes().has(id):
			return _extra_recipes()[id]
		return {}
	if content["recipes"].has(id):
		var r: Dictionary = content["recipes"][id].duplicate(true)
		r["id"] = id
		return r
	return _extra_recipes()[id]

func _extra_recipes() -> Dictionary:
	if not content.has("_extra_recipes"):
		content["_extra_recipes"] = {}
	return content["_extra_recipes"]

func register_recipe(id: String, recipe: Dictionary) -> void:
	recipe["id"] = id
	_extra_recipes()[id] = recipe
	unlocked["recipe:" + id] = true

func _recipe_unlocked(recipe: Dictionary) -> bool:
	var id := str(recipe.get("id", ""))
	if unlocked.has("recipe:" + id):
		return true
	# Starter recipes are listed directly.
	if id in ["planks", "charms"] and (unlocked.has("recipe:" + id) or true):
		return id == "planks" or id == "charms" or unlocked.has("recipe:" + id)
	return unlocked.has("recipe:" + id)

func _tick_stations(dt: float) -> void:
	for piece in pieces:
		if piece.has("station"):
			_tick_station(piece, dt)
			_push_output(piece)

func _tick_station(piece: Dictionary, dt: float) -> void:
	var st: Dictionary = piece["station"]
	var recipe := _recipe_of(str(st.get("active_recipe", "")) if float(st.get("progress", 0.0)) > 0.0 else str(st.get("repeat", "")))
	if recipe.is_empty():
		st["paused"] = ""
		return
	if not _recipe_unlocked(recipe) and str(st.get("active_recipe", "")) == "":
		st["paused"] = "recipe locked"
		return
	var magical := bool(recipe.get("magical", false)) or bool(piece.get("magical", false))
	var att: Variant = _attendant(piece)
	if float(st.get("progress", 0.0)) <= 0.0:
		if _count_base(str(recipe["out"])) + _pending(str(recipe["out"])) >= int(st.get("cap", 8)):
			st["paused"] = "at target"
			return
		if not _has_inputs(piece, recipe):
			if not magical:
				if not _pull_inputs(piece, recipe):
					st["paused"] = _missing_text(recipe)
					return
			else:
				st["paused"] = "needs a spirit" if att == null else "waiting for ingredients"
				if att == null or not _has_inputs(piece, recipe):
					return
		if not _has_inputs(piece, recipe):
			st["paused"] = _missing_text(recipe)
			return
		if ledger.free_space("out:" + str(piece["id"])) <= 0 and ledger.free_space("overflow") < 0:
			st["paused"] = "output full"
			return
		_consume_inputs(piece, recipe)
		st["progress"] = 0.01
		st["active_recipe"] = str(recipe["id"])
		st["paused"] = ""
		return
	if magical and att == null:
		st["paused"] = "needs a spirit"
		return
	var speed := 0.85
	if att != null:
		speed = 1.15 + _craft_bonus(att, piece, recipe)
	if str(piece["area"]) == "ember" and str(piece.get("station_kind", "")) in ["kiln", "forge", "spirit_forge"]:
		speed *= 1.15
	st["progress"] = float(st["progress"]) + dt * speed
	st["paused"] = ""
	if float(st["progress"]) >= float(recipe["time"]):
		_finish_craft(piece, recipe, att)
		st["progress"] = 0.0
		st["active_recipe"] = ""

func _attendant(piece: Dictionary):
	for w in workers:
		if bool(w["suspended"]):
			continue
		if str(w.get("job", "")) != "craft":
			continue
		if str(w["area"]) != str(piece["area"]):
			continue
		if w["pos"].distance_to(piece["pos"]) > 2.5:
			continue
		if str(w["phase"]) in ["operate", "goto", "work"] or true:
			if str(w.get("station_id", "")) == str(piece["id"]) or str(w["task"].get("station_id", "")) == str(piece["id"]):
				return w
	return null

func _craft_bonus(w: Dictionary, piece: Dictionary, recipe: Dictionary) -> float:
	var b: Dictionary = spirits[str(w["spirit_id"])]["bonuses"]
	var bonus := float(b.get("craft_quality", 0.0)) * 0.15
	var kind := str(piece.get("station_kind", ""))
	if kind in ["kiln", "forge", "spirit_forge"]:
		bonus += float(b.get("forge_speed", 0.0))
	if kind == "alchemy":
		bonus += float(b.get("alchemy_speed", 0.0))
	return bonus

func _has_inputs(piece: Dictionary, recipe: Dictionary) -> bool:
	var loc := "in:" + str(piece["id"])
	for item in recipe["in"].keys():
		if _count_at(loc, str(item)) < int(recipe["in"][item]):
			return false
	return true

func _pull_inputs(piece: Dictionary, recipe: Dictionary) -> bool:
	var loc := "in:" + str(piece["id"])
	var ok := true
	for item in recipe["in"].keys():
		var need := int(recipe["in"][item]) - _count_at(loc, str(item))
		if need <= 0:
			continue
		var src := _storage_with(str(item))
		if src.is_empty():
			ok = false
			continue
		var got := _take_base("loc:" + str(src["id"]), loc, str(item), need)
		if got < need:
			ok = false
	return ok and _has_inputs(piece, recipe)

func _consume_inputs(piece: Dictionary, recipe: Dictionary) -> void:
	var loc := "in:" + str(piece["id"])
	for item in recipe["in"].keys():
		_take_base(loc, "", str(item), int(recipe["in"][item]))

func _finish_craft(piece: Dictionary, recipe: Dictionary, att) -> void:
	var quality := _roll_quality(att, bool(recipe.get("magical", false)))
	var item := str(recipe["out"])
	if quality != "common":
		item = "%s|%s" % [item, quality]
	var qty := int(recipe.get("qty", 1))
	var placed := ledger.add("out:" + str(piece["id"]), item, qty)
	if placed < qty:
		ledger.add("overflow", item, qty - placed)
	stats["crafted"][str(recipe["out"])] = int(stats["crafted"].get(str(recipe["out"]), 0)) + qty
	if att != null:
		att["work_xp"] = int(att["work_xp"]) + 2
		var chance := float(spirits[str(att["spirit_id"])]["bonuses"].get("refund_chance", 0.0))
		if chance > 0.0 and rng.randf() < chance:
			for ing in recipe["in"].keys():
				var sid := _nearest_storage_id(piece)
				var rloc := "overflow" if sid == "overflow" else "loc:" + sid
				ledger.set_capacity(rloc, -1 if sid == "overflow" else int(ledger.capacity.get(rloc, 48)))
				ledger.add(rloc, str(ing), 1)
				stats["refunded"][str(ing)] = int(stats["refunded"].get(str(ing), 0)) + 1
				break

func _roll_quality(att, magical: bool) -> String:
	var score := 0.0
	if att != null:
		score += float(att["work_xp"]) / 80.0
		score += float(spirits[str(att["spirit_id"])]["bonuses"].get("craft_quality", 0.0))
	if magical:
		score += 0.15
	var roll := rng.randf() + score
	if roll > 1.85:
		return "legendary"
	if roll > 1.55:
		return "masterwork"
	if roll > 1.25:
		return "superior"
	if roll > 0.95:
		return "fine"
	return "common"

func _push_output(piece: Dictionary) -> void:
	var out := "out:" + str(piece["id"])
	if ledger.total(out) <= 0:
		return
	var items: Dictionary = ledger.locations.get(out, {}).duplicate()
	for item in items.keys():
		var dest := _best_storage(str(piece["area"]), str(item), 1)
		if dest.is_empty():
			piece["station"]["paused"] = "storage full"
			return
		ledger.transfer(out, "loc:" + str(dest["id"]), str(item), int(items[item]))

func _pending(item: String) -> int:
	var n := 0
	for piece in pieces:
		if not piece.has("station"):
			continue
		var st: Dictionary = piece["station"]
		if float(st.get("progress", 0.0)) > 0.0:
			var recipe := _recipe_of(str(st.get("active_recipe", "")))
			if not recipe.is_empty() and str(recipe.get("out", "")) == item:
				n += int(recipe.get("qty", 1))
		n += _count_at("out:" + str(piece["id"]), item)
		n += _count_at("in:" + str(piece["id"]), item) if false else 0
	return n

func _plan() -> void:
	var found: Array = []
	planner_problems = []
	var demand := _demand_map()
	var asked: Dictionary = {}
	var starter: Dictionary = {}
	for goal in goals:
		if bool(goal.get("starter", false)):
			starter[str(goal["item"])] = true
		else:
			asked[str(goal["item"])] = true
	for c in contracts:
		if str(c["state"]) == "accepted":
			asked[str(c["item"])] = true
	for item in demand.keys():
		var qty := int(demand[item])
		var have := _count_base(str(item))
		var pend := _pending(str(item))
		if have + pend >= qty:
			continue
		# Shelf stock arrives in boxes, so a missing workshop for it is only worth showing for goals and contracts.
		var quiet := (_bought_in_boxes(str(item)) or starter.has(str(item))) and not asked.has(str(item))
		var recipe := _recipe_for_output(str(item))
		if recipe.is_empty():
			if not quiet:
				found.append("No recipe for %s." % item)
			continue
		if _cycle(str(recipe["id"]), {}):
			if not quiet:
				found.append("Recipe loop at %s." % recipe["id"])
			continue
		if not _recipe_unlocked(recipe):
			if not quiet:
				found.append("Recipe not learned: %s." % recipe.get("name", recipe["id"]))
			continue
		var stations := _stations_for(str(recipe["station"]))
		if stations.is_empty():
			if not quiet:
				found.append("Missing station: %s." % recipe["station"])
			continue
		var station: Dictionary = stations[0]
		station["station"]["repeat"] = str(recipe["id"])
		station["station"]["cap"] = qty
		# Also request ingredients recursively as soft goals without spending gold.
		for ing in recipe["in"].keys():
			var sub := _recipe_for_output(str(ing))
			if sub.is_empty():
				continue
			var sub_stations := _stations_for(str(sub["station"]))
			if sub_stations.is_empty():
				if quiet:
					pass
				elif not _recipe_unlocked(sub):
					found.append("Recipe not learned: %s." % sub.get("name", sub["id"]))
				else:
					found.append("Missing station: %s." % sub["station"])
				continue
			var need := int(recipe["in"][ing]) * maxi(1, qty - have)
			sub_stations[0]["station"]["repeat"] = str(sub["id"])
			sub_stations[0]["station"]["cap"] = maxi(int(sub_stations[0]["station"].get("cap", 0)), need)
	planner_problems = found

func _bought_in_boxes(item: String) -> bool:
	return sells_on_shelf(item)

# Every item can go on a shelf and be sold: products, and everything gathered
# or made along the way, from wood and wildflowers to planks and ingots.
func sells_on_shelf(item: String) -> bool:
	return content["items"].has(_base(item))

func _demand_map() -> Dictionary:
	var demand: Dictionary = {}
	for goal in goals:
		demand[str(goal["item"])] = int(demand.get(goal["item"], 0)) + int(goal["qty"])
	for piece in pieces:
		if piece.has("display"):
			var item := str(piece["display"].get("item", ""))
			var target := int(piece["display"].get("target", 0))
			if item != "" and target > 0:
				demand[item] = int(demand.get(item, 0)) + target
	for c in contracts:
		if str(c["state"]) == "accepted":
			var item := str(c["item"])
			var left := int(c["qty"]) - int(c.get("delivered", 0))
			if left > 0:
				demand[item] = int(demand.get(item, 0)) + left
	return demand

func set_display(piece_id: String, item: String, target: int) -> String:
	var piece := get_piece(piece_id)
	if piece.is_empty() or not piece.has("display"):
		return "not a display"
	_ensure_boards(piece)
	piece["display"]["item"] = item
	_mark_stocked(item)
	piece["display"]["target"] = maxi(0, target)
	return "ok"

func set_station_job(piece_id: String, recipe_id: String, cap: int) -> String:
	var piece := get_piece(piece_id)
	if piece.is_empty() or not piece.has("station"):
		return "not a station"
	if recipe_id != "" and _recipe_of(recipe_id).is_empty():
		return "unknown recipe"
	piece["station"]["repeat"] = recipe_id
	piece["station"]["cap"] = maxi(0, cap)
	return "ok"

func set_goal(item: String, qty: int) -> void:
	for goal in goals:
		if str(goal["item"]) == item:
			goal["qty"] = qty
			return
	goals.append({"item": item, "qty": qty})

func _cycle(rid: String, stack: Dictionary) -> bool:
	if stack.has(rid):
		return true
	stack[rid] = true
	var recipe := _recipe_of(rid)
	if recipe.is_empty():
		stack.erase(rid)
		return false
	for ing in recipe.get("in", {}).keys():
		var sub := _recipe_for_output(str(ing))
		if not sub.is_empty() and _cycle(str(sub["id"]), stack):
			return true
	stack.erase(rid)
	return false

func _recipe_for_output(item: String) -> Dictionary:
	var base := _base(item)
	for id in content["recipes"].keys():
		if str(content["recipes"][id]["out"]) == base:
			return _recipe_of(str(id))
	for id in _extra_recipes().keys():
		if str(_extra_recipes()[id]["out"]) == base:
			return _recipe_of(str(id))
	return {}

func _stations_for(kind: String) -> Array:
	var rows: Array = []
	for piece in pieces:
		if str(piece.get("station_kind", "")) == kind:
			rows.append(piece)
	return rows

func design_product(product_name: String, parts: Dictionary) -> Dictionary:
	var inputs: Dictionary = {}
	var tags: Array = ["merchandise"]
	var value := 6
	var element := ""
	for slot in ["base", "core", "enchant", "fitting", "rune"]:
		var pid := str(parts.get(slot, "none"))
		var options: Array = content["components"].get(slot, [])
		var chosen: Dictionary = {}
		for opt in options:
			if str(opt["id"]) == pid:
				chosen = opt
				break
		if chosen.is_empty():
			return {"ok": false, "error": "unknown component %s" % slot}
		for ing in chosen.get("inputs", {}).keys():
			inputs[str(ing)] = int(inputs.get(ing, 0)) + int(chosen["inputs"][ing])
		for tag in chosen.get("tags", []):
			if not tags.has(tag):
				tags.append(tag)
		value += int(chosen.get("value", 0))
		if chosen.has("element") and str(chosen["element"]) != "":
			element = str(chosen["element"])
	if inputs.is_empty():
		return {"ok": false, "error": "design has no ingredients"}
	var station := "bench"
	var magical := false
	if element != "" or str(parts.get("core", "")) == "crystal":
		station = "workshop"
		magical = true
	var id := "design_%d" % (templates.size() + 1)
	var item_id := "product_%s" % id
	content["items"][item_id] = {"name": product_name, "cat": "product", "value": value, "xp": 14, "tags": tags}
	var recipe := {
		"id": id,
		"name": product_name,
		"station": station,
		"magical": magical,
		"time": 5.0 + float(inputs.size()),
		"in": inputs,
		"out": item_id,
		"qty": 1,
	}
	register_recipe(id, recipe)
	var tpl := {"id": id, "name": product_name, "parts": parts.duplicate(), "recipe_id": id, "item": item_id, "element": element}
	templates.append(tpl)
	return {"ok": true, "template": tpl, "error": ""}

# --- shop, customers, pricing ---------------------------------------------

func hour() -> float:
	return fmod(game_seconds / 3600.0, 24.0)

func clock_label() -> String:
	var h := hour()
	# The face shows ten-minute marks only: 8:00, then 8:10, never 8:01.
	var total := int(floor(h * 60.0 + 0.001))
	total = int(total / 10) * 10
	var hh := int(total / 60) % 24
	var mm := total % 60
	var suffix := "AM" if hh < 12 else "PM"
	var shown := hh % 12
	if shown == 0:
		shown = 12
	var state := "Open" if shop_open() else "Closed"
	var day_label := "Lights off" if day_number == 0 else "Day %d" % day_number
	return "%s\n%d:%02d %s\n%s" % [day_label, shown, mm, suffix, state]

func net_profit() -> int:
	return ledger.gold - int(content["economy"].get("start_gold", 0))

func _advance_clock(dt: float) -> void:
	if not day_running:
		return
	var scale := float(content["economy"].get("clock_scale", 120))
	var tod := fmod(game_seconds, 86400.0)
	var room := DAY_CLOSE_HOUR * 3600.0 - tod
	if room <= 0.0:
		end_day("nine")
		clock_bank = 0.0
		return
	# Ten shop minutes per jump. At the normal pace (120 shop seconds per real
	# second) that jump lands once every five real seconds.
	var jump := 600.0
	clock_bank += dt * scale
	var guard := 0
	while clock_bank >= jump and room > 0.0 and guard < 400:
		guard += 1
		var step := minf(jump, room)
		game_seconds += step
		clock_bank -= jump
		room -= step
		if room <= 0.001:
			end_day("nine")
			clock_bank = 0.0
			return

func _snap_to_morning() -> void:
	var add := DAY_OPEN_HOUR - hour()
	if add < 0.02:
		add += 24.0
	game_seconds += add * 3600.0

func start_day() -> String:
	if day_running:
		return "already open"
	if day_number > 0:
		_snap_to_morning()
		_farm_overnight()
	day_number += 1
	day_running = true
	clock_bank = 0.0
	light_on = true
	day_earned = 0
	day_walkouts = 0
	day_sold_out.clear()
	day_low.clear()
	hours["open"] = int(DAY_OPEN_HOUR)
	hours["close"] = int(DAY_CLOSE_HOUR)
	hours["closed"] = false
	hours["always"] = false
	_set_front_open(true)
	spawn_cd = 0.0
	_plan_corruptions()
	_post("The shop light is on. Day %d starts at 8:00 AM. The front door is open." % day_number)
	return "ok"

func end_day(reason: String = "closed") -> String:
	if not day_running:
		light_on = false
		return "already closed"
	day_running = false
	light_on = false
	clock_bank = 0.0
	_set_front_open(false)
	var report := {
		"day": day_number,
		"earned": day_earned,
		"spent": day_spent,
		"profit": day_earned - day_spent,
		"gold": ledger.gold,
		"reason": reason,
		"walkouts": day_walkouts,
		"sold_out": day_sold_out.duplicate(),
	}
	day_reports.append(report)
	day_spent = 0
	if reason == "nine":
		_post("9:00 PM. The light goes out. Day %d took in %d gold." % [day_number, day_earned])
	else:
		_post("The light is off. Day %d took in %d gold." % [day_number, day_earned])
	return "ok"

func toggle_shop_light() -> String:
	if day_running:
		end_day("switch")
		return "closed"
	return "open" if start_day() == "ok" else "closed"

func _set_front_open(open: bool) -> void:
	var door := get_piece(front_door_id)
	if door.is_empty():
		return
	if bool(door.get("open", false)) == open:
		return
	door["open"] = open
	_rebuild_nav()

func nearest_door(at: Vector3, area: String, radius: float) -> Dictionary:
	var best: Dictionary = {}
	var best_d := radius
	for piece in pieces:
		if str(piece["area"]) != area:
			continue
		var kind := str(piece["kind"])
		if kind != "door" and kind != "impossible_door":
			continue
		var d: float = at.distance_to(piece["pos"])
		if d <= best_d:
			best_d = d
			best = piece
	return best

func nearest_display(at: Vector3, area: String, radius: float) -> Dictionary:
	var best: Dictionary = {}
	var best_d := radius
	for piece in pieces:
		if str(piece["area"]) != area or not piece.has("display"):
			continue
		var d: float = at.distance_to(piece["pos"])
		if d <= best_d:
			best_d = d
			best = piece
	return best

func use_door_id(id: String) -> String:
	if bool(combat.get("active", false)):
		return "in combat"
	var piece := get_piece(id)
	if piece.is_empty():
		return "none"
	var kind := str(piece["kind"])
	if kind == "impossible_door":
		return cross_door()
	if kind == "door":
		piece["open"] = not bool(piece.get("open", false))
		_rebuild_nav()
		return "open" if bool(piece["open"]) else "closed"
	return "none"

func use_nearest_door(at: Vector3, area: String, radius: float) -> String:
	var door := nearest_door(at, area, radius)
	if door.is_empty():
		return "none"
	return use_door_id(str(door["id"]))

func _ensure_doors() -> void:
	if front_door_id == "" or get_piece(front_door_id).is_empty():
		var door_fallback := ""
		for piece in pieces:
			if str(piece["kind"]) != "door" or str(piece["area"]) != "shop":
				continue
			var door_at: Vector3 = piece["pos"]
			if absf(door_at.z + 6.0) < 0.6 and absf(door_at.x) < 2.0:
				front_door_id = str(piece["id"])
				break
			if door_fallback == "":
				door_fallback = str(piece["id"])
		if get_piece(front_door_id).is_empty() and door_fallback != "":
			front_door_id = door_fallback
	if meadow_portal_id == "" or get_piece(meadow_portal_id).is_empty():
		var found := false
		for piece in pieces:
			if str(piece["kind"]) == "impossible_door" and str(piece["area"]) == "meadow":
				meadow_portal_id = str(piece["id"])
				found = true
				break
		if not found:
			var back := _spawn("impossible_door", "meadow", meadow_gate, 0, 0, true)
			back["name"] = "Shop door"
			meadow_portal_id = str(back["id"])
	var portal := get_piece(portal_id)
	if not portal.is_empty():
		var at: Vector3 = portal["pos"]
		# Older shops left this door standing in the room. It belongs in the back wall.
		if absf(at.x) < 0.05 and absf(at.z - 5.2) < 0.05:
			portal["pos"] = Vector3(0, 0, 8)
		shop_gate = portal["pos"]

func catalog_kinds() -> Array:
	var kinds: Array = content["pieces"].keys()
	kinds.sort()
	var out: Array = []
	for kind in kinds:
		if str(kind) in ["impossible_door", "sanctuary", "deposit", "craft_table", "craft_bench"]:
			continue
		var spec: Dictionary = content["pieces"][kind]
		if spec.has("unlock") and not unlocked.has(str(spec["unlock"])):
			continue
		out.append(str(kind))
	return out

func shelves_kinds() -> Array:
	# Every piece that can hold sale goods. The tall shelf leads, then the short one.
	var holders: Array = []
	for kind in catalog_kinds():
		if bool(content["pieces"][kind].get("display", false)):
			holders.append(str(kind))
	var rank := {"shelf": 0, "short_shelf": 1}
	holders.sort_custom(func(a, b):
		var a_rank := int(rank.get(str(a), 5))
		var b_rank := int(rank.get(str(b), 5))
		if a_rank != b_rank:
			return a_rank < b_rank
		return str(content["pieces"][a]["name"]) < str(content["pieces"][b]["name"])
	)
	return holders

func furniture_kinds() -> Array:
	# Shop fittings that do not display goods. Holders live on the Display tab.
	# Walls, doors, and work stations stay on the build list.
	var want: Array = ["counter", "register", "storage", "stove", "light", "furniture", "decor", "sign"]
	var allowed := {}
	for kind in catalog_kinds():
		allowed[str(kind)] = true
	var out: Array = []
	for kind in want:
		if not allowed.has(str(kind)):
			continue
		if bool(content["pieces"][kind].get("display", false)):
			continue
		out.append(str(kind))
	var extra: Array = []
	for kind in catalog_kinds():
		if out.has(str(kind)):
			continue
		if str(content["pieces"][kind].get("haven", "")) == "":
			continue
		extra.append(str(kind))
	extra.sort()
	for kind in extra:
		out.append(str(kind))
	return out

func box_mark(box: Dictionary) -> String:
	var cap := int(box.get("max", BOX_LIMIT))
	if cap < 1:
		cap = BOX_LIMIT
	return "%d/%d" % [int(box.get("qty", 0)), cap]

func _carton_room(box: Dictionary, kind: String, item: String) -> bool:
	if bool(box.get("carried", false)):
		return false
	if str(box.get("kind", "")) != kind:
		return false
	if kind == "stock" and str(box.get("item", "")) != item:
		return false
	var cap := int(box.get("max", BOX_LIMIT))
	if cap < 1:
		cap = BOX_LIMIT
	return int(box.get("qty", 0)) < cap

func _receive_cartons(kind: String, label: String, qty: int, item: String = "") -> Dictionary:
	var left := qty
	var first_id := ""
	var first_qty := 0
	var stacked := false
	var touched := 0
	while left > 0:
		var target: Dictionary = {}
		for box in deliveries:
			if _carton_room(box, kind, item):
				target = box
				break
		if not target.is_empty():
			var cap := int(target.get("max", BOX_LIMIT))
			if cap < 1:
				cap = BOX_LIMIT
				target["max"] = cap
			var take := mini(left, cap - int(target["qty"]))
			target["qty"] = int(target["qty"]) + take
			left -= take
			touched += 1
			if first_id == "":
				first_id = str(target["id"])
				first_qty = int(target["qty"])
				stacked = true
			continue
		var put := mini(left, BOX_LIMIT)
		var made := {
			"id": _nid("box"),
			"kind": kind,
			"name": label,
			"qty": put,
			"max": BOX_LIMIT,
			"pos": Vector3.ZERO,
			"carried": false,
		}
		if item != "":
			made["item"] = item
		deliveries.append(made)
		_claim_dock(made, true)
		left -= put
		touched += 1
		if first_id == "":
			first_id = str(made["id"])
			first_qty = put
	return {"id": first_id, "qty": first_qty, "stacked": stacked, "cartons": touched}

func _post_cartons(label: String, qty: int, received: Dictionary) -> void:
	if int(received.get("cartons", 1)) > 1:
		_post("%s arrived in %d boxes by the front door." % [label, int(received["cartons"])])
	elif bool(received.get("stacked", false)):
		_post("%d more %s went into the box by the front door." % [qty, label])
	else:
		_post("%s arrived in a box by the front door." % label)

func _cap_loaded_box(box: Dictionary) -> void:
	var cap := int(box.get("max", 0))
	if cap < 1:
		cap = BOX_LIMIT
		box["max"] = cap
	var overflow := int(box.get("qty", 0)) - cap
	if overflow <= 0:
		return
	box["qty"] = cap
	while overflow > 0:
		var put := mini(BOX_LIMIT, overflow)
		overflow -= put
		var extra: Dictionary = box.duplicate(true)
		extra["id"] = _nid("box")
		extra["qty"] = put
		extra["max"] = BOX_LIMIT
		extra["carried"] = false
		deliveries.append(extra)
		_claim_dock(extra, false)

func order_box(kind: String, qty: int = 1) -> Dictionary:
	if qty < 1:
		return {"ok": false, "error": "nothing to order"}
	if not content["pieces"].has(kind):
		return {"ok": false, "error": "unknown piece"}
	if str(kind) in ["impossible_door", "sanctuary", "deposit"]:
		return {"ok": false, "error": "not for sale"}
	var spec: Dictionary = content["pieces"][kind]
	if spec.has("unlock") and not unlocked.has(str(spec["unlock"])):
		return {"ok": false, "error": "locked"}
	var cost := int(spec.get("cost", 0)) * qty
	if ledger.gold < cost:
		return {"ok": false, "error": "not enough gold"}
	if cost > 0:
		ledger.spend(cost)
	gold_spent += cost
	day_spent += cost
	# Each copy is its own carton. They drop onto one pile instead of hiding inside a single box.
	var stacked := false
	var first_id := ""
	for _i in qty:
		var made := {
			"id": _nid("box"),
			"kind": kind,
			"name": str(spec["name"]),
			"qty": 1,
			"max": 1,
			"pos": Vector3.ZERO,
			"carried": false,
		}
		deliveries.append(made)
		_claim_dock(made, true)
		if first_id == "":
			first_id = str(made["id"])
		if float((made["rest"] as Vector3).y) > DOCK_FLOOR + 0.01:
			stacked = true
	if qty > 1:
		_post("%d boxes of %s arrived by the front door." % [qty, spec["name"]])
	elif stacked:
		_post("%s arrived by the front door." % str(spec["name"]))
	else:
		_post("%s arrived in a box by the front door." % str(spec["name"]))
	return {"ok": true, "id": first_id, "stacked": stacked, "qty": qty, "error": ""}

# Everything a shelf can hold and a customer can come in for: the goods made
# to sell, plus raw materials such as wood and iron ore.
func shelf_goods() -> Array:
	var out := stock_kinds()
	for item_id in content["items"].keys():
		var spec: Dictionary = content["items"][item_id]
		if goods_unlocked(str(item_id)) and not out.has(str(item_id)):
			out.append(str(item_id))
	out.sort()
	return out

func stock_kinds() -> Array:
	var out: Array = []
	for item_id in content["items"].keys():
		var spec: Dictionary = content["items"][item_id]
		if str(spec.get("cat", "")) == "product" and goods_unlocked(str(item_id)):
			out.append(str(item_id))
	out.sort()
	return out

# Every good the Order tab shows, locked ones included, earliest unlock first.
# The order does not change when the shop levels up, so a card keeps its place.
func catalog_goods() -> Array:
	var out: Array = []
	for item_id in content["items"].keys():
		var spec: Dictionary = content["items"][item_id]
		if str(spec.get("cat", "")) == "product":
			out.append(str(item_id))
	out.sort_custom(func(a, b) -> bool:
		var la: int = goods_level(str(a))
		var lb: int = goods_level(str(b))
		if la != lb:
			return la < lb
		var na := str(content["items"][a]["name"])
		var nb := str(content["items"][b]["name"])
		if na != nb:
			return na < nb
		return str(a) < str(b)
	)
	return out

# Every seed packet, locked ones included, earliest unlock first.
func catalog_seeds() -> Array:
	var out: Array = []
	for crop in crop_ids():
		out.append(str(crop))
	out.sort_custom(func(a, b) -> bool:
		var la: int = crop_level(str(a))
		var lb: int = crop_level(str(b))
		if la != lb:
			return la < lb
		var na := str(crop_spec(str(a)).get("name", a))
		var nb := str(crop_spec(str(b)).get("name", b))
		if na != nb:
			return na < nb
		return str(a) < str(b)
	)
	return out

func goods_level(item: String) -> int:
	return int(content["items"].get(item, {}).get("level", 1))

func goods_unlocked(item: String) -> bool:
	return shop_level >= goods_level(item)

func crop_level(crop: String) -> int:
	return int(crop_spec(crop).get("level", 1))

func crop_unlocked(crop: String) -> bool:
	return shop_level >= crop_level(crop)

func _default_crop() -> String:
	var best := ""
	for crop in crop_ids():
		if best == "" or crop_level(str(crop)) < crop_level(best):
			best = str(crop)
	return best

# What the next shop levels add to the Order menu, soonest first.
func upcoming_unlocks() -> Array:
	var out: Array = []
	for item_id in content["items"].keys():
		var spec: Dictionary = content["items"][item_id]
		if str(spec.get("cat", "")) == "product" and not goods_unlocked(str(item_id)):
			out.append({"level": goods_level(str(item_id)), "kind": "goods", "id": str(item_id), "name": str(spec["name"])})
	for crop in crop_ids():
		if not crop_unlocked(str(crop)):
			out.append({"level": crop_level(str(crop)), "kind": "seeds", "id": str(crop), "name": str(crop_spec(str(crop))["name"])})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["level"]) < int(b["level"]) or (int(a["level"]) == int(b["level"]) and str(a["name"]) < str(b["name"])))
	return out

func unlocks_at(level: int) -> Array:
	var names: Array = []
	for item_id in content["items"].keys():
		var spec: Dictionary = content["items"][item_id]
		if str(spec.get("cat", "")) == "product" and goods_level(str(item_id)) == level:
			names.append(str(spec["name"]))
	var seeds_now: Array = []
	for crop in crop_ids():
		if crop_level(str(crop)) == level:
			seeds_now.append("%s seeds" % crop_spec(str(crop))["name"])
	seeds_now.sort()
	return names + seeds_now

func _post_unlocks(level: int) -> void:
	var names := unlocks_at(level)
	if not names.is_empty():
		_post("New in Order: %s." % " and ".join(names))

func wholesale_price(item: String) -> int:
	return maxi(1, int(floor(float(fair_price(item)) * 0.5)))

func box_price(item: String) -> int:
	return wholesale_price(item) * BOX_LIMIT

func order_stock(item: String, qty: int = 1) -> Dictionary:
	if qty < 1:
		return {"ok": false, "error": "nothing to order"}
	if not content["items"].has(item):
		return {"ok": false, "error": "unknown item"}
	if str(content["items"][item].get("cat", "")) != "product":
		return {"ok": false, "error": "not sold in boxes"}
	if not goods_unlocked(item):
		return {"ok": false, "error": "%s unlocks at shop level %d." % [content["items"][item]["name"], goods_level(item)]}
	var spec: Dictionary = content["items"][item]
	var cost := wholesale_price(item) * qty
	if ledger.gold < cost:
		return {"ok": false, "error": "not enough gold"}
	if cost > 0:
		ledger.spend(cost)
	gold_spent += cost
	day_spent += cost
	var received := _receive_cartons("stock", str(spec["name"]), qty, item)
	_post_cartons(str(spec["name"]), qty, received)
	return {"ok": true, "id": str(received["id"]), "stacked": bool(received["stacked"]), "qty": int(received["qty"]), "error": ""}

func order_stock_boxes(item: String, boxes: int = 1) -> Dictionary:
	# A purchase is whole cartons. One buy is one full box, shown as 12/12.
	if boxes < 1:
		return {"ok": false, "error": "nothing to order"}
	if not content["items"].has(item):
		return {"ok": false, "error": "unknown item"}
	if str(content["items"][item].get("cat", "")) != "product":
		return {"ok": false, "error": "not sold in boxes"}
	if not goods_unlocked(item):
		return {"ok": false, "error": "%s unlocks at shop level %d." % [content["items"][item]["name"], goods_level(item)]}
	var spec: Dictionary = content["items"][item]
	var cost := box_price(item) * boxes
	if ledger.gold < cost:
		return {"ok": false, "error": "not enough gold"}
	if cost > 0:
		ledger.spend(cost)
	gold_spent += cost
	day_spent += cost
	var first_id := ""
	for _i in boxes:
		var made := {
			"id": _nid("box"),
			"kind": "stock",
			"item": item,
			"name": str(spec["name"]),
			"qty": BOX_LIMIT,
			"max": BOX_LIMIT,
			"pos": Vector3.ZERO,
			"carried": false,
		}
		deliveries.append(made)
		_claim_dock(made, true)
		if first_id == "":
			first_id = str(made["id"])
	if boxes == 1:
		_post("A full box of %s arrived by the front door." % str(spec["name"]))
	else:
		_post("%d full boxes of %s arrived by the front door." % [boxes, spec["name"]])
	return {"ok": true, "id": first_id, "stacked": false, "qty": BOX_LIMIT, "boxes": boxes, "error": ""}

func restock_shelf(box_id: String, shelf_id: String) -> Dictionary:
	var box := get_delivery(box_id)
	var shelf := get_piece(shelf_id)
	if box.is_empty() or str(box.get("kind")) != "stock":
		return {"ok": false, "error": "that box is not shelf stock", "moved": 0}
	if carried_box != box_id:
		return {"ok": false, "error": "pick the box up first", "moved": 0}
	if shelf.is_empty() or not shelf.has("display"):
		return {"ok": false, "error": "that is not a shelf", "moved": 0}
	var item := str(box.get("item", ""))
	var moved := 0
	while int(box["qty"]) > 0 and _commit_shelf_item(shelf, item):
		box["qty"] = int(box["qty"]) - 1
		moved += 1
	if moved <= 0:
		return {"ok": false, "error": _shelf_full_reason(shelf, item), "moved": 0}
	if str(shelf["display"].get("item", "")) == "":
		shelf["display"]["item"] = item
		_mark_stocked(item)
		shelf["display"]["target"] = mini(BOARD_LIMIT, moved)
	var left := int(box["qty"])
	if left <= 0:
		_remove_delivery(box_id)
	_post("You put %d %s on the shelf." % [moved, box["name"]])
	return {"ok": true, "moved": moved, "left": left, "error": ""}

func stock_one(box_id: String, shelf_id: String) -> Dictionary:
	var box := get_delivery(box_id)
	var shelf := get_piece(shelf_id)
	if box.is_empty() or str(box.get("kind")) != "stock":
		return {"ok": false, "error": "that box is not shelf stock"}
	if carried_box != box_id:
		return {"ok": false, "error": "pick the box up first"}
	if shelf.is_empty() or not shelf.has("display"):
		return {"ok": false, "error": "that is not a shelf"}
	if int(box.get("qty", 0)) <= 0:
		return {"ok": false, "error": "empty"}
	var item := str(box.get("item", ""))
	_ensure_boards(shelf)
	var spot := _open_slot(shelf, item)
	if spot.is_empty():
		return {"ok": false, "error": _shelf_full_reason(shelf, item)}
	box["qty"] = int(box["qty"]) - 1
	var boards: Array = shelf["display"]["boards"]
	var board: Dictionary = boards[int(spot["board"])]
	board.erase("held")
	if str(board.get("item", "")) == "":
		board["item"] = item
		_mark_stocked(item)
	board["pending"] = int(board.get("pending", 0)) + 1
	var token := _nid("air")
	air_stock.append({
		"id": token,
		"box_id": box_id,
		"shelf_id": shelf_id,
		"item": item,
		"board": int(spot["board"]),
		"slot": int(spot["slot"]),
	})
	return {"ok": true, "token": token, "item": item, "board": int(spot["board"]), "slot": int(spot["slot"]), "shelf_id": shelf_id, "error": ""}

func stock_board(box_id: String, shelf_id: String, board_i: int) -> Dictionary:
	var box := get_delivery(box_id)
	var shelf := get_piece(shelf_id)
	if box.is_empty() or str(box.get("kind")) != "stock":
		return {"ok": false, "error": "that box is not shelf stock"}
	if carried_box != box_id:
		return {"ok": false, "error": "pick the box up first"}
	if shelf.is_empty() or not shelf.has("display"):
		return {"ok": false, "error": "that is not a shelf"}
	if int(box.get("qty", 0)) <= 0:
		return {"ok": false, "error": "empty"}
	_ensure_boards(shelf)
	var boards: Array = shelf["display"]["boards"]
	if board_i < 0 or board_i >= boards.size():
		return {"ok": false, "error": "no such shelf"}
	var board: Dictionary = boards[board_i]
	var item := str(box.get("item", ""))
	var listed := str(board.get("item", ""))
	var refusal := board_refusal(item, board)
	if refusal != "":
		return {"ok": false, "error": refusal}
	var used := int(board.get("qty", 0)) + int(board.get("pending", 0))
	box["qty"] = int(box["qty"]) - 1
	board.erase("held")
	# An empty board may still name the last good. Placing something else replaces it.
	if listed == "" or (listed != item and used <= 0):
		board["item"] = item
		_mark_stocked(item)
	board["pending"] = int(board.get("pending", 0)) + 1
	var token := _nid("air")
	air_stock.append({
		"id": token,
		"box_id": box_id,
		"shelf_id": shelf_id,
		"item": item,
		"board": board_i,
		"slot": used,
	})
	return {"ok": true, "token": token, "item": item, "board": board_i, "slot": used, "shelf_id": shelf_id, "error": ""}

# Empty when a box of item can go onto board; otherwise the reason it cannot.
# A board with nothing on it takes a new item, even when it still remembers the last one.
func board_refusal(item: String, board: Dictionary) -> String:
	if not _bought_in_boxes(item):
		return "That does not go on a shelf."
	var listed := str(board.get("item", ""))
	var used := int(board.get("qty", 0)) + int(board.get("pending", 0))
	if listed != "" and listed != item and used > 0:
		var other := str(content["items"].get(listed, {}).get("name", listed))
		return "That shelf holds %s." % other
	if used >= BOARD_LIMIT:
		return "That shelf is full."
	return ""

func return_board(shelf_id: String, board_i: int) -> Dictionary:
	if carried_box != "":
		return {"ok": false, "error": "Your hands are full.", "qty": 0}
	var shelf := get_piece(shelf_id)
	if shelf.is_empty() or not shelf.has("display"):
		return {"ok": false, "error": "that is not a shelf", "qty": 0}
	_ensure_boards(shelf)
	var boards: Array = shelf["display"]["boards"]
	if board_i < 0 or board_i >= boards.size():
		return {"ok": false, "error": "no such shelf", "qty": 0}
	var board: Dictionary = boards[board_i]
	var item := str(board.get("item", ""))
	var qty := int(board.get("qty", 0))
	if item == "" or qty <= 0:
		return {"ok": false, "error": "That shelf is empty.", "qty": 0}
	if not ledger.remove("loc:" + str(shelf["id"]), item, qty):
		return {"ok": false, "error": "Those items are not on the shelf.", "qty": 0}
	board["qty"] = 0
	board["held"] = true
	var spec: Dictionary = content["items"].get(item, {})
	var name := str(spec.get("name", item))
	var box := {
		"id": _nid("box"),
		"kind": "stock",
		"item": item,
		"name": name,
		"qty": qty,
		"max": BOX_LIMIT,
		"pos": player_pos + Vector3(0.55, 0.9, 0.15),
		"carried": true,
	}
	deliveries.append(box)
	carried_box = str(box["id"])
	_post("You took %d %s off shelf %d." % [qty, name, board_i + 1])
	return {"ok": true, "id": str(box["id"]), "item": item, "qty": qty, "error": ""}

func nearest_storage(at: Vector3, area: String, radius: float) -> Dictionary:
	var best: Dictionary = {}
	var best_d := radius
	for piece in pieces:
		if str(piece["area"]) != area or not piece.has("storage"):
			continue
		var d: float = at.distance_to(piece["pos"])
		if d <= best_d:
			best_d = d
			best = piece
	return best

func storage_rows(piece_id: String) -> Array:
	var rows: Array = []
	var piece := get_piece(piece_id)
	if piece.is_empty() or not piece.has("storage"):
		return rows
	var bag: Dictionary = ledger.locations.get("loc:" + piece_id, {})
	for key in bag.keys():
		var qty := int(bag[key])
		if qty <= 0:
			continue
		var item := str(key)
		var spec: Dictionary = content["items"].get(item, {})
		rows.append({"item": item, "name": str(spec.get("name", item)), "qty": qty, "boxable": _bought_in_boxes(item)})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["name"]) < str(b["name"]))
	return rows

func storage_fill(piece_id: String) -> Vector2i:
	var piece := get_piece(piece_id)
	if piece.is_empty() or not piece.has("storage"):
		return Vector2i.ZERO
	return Vector2i(ledger.total("loc:" + piece_id), int(piece["storage"]["capacity"]))

func store_carried(piece_id: String) -> Dictionary:
	var piece := get_piece(piece_id)
	if piece.is_empty() or not piece.has("storage"):
		return {"ok": false, "error": "That is not a storage chest.", "moved": 0}
	if carried_box == "":
		return {"ok": false, "error": "Your hands are empty.", "moved": 0}
	var box := get_delivery(carried_box)
	if str(box.get("kind", "")) != "stock":
		return {"ok": false, "error": "Only boxes of shop goods go in the chest.", "moved": 0}
	var loc := "loc:" + piece_id
	var item := str(box.get("item", ""))
	var added := ledger.add(loc, item, int(box.get("qty", 0)))
	if added <= 0:
		return {"ok": false, "error": "The chest is full.", "moved": 0}
	box["qty"] = int(box["qty"]) - added
	var left := int(box["qty"])
	if left <= 0:
		_remove_delivery(str(box["id"]))
	_post("You put %d %s in the chest." % [added, str(box.get("name", item))])
	return {"ok": true, "moved": added, "left": left, "item": item, "error": ""}

func take_from_storage(piece_id: String, item: String) -> Dictionary:
	var piece := get_piece(piece_id)
	if piece.is_empty() or not piece.has("storage"):
		return {"ok": false, "error": "That is not a storage chest.", "qty": 0}
	if carried_box != "":
		return {"ok": false, "error": "Your hands are full.", "qty": 0}
	if not _bought_in_boxes(item):
		return {"ok": false, "error": "That does not go on a shelf.", "qty": 0}
	var loc := "loc:" + piece_id
	var qty := mini(BOX_LIMIT, ledger.count(loc, item))
	if qty <= 0 or not ledger.remove(loc, item, qty):
		return {"ok": false, "error": "None left in the chest.", "qty": 0}
	var box := _stock_box_from(item, qty, player_pos + Vector3(0.55, 0.9, 0.15))
	box["carried"] = true
	deliveries.append(box)
	carried_box = str(box["id"])
	_post("Took a box of %d %s from the chest." % [qty, str(box["name"])])
	return {"ok": true, "id": str(box["id"]), "item": item, "qty": qty, "error": ""}

# One unit of anything in the chest, including ingredients, for the circle.
func take_one_from_storage(piece_id: String, item: String) -> Dictionary:
	var piece := get_piece(piece_id)
	if piece.is_empty() or not piece.has("storage"):
		return {"ok": false, "error": "That is not a storage chest.", "qty": 0}
	if carried_box != "":
		return {"ok": false, "error": "Your hands are full.", "qty": 0}
	var loc := "loc:" + piece_id
	if ledger.count(loc, item) <= 0 or not ledger.remove(loc, item, 1):
		return {"ok": false, "error": "None left in the chest.", "qty": 0}
	var box := _stock_box_from(item, 1, player_pos + Vector3(0.55, 0.9, 0.15))
	box["carried"] = true
	deliveries.append(box)
	carried_box = str(box["id"])
	_post("Took 1 %s from the chest." % str(box["name"]))
	return {"ok": true, "id": str(box["id"]), "item": item, "qty": 1, "error": ""}

func _stock_box_from(item: String, qty: int, at: Vector3) -> Dictionary:
	var spec: Dictionary = content["items"].get(item, {})
	return {
		"id": _nid("box"),
		"kind": "stock",
		"item": item,
		"name": str(spec.get("name", item)),
		"qty": qty,
		"max": BOX_LIMIT,
		"pos": at,
		"carried": false,
	}

func land_stock(token: String) -> void:
	var row: Dictionary = {}
	for entry in air_stock:
		if str(entry.get("id", "")) == token:
			row = entry
			break
	if row.is_empty():
		return
	air_stock.erase(row)
	var piece := get_piece(str(row.get("shelf_id", "")))
	if piece.is_empty() or not piece.has("display"):
		_finish_box_if_done(str(row.get("box_id", "")))
		return
	_ensure_boards(piece)
	var boards: Array = piece["display"]["boards"]
	var board_i := int(row.get("board", 0))
	if board_i < 0 or board_i >= boards.size():
		_finish_box_if_done(str(row.get("box_id", "")))
		return
	var board: Dictionary = boards[board_i]
	board["pending"] = maxi(0, int(board.get("pending", 0)) - 1)
	var item := str(row.get("item", ""))
	var added := ledger.add("loc:" + str(piece["id"]), item, 1)
	if added > 0:
		if str(board.get("item", "")) == "":
			board["item"] = item
			_mark_stocked(item)
		board["qty"] = int(board.get("qty", 0)) + added
		if str(piece["display"].get("item", "")) == "":
			piece["display"]["item"] = item
			_mark_stocked(item)
			piece["display"]["target"] = mini(BOARD_LIMIT, int(board["qty"]))
	_finish_box_if_done(str(row.get("box_id", "")))

func _land_all_air() -> void:
	var ids: Array = []
	for entry in air_stock:
		ids.append(str(entry.get("id", "")))
	for token in ids:
		land_stock(str(token))

func _finish_box_if_done(box_id: String) -> void:
	var box := get_delivery(box_id)
	if box.is_empty() or int(box.get("qty", 0)) > 0:
		return
	for entry in air_stock:
		if str(entry.get("box_id", "")) == box_id:
			return
	_remove_delivery(box_id)

func board_count(piece: Dictionary) -> int:
	match str(piece.get("kind", "")):
		"shelf":
			return 3
		"short_shelf":
			return 2
		"display":
			return 1
		_:
			return 1

func _ensure_boards(piece: Dictionary) -> void:
	if not piece.has("display") or not (piece["display"] is Dictionary):
		return
	var display: Dictionary = piece["display"]
	var n := board_count(piece)
	var boards: Array = display.get("boards", [])
	var fresh: Array = []
	for i in n:
		if i < boards.size() and boards[i] is Dictionary:
			var kept: Dictionary = boards[i]
			var row := {
				"item": str(kept.get("item", "")),
				"qty": int(kept.get("qty", 0)),
				"pending": int(kept.get("pending", 0)),
			}
			if bool(kept.get("held", false)):
				row["held"] = true
			fresh.append(row)
		else:
			fresh.append({"item": "", "qty": 0, "pending": 0})
	display["boards"] = fresh
	display["capacity"] = n * BOARD_LIMIT
	var loc := "loc:" + str(piece["id"])
	ledger.set_capacity(loc, n * BOARD_LIMIT)
	var bag: Dictionary = ledger.locations.get(loc, {})
	var seen := {}
	for item_key in bag.keys():
		seen[str(item_key)] = true
		_match_board_stock(piece, fresh, str(item_key), int(bag[item_key]))
	for board in fresh:
		var listed := str(board.get("item", ""))
		if listed != "" and not seen.has(listed):
			_match_board_stock(piece, fresh, listed, 0)

func _in_hand(piece_id: String, item: String) -> int:
	var n := 0
	for c in customers:
		if typeof(c) != TYPE_DICTIONARY:
			continue
		var who: Dictionary = c
		for line in who.get("basket", []):
			if typeof(line) != TYPE_DICTIONARY:
				continue
			var row: Dictionary = line
			if str(row.get("display_id", "")) != piece_id or str(row.get("item", "")) != item:
				continue
			n += int(row.get("qty", 0))
	return n

func _match_board_stock(piece: Dictionary, fresh: Array, item: String, owned: int) -> void:
	# What is drawn is what is still on the wood. A charm in a customer's hands is already gone.
	var should := maxi(0, owned - _in_hand(str(piece.get("id", "")), item))
	var shown := 0
	for board in fresh:
		if str(board.get("item", "")) == item:
			shown += int(board.get("qty", 0))
	if shown > should:
		var drop := shown - should
		for i in range(fresh.size() - 1, -1, -1):
			if drop <= 0:
				break
			var board: Dictionary = fresh[i]
			if str(board.get("item", "")) != item:
				continue
			var take := mini(drop, int(board.get("qty", 0)))
			board["qty"] = int(board.get("qty", 0)) - take
			drop -= take
			if int(board.get("qty", 0)) <= 0 and int(board.get("pending", 0)) <= 0:
				# The board is empty, but it still knows what it last held.
				board["qty"] = 0
		return
	var extra := should - shown
	while extra > 0:
		var spot := _open_slot(piece, item, true)
		if spot.is_empty():
			spot = _open_slot(piece, item)
		if spot.is_empty():
			break
		var board: Dictionary = fresh[int(spot["board"])]
		var room := BOARD_LIMIT - int(board.get("qty", 0)) - int(board.get("pending", 0))
		var take := mini(extra, room)
		if take <= 0:
			break
		if str(board.get("item", "")) == "":
			board["item"] = item
			_mark_stocked(item)
		board["qty"] = int(board.get("qty", 0)) + take
		extra -= take

func shelf_face(piece: Dictionary) -> String:
	_ensure_boards(piece)
	var bits: PackedStringArray = []
	var boards: Array = piece.get("display", {}).get("boards", [])
	for board in boards:
		bits.append("%s:%d:%d" % [str(board.get("item", "")), int(board.get("qty", 0)), int(board.get("pending", 0))])
	return ",".join(bits)

func _open_slot(piece: Dictionary, item: String, skip_held: bool = false) -> Dictionary:
	if not piece.has("display"):
		return {}
	var boards: Array = piece["display"].get("boards", [])
	var empty_i := -1
	for i in boards.size():
		var board: Dictionary = boards[i]
		if skip_held and bool(board.get("held", false)):
			continue
		var used := int(board.get("qty", 0)) + int(board.get("pending", 0))
		if str(board.get("item", "")) == item and used < BOARD_LIMIT:
			return {"board": i, "slot": used}
		if str(board.get("item", "")) == "" and used == 0 and empty_i < 0:
			empty_i = i
	if empty_i >= 0:
		return {"board": empty_i, "slot": 0}
	return {}

func _commit_shelf_item(piece: Dictionary, item: String, skip_held: bool = false) -> bool:
	_ensure_boards(piece)
	var spot := _open_slot(piece, item, skip_held)
	if spot.is_empty():
		return false
	var added := ledger.add("loc:" + str(piece["id"]), item, 1)
	if added <= 0:
		return false
	var board: Dictionary = piece["display"]["boards"][int(spot["board"])]
	board.erase("held")
	if str(board.get("item", "")) == "":
		board["item"] = item
		_mark_stocked(item)
	board["qty"] = int(board.get("qty", 0)) + added
	return true

func _shelf_full_reason(piece: Dictionary, item: String) -> String:
	_ensure_boards(piece)
	for board in piece["display"]["boards"]:
		if str(board.get("item", "")) == item:
			return "That shelf of %s is full." % str(content["items"].get(item, {}).get("name", item))
	return "Each shelf already holds something else."

func on_display(item: String) -> int:
	var n := 0
	for piece in pieces:
		if not piece.has("display"):
			continue
		for board in piece["display"].get("boards", []):
			if str(board.get("item", "")) == item:
				n += int(board.get("qty", 0)) + int(board.get("pending", 0))
	return n

func _mark_stocked(item: String) -> void:
	var id := _base(item)
	if id != "" and not ever_stocked.has(id):
		ever_stocked.append(id)

func _check_sold_out(item: String) -> void:
	if not day_running or day_sold_out.has(item) or on_display(item) > 0 or not ever_stocked.has(_base(item)) or not sold_in_order_tab(item):
		return
	day_sold_out.append(item)
	var name := str(content["items"].get(_base(item), {}).get("name", item))
	_post("No more %s on your shelves. Fill them again." % name)

func _check_low_stock(item: String) -> void:
	if not day_running or day_low.has(item):
		return
	var n := on_display(item)
	if n <= 0 or n > 2:
		return
	day_low.append(item)
	var name := str(content["items"].get(_base(item), {}).get("name", item))
	_post("Only %d %s left on your shelves." % [n, name])

func _dock_columns() -> Array:
	# Just inside the front wall, left and right of the door, clear of the sign at the middle.
	var spots: Array = []
	# Never on the deposit square, where a box would be in the way.
	var pad := get_piece(deposit_id)
	var xs := [-2.3, 2.3, -3.5, 3.5, -4.7, 4.7]
	var zs := [-4.15, -3.25, -2.35]
	for z in zs:
		for x in xs:
			if not pad.is_empty() and absf(float(x) - (pad["pos"] as Vector3).x) < 1.4 and absf(float(z) - (pad["pos"] as Vector3).z) < 1.4:
				continue
			# Nor where the counter and whoever minds it stand.
			if float(x) > 0.0 and float(x) < 4.0:
				continue
			spots.append(Vector2(float(x), float(z)))
	return spots

func _stack_count_at(x: float, z: float, ignore_id: String) -> int:
	var n := 0
	for box in deliveries:
		if str(box.get("id", "")) == ignore_id or bool(box.get("carried", false)) or not box.has("rest"):
			continue
		var rest: Vector3 = box["rest"]
		if absf(rest.x - x) < 0.25 and absf(rest.z - z) < 0.25:
			n += 1
	return n

func _claim_dock(box: Dictionary, drop: bool) -> void:
	var columns: Array = _dock_columns()
	var spot: Vector2 = columns[0]
	var level := 0
	var placed := false
	for col in columns:
		var at: Vector2 = col
		var n := _stack_count_at(at.x, at.y, str(box.get("id", "")))
		if n < STACK_MAX:
			spot = at
			level = n
			placed = true
			break
	if not placed:
		var last: Vector2 = columns[columns.size() - 1]
		spot = last
		level = _stack_count_at(last.x, last.y, str(box.get("id", "")))
	var rest := Vector3(spot.x, DOCK_FLOOR + float(level) * CARTON_H, spot.y)
	box["rest"] = rest
	box["vy"] = 0.0
	if drop:
		box["pos"] = rest + Vector3(0, CARTON_DROP, 0)
		box["fall_delay"] = float(level) * FALL_GAP
	else:
		box["pos"] = rest
		box["fall_delay"] = 0.0

func _surface_y(x: float, z: float) -> float:
	var prep := _prep_under(x, z)
	if not prep.is_empty():
		return prep_top(prep)
	if _on_interior_floor(x, z):
		return DOCK_FLOOR
	return 0.0

func _land_at(x: float, z: float, ignore_id: String) -> Vector3:
	var best_x := x
	var best_z := z
	var best_n := -1
	for other in deliveries:
		if str(other.get("id", "")) == ignore_id or bool(other.get("carried", false)) or not other.has("rest"):
			continue
		var rest: Vector3 = other["rest"]
		if absf(rest.x - x) < 0.55 and absf(rest.z - z) < 0.42:
			var n := _stack_count_at(rest.x, rest.z, ignore_id)
			if n > best_n:
				best_n = n
				best_x = rest.x
				best_z = rest.z
	if best_n >= 0:
		return Vector3(best_x, _surface_y(best_x, best_z) + float(best_n) * CARTON_H, best_z)
	var ground := _surface_y(x, z)
	return Vector3(x, ground, z)

func _resettle_column(x: float, z: float) -> void:
	var pile: Array = []
	for box in deliveries:
		if bool(box.get("carried", false)) or not box.has("rest"):
			continue
		var rest: Vector3 = box["rest"]
		if absf(rest.x - x) > 0.25 or absf(rest.z - z) > 0.25:
			continue
		pile.append(box)
	pile.sort_custom(func(a, b):
		return float((a["rest"] as Vector3).y) < float((b["rest"] as Vector3).y)
	)
	var base := _surface_y(x, z)
	for i in pile.size():
		var box: Dictionary = pile[i]
		var rest := Vector3(x, base + float(i) * CARTON_H, z)
		var pos: Vector3 = box["pos"]
		box["rest"] = rest
		pos.x = x
		pos.z = z
		if pos.y < rest.y:
			pos.y = rest.y
			box["vy"] = 0.0
		box["pos"] = pos

func _tick_boxes(dt: float) -> void:
	for box in deliveries:
		if bool(box.get("carried", false)) or not box.has("rest"):
			continue
		var delay := float(box.get("fall_delay", 0.0))
		if delay > 0.0:
			box["fall_delay"] = maxf(0.0, delay - dt)
			continue
		var rest: Vector3 = box["rest"]
		var pos: Vector3 = box["pos"]
		var vy := float(box.get("vy", 0.0))
		if pos.y <= rest.y + 0.001 and absf(vy) < 0.001:
			box["pos"] = rest
			box["vy"] = 0.0
			continue
		vy -= 22.0 * dt
		pos.x = rest.x
		pos.z = rest.z
		pos.y += vy * dt
		if pos.y <= rest.y:
			pos.y = rest.y
			vy = 0.0
		box["vy"] = vy
		box["pos"] = pos

func _explode_fixture(box: Dictionary) -> void:
	if str(box.get("kind", "")) == "stock":
		return
	var extra := int(box.get("qty", 1)) - 1
	box["qty"] = 1
	box["max"] = 1
	if extra <= 0:
		return
	for _i in extra:
		var one: Dictionary = box.duplicate(true)
		one["id"] = _nid("box")
		one["qty"] = 1
		one["max"] = 1
		one["carried"] = false
		deliveries.append(one)
		_claim_dock(one, false)

func get_delivery(id: String) -> Dictionary:
	for box in deliveries:
		if str(box["id"]) == id:
			return box
	return {}

func nearest_delivery(at: Vector3, radius: float) -> Dictionary:
	var best: Dictionary = {}
	var best_d := radius
	for box in deliveries:
		if bool(box["carried"]):
			continue
		var d: float = at.distance_to(box["pos"])
		if d <= best_d:
			best_d = d
			best = box
	return best

func grab_box(id: String) -> String:
	if carried_box != "":
		return "You can only carry one box."
	var box := get_delivery(id)
	if box.is_empty() or bool(box.get("carried", false)):
		return "no box"
	if box.has("ship"):
		if float(box["ship"]) > SHIP_HOLD:
			return "That box is already on its way."
		box.erase("ship")
	if str(box.get("reserved_by", "")) != "":
		box["reserved_by"] = ""
	# A fixture stack is several cartons. Lift one. A stock box is one carton of goods.
	if str(box.get("kind")) != "stock" and int(box.get("qty", 1)) > 1:
		box["qty"] = int(box["qty"]) - 1
		var one := {
			"id": _nid("box"),
			"kind": str(box["kind"]),
			"name": str(box["name"]),
			"qty": 1,
			"max": int(box.get("max", BOX_LIMIT)),
			"pos": box["pos"],
			"carried": true,
		}
		if box.has("item"):
			one["item"] = box["item"]
		deliveries.append(one)
		carried_box = str(one["id"])
		return "ok"
	var left: Vector3 = box["rest"] if box.has("rest") else box["pos"]
	box["carried"] = true
	box["fall_delay"] = 0.0
	carried_box = id
	_resettle_column(left.x, left.z)
	return "ok"

func drop_carried(at: Vector3) -> void:
	var box := get_delivery(carried_box)
	var id := carried_box
	carried_box = ""
	if box.is_empty():
		return
	box["carried"] = false
	box["area"] = view_area
	var land := _land_at(at.x, at.z, id)
	var pos: Vector3 = box["pos"]
	box["rest"] = land
	box["vy"] = 0.0
	box["fall_delay"] = 0.0
	var start_y := pos.y
	if start_y < land.y:
		start_y = land.y
	box["pos"] = Vector3(land.x, start_y, land.z)

func follow_carried(at: Vector3) -> void:
	var box := get_delivery(carried_box)
	if box.is_empty():
		carried_box = ""
		return
	box["pos"] = Vector3(at.x + 0.55, 0.9, at.z + 0.15)

func place_from_box(id: String, area: String, pos: Vector3, rot: int = 0, floor: int = 0) -> Dictionary:
	var box := get_delivery(id)
	if box.is_empty():
		return {"ok": false, "error": "no box"}
	if carried_box != id:
		return {"ok": false, "error": "pick the box up first"}
	if str(box.get("kind")) == "stock":
		return {"ok": false, "error": "click a shelf to unload this box"}
	if int(box["qty"]) <= 0:
		return {"ok": false, "error": "empty"}
	var placed: Dictionary = place_piece(str(box["kind"]), area, pos, rot, floor, false)
	if not bool(placed.get("ok", false)):
		return placed
	box["qty"] = int(box["qty"]) - 1
	var left := int(box["qty"])
	if left <= 0:
		_remove_delivery(id)
	return {"ok": true, "id": str(placed.get("id", "")), "left": left, "error": ""}

func _remove_delivery(id: String) -> void:
	if carried_box == id:
		carried_box = ""
	var x := 0.0
	var z := 0.0
	var had := false
	for i in range(deliveries.size() - 1, -1, -1):
		if str(deliveries[i]["id"]) == id:
			if deliveries[i].has("rest") and not bool(deliveries[i].get("carried", false)):
				var rest: Vector3 = deliveries[i]["rest"]
				x = rest.x
				z = rest.z
				had = true
			deliveries.remove_at(i)
	if had:
		_resettle_column(x, z)

func shop_open() -> bool:
	if not day_running or not light_on:
		return false
	if bool(hours["closed"]):
		return false
	if bool(hours["always"]):
		return true
	var h := hour()
	var a := float(hours["open"])
	var b := float(hours["close"])
	if a == b:
		return true
	if a < b:
		return h >= a and h < b
	return h >= a or h < b

func set_hours(open_h: int, close_h: int, always: bool, closed: bool) -> void:
	hours = {"open": open_h, "close": close_h, "always": always, "closed": closed}

func fair_price(item: String) -> int:
	var base := _base(item)
	if not content["items"].has(base):
		return 1
	var spec: Dictionary = content["items"][base]
	var q := _quality(item)
	var qm := float(content["quality_value"].get(q, 1.0))
	var markup := float(markups.get(str(spec["cat"]), 1.0))
	return maxi(1, int(round(float(spec["value"]) * qm * markup)))

func price_of(item: String) -> int:
	var base := _base(item)
	if price_overrides.has(item):
		return int(price_overrides[item])
	if price_overrides.has(base):
		return int(price_overrides[base])
	return fair_price(item)

func set_price(item: String, price: int) -> String:
	var fair := fair_price(item)
	if price < int(floor(float(fair) * float(content["economy"]["min_price_ratio"]))):
		return "below cost"
	price_overrides[_base(item)] = price
	return "ok"

func set_markup(cat: String, mult: float) -> void:
	markups[cat] = clampf(mult, 0.5, 2.5)

func _tick_customers(dt: float) -> void:
	if not shop_open():
		for c in customers:
			if str(c["phase"]) != "leave":
				_release_hold(c)
				c["phase"] = "leave"
				c["dest"] = _exit_of(c)
				c["path"] = []
		_move_customers(dt)
		_drop_gone()
		return
	spawn_cd -= dt
	_spawn_due_corruptions()
	_tick_purify(dt)
	var interval := _customer_interval()
	var invasion := str(omen.get("kind", "")) == "invasion" and str(omen.get("state", "")) == "open"
	if not invasion and spawn_cd <= 0.0 and customers.size() < 6:
		spawn_cd = interval
		_spawn_customer(false)
	_send_cashier()
	_move_customers(dt)
	_arrange_queue()
	_help_customers()
	_watch_thieves()
	_drop_gone()

func spawn_test_customer() -> String:
	return _spawn_customer(true)

func _spawn_customer(forced: bool) -> String:
	var options: Array = content["customers"]
	var picked: Dictionary = options[0]
	if not forced:
		var bag: Array = []
		for opt in options:
			var window: Array = opt["hours"]
			var h := hour()
			if h >= float(window[0]) and h < float(window[1]):
				for i in range(int(opt["weight"])):
					bag.append(opt)
		if bag.is_empty():
			return ""
		picked = bag[rng.randi() % bag.size()]
	else:
		for opt in options:
			if str(opt["type"]) == "villager":
				picked = opt
	var budget_range: Array = picked["budget"]
	var persona := _personality_for(str(picked["type"]))
	var patience := float(picked["patience"])
	if persona == "impatient":
		patience *= 0.72
	var extra := 0.55
	if persona == "curious":
		extra = 0.8
	var c := {
		"id": _nid("c"),
		"type": str(picked["type"]),
		"personality": persona,
		"budget": rng.randi_range(int(budget_range[0]), int(budget_range[1])),
		"tags": picked["tags"],
		"patience": patience,
		"max_patience": patience,
		"mood": 64,
		"help": "",
		"helped": false,
		"thief": false,
		"pos": _spawn_point(),
		"floor": 0,
		"phase": "approach",
		"dest": _door_mouth(),
		"path": [],
		"path_i": 0,
		"display_id": "",
		"item": "",
		"price": 0,
		"qty": 0,
		"basket": [],
		"wait": 0.0,
		"gone": false,
		"extra_chance": extra,
		"coin": 0.0,
	}
	_choose_good(c)
	c["lane"] = c["pos"].x
	c["phase"] = "approach"
	c["dest"] = Vector3(c["pos"].x, 0, _door_mouth().z)
	c["path"] = []
	c["path_i"] = 0
	c["home"] = c["pos"]
	customers.append(c)
	return str(c["id"])

func _plan_corruptions() -> void:
	# One to three visits, spread through the open hours. The roll is the day number,
	# so the shop's other random choices stay on their own sequence.
	event_rng.seed = 4103 + day_number * 97
	var n := 1 + (absi(day_number * 13 + 5) % 3)
	corrupt_plan = []
	corrupt_next_i = 0
	for i in n:
		corrupt_plan.append(9.0 + 11.0 * (float(i) + 0.45) / float(n))

func _spawn_due_corruptions() -> void:
	if not shop_open():
		return
	var h := hour()
	while corrupt_next_i < corrupt_plan.size() and h + 0.001 >= float(corrupt_plan[corrupt_next_i]):
		if customers.size() >= 6:
			return
		corrupt_next_i += 1
		spawn_corrupted()

func spawn_corrupted() -> String:
	var options: Array = content["customers"]
	if options.is_empty():
		return ""
	var picked: Dictionary = options[event_rng.randi() % options.size()]
	var persona := _personality_for(str(picked["type"]))
	var c := {
		"id": _nid("c"),
		"type": str(picked["type"]),
		"personality": persona,
		"budget": 999,
		"tags": picked["tags"],
		"patience": float(picked["patience"]),
		"max_patience": float(picked["patience"]),
		"mood": 40,
		"help": "",
		"helped": false,
		"thief": false,
		"corrupted": true,
		"purified": false,
		"corrupt_need": 5 + event_rng.randi_range(0, 2),
		"spread_rolled": false,
		"pos": _spawn_point(),
		"floor": 0,
		"phase": "approach",
		"dest": _door_mouth(),
		"path": [],
		"path_i": 0,
		"display_id": "",
		"item": "",
		"price": 0,
		"qty": 0,
		"basket": [],
		"wait": 0.0,
		"gone": false,
		"extra_chance": 0.0,
		"coin": 0.0,
		"say": "A purple cloud hangs over them.",
		"say_t": 3.0,
	}
	_choose_good(c)
	c["lane"] = c["pos"].x
	c["phase"] = "approach"
	c["dest"] = Vector3(c["pos"].x, 0, _door_mouth().z)
	c["path"] = []
	c["path_i"] = 0
	c["home"] = c["pos"]
	customers.append(c)
	_post("A customer under a dark spell is coming. Press Purify when you are next to them.")
	return str(c["id"])

func _customer_interval() -> float:
	# 40% more often than the old 18-second reputation curve.
	var gap := 18.0 * (70.0 / float(reputation + 30)) / 1.4
	return gap * 0.8 if perks.has("perk:rare_contracts") else gap

# Customers walk in along the sidewalk in front of the shop, from either end of the street.
const SIDEWALK_LANES := [-7.9, -8.7, -7.3]
const STREET_END := 20.8

func _map_edge() -> Vector3:
	return Vector3(-STREET_END, 0, SIDEWALK_LANES[0])

func _spawn_point() -> Vector3:
	var n := customers.size()
	var side := -1.0 if n % 2 == 0 else 1.0
	var lane: float = SIDEWALK_LANES[(n / 2) % SIDEWALK_LANES.size()]
	return Vector3(side * STREET_END, 0, lane)

func _exit_of(c: Dictionary) -> Vector3:
	var home: Variant = c.get("home", null)
	if home is Vector3:
		return home
	return _map_edge()

func _door_mouth() -> Vector3:
	var door := get_piece(front_door_id)
	if door.is_empty():
		return Vector3(0, 0, -7.3)
	return door["pos"] + Vector3(0, 0, -1.35)

func _walk_out(c: Dictionary, impatient: bool = false) -> void:
	# Bare shelves cost the point a sale would have earned, but never push a shop
	# below where it started; only customers kept waiting can sink it further.
	_release_hold(c)
	c["phase"] = "leave"
	c["dest"] = _exit_of(c)
	c["path"] = []
	if not bool(c.get("walked_out", false)):
		c["walked_out"] = true
		day_walkouts += 1
		var floor_rep := 0 if impatient else int(content["economy"]["start_reputation"])
		if reputation > floor_rep:
			reputation -= 1

# XP for completing a checkout, on top of what the goods themselves earn.
const SALE_XP := 5

const SULK_SECONDS := 1.5
const SAY_SECONDS := 4.0

# A customer who leaves empty handed stops, says what they came for, then goes.
func _leave_disappointed(c: Dictionary) -> void:
	var want := _wanted_item(c)
	_walk_out(c)
	if want == "" or not ever_stocked.has(_base(want)) or not sold_in_order_tab(want):
		return
	c["wanted"] = want
	c["say"] = "Aww, I came here for %s" % str(content["items"][want]["name"])
	c["say_t"] = SAY_SECONDS
	c["phase"] = "sulk"
	c["sulk_t"] = SULK_SECONDS

# Customers only miss shop goods you can order from the Order tab. Stone,
# wildflowers, iron and the rest of what you gather can sell, but nobody comes
# in upset that they are gone.
func sold_in_order_tab(item: String) -> bool:
	return str(content["items"].get(_base(item), {}).get("cat", "")) == "product"

func _wanted_item(c: Dictionary) -> String:
	var heading := _base(str(c.get("item", "")))
	if heading != "" and content["items"].has(heading):
		return heading
	var tags: Array = c.get("tags", [])
	var best: Array = []
	var best_score := -1
	for item in stock_kinds():
		var id := str(item)
		if on_display(id) > 0:
			continue
		var score := 0
		for tag in content["items"][id].get("tags", []):
			if tags.has(tag):
				score += 2
				break
		if day_sold_out.has(id):
			score += 1
		if score > best_score:
			best_score = score
			best = [id]
		elif score == best_score:
			best.append(id)
	if best.is_empty():
		return ""
	return str(best[rng.randi() % best.size()])

func _aim_shelf(c: Dictionary) -> void:
	var piece := get_piece(str(c.get("display_id", "")))
	if piece.is_empty():
		if not _choose_good(c):
			_leave_disappointed(c)
		return
	c["phase"] = "to_shelf"
	c["dest"] = shop_front(piece)
	c["path"] = []
	c["path_i"] = 0
	c["wait"] = 0.0

func _ensure_approach() -> void:
	var b: Dictionary = bounds["shop"]
	var mn: Vector2 = b["min"]
	var mx: Vector2 = b["max"]
	bounds["shop"] = {
		"min": Vector2(minf(mn.x, -SHOP_FLOOR_HALF), minf(mn.y, -SHOP_FLOOR_HALF)),
		"max": Vector2(maxf(mx.x, SHOP_FLOOR_HALF), maxf(mx.y, SHOP_FLOOR_HALF)),
	}
	for z in [-16, -14, -12, -10]:
		for x in [-2, 0, 2]:
			var occupied := false
			for piece in pieces:
				if str(piece.get("kind", "")) != "floor" or str(piece.get("area", "")) != "shop":
					continue
				var at: Vector3 = piece["pos"]
				if absf(at.x - float(x)) < 0.2 and absf(at.z - float(z)) < 0.2:
					occupied = true
					break
			if not occupied:
				_spawn("floor", "shop", Vector3(x, 0, z), 0, 0, true)
	_ensure_shop_corners()

# Wall bays are 2 m long and 0.4 m thick, so a bay centered on a corner sticks
# out past the other wall, and a corner with no bay leaves a gap. Each corner
# gets a short return on both walls that stops on the other wall's outer face.
const WALL_FACE := 0.2
const CORNER_LAP := 0.05

func _ensure_shop_corners() -> void:
	_pull_front_corner_juts()
	# Front corners, west and east: the side wall meets the front wall.
	_ensure_wall_span(false, -8.0, -6.0 - WALL_FACE, -5.0 + CORNER_LAP)
	_ensure_wall_span(true, -6.0, -8.0 - WALL_FACE, -7.0 + CORNER_LAP)
	_ensure_wall_span(false, 8.0, -6.0 - WALL_FACE, -5.0 + CORNER_LAP)
	_ensure_wall_span(true, -6.0, 8.0 + WALL_FACE, 7.0 - CORNER_LAP)
	# Back-left corner, between the otherworld door and the fireplace.
	_ensure_wall_span(false, -8.0, 8.0 + WALL_FACE, 7.0 - CORNER_LAP)
	_ensure_wall_span(true, 8.0, -8.0 - WALL_FACE, -7.0 + CORNER_LAP)

func _pull_front_corner_juts() -> void:
	for piece in pieces:
		if str(piece.get("kind", "")) != "wall" or str(piece.get("area", "")) != "shop":
			continue
		if int(piece.get("rot", 0)) % 2 == 0:
			continue
		var at: Vector3 = piece["pos"]
		if absf(absf(at.x) - 8.0) > 0.25 or at.z < -6.4 or at.z > -5.2:
			continue
		var south := at.z - float(piece["w"]) * 0.5
		if south >= -6.0 - WALL_FACE - 0.04:
			continue
		var north := at.z + float(piece["w"]) * 0.5
		if north <= -4.99:
			north = -5.0 + CORNER_LAP
		var face := -6.0 - WALL_FACE
		piece["rot"] = 1
		piece["w"] = north - face
		piece["pos"] = Vector3(at.x, at.y, (north + face) * 0.5)

func _ensure_wall_span(along_x: bool, line: float, a: float, b: float) -> void:
	var lo := minf(a, b)
	var hi := maxf(a, b)
	if _wall_span_covered(along_x, line, lo, hi):
		return
	var mid := (lo + hi) * 0.5
	var pos := Vector3(mid, 0, line) if along_x else Vector3(line, 0, mid)
	var wall := _spawn("wall", "shop", pos, 0 if along_x else 1, 0, true)
	wall["w"] = hi - lo

func _wall_span_covered(along_x: bool, line: float, lo: float, hi: float) -> bool:
	for piece in pieces:
		if str(piece.get("kind", "")) != "wall" or str(piece.get("area", "")) != "shop":
			continue
		if (int(piece.get("rot", 0)) % 2 == 0) != along_x:
			continue
		var at: Vector3 = piece["pos"]
		var half := float(piece["w"]) * 0.5
		if along_x:
			if absf(at.z - line) > 0.25:
				continue
			if at.x - half <= lo + 0.08 and at.x + half >= hi - 0.08:
				return true
		else:
			if absf(at.x - line) > 0.25:
				continue
			if at.z - half <= lo + 0.08 and at.z + half >= hi - 0.08:
				return true
	return false

# The big hearth stands against the west wall, facing into the shop. An older
# shop gets one on load at the first spot along that wall nothing else stands on.
const FIREPLACE_SPOTS := [Vector3(-7.3, 0, -1.0), Vector3(-7.3, 0, 4.0), Vector3(-7.3, 0, 1.5), Vector3(-7.3, 0, -3.5)]

func _ensure_fireplace() -> void:
	for piece in pieces:
		if str(piece.get("kind", "")) == "fireplace":
			return
	if not content["pieces"].has("fireplace"):
		return
	var spec: Dictionary = content["pieces"]["fireplace"]
	for spot in FIREPLACE_SPOTS:
		var at: Vector3 = spot
		# Turned three quarters so the opening faces east, into the room.
		var half := Vector2(float(spec["d"]) * 0.5, float(spec["w"]) * 0.5)
		if _footprint_clear("shop", at, half):
			var hearth := _spawn("fireplace", "shop", at, 3, 0, true)
			hearth["name"] = "Fireplace"
			return

# The sanctuary rock stays the center. Eight flat stones ring it, one item each.
# A shop square takes a box, holds it, then sends it on. Setting the last offering
# for an accepted consultation starts the summon on its own.
const DEPOSIT_SPOTS: Array = [Vector3(-2.4, 0, -4.2), Vector3(6.2, 0, -3.6), Vector3(-4.2, 0, -4.2), Vector3(4.5, 0, -4.2)]

func _reset_circle() -> void:
	circle_center = ""
	circle_outer = ["", "", "", "", "", "", "", ""]
	circle_phase = "idle"
	circle_t = 0.0
	circle_result = ""
	circle_job = ""
	circle_pop = -2
	circle_pop_t = 0.0

func _ensure_deposit_spec() -> void:
	if content["pieces"].has("deposit"):
		return
	content["pieces"]["deposit"] = {
		"name": "Deposit square",
		"cost": 0,
		"blocks": false,
		"w": 2.2,
		"d": 2.2,
		"h": 0.08,
		"areas": ["shop"],
	}

func _ensure_deposit() -> void:
	_ensure_deposit_spec()
	for piece in pieces:
		if str(piece.get("kind", "")) == "deposit":
			deposit_id = str(piece["id"])
			return
	var chosen: Vector3 = DEPOSIT_SPOTS[0]
	var half := Vector2(1.1, 1.1)
	for spot in DEPOSIT_SPOTS:
		var at: Vector3 = spot
		if _footprint_clear("shop", at, half):
			chosen = at
			break
	var pad := _spawn("deposit", "shop", chosen, 0, 0, true)
	pad["name"] = "Deposit square"
	deposit_id = str(pad["id"])

func _ensure_rite_items() -> void:
	for tpl in _spirit_cfg().get("consultations", []):
		if not (tpl is Dictionary):
			continue
		if bool((tpl as Dictionary).get("fight", false)):
			continue
		circle_recipe(tpl)

func _register_rite_item(id: String, item_name: String, value: int) -> void:
	content["items"][id] = {
		"name": item_name,
		"cat": "rite",
		"value": value,
		"xp": 8,
		"tags": ["charm", "merchandise", "rite"],
	}

func circle_recipe(c: Dictionary) -> Dictionary:
	if c.is_empty() or bool(c.get("fight", false)) or not is_consultation(c):
		return {}
	var center := ""
	var outers: Array = []
	for row in c.get("needs", []):
		var item := str(row.get("item", ""))
		var qty := int(row.get("qty", 0))
		if item == "" or qty <= 0:
			continue
		if center == "":
			center = item
			for _extra in range(maxi(0, qty - 1)):
				if outers.size() >= CIRCLE_ROCKS:
					break
				outers.append(item)
		else:
			for _copy in qty:
				if outers.size() >= CIRCLE_ROCKS:
					break
				outers.append(item)
	if center == "":
		center = "dried_herb"
	if outers.size() < 1:
		outers.append("herb")
	if outers.size() < 2:
		outers.append("wildflower")
	var worth := fair_price(center)
	for outer in outers:
		worth += fair_price(str(outer))
	var value := maxi(48, worth * 3)
	var tid := str(c.get("template", c.get("id", "rite")))
	var id := "rite_" + tid
	var made := "Finished work: %s" % str(c.get("name", "work"))
	_register_rite_item(id, made, value)
	return {"center": center, "outers": outers, "result": id, "name": made, "value": value}

func circle_hint(c: Dictionary) -> String:
	var recipe := circle_recipe(c)
	if recipe.is_empty():
		return "This one is a fight in your shop."
	var stones: Array = []
	for outer in recipe["outers"]:
		stones.append(_item_label(str(outer)))
	return "Or do it by hand at the ring of stones in the spirit world. Put %s on the middle stone and %s on the stones around it. Then bring what it makes to the yellow square in your shop." % [_item_label(str(recipe["center"])), ", ".join(stones)]

func circle_spots() -> Dictionary:
	var piece := get_piece(sanctuary_id)
	if piece.is_empty():
		for row in pieces:
			if str(row.get("kind", "")) == "sanctuary":
				piece = row
				break
	if piece.is_empty():
		return {}
	var origin: Vector3 = piece["pos"]
	var basis := Basis(Vector3.UP, float(int(piece.get("rot", 0))) * PI * 0.5)
	var rocks: Array = []
	for i in CIRCLE_ROCKS:
		var a := TAU * float(i) / float(CIRCLE_ROCKS) + PI / 8.0
		var local := Vector3(cos(a), 0.0, sin(a)) * CIRCLE_RADIUS
		rocks.append(origin + basis * local)
	return {"center": origin, "rocks": rocks}

func nearest_circle_slot(at: Vector3, radius: float) -> int:
	var spots := circle_spots()
	if spots.is_empty():
		return -2
	var best := -2
	var best_d := radius
	var center: Vector3 = spots["center"]
	var flat := Vector2(at.x, at.z)
	var d := flat.distance_to(Vector2(center.x, center.z))
	if d <= best_d:
		best_d = d
		best = -1
	var rocks: Array = spots["rocks"]
	for i in rocks.size():
		var rock: Vector3 = rocks[i]
		var rd := flat.distance_to(Vector2(rock.x, rock.z))
		if rd <= best_d:
			best_d = rd
			best = i
	return best

func _circle_item_at(slot: int) -> String:
	if slot == -1:
		return circle_center
	if slot < 0 or slot >= circle_outer.size():
		return ""
	return str(circle_outer[slot])

func _set_circle_item(slot: int, item: String) -> void:
	if slot == -1:
		circle_center = item
	elif slot >= 0 and slot < circle_outer.size():
		circle_outer[slot] = item

func _spend_circle_item(box: Dictionary) -> void:
	box["qty"] = int(box.get("qty", 1)) - 1
	if int(box["qty"]) <= 0:
		_remove_delivery(str(box["id"]))

func _circle_job() -> Dictionary:
	var fallback: Dictionary = {}
	for c in commissions:
		if str(c.get("state", "")) != "accepted" or bool(c.get("claimed", false)):
			continue
		if not is_consultation(c) or bool(c.get("fight", false)):
			continue
		var recipe := circle_recipe(c)
		if recipe.is_empty():
			continue
		if circle_center != "" and str(recipe.get("center", "")) == circle_center:
			return c
		if fallback.is_empty():
			fallback = c
	return fallback

func _circle_block_line(blocked: String) -> String:
	match blocked:
		"unread":
			return "Open the Board and answer the question first."
		"unassigned":
			return "Open the Board and pick a spirit for this job first."
		"element":
			return "This job needs another kind of spirit."
		"unfought":
			return "Win the fight first."
		"unfinished":
			return "This isn't finished yet."
		_:
			return blocked

func _multiset_diff(have: Array, need: Array) -> Array:
	var left: Array = have.duplicate()
	for item in need:
		var i := left.find(str(item))
		if i >= 0:
			left.remove_at(i)
	return left

func begin_circle_rite() -> String:
	if circle_phase != "idle":
		return "The circle is already working."
	var job := _circle_job()
	if job.is_empty():
		return "Take a spirit trouble job from the Board first."
	var blocked := _consult_block(job)
	if blocked != "":
		return _circle_block_line(blocked)
	var recipe := circle_recipe(job)
	if recipe.is_empty():
		return "This one is a fight in your shop."
	if circle_center != str(recipe["center"]):
		return "Put %s on the middle stone first." % _item_label(str(recipe["center"]))
	var need: Array = recipe["outers"]
	var have: Array = []
	for stone in circle_outer:
		if str(stone) != "":
			have.append(str(stone))
	var missing := _multiset_diff(need, have)
	if not missing.is_empty():
		return "Now put %s on one of the stones around it." % _item_label(str(missing[0]))
	var extra := _multiset_diff(have, need)
	if not extra.is_empty():
		return "%s doesn't belong here. Pick it up again." % _item_label(str(extra[0]))
	circle_phase = "rite"
	circle_t = RITE_SECONDS
	circle_job = str(job["id"])
	circle_result = str(recipe["result"])
	return "ok"

# Empty until the placed items are exactly one accepted consultation's recipe.
func _maybe_begin_circle() -> String:
	if circle_phase != "idle":
		return ""
	var job := _circle_job()
	if job.is_empty():
		return ""
	var recipe := circle_recipe(job)
	if recipe.is_empty() or circle_center != str(recipe.get("center", "")):
		return ""
	var need: Array = recipe.get("outers", [])
	var have: Array = []
	for stone in circle_outer:
		if str(stone) != "":
			have.append(str(stone))
	if not _multiset_diff(need, have).is_empty() or not _multiset_diff(have, need).is_empty():
		return ""
	return begin_circle_rite()

func circle_touch(at: Vector3) -> String:
	var slot := nearest_circle_slot(at, 1.4)
	var begun := ""
	if slot < -1:
		return ""
	if circle_phase == "rite" or circle_phase == "combine":
		return "working"
	if circle_phase == "ready":
		if slot != -1:
			return "Take the finished item off the middle stone first."
		if carried_box != "":
			return "hands"
		return take_circle_result()
	if circle_phase != "idle":
		return "working"
	if carried_box == "":
		var sitting := _circle_item_at(slot)
		if sitting != "":
			var back := _stock_box_from(sitting, 1, player_pos + Vector3(0.55, 0.9, 0.15))
			back["carried"] = true
			deliveries.append(back)
			carried_box = str(back["id"])
			_set_circle_item(slot, "")
			begun = _maybe_begin_circle()
			if begun == "ok":
				return "started"
			return "lifted"
		begun = _maybe_begin_circle()
		if begun == "ok":
			return "started"
		return begun
	var box := get_delivery(carried_box)
	if box.is_empty() or str(box.get("kind", "")) != "stock":
		return ""
	var item := str(box.get("item", ""))
	if item == "":
		return ""
	if _circle_item_at(slot) != "":
		if slot == -1:
			return "The middle stone already has something on it."
		return "That stone already has something on it."
	_set_circle_item(slot, item)
	_spend_circle_item(box)
	circle_pop = slot
	circle_pop_t = 0.4
	begun = _maybe_begin_circle()
	if begun == "ok":
		return "started"
	if begun != "":
		return begun
	if slot == -1:
		return "center"
	return "stone"

# What Use would do at the summoning circle from that spot, for the hint box:
# "set" an item down, "lift" one back up, "take" the hallowed item, or "" for nothing.
func circle_prompt(at: Vector3) -> String:
	var slot := nearest_circle_slot(at, 1.4)
	if slot < -1:
		return ""
	if circle_phase == "ready":
		return "take" if slot == -1 and carried_box == "" else ""
	if circle_phase != "idle":
		return ""
	if carried_box == "":
		return "lift" if _circle_item_at(slot) != "" else ""
	var box := get_delivery(carried_box)
	if box.is_empty() or str(box.get("kind", "")) != "stock" or str(box.get("item", "")) == "":
		return ""
	return "set" if _circle_item_at(slot) == "" else ""

func take_circle_result() -> String:
	if circle_phase != "ready":
		return ""
	if carried_box != "":
		return "hands"
	var item := circle_result if circle_result != "" else circle_center
	if item == "":
		return ""
	var box := _stock_box_from(item, 1, player_pos + Vector3(0.55, 0.9, 0.15))
	box["carried"] = true
	deliveries.append(box)
	carried_box = str(box["id"])
	_reset_circle()
	return "took"

func _tick_circle(dt: float) -> void:
	if circle_pop_t > 0.0:
		circle_pop_t = maxf(0.0, circle_pop_t - dt)
	if circle_phase == "rite":
		circle_t -= dt
		if circle_t <= 0.0:
			circle_phase = "combine"
			circle_t = COMBINE_SECONDS
	elif circle_phase == "combine":
		circle_t -= dt
		if circle_t <= 0.0:
			circle_phase = "ready"
			circle_t = 0.0
			for i in circle_outer.size():
				circle_outer[i] = ""
			if circle_result != "":
				circle_center = circle_result
	var leaving: Array = []
	for box in deliveries:
		if not box.has("ship"):
			continue
		box["ship"] = float(box["ship"]) + dt
		if float(box["ship"]) >= SHIP_HOLD + SHIP_LIFT:
			leaving.append(box)
	for gone in leaving:
		_complete_ship(gone)

func _open_shipments() -> Array:
	var rows: Array = []
	for c in commissions:
		if str(c.get("state", "")) != "accepted" or bool(c.get("claimed", false)):
			continue
		if not is_consultation(c) or bool(c.get("fight", false)):
			continue
		var recipe := circle_recipe(c)
		if recipe.is_empty():
			continue
		rows.append({
			"id": str(c.get("id", "")),
			"item": str(recipe.get("result", "")),
			"need": 1,
			"blocked": _consult_block(c),
		})
	return rows

func _deposit_pad() -> Dictionary:
	var pad := get_piece(deposit_id)
	if pad.is_empty() or str(pad.get("kind", "")) != "deposit":
		pad = {}
		for piece in pieces:
			if str(piece.get("kind", "")) == "deposit":
				pad = piece
				break
	return pad

# True while that spot is on the deposit square. The hint box asks this, and so does shipping.
func on_deposit_square(at: Vector3) -> bool:
	if view_area != "shop":
		return false
	var pad := _deposit_pad()
	if pad.is_empty():
		return false
	var origin: Vector3 = pad["pos"]
	var hw := float(pad["w"]) * 0.5
	var hd := float(pad["d"]) * 0.5
	if int(pad.get("rot", 0)) % 2 == 1:
		var swap := hw
		hw = hd
		hd = swap
	return absf(at.x - origin.x) <= hw and absf(at.z - origin.z) <= hd

func start_ship(at: Vector3) -> String:
	if carried_box == "" or view_area != "shop":
		return ""
	if not on_deposit_square(at):
		return ""
	var origin: Vector3 = _deposit_pad()["pos"]
	var box := get_delivery(carried_box)
	if box.is_empty():
		return ""
	if str(box.get("kind", "")) != "stock":
		return "Only boxes of goods can go here."
	var item := str(box.get("item", ""))
	var have := int(box.get("qty", 0))
	var rows := _open_shipments()
	if rows.is_empty():
		return "Nobody is waiting for a box right now. Jobs are on the Board."
	var chosen: Dictionary = {}
	var blocked_line := ""
	var wanted := ""
	for row in rows:
		if wanted == "":
			wanted = str(row["item"])
		if str(row["item"]) != item:
			continue
		if str(row["blocked"]) != "":
			if blocked_line == "":
				blocked_line = _circle_block_line(str(row["blocked"]))
			continue
		chosen = row
		break
	if chosen.is_empty():
		if blocked_line != "":
			return blocked_line
		return "The square is waiting for %s." % _item_label(wanted)
	var need := int(chosen["need"])
	if have < need:
		return "This job needs %d more %s." % [need - have, _item_label(item)]
	var land := origin + Vector3(0, 0.2, 0)
	var shipping: Dictionary = box
	if have > need:
		box["qty"] = have - need
		shipping = _stock_box_from(item, need, land)
		deliveries.append(shipping)
	else:
		carried_box = ""
	shipping["carried"] = false
	shipping["pos"] = land
	shipping["rest"] = land
	shipping["vy"] = 0.0
	shipping["fall_delay"] = 0.0
	shipping["ship"] = 0.0
	shipping["ship_job"] = str(chosen["id"])
	return "ok"

func _ship_consult(item: String) -> Dictionary:
	if not item.begins_with("rite_"):
		return {}
	for c in commissions:
		if str(c.get("state", "")) != "accepted" or bool(c.get("claimed", false)):
			continue
		if not is_consultation(c) or bool(c.get("fight", false)):
			continue
		var recipe := circle_recipe(c)
		if str(recipe.get("result", "")) == item:
			return c
	return {}

func _pay_shipped_consult(c: Dictionary) -> void:
	c["claimed"] = true
	c["timing"] = commission_timing(c)
	c["state"] = "done"
	var pay := commission_payout(c)
	c["paid"] = int(pay["gold"])
	if int(pay["gold"]) > 0:
		ledger.earn(int(pay["gold"]))
	if int(pay["xp"]) > 0:
		add_shop_xp(int(pay["xp"]))
	if int(pay["rep"]) > 0:
		reputation = mini(100, reputation + int(pay["rep"]))
	for reward in c.get("rewards", []):
		_grant_commission_item(str(reward.get("item", "")), int(reward.get("qty", 0)))
	var grant_id := str(c.get("grants", ""))
	if grant_id != "":
		unlocked[grant_id] = true
	_remember_patron(c)
	if bool(c.get("ward", false)):
		ward_until = game_seconds + float(_spirit_cfg().get("ward_hours", 24)) * 3600.0
		_post("Your shop is safe from bad spirits for a day.")
	_post("Sent off %s. +%d gold." % [str(c.get("name", "the work")), int(pay["gold"])])

func _complete_ship(box: Dictionary) -> void:
	var item := str(box.get("item", ""))
	var pinned := str(box.get("ship_job", ""))
	_remove_delivery(str(box.get("id", "")))
	var job: Dictionary = _find_commission(pinned) if pinned != "" else {}
	if job.is_empty():
		job = _ship_consult(item)
	if not job.is_empty() and str(job.get("state", "")) == "accepted" and not bool(job.get("claimed", false)) and _consult_block(job) == "":
		_pay_shipped_consult(job)
		return
	_post("The box was sent.")

func _footprint_clear(area: String, at: Vector3, half: Vector2) -> bool:
	for piece in pieces:
		if str(piece.get("area", "")) != area or _floor_kind(str(piece.get("kind", ""))):
			continue
		var pos: Vector3 = piece["pos"]
		var pw := float(piece["w"]) * 0.5
		var pd := float(piece["d"]) * 0.5
		if int(piece.get("rot", 0)) % 2 == 1:
			var swap := pw
			pw = pd
			pd = swap
		if absf(pos.x - at.x) < pw + half.x - 0.03 and absf(pos.z - at.z) < pd + half.y - 0.03:
			return false
	return true

func _floor_kind(kind: String) -> bool:
	return kind in ["floor", "road", "roof", "balcony"]

func _choose_good(c: Dictionary) -> bool:
	if bool(c.get("corrupted", false)) and not bool(c.get("purified", false)):
		return _take_corrupt_line(c)
	var offers := _offerings(c, {})
	if offers.is_empty():
		offers = _offerings(c, {}, true)
	if offers.is_empty():
		return false
	_assign_line(c, _best_offer(offers))
	return true

func _basket_cost(c: Dictionary) -> int:
	var total := 0
	for line in c.get("basket", []):
		total += int(line["price"]) * int(line["qty"])
	if int(c.get("qty", 0)) > 0 and str(c.get("item", "")) != "":
		var pending_in_basket := false
		for line in c.get("basket", []):
			if str(line["item"]) == str(c["item"]) and str(line["display_id"]) == str(c["display_id"]):
				pending_in_basket = true
		if not pending_in_basket:
			total += int(c.get("price", 0)) * int(c["qty"])
	return total

func _basket_items(c: Dictionary) -> Dictionary:
	var skip := {}
	for line in c.get("basket", []):
		skip[str(line["item"])] = true
	if str(c.get("item", "")) != "":
		skip[str(c["item"])] = true
	return skip

func _offerings(c: Dictionary, skip: Dictionary, ignore_tags: bool = false) -> Array:
	var room := int(c["budget"]) - _basket_cost(c)
	var out: Array = []
	for piece in pieces:
		if not piece.has("display") or str(piece.get("area", "")) != "shop":
			continue
		var loc := "loc:" + str(piece["id"])
		if not ledger.locations.has(loc):
			continue
		for item in ledger.locations[loc].keys():
			var item_id := str(item)
			if skip.has(item_id) or _available(piece, item_id) <= 0:
				continue
			var spec: Dictionary = content["items"].get(_base(item_id), {})
			if not ignore_tags:
				var tags: Array = spec.get("tags", [])
				var fits := false
				for tag in c["tags"]:
					if tags.has(tag):
						fits = true
				if not fits:
					continue
			if _item_cursed(item_id):
				continue
			var price := price_of(item_id)
			var fair := fair_price(item_id)
			if price > room or price <= 0:
				continue
			var ratio := float(content["economy"]["max_price_ratio"])
			if _personality_for(str(c.get("type", ""))) == "wealthy":
				ratio *= 1.35
			if float(price) > float(fair) * ratio:
				continue
			var score := _offer_score(c, piece, item_id, price, fair)
			out.append({"piece": piece, "item": item_id, "price": price, "avail": _available(piece, item_id), "score": score})
	return out

func _best_offer(offers: Array) -> Dictionary:
	var best: Dictionary = offers[0]
	for offer in offers:
		if float(offer["score"]) > float(best["score"]):
			best = offer
	return best

func _assign_line(c: Dictionary, offer: Dictionary) -> void:
	var piece: Dictionary = offer["piece"]
	var price := int(offer["price"])
	var room := int(c["budget"]) - _basket_cost(c)
	var afford := maxi(1, int(floor(float(room) / float(price))))
	var qty := rng.randi_range(1, mini(3, mini(int(offer["avail"]), afford)))
	c["display_id"] = str(piece["id"])
	c["item"] = str(offer["item"])
	c["price"] = price
	c["qty"] = qty
	c["dest"] = shop_front(piece)
	c["phase"] = "to_shelf"
	c["path"] = []
	c["path_i"] = 0
	c["wait"] = 0.0
	if not piece.has("holds"):
		piece["holds"] = {}
	piece["holds"][str(offer["item"])] = int(piece["holds"].get(offer["item"], 0)) + qty

func _offer_score(c: Dictionary, piece: Dictionary, item_id: String, price: int, fair: int) -> float:
	var persona := personality_of(c)
	var ratio := float(price) / float(maxi(1, fair))
	var score := 1.2 - ratio
	if persona == "bargain":
		score += 0.45 * (1.0 - clampf(ratio, 0.0, 1.6))
		if str(piece.get("kind", "")) == "shelf":
			score += 0.12
	elif persona == "wealthy":
		score += 0.9 * clampf(ratio, 0.0, 1.6)
		if str(piece.get("kind", "")) == "display":
			score += 0.18
	elif persona == "collector":
		var spec: Dictionary = content["items"].get(_base(item_id), {})
		var tags: Array = spec.get("tags", [])
		if tags.has("crystal") or tags.has("staff") or tags.has("spirit") or tags.has("weapon"):
			score += 0.45
		if int(content["quality_rank"].get(_quality(item_id), 0)) >= 2:
			score += 0.25
		if str(piece.get("kind", "")) == "display":
			score += 0.18
	elif persona == "curious":
		score += 0.05
	return score

func _item_cursed(item_id: String) -> bool:
	if str(omen.get("kind", "")) != "cursed" or str(omen.get("state", "")) != "open":
		return false
	return _base(item_id) == "wooden_charm"

func _examine_seconds(c: Dictionary) -> float:
	var per := 0.4
	match personality_of(c):
		"curious":
			per = 0.85
		"impatient":
			per = 0.25
	return per * float(maxi(1, int(c.get("qty", 1))))

func _notice_goods(c: Dictionary) -> void:
	var item := str(c.get("item", ""))
	var name := str(content["items"].get(_base(item), {}).get("name", item))
	var persona := personality_of(c)
	if persona == "curious" or persona == "collector":
		if str(c.get("help", "")) == "":
			c["help"] = "where"
			c["say"] = "Which %s should I take?" % name
			c["say_t"] = 3.5
			return

func _mutter(c: Dictionary) -> void:
	if bool(c.get("muttered", false)):
		return
	var line := ""
	if shop_mess > 0:
		line = "The shop is a mess."
	elif str(omen.get("state", "")) == "open":
		match str(omen.get("kind", "")):
			"cursed":
				line = "Those charms feel wrong."
			"accident":
				line = "What happened in here?"
			"possession":
				line = "That person is not blinking."
			"shoplift":
				line = "Someone is walking out with goods."
	if line == "":
		return
	c["muttered"] = true
	c["say"] = line
	c["say_t"] = 3.0

func _queue_index(c: Dictionary) -> int:
	var n := 0
	var mine := int(c.get("queue", 0))
	for other in customers:
		if str(other.get("phase", "")) != "checkout":
			continue
		if int(other.get("queue", 0)) < mine:
			n += 1
	return n

# Where the customer who is number i in line stands.
func _line_spot(i: int) -> Vector3:
	var reg := _first_kind("register")
	if reg.is_empty():
		return Vector3(2.0, 0, -0.9)
	return (reg["pos"] as Vector3) + Vector3(0.75 * float(i), 0, 1.1 + 0.15 * float(i))

func _arrange_queue() -> void:
	var reg := _first_kind("register")
	if reg.is_empty():
		return
	var line: Array = []
	for c in customers:
		if str(c.get("phase", "")) == "checkout":
			line.append(c)
	line.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("queue", 0)) < int(b.get("queue", 0)))
	for i in line.size():
		var spot := _line_spot(i)
		var c: Dictionary = line[i]
		var dest: Vector3 = c.get("dest", spot)
		if dest.distance_to(spot) > 0.2:
			c["dest"] = spot
			c["path"] = []
			c["path_i"] = 0

func _front_customer() -> Dictionary:
	var best: Dictionary = {}
	var best_q := 999999
	for c in customers:
		if str(c.get("phase", "")) != "checkout":
			continue
		var q := int(c.get("queue", 0))
		if q < best_q:
			best_q = q
			best = c
	return best

func checkout_waiting() -> bool:
	return not _front_customer().is_empty()

func player_at_counter() -> bool:
	var reg := _first_kind("register")
	if reg.is_empty():
		return false
	return _shaman_at(reg)

func checkout_text() -> String:
	var c := _front_customer()
	if c.is_empty():
		return ""
	var lines: Array = ["%s is ready to pay." % str(c.get("type", "A customer")).capitalize()]
	for line in c.get("basket", []):
		var item := str(line.get("item", ""))
		var name := str(content["items"].get(_base(item), {}).get("name", item))
		var qty := int(line.get("qty", 0))
		var price := int(line.get("price", 0))
		lines.append("%s ×%d   %d gold" % [name, qty, price * qty])
	lines.append("Total %d gold" % _basket_cost(c))
	var behind := 0
	for other in customers:
		if str(other.get("phase", "")) == "checkout":
			behind += 1
	if behind > 1:
		lines.append("%d waiting behind." % (behind - 1))
	return "\n".join(lines)

func ring_checkout() -> String:
	var c := _front_customer()
	if c.is_empty():
		return "empty"
	var reg := _first_kind("register")
	if reg.is_empty():
		return "no register"
	if not _shaman_at(reg) and _shopkeeper_near() == null:
		return "counter"
	if bool(c.get("corrupted", false)) and not bool(c.get("purified", false)):
		_corrupt_leave(c)
	else:
		_complete_sale(c)
	return "ok"

func _rate_visit(c: Dictionary) -> int:
	var mood := int(c.get("mood", 64))
	if not (c.get("basket", []) as Array).is_empty():
		mood += 8
	# A charming spirit at the counter sends people off happier, and happy
	# customers tip.
	var keeper: Variant = _shopkeeper_near()
	if keeper != null:
		mood += (skill_level(keeper, "charisma") - 1) / 3
	var persona := personality_of(c)
	var over := false
	var fair_or_less := true
	for line in c.get("basket", []):
		var item := str(line.get("item", ""))
		var price := int(line.get("price", 0))
		var fair := fair_price(item)
		if price > fair:
			over = true
			fair_or_less = false
		if persona == "collector" and int(content["quality_rank"].get(_quality(item), 0)) >= 2:
			mood += 4
	if fair_or_less and persona == "bargain":
		mood += 8
	elif over and persona == "wealthy":
		mood += 4
	elif over:
		mood -= 10
	if float(c.get("wait", 0.0)) > 8.0:
		mood -= 12 if persona == "impatient" else 4
	if shop_mess > 0:
		mood -= 8
	if bool(c.get("helped", false)):
		mood += 12
	if shop_mood >= 80:
		mood += 4
	if str(omen.get("state", "")) == "open":
		mood -= 6
	return clampi(mood, 0, 100)

func _find_customer(id: String) -> Dictionary:
	for c in customers:
		if str(c.get("id", "")) == id:
			return c
	return {}

func _player_near_customer(c: Dictionary) -> bool:
	if str(view_area) != "shop":
		return false
	return player_pos.distance_to(c.get("pos", player_pos)) <= 2.4

func _spirit_near_customer(c: Dictionary) -> bool:
	var at: Vector3 = c.get("pos", Vector3.ZERO)
	for w in workers:
		if bool(w.get("suspended", false)) or str(w.get("area", "")) != "shop":
			continue
		var helping := str(w.get("job", "")) == "shopkeep" or str(w.get("job", "")) == "assist"
		if not helping and str(w.get("role", "")) == "none" and spirit_temper(w) == "helpful":
			helping = true
		if not helping:
			continue
		if w["pos"].distance_to(at) <= 2.2:
			return true
	return false

func answer_customer(id: String) -> String:
	var c := _find_customer(id)
	if c.is_empty():
		return "missing"
	if str(c.get("help", "")) != "where":
		return "quiet"
	if not _player_near_customer(c) and not _spirit_near_customer(c):
		return "far"
	c["help"] = "done"
	c["helped"] = true
	c["say"] = "Thanks. That settles it."
	c["say_t"] = 2.0
	return "ok"

func assist_nearby() -> String:
	for c in customers:
		if str(c.get("help", "")) != "where":
			continue
		if _player_near_customer(c) or _spirit_near_customer(c):
			return answer_customer(str(c["id"]))
	return "quiet"

func _help_customers() -> void:
	for c in customers:
		if str(c.get("help", "")) != "where":
			continue
		if _spirit_near_customer(c):
			answer_customer(str(c["id"]))
			return

func clean_shop() -> String:
	if shop_mess <= 0:
		return "clean"
	shop_mess -= 1
	_post("You swept the floor.")
	return "ok"

func _tick_tidying(dt: float) -> void:
	if shop_mess <= 0 or checkout_waiting():
		tidy_t = 0.0
		return
	if _shopkeeper_near() == null:
		tidy_t = 0.0
		return
	tidy_t += dt
	if tidy_t < 6.0:
		return
	tidy_t = 0.0
	shop_mess -= 1
	_post("A spirit swept the floor.")

func _slip_out(c: Dictionary) -> void:
	c["phase"] = "leave"
	c["dest"] = _exit_of(c)
	c["path"] = []
	c["path_i"] = 0
	c["wait"] = 0.0
	c["say"] = "They hide something under their coat."
	c["say_t"] = 2.0

func _arm_thief() -> void:
	for c in customers:
		if bool(c.get("thief", false)):
			return
		var phase := str(c.get("phase", ""))
		if phase == "leave" or phase == "sulk":
			continue
		c["thief"] = true
		if phase == "checkout":
			_slip_out(c)
		return

func stop_thief(id: String = "") -> String:
	var c := _find_customer(id) if id != "" else {}
	if c.is_empty():
		for other in customers:
			if bool(other.get("thief", false)):
				c = other
				break
	if c.is_empty() or not bool(c.get("thief", false)):
		return "quiet"
	_release_hold(c)
	c["thief"] = false
	c["stopped"] = true
	c["phase"] = "leave"
	c["dest"] = _exit_of(c)
	c["path"] = []
	c["path_i"] = 0
	c["say"] = "Alright. Put it back."
	c["say_t"] = 2.0
	if str(omen.get("kind", "")) == "shoplift" and str(omen.get("state", "")) == "open":
		_finish_omen(true)
	else:
		_post("You stopped a thief.")
	return "ok"

func _thief_escaped(c: Dictionary) -> void:
	if bool(c.get("stopped", false)) or bool(c.get("escaped", false)) or not bool(c.get("thief", false)):
		return
	c["escaped"] = true
	var names: Array = []
	for line in c.get("basket", []):
		var piece := get_piece(str(line.get("display_id", "")))
		var item := str(line.get("item", ""))
		var want := int(line.get("qty", 0))
		if piece.is_empty() or item == "" or want <= 0:
			continue
		var removed := 0
		while removed < want and ledger.remove("loc:" + str(piece["id"]), item, 1):
			removed += 1
		if removed > 0:
			names.append("%d %s" % [removed, str(content["items"].get(_base(item), {}).get("name", item))])
			_ensure_boards(piece)
	_release_hold(c)
	if names.is_empty():
		_post("A thief ran off with nothing.")
	else:
		_post("A thief got away with %s." % ", ".join(names))
	if str(omen.get("kind", "")) == "shoplift" and str(omen.get("state", "")) == "open":
		_finish_omen(false)

func _watch_thieves() -> void:
	if str(omen.get("kind", "")) != "shoplift" or str(omen.get("state", "")) != "open":
		return
	var armed := false
	for c in customers:
		if bool(c.get("thief", false)):
			armed = true
	if not armed:
		_arm_thief()
	for c in customers:
		if not bool(c.get("thief", false)) or bool(c.get("stopped", false)):
			continue
		if _spirit_near_customer(c):
			stop_thief(str(c.get("id", "")))
			return
		if bool(c.get("gone", false)):
			_thief_escaped(c)

func nearest_thief() -> String:
	if str(view_area) != "shop":
		return ""
	var best := ""
	var best_d := 2.41
	for c in customers:
		if not bool(c.get("thief", false)) or bool(c.get("stopped", false)):
			continue
		if str(c.get("phase", "")) == "leave":
			continue
		var dist := player_pos.distance_to(c.get("pos", player_pos))
		if dist < best_d:
			best_d = dist
			best = str(c.get("id", ""))
	return best

func nearest_corrupted() -> String:
	if str(view_area) != "shop":
		return ""
	var best := ""
	var best_d := 2.41
	for c in customers:
		if not _still_corrupt(c):
			continue
		var dist := player_pos.distance_to(c.get("pos", player_pos))
		if dist < best_d:
			best_d = dist
			best = str(c.get("id", ""))
	return best

func _still_corrupt(c: Dictionary) -> bool:
	if not bool(c.get("corrupted", false)) or bool(c.get("purified", false)):
		return false
	var phase := str(c.get("phase", ""))
	return phase != "leave" and phase != "sulk"

func _tick_purify(dt: float) -> void:
	if not purify_holding:
		purify_t = 0.0
		purify_id = ""
		return
	var id := ""
	if str(purify_pointer) != "":
		id = str(purify_pointer)
	else:
		id = nearest_corrupted()
	var c := _find_customer(id)
	if c.is_empty() or not _still_corrupt(c) or not _player_near_customer(c):
		purify_t = 0.0
		purify_id = ""
		return
	if purify_id != str(c["id"]):
		purify_id = str(c["id"])
		purify_t = 0.0
	purify_t += dt
	if purify_t >= PURIFY_SECONDS:
		_finish_purify(c)

func _finish_purify(c: Dictionary) -> void:
	c["purified"] = true
	c["corrupted"] = false
	c["say"] = "I feel better!"
	c["say_t"] = 2.2
	purify_id = ""
	purify_t = 0.0
	_post("You broke the spell on that customer.")

func nearest_question() -> String:
	var best := ""
	var best_d := 2.41
	for c in customers:
		if str(c.get("help", "")) != "where":
			continue
		var dist := player_pos.distance_to(c.get("pos", player_pos))
		if dist < best_d:
			best_d = dist
			best = str(c.get("id", ""))
	return best

func personality_of(c: Dictionary) -> String:
	var stored := str(c.get("personality", ""))
	if stored != "":
		return stored
	return _personality_for(str(c.get("type", "villager")))

func _personality_for(kind: String) -> String:
	match kind:
		"adventurer":
			return "impatient"
		"mage":
			return "curious"
		"noble":
			return "wealthy"
		"shaman":
			return "collector"
		_:
			return "bargain"

# What hangs over a customer: who they are, and what they are doing in plain words.
func customer_blurb(c: Dictionary) -> String:
	var who := str(c.get("type", "customer")).capitalize()
	var phase := str(c.get("phase", ""))
	if phase == "leave" or phase == "sulk":
		return "%s\nleaving" % who
	if bool(c.get("corrupted", false)) and not bool(c.get("purified", false)):
		return "%s\nunder a dark spell" % who
	if bool(c.get("thief", false)):
		return "%s\nlooking around" % who
	if float(c.get("coin", 0.0)) > 0.0:
		return "%s\npaid" % who
	match phase:
		"approach":
			return "%s\non the way" % who
		"enter":
			return "%s\ncoming in" % who
		"to_shelf", "pickup":
			return "%s\nlooking around" % who
		"checkout":
			if _queue_index(c) > 0:
				return "%s\nin line" % who
			return "%s\npaying %d gold" % [who, _basket_cost(c)]
	return who

func _available(piece: Dictionary, item: String) -> int:
	var held := 0
	if piece.has("holds"):
		held = int(piece["holds"].get(item, 0))
	return ledger.count("loc:" + str(piece["id"]), item) - held

func _customer_speed() -> float:
	# 2.6, then 30% slower, then another 10% slower.
	return 2.6 * 0.7 * 0.9

func _move_customers(dt: float) -> void:
	var reg := _first_kind("register")
	for c in customers:
		var phase := str(c["phase"])
		if float(c.get("coin", 0.0)) > 0.0:
			c["coin"] = maxf(0.0, float(c["coin"]) - dt)
		if float(c.get("say_t", 0.0)) > 0.0:
			c["say_t"] = maxf(0.0, float(c["say_t"]) - dt)
		if phase == "sulk":
			c["sulk_t"] = float(c.get("sulk_t", 0.0)) - dt
			if float(c["sulk_t"]) <= 0.0:
				c["phase"] = "leave"
				c["path"] = []
				c["path_i"] = 0
			continue
		var holding := not (c.get("basket", []) as Array).is_empty() or int(c.get("qty", 0)) > 0
		if phase != "leave" and phase != "checkout" and phase != "approach" and phase != "enter" and not holding:
			c["patience"] = float(c["patience"]) - dt
			if float(c["patience"]) <= 0.0:
				_walk_out(c, true)
		var was: Vector3 = c["pos"]
		if _walk_customer(c, dt):
			_watch_stuck(c, was, dt)
			continue
		c["still_t"] = 0.0
		phase = str(c["phase"])
		if phase == "approach":
			var door := get_piece(front_door_id)
			if not door.is_empty() and not bool(door.get("open", false)):
				continue
			var mouth := _door_mouth()
			if absf((c["pos"] as Vector3).x - mouth.x) > 0.45:
				c["dest"] = mouth
				c["path"] = []
				c["path_i"] = 0
				continue
			c["phase"] = "enter"
			c["dest"] = street_inside
			c["path"] = []
			c["path_i"] = 0
		elif phase == "enter":
			_aim_shelf(c)
		elif phase == "to_shelf":
			_mutter(c)
			c["phase"] = "pickup"
			c["wait"] = 0.0
		elif phase == "pickup":
			if float(c["wait"]) <= 0.0:
				_notice_goods(c)
			_mutter(c)
			c["wait"] = float(c["wait"]) + dt
			if float(c["wait"]) >= _examine_seconds(c):
				_pocket_line(c)
				if bool(c.get("thief", false)) or not _consider_another(c):
					_send_checkout(c, reg)
		elif phase == "checkout":
			_mutter(c)
			if reg.is_empty():
				_note_once("Customers are waiting because the shop has no register.")
				continue
			if not _cashier_here(reg):
				if personality_of(c) == "impatient":
					c["patience"] = float(c["patience"]) - dt
					if float(c["patience"]) <= 0.0:
						_walk_out(c, true)
						continue
				c["wait"] = 0.0
				continue
			c["wait"] = float(c["wait"]) + dt
			var need := CHECKOUT_SECONDS
			var keeper: Variant = _shopkeeper_near()
			if keeper:
				var wb: Dictionary = spirits[str(keeper["spirit_id"])]["bonuses"]
				need /= 1.0 + float(wb.get("shop_speed", 0.0))
			if float(c["wait"]) >= need:
				if bool(c.get("corrupted", false)) and not bool(c.get("purified", false)):
					_corrupt_leave(c)
				else:
					_complete_sale(c)
		elif phase == "leave":
			c["gone"] = true

# A customer who keeps trying to walk but goes nowhere would hold a spawn slot
# forever, so they give up and, failing that, vanish.
func _watch_stuck(c: Dictionary, was: Vector3, dt: float) -> void:
	if (c["pos"] as Vector3).distance_to(was) > 0.001:
		c["still_t"] = 0.0
		return
	c["still_t"] = float(c.get("still_t", 0.0)) + dt
	if str(c["phase"]) == "leave":
		if float(c["still_t"]) >= STUCK_GONE_SECONDS:
			c["gone"] = true
	elif float(c["still_t"]) >= STUCK_GIVE_UP_SECONDS:
		c["still_t"] = 0.0
		_walk_out(c)

func _walk_customer(c: Dictionary, dt: float) -> bool:
	var dest: Vector3 = c["dest"]
	var pos: Vector3 = c["pos"]
	if pos.distance_to(dest) <= 0.45:
		if not _customer_hit(dest):
			c["pos"] = dest
		return false
	var nav := nav_for("shop")
	if c["path"] == null or (c["path"] is Array and (c["path"] as Array).is_empty()):
		var found: Dictionary = nav.find_path(pos, dest, 0, 0)
		if bool(found.get("ok", false)):
			c["path"] = found["path"]
			c["path_i"] = 0
		else:
			return _step_customer(c, dest - pos, dt)
	var path: Array = c["path"]
	var idx := int(c["path_i"])
	if idx >= path.size():
		c["path"] = []
		return _step_customer(c, dest - pos, dt)
	var target: Vector3 = path[idx]
	var delta: Vector3 = target - pos
	if not _step_customer(c, delta, dt):
		c["path_i"] = idx + 1
	return true

func _step_customer(c: Dictionary, delta: Vector3, dt: float) -> bool:
	delta.y = 0
	var step := _customer_speed() * dt
	var travel := delta
	if travel.length() > step and travel.length() > 0.04:
		travel = travel.normalized() * step
	elif travel.length() <= 0.04:
		var landed: Vector3 = (c["pos"] as Vector3) + Vector3(delta.x, 0, delta.z)
		if not _customer_hit(landed):
			c["pos"] = landed
		return false
	var pos: Vector3 = c["pos"]
	var nxt := pos + Vector3(travel.x, 0, travel.z)
	if _customer_hit(nxt) and not _customer_hit(pos):
		var along_x := Vector3(pos.x + travel.x, pos.y, pos.z)
		var along_z := Vector3(pos.x, pos.y, pos.z + travel.z)
		if not _customer_hit(along_x):
			nxt = along_x
		elif not _customer_hit(along_z):
			nxt = along_z
		else:
			return true
	c["pos"] = nxt
	return true

func _pocket_line(c: Dictionary) -> void:
	if int(c.get("qty", 0)) <= 0 or str(c.get("item", "")) == "":
		return
	var basket: Array = c.get("basket", [])
	basket.append({
		"item": str(c["item"]),
		"qty": int(c["qty"]),
		"price": int(c["price"]),
		"display_id": str(c["display_id"]),
	})
	c["basket"] = basket
	c["qty"] = 0

func _carried_qty(c: Dictionary) -> int:
	var n := int(c.get("qty", 0))
	for line in c.get("basket", []):
		n += int(line.get("qty", 0))
	return n

func _take_corrupt_line(c: Dictionary) -> bool:
	var need := int(c.get("corrupt_need", 5)) - _carried_qty(c)
	if need <= 0:
		return false
	var offers := _offerings(c, {})
	if offers.is_empty():
		offers = _offerings(c, {}, true)
	if offers.is_empty():
		return false
	var offer: Dictionary = _best_offer(offers)
	var piece: Dictionary = offer["piece"]
	var qty := mini(need, int(offer["avail"]))
	if qty <= 0:
		return false
	var price := int(offer["price"])
	c["display_id"] = str(piece["id"])
	c["item"] = str(offer["item"])
	c["price"] = price
	c["qty"] = qty
	c["dest"] = shop_front(piece)
	c["phase"] = "to_shelf"
	c["path"] = []
	c["path_i"] = 0
	c["wait"] = 0.0
	if not piece.has("holds"):
		piece["holds"] = {}
	piece["holds"][str(offer["item"])] = int(piece["holds"].get(offer["item"], 0)) + qty
	return true

func _mark_corrupted(c: Dictionary) -> void:
	if bool(c.get("corrupted", false)) or bool(c.get("purified", false)):
		return
	c["corrupted"] = true
	c["purified"] = false
	c["corrupt_need"] = 5 + event_rng.randi_range(0, 2)
	c["budget"] = maxi(int(c.get("budget", 0)), 999)
	c["spread_rolled"] = false
	c["say"] = "The dark spell jumps to them."
	c["say_t"] = 2.4
	var item := str(c.get("item", ""))
	var piece := get_piece(str(c.get("display_id", "")))
	var have := int(c.get("qty", 0))
	if item == "" or piece.is_empty() or have <= 0:
		return
	var need := int(c["corrupt_need"])
	if have >= need:
		return
	var room := _available(piece, item) + have
	var qty := mini(need, room)
	if qty <= have:
		return
	if not piece.has("holds"):
		piece["holds"] = {}
	piece["holds"][item] = int(piece["holds"].get(item, 0)) + (qty - have)
	c["qty"] = qty

func _consider_another(c: Dictionary) -> bool:
	if bool(c.get("corrupted", false)) and not bool(c.get("purified", false)):
		if _carried_qty(c) >= int(c.get("corrupt_need", 5)):
			return false
		return _take_corrupt_line(c)
	if (c.get("basket", []) as Array).size() >= 3:
		return false
	if rng.randf() > float(c.get("extra_chance", 0.55)):
		return false
	var offers := _offerings(c, _basket_items(c))
	if offers.is_empty():
		offers = _offerings(c, _basket_items(c), true)
	if offers.is_empty():
		return false
	_assign_line(c, _best_offer(offers))
	return true

func _send_checkout(c: Dictionary, reg: Dictionary) -> void:
	if (c.get("basket", []) as Array).is_empty():
		if not _choose_good(c):
			_leave_disappointed(c)
		return
	if bool(c.get("thief", false)):
		_slip_out(c)
		return
	if reg.is_empty():
		_note_once("Customers are waiting because the shop has no register.")
		c["phase"] = "checkout"
		c["wait"] = 0.0
		return
	queue_seq += 1
	c["queue"] = queue_seq
	c["phase"] = "checkout"
	c["dest"] = reg["pos"] + Vector3(0, 0, 1.1)
	c["path"] = []
	c["path_i"] = 0
	c["wait"] = 0.0

func _complete_sale(c: Dictionary) -> void:
	var total := 0
	var xp := 0
	var names: Array = []
	var touched: Array = []
	for line in c.get("basket", []):
		var piece := get_piece(str(line["display_id"]))
		var item := str(line["item"])
		var want := int(line["qty"])
		if piece.is_empty() or want <= 0:
			continue
		var removed := 0
		while removed < want and ledger.remove("loc:" + str(piece["id"]), item, 1):
			removed += 1
		if removed <= 0:
			continue
		touched.append([piece, item])
		var price := int(line["price"])
		total += price * removed
		var spec: Dictionary = content["items"].get(_base(item), {})
		# Every item sold earns something, gathered goods included.
		xp += maxi(1, int(spec.get("xp", 8))) * removed
		stats["sold"][item] = int(stats["sold"].get(item, 0)) + removed
		names.append("%d %s" % [removed, str(spec.get("name", item))])
		sales.append({"item": item, "price": price * removed, "qty": removed, "type": str(c["type"]), "time": sim_time})
		if sales.size() > 40:
			sales.pop_front()
	var mood := _rate_visit(c)
	c["mood"] = mood
	_release_hold(c)
	# The boards already stopped drawing what was in the basket, so they follow the ledger now.
	for pair in touched:
		_ensure_boards(pair[0])
		_check_sold_out(str(pair[1]))
		_check_low_stock(str(pair[1]))
	if total <= 0:
		_leave_disappointed(c)
		c["gone"] = false
		return
	# Each completed checkout earns XP on its own, however small the basket.
	xp += SALE_XP
	if perks.has("perk:markup"):
		total = roundi(float(total) * 1.05)
	if perks.has("perk:known"):
		xp = roundi(float(xp) * 1.2)
	var tip := 0
	if mood >= 78:
		tip = int(round(float(total) * 0.15))
	total += tip
	ledger.earn(total)
	gold_earned += total
	day_earned += total
	add_shop_xp(xp)
	shop_mood = int(round(lerpf(float(shop_mood), float(mood), 0.25)))
	if mood < 42:
		_post("The %s left unhappy." % str(c.get("type", "customer")))
	else:
		reputation = mini(100, reputation + 1)
	if mood >= 88:
		shop_favor += 1
		_post("A happy customer will tell a neighbor about your shop.")
	var who := "The shaman"
	var reg := _first_kind("register")
	if not reg.is_empty() and _shopkeeper_near() != null and not _shaman_at(reg):
		who = "A spirit"
	elif not reg.is_empty() and _shopkeeper_near() != null:
		who = "The counter"
	_post("%s bought %s for %d gold." % [an(str(c["type"])).capitalize(), ", ".join(names), total])
	c["coin"] = COIN_SECONDS
	c["phase"] = "leave"
	c["dest"] = _exit_of(c)
	c["path"] = []
	c["path_i"] = 0
	c["gone"] = false
	c["wait"] = 0.0

func _release_hold(c: Dictionary) -> void:
	var lines: Array = []
	for line in c.get("basket", []):
		lines.append(line)
	if int(c.get("qty", 0)) > 0 and str(c.get("item", "")) != "":
		lines.append({"item": str(c["item"]), "qty": int(c["qty"]), "display_id": str(c.get("display_id", ""))})
	for line in lines:
		var piece := get_piece(str(line.get("display_id", "")))
		if piece.is_empty() or not piece.has("holds"):
			continue
		var item := str(line.get("item", ""))
		if item == "":
			continue
		piece["holds"][item] = maxi(0, int(piece["holds"].get(item, 0)) - int(line.get("qty", 0)))
	c["basket"] = []
	c["item"] = ""
	c["qty"] = 0

func _shaman_at(reg: Dictionary) -> bool:
	return str(view_area) == "shop" and player_pos.distance_to(reg["pos"]) <= 3.4

func _cashier_here(reg: Dictionary) -> bool:
	if _shaman_at(reg):
		return true
	return _shopkeeper_near() != null

func _send_cashier() -> void:
	var reg := _first_kind("register")
	if reg.is_empty() or _cashier_here(reg):
		return
	var waiting := false
	for c in customers:
		if str(c["phase"]) == "checkout":
			waiting = true
	if not waiting:
		return
	for w in workers:
		if bool(w["suspended"]):
			continue
		if str(w.get("task", {}).get("kind", "")) == "shop":
			return
	var best: Dictionary = {}
	var best_d := 100000.0
	for w in workers:
		if bool(w["suspended"]) or str(w["phase"]) == "stuck":
			continue
		if str(w.get("role", "")) in ["none", "forage", "cook", "maker", "farm"]:
			continue
		var dist := 40.0
		if str(w["area"]) == "shop":
			dist = w["pos"].distance_to(reg["pos"])
		if dist < best_d:
			best_d = dist
			best = w
	if best.is_empty():
		return
	best["job"] = "shopkeep"
	best["phase"] = "goto"
	best["task"] = {"kind": "shop"}
	best["dest"] = _shop_post()
	best["dest_area"] = "shop"
	best["dest_floor"] = int(reg["floor"])
	best["path"] = []
	best["label"] = "to the counter"

func _corrupt_leave(c: Dictionary) -> void:
	var names: Array = []
	var touched: Array = []
	var lines: Array = []
	for line in c.get("basket", []):
		lines.append(line)
	if int(c.get("qty", 0)) > 0 and str(c.get("item", "")) != "":
		lines.append({
			"item": str(c["item"]),
			"qty": int(c["qty"]),
			"display_id": str(c.get("display_id", "")),
		})
	for line in lines:
		var piece := get_piece(str(line.get("display_id", "")))
		var item := str(line.get("item", ""))
		var want := int(line.get("qty", 0))
		if piece.is_empty() or item == "" or want <= 0:
			continue
		var removed := 0
		while removed < want and ledger.remove("loc:" + str(piece["id"]), item, 1):
			removed += 1
		if removed <= 0:
			continue
		touched.append([piece, item])
		names.append("%d %s" % [removed, str(content["items"].get(_base(item), {}).get("name", item))])
	_release_hold(c)
	for pair in touched:
		_ensure_boards(pair[0])
		_check_sold_out(str(pair[1]))
		_check_low_stock(str(pair[1]))
	c["phase"] = "leave"
	c["dest"] = _exit_of(c)
	c["path"] = []
	c["path_i"] = 0
	c["wait"] = 0.0
	c["gone"] = false
	c["say"] = "They walk out with the goods."
	c["say_t"] = 2.4
	if names.is_empty():
		_post("The customer under a spell left without paying.")
	else:
		_post("The customer under a spell walked off with %s." % ", ".join(names))

func _spread_corruption(source: Dictionary) -> void:
	if bool(source.get("spread_rolled", false)):
		return
	if not bool(source.get("corrupted", false)) or bool(source.get("purified", false)):
		return
	source["spread_rolled"] = true
	if event_rng.randf() >= CORRUPT_SPREAD:
		return
	for other in customers:
		if other == source:
			continue
		var phase := str(other.get("phase", ""))
		if phase != "approach" and phase != "enter":
			continue
		if bool(other.get("corrupted", false)) or bool(other.get("purified", false)):
			continue
		_mark_corrupted(other)
		_post("The dark spell jumped to another customer.")
		return

func _drop_gone() -> void:
	for i in range(customers.size() - 1, -1, -1):
		if bool(customers[i].get("gone", false)):
			_spread_corruption(customers[i])
			customers.remove_at(i)

func _shopkeeper_near():
	var reg := _first_kind("register")
	if reg.is_empty():
		return null
	for w in workers:
		if bool(w["suspended"]):
			continue
		if str(w["job"]) != "shopkeep" and str(w["job"]) != "assist":
			continue
		if str(w["area"]) == "shop" and w["pos"].distance_to(_shop_post()) < 1.35:
			return w
	return null

# --- the first-day guide -----------------------------------------------------

# One thing to do at a time, from the first trip through the glowing door to
# the last guardian. A step the player has already done is skipped.
const GUIDE_STEPS: Array = ["door", "chop", "stock", "light", "sell", "order", "make", "spirit", "gather", "study", "fight", "all"]
const GUARDIAN_ORDER: Array = ["meadow", "forest", "crystal", "ember", "grove"]
var guide_t := 0.0

func _tick_guide(dt: float) -> void:
	guide_t += dt
	if guide_t < 0.25:
		return
	guide_t = 0.0
	var at := GUIDE_STEPS.find(str(guide.get("step", "done")))
	if at < 0:
		return
	while at < GUIDE_STEPS.size() and _guide_done(str(GUIDE_STEPS[at])):
		at += 1
	guide["step"] = str(GUIDE_STEPS[at]) if at < GUIDE_STEPS.size() else "done"

func skip_guide() -> void:
	guide["step"] = "done"

func _held_goods() -> int:
	if carried_box == "":
		return 0
	var box := get_delivery(carried_box)
	return int(box.get("qty", 0)) if str(box.get("kind", "")) == "stock" else 0

func _shelves_stocked() -> bool:
	for piece in pieces:
		if piece.has("display"):
			for board in piece["display"].get("boards", []):
				if int(board.get("qty", 0)) > 0:
					return true
	return false

func _guide_done(step: String) -> bool:
	match step:
		"door":
			return view_area != "shop" or _guide_done("chop")
		"chop":
			return _held_goods() >= BOX_LIMIT or (view_area == "shop" and _held_goods() > 0) or _guide_done("stock")
		"stock":
			return _shelves_stocked() or _guide_done("sell")
		"light":
			return day_running or day_number > 0
		"sell":
			return not (stats["sold"] as Dictionary).is_empty()
		"order":
			return gold_spent > 0
		"make":
			return not (stats["crafted"] as Dictionary).is_empty()
		"spirit":
			return owned.size() > 1
		"gather":
			return not foragers().is_empty()
		"study":
			return not research_done.is_empty() or not research_active.is_empty()
		"fight":
			return not defeated.is_empty()
		"all":
			return all_guardians_beaten()
	return true

func all_guardians_beaten() -> bool:
	for region in GUARDIAN_ORDER:
		if not bool(defeated.get(region, false)):
			return false
	return true

# What the goal card says now, and where its arrow points. "target" is missing
# when there is nowhere to walk to.
func guide_view() -> Dictionary:
	var step := str(guide.get("step", "done"))
	if GUIDE_STEPS.find(step) < 0:
		return {}
	var in_shop := view_area == "shop"
	var out := {"step": step, "title": "", "text": ""}
	match step:
		"door", "chop":
			if in_shop:
				out["title"] = "Go through the glowing door"
				out["text"] = "The spirit world is behind it. Everything you sell starts there."
				out["target"] = shop_gate
			else:
				out["title"] = "Fill your box with wood: %d/%d" % [_held_goods(), BOX_LIMIT]
				out["text"] = "Stand next to a tree and press Use. One tree runs out, so go on to the next."
				var tree := _guide_tree()
				if not tree.is_empty():
					out["target"] = tree["pos"]
		"stock":
			if not in_shop:
				out["title"] = "Take the box to your shop"
				out["text"] = "Press Leave on the right."
			else:
				out["title"] = "Put the wood on a shelf"
				out["text"] = "Stand next to the shelf and press Use, then tap a green number."
				if _held_goods() <= 0:
					out["title"] = "Pick up your box"
					out["text"] = "Stand next to it and press Use. Then take it to the shelf."
				var shelf := get_piece(shelf_id)
				if not shelf.is_empty():
					out["target"] = shelf["pos"]
				if _held_goods() <= 0:
					var box := nearest_delivery(player_pos, 60.0)
					if box.is_empty():
						out["title"] = "Go through the glowing door"
						out["text"] = "Fill a box with wood to sell."
						out["target"] = shop_gate
					else:
						out["target"] = box["pos"]
		"light":
			out["title"] = "Open your shop"
			out["text"] = "Walk to the light switch by the front door and press Turn light on." if in_shop else "Press Leave, then turn on the light in your shop."
			if in_shop:
				out["target"] = switch_pos
		"sell":
			out["title"] = "Wait for your first customer"
			out["text"] = "They take things off the shelf and pay at the counter. Your spirit takes the money."
			if not day_running:
				out["text"] = "Turn the light on. Customers only come in while it is on."
		"order":
			var cheap := _cheapest_box()
			out["title"] = "Buy a box of goods: %d/%d gold" % [mini(ledger.gold, box_price(cheap)), box_price(cheap)]
			out["text"] = "Sell more wood and iron first. Then open Order and buy %s. It sells for more than it costs." % str(content["items"][cheap]["name"])
		"make":
			out["title"] = "Make something to sell"
			out["text"] = "Bring Meadow Wood and Sweetgrass home and put them in the chest. Then open Craft and make a Torch."
		"spirit":
			out["title"] = "Reach shop level 2"
			out["text"] = "Every sale helps your shop level up. At level 2 a second spirit joins you."
		"gather":
			out["title"] = "Send a spirit to gather for you"
			out["text"] = "Open Gather, pick what they should bring, and press Send."
		"study":
			out["title"] = "Learn something new"
			out["text"] = "Open Ledger, then Research. Each study makes your shop better for good."
		"fight":
			out["title"] = "Beat the Moss Warden"
			out["text"] = "Open Map and press Fight. Winning gives gold and opens the next place."
		"all":
			out["title"] = "Beat all five guardians: %d/%d" % [_beaten_count(), GUARDIAN_ORDER.size()]
			out["text"] = "Open Map to see who is next. Train your spirits and bring up to three."
	return out

func _beaten_count() -> int:
	var n := 0
	for region in GUARDIAN_ORDER:
		n += 1 if bool(defeated.get(region, false)) else 0
	return n

func _cheapest_box() -> String:
	var best := ""
	for item in stock_kinds():
		if best == "" or box_price(str(item)) < box_price(best):
			best = str(item)
	return best

# The nearest tree with wood left in the world the shaman is standing in.
func _guide_tree() -> Dictionary:
	var best: Dictionary = {}
	var best_d := 1.0e9
	var here := current_world_id()
	for plant in plants:
		if str(plant["item"]) != "wood" or int(plant["amount"]) <= 0 or plant_world(plant) != here:
			continue
		var d := player_pos.distance_to(plant["pos"])
		if d < best_d:
			best_d = d
			best = plant
	return best

# --- research and contracts ------------------------------------------------

func queue_research(id: String) -> String:
	if not content["research"].has(id):
		return "unknown"
	if research_done.has(id) or research_queue.has(id):
		return "already queued"
	if not research_active.is_empty() and str(research_active.get("id", "")) == id:
		return "already queued"
	research_queue.append(id)
	return "ok"

func _tick_research(dt: float) -> void:
	if research_active.is_empty():
		if research_queue.is_empty():
			return
		var id := str(research_queue[0])
		var node: Dictionary = content["research"][id]
		for req in node.get("requires", []):
			if not research_done.has(str(req)):
				return
		if not _can_pay_research(node):
			research_pause = _research_gap(node)
			return
		research_pause = ""
		_pay_research(node)
		research_queue.pop_front()
		research_active = {"id": id, "progress": 0.0, "time": float(node["time"])}
		return
	var mult := 1.0
	var researcher: Variant = _researcher()
	if researcher != null:
		var b: Dictionary = spirits[str(researcher["spirit_id"])]["bonuses"]
		mult += float(b.get("research_speed", 0.0))
		if str(researcher["area"]) == "grove":
			mult += 0.2
	research_active["progress"] = float(research_active["progress"]) + dt * mult
	if float(research_active["progress"]) >= float(research_active["time"]):
		var id2 := str(research_active["id"])
		var node2: Dictionary = content["research"][id2]
		_learn(node2)
		research_done.append(id2)
		research_active = {}
		_refresh_plant_max()
		if perks.has("perk:carry"):
			for w in workers:
				ledger.set_capacity("carry:" + str(w["id"]), _carry_cap(w))
		_post("You learned %s. %s" % [node2["name"], node2["desc"]])

func _learn(node: Dictionary) -> void:
	for unlock in node.get("unlocks", []):
		unlocked[str(unlock)] = true
		if str(unlock).begins_with("perk:"):
			perks[str(unlock)] = true

# Everything the Research page says about one study, worked out in one place.
func research_view(id: String) -> Dictionary:
	var node: Dictionary = content["research"][id]
	var state := "open"
	var share := 0.0
	if research_done.has(id):
		state = "done"
	elif str(research_active.get("id", "")) == id:
		state = "active"
		share = float(research_active["progress"]) / maxf(0.01, float(research_active["time"]))
	elif research_queue.has(id):
		state = "next"
	var first: Array = []
	for req in node.get("requires", []):
		if not research_done.has(str(req)):
			first.append(str(content["research"].get(str(req), {}).get("name", req)))
	if state == "open" and not first.is_empty():
		state = "locked"
	var needs: Array = [{"name": "gold", "have": ledger.gold, "need": int(node.get("gold", 0))}]
	for item in node.get("cost", {}).keys():
		needs.append({"name": str(content["items"].get(str(item), {}).get("name", item)), "have": _count_base(str(item)), "need": int(node["cost"][item])})
	return {"id": id, "name": str(node["name"]), "desc": str(node["desc"]), "branch": str(node["branch"]), "state": state, "share": share, "first": first, "needs": needs, "seconds": int(node["time"]), "payable": _can_pay_research(node)}

func _can_pay_research(node: Dictionary) -> bool:
	if ledger.gold < int(node.get("gold", 0)):
		return false
	for item in node.get("cost", {}).keys():
		if _count_base(str(item)) < int(node["cost"][item]):
			return false
	return true

func _pay_research(node: Dictionary) -> void:
	if ledger.spend(int(node.get("gold", 0))):
		day_spent += int(node.get("gold", 0))
	for item in node.get("cost", {}).keys():
		_consume_base(str(item), int(node["cost"][item]))

func _researcher():
	for w in workers:
		if bool(w["suspended"]):
			continue
		if str(w["job"]) == "research" and str(w["phase"]) == "operate":
			return w
	return null

func accept_contract(id: String) -> String:
	for c in contracts:
		if str(c["id"]) == id and str(c["state"]) == "offered":
			c["state"] = "accepted"
			return "ok"
	return "missing"

func deliver_contract(id: String) -> String:
	for c in contracts:
		if str(c["id"]) != id:
			continue
		if str(c["state"]) != "accepted":
			return "not active"
		if _count_base(str(c["item"])) < int(c["qty"]):
			return "short"
		if _quality_ok(str(c["item"]), str(c["quality"])) == false and _best_quality(str(c["item"])) < int(content["quality_rank"][str(c["quality"])]):
			return "quality"
		_consume_base(str(c["item"]), int(c["qty"]))
		c["state"] = "done"
		c["delivered"] = int(c["qty"])
		ledger.earn(int(c["gold"]))
		add_shop_xp(int(c["xp"]))
		reputation = mini(100, reputation + int(c["rep"]))
		_post("Job done: %s" % c["title"])
		if bool(c.get("recurring", false)):
			var nxt := _make_contract(str(c["id"]) + "b", str(c["title"]), str(c["item"]), int(c["qty"]), str(c["quality"]), int(c["gold"]), int(c["xp"]), int(c["rep"]), true)
			nxt["state"] = "accepted"
			nxt["deadline"] = game_seconds + 6.0 * 3600.0
			contracts.append(nxt)
		return "ok"
	return "missing"

func _make_contract(id: String, title: String, item: String, qty: int, quality: String, gold: int, xp: int, rep: int, recurring: bool) -> Dictionary:
	return {
		"id": id,
		"title": title,
		"item": item,
		"qty": qty,
		"quality": quality,
		"gold": gold,
		"xp": xp,
		"rep": rep,
		"state": "offered",
		"deadline": game_seconds + 8.0 * 3600.0,
		"recurring": recurring,
		"delivered": 0,
	}

func _tick_chute(dt: float) -> void:
	if not perks.has("perk:chute"):
		return
	chute_t += dt
	if chute_t < 4.0:
		return
	chute_t = 0.0
	var shop_store := {}
	for piece in pieces:
		if str(piece["area"]) == "shop" and piece.has("storage") and ledger.free_space("loc:" + str(piece["id"])) > 0:
			shop_store = piece
			break
	if shop_store.is_empty():
		return
	for piece in pieces:
		if str(piece["area"]) == "shop" or not piece.has("storage"):
			continue
		var loc := "loc:" + str(piece["id"])
		if not ledger.locations.has(loc):
			continue
		for stack in ledger.locations[loc].keys():
			var spec: Dictionary = content["items"].get(_base(str(stack)), {})
			var tags: Array = spec.get("tags", [])
			if not sells_on_shelf(str(stack)) and not tags.has("merchandise") and not tags.has("resource"):
				continue
			if ledger.transfer(loc, "loc:" + str(shop_store["id"]), str(stack), 1) > 0:
				return

func _tick_contracts(_dt: float) -> void:
	for c in contracts:
		if str(c["state"]) == "accepted" and game_seconds > float(c["deadline"]):
			c["state"] = "failed"
			reputation = maxi(0, reputation - 2)
			_post("Job lost: %s" % c["title"])

# --- commission board ------------------------------------------------------

func _board_cfg() -> Dictionary:
	var board: Variant = content.get("commission_board", {})
	if board is Dictionary:
		return board
	return {}

func _commission_days(tpl: Dictionary) -> int:
	if tpl.has("days"):
		return maxi(1, int(tpl["days"]))
	match str(tpl.get("difficulty", "easy")):
		"easy":
			return 1
		"moderate":
			return 2
		"difficult":
			return 3
		"exceptional":
			return 5
	return 2

func is_consultation(c: Dictionary) -> bool:
	return str(c.get("category", "")) == "consultation"

func _offer_count() -> int:
	var n := 0
	for c in commissions:
		if str(c["state"]) == "offered" and not is_consultation(c):
			n += 1
	return n

func _active_count() -> int:
	var n := 0
	for c in commissions:
		if str(c["state"]) == "accepted" and not is_consultation(c):
			n += 1
	return n

func _consult_offer_count() -> int:
	var n := 0
	for c in commissions:
		if str(c["state"]) == "offered" and is_consultation(c):
			n += 1
	return n

func _consult_active_count() -> int:
	var n := 0
	for c in commissions:
		if str(c["state"]) == "accepted" and is_consultation(c):
			n += 1
	return n

func _template_open(template_id: String) -> bool:
	for c in commissions:
		if str(c.get("template", "")) == template_id and str(c["state"]) in ["offered", "accepted"]:
			return true
	return false

func _pick_commission_template() -> Dictionary:
	var board := _board_cfg()
	var bag: Array = []
	for tpl in board.get("templates", []):
		if shop_level < int(tpl.get("min_level", 1)):
			continue
		var req := str(tpl.get("requires", ""))
		if req != "" and not unlocked.has(req):
			continue
		if _template_open(str(tpl["id"])):
			continue
		for _i in maxi(1, int(tpl.get("weight", 1))):
			bag.append(tpl)
	if bag.is_empty():
		return {}
	return bag[rng.randi() % bag.size()]

func _visitor_label(kind: String) -> String:
	var names: Array = _board_cfg().get("names", ["Hana", "Bram", "Sable"])
	if names.is_empty():
		names = ["Hana"]
	var name := str(names[rng.randi() % names.size()])
	return "%s, %s" % [name, an(kind)]

func _commission_customer() -> Dictionary:
	if not customers.is_empty():
		var live: Dictionary = customers[rng.randi() % customers.size()]
		var kind := str(live.get("type", "villager"))
		return {"type": kind, "label": _visitor_label(kind)}
	var options: Array = content.get("customers", [])
	if options.is_empty():
		return {"type": "villager", "label": _visitor_label("villager")}
	var bag: Array = []
	for opt in options:
		for _i in maxi(1, int(opt.get("weight", 1))):
			bag.append(opt)
	var picked: Dictionary = bag[rng.randi() % bag.size()]
	return {"type": str(picked.get("type", "villager")), "label": _visitor_label(str(picked.get("type", "villager")))}

func _post_commission(tpl: Dictionary, who: Dictionary, quiet: bool = false) -> String:
	var days := _commission_days(tpl)
	var window := float(days) * 86400.0
	commission_seq += 1
	var cid := "cm%d" % commission_seq
	commissions.append({
		"id": cid,
		"template": str(tpl["id"]),
		"name": str(tpl.get("name", "Commission")),
		"blurb": str(tpl.get("blurb", "")),
		"category": str(tpl.get("category", "basic")),
		"difficulty": str(tpl.get("difficulty", "easy")),
		"needs": (tpl.get("needs", []) as Array).duplicate(true),
		"skills": (tpl.get("skills", []) as Array).duplicate(true),
		"gold": int(tpl.get("gold", 0)),
		"xp": int(tpl.get("xp", 0)),
		"rep": int(tpl.get("rep", 0)),
		"rewards": (tpl.get("rewards", []) as Array).duplicate(true),
		"grants": str(tpl.get("grants", "")),
		"days": days,
		"state": "offered",
		"customer": str(who.get("label", "A customer")),
		"customer_type": str(who.get("type", "villager")),
		"worker_id": "",
		"offered_at": game_seconds,
		"offer_until": game_seconds + window,
		"accepted_at": 0.0,
		"deadline": 0.0,
		"grace_until": 0.0,
		"claimed": false,
		"timing": "",
		"ritual": str(tpl.get("ritual", "")),
		"reading": _reading_copy(tpl),
		"read_ok": false,
		"step_i": 0,
		"element": str(tpl.get("element", "")),
		"fight": bool(tpl.get("fight", false)),
		"fought": false,
		"ward": bool(tpl.get("ward", false)),
		"enemy": str(tpl.get("enemy", "")),
		"fight_hp": int(tpl.get("hp", 40)),
		"fight_damage": int(tpl.get("damage", 6)),
	})
	if bool(who.get("returning", false)):
		var line := _patron_line(str(who.get("name", "")), int(who.get("helped", 1)))
		if line != "":
			commissions[commissions.size() - 1]["blurb"] = line + " " + str(commissions[commissions.size() - 1]["blurb"])
	if not quiet:
		_post("%s has a new job for you: %s. See the Board." % [who.get("label", "A customer"), tpl.get("name", "a commission")])
	return cid

func _seed_commissions() -> void:
	var board := _board_cfg()
	var want := mini(2, int(board.get("max_offered", 3)))
	var guard := 0
	while _offer_count() < want and guard < 8:
		guard += 1
		var tpl := _pick_commission_template()
		if tpl.is_empty():
			break
		_post_commission(tpl, _commission_customer(), true)
	commission_next = game_seconds + float(board.get("offer_every_hours", 5)) * 3600.0

func _tick_commissions(_dt: float) -> void:
	_settle_commissions()
	_note_ready_commissions()
	var board := _board_cfg()
	if game_seconds + 0.001 < commission_next:
		return
	var every := float(board.get("offer_every_hours", 5)) * 3600.0
	commission_next = game_seconds + every
	if _offer_count() >= int(board.get("max_offered", 3)):
		return
	if _active_count() >= int(board.get("max_active", 3)) and _offer_count() >= 1:
		return
	var tpl := _pick_commission_template()
	if tpl.is_empty():
		return
	_post_commission(tpl, _commission_customer())

func _settle_commissions() -> void:
	var penalty := int(_board_cfg().get("fail_rep", 2))
	for c in commissions:
		var state := str(c["state"])
		if state == "offered" and game_seconds > float(c.get("offer_until", 0.0)):
			c["state"] = "expired_offer"
			_post("The job %s is gone from the Board." % c["name"])
		elif state == "accepted" and not bool(c.get("claimed", false)) and game_seconds > float(c.get("grace_until", 0.0)):
			c["state"] = "failed"
			c["timing"] = "expired"
			reputation = maxi(0, reputation - penalty)
			_post("You ran out of time for %s. It cost you some fame." % c["name"])

func _find_commission(id: String) -> Dictionary:
	for c in commissions:
		if str(c["id"]) == id:
			return c
	return {}

func commission_stored(item: String) -> int:
	var n := _count_at("overflow", item)
	for piece in pieces:
		if piece.has("storage"):
			n += _count_at("loc:" + str(piece["id"]), item)
	return n

func commission_progress(c: Dictionary) -> Dictionary:
	var need := 0
	var have := 0
	var lines: Array = []
	for row in c.get("needs", []):
		var item := str(row.get("item", ""))
		var qty := int(row.get("qty", 0))
		var got := mini(qty, commission_stored(item))
		need += qty
		have += got
		lines.append({"item": item, "name": _item_label(item), "qty": qty, "have": got})
	return {"have": have, "need": need, "lines": lines, "done": need > 0 and have >= need}

func commission_ready(c: Dictionary) -> bool:
	if str(c.get("state", "")) != "accepted" or bool(c.get("claimed", false)):
		return false
	if game_seconds > float(c.get("grace_until", 0.0)):
		return false
	if is_consultation(c) and _consult_block(c) != "":
		return false
	var skills: Array = c.get("skills", [])
	if not skills.is_empty():
		var w := _assigned_worker(c)
		if w.is_empty() or not _spirit_meets(w, c):
			return false
	for row in c.get("needs", []):
		if commission_stored(str(row.get("item", ""))) < int(row.get("qty", 0)):
			return false
	return true

func commission_ready_count() -> int:
	var n := 0
	for c in commissions:
		if commission_ready(c):
			n += 1
	return n

func _note_ready_commissions() -> void:
	for c in commissions:
		if not commission_ready(c):
			c["ready_noted"] = false
			continue
		if bool(c.get("ready_noted", false)):
			continue
		c["ready_noted"] = true
		_post("%s is ready to hand over. Open the Board." % str(c.get("name", "A commission")))

# "a villager", "an adventurer".
static func an(word: String) -> String:
	return ("an " if word.substr(0, 1).to_lower() in ["a", "e", "i", "o", "u"] else "a ") + word

func _item_label(item: String) -> String:
	if content.get("items", {}).has(item):
		return str(content["items"][item].get("name", item))
	if is_crop(item):
		return str(content.get("farming", {}).get("crops", {}).get(item, {}).get("name", item))
	return item.capitalize()

func _spirit_meets(w: Dictionary, c: Dictionary) -> bool:
	if w.is_empty():
		return false
	for row in c.get("skills", []):
		if skill_level(w, str(row.get("skill", ""))) < int(row.get("level", 1)):
			return false
	return true

func commission_skill_lines(c: Dictionary) -> Array:
	var lines: Array = []
	for row in c.get("skills", []):
		var skill := str(row.get("skill", ""))
		var need := int(row.get("level", 1))
		var best := 0
		var who := ""
		for w in workers:
			var lv := skill_level(w, skill)
			if lv > best:
				best = lv
				who = str(w["name"])
		lines.append({"skill": skill, "name": skill_name(skill), "level": need, "best": best, "who": who})
	return lines

func commission_remaining(c: Dictionary) -> float:
	var state := str(c.get("state", ""))
	if state == "offered":
		return float(c.get("offer_until", 0.0)) - game_seconds
	if state == "accepted":
		if game_seconds <= float(c.get("deadline", 0.0)):
			return float(c["deadline"]) - game_seconds
		return float(c.get("grace_until", 0.0)) - game_seconds
	return 0.0

func commission_time_text(c: Dictionary) -> String:
	var state := str(c.get("state", ""))
	if state == "offered":
		return "Open for %s. You get %s to do it." % [_span_text(commission_remaining(c)), _day_word(int(c.get("days", 1)))]
	if state == "accepted":
		if game_seconds <= float(c.get("deadline", 0.0)):
			return "%s left" % _span_text(float(c["deadline"]) - game_seconds)
		if game_seconds <= float(c.get("grace_until", 0.0)):
			return "Late, so it pays less. %s until it is lost." % _span_text(float(c["grace_until"]) - game_seconds)
		return "Out of time"
	if state == "done":
		return {"early": "done early", "late": "done late"}.get(str(c.get("timing", "")), "done")
	if state == "failed":
		return "ran out of time"
	return state.capitalize()

func _day_word(days: int) -> String:
	return "1 day" if days == 1 else "%d days" % days

func _span_text(seconds: float) -> String:
	if seconds <= 0.0:
		return "no time"
	var hours := int(seconds / 3600.0)
	var mins := int(fmod(seconds, 3600.0) / 60.0)
	if hours >= 48:
		return "%d days %d h" % [hours / 24, hours % 24]
	if hours >= 1:
		return "%d h %d m" % [hours, mins]
	return "%d m" % maxi(1, mins)

func commission_timing(c: Dictionary) -> String:
	var duration := float(int(c.get("days", 1))) * 86400.0
	var left := float(c.get("deadline", 0.0)) - game_seconds
	if game_seconds > float(c.get("grace_until", 0.0)):
		return "expired"
	if left < 0.0:
		return "late"
	var early := float(_board_cfg().get("early_fraction", 0.35))
	if left >= duration * early:
		return "early"
	return "on_time"

func _assigned_worker(c: Dictionary) -> Dictionary:
	return get_worker(str(c.get("worker_id", "")))

func commission_payout(c: Dictionary) -> Dictionary:
	var board := _board_cfg()
	var mult := 1.0
	var w := _assigned_worker(c)
	if not w.is_empty():
		var charm := float(skill_level(w, "charisma") - 1) * float(board.get("charisma_pay", 0.004))
		mult += minf(float(board.get("charisma_pay_cap", 0.4)), charm)
		var over := 0
		for row in c.get("skills", []):
			over += maxi(0, skill_level(w, str(row.get("skill", ""))) - int(row.get("level", 1)))
		mult += minf(float(board.get("skill_pay_cap", 0.3)), float(over) * float(board.get("skill_pay", 0.003)))
	var timing := commission_timing(c)
	var rep := int(c.get("rep", 0))
	if timing == "early":
		mult *= 1.0 + float(board.get("early_bonus", 0.2))
		rep += int(board.get("early_rep", 1))
	elif timing == "late":
		mult *= float(board.get("late_pay", 0.65))
		rep = 0
	elif timing == "expired":
		mult = 0.0
		rep = 0
	if perks.has("perk:board"):
		mult *= 1.15
	return {"gold": int(round(float(c.get("gold", 0)) * mult)), "rep": rep, "xp": int(c.get("xp", 0)), "timing": timing}

func accept_commission(id: String) -> String:
	var c := _find_commission(id)
	if c.is_empty():
		return "missing"
	if str(c["state"]) != "offered":
		return "not offered"
	if is_consultation(c):
		if _consult_active_count() >= int(_spirit_cfg().get("consult_max_active", 1)):
			return "too many active"
	elif _active_count() >= int(_board_cfg().get("max_active", 3)):
		return "too many active"
	var days := int(c.get("days", 1))
	c["state"] = "accepted"
	c["accepted_at"] = game_seconds
	c["deadline"] = game_seconds + float(days) * 86400.0
	c["grace_until"] = float(c["deadline"]) + float(_board_cfg().get("late_grace_hours", 6)) * 3600.0
	_post("You took the job %s. %s." % [c["name"], commission_time_text(c)])
	if str(c.get("worker_id", "")) != "":
		_wake_commission(str(c["worker_id"]))
	return "ok"

func decline_commission(id: String) -> String:
	var c := _find_commission(id)
	if c.is_empty():
		return "missing"
	if str(c["state"]) != "offered":
		return "not offered"
	c["state"] = "declined"
	c["worker_id"] = ""
	_post("You said no to %s." % c["name"])
	return "ok"

func assign_commission(id: String, worker_id: String) -> String:
	var c := _find_commission(id)
	if c.is_empty():
		return "missing"
	if str(c["state"]) not in ["offered", "accepted"]:
		return "not open"
	if worker_id == "":
		_stop_commission_worker(str(c.get("worker_id", "")), id)
		c["worker_id"] = ""
		return "ok"
	var w := get_worker(worker_id)
	if w.is_empty():
		return "missing spirit"
	if bool(w.get("suspended", false)):
		return "away"
	var el := str(c.get("element", ""))
	if el != "" and spirit_element(w) != el:
		return "element"
	if not _spirit_meets(w, c):
		return "skill"
	for other in commissions:
		if str(other["id"]) == id:
			continue
		if str(other["state"]) == "accepted" and str(other.get("worker_id", "")) == worker_id:
			return "busy"
	var previous := str(c.get("worker_id", ""))
	c["worker_id"] = worker_id
	if previous != "" and previous != worker_id:
		_stop_commission_worker(previous, id)
	if str(c.get("state", "")) == "accepted":
		_wake_commission(worker_id)
	return "ok"

func deliver_commission(id: String) -> String:
	var c := _find_commission(id)
	if c.is_empty():
		return "missing"
	if bool(c.get("claimed", false)) or str(c["state"]) == "done":
		return "already"
	if str(c["state"]) == "failed":
		return "expired"
	if str(c["state"]) != "accepted":
		return "not active"
	if game_seconds > float(c.get("grace_until", 0.0)):
		_settle_commissions()
		return "expired"
	if is_consultation(c):
		var blocked := _consult_block(c)
		if blocked != "":
			return blocked
	var skills: Array = c.get("skills", [])
	if not skills.is_empty():
		var w := _assigned_worker(c)
		if w.is_empty():
			return "unassigned"
		if not _spirit_meets(w, c):
			return "skill"
	for row in c.get("needs", []):
		if commission_stored(str(row.get("item", ""))) < int(row.get("qty", 0)):
			return "short"
	c["claimed"] = true
	c["timing"] = commission_timing(c)
	c["state"] = "done"
	for row in c.get("needs", []):
		_consume_base(str(row.get("item", "")), int(row.get("qty", 0)))
	var pay := commission_payout(c)
	c["paid"] = int(pay["gold"])
	if int(pay["gold"]) > 0:
		ledger.earn(int(pay["gold"]))
	if int(pay["xp"]) > 0:
		add_shop_xp(int(pay["xp"]))
	if int(pay["rep"]) > 0:
		reputation = mini(100, reputation + int(pay["rep"]))
	for reward in c.get("rewards", []):
		_grant_commission_item(str(reward.get("item", "")), int(reward.get("qty", 0)))
	var grant_id := str(c.get("grants", ""))
	if grant_id != "":
		unlocked[grant_id] = true
	if is_consultation(c):
		_remember_patron(c)
		if bool(c.get("ward", false)):
			ward_until = game_seconds + float(_spirit_cfg().get("ward_hours", 24)) * 3600.0
			_post("Your shop is safe from bad spirits for a day.")
	var word := "Helped with" if is_consultation(c) else "Job done"
	if str(c["timing"]) == "early":
		word = "Helped early with" if is_consultation(c) else "Job done early"
	elif str(c["timing"]) == "late":
		word = "Helped late with" if is_consultation(c) else "Job done late"
	_post("%s: %s. +%d gold." % [word, c["name"], int(pay["gold"])])
	return "ok"

func _grant_commission_item(item: String, qty: int) -> void:
	if item == "" or qty <= 0:
		return
	var dest := _best_storage("shop", item, qty)
	if dest.is_empty():
		dest = _any_storage(item, qty)
	if dest.is_empty():
		grant("overflow", item, qty)
	else:
		grant("loc:" + str(dest["id"]), item, qty)

func _quality_ok(item: String, minimum: String) -> bool:
	return _best_quality(item) >= int(content["quality_rank"].get(minimum, 0))

func _best_quality(item: String) -> int:
	var best := -1
	for loc in ledger.locations.keys():
		for stack in ledger.locations[loc].keys():
			if _base(str(stack)) != item:
				continue
			if int(ledger.locations[loc][stack]) <= 0:
				continue
			best = maxi(best, int(content["quality_rank"].get(_quality(str(stack)), 0)))
	return best

# --- consultations and omens ----------------------------------------------

func _spirit_cfg() -> Dictionary:
	var cfg: Variant = content.get("spiritual", {})
	if cfg is Dictionary:
		return cfg
	return {}

func _company_cfg() -> Dictionary:
	var raw: Variant = _spirit_cfg().get("sanctuary", {})
	if raw is Dictionary:
		return raw
	return {}

func _ensure_company(w: Dictionary) -> void:
	var cfg := _company_cfg()
	if not w.has("wellbeing"):
		w["wellbeing"] = int(cfg.get("well_start", 78))
	w["wellbeing"] = clampf(float(w["wellbeing"]), 0.0, 100.0)
	if not w.has("bond"):
		w["bond"] = int(cfg.get("bond_start", 8))
	w["bond"] = clampi(int(w["bond"]), 0, 100)
	if not w.has("bond_talk"):
		w["bond_talk"] = -1000.0
	if not w.has("haven_id"):
		w["haven_id"] = ""
	if not w.has("idle_t"):
		w["idle_t"] = 0.0
	if not w.has("wander"):
		w["wander"] = 0
	if not w.has("practice_t"):
		w["practice_t"] = 0.0
	if not w.has("say"):
		w["say"] = ""
	if not w.has("say_t"):
		w["say_t"] = 0.0
	if not w.has("follow_t"):
		w["follow_t"] = 0.0
	if not w.has("worn_note"):
		w["worn_note"] = false

func spirit_temper(w: Dictionary) -> String:
	match spirit_element(w):
		"fire":
			return "playful"
		"water":
			return "quiet"
		"earth":
			return "steady"
		"light":
			return "helpful"
		"shadow":
			return "solitary"
	return "steady"

func bond_name(bond: int) -> String:
	if bond >= 70:
		return "companion"
	if bond >= 40:
		return "trusted"
	if bond >= 20:
		return "familiar"
	return "new"

func well_name(n: int) -> String:
	if n < 35:
		return "worn"
	if n < 55:
		return "tired"
	if n < 85:
		return "rested"
	return "bright"

func company_blurb(w: Dictionary) -> String:
	_ensure_company(w)
	var line := "%s · %s · %s" % [spirit_temper(w).capitalize(), bond_name(int(w["bond"])).capitalize(), well_name(int(w["wellbeing"]))]
	if str(company_request.get("worker_id", "")) == str(w.get("id", "")) and str(company_request.get("state", "")) == "open":
		line += "\n" + str(company_request.get("line", ""))
	return line

func _add_bond(w: Dictionary, amount: int) -> void:
	_ensure_company(w)
	w["bond"] = clampi(int(w["bond"]) + amount, 0, 100)

func _spirit_say(w: Dictionary, line: String) -> void:
	w["say"] = line
	w["say_t"] = 3.6

func _tick_company(dt: float) -> void:
	for w in workers:
		if bool(w.get("suspended", false)):
			continue
		_ensure_company(w)
		if float(w.get("say_t", 0.0)) > 0.0:
			w["say_t"] = maxf(0.0, float(w["say_t"]) - dt)
		_tend_wellbeing(w, dt)
		_tend_practice(w, dt)
		if str(w.get("phase", "")) == "follow":
			w["follow_t"] = float(w.get("follow_t", 0.0)) + dt
			if float(w["follow_t"]) >= 60.0:
				w["follow_t"] = 0.0
				_add_bond(w, 1)
	if str(company_request.get("state", "")) == "open":
		var owner := get_worker(str(company_request.get("worker_id", "")))
		if not owner.is_empty():
			_check_request_done(owner)
	if not day_running:
		return
	if game_seconds + 0.001 >= company_next:
		company_next = game_seconds + float(_company_cfg().get("request_hours", 10)) * 3600.0
		_auto_request()
	if game_seconds + 0.001 >= event_next:
		event_next = game_seconds + float(_company_cfg().get("event_hours", 9)) * 3600.0
		_auto_event()

func _tend_wellbeing(w: Dictionary, dt: float) -> void:
	var cfg := _company_cfg()
	var role := str(w.get("role", ""))
	var phase := str(w.get("phase", ""))
	var working := role != "" and role != "none" and phase in ["work", "operate", "gather", "cook", "make", "farm", "goto", "mind"]
	var value := float(w.get("wellbeing", 78))
	if day_running and working:
		value -= float(cfg.get("well_drain", 0.04)) * dt
	elif role == "none" or phase == "follow":
		var rate := float(cfg.get("well_rest", 0.06))
		var piece := get_piece(str(w.get("haven_id", "")))
		if role == "none" and _at_haven(w, piece):
			rate = float(cfg.get("well_haven", 0.1))
			var mood := haven_mood(w, piece)
			if mood == "opposed":
				rate *= 0.35
			elif mood == "matched":
				rate *= 1.6
		value += rate * dt
	var before := int(w.get("wellbeing", 78))
	value = clampf(value, 0.0, 100.0)
	w["wellbeing"] = value
	var low := int(cfg.get("well_low", 35))
	if int(value) < low and before >= low and not bool(w.get("worn_note", false)):
		w["worn_note"] = true
		_post("%s is tired and needs a rest." % str(w.get("name", "A spirit")))
	elif int(value) >= 60 and bool(w.get("worn_note", false)):
		w["worn_note"] = false

func haven_mood(w: Dictionary, piece: Dictionary) -> String:
	if _haven_kind(piece) != "shrine":
		return "fine"
	var el := spirit_element(w)
	var there := str(piece.get("element", ""))
	if el == "" or there == "":
		return "fine"
	if el == there:
		return "matched"
	var opposed := {"fire": "water", "water": "fire", "light": "shadow", "shadow": "light"}
	if str(opposed.get(el, "")) == there:
		return "opposed"
	return "fine"

func _haven_kind(piece: Dictionary) -> String:
	if piece.is_empty():
		return ""
	if str(piece.get("haven", "")) != "":
		return str(piece["haven"])
	if str(piece.get("kind", "")) == "sanctuary":
		return "rest"
	return ""

func _haven_rank(w: Dictionary, piece: Dictionary) -> int:
	var haven := _haven_kind(piece)
	var score := 1
	match spirit_temper(w):
		"playful":
			if haven == "garden" or haven == "gather":
				score = 5
		"quiet":
			if haven == "meditate" or haven == "rest":
				score = 5
		"steady":
			if haven == "train" or haven == "garden":
				score = 5
		"helpful":
			if haven == "rest" and str(piece.get("area", "")) == "shop":
				score = 5
			elif haven == "garden":
				score = 3
		"solitary":
			if haven == "shrine" or haven == "meditate":
				score = 5
	if haven_mood(w, piece) == "opposed":
		score = 0
	return score

func _haven_free(piece: Dictionary, w: Dictionary) -> bool:
	if piece.is_empty() or _haven_kind(piece) == "":
		return false
	var room := 2 if _haven_kind(piece) == "gather" else 1
	var n := 0
	for other in workers:
		if str(other.get("id", "")) == str(w.get("id", "")):
			continue
		if str(other.get("haven_id", "")) == str(piece.get("id", "")) and str(other.get("role", "")) == "none":
			n += 1
	return n < room

func _claim_haven(w: Dictionary) -> Dictionary:
	var held := get_piece(str(w.get("haven_id", "")))
	if _haven_free(held, w) and str(held.get("area", "")) == str(w.get("area", "")):
		return held
	var best: Dictionary = {}
	var best_s := 0
	for piece in pieces:
		if str(piece.get("area", "")) != str(w.get("area", "")):
			continue
		if not _haven_free(piece, w):
			continue
		var score := _haven_rank(w, piece)
		if score > best_s:
			best_s = score
			best = piece
	return best

func _crowd_spot(area: String, spot: Vector3) -> Vector3:
	var clear := spot
	for piece in pieces:
		if str(piece.get("area", "")) != area:
			continue
		var kind := str(piece.get("kind", ""))
		if kind != "door" and kind != "impossible_door":
			continue
		if clear.distance_to(piece["pos"]) < 1.8:
			clear += Vector3(0, 0, 1.6)
	if area == "shop":
		var reg := _first_kind("register")
		if not reg.is_empty() and clear.distance_to(reg["pos"]) < 1.3:
			clear += Vector3(-1.4, 0, 0.4)
		for c in customers:
			if clear.distance_to(c.get("pos", clear)) < 1.05:
				clear += Vector3(1.2, 0, 0)
	return clear

func _haven_stand(piece: Dictionary) -> Vector3:
	var pos: Vector3 = piece["pos"]
	var spot := pos + Vector3(0, 0, float(piece.get("d", 1.0)) * 0.5 + 0.75)
	return _crowd_spot(str(piece.get("area", "shop")), spot)

func _at_haven(w: Dictionary, piece: Dictionary) -> bool:
	if piece.is_empty():
		return false
	if w["pos"].distance_to(piece["pos"]) <= 1.7:
		return true
	return w["pos"].distance_to(_haven_stand(piece)) <= 1.5

func _haven_label(piece: Dictionary) -> String:
	match _haven_kind(piece):
		"rest":
			return "resting"
		"meditate":
			return "meditating"
		"shrine":
			return "at the shrine"
		"train":
			return "practicing"
		"garden":
			return "in the garden"
		"gather":
			return "in the circle"
	return "at ease"

func _idle_spirit(w: Dictionary, dt: float) -> void:
	_ensure_company(w)
	var piece := _claim_haven(w)
	if piece.is_empty():
		w["haven_id"] = ""
		w["wander"] = 0
		return
	w["haven_id"] = str(piece["id"])
	var spot := _haven_stand(piece)
	w["idle_t"] = float(w.get("idle_t", 0.0)) + dt
	var dest := spot
	var temper := spirit_temper(w)
	if temper == "playful" or temper == "steady":
		var aside := _crowd_spot(str(w.get("area", "")), spot + Vector3(1.3, 0, 0.2))
		if int(w.get("wander", 0)) == 0 and float(w["idle_t"]) > 14.0 and aside.distance_to(spot) > 0.45:
			w["wander"] = 1
			w["idle_t"] = 0.0
			dest = aside
		elif int(w.get("wander", 0)) == 1:
			dest = aside
			if float(w["idle_t"]) > 6.0:
				w["wander"] = 0
				w["idle_t"] = 0.0
				dest = spot
	else:
		w["wander"] = 0
	if haven_mood(w, piece) == "opposed" and not bool(w.get("opposed_said", false)):
		w["opposed_said"] = true
		_spirit_say(w, "This place does not suit me.")
	w["dest"] = dest
	w["dest_area"] = str(w.get("area", ""))
	w["dest_floor"] = int(w.get("floor", 0))
	if (w["pos"] as Vector3).distance_to(dest) > 0.5:
		_move_toward(w, dest, int(w.get("floor", 0)), dt)
		w["label"] = "wandering"
	else:
		w["label"] = _haven_label(piece)
	if temper == "helpful":
		_helpful_answer(w)

func _helpful_answer(w: Dictionary) -> void:
	for c in customers:
		if str(c.get("help", "")) != "where":
			continue
		if str(w.get("area", "")) != "shop":
			continue
		if (w["pos"] as Vector3).distance_to(c.get("pos", w["pos"])) > 2.2:
			continue
		answer_customer(str(c["id"]))
		return

func _tend_practice(w: Dictionary, dt: float) -> void:
	if str(w.get("role", "")) != "none":
		w["practice_t"] = 0.0
		return
	var piece := get_piece(str(w.get("haven_id", "")))
	if _haven_kind(piece) != "train" or not _at_haven(w, piece):
		w["practice_t"] = 0.0
		return
	var skill := str(piece.get("train", "gathering"))
	if not skill_ids().has(skill):
		return
	w["practice_t"] = float(w.get("practice_t", 0.0)) + dt
	var need := float(_company_cfg().get("train_seconds", 24.0))
	if float(w["practice_t"]) < need:
		return
	w["practice_t"] = 0.0
	add_skill_xp(w, skill, int(_company_cfg().get("train_xp", 4)))

func nearest_spirit() -> String:
	var best := ""
	var best_d := 2.35
	for w in workers:
		if bool(w.get("suspended", false)) or str(w.get("area", "")) != str(view_area):
			continue
		var dist: float = player_pos.distance_to(w.get("pos", player_pos))
		if dist < best_d:
			best_d = dist
			best = str(w.get("id", ""))
	return best

func nearest_haven(at: Vector3, area: String, radius: float) -> Dictionary:
	var best: Dictionary = {}
	var best_d := radius
	for piece in pieces:
		if str(piece.get("area", "")) != area or _haven_kind(piece) == "":
			continue
		var dist: float = at.distance_to(piece["pos"])
		if dist < best_d:
			best_d = dist
			best = piece
	return best

func greet_spirit(id: String) -> String:
	var w := get_worker(id)
	if w.is_empty():
		return "missing"
	if str(view_area) != str(w.get("area", "")) or player_pos.distance_to(w["pos"]) > 2.4:
		return "far"
	_ensure_company(w)
	var gap := float(_company_cfg().get("talk_gap", 20.0))
	var fresh := sim_time - float(w.get("bond_talk", -1000.0)) >= gap
	if fresh:
		w["bond_talk"] = sim_time
		_add_bond(w, int(_company_cfg().get("bond_talk", 3)))
		w["wellbeing"] = minf(100.0, float(w["wellbeing"]) + 8.0)
		if str(company_request.get("kind", "")) == "greet" and str(company_request.get("state", "")) == "open" and str(company_request.get("worker_id", "")) != id:
			company_request["greeted"] = true
	_spirit_say(w, _greet_line(w, fresh))
	_check_request_done(w)
	if fresh:
		return "ok"
	return "soon"

func _greet_line(w: Dictionary, fresh: bool) -> String:
	if str(company_request.get("worker_id", "")) == str(w.get("id", "")) and str(company_request.get("state", "")) == "open":
		return str(company_request.get("line", "I have a small request."))
	if not fresh:
		return "I am glad you are here."
	var temper := spirit_temper(w)
	var bond := int(w.get("bond", 0))
	if bond >= 70:
		match temper:
			"playful":
				return "Stay a while. I saved the sunny spot."
			"quiet":
				return "The quiet is better when you share it."
			"steady":
				return "I will keep the watch with you."
			"helpful":
				return "Tell me who needs a hand."
			"solitary":
				return "You can sit. I do not mind you."
	if bond >= 40:
		match temper:
			"playful":
				return "You came back. Good."
			"quiet":
				return "I was resting. You are welcome."
			"steady":
				return "The work can wait a moment."
			"helpful":
				return "The shop feels kinder today."
			"solitary":
				return "I kept this corner."
	match temper:
		"playful":
			return "The shop has room to play, if we are careful."
		"quiet":
			return "A soft voice is enough."
		"steady":
			return "I am here."
		"helpful":
			return "Point me at whoever looks lost."
		"solitary":
			return "I like the edge of the room."
	return "Hello."

func _gift_list(element: String) -> Array:
	var gifts: Variant = _company_cfg().get("gifts", {})
	if gifts is Dictionary and (gifts as Dictionary).has(element):
		return (gifts as Dictionary)[element]
	return []

func preferred_gift(w: Dictionary) -> String:
	for item in _gift_list(spirit_element(w)):
		if commission_stored(str(item)) > 0:
			return str(item)
	return ""

func gift_spirit(id: String, item: String = "") -> String:
	var w := get_worker(id)
	if w.is_empty():
		return "missing"
	if str(view_area) != str(w.get("area", "")) or player_pos.distance_to(w["pos"]) > 2.4:
		return "far"
	var want := item
	if want == "":
		want = preferred_gift(w)
	if want == "" or _consume_base(want, 1) < 1:
		return "none"
	var liked := false
	for gift in _gift_list(spirit_element(w)):
		if str(gift) == want:
			liked = true
	if liked:
		_add_bond(w, int(_company_cfg().get("bond_gift", 8)))
		w["wellbeing"] = minf(100.0, float(w["wellbeing"]) + 10.0)
		_spirit_say(w, "This is the right gift. Thank you.")
	else:
		_add_bond(w, int(_company_cfg().get("bond_plain", 1)))
		_spirit_say(w, "I will keep it.")
	if str(company_request.get("worker_id", "")) == id and str(company_request.get("kind", "")) == "item" and str(company_request.get("item", "")) == want:
		_finish_request(w)
	return "ok"

func invite_follow(id: String) -> String:
	var w := get_worker(id)
	if w.is_empty():
		return "missing"
	if bool(w.get("suspended", false)):
		return "away"
	if str(w.get("role", "")) not in ["", "none"] and str(w.get("job", "")) != "follow":
		return "busy"
	var prios: Array = w["priorities"]
	prios.erase("follow")
	prios.push_front("follow")
	w["priorities"] = prios
	w["role"] = ""
	w["job"] = "follow"
	w["phase"] = "follow"
	w["task"] = {}
	w["label"] = "following"
	w["haven_id"] = ""
	_spirit_say(w, "I will come with you.")
	_add_bond(w, 1)
	return "ok"

func dismiss_follow(id: String) -> String:
	var w := get_worker(id)
	if w.is_empty():
		return "missing"
	if str(w.get("phase", "")) != "follow" and str(w.get("job", "")) != "follow":
		return "quiet"
	var prios: Array = w["priorities"]
	prios.erase("follow")
	w["priorities"] = prios
	w["role"] = "none"
	w["job"] = "none"
	w["phase"] = "idle"
	w["task"] = {}
	w["label"] = "at ease"
	_spirit_say(w, "I will stay and rest.")
	return "ok"

func cycle_haven(piece_id: String) -> String:
	var piece := get_piece(piece_id)
	var kind := _haven_kind(piece)
	if kind == "shrine":
		var order: Array = ["fire", "water", "earth", "light", "shadow"]
		var cur := str(piece.get("element", "fire"))
		var at := order.find(cur)
		var nxt := "fire"
		if at >= 0:
			nxt = str(order[(at + 1) % order.size()])
		piece["element"] = nxt
		return nxt
	if kind == "train":
		var skills: Array = ["gathering", "chopping", "digging", "mining", "strength"]
		var cur_s := str(piece.get("train", "gathering"))
		var at_s := skills.find(cur_s)
		var nxt_s := "gathering"
		if at_s >= 0:
			nxt_s = str(skills[(at_s + 1) % skills.size()])
		piece["train"] = nxt_s
		return nxt_s
	return ""

func offer_company_request(worker_id: String, request_id: String = "") -> String:
	if str(company_request.get("state", "")) == "open":
		return "busy"
	var w := get_worker(worker_id)
	if w.is_empty():
		for other in workers:
			if str(other.get("role", "")) == "none" and not bool(other.get("suspended", false)):
				w = other
				break
	if w.is_empty() and not workers.is_empty():
		w = workers[0]
	if w.is_empty():
		return "missing"
	var tpl: Dictionary = {}
	for row in _company_cfg().get("requests", []):
		if request_id == "" or str(row.get("id", "")) == request_id:
			tpl = row
			break
	if tpl.is_empty():
		return "unknown"
	if str(tpl.get("kind", "")) == "rest" and _count_haven(str(tpl.get("haven", ""))) <= 0:
		return "nowhere"
	company_request = {
		"id": str(tpl.get("id", "")),
		"kind": str(tpl.get("kind", "")),
		"item": str(tpl.get("item", "")),
		"area": str(tpl.get("area", "")),
		"haven": str(tpl.get("haven", "")),
		"line": str(tpl.get("line", "")),
		"bond": int(tpl.get("bond", 10)),
		"worker_id": str(w["id"]),
		"state": "open",
		"greeted": false,
	}
	_spirit_say(w, str(company_request["line"]))
	_post("%s: %s" % [str(w["name"]), str(company_request["line"])])
	return "ok"

func _count_haven(kind: String) -> int:
	var n := 0
	for piece in pieces:
		if _haven_kind(piece) == kind:
			n += 1
	return n

func _auto_request() -> void:
	if str(company_request.get("state", "")) == "open" or workers.is_empty():
		return
	var rows: Array = _company_cfg().get("requests", [])
	if rows.is_empty():
		return
	var w: Dictionary = {}
	for other in workers:
		if not bool(other.get("suspended", false)) and str(other.get("role", "")) == "none":
			w = other
			break
	if w.is_empty():
		return
	var pick: Dictionary = rows[event_seq % rows.size()]
	event_seq += 1
	if str(pick.get("kind", "")) == "rest" and _count_haven(str(pick.get("haven", "shrine"))) <= 0:
		return
	offer_company_request(str(w["id"]), str(pick.get("id", "")))

func _check_request_done(w: Dictionary) -> void:
	if str(company_request.get("state", "")) != "open":
		return
	if str(company_request.get("worker_id", "")) != str(w.get("id", "")):
		return
	var kind := str(company_request.get("kind", ""))
	if kind == "visit" and str(view_area) == str(company_request.get("area", "")) and str(w.get("area", "")) == str(view_area) and player_pos.distance_to(w["pos"]) <= 3.2:
		_finish_request(w)
	elif kind == "rest":
		var piece := get_piece(str(w.get("haven_id", "")))
		if _haven_kind(piece) == str(company_request.get("haven", "")) and _at_haven(w, piece):
			_finish_request(w)
	elif kind == "greet" and bool(company_request.get("greeted", false)):
		_finish_request(w)

func _finish_request(w: Dictionary) -> void:
	if str(company_request.get("state", "")) != "open":
		return
	_add_bond(w, int(company_request.get("bond", 10)))
	var gold := int(_company_cfg().get("request_gold", 6))
	if gold > 0:
		ledger.earn(gold)
	_post("%s is glad. +%d gold." % [str(w.get("name", "A spirit")), gold])
	_spirit_say(w, "That was what I wanted.")
	company_request["state"] = "done"

func _auto_event() -> void:
	if workers.is_empty():
		return
	var kinds: Array = ["play", "notice", "customer", "omen", "find"]
	var kind := str(kinds[event_seq % kinds.size()])
	event_seq += 1
	spark_company_event(kind)

func spark_company_event(kind: String) -> String:
	if kind == "play":
		for a in workers:
			if str(a.get("role", "")) != "none" or bool(a.get("suspended", false)):
				continue
			for b in workers:
				if str(b.get("id", "")) == str(a.get("id", "")) or str(b.get("role", "")) != "none":
					continue
				if str(a.get("area", "")) != str(b.get("area", "")):
					continue
				if spirit_element(a) != spirit_element(b):
					continue
				if (a["pos"] as Vector3).distance_to(b["pos"]) > 8.0:
					continue
				_add_bond(a, 1)
				_add_bond(b, 1)
				a["label"] = "playing"
				b["label"] = "playing"
				_spirit_say(a, "Come on, just for a moment.")
				_post("%s and %s play together." % [str(a["name"]), str(b["name"])])
				return "play"
		return "quiet"
	if kind == "notice" or kind == "find":
		for w in workers:
			if bool(w.get("suspended", false)):
				continue
			_add_bond(w, 1)
			_spirit_say(w, "There is something odd just past the usual path.")
			_post("%s saw something strange." % str(w["name"]))
			return kind
		return "quiet"
	if kind == "customer":
		for w in workers:
			if spirit_temper(w) != "helpful" or str(w.get("area", "")) != "shop" or customers.is_empty():
				continue
			_spirit_say(w, "That customer is looking for something.")
			_post("%s likes one of the customers." % str(w["name"]))
			return "customer"
		return "quiet"
	if kind == "omen":
		if str(omen.get("state", "")) != "open":
			return "quiet"
		for w in workers:
			if bool(w.get("suspended", false)):
				continue
			_spirit_say(w, "Something in the shop is wrong.")
			_post("%s feels that something is wrong." % str(w["name"]))
			return "omen"
		return "quiet"
	return "unknown"

func _arm_spiritual() -> void:
	var cfg := _spirit_cfg()
	consult_next = game_seconds + float(cfg.get("consult_every_hours", 7)) * 3600.0
	omen_next = game_seconds + float(cfg.get("omen_first_hours", 8)) * 3600.0
	company_next = game_seconds + float(_company_cfg().get("request_hours", 10)) * 3600.0
	event_next = game_seconds + float(_company_cfg().get("event_hours", 9)) * 3600.0

func _reading_copy(tpl: Dictionary) -> Dictionary:
	var raw: Variant = tpl.get("reading", {})
	if raw is Dictionary:
		return (raw as Dictionary).duplicate(true)
	return {}

func spirit_element(w: Dictionary) -> String:
	if w.is_empty() or not spirits.has(str(w.get("spirit_id", ""))):
		return ""
	return str(spirits[str(w["spirit_id"])].get("element", ""))

func ritual_steps(c: Dictionary) -> Array:
	var rites: Variant = _spirit_cfg().get("rituals", {})
	if not (rites is Dictionary):
		return []
	var rite: Variant = (rites as Dictionary).get(str(c.get("ritual", "")), {})
	if rite is Dictionary:
		return (rite as Dictionary).get("steps", [])
	return []

func consult_hint(c: Dictionary) -> String:
	if not is_consultation(c):
		return ""
	if str(c.get("state", "")) == "offered":
		return "Take this job, then pick a spirit to help."
	var parts: Array = []
	var reading: Dictionary = c.get("reading", {}) if c.get("reading", {}) is Dictionary else {}
	if not reading.is_empty() and not bool(c.get("read_ok", false)):
		parts.append(str(reading.get("prompt", "Answer the question.")))
	elif str(c.get("element", "")) != "":
		parts.append("Needs %s spirit." % an(str(c["element"])))
	if bool(c.get("fight", false)) and not bool(c.get("fought", false)):
		parts.append("The bad spirit is still here.")
	elif bool(c.get("fight", false)):
		parts.append("You won the fight.")
	return " ".join(parts)

func _consult_block(c: Dictionary) -> String:
	var reading: Dictionary = c.get("reading", {}) if c.get("reading", {}) is Dictionary else {}
	if not reading.is_empty() and not bool(c.get("read_ok", false)):
		return "unread"
	var w := _assigned_worker(c)
	if str(c.get("ritual", "")) != "" or bool(c.get("fight", false)) or str(c.get("element", "")) != "":
		if w.is_empty():
			return "unassigned"
	var el := str(c.get("element", ""))
	if el != "" and spirit_element(w) != el:
		return "element"
	if bool(c.get("fight", false)) and not bool(c.get("fought", false)):
		return "unfought"
	return ""

func _consult_template(template_id: String) -> Dictionary:
	for tpl in _spirit_cfg().get("consultations", []):
		if str(tpl.get("id", "")) == template_id:
			return tpl
	return {}

func offer_consultation(template_id: String) -> String:
	var tpl := _consult_template(template_id)
	if tpl.is_empty():
		return ""
	return _post_commission(tpl, _commission_customer())

func _pick_consult_template() -> Dictionary:
	var bag: Array = []
	for tpl in _spirit_cfg().get("consultations", []):
		if shop_level < int(tpl.get("min_level", 1)):
			continue
		if _template_open(str(tpl.get("id", ""))):
			continue
		for _i in maxi(1, int(tpl.get("weight", 1))):
			bag.append(tpl)
	if bag.is_empty():
		return {}
	return bag[rng.randi() % bag.size()]

func _consult_customer() -> Dictionary:
	var chance := float(_spirit_cfg().get("return_chance", 0.5))
	if not patrons.is_empty() and rng.randf() < chance:
		var p: Dictionary = patrons[rng.randi() % patrons.size()]
		var name := str(p.get("name", "Hana"))
		var kind := str(p.get("type", "villager"))
		return {"type": kind, "label": "%s, %s" % [name, an(kind)], "returning": true, "name": name, "helped": int(p.get("helped", 1))}
	return _commission_customer()

func _tick_consults(_dt: float) -> void:
	if not day_running:
		return
	if game_seconds + 0.001 < consult_next:
		return
	var every := float(_spirit_cfg().get("consult_every_hours", 7)) * 3600.0
	consult_next = game_seconds + every
	if _consult_offer_count() >= int(_spirit_cfg().get("consult_max_offered", 1)):
		return
	if _consult_active_count() >= int(_spirit_cfg().get("consult_max_active", 1)) and _consult_offer_count() >= 1:
		return
	var tpl := _pick_consult_template()
	if tpl.is_empty():
		return
	_post_commission(tpl, _consult_customer())

func read_consultation(id: String, choice_id: String) -> String:
	var c := _find_commission(id)
	if c.is_empty():
		return "missing"
	if str(c["state"]) != "accepted":
		return "not active"
	var reading: Dictionary = c.get("reading", {}) if c.get("reading", {}) is Dictionary else {}
	if reading.is_empty():
		return "no reading"
	if bool(c.get("read_ok", false)):
		return "done"
	var found: Dictionary = {}
	for choice in reading.get("choices", []):
		if str(choice.get("id", "")) == choice_id:
			found = choice
			break
	if found.is_empty():
		return "unknown"
	if not bool(found.get("correct", false)):
		_post("That is not it.")
		return "wrong"
	c["read_ok"] = true
	if str(found.get("element", "")) != "":
		c["element"] = str(found["element"])
	var named := str(c.get("element", ""))
	_post("You worked it out." if named == "" else "You worked it out. This needs %s spirit." % an(named))
	return "ok"

func perform_ritual(id: String, gesture: String) -> String:
	var c := _find_commission(id)
	if c.is_empty():
		return "missing"
	if str(c["state"]) != "accepted":
		return "not active"
	if not is_consultation(c):
		return "not a consultation"
	var reading: Dictionary = c.get("reading", {}) if c.get("reading", {}) is Dictionary else {}
	if not reading.is_empty() and not bool(c.get("read_ok", false)):
		return "unread"
	var w := _assigned_worker(c)
	if w.is_empty():
		return "unassigned"
	var el := str(c.get("element", ""))
	if el != "" and spirit_element(w) != el:
		return "element"
	var steps: Array = ritual_steps(c)
	var i := int(c.get("step_i", 0))
	if i >= steps.size():
		return "done"
	var expect := ""
	if steps[i] is Dictionary:
		expect = str(steps[i].get("id", ""))
	if gesture != expect:
		c["step_i"] = 0
		_post("That didn't work. %s starts again." % c["name"])
		return "slip"
	c["step_i"] = i + 1
	if int(c["step_i"]) >= steps.size():
		_post("It worked.")
	return "ok"

func begin_consult_fight(id: String) -> String:
	var c := _find_commission(id)
	if c.is_empty():
		return "missing"
	if str(c["state"]) != "accepted":
		return "not active"
	if not bool(c.get("fight", false)):
		return "no fight"
	if bool(c.get("fought", false)):
		return "done"
	if str(omen.get("state", "")) == "open" and str(omen.get("kind", "")) == "invasion":
		return "disturbance"
	var reading: Dictionary = c.get("reading", {}) if c.get("reading", {}) is Dictionary else {}
	if not reading.is_empty() and not bool(c.get("read_ok", false)):
		return "unread"
	var w := _assigned_worker(c)
	if w.is_empty():
		return "unassigned"
	var el := str(c.get("element", ""))
	if el != "" and spirit_element(w) != el:
		return "element"
	var res := start_expedition("meadow", [str(w["spirit_id"])], {
		"skirmish": true,
		"force": true,
		"count": 1,
		"hp": int(c.get("fight_hp", 40)),
		"damage": int(c.get("fight_damage", 6)),
		"enemy_name": str(c.get("enemy", "Shade")),
		"consult_id": id,
		"return_area": "shop",
	})
	if not bool(res.get("ok", false)):
		return str(res.get("error", "no"))
	return "ok"

func _patron_name(label: String) -> String:
	var bits := label.split(",")
	return str(bits[0]).strip_edges()

func _find_patron(name: String) -> Dictionary:
	for p in patrons:
		if str(p.get("name", "")) == name:
			return p
	return {}

func _patron_line(name: String, helped: int) -> String:
	var lines: Array = _spirit_cfg().get("followups", [])
	if lines.is_empty() or name == "":
		return ""
	var idx := mini(maxi(0, helped - 1), lines.size() - 1)
	return str(lines[idx]) % name

func _remember_patron(c: Dictionary) -> void:
	var name := _patron_name(str(c.get("customer", "")))
	if name == "":
		return
	var kind := str(c.get("customer_type", "villager"))
	var p := _find_patron(name)
	if p.is_empty():
		patrons.append({"name": name, "type": kind, "helped": 1, "visits": 1})
		var first := _patron_line(name, 1)
		if first != "":
			_post(first)
		return
	p["helped"] = int(p.get("helped", 0)) + 1
	p["visits"] = int(p.get("visits", 0)) + 1
	var line := _patron_line(name, int(p["helped"]))
	if line != "":
		_post(line)
	if int(p["helped"]) >= 2:
		_offer_referral(name, kind)

func _offer_referral(name: String, kind: String) -> void:
	if _offer_count() >= int(_board_cfg().get("max_offered", 3)):
		return
	var tpl: Dictionary = {}
	for row in _board_cfg().get("templates", []):
		if str(row.get("category", "")) == "basic":
			tpl = row
			break
	if tpl.is_empty():
		return
	_post_commission(tpl, {"type": kind, "label": "Neighbor of %s, %s" % [name, an(kind)]})
	_post("%s told a friend about you, and they have a job for you." % name)

func _tick_omens(_dt: float) -> void:
	if not day_running:
		return
	if str(omen.get("state", "")) == "open":
		if game_seconds > float(omen.get("until", game_seconds + 1.0)):
			_finish_omen(false)
		return
	if bool(combat.get("active", false)):
		return
	if game_seconds + 0.001 < omen_next:
		return
	var every := float(_spirit_cfg().get("omen_every_hours", 16)) * 3600.0
	omen_next = game_seconds + every
	if rng.randf() > float(_spirit_cfg().get("omen_chance", 0.45)):
		return
	_roll_omen()

func _pick_omen() -> Dictionary:
	var last := str(omen.get("kind", ""))
	var bag: Array = []
	var fallback: Array = []
	for tpl in _spirit_cfg().get("omens", []):
		for _i in maxi(1, int(tpl.get("weight", 1))):
			fallback.append(tpl)
			if str(tpl.get("kind", "")) != last:
				bag.append(tpl)
	var pool: Array = bag if not bag.is_empty() else fallback
	if pool.is_empty():
		return {}
	return pool[rng.randi() % pool.size()]

func _roll_omen() -> void:
	var tpl := _pick_omen()
	if tpl.is_empty():
		return
	if str(tpl.get("kind", "")) == "invasion" and game_seconds < ward_until:
		_post("A bad spirit tried to get in, but your shop is protected.")
		return
	_open_omen(tpl)

func _open_omen(tpl: Dictionary) -> void:
	omen_seq += 1
	var choices: Array = []
	if tpl.get("choices", []) is Array:
		choices = (tpl.get("choices", []) as Array).duplicate(true)
	omen = {
		"id": "om%d" % omen_seq,
		"kind": str(tpl.get("kind", "")),
		"name": str(tpl.get("name", "Disturbance")),
		"blurb": str(tpl.get("blurb", "")),
		"prompt": str(tpl.get("prompt", "")),
		"choices": choices,
		"gesture": str(tpl.get("gesture", "")),
		"gesture_label": str(tpl.get("gesture_label", "Finish it")),
		"state": "open",
		"picked": false,
		"misses": 0,
		"spilled": false,
		"punished": false,
		"until": game_seconds + float(_spirit_cfg().get("omen_grace_hours", 8)) * 3600.0,
	}
	if str(omen["kind"]) == "invasion":
		_spook_customers()
	elif str(omen["kind"]) == "accident":
		shop_mess = maxi(shop_mess, 2)
	elif str(omen["kind"]) == "shoplift":
		_arm_thief()
	_post(str(omen["blurb"]))

# A save keeps the words a job was written with. Newer ones read better.
func _refresh_words() -> void:
	var by_id := {}
	for tpl in content.get("commission_board", {}).get("templates", []) + _spirit_cfg().get("consultations", []):
		by_id[str(tpl["id"])] = tpl
	for c in commissions:
		var tpl: Dictionary = by_id.get(str(c.get("template", "")), {})
		if tpl.is_empty():
			continue
		c["name"] = str(tpl["name"])
		c["blurb"] = str(tpl["blurb"])
		if not bool(c.get("read_ok", false)):
			c["reading"] = _reading_copy(tpl)
	for tpl in _spirit_cfg().get("omens", []):
		if str(tpl.get("kind", "")) == str(omen.get("kind", "-")):
			for key in ["name", "blurb", "prompt", "choices", "gesture_label"]:
				if tpl.has(key):
					omen[key] = tpl[key].duplicate(true) if tpl[key] is Array else tpl[key]

func force_omen(kind: String) -> String:
	if str(omen.get("state", "")) == "open":
		return "busy"
	if bool(combat.get("active", false)):
		return "fighting"
	for tpl in _spirit_cfg().get("omens", []):
		if str(tpl.get("kind", "")) != kind and str(tpl.get("id", "")) != kind:
			continue
		if str(tpl.get("kind", "")) == "invasion" and game_seconds < ward_until:
			return "warded"
		_open_omen(tpl)
		return str(omen.get("id", ""))
	return "unknown"

func answer_omen(choice_id: String) -> String:
	if str(omen.get("state", "")) != "open":
		return "quiet"
	if str(omen.get("kind", "")) == "invasion":
		return "fight"
	var found: Dictionary = {}
	for choice in omen.get("choices", []):
		if str(choice.get("id", "")) == choice_id:
			found = choice
			break
	if found.is_empty():
		return "unknown"
	if not bool(found.get("correct", false)):
		omen["misses"] = int(omen.get("misses", 0)) + 1
		if str(omen.get("kind", "")) == "accident" and not bool(omen.get("spilled", false)):
			omen["spilled"] = true
			var cost := mini(int(_spirit_cfg().get("accident_cost", 8)), ledger.gold)
			if cost > 0:
				ledger.spend(cost)
			_post("That's not it, and something broke.")
		else:
			_post("That is not it.")
		return "wrong"
	omen["picked"] = true
	if str(omen.get("gesture", "")) == "":
		_finish_omen(true)
	return "ok"

func omen_gesture(gesture: String) -> String:
	if str(omen.get("state", "")) != "open":
		return "quiet"
	if not bool(omen.get("picked", false)):
		return "unread"
	if gesture != str(omen.get("gesture", "")):
		return "slip"
	_finish_omen(true)
	return "ok"

func begin_omen_fight(spirit_id: String) -> String:
	if str(omen.get("state", "")) != "open" or str(omen.get("kind", "")) != "invasion":
		return "quiet"
	if not owned.has(spirit_id):
		return "missing spirit"
	var cfg := _spirit_cfg()
	var res := start_expedition("meadow", [spirit_id], {
		"skirmish": true,
		"force": true,
		"count": 1,
		"hp": int(cfg.get("invasion_hp", 42)),
		"damage": int(cfg.get("invasion_damage", 6)),
		"enemy_name": "Shop shade",
		"omen_id": str(omen.get("id", "")),
		"return_area": "shop",
	})
	if not bool(res.get("ok", false)):
		return str(res.get("error", "no"))
	return "ok"

func dismiss_omen() -> String:
	if str(omen.get("state", "")) == "open":
		return "open"
	omen = {}
	return "ok"

func _finish_omen(ok: bool) -> void:
	if str(omen.get("state", "")) != "open":
		return
	if str(omen.get("kind", "")) == "accident":
		shop_mess = 0
	omen["state"] = "done" if ok else "failed"
	if ok:
		var gold := int(_spirit_cfg().get("omen_gold", 18))
		var rep := int(_spirit_cfg().get("omen_rep", 2))
		if gold > 0:
			ledger.earn(gold)
		reputation = mini(100, reputation + rep)
		_post("The trouble in your shop is over. +%d gold." % gold)
	else:
		var pen := int(_spirit_cfg().get("omen_fail_rep", 1))
		reputation = maxi(0, reputation - pen)
		_post("The trouble in your shop is over, but it cost you some fame.")
	omen_next = game_seconds + float(_spirit_cfg().get("omen_every_hours", 16)) * 3600.0

func _spook_customers() -> void:
	for c in customers:
		if str(c.get("phase", "")) == "leave":
			continue
		c["spooked"] = true
		c["walked_out"] = true
		_release_hold(c)
		c["phase"] = "leave"
		c["dest"] = _exit_of(c)
		c["path"] = []
		c["say"] = "Something is in the shop."
		c["say_t"] = 2.0

func _note_skirmish(won: bool) -> void:
	var cid := str(combat.get("consult_id", ""))
	if cid != "":
		var c := _find_commission(cid)
		if not c.is_empty() and won:
			c["fought"] = true
			_post("You won. Go to the Board to finish the job.")
		elif not won:
			_post("You lost this time. You can try again.")
	var oid := str(combat.get("omen_id", ""))
	if oid == "" or str(omen.get("id", "")) != oid:
		return
	if won:
		_finish_omen(true)
		return
	if not bool(omen.get("punished", false)):
		omen["punished"] = true
		reputation = maxi(0, reputation - int(_spirit_cfg().get("omen_fail_rep", 1)))
	_post("The spirit is still in the shop.")

# --- combat ----------------------------------------------------------------

func start_expedition(region_id: String, party_ids: Array, tuning: Dictionary = {}) -> Dictionary:
	if bool(combat.get("active", false)):
		return {"ok": false, "error": "already fighting"}
	var back_area := view_area
	var back_pos := player_pos
	if not regions_state.has(region_id):
		return {"ok": false, "error": "unknown region"}
	if not bool(regions_state[region_id]["unlocked"]) and not bool(tuning.get("force", false)):
		return {"ok": false, "error": "region locked"}
	if party_ids.is_empty():
		return {"ok": false, "error": "choose a spirit"}
	for sid in party_ids:
		if not owned.has(str(sid)):
			return {"ok": false, "error": "spirit not owned"}
	var reg: Dictionary = content["regions"][region_id]
	for sid in party_ids:
		var w := get_worker_by_spirit(str(sid))
		if w.is_empty():
			continue
		w["suspended"] = true
		w["saved_job"] = str(w["job"])
		_release_worker(w)
	var party: Array = []
	for sid in party_ids:
		var defn: Dictionary = spirits[str(sid)]
		var top_hp := int(round(float(defn["max_health"]) * fighter_factor(str(sid), "health")))
		party.append({
			"spirit_id": str(sid),
			"hp": top_hp,
			"max_hp": top_hp,
			"shield": 0,
			"cds": {},
			"statuses": [],
			"alive": true,
			"revived": false,
			"ashes": 0.0,
		})
	var enemies: Array = []
	var count := int(tuning.get("count", reg["enemy_count"]))
	var hp := int(tuning.get("hp", reg["enemy_hp"]))
	var dmg := int(tuning.get("damage", reg["enemy_damage"]))
	for i in range(count):
		enemies.append({
			"id": "e%d" % i,
			"name": str(reg["guardian"]) if i == 0 else "Wildling",
			"hp": hp,
			"max_hp": hp,
			"shield": 0,
			"damage": dmg,
			"pos": Vector3(-2.0 + float(i) * 2.2, 0, 6.5),
			"cd": 0.8 + float(i) * 0.3,
			"telegraph": 0.0,
			"statuses": [],
			"alive": true,
			"range": 1.8,
		})
	combat = {
		"active": true,
		"region": region_id,
		"party": party,
		"active_index": 0,
		"enemies": enemies,
		"shaman_hp": 100,
		"shaman_max": 100,
		"dodge": 0.0,
		"dodge_cd": 0.0,
		"iframe": 0.0,
		"switch_cd": 0.0,
		"basic_cd": 0.0,
		"result": "",
		"log": [],
		"elapsed": 0.0,
		"summons": [],
		"revealed": false,
		"hitstop": 0.0,
		"skirmish": bool(tuning.get("skirmish", false)),
		"return_area": str(tuning.get("return_area", back_area)),
		"return_pos": back_pos,
		"consult_id": str(tuning.get("consult_id", "")),
		"omen_id": str(tuning.get("omen_id", "")),
	}
	if str(tuning.get("enemy_name", "")) != "" and not enemies.is_empty():
		enemies[0]["name"] = str(tuning["enemy_name"])
	view_area = "expedition"
	player_pos = Vector3(0, 0, -4)
	combat_input = {}
	return {"ok": true, "error": ""}

func set_combat_input(inp: Dictionary) -> void:
	combat_input = inp

func _tick_combat(dt: float) -> void:
	if str(combat.get("result", "")) != "":
		return
	combat["elapsed"] = float(combat["elapsed"]) + dt
	combat["dodge_cd"] = maxf(0.0, float(combat["dodge_cd"]) - dt)
	combat["iframe"] = maxf(0.0, float(combat["iframe"]) - dt)
	combat["switch_cd"] = maxf(0.0, float(combat["switch_cd"]) - dt)
	combat["basic_cd"] = maxf(0.0, float(combat["basic_cd"]) - dt)
	combat["dodge"] = maxf(0.0, float(combat["dodge"]) - dt)
	var move: Vector3 = combat_input.get("move", Vector3.ZERO)
	if move.length() > 0.1:
		player_pos += move.normalized() * 6.2 * dt
		player_pos.x = clampf(player_pos.x, -11, 11)
		player_pos.z = clampf(player_pos.z, -11, 11)
	var aim: Vector3 = combat_input.get("aim", player_pos + Vector3(0, 0, 1))
	if bool(combat_input.get("dodge", false)) and float(combat["dodge_cd"]) <= 0.0:
		combat["dodge"] = 0.38
		combat["iframe"] = 0.38
		combat["dodge_cd"] = 0.85
		var side := Vector3(move.x, 0, move.z)
		if side.length() < 0.1:
			side = Vector3(0, 0, 1)
		player_pos += side.normalized() * 1.4
	if bool(combat_input.get("switch", false)) and float(combat["switch_cd"]) <= 0.0:
		_switch_spirit()
	var user: Variant = _active_fighter()
	if user != null:
		_tick_status_list(user, dt, true)
		if float(user.get("ashes", 0.0)) > 0.0:
			user["ashes"] = float(user["ashes"]) - dt
			if float(user["ashes"]) <= 0.0:
				user["hp"] = 40
				user["alive"] = true
		elif bool(user["alive"]):
			_cooldown_tick(user, dt)
			if bool(combat_input.get("attack", false)) and float(combat["basic_cd"]) <= 0.0:
				var foe: Variant = _nearest_enemy(player_pos, float(spirits[str(user["spirit_id"])]["attack_range"]))
				if foe != null:
					_hit_kind = "strength"
					_hurt_enemy(foe, 8 + int(float(spirits[str(user["spirit_id"])]["bonuses"].get("combat_damage", 0.0)) * 20.0), user)
					_hit_kind = "magic"
					combat["basic_cd"] = 0.45
					combat["hitstop"] = 0.05
			var pressed: Array = combat_input.get("abilities", [false, false, false])
			var moves: Array = spirits[str(user["spirit_id"])]["moves"]
			for i in range(mini(3, moves.size())):
				if i < pressed.size() and bool(pressed[i]):
					_cast_move(user, moves[i], aim)
	for foe in combat["enemies"]:
		if not bool(foe["alive"]):
			continue
		_tick_status_list(foe, dt, false)
		if _has_status(foe, "stun"):
			continue
		var dest: Vector3 = player_pos
		var delta: Vector3 = dest - foe["pos"]
		delta.y = 0
		if delta.length() > float(foe["range"]):
			foe["pos"] += delta.normalized() * 2.3 * dt
		foe["cd"] = float(foe["cd"]) - dt
		if float(foe["telegraph"]) > 0.0:
			foe["telegraph"] = float(foe["telegraph"]) - dt
			if float(foe["telegraph"]) <= 0.0 and foe["pos"].distance_to(player_pos) < float(foe["range"]) + 0.6:
				_hurt_party(foe)
		elif float(foe["cd"]) <= 0.0 and foe["pos"].distance_to(player_pos) <= float(foe["range"]) + 0.2:
			if not _has_status(foe, "silence"):
				foe["telegraph"] = 0.55
				foe["cd"] = 1.7
	for s in combat["summons"]:
		s["t"] = float(s["t"]) - dt
		s["swing"] = float(s.get("swing", 0.0)) - dt
		if float(s["t"]) > 0.0 and float(s["swing"]) <= 0.0:
			var foe2: Variant = _nearest_enemy(player_pos, 20.0)
			if foe2 != null:
				_hurt_enemy(foe2, int(s["damage"]), null)
			s["swing"] = 1.6
	for i in range(combat["summons"].size() - 1, -1, -1):
		if float(combat["summons"][i]["t"]) <= 0.0 or int(combat["summons"][i]["hp"]) <= 0:
			combat["summons"].remove_at(i)
	var living_enemies := 0
	for foe in combat["enemies"]:
		if bool(foe["alive"]):
			living_enemies += 1
	var living_party := 0
	for member in combat["party"]:
		if bool(member["alive"]):
			living_party += 1
	if living_enemies == 0:
		_victory()
	elif living_party == 0:
		_defeat()

func _active_fighter():
	var party: Array = combat["party"]
	var idx := int(combat["active_index"])
	if idx < 0 or idx >= party.size():
		return null
	return party[idx]

func _switch_spirit() -> void:
	var party: Array = combat["party"]
	if party.size() <= 1:
		return
	for n in range(1, party.size() + 1):
		var idx := (int(combat["active_index"]) + n) % party.size()
		if bool(party[idx]["alive"]):
			combat["active_index"] = idx
			combat["switch_cd"] = 0.55
			combat["iframe"] = 0.28
			return

func _cast_move(user: Dictionary, move: Dictionary, _aim: Vector3) -> void:
	if float(user.get("ashes", 0.0)) > 0.0 or not bool(user["alive"]):
		return
	var cd := float(user["cds"].get(str(move["id"]), 0.0))
	if cd > 0.0:
		return
	user["cds"][str(move["id"])] = float(move["cooldown"])
	var reach := float(move.get("range", 3.0))
	var foe = null if reach <= 0.1 else _nearest_enemy(player_pos, reach if reach > 0.1 else 3.0)
	_apply_effects(move.get("effects", []), user, foe)
	_apply_hooks(user, "cast", foe)
	combat["log"].append(str(move["name"]))
	if combat["log"].size() > 8:
		combat["log"].pop_front()

func _apply_effects(effects: Array, user: Dictionary, foe) -> void:
	for effect in effects:
		_apply_one(effect, user, foe)

func _apply_one(effect: Dictionary, user: Dictionary, foe) -> void:
	var op := str(effect.get("op", ""))
	match op:
		"damage":
			if foe != null:
				_hurt_enemy(foe, int(effect["amount"]), user)
		"damage_aoe":
			for enemy in combat["enemies"]:
				if bool(enemy["alive"]):
					_hurt_enemy(enemy, int(effect["amount"]), user)
		"damage_if":
			if foe != null and _stack_of(foe, str(effect["status"])) > 0:
				_hurt_enemy(foe, int(effect["amount"]), user)
		"damage_if_shield":
			if foe != null and int(foe.get("shield", 0)) > 0:
				_hurt_enemy(foe, int(effect["amount"]), user)
		"damage_if_self_below":
			if foe != null and int(user["hp"]) <= int(effect["health"]):
				_hurt_enemy(foe, int(effect["amount"]), user)
		"damage_if_unhurt":
			if foe != null and float(combat["elapsed"]) < 2.5:
				_hurt_enemy(foe, int(effect["amount"]), user)
		"damage_per_stack":
			if foe != null:
				var stacks := _stack_of(foe if str(effect["status"]) != "rage" and str(effect["status"]) != "pride" and str(effect["status"]) != "tide" else user, str(effect["status"]))
				if str(effect["status"]) in ["rage", "pride", "harmony", "tide", "reserve", "storm"]:
					stacks = _stack_of(user, str(effect["status"]))
				_hurt_enemy(foe, int(effect["amount"]) * stacks, user)
				if bool(effect.get("consume", false)):
					_clear_status(user, str(effect["status"]))
		"damage_per_negative":
			if foe != null:
				_hurt_enemy(foe, int(effect["amount"]) * _negative_count(foe), user)
		"aoe_if_stack":
			for enemy in combat["enemies"]:
				if bool(enemy["alive"]) and _stack_of(enemy, str(effect["status"])) >= int(effect["need"]):
					_hurt_enemy(enemy, int(effect["amount"]), user)
		"apply":
			var host = user if str(effect["status"]) in ["regen", "bewitched", "storm_guard", "umbrella", "counter", "night_form_flag", "overheal_shield", "endurance", "shield_to_heal"] else foe
			if str(effect["status"]) in ["foxfire", "omen", "quarry", "venom", "chill", "burn", "petrify", "bewitched", "contaminated", "web", "gambit", "promise", "watch_trap", "bargain", "hunger", "restrict", "webbed"]:
				host = foe
			if host != null:
				_add_status(host, str(effect["status"]), float(effect.get("duration", 3.0)), int(effect.get("stacks", 1)), 0)
		"stack":
			var host2 = user
			if str(effect["status"]) in ["omen", "petrify", "chill", "cut", "grudge", "contaminated"]:
				host2 = foe if foe != null else user
			if host2 != null:
				_add_status(host2, str(effect["status"]), 12.0, int(effect["stacks"]), 0)
				if _stack_of(host2, str(effect["status"])) >= int(effect["max"]):
					if bool(effect.get("consume", false)):
						_clear_status(host2, str(effect["status"]))
					if effect.has("at_max"):
						_apply_one(effect["at_max"], user, host2 if host2 != user else foe)
		"shield":
			user["shield"] = int(user.get("shield", 0)) + int(effect["amount"])
			_apply_hooks(user, "shield", foe)
		"shield_per_stack":
			var stacks2 := _stack_of(user, str(effect["status"]))
			user["shield"] = int(user.get("shield", 0)) + int(effect["amount"]) * stacks2
			if bool(effect.get("consume", false)):
				_clear_status(user, str(effect["status"]))
		"shield_if_revived":
			if bool(user.get("revived", false)):
				user["shield"] = int(user.get("shield", 0)) + int(effect["amount"])
		"heal":
			_heal_unit(user, int(effect["amount"]))
		"heal_if_stack":
			if _stack_of(user, str(effect["status"])) >= int(effect["need"]):
				_heal_unit(user, int(effect["amount"]))
		"heal_if_revived":
			if bool(user.get("revived", false)):
				_heal_unit(user, int(effect["amount"]))
		"stun":
			if foe != null:
				_add_status(foe, "stun", float(effect["duration"]), 1, 0)
		"stun_if_stack":
			var who = user if str(effect["status"]) in ["pride", "rage"] else foe
			var stacks3 := _stack_of(who if who != null else user, str(effect["status"]))
			if foe != null and stacks3 >= int(effect["need"]):
				_add_status(foe, "stun", float(effect["duration"]), 1, 0)
		"thorns":
			_add_status(user, "thorns", float(effect["duration"]), int(effect["amount"]), 0)
		"dot":
			if foe != null:
				_add_status(foe, str(effect["status"]), float(effect["duration"]), 1, int(effect["dps"]))
		"weaken":
			if foe != null:
				_add_status(foe, "weaken", float(effect["duration"]), int(effect["amount"]), 0)
		"self_damage":
			user["hp"] = int(user["hp"]) - int(effect["amount"])
			if int(user["hp"]) <= 0:
				_down_spirit(user)
		"shield_steal":
			if foe != null:
				var take := mini(int(effect["amount"]), int(foe.get("shield", 0)))
				foe["shield"] = int(foe.get("shield", 0)) - take
				user["shield"] = int(user.get("shield", 0)) + take
		"buff":
			_add_status(user, "buff_" + str(effect["stat"]), float(effect["duration"]), int(effect["amount"]), 0)
		"summon":
			if combat["summons"].size() < 3:
				combat["summons"].append({"name": str(effect["name"]), "hp": int(effect["hp"]), "damage": int(effect["damage"]), "t": float(effect["duration"]), "swing": 0.4})
			else:
				for enemy in combat["enemies"]:
					if bool(enemy["alive"]):
						_hurt_enemy(enemy, int(effect["damage"]), user)
		"aura":
			combat["aura_" + str(effect["stat"])] = int(effect["amount"])
		"cleanse":
			_clear_one_negative(user)
		"silence":
			if foe != null:
				_add_status(foe, "silence", float(effect["duration"]), 1, 0)
		"reveal":
			combat["revealed"] = true
		"revive":
			pass
		"copy_fallen":
			var fallen := false
			for member in combat["party"]:
				if not bool(member["alive"]):
					fallen = true
			if fallen and foe != null:
				_hurt_enemy(foe, 20, user)
		"spread_negative":
			if foe != null and combat["enemies"].size() > 1:
				for enemy in combat["enemies"]:
					if enemy != foe and bool(enemy["alive"]):
						_add_status(enemy, "contaminated", 8.0, 1, 0)
						break
		"pierce_if_idle":
			if foe != null:
				_hurt_enemy(foe, int(effect["amount"]), user)
		"pride_on_counter":
			if _has_status(user, "counter"):
				_add_status(user, "pride", 999.0, 1, 0)
				if foe != null:
					_hurt_enemy(foe, int(effect["amount"]), user)
		_:
			if op != "" and not effect_ops().has(op):
				if not unknown_ops.has(op):
					unknown_ops.append(op)

func _hurt_enemy(foe: Dictionary, amount: int, user) -> void:
	if not bool(foe.get("alive", false)):
		return
	var dmg := amount
	if user != null:
		dmg += _stack_of(user, "buff_damage")
		dmg = int(round(float(dmg) * (1.0 + float(spirits[str(user["spirit_id"])]["bonuses"].get("combat_damage", 0.0)) + (0.15 if perks.has("perk:strong") else 0.0))))
		# Basic attacks and abilities both train Strength. Magic is not its own skill.
		dmg = int(round(float(dmg) * fighter_factor(str(user["spirit_id"]), "strength")))
		_train_fighter(str(user["spirit_id"]), "strength", SKILL_XP_HIT)
	var shield := int(foe.get("shield", 0))
	if shield > 0:
		var used := mini(shield, dmg)
		foe["shield"] = shield - used
		dmg -= used
	foe["hp"] = int(foe["hp"]) - dmg
	var away: Vector3 = foe["pos"] - player_pos
	if away.length() > 0.1:
		foe["pos"] += away.normalized() * 0.85
	if user != null:
		_apply_hooks(user, "deal_damage", foe)
	if int(foe["hp"]) <= 0:
		foe["alive"] = false
		foe["hp"] = 0

func _hurt_party(foe: Dictionary) -> void:
	var user: Variant = _active_fighter()
	if user == null or not bool(user["alive"]):
		return
	if float(combat["iframe"]) > 0.0 or float(combat["dodge"]) > 0.0:
		return
	if _has_status(user, "counter"):
		_clear_status(user, "counter")
		_add_status(user, "pride", 999.0, 1, 0)
		_hurt_enemy(foe, 8, user)
		return
	var dmg := int(foe["damage"])
	if perks.has("perk:tough"):
		dmg = maxi(1, roundi(float(dmg) * 0.85))
	dmg = maxi(1, dmg - _stack_of(foe, "weaken"))
	dmg = maxi(1, dmg - _stack_of(user, "buff_guard"))
	var shield := int(user.get("shield", 0))
	if shield > 0:
		var used := mini(shield, dmg)
		user["shield"] = shield - used
		dmg -= used
		if int(user["shield"]) == 0 and _has_status(user, "storm_guard"):
			_add_status(user, "storm", 6.0, 3, 0)
			_add_status(foe, "weaken", 4.0, 10, 0)
		if int(user["shield"]) == 0 and _has_status(user, "umbrella"):
			user["shield"] = int(user.get("shield", 0)) + 15
	if dmg > 0:
		user["hp"] = int(user["hp"]) - dmg
		_train_fighter(str(user["spirit_id"]), "health", dmg * 2)
		_apply_hooks(user, "take_damage", foe)
		var thorns := _stack_of(user, "thorns")
		if thorns > 0:
			_hurt_enemy(foe, thorns, user)
		if _has_status(foe, "watch_trap") or _has_status(foe, "gambit") or _has_status(foe, "promise") or _has_status(foe, "nine_lives") or _has_status(foe, "hunger"):
			_hurt_enemy(foe, 12, user)
	if int(user["hp"]) <= int(user["max_hp"]) * 0.5:
		_apply_hooks(user, "low_health", foe)
	if int(user["hp"]) <= 0:
		_down_spirit(user)

func _down_spirit(user: Dictionary) -> void:
	var defn: Dictionary = spirits[str(user["spirit_id"])]
	for hook in defn["passive"].get("hooks", []):
		if str(hook.get("on", "")) == "would_die" and not bool(user.get("revived", false)):
			user["revived"] = true
			user["hp"] = 1
			user["ashes"] = float(hook["effects"][0].get("delay", 1.2))
			user["alive"] = false
			return
	user["hp"] = 0
	user["alive"] = false
	_switch_spirit()

func _heal_unit(user: Dictionary, amount: int) -> void:
	var reduction := int(combat.get("aura_heal_reduction", 0))
	if _has_status(user, "contaminated"):
		reduction += 10
	var gain := maxi(0, amount - reduction)
	var before := int(user["hp"])
	user["hp"] = mini(int(user["max_hp"]), before + gain)
	var over := gain - (int(user["hp"]) - before)
	if over > 0 and _has_status(user, "overheal_shield"):
		user["shield"] = int(user.get("shield", 0)) + over
	_apply_hooks(user, "heal", null)

func _victory() -> void:
	if bool(combat.get("skirmish", false)):
		combat["result"] = "victory"
		combat["active"] = false
		_note_skirmish(true)
		_restore_party()
		view_area = str(combat.get("return_area", "shop"))
		var back: Variant = combat.get("return_pos", null)
		if back is Vector3:
			player_pos = back
		return
	combat["result"] = "victory"
	combat["active"] = false
	var region := str(combat["region"])
	defeated[region] = true
	var reg: Dictionary = content["regions"][region]
	ledger.earn(int(reg.get("reward_gold", 20)))
	combat["won_gold"] = int(reg.get("reward_gold", 20))
	add_shop_xp(int(reg.get("reward_xp", 20)))
	var order := ["meadow", "forest", "crystal", "ember", "grove"]
	var idx := order.find(region)
	if idx >= 0 and idx + 1 < order.size():
		regions_state[order[idx + 1]]["unlocked"] = true
		combat["opened"] = str(content["regions"][order[idx + 1]]["name"])
		_post("%s is open." % combat["opened"])
	for member in combat["party"]:
		var w := get_worker_by_spirit(str(member["spirit_id"]))
		if w.is_empty():
			continue
		w["combat_xp"] = int(w["combat_xp"]) + 12
	_restore_party()
	view_area = "meadow"
	player_pos = checkpoint["pos"]
	_post("You beat the %s." % reg["guardian"])

func _defeat() -> void:
	if bool(combat.get("skirmish", false)):
		combat["result"] = "defeat"
		combat["active"] = false
		_note_skirmish(false)
		_restore_party()
		view_area = str(combat.get("return_area", "shop"))
		var back: Variant = combat.get("return_pos", null)
		if back is Vector3:
			player_pos = back
		return
	combat["result"] = "defeat"
	combat["active"] = false
	_restore_party()
	view_area = str(checkpoint["area"])
	player_pos = checkpoint["pos"]
	_post("You woke up safe at home. Your shop is fine.")

func _restore_party() -> void:
	for member in combat.get("party", []):
		var w := get_worker_by_spirit(str(member["spirit_id"]))
		if w.is_empty():
			continue
		w["suspended"] = false
		if str(w.get("saved_job", "")) != "":
			w["job"] = str(w["saved_job"])
		w["phase"] = "idle"
		w["error"] = ""

func activate_checkpoint(area: String, pos: Vector3) -> void:
	checkpoint = {"area": area, "pos": pos, "floor": 0}

func _apply_hooks(user: Dictionary, event: String, foe) -> void:
	if user == null or not spirits.has(str(user.get("spirit_id", ""))):
		return
	for hook in spirits[str(user["spirit_id"])]["passive"].get("hooks", []):
		if str(hook.get("on", "")) != event:
			continue
		_apply_effects(hook.get("effects", []), user, foe)

func _add_status(host: Dictionary, id: String, duration: float, stacks: int, dps: int) -> void:
	if host == null:
		return
	for s in host["statuses"]:
		if str(s["id"]) == id:
			s["t"] = maxf(float(s["t"]), duration)
			s["stacks"] = int(s["stacks"]) + maxi(1, stacks)
			if dps > 0:
				s["dps"] = dps
			return
	host["statuses"].append({"id": id, "t": duration, "stacks": maxi(1, stacks), "dps": dps})

func _tick_status_list(host: Dictionary, dt: float, friendly: bool) -> void:
	for i in range(host["statuses"].size() - 1, -1, -1):
		var s: Dictionary = host["statuses"][i]
		s["t"] = float(s["t"]) - dt
		if int(s.get("dps", 0)) > 0 and not friendly:
			host["hp"] = int(host["hp"]) - int(float(s["dps"]) * dt)
			if int(host["hp"]) <= 0:
				host["alive"] = false
				host["hp"] = 0
		if str(s["id"]) == "regen" and friendly:
			_heal_unit(host, int(float(s.get("stacks", 1)) * dt))
		if float(s["t"]) <= 0.0:
			host["statuses"].remove_at(i)

func _cooldown_tick(user: Dictionary, dt: float) -> void:
	for key in user["cds"].keys():
		user["cds"][key] = maxf(0.0, float(user["cds"][key]) - dt)

func _has_status(host: Dictionary, id: String) -> bool:
	return _stack_of(host, id) > 0

func _stack_of(host: Dictionary, id: String) -> int:
	if host == null:
		return 0
	for s in host.get("statuses", []):
		if str(s["id"]) == id or str(s["id"]) == "buff_" + id:
			return int(s["stacks"])
	return 0

func _clear_status(host: Dictionary, id: String) -> void:
	if host == null:
		return
	for i in range(host["statuses"].size() - 1, -1, -1):
		if str(host["statuses"][i]["id"]) == id:
			host["statuses"].remove_at(i)

func _clear_one_negative(host: Dictionary) -> void:
	for i in range(host["statuses"].size()):
		var id := str(host["statuses"][i]["id"])
		if id in ["venom", "burn", "chill", "weaken", "contaminated"]:
			host["statuses"].remove_at(i)
			return

func _negative_count(host: Dictionary) -> int:
	var n := 0
	for s in host.get("statuses", []):
		var id := str(s["id"])
		if id in ["venom", "burn", "chill", "weaken", "contaminated", "petrify", "stun"]:
			n += int(s["stacks"])
			if id == "contaminated":
				n += int(s["stacks"])
	return n

func _nearest_enemy(from: Vector3, reach: float):
	var best = null
	var best_d := reach
	if reach <= 0.1:
		best_d = 3.0
	for foe in combat.get("enemies", []):
		if not bool(foe["alive"]):
			continue
		var d := from.distance_to(foe["pos"])
		if d <= best_d:
			best_d = d
			best = foe
	return best

# --- progression, grants, alerts ------------------------------------------

func add_shop_xp(amount: int) -> void:
	if amount <= 0:
		return
	shop_xp += amount
	var guard := 0
	while shop_xp >= _xp_need() and owned.size() < spirits.size() and guard < 30:
		shop_xp -= _xp_need()
		shop_level += 1
		grants_pending += 1
		guard += 1
		_post("The shop reached level %d. Pick a new spirit." % shop_level)
		_post_unlocks(shop_level)

func _xp_need() -> int:
	var past := shop_level - 1
	return 30 + past * 18 + past * past * 3

func choose_spirit(spirit_id: String) -> String:
	if not spirits.has(spirit_id):
		return "unknown"
	if owned.has(spirit_id):
		return "already owned"
	if grants_pending <= 0:
		return "no grant"
	owned.append(spirit_id)
	grants_pending -= 1
	var second := owned.size() == 2
	var w: Dictionary = _add_worker(spirit_id, "shop", Vector3(-2.2, 0, 0.4) if second else shop_gate + Vector3(0, 0, -1.6))
	var name := str(spirits[spirit_id]["name"])
	if second:
		w["job"] = "restock"
		w["role"] = "restock"
		w["label"] = "restocking"
		var prios: Array = w["priorities"]
		prios.erase("restock")
		prios.push_front("restock")
		w["priorities"] = prios
		_post("%s joined. They carry boxes to the shelves." % name)
	else:
		_post("%s joined and helps at the counter. Change their job in Spirits." % name)
	return "ok"

func raise_level() -> int:
	shop_level += 1
	if owned.size() < spirits.size():
		grants_pending += 1
		_post("The shop reached level %d. Choose a spirit to join you." % shop_level)
	else:
		_post("The shop reached level %d." % shop_level)
	_post_unlocks(shop_level)
	return shop_level

func grant(loc: String, item: String, qty: int) -> void:
	ledger.set_capacity(loc, -1)
	ledger.add(loc, item, qty)
	stats["granted"][item] = int(stats["granted"].get(item, 0)) + qty

func _research_gap(node: Dictionary) -> String:
	var bits: Array = []
	if ledger.gold < int(node.get("gold", 0)):
		bits.append("%d gold" % int(node["gold"]))
	for item in node.get("cost", {}).keys():
		if _count_base(str(item)) < int(node["cost"][item]):
			var name := str(item)
			if content["items"].has(str(item)):
				name = str(content["items"][str(item)]["name"])
			bits.append(name)
	if bits.is_empty():
		return "You need to finish another study first."
	return "Research needs more %s." % ", ".join(bits)

func _refresh_problems() -> void:
	var rows: Array = planner_problems.duplicate()
	if research_pause != "":
		rows.append(research_pause)
	for w in workers:
		if str(w["error"]) != "" and str(w["phase"]) == "stuck":
			var line := "%s: %s" % [w["name"], w["error"]]
			if not rows.has(line):
				rows.append(line)
	for piece in pieces:
		if piece.has("station"):
			var paused := str(piece["station"].get("paused", ""))
			if paused in ["storage full", "needs a spirit"] or paused.begins_with("Missing"):
				var line2 := "%s: %s" % [piece["name"], paused]
				if not rows.has(line2):
					rows.append(line2)
	var reg := _first_kind("register")
	var door := get_piece(portal_id)
	if not reg.is_empty():
		var nav := nav_for("shop")
		var path: Dictionary = nav.find_path(street_inside, reg["pos"], 0, int(reg["floor"]))
		if not bool(path.get("ok", false)):
			var line3 := "Customers can't get from the front door to the register. Move something out of the way."
			if not rows.has(line3):
				rows.append(line3)
	if rows.size() > 12:
		rows = rows.slice(rows.size() - 12, rows.size())
	problems = rows

func _note_once(text: String) -> void:
	if not problems.has(text):
		problems.append(text)

func _post(text: String) -> void:
	messages.append(text)
	if messages.size() > 10:
		messages.pop_front()

# --- inventory helpers -----------------------------------------------------

func _count_base(item: String) -> int:
	var n := 0
	for loc in ledger.locations.keys():
		for stack in ledger.locations[loc].keys():
			if _base(str(stack)) == item:
				n += int(ledger.locations[loc][stack])
	return n

func _count_at(loc: String, item: String) -> int:
	if not ledger.locations.has(loc):
		return 0
	var n := 0
	for stack in ledger.locations[loc].keys():
		if _base(str(stack)) == item or str(stack) == item:
			n += int(ledger.locations[loc][stack])
	return n

func _take_base(src: String, dst: String, item: String, qty: int) -> int:
	if not ledger.locations.has(src):
		return 0
	var left := qty
	var moved := 0
	var keys: Array = ledger.locations[src].keys()
	for stack in keys:
		if left <= 0:
			break
		if _base(str(stack)) != item and str(stack) != item:
			continue
		var have := int(ledger.locations[src][stack])
		var take := mini(have, left)
		if dst == "":
			if ledger.remove(src, str(stack), take):
				moved += take
				left -= take
		else:
			var got := ledger.transfer(src, dst, str(stack), take)
			moved += got
			left -= got
	return moved

func _consume_base(item: String, qty: int) -> int:
	var left := qty
	for piece in pieces:
		if left <= 0:
			break
		if not piece.has("storage"):
			continue
		var got := _take_base("loc:" + str(piece["id"]), "", item, left)
		left -= got
	if left > 0:
		left -= _take_base("overflow", "", item, left)
	return qty - left

func _storage_with(item: String) -> Dictionary:
	for piece in pieces:
		if piece.has("storage") and _count_at("loc:" + str(piece["id"]), item) > 0:
			return piece
	if _count_at("overflow", item) > 0:
		return {"id": "overflow", "area": "meadow", "pos": meadow_gate, "floor": 0, "storage": true}
	return {}

func _best_storage(area: String, item: String, qty: int) -> Dictionary:
	for piece in pieces:
		if str(piece["area"]) != area or not piece.has("storage"):
			continue
		if ledger.free_space("loc:" + str(piece["id"])) >= qty:
			return piece
	return {}

func _any_storage(item: String, qty: int) -> Dictionary:
	for piece in pieces:
		if piece.has("storage") and ledger.free_space("loc:" + str(piece["id"])) >= qty:
			return piece
	return {}

func _nearest_storage_id(piece: Dictionary) -> String:
	var dest := _best_storage(str(piece["area"]), "wood", 1)
	if dest.is_empty():
		dest = _any_storage("wood", 1)
	if dest.is_empty():
		return "overflow"
	return str(dest["id"])

func _first_missing(piece: Dictionary, recipe: Dictionary) -> String:
	for item in recipe["in"].keys():
		if _count_at("in:" + str(piece["id"]), str(item)) < int(recipe["in"][item]):
			return str(item)
	return ""

func _missing_text(recipe: Dictionary) -> String:
	var bits: Array = []
	for item in recipe["in"].keys():
		if _count_base(str(item)) < int(recipe["in"][item]):
			var name := str(item)
			if content["items"].has(item):
				name = str(content["items"][item]["name"])
			bits.append(name)
	if bits.is_empty():
		return "waiting for ingredients"
	return "Missing " + ", ".join(bits)

func _first_kind(kind: String) -> Dictionary:
	for piece in pieces:
		if str(piece["kind"]) == kind:
			return piece
	return {}

func _base(item: String) -> String:
	if item.find("|") == -1:
		return item
	return item.split("|")[0]

func _quality(item: String) -> String:
	if item.find("|") == -1:
		return "common"
	return item.split("|")[1]

func _v3_to(v: Vector3) -> Dictionary:
	return {"x": v.x, "y": v.y, "z": v.z}

func _v3(d) -> Vector3:
	if d is Vector3:
		return d
	return Vector3(float(d.get("x", 0.0)), float(d.get("y", 0.0)), float(d.get("z", 0.0)))

# --- save / load -----------------------------------------------------------

func to_dict() -> Dictionary:
	_land_all_air()
	return {
		"version": SAVE_VERSION,
		"ledger": ledger.to_dict(),
		"pieces": _pack_pieces(),
		"sigils": _pack_sigils(),
		"plants": _pack_plants(),
		"kitchen_built": kitchen_built,
		"craft_built": craft_built,
		"seeds": seeds.duplicate(),
		"workers": _pack_workers(),
		"goals": goals.duplicate(true),
		"rules": rules.duplicate(true),
		"contracts": contracts.duplicate(true),
		"commissions": commissions.duplicate(true),
		"commission_next": commission_next,
		"commission_seq": commission_seq,
		"patrons": patrons.duplicate(true),
		"consult_next": consult_next,
		"omen": omen.duplicate(true),
		"omen_next": omen_next,
		"omen_seq": omen_seq,
		"company_next": company_next,
		"event_next": event_next,
		"event_seq": event_seq,
		"company_request": company_request.duplicate(true),
		"ward_until": ward_until,
		"templates": templates.duplicate(true),
		"research_queue": research_queue.duplicate(),
		"research_done": research_done.duplicate(),
		"research_active": research_active.duplicate(true),
		"unlocked": unlocked.duplicate(),
		"owned": owned.duplicate(),
		"grants_pending": grants_pending,
		"shop_level": shop_level,
		"shop_xp": shop_xp,
		"reputation": reputation,
		"hours": hours.duplicate(),
		"day_running": day_running,
		"light_on": light_on,
		"day_number": day_number,
		"corrupt_plan": corrupt_plan.duplicate(),
		"corrupt_next_i": corrupt_next_i,
		"day_earned": day_earned,
		"day_spent": day_spent,
		"day_walkouts": day_walkouts,
		"day_sold_out": day_sold_out.duplicate(),
		"ever_stocked": ever_stocked.duplicate(),
		"day_low": day_low.duplicate(),
		"shop_mood": shop_mood,
		"shop_mess": shop_mess,
		"shop_favor": shop_favor,
		"gold_earned": gold_earned,
		"gold_spent": gold_spent,
		"carried_box": carried_box,
		"deliveries": _pack_deliveries(),
		"day_reports": day_reports.duplicate(true),
		"price_overrides": price_overrides.duplicate(),
		"markups": markups.duplicate(),
		"perks": perks.duplicate(),
		"view_area": view_area,
		"player_pos": _v3_to(player_pos),
		"player_floor": player_floor,
		"camera_mode": camera_mode,
		"game_seconds": game_seconds,
		"sim_time": sim_time,
		"checkpoint": {"area": checkpoint["area"], "floor": checkpoint["floor"], "pos": _v3_to(checkpoint["pos"])},
		"bounds": _pack_bounds(),
		"next_id": next_id,
		"portal_id": portal_id,
		"front_door_id": front_door_id,
		"meadow_portal_id": meadow_portal_id,
		"sanctuary_id": sanctuary_id,
		"deposit_id": deposit_id,
		"circle": {
			"center": circle_center,
			"outer": circle_outer.duplicate(),
			"phase": circle_phase,
			"t": circle_t,
			"result": circle_result,
			"job": circle_job,
		},
		"shelf_id": shelf_id,
		"stats": stats.duplicate(true),
		"defeated": defeated.duplicate(),
		"regions_state": regions_state.duplicate(true),
		"extra_recipes": _extra_recipes().duplicate(true),
		"items_extra": _extra_items(),
		"rng": rng.seed,
		"shop_gate": _v3_to(shop_gate),
		"meadow_gate": _v3_to(meadow_gate),
		"spirit_world": spirit_world_id,
		"world_tile": [world_tile.x, world_tile.y],
		"guide": guide.duplicate(true),
	}

func _extra_items() -> Dictionary:
	var extra: Dictionary = {}
	for key in content["items"].keys():
		if str(key).begins_with("product_"):
			extra[key] = content["items"][key]
	return extra

func _pack_deliveries() -> Array:
	var rows: Array = []
	for box in deliveries:
		var row: Dictionary = (box as Dictionary).duplicate(true)
		row["pos"] = _v3_to(box["pos"])
		if box.has("rest"):
			row["rest"] = _v3_to(box["rest"])
		rows.append(row)
	return rows

func _pack_pieces() -> Array:
	var rows: Array = []
	for piece in pieces:
		var row: Dictionary = (piece as Dictionary).duplicate(true)
		row["pos"] = _v3_to(piece["pos"])
		row.erase("holds")
		rows.append(row)
	return rows

func _pack_sigils() -> Array:
	var rows: Array = []
	for sigil in sigils:
		var row: Dictionary = (sigil as Dictionary).duplicate(true)
		row["pos"] = _v3_to(sigil["pos"])
		var nodes: Array = []
		for node in sigil["nodes"]:
			var n: Dictionary = (node as Dictionary).duplicate(true)
			n["pos"] = _v3_to(node["pos"])
			nodes.append(n)
		row["nodes"] = nodes
		rows.append(row)
	return rows

func _pack_plants() -> Array:
	var rows: Array = []
	for plant in plants:
		# Plants of the other worlds are put back from the world list on load,
		# so only the ones somebody has picked from need a place in the save.
		if plant_world(plant) != spirit_world_id and int(plant["amount"]) >= int(plant["max"]):
			continue
		var row: Dictionary = (plant as Dictionary).duplicate(true)
		row["pos"] = _v3_to(plant["pos"])
		rows.append(row)
	return rows

func _pack_workers() -> Array:
	var rows: Array = []
	for w in workers:
		var row: Dictionary = (w as Dictionary).duplicate(true)
		row["pos"] = _v3_to(w["pos"])
		row["dest"] = _v3_to(w["dest"])
		row["last_pos"] = _v3_to(w["last_pos"])
		row["path"] = []
		if row["task"].has("shelf_pos"):
			row["task"]["shelf_pos"] = _v3_to(row["task"]["shelf_pos"])
		if row["task"].has("station_pos"):
			row["task"]["station_pos"] = _v3_to(row["task"]["station_pos"])
		rows.append(row)
	return rows

func _pack_bounds() -> Dictionary:
	var out: Dictionary = {}
	for area in bounds.keys():
		var b: Dictionary = bounds[area]
		var mn: Vector2 = b["min"]
		var mx: Vector2 = b["max"]
		out[area] = {"min": [mn.x, mn.y], "max": [mx.x, mx.y]}
	return out

func save_to(path: String) -> bool:
	return write_save(path, to_dict())

# Only touches what it is handed, so an autosave can run it on another thread.
static func write_save(path: String, data: Dictionary) -> bool:
	var body := JSON.stringify(data)
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(body)
	f.close()
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path + ".bak")
		DirAccess.rename_absolute(path, path + ".bak")
	var err := DirAccess.rename_absolute(tmp, path)
	return err == OK

# The save itself, or the one before it when the phone was switched off in the
# middle of writing.
func load_from(path: String) -> String:
	var result := _load_file(path)
	if result != "ok" and FileAccess.file_exists(path + ".bak"):
		if _load_file(path + ".bak") == "ok":
			return "ok"
	return result

func _load_file(path: String) -> String:
	if not FileAccess.file_exists(path):
		return "missing"
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return "unreadable"
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return "corrupt"
	var version := int(parsed.get("version", 0))
	if version <= 0 or version > SAVE_VERSION:
		return "unsupported version"
	if version < SAVE_VERSION:
		parsed = _migrate(parsed, version)
	_apply_save(parsed)
	return "ok"

func _migrate(data: Dictionary, _from: int) -> Dictionary:
	data["version"] = SAVE_VERSION
	return data

func _apply_save(data: Dictionary) -> void:
	_reset()
	_load_content()
	for key in data.get("items_extra", {}).keys():
		content["items"][str(key)] = data["items_extra"][key]
	content["_extra_recipes"] = data.get("extra_recipes", {})
	ledger.from_dict(data.get("ledger", {}))
	for row in data.get("pieces", []):
		var piece: Dictionary = row.duplicate(true)
		piece["pos"] = _v3(row["pos"])
		# Customers are not saved, so nothing on a shelf is spoken for.
		piece.erase("holds")
		var spec: Dictionary = content["pieces"].get(str(piece.get("kind", "")), {})
		if piece.has("display") and not spec.is_empty():
			for key in ["w", "d", "h"]:
				piece[key] = float(spec[key])
		if piece.has("storage") and spec.has("capacity") and int(spec["capacity"]) > int(piece["storage"].get("capacity", 0)):
			piece["storage"]["capacity"] = int(spec["capacity"])
			ledger.set_capacity("loc:" + str(piece["id"]), int(spec["capacity"]))
		pieces.append(piece)
	for row in data.get("sigils", []):
		var sigil: Dictionary = row.duplicate(true)
		sigil["pos"] = _v3(row["pos"])
		var nodes: Array = []
		for node in row["nodes"]:
			var n: Dictionary = node.duplicate(true)
			n["pos"] = _v3(node["pos"])
			nodes.append(n)
		sigil["nodes"] = nodes
		sigils.append(sigil)
	spirit_world_id = str(data.get("spirit_world", ""))
	if spirit_world_id != "" and spirit_world().is_empty():
		# That world is no longer approved: move the save to one that is.
		spirit_world_id = ""
	var moved_world := false
	if spirit_world_id == "" and not approved_worlds().is_empty():
		spirit_world_id = _pick_spirit_world()
		moved_world = true
	for row in data.get("plants", []):
		var plant: Dictionary = row.duplicate(true)
		plant["pos"] = _v3(row["pos"])
		plant["reserved_by"] = ""
		plants.append(plant)
	if plants.is_empty():
		_seed_plants()
	elif moved_world:
		# An older save gets the generated world's layout, and keeps how much
		# of each plant is left where the same plant still exists.
		var old := {}
		for plant in plants:
			old[str(plant["id"])] = plant
		_seed_plants()
		for plant in plants:
			var was: Dictionary = old.get(str(plant["id"]), {})
			if not was.is_empty():
				plant["amount"] = mini(int(was["amount"]), int(plant["max"]))
				plant["regen_t"] = float(was.get("regen_t", 0.0))
	else:
		_grow_new_plants()
	if not spirit_world().is_empty():
		_seed_far_worlds()
	for row in data.get("workers", []):
		var w: Dictionary = row.duplicate(true)
		w["pos"] = _v3(row["pos"])
		w["dest"] = _v3(row["dest"])
		w["last_pos"] = _v3(row.get("last_pos", row["pos"]))
		w["path"] = []
		if w["task"].has("shelf_pos"):
			w["task"]["shelf_pos"] = _v3(w["task"]["shelf_pos"])
		if w["task"].has("station_pos"):
			w["task"]["station_pos"] = _v3(w["task"]["station_pos"])
		_ensure_skills(w)
		_ensure_company(w)
		workers.append(w)
	# The sawmill's old "keep 12 planks" goals went when building did.
	goals = (data.get("goals", []) as Array).filter(func(g: Dictionary) -> bool: return not bool(g.get("starter", false)))
	rules = data.get("rules", [])
	contracts = data.get("contracts", [])
	var fresh_board := not data.has("commissions")
	commissions = data.get("commissions", [])
	commission_next = float(data.get("commission_next", 0.0))
	commission_seq = int(data.get("commission_seq", 1))
	patrons = data.get("patrons", [])
	omen = data.get("omen", {}) if data.get("omen", {}) is Dictionary else {}
	omen_seq = int(data.get("omen_seq", 1))
	ward_until = float(data.get("ward_until", 0.0))
	_refresh_words()
	_fresh_board = fresh_board
	templates = data.get("templates", [])
	var known: Dictionary = content["research"]
	research_queue = (data.get("research_queue", []) as Array).filter(func(id: Variant) -> bool: return known.has(str(id)))
	research_done = data.get("research_done", [])
	research_active = data.get("research_active", {})
	if not known.has(str(research_active.get("id", ""))):
		research_active = {}
	unlocked = data.get("unlocked", {})
	owned = data.get("owned", [])
	grants_pending = int(data.get("grants_pending", 0))
	shop_level = int(data.get("shop_level", 1))
	shop_xp = int(data.get("shop_xp", 0))
	reputation = int(data.get("reputation", 0))
	hours = data.get("hours", hours)
	day_running = bool(data.get("day_running", false))
	light_on = bool(data.get("light_on", false))
	day_number = int(data.get("day_number", 0))
	corrupt_plan = []
	corrupt_next_i = 0
	if data.has("corrupt_plan"):
		var saved_plan: Array = data["corrupt_plan"]
		corrupt_plan = saved_plan.duplicate()
		corrupt_next_i = int(data.get("corrupt_next_i", 0))
	day_earned = int(data.get("day_earned", 0))
	day_spent = int(data.get("day_spent", 0))
	day_walkouts = int(data.get("day_walkouts", 0))
	day_sold_out = (data.get("day_sold_out", []) as Array).duplicate()
	ever_stocked = (data.get("ever_stocked", []) as Array).duplicate()
	for piece in pieces:
		if piece.has("display"):
			for board in piece["display"].get("boards", []):
				if int(board.get("qty", 0)) > 0:
					_mark_stocked(str(board.get("item", "")))
	day_low = (data.get("day_low", []) as Array).duplicate()
	shop_mood = int(data.get("shop_mood", 64))
	shop_mess = int(data.get("shop_mess", 0))
	shop_favor = int(data.get("shop_favor", 0))
	gold_earned = int(data.get("gold_earned", 0))
	gold_spent = int(data.get("gold_spent", 0))
	carried_box = str(data.get("carried_box", ""))
	day_reports = data.get("day_reports", [])
	for row in data.get("deliveries", []):
		var box: Dictionary = row.duplicate(true)
		box["pos"] = _v3(row["pos"])
		if row.has("rest"):
			box["rest"] = _v3(row["rest"])
		else:
			var parked: Vector3 = box["pos"]
			var ground := _surface_y(parked.x, parked.z)
			if parked.y < ground:
				parked.y = ground
			box["rest"] = parked
			box["pos"] = parked
		box["vy"] = float(row.get("vy", 0.0))
		box["fall_delay"] = float(row.get("fall_delay", 0.0))
		deliveries.append(box)
		_cap_loaded_box(box)
	var stacked: Array = []
	for box in deliveries:
		if str(box.get("kind", "")) != "stock" and int(box.get("qty", 1)) > 1:
			stacked.append(box)
	for box in stacked:
		_explode_fixture(box)
	price_overrides = data.get("price_overrides", {})
	markups = data.get("markups", {})
	perks = data.get("perks", {})
	# Studies finished before they did anything start working now.
	for id in research_done:
		if content["research"].has(str(id)):
			_learn(content["research"][str(id)])
	_refresh_plant_max()
	view_area = str(data.get("view_area", "shop"))
	var tile: Array = data.get("world_tile", [0, 0])
	world_tile = Vector2i(int(tile[0]), int(tile[1])) if view_area == "meadow" and tile.size() == 2 and not spirit_world().is_empty() else Vector2i.ZERO
	player_pos = _v3(data.get("player_pos", {"x": 0, "y": 0, "z": 0}))
	player_floor = int(data.get("player_floor", 0))
	camera_mode = str(data.get("camera_mode", "third"))
	game_seconds = float(data.get("game_seconds", 0.0))
	sim_time = float(data.get("sim_time", 0.0))
	if corrupt_plan.is_empty() and day_running:
		_plan_corruptions()
		var hnow := hour()
		while corrupt_next_i < corrupt_plan.size() and hnow + 0.001 >= float(corrupt_plan[corrupt_next_i]):
			corrupt_next_i += 1
	if data.has("consult_next"):
		consult_next = float(data["consult_next"])
	else:
		consult_next = game_seconds + float(_spirit_cfg().get("consult_every_hours", 7)) * 3600.0
	if data.has("omen_next"):
		omen_next = float(data["omen_next"])
	else:
		omen_next = game_seconds + float(_spirit_cfg().get("omen_first_hours", 8)) * 3600.0
	company_request = data.get("company_request", {}) if data.get("company_request", {}) is Dictionary else {}
	event_seq = int(data.get("event_seq", 1))
	if data.has("company_next"):
		company_next = float(data["company_next"])
	else:
		company_next = game_seconds + float(_company_cfg().get("request_hours", 10)) * 3600.0
	if data.has("event_next"):
		event_next = float(data["event_next"])
	else:
		event_next = game_seconds + float(_company_cfg().get("event_hours", 9)) * 3600.0
	var cp: Dictionary = data.get("checkpoint", {})
	checkpoint = {"area": str(cp.get("area", "meadow")), "floor": int(cp.get("floor", 0)), "pos": _v3(cp.get("pos", {"x": 0, "y": 0, "z": 0}))}
	for area in data.get("bounds", {}).keys():
		var b: Dictionary = data["bounds"][area]
		bounds[str(area)] = {"min": Vector2(float(b["min"][0]), float(b["min"][1])), "max": Vector2(float(b["max"][0]), float(b["max"][1]))}
	next_id = int(data.get("next_id", 1))
	portal_id = str(data.get("portal_id", ""))
	front_door_id = str(data.get("front_door_id", ""))
	meadow_portal_id = str(data.get("meadow_portal_id", ""))
	sanctuary_id = str(data.get("sanctuary_id", ""))
	deposit_id = str(data.get("deposit_id", ""))
	var raw_circle: Variant = data.get("circle", {})
	if raw_circle is Dictionary and not (raw_circle as Dictionary).is_empty():
		var circ: Dictionary = raw_circle
		circle_center = str(circ.get("center", ""))
		circle_outer = ["", "", "", "", "", "", "", ""]
		var outer: Array = circ.get("outer", [])
		for i in mini(CIRCLE_ROCKS, outer.size()):
			circle_outer[i] = str(outer[i])
		circle_phase = str(circ.get("phase", "idle"))
		circle_t = float(circ.get("t", 0.0))
		circle_result = str(circ.get("result", ""))
		circle_job = str(circ.get("job", ""))
		circle_pop = -2
		circle_pop_t = 0.0
	shelf_id = str(data.get("shelf_id", ""))
	stats = data.get("stats", stats)
	defeated = data.get("defeated", {})
	regions_state = data.get("regions_state", {})
	shop_gate = _v3(data.get("shop_gate", {"x": 0, "y": 0, "z": 4}))
	meadow_gate = _v3(data.get("meadow_gate", {"x": 0, "y": 0, "z": 0}))
	rng.seed = int(data.get("rng", 1))
	started = true
	guide = (data.get("guide", {"step": "done"}) as Dictionary).duplicate(true)
	_ensure_doors()
	_ensure_approach()
	_ensure_fireplace()
	_ensure_deposit()
	_ensure_rite_items()
	kitchen_built = bool(data.get("kitchen_built", false))
	seeds.clear()
	var tin: Dictionary = data.get("seeds", {})
	for crop in tin.keys():
		seeds[str(crop)] = int(tin[crop])
	if not kitchen_built and stoves().is_empty():
		_build_kitchen()
	kitchen_built = true
	_ensure_prep()
	_move_counter_boxes()
	craft_built = bool(data.get("craft_built", false))
	if not craft_built and craft_tables().is_empty():
		_build_craft_room()
	craft_built = true
	_ensure_bench()
	_tidy_storefront()
	_rebuild_nav()
	if _fresh_board:
		_seed_commissions()
	_settle_commissions()

func effect_ops() -> PackedStringArray:
	return EFFECT_OPS

func roster_effect_ops() -> Array:
	var found: Dictionary = {}
	for spirit_id in spirits.keys():
		var defn: Dictionary = spirits[spirit_id]
		_collect_ops(defn.get("passive", {}).get("hooks", []), found)
		for move in defn.get("moves", []):
			_collect_ops(move.get("effects", []), found)
	return found.keys()

func _collect_ops(rows: Array, found: Dictionary) -> void:
	for row in rows:
		if typeof(row) != TYPE_DICTIONARY:
			continue
		if row.has("op"):
			found[str(row["op"])] = true
		if row.has("effects"):
			_collect_ops(row["effects"], found)
		if row.has("at_max"):
			_collect_ops([row["at_max"]], found)
		if row.has("hooks"):
			_collect_ops(row["hooks"], found)

func dismiss_combat() -> void:
	if str(combat.get("result", "")) == "":
		return
	combat = {}
	combat_input = {}

func cross_door() -> String:
	if bool(combat.get("active", false)):
		return "in combat"
	if view_area == "shop":
		view_area = "meadow"
		player_pos = meadow_gate + Vector3(0, 0, 2)
	else:
		view_area = "shop"
		player_pos = shop_gate + Vector3(0, 0, -1.6)
	player_floor = 0
	return "ok"

func travel_to(area: String) -> String:
	if bool(combat.get("active", false)):
		return "in combat"
	if area != "shop" and area != "meadow":
		if not regions_state.has(area) or not bool(regions_state[area].get("unlocked", false)):
			return "locked"
	view_area = area
	world_tile = Vector2i.ZERO
	if area == "shop":
		player_pos = Vector3(0, 0, 0)
	elif area == "meadow":
		player_pos = meadow_gate + Vector3(0, 0, 2)
	else:
		player_pos = Vector3(0, 0, 4)
	return "ok"

func toggle_selection(id: String, additive: bool) -> void:
	if not additive:
		selection = [id] if id != "" else []
		return
	if selection.has(id):
		selection.erase(id)
	else:
		selection.append(id)

func spirit_model_status() -> Dictionary:
	var out: Dictionary = {}
	for id in spirits.keys():
		var glb := "res://assets/spirits/%s.glb" % id
		out[id] = "glb" if ResourceLoader.exists(glb) else "procedural"
	return out

func audit() -> Dictionary:
	var report := ledger.audit()
	var node_errors: Array = []
	for sigil in sigils:
		for node in sigil["nodes"]:
			if int(node["amount"]) < 0 or int(node["amount"]) > int(node["max"]):
				node_errors.append(str(node["id"]))
	for plant in plants:
		if int(plant["amount"]) < 0 or int(plant["amount"]) > int(plant["max"]):
			node_errors.append(str(plant["id"]))
	report["nodes"] = node_errors
	report["ok"] = bool(report["ok"]) and node_errors.is_empty()
	return report
