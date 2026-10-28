class_name CameraMath
extends RefCounted

## Pull a camera in along the segment from origin to desired when it hits an AABB.
## Used by both camera modes so walls and machines do not fill the view.

static func pull_in(origin: Vector3, desired: Vector3, boxes: Array) -> Vector3:
	var dir := desired - origin
	var dist := dir.length()
	if dist < 0.05:
		return desired
	dir = dir / dist
	var best := dist
	for box in boxes:
		var hit := _ray_aabb(origin, dir, dist, box)
		if hit >= 0.0 and hit < best:
			best = hit
	var skin := 0.35
	if best < dist:
		return origin + dir * maxf(0.4, best - skin)
	return desired

static func _ray_aabb(origin: Vector3, dir: Vector3, max_dist: float, box: Dictionary) -> float:
	var bmin: Vector3 = box["min"]
	var bmax: Vector3 = box["max"]
	var tmin := 0.0
	var tmax := max_dist
	for axis in range(3):
		var o := origin[axis]
		var d := dir[axis]
		var mn := bmin[axis]
		var mx := bmax[axis]
		if absf(d) < 0.00001:
			if o < mn or o > mx:
				return -1.0
			continue
		var t1 := (mn - o) / d
		var t2 := (mx - o) / d
		if t1 > t2:
			var tmp := t1
			t1 = t2
			t2 = tmp
		tmin = maxf(tmin, t1)
		tmax = minf(tmax, t2)
		if tmax < tmin:
			return -1.0
	if tmin > 0.0 and tmin <= max_dist:
		return tmin
	return -1.0
