class_name GoodsShapes
extends RefCounted
# Little models for the goods that have no sculpted one. Each is put together
# from simple solids into a single mesh, about one unit tall, standing on zero.

static var _cache := {}
static var _paint: StandardMaterial3D

static func model(shape: String, rgb: Array, fit: float) -> Node3D:
	var node := Node3D.new()
	node.name = "fallback"
	var col := Color(float(rgb[0]), float(rgb[1]), float(rgb[2]))
	var key := "%s|%s" % [shape, col.to_html()]
	if not _cache.has(key):
		_cache[key] = _build(shape, col)
	var body := MeshInstance3D.new()
	body.mesh = _cache[key]
	body.material_override = _material()
	body.scale = Vector3.ONE * fit
	node.add_child(body)
	return node

static func _material() -> StandardMaterial3D:
	if _paint == null:
		_paint = StandardMaterial3D.new()
		_paint.vertex_color_use_as_albedo = true
		_paint.vertex_color_is_srgb = true
		_paint.roughness = 0.7
	return _paint

static func _put(st: SurfaceTool, mesh: PrimitiveMesh, col: Color, at: Vector3, turn := Vector3.ZERO, size := Vector3.ONE) -> void:
	var form := Transform3D(Basis.from_euler(turn).scaled_local(size), at)
	var arrays := mesh.get_mesh_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var order: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var flat := form.basis.inverse().transposed()
	for i in order:
		st.set_color(col)
		st.set_normal((flat * normals[i]).normalized())
		st.add_vertex(form * points[i])

static func _box(st: SurfaceTool, size: Vector3, col: Color, at: Vector3, turn := Vector3.ZERO) -> void:
	var m := BoxMesh.new()
	m.size = size
	_put(st, m, col, at, turn)

static func _rod(st: SurfaceTool, low: float, top: float, tall: float, col: Color, at: Vector3, turn := Vector3.ZERO, sides := 12) -> void:
	var m := CylinderMesh.new()
	m.bottom_radius = low
	m.top_radius = top
	m.height = tall
	m.radial_segments = sides
	m.rings = 1
	_put(st, m, col, at, turn)

static func _ball(st: SurfaceTool, r: float, col: Color, at: Vector3, size := Vector3.ONE) -> void:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 12
	m.rings = 6
	_put(st, m, col, at, Vector3.ZERO, size)

static func _ring(st: SurfaceTool, r: float, thick: float, col: Color, at: Vector3, turn := Vector3.ZERO) -> void:
	var m := TorusMesh.new()
	m.inner_radius = r - thick
	m.outer_radius = r + thick
	m.rings = 20
	m.ring_segments = 8
	_put(st, m, col, at, turn)

# A bar bent through part of a circle, standing up and facing the front.
static func _arc(st: SurfaceTool, r: float, thick: Vector2, from: float, to: float, col: Color, at: Vector3, parts := 14) -> void:
	for i in parts:
		var a := lerpf(from, to, (float(i) + 0.5) / float(parts))
		var long := absf(to - from) * r / float(parts) * 1.12
		_box(st, Vector3(thick.x, long, thick.y), col, at + Vector3(cos(a), sin(a), 0) * r, Vector3(0, 0, a))

