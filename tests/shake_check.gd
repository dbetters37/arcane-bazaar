extends SceneTree
# Walks the shaman around and measures how much the camera and the shaman's
# model wobble frame to frame (reversals of motion), the usual cause of a shaky look.
func _init() -> void:
	call_deferred("_go")
func _go() -> void:
	var game = root.get_node("Game")
	game.session.new_game("kitsune")
	var world = load("res://scripts/presentation/world.gd").new()
	root.add_child(world)
	for i in 40:
		await process_frame
	var cams: Array = []
	var looks: Array = []
	var bodies: Array = []
	var models: Array = []
	var yaws: Array = []
	for i in 360:
		var t := i / 60.0
		game.set_stick(Vector2(sin(t * 0.7), -cos(t * 0.7)) * (0.5 if i < 180 else 1.0))
		await process_frame
		cams.append(world.cam.global_position)
		looks.append(-world.cam.global_basis.z)
		bodies.append(world.player.global_position)
		var m: Node3D = world.player.get_node_or_null("model")
		models.append(m.global_position if m else Vector3.ZERO)
		yaws.append(world.player.rotation.y)
	print("SHAKE camera %s" % _wobble(cams))
	print("SHAKE camera aim %s" % _wobble(looks))
	print("SHAKE shaman %s" % _wobble(bodies))
	print("SHAKE shaman model %s" % _wobble(models))
	var yflip := 0
	for i in range(2, yaws.size()):
		var a := wrapf(yaws[i - 1] - yaws[i - 2], -PI, PI)
		var b := wrapf(yaws[i] - yaws[i - 1], -PI, PI)
		if a * b < 0.0 and absf(b) > 0.002:
			yflip += 1
	print("SHAKE turn reversals %d" % yflip)
	quit()

# Frames where the motion reverses direction compared with the frame before,
# and the biggest sudden change in step size.
func _wobble(points: Array) -> String:
	var flips := 0
	var worst := 0.0
	for i in range(2, points.size()):
		var a: Vector3 = points[i - 1] - points[i - 2]
		var b: Vector3 = points[i] - points[i - 1]
		if a.length() > 0.0005 and b.length() > 0.0005 and a.normalized().dot(b.normalized()) < 0.0:
			flips += 1
		worst = maxf(worst, (b - a).length())
	return "reversals %d of %d, biggest jerk %.3f" % [flips, points.size(), worst]
