extends SkeletonModifier3D
## Work and carry poses layered on top of a spirit's own clips.
##
## The spirits are foxes, stags, birds, spiders, blobs and robed figures, so no
## clip library covers them. This finds the head, neck and front limbs (arms,
## forelegs, wings or flippers) in whatever rig the spirit has, and bends them
## after the walk or idle clip has posed the skeleton:
##   carry     limbs forward and up holding the box, head raised
##   checkout  a nod for each customer and a paw tapping the counter
##   cook      a paw stirring the pot in circles, head watching it
##   craft     a paw hammering in sharp strokes, head down over the bench
##   research  head bowed over a book, slow page turns, a thoughtful tilt
##   gather    head and paws dipping to the ground
## Rotations are built in the model's own frame (+Z forward, +Y up) and turned
## into each bone's local frame, so the same motion reads right on any rig.

var mode := ""
var body := ""
var head := -1
var neck := -1
var limbs: Array = []
var tips: Array = []
var t := 0.0
var blend := 0.0
var shown_mode := ""

func setup(skel: Skeleton3D) -> void:
	var lower: Array = []
	for b in skel.get_bone_count():
		lower.append(skel.get_bone_name(b).to_lower())
	for word in ["head", "skull", "face", "brow", "canopy"]:
		for b in skel.get_bone_count():
			var name: String = lower[b]
			if head < 0 and name.contains(word) and not name.contains("end") and not name.contains("top"):
				head = b
	for b in skel.get_bone_count():
		if neck < 0 and str(lower[b]).contains("neck"):
			neck = b
	# Snakes, cloths and blobs have no head bone: the highest bone stands in.
	if head < 0:
		var best := -INF
		for b in skel.get_bone_count():
			var y := skel.get_bone_global_rest(b).origin.y
			if y > best:
				best = y
				head = b
	var limb_words := ["arm", "hand", "wing", "flipper", "fore", "shoulder", "claw", "sleeve"]
	var roots: Array = []
	for b in skel.get_bone_count():
		var name: String = lower[b]
		var is_limb := false
		for word in limb_words:
			if name.contains(word):
				is_limb = true
		if not is_limb or name.contains("forehead") or name == "shoulders":
			continue
		var parent := skel.get_bone_parent(b)
		var parent_limb := false
		if parent >= 0:
			for word in limb_words:
				if str(lower[parent]).contains(word) and str(lower[parent]) != "shoulders":
					parent_limb = true
		if not parent_limb:
			roots.append(b)
	limbs = roots.slice(0, 2)
	for root in limbs:
		var tip: int = root
		var going := true
		while going:
			going = false
			for b in skel.get_bone_count():
				if skel.get_bone_parent(b) == tip:
					tip = b
					going = true
					break
		tips.append(tip)
	var joined := " ".join(lower)
	if joined.contains("wing"):
		body = "flier"
	elif joined.contains("arm") or joined.contains("hand") or joined.contains("sleeve"):
		body = "biped"
	elif joined.contains("hind") or joined.contains("torso2") or joined.contains("leg"):
		body = "quadruped"
	else:
		body = "other"

func set_mode(next: String) -> void:
	if next != mode:
		mode = next
		t = 0.0

# The bone a held prop hangs from: a paw or hand when there is one, else the head.
func prop_bone() -> int:
	if not tips.is_empty():
		return int(tips[0])
	return head

func _process_modification() -> void:
	var skel := get_skeleton()
	if skel == null:
		return
	var dt := get_viewport().get_process_delta_time() if is_inside_tree() else 0.016
	t += dt
	var target := 1.0 if mode != "" else 0.0
	blend = move_toward(blend, target, dt * 4.0)
	if mode != "":
		shown_mode = mode
	if blend <= 0.001:
		return
	var a := blend
	match shown_mode:
		"carry":
			_bend(skel, head, Vector3.RIGHT, -0.12 * a)
			if body == "biped" or body == "flier":
				for limb in limbs:
					_bend(skel, int(limb), Vector3.RIGHT, -0.95 * a)
		"checkout":
			var nod := maxf(0.0, sin(t * 2.2)) * 0.28
			_bend(skel, head, Vector3.RIGHT, (0.1 + nod) * a)
			if not limbs.is_empty():
				var tap := absf(sin(t * 6.0)) * 0.25
				_bend(skel, int(limbs[0]), Vector3.RIGHT, (-0.55 - tap) * a)
		"cook":
			_bend(skel, head, Vector3.RIGHT, 0.32 * a)
			if not limbs.is_empty():
				_bend(skel, int(limbs[0]), Vector3.RIGHT, (-0.7 + cos(t * 4.0) * 0.18) * a)
				_bend(skel, int(limbs[0]), Vector3.UP, sin(t * 4.0) * 0.35 * a)
			else:
				_bend(skel, neck, Vector3.UP, sin(t * 4.0) * 0.25 * a)
		"craft":
			# A quick strike down, a slower lift back up.
			var cycle := fmod(t * 1.6, 1.0)
			var lift := 1.0 - cycle / 0.25 if cycle < 0.25 else (cycle - 0.25) / 0.75
			_bend(skel, head, Vector3.RIGHT, 0.3 * a)
			if not limbs.is_empty():
				_bend(skel, int(limbs[0]), Vector3.RIGHT, (-0.35 - lift * 0.95) * a)
			else:
				_bend(skel, neck if neck >= 0 else head, Vector3.RIGHT, (0.45 - lift * 0.5) * a)
		"research":
			_bend(skel, head, Vector3.RIGHT, 0.42 * a)
			_bend(skel, head, Vector3.FORWARD, sin(t * 0.7) * 0.12 * a)
			if not limbs.is_empty():
				var turn := maxf(0.0, sin(t * 0.9)) ** 6
				_bend(skel, int(limbs[0]), Vector3.RIGHT, -0.6 * a)
				_bend(skel, int(limbs[0]), Vector3.UP, turn * 0.7 * a)
		"gather":
			var dip := maxf(0.0, sin(t * 3.0))
			_bend(skel, neck if neck >= 0 else head, Vector3.RIGHT, (0.2 + dip * 0.45) * a)
			for limb in limbs:
				_bend(skel, int(limb), Vector3.RIGHT, (-0.3 - dip * 0.4) * a)

# Turns a bone by angle around an axis given in the model's frame.
func _bend(skel: Skeleton3D, bone: int, axis: Vector3, angle: float) -> void:
	if bone < 0 or absf(angle) < 0.0001:
		return
	var global := skel.get_bone_global_pose(bone)
	var local_axis := (global.basis.inverse() * axis).normalized()
	if local_axis.length() < 0.5:
		return
	var turned := skel.get_bone_pose_rotation(bone) * Quaternion(local_axis, angle)
	skel.set_bone_pose_rotation(bone, turned.normalized())