static func _build(shape: String, col: Color) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dark := col.darkened(0.4)
	var light := col.lightened(0.25)
	match shape:
		"torch":
			_rod(st, 0.055, 0.075, 0.66, col, Vector3(0, 0.33, 0))
			for i in 3:
				_ring(st, 0.085, 0.022, Color(0.76, 0.7, 0.42), Vector3(0, 0.56 + float(i) * 0.05, 0))
			_ball(st, 0.13, Color(0.95, 0.42, 0.1), Vector3(0, 0.8, 0), Vector3(1, 1.25, 1))
			_rod(st, 0.1, 0.0, 0.26, Color(1.0, 0.78, 0.25), Vector3(0, 0.95, 0))
		"horseshoe":
			_arc(st, 0.3, Vector2(0.13, 0.07), -0.85, PI + 0.85, col, Vector3(0, 0.6, 0), 18)
			for a in [-0.75, 0.0, 0.8, PI - 0.8, PI, PI + 0.75]:
				_box(st, Vector3(0.035, 0.05, 0.03), Color(0.2, 0.2, 0.22), Vector3(cos(a) * 0.3, 0.6 + sin(a) * 0.3, 0.035), Vector3(0, 0, a))
			_box(st, Vector3(0.62, 0.09, 0.26), Color(0.42, 0.28, 0.17), Vector3(0, 0.045, 0))
			_box(st, Vector3(0.05, 0.36, 0.05), Color(0.42, 0.28, 0.17), Vector3(0, 0.25, -0.05))
		"basket":
			_rod(st, 0.3, 0.4, 0.4, col, Vector3(0, 0.2, 0), Vector3.ZERO, 16)
			for i in 3:
				_ring(st, 0.33 + float(i) * 0.035, 0.022, dark, Vector3(0, 0.08 + float(i) * 0.14, 0))
			for i in 6:
				var a := TAU * float(i) / 6.0
				_ball(st, 0.125, Color(0.82, 0.18, 0.15) if i % 3 else Color(0.62, 0.74, 0.24), Vector3(cos(a) * 0.23, 0.44, sin(a) * 0.23))
			_ball(st, 0.13, Color(0.86, 0.24, 0.18), Vector3(0, 0.52, 0))
			_arc(st, 0.38, Vector2(0.04, 0.06), 0.0, PI, dark, Vector3(0, 0.4, 0))
		"jar":
			_rod(st, 0.27, 0.29, 0.52, col, Vector3(0, 0.26, 0), Vector3.ZERO, 16)
			_rod(st, 0.29, 0.2, 0.12, light, Vector3(0, 0.58, 0), Vector3.ZERO, 16)
			_rod(st, 0.295, 0.297, 0.24, Color(0.92, 0.86, 0.7), Vector3(0, 0.27, 0), Vector3.ZERO, 16)
			_rod(st, 0.24, 0.24, 0.1, Color(0.5, 0.34, 0.2), Vector3(0, 0.69, 0), Vector3.ZERO, 16)
			_ring(st, 0.235, 0.022, Color(0.8, 0.72, 0.5), Vector3(0, 0.63, 0))
		"pie":
			_rod(st, 0.36, 0.47, 0.18, Color(0.55, 0.56, 0.6), Vector3(0, 0.09, 0), Vector3.ZERO, 20)
			_rod(st, 0.44, 0.44, 0.06, Color(0.45, 0.13, 0.27), Vector3(0, 0.19, 0), Vector3.ZERO, 20)
			_ring(st, 0.44, 0.06, col, Vector3(0, 0.2, 0))
			for i in 4:
				var off := -0.24 + float(i) * 0.16
				var span := 2.0 * sqrt(0.44 * 0.44 - off * off)
				_box(st, Vector3(0.07, 0.03, span), light, Vector3(off, 0.23, 0))
				_box(st, Vector3(span, 0.03, 0.07), col, Vector3(0, 0.245, off))
		"wreath":
			_ring(st, 0.34, 0.09, col, Vector3(0, 0.45, 0), Vector3(PI * 0.5, 0, 0))
			for i in 22:
				var a := TAU * float(i) / 22.0
				_ball(st, 0.075, light if i % 2 else dark, Vector3(cos(a) * (0.34 + 0.07 * (1.0 if i % 2 else -1.0)), 0.45 + sin(a) * 0.36, 0.05), Vector3(1.3, 0.7, 0.8))
			for i in 6:
				var a := TAU * (float(i) + 0.3) / 6.0
				var p := Vector3(cos(a) * 0.34, 0.45 + sin(a) * 0.34, 0.1)
				_ball(st, 0.07, Color(0.96, 0.62, 0.74), p)
				_ball(st, 0.03, Color(1.0, 0.9, 0.5), p + Vector3(0, 0, 0.055))
		"bowl":
			_rod(st, 0.2, 0.46, 0.32, light, Vector3(0, 0.2, 0), Vector3.ZERO, 20)
			_rod(st, 0.2, 0.18, 0.06, dark, Vector3(0, 0.03, 0), Vector3.ZERO, 16)
			_ring(st, 0.45, 0.03, dark, Vector3(0, 0.36, 0))
			_rod(st, 0.41, 0.41, 0.03, Color(0.5, 0.28, 0.12), Vector3(0, 0.345, 0), Vector3.ZERO, 20)
			for p in [Vector3(0.16, 0.38, 0.1), Vector3(-0.15, 0.38, 0.14), Vector3(0.02, 0.38, -0.17)]:
				_ball(st, 0.09, Color(0.9, 0.82, 0.66), p, Vector3(1, 0.5, 1))
			_ball(st, 0.07, Color(0.3, 0.55, 0.22), Vector3(-0.05, 0.39, 0.0), Vector3(1.4, 0.35, 0.8))
		"incense":
			_box(st, Vector3(0.66, 0.08, 0.26), Color(0.36, 0.25, 0.17), Vector3(0, 0.04, 0))
			for i in 3:
				var x := -0.2 + float(i) * 0.2
				_rod(st, 0.018, 0.018, 0.3, Color(0.5, 0.36, 0.22), Vector3(x, 0.22, 0), Vector3.ZERO, 6)
				_rod(st, 0.036, 0.03, 0.44, col, Vector3(x, 0.58, 0), Vector3.ZERO, 8)
				_ball(st, 0.036, Color(1.0, 0.7, 0.3), Vector3(x, 0.81, 0))
		"bow":
			_arc(st, 0.56, Vector2(0.06, 0.06), PI * 0.68, PI * 1.32, col, Vector3(0.42, 0.5, 0), 18)
			_box(st, Vector3(0.1, 0.18, 0.1), dark, Vector3(-0.14, 0.5, 0))
			_box(st, Vector3(0.012, 0.94, 0.012), Color(0.93, 0.9, 0.8), Vector3(0.115, 0.5, 0))
		"flute":
			var lean := Vector3(0, 0, -0.5)
			var along := Basis.from_euler(lean) * Vector3.UP
			_rod(st, 0.055, 0.055, 0.98, col, Vector3(0, 0.48, 0), lean)
			for i in 5:
				var p := Vector3(0, 0.48, 0) + along * (-0.32 + float(i) * 0.12)
				_ball(st, 0.026, Color(0.2, 0.15, 0.1), p + Vector3(0, 0, 0.045))
			for y in [-0.42, 0.3, 0.42]:
				_rod(st, 0.063, 0.063, 0.05, Color(0.36, 0.58, 0.28), Vector3(0, 0.48, 0) + along * y, lean)
		"totem":
			_box(st, Vector3(0.36, 0.06, 0.36), dark, Vector3(0, 0.03, 0))
			_rod(st, 0.15, 0.17, 0.78, col, Vector3(0, 0.45, 0), Vector3.ZERO, 10)
			for y in [0.32, 0.6]:
				_ring(st, 0.165, 0.02, dark, Vector3(0, y, 0))
			for y in [0.47, 0.73]:
				for x in [-0.065, 0.065]:
					_ball(st, 0.036, Color(0.95, 0.88, 0.6), Vector3(x, y, 0.145))
					_ball(st, 0.018, Color(0.08, 0.06, 0.05), Vector3(x, y, 0.176))
			_rod(st, 0.0, 0.07, 0.12, Color(0.9, 0.6, 0.2), Vector3(0, 0.67, 0.19), Vector3(PI * 0.55, 0, 0), 8)
			for side in [-1.0, 1.0]:
				_box(st, Vector3(0.3, 0.13, 0.04), Color(0.28, 0.5, 0.52), Vector3(side * 0.27, 0.76, 0), Vector3(0, 0, side * 0.35))
			_rod(st, 0.12, 0.05, 0.12, Color(0.62, 0.22, 0.16), Vector3(0, 0.9, 0), Vector3.ZERO, 8)
		"stone":
			_ball(st, 0.24, col, Vector3(0, 0.26, 0), Vector3(1.0, 1.0, 0.55))
			_ring(st, 0.12, 0.025, Color(0.25, 0.55, 0.7), Vector3(0, 0.26, 0.12), Vector3(PI * 0.5, 0, 0))
			_ball(st, 0.035, Color(0.25, 0.55, 0.7), Vector3(0, 0.26, 0.135))
			_arc(st, 0.2, Vector2(0.025, 0.025), -0.6, PI + 0.6, Color(0.7, 0.6, 0.38), Vector3(0, 0.66, 0), 16)
		_:
			_box(st, Vector3(0.5, 0.42, 0.5), col, Vector3(0, 0.21, 0))
			_box(st, Vector3(0.52, 0.44, 0.08), dark, Vector3(0, 0.21, 0))
			_box(st, Vector3(0.08, 0.44, 0.52), dark, Vector3(0, 0.21, 0))
	return st.commit()

