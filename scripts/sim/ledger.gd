class_name ItemLedger
extends RefCounted

## Every item mutation goes through add/remove/transfer.
## audit() checks that on-hand counts equal additions minus removals.

var locations: Dictionary = {}
var capacity: Dictionary = {}
var reserved: Dictionary = {}
var added: Dictionary = {}
var removed: Dictionary = {}
var gold: int = 0
var gold_earned: int = 0
var gold_spent: int = 0

func set_capacity(loc: String, cap: int) -> void:
	capacity[loc] = cap
	if not locations.has(loc):
		locations[loc] = {}

func ensure(loc: String) -> void:
	if not locations.has(loc):
		locations[loc] = {}
	if not reserved.has(loc):
		reserved[loc] = 0

func count(loc: String, item: String) -> int:
	ensure(loc)
	return int(locations[loc].get(item, 0))

func total(loc: String) -> int:
	ensure(loc)
	var n := 0
	for k in locations[loc].keys():
		n += int(locations[loc][k])
	return n

func count_item(item: String) -> int:
	var n := 0
	for loc in locations.keys():
		n += int(locations[loc].get(item, 0))
	return n

func free_space(loc: String) -> int:
	ensure(loc)
	if not capacity.has(loc) or int(capacity[loc]) < 0:
		return 1000000
	return int(capacity[loc]) - total(loc) - int(reserved.get(loc, 0))

func add(loc: String, item: String, qty: int) -> int:
	if qty <= 0:
		return 0
	ensure(loc)
	var room := free_space(loc)
	var moved := mini(qty, room)
	if moved <= 0:
		return 0
	locations[loc][item] = int(locations[loc].get(item, 0)) + moved
	added[item] = int(added.get(item, 0)) + moved
	return moved

func remove(loc: String, item: String, qty: int) -> bool:
	if qty <= 0:
		return false
	if count(loc, item) < qty:
		return false
	locations[loc][item] = int(locations[loc][item]) - qty
	if int(locations[loc][item]) == 0:
		locations[loc].erase(item)
	removed[item] = int(removed.get(item, 0)) + qty
	return true

func transfer(src: String, dst: String, item: String, qty: int) -> int:
	# Moving stock is not creation or consumption, so added/removed stay put.
	if qty <= 0 or src == dst:
		return 0
	var have := count(src, item)
	var moved := mini(qty, have)
	moved = mini(moved, free_space(dst))
	if moved <= 0:
		return 0
	ensure(src)
	ensure(dst)
	locations[src][item] = int(locations[src][item]) - moved
	if int(locations[src][item]) == 0:
		locations[src].erase(item)
	locations[dst][item] = int(locations[dst].get(item, 0)) + moved
	return moved

func reserve(loc: String, qty: int) -> bool:
	if qty <= 0:
		return true
	if free_space(loc) < qty:
		return false
	ensure(loc)
	reserved[loc] = int(reserved.get(loc, 0)) + qty
	return true

func release(loc: String, qty: int) -> void:
	if not reserved.has(loc):
		return
	reserved[loc] = maxi(0, int(reserved[loc]) - qty)

func earn(amount: int) -> void:
	if amount <= 0:
		return
	gold += amount
	gold_earned += amount

func spend(amount: int) -> bool:
	if amount < 0:
		return false
	if gold < amount:
		return false
	gold -= amount
	gold_spent += amount
	return true

func audit() -> Dictionary:
	var negatives: Array = []
	var on_hand: Dictionary = {}
	for loc in locations.keys():
		for item in locations[loc].keys():
			var c := int(locations[loc][item])
			if c < 0:
				negatives.append("%s:%s=%s" % [loc, item, c])
			on_hand[item] = int(on_hand.get(item, 0)) + c
	var mismatches: Array = []
	var keys: Dictionary = {}
	for item in added.keys():
		keys[item] = true
	for item in removed.keys():
		keys[item] = true
	for item in on_hand.keys():
		keys[item] = true
	for item in keys.keys():
		var expect := int(added.get(item, 0)) - int(removed.get(item, 0))
		var have := int(on_hand.get(item, 0))
		if expect != have:
			mismatches.append("%s added-removed=%s on_hand=%s" % [item, expect, have])
	return {"ok": negatives.is_empty() and mismatches.is_empty(), "negatives": negatives, "mismatches": mismatches}

func to_dict() -> Dictionary:
	return {
		"locations": locations.duplicate(true),
		"capacity": capacity.duplicate(true),
		"reserved": reserved.duplicate(true),
		"added": added.duplicate(true),
		"removed": removed.duplicate(true),
		"gold": gold,
		"gold_earned": gold_earned,
		"gold_spent": gold_spent,
	}

func from_dict(data: Dictionary) -> void:
	locations = data.get("locations", {})
	capacity = data.get("capacity", {})
	reserved = data.get("reserved", {})
	added = data.get("added", {})
	removed = data.get("removed", {})
	gold = int(data.get("gold", 0))
	gold_earned = int(data.get("gold_earned", 0))
	gold_spent = int(data.get("gold_spent", 0))
