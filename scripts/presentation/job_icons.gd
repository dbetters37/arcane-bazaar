class_name JobIcons
extends RefCounted

## Small round badges, one picture per spirit job, painted in code.

const N := 64
var cache := {}

func texture_for(job: String) -> ImageTexture:
	if cache.has(job):
		return cache[job]
	var img := Image.create(N, N, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_disc(img, 32, 32, 31, Color(0.42, 0.34, 0.26))
	_disc(img, 32, 32, 28, Color(0.15, 0.12, 0.1))
	match job:
		"shopkeep":
			_coin(img)
		"restock":
			_box(img)
		"forage":
			_leaf(img)
		"cook":
			_pot(img)
		"farm":
			_sprout(img)
		"harvest":
			_axe(img)
		"mine":
			_pick(img)
		"haul":
			_cart(img)
		"craft":
			_hammer(img)
		"maker":
			_saw(img)
		"research":
			_book(img)
		_:
			_moon(img)
	var tex := ImageTexture.create_from_image(img)
	cache[job] = tex
	return tex

func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	if w <= 0 or h <= 0:
		return
	img.fill_rect(Rect2i(x, y, w, h), c)

func _disc(img: Image, cx: float, cy: float, r: float, c: Color) -> void:
	for y in range(int(cy - r), int(cy + r) + 1):
		for x in range(int(cx - r), int(cx + r) + 1):
			if x < 0 or y < 0 or x >= N or y >= N:
				continue
			if (x - cx) * (x - cx) + (y - cy) * (y - cy) <= r * r:
				img.set_pixel(x, y, c)

func _line(img: Image, a: Vector2, b: Vector2, width: float, c: Color) -> void:
	var steps := int(a.distance_to(b)) + 1
	for i in steps + 1:
		var p := a.lerp(b, float(i) / float(steps))
		_disc(img, p.x, p.y, width * 0.5, c)

func _ellipse(img: Image, center: Vector2, radii: Vector2, angle: float, c: Color) -> void:
	var r := maxf(radii.x, radii.y)
	for y in range(int(center.y - r), int(center.y + r) + 1):
		for x in range(int(center.x - r), int(center.x + r) + 1):
			var d := (Vector2(x, y) - center).rotated(-angle)
			if (d.x * d.x) / (radii.x * radii.x) + (d.y * d.y) / (radii.y * radii.y) <= 1.0:
				img.set_pixel(x, y, c)

func _poly(img: Image, points: PackedVector2Array, c: Color) -> void:
	for y in N:
		for x in N:
			if Geometry2D.is_point_in_polygon(Vector2(x, y), points):
				img.set_pixel(x, y, c)

func _coin(img: Image) -> void:
	_disc(img, 32, 32, 17, Color(0.95, 0.76, 0.28))
	_disc(img, 32, 32, 12, Color(0.8, 0.58, 0.18))
	_rect(img, 29, 23, 6, 18, Color(0.98, 0.86, 0.45))

func _box(img: Image) -> void:
	_rect(img, 16, 22, 32, 24, Color(0.72, 0.5, 0.28))
	_rect(img, 14, 18, 36, 7, Color(0.82, 0.6, 0.34))
	_rect(img, 29, 18, 6, 28, Color(0.93, 0.86, 0.66))

func _leaf(img: Image) -> void:
	_ellipse(img, Vector2(33, 29), Vector2(16, 9), -0.8, Color(0.45, 0.76, 0.34))
	_line(img, Vector2(20, 44), Vector2(43, 19), 3.0, Color(0.27, 0.5, 0.2))

func _pot(img: Image) -> void:
	var iron := Color(0.62, 0.64, 0.68)
	_ellipse(img, Vector2(32, 30), Vector2(17, 11), 0.0, iron)
	_rect(img, 13, 20, 38, 5, Color(0.78, 0.8, 0.84))
	_rect(img, 9, 24, 6, 4, iron)
	_rect(img, 49, 24, 6, 4, iron)
	_ellipse(img, Vector2(32, 48), Vector2(7, 6), 0.0, Color(0.95, 0.5, 0.18))
	_ellipse(img, Vector2(32, 49), Vector2(3, 4), 0.0, Color(1.0, 0.84, 0.36))

func _sprout(img: Image) -> void:
	_rect(img, 14, 42, 36, 7, Color(0.48, 0.32, 0.18))
	_line(img, Vector2(32, 43), Vector2(32, 24), 3.0, Color(0.3, 0.56, 0.22))
	_ellipse(img, Vector2(24, 25), Vector2(9, 5), 0.5, Color(0.5, 0.82, 0.36))
	_ellipse(img, Vector2(40, 21), Vector2(9, 5), -0.5, Color(0.5, 0.82, 0.36))

func _axe(img: Image) -> void:
	_line(img, Vector2(38, 50), Vector2(34, 13), 4.0, Color(0.62, 0.42, 0.22))
	_poly(img, PackedVector2Array([Vector2(35, 16), Vector2(18, 10), Vector2(14, 22), Vector2(18, 34), Vector2(36, 26)]), Color(0.78, 0.8, 0.84))
	_line(img, Vector2(18, 10), Vector2(16, 33), 2.0, Color(0.92, 0.94, 0.96))

func _pick(img: Image) -> void:
	_line(img, Vector2(20, 48), Vector2(40, 20), 4.0, Color(0.62, 0.42, 0.22))
	_line(img, Vector2(26, 13), Vector2(40, 20), 4.0, Color(0.74, 0.76, 0.8))
	_line(img, Vector2(40, 20), Vector2(50, 32), 4.0, Color(0.74, 0.76, 0.8))

func _cart(img: Image) -> void:
	_rect(img, 14, 22, 30, 16, Color(0.66, 0.46, 0.26))
	_line(img, Vector2(44, 26), Vector2(52, 18), 3.0, Color(0.55, 0.38, 0.2))
	_disc(img, 21, 42, 5, Color(0.3, 0.3, 0.32))
	_disc(img, 37, 42, 5, Color(0.3, 0.3, 0.32))

func _saw(img: Image) -> void:
	_line(img, Vector2(18, 46), Vector2(30, 30), 4.0, Color(0.62, 0.42, 0.22))
	_poly(img, PackedVector2Array([Vector2(28, 32), Vector2(50, 14), Vector2(46, 22), Vector2(30, 38)]), Color(0.78, 0.8, 0.84))
	for i in 5:
		_rect(img, 34 + i * 3, 18 + i * 2, 2, 4, Color(0.45, 0.48, 0.52))

func _hammer(img: Image) -> void:
	_line(img, Vector2(22, 48), Vector2(38, 24), 4.0, Color(0.62, 0.42, 0.22))
	_line(img, Vector2(30, 14), Vector2(48, 26), 8.0, Color(0.7, 0.72, 0.76))

func _book(img: Image) -> void:
	_rect(img, 15, 18, 34, 28, Color(0.32, 0.46, 0.72))
	_rect(img, 18, 21, 28, 22, Color(0.95, 0.92, 0.84))
	_rect(img, 31, 18, 2, 28, Color(0.22, 0.32, 0.52))
	for y in [26, 31, 36]:
		_rect(img, 21, y, 8, 2, Color(0.6, 0.58, 0.52))
		_rect(img, 35, y, 8, 2, Color(0.6, 0.58, 0.52))

func _moon(img: Image) -> void:
	_disc(img, 30, 32, 15, Color(0.92, 0.86, 0.6))
	_disc(img, 37, 27, 13, Color(0.15, 0.12, 0.1))