# A heap of broken rock. Iron shows as rusty bands with dull metal showing through.
static func boulder(rock: String, variant: int) -> ArrayMesh:
	var key := "boulder|%s|%d" % [rock, variant % 4]
	if _cache.has(key):
		return _cache[key]
	var tones := {"stone": Color(0.36, 0.35, 0.33), "iron": Color(0.24, 0.22, 0.21), "crystal": Color(0.24, 0.26, 0.33), "ember": Color(0.24, 0.2, 0.2)}
	var col: Color = tones.get(rock, tones["stone"])
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for lump in [[Vector3(0, 0.26, 0), 0.6], [Vector3(0.52, 0.14, 0.22), 0.38], [Vector3(-0.46, 0.14, -0.18), 0.36], [Vector3(0.08, 0.1, -0.55), 0.3], [Vector3(-0.2, 0.08, 0.55), 0.24]]:
		_chunk(st, rng, lump[0], float(lump[1]), col, rock == "iron")
	var made := st.commit()
	_cache[key] = made
	return made

static func _chunk(st: SurfaceTool, rng: RandomNumberGenerator, at: Vector3, r: float, col: Color, ore: bool) -> void:
	var ball := SphereMesh.new()
	ball.radius = r
	ball.height = r * 1.7
	ball.radial_segments = 9
	ball.rings = 5
	var arrays := ball.get_mesh_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var order: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var pushed := {}
	for i in points.size():
		var spot := points[i].snapped(Vector3.ONE * 0.001)
		if not pushed.has(spot):
			pushed[spot] = rng.randf_range(0.78, 1.18)
		points[i] = points[i] * float(pushed[spot])
	var tilt := rng.randf_range(-0.5, 0.5)
	var band := rng.randf_range(-0.1, 0.15) * r
	for i in range(0, order.size(), 3):
		var a := points[order[i]]
		var b := points[order[i + 1]]
		var c := points[order[i + 2]]
		var n := (c - a).cross(b - a)
		if n.length_squared() < 0.0000001:
			continue
		n = n.normalized()
		var mid := (a + b + c) / 3.0
		var shade := col.lightened(rng.randf_range(0.0, 0.12)).darkened(0.18 if mid.y < 0.0 else 0.0)
		if ore:
			var off := absf(mid.y + mid.x * tilt - band)
			if off < r * 0.2:
				shade = Color(0.36, 0.19, 0.12) if rng.randf() < 0.65 else Color(0.42, 0.41, 0.42)
		for p in [a, b, c]:
			st.set_color(shade)
			st.set_normal(n)
			st.add_vertex(at + (p as Vector3))
