class_name NavGrid
extends RefCounted

## Coarse grid pathfinder. Cells are 1 meter. Blocked cells are walls.
## Passage pieces leave their center cell open.

const CLEARANCE := 0.2

var blocked: Dictionary = {}
var roads: Dictionary = {}
var stairs: Dictionary = {}

func clear() -> void:
	blocked.clear()
	roads.clear()
	stairs.clear()

func rebuild(pieces: Array) -> void:
	clear()
	for p in pieces:
		_stamp(p)

func _key(x: int, z: int, floor: int) -> String:
	return "%d,%d,%d" % [x, z, floor]

func _stamp(p: Dictionary) -> void:
	var pos: Vector3 = p["pos"]
	var floor := int(p.get("floor", 0))
	var w := float(p.get("w", 1.0))
	var d := float(p.get("d", 1.0))
	var rot := int(p.get("rot", 0)) % 4
	if rot % 2 == 1:
		var tmp := w
		w = d
		d = tmp
	var tight := bool(p.get("tight", false))
	var xs := cells_under(pos.x - w * 0.5, pos.x + w * 0.5, tight)
	var zs := cells_under(pos.z - d * 0.5, pos.z + d * 0.5, tight)
	var x0 := xs.x
	var x1 := xs.y
	var z0 := zs.x
	var z1 := zs.y
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			var key := _key(x, z, floor)
			if bool(p.get("road", false)):
				roads[key] = true
			if bool(p.get("stair", false)):
				stairs[key] = floor
				var above := _key(x, z, floor + 1)
				stairs[above] = floor + 1
			if bool(p.get("blocks", false)):
				blocked[key] = true
	if bool(p.get("passage", false)):
		var cx := int(round(pos.x))
		var cz := int(round(pos.z))
		var span_x := x1 - x0
		var span_z := z1 - z0
		# A thin door still stamps two cells. Leave a one-cell gap through the whole footprint.
		if span_x >= span_z:
			for z in range(z0, z1 + 1):
				blocked.erase(_key(cx, z, floor))
		else:
			for x in range(x0, x1 + 1):
				blocked.erase(_key(x, cz, floor))

# First and last cell a span blocks. Walls and fittings fill every cell they touch
# from its corner. A tight piece, like a shelf, blocks only the cells whose walking
# point is inside it or within CLEARANCE of it, so the aisle beside it stays open.
static func cells_under(lo: float, hi: float, tight: bool) -> Vector2i:
	if not tight:
		return Vector2i(int(floor(lo)), int(ceil(hi)) - 1)
	return Vector2i(int(floor(lo - CLEARANCE)) + 1, int(ceil(hi + CLEARANCE)) - 1)

func block_disc(pos: Vector3, radius: float, floor: int) -> void:
	var x0 := int(floor(pos.x - radius)) + 1
	var x1 := int(ceil(pos.x + radius)) - 1
	var z0 := int(floor(pos.z - radius)) + 1
	var z1 := int(ceil(pos.z + radius)) - 1
	for x in range(x0, x1 + 1):
		for z in range(z0, z1 + 1):
			blocked[_key(x, z, floor)] = true

func is_blocked(x: int, z: int, floor: int) -> bool:
	return blocked.has(_key(x, z, floor))

func road_at(pos: Vector3, floor: int) -> bool:
	return roads.has(_key(int(round(pos.x)), int(round(pos.z)), floor))

func find_path(from: Vector3, to: Vector3, floor_a: int, floor_b: int) -> Dictionary:
	var start := Vector3i(int(round(from.x)), floor_a, int(round(from.z)))
	var goal := Vector3i(int(round(to.x)), floor_b, int(round(to.z)))
	if start == goal:
		return {"ok": true, "path": [to], "blocked": false}
	if is_blocked(goal.x, goal.z, goal.y) and not _near_open(goal):
		return {"ok": false, "path": [], "blocked": true}
	var goal_cell := goal
	if is_blocked(goal.x, goal.z, goal.y):
		var alt := _nearest_open(goal)
		if alt == Vector3i(-999, -999, -999):
			return {"ok": false, "path": [], "blocked": true}
		goal_cell = alt
	var open: Array = [start]
	var came: Dictionary = {}
	var gscore: Dictionary = {_id(start): 0.0}
	var closed: Dictionary = {}
	var guard := 0
	while not open.is_empty() and guard < 2500:
		guard += 1
		var best_i := 0
		var best := 1000000.0
		for i in range(open.size()):
			var cell: Vector3i = open[i]
			var f := float(gscore[_id(cell)]) + _h(cell, goal_cell)
			if f < best:
				best = f
				best_i = i
		var current: Vector3i = open[best_i]
		open.remove_at(best_i)
		if current.x == goal_cell.x and current.y == goal_cell.y and current.z == goal_cell.z:
			var path := _reconstruct(came, current, to)
			return {"ok": true, "path": path, "blocked": false}
		closed[_id(current)] = true
		for nxt in _neighbors(current):
			if closed.has(_id(nxt)):
				continue
			var step := 1.0
			if nxt.y != current.y:
				step = 1.5
			var tentative := float(gscore[_id(current)]) + step
			if not gscore.has(_id(nxt)) or tentative < float(gscore[_id(nxt)]):
				came[_id(nxt)] = current
				gscore[_id(nxt)] = tentative
				if not _contains(open, nxt):
					open.append(nxt)
	return {"ok": false, "path": [], "blocked": true}

func _neighbors(cell: Vector3i) -> Array:
	var out: Array = []
	var dirs := [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]
	for dir in dirs:
		var nxt := Vector3i(cell.x + dir.x, cell.y, cell.z + dir.z)
		if is_blocked(nxt.x, nxt.z, nxt.y):
			continue
		out.append(nxt)
	var key := _key(cell.x, cell.z, cell.y)
	if stairs.has(key):
		for df in [-1, 1]:
			var up := Vector3i(cell.x, cell.y + df, cell.z)
			if stairs.has(_key(up.x, up.z, up.y)) and not is_blocked(up.x, up.z, up.y):
				out.append(up)
	return out

func _nearest_open(goal: Vector3i) -> Vector3i:
	for r in range(1, 5):
		for x in range(goal.x - r, goal.x + r + 1):
			for z in range(goal.z - r, goal.z + r + 1):
				if not is_blocked(x, z, goal.y):
					return Vector3i(x, goal.y, z)
	return Vector3i(-999, -999, -999)

func _near_open(goal: Vector3i) -> bool:
	return _nearest_open(goal) != Vector3i(-999, -999, -999)

func _h(a: Vector3i, b: Vector3i) -> float:
	return abs(a.x - b.x) + abs(a.z - b.z) + abs(a.y - b.y)

func _id(c: Vector3i) -> String:
	return "%d,%d,%d" % [c.x, c.y, c.z]

func _contains(open: Array, cell: Vector3i) -> bool:
	for c in open:
		var v: Vector3i = c
		if v.x == cell.x and v.y == cell.y and v.z == cell.z:
			return true
	return false

func _reconstruct(came: Dictionary, current: Vector3i, goal_pos: Vector3) -> Array:
	var cells: Array = [current]
	var guard := 0
	while came.has(_id(current)) and guard < 400:
		guard += 1
		current = came[_id(current)]
		cells.append(current)
	cells.reverse()
	var path: Array = []
	for c in cells:
		var v: Vector3i = c
		path.append(Vector3(v.x, 0, v.z))
	if not path.is_empty():
		path[path.size() - 1] = Vector3(goal_pos.x, 0, goal_pos.z)
	return path
