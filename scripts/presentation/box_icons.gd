class_name BoxIcons
extends RefCounted

## Flat pictures painted onto delivery-box lids. One sprite per contents.

const N := 64
var cache := {}
var looks := {}

func texture_for(box: Dictionary) -> ImageTexture:
	var key := _key(box)
	if cache.has(key):
		return cache[key]
	var img := Image.create(N, N, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_paint(img, key)
	var tex := ImageTexture.create_from_image(img)
	cache[key] = tex
	return tex

func _key(box: Dictionary) -> String:
	if str(box.get("kind", "")) == "stock":
		return "item:" + str(box.get("item", ""))
	return "piece:" + str(box.get("kind", ""))

func _paint(img: Image, key: String) -> void:
	var id := key.substr(key.find(":") + 1)
	if key.begins_with("item:"):
		match id:
			"wooden_charm":
				_charm(img)
			"healing_potion":
				_potion(img)
			"iron_blade":
				_blade(img)
			"lantern":
				_lantern(img)
			"spirit_staff":
				_staff(img)
			_:
				if looks.has(id):
					_look(img, looks[id])
				else:
					_parcel(img, Color(0.62, 0.45, 0.24))
		return
	if id.begins_with("sigil"):
		_sigil(img, id)
		return
	match id:
		"shelf":
			_shelf(img)
		"short_shelf":
			_short_shelf(img)
		"display":
			_plinth(img)
		"door":
			_door(img)
		"wall":
			_wall(img)
		"floor":
			_floor(img)
		"window":
			_window(img)
		"counter":
			_counter(img)
		"register":
			_register(img)
		"storage":
			_chest(img)
		"light":
			_post(img)
		"decor":
			_planter(img)
		"sign":
			_sign(img)
		"sawmill":
			_saw(img)
		"bench":
			_workbench(img)
		"furniture":
			_seat(img)
		"stairs":
			_stairs(img)
		"roof":
			_roof(img)
		"road":
			_road(img)
		"research_desk":
			_desk(img)
		"crop_plot_small", "crop_plot_medium", "crop_plot_large":
			_crop_bed(img)
		"compost_bin":
			_compost(img)
		_:
			_parcel(img, Color(0.5, 0.38, 0.24))

func _rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	if w <= 0 or h <= 0:
		return
	img.fill_rect(Rect2i(x, y, w, h), c)

func _disc(img: Image, cx: int, cy: int, r: int, c: Color) -> void:
	var r2 := r * r
	for y in range(cy - r, cy + r + 1):
		for x in range(cx - r, cx + r + 1):
			if x < 0 or y < 0 or x >= N or y >= N:
				continue
			var dx := x - cx
			var dy := y - cy
			if dx * dx + dy * dy <= r2:
				img.set_pixel(x, y, c)

func _charm(img: Image) -> void:
	var cord := Color(0.42, 0.26, 0.14)
	var gold := Color(0.95, 0.78, 0.28)
	var wood := Color(0.55, 0.34, 0.16)
	_rect(img, 29, 4, 6, 14, cord)
	_disc(img, 32, 36, 18, gold)
	_disc(img, 32, 36, 12, wood)
	_rect(img, 29, 28, 6, 16, gold)
	_rect(img, 24, 33, 16, 6, gold)

func _potion(img: Image) -> void:
	var cork := Color(0.62, 0.42, 0.22)
	var glass := Color(0.78, 0.9, 0.94, 0.95)
	var red := Color(0.78, 0.14, 0.18)
	var shine := Color(1, 1, 1, 0.7)
	_rect(img, 26, 6, 12, 7, cork)
	_rect(img, 28, 13, 8, 8, glass)
	_disc(img, 32, 40, 16, glass)
	_disc(img, 32, 44, 13, red)
	_rect(img, 24, 36, 4, 12, shine)

func _blade(img: Image) -> void:
	var iron := Color(0.78, 0.8, 0.84)
	var edge := Color(0.92, 0.93, 0.95)
	var grip := Color(0.36, 0.2, 0.12)
	var guard := Color(0.55, 0.42, 0.22)
	for i in 36:
		_rect(img, 14 + i, 46 - i, 7, 7, iron)
		_rect(img, 16 + i, 44 - i, 3, 3, edge)
	_rect(img, 10, 46, 16, 6, guard)
	_rect(img, 14, 50, 6, 10, grip)

func _lantern(img: Image) -> void:
	var metal := Color(0.28, 0.3, 0.34)
	var glow := Color(0.98, 0.82, 0.28)
	var glass := Color(1, 0.94, 0.7, 0.9)
	_rect(img, 28, 4, 8, 6, metal)
	_rect(img, 20, 10, 24, 5, metal)
	_rect(img, 18, 16, 28, 30, glass)
	_rect(img, 18, 16, 28, 4, metal)
	_rect(img, 18, 42, 28, 4, metal)
	_rect(img, 30, 16, 4, 30, metal)
	_disc(img, 32, 30, 7, glow)
	_rect(img, 22, 46, 20, 6, metal)

func _staff(img: Image) -> void:
	var wood := Color(0.45, 0.28, 0.14)
	var wrap := Color(0.72, 0.22, 0.18)
	var orb := Color(0.45, 0.72, 0.95)
	var core := Color(0.9, 0.96, 1)
	_rect(img, 29, 20, 6, 38, wood)
	_rect(img, 29, 36, 6, 4, wrap)
	_rect(img, 29, 46, 6, 4, wrap)
	_disc(img, 32, 16, 12, orb)
	_disc(img, 32, 16, 5, core)

func _shelf(img: Image) -> void:
	var wood := Color(0.5, 0.32, 0.16)
	var dark := Color(0.32, 0.18, 0.08)
	_rect(img, 10, 8, 8, 48, wood)
	_rect(img, 46, 8, 8, 48, wood)
	_rect(img, 10, 8, 44, 6, wood)
	_rect(img, 14, 22, 36, 5, dark)
	_rect(img, 14, 36, 36, 5, dark)
	_rect(img, 14, 50, 36, 6, dark)
	_rect(img, 20, 14, 8, 8, Color(0.7, 0.18, 0.16))
	_rect(img, 34, 26, 10, 10, Color(0.25, 0.45, 0.3))

func _short_shelf(img: Image) -> void:
	var wood := Color(0.62, 0.42, 0.22)
	var dark := Color(0.36, 0.2, 0.1)
	_rect(img, 12, 22, 7, 32, wood)
	_rect(img, 45, 22, 7, 32, wood)
	_rect(img, 12, 22, 40, 6, wood)
	_rect(img, 16, 34, 32, 5, dark)
	_rect(img, 16, 48, 32, 6, dark)
	_rect(img, 22, 26, 7, 7, Color(0.78, 0.16, 0.16))
	_rect(img, 34, 38, 8, 8, Color(0.28, 0.48, 0.32))

func _plinth(img: Image) -> void:
	var stone := Color(0.72, 0.66, 0.56)
	var shade := Color(0.5, 0.44, 0.36)
	var gem := Color(0.35, 0.75, 0.85)
	_rect(img, 12, 46, 40, 10, shade)
	_rect(img, 20, 28, 24, 18, stone)
	_rect(img, 16, 24, 32, 6, stone)
	_rect(img, 28, 10, 8, 14, gem)
	_rect(img, 22, 16, 20, 8, gem)

func _door(img: Image) -> void:
	var wood := Color(0.46, 0.28, 0.14)
	var panel := Color(0.32, 0.18, 0.08)
	_rect(img, 16, 6, 32, 52, wood)
	_rect(img, 22, 12, 20, 16, panel)
	_rect(img, 22, 32, 20, 16, panel)
	_disc(img, 42, 34, 3, Color(0.85, 0.7, 0.3))

func _wall(img: Image) -> void:
	var brick := Color(0.62, 0.42, 0.34)
	var mortar := Color(0.78, 0.74, 0.68)
	_rect(img, 6, 8, 52, 48, mortar)
	for row in 4:
		var y := 10 + row * 12
		var shift := 8 if row % 2 == 1 else 0
		for col in 3:
			_rect(img, 8 + col * 18 + shift, y, 14, 8, brick)

func _floor(img: Image) -> void:
	var a := Color(0.62, 0.46, 0.28)
	var b := Color(0.48, 0.34, 0.18)
	for i in 4:
		_rect(img, 8, 8 + i * 12, 48, 10, a if i % 2 == 0 else b)

func _window(img: Image) -> void:
	var frame := Color(0.42, 0.28, 0.16)
	var sky := Color(0.55, 0.75, 0.88)
	_rect(img, 10, 8, 44, 48, frame)
	_rect(img, 16, 14, 14, 16, sky)
	_rect(img, 34, 14, 14, 16, sky)
	_rect(img, 16, 34, 14, 16, sky)
	_rect(img, 34, 34, 14, 16, sky)

func _counter(img: Image) -> void:
	var top := Color(0.55, 0.36, 0.18)
	var body := Color(0.36, 0.22, 0.12)
	_rect(img, 8, 18, 48, 10, top)
	_rect(img, 12, 28, 40, 26, body)

func _register(img: Image) -> void:
	var body := Color(0.72, 0.58, 0.28)
	var screen := Color(0.2, 0.45, 0.32)
	_rect(img, 12, 22, 40, 28, body)
	_rect(img, 18, 12, 28, 12, Color(0.45, 0.32, 0.14))
	_rect(img, 20, 28, 24, 10, screen)
	_rect(img, 18, 42, 8, 4, Color(0.3, 0.2, 0.1))
	_rect(img, 30, 42, 8, 4, Color(0.3, 0.2, 0.1))

func _chest(img: Image) -> void:
	var wood := Color(0.4, 0.26, 0.14)
	var lid := Color(0.55, 0.36, 0.18)
	var band := Color(0.72, 0.58, 0.28)
	_rect(img, 10, 28, 44, 26, wood)
	_rect(img, 10, 14, 44, 16, lid)
	_rect(img, 10, 26, 44, 4, band)
	_disc(img, 32, 36, 4, band)

func _post(img: Image) -> void:
	_rect(img, 28, 22, 8, 34, Color(0.35, 0.24, 0.14))
	_lantern(img)

func _planter(img: Image) -> void:
	_rect(img, 16, 34, 32, 18, Color(0.48, 0.28, 0.16))
	_disc(img, 24, 28, 8, Color(0.28, 0.55, 0.28))
	_disc(img, 36, 24, 10, Color(0.2, 0.48, 0.22))
	_disc(img, 30, 18, 6, Color(0.72, 0.28, 0.32))

func _crop_bed(img: Image) -> void:
	_rect(img, 8, 30, 48, 22, Color(0.56, 0.38, 0.22))
	_rect(img, 12, 34, 40, 14, Color(0.3, 0.2, 0.12))
	for x in [18, 30, 42]:
		_rect(img, x + 1, 22, 2, 12, Color(0.26, 0.5, 0.22))
		_disc(img, x - 1, 22, 4, Color(0.34, 0.62, 0.28))
		_disc(img, x + 5, 20, 4, Color(0.3, 0.56, 0.24))

func _compost(img: Image) -> void:
	_rect(img, 12, 14, 40, 38, Color(0.32, 0.22, 0.14))
	for y in [16, 28, 40]:
		_rect(img, 12, y, 40, 8, Color(0.6, 0.44, 0.26))
	_disc(img, 24, 14, 5, Color(0.4, 0.58, 0.24))
	_disc(img, 38, 13, 4, Color(0.7, 0.5, 0.2))

func _sign(img: Image) -> void:
	_rect(img, 30, 6, 4, 10, Color(0.4, 0.26, 0.14))
	_rect(img, 12, 16, 40, 28, Color(0.72, 0.52, 0.24))
	_rect(img, 18, 24, 28, 4, Color(0.35, 0.2, 0.1))
	_rect(img, 18, 32, 18, 4, Color(0.35, 0.2, 0.1))

func _saw(img: Image) -> void:
	_rect(img, 8, 36, 48, 16, Color(0.42, 0.26, 0.14))
	_disc(img, 40, 28, 12, Color(0.72, 0.74, 0.76))
	_rect(img, 14, 18, 16, 20, Color(0.55, 0.36, 0.18))

func _workbench(img: Image) -> void:
	_rect(img, 8, 22, 48, 10, Color(0.52, 0.34, 0.16))
	_rect(img, 12, 32, 6, 22, Color(0.36, 0.22, 0.12))
	_rect(img, 46, 32, 6, 22, Color(0.36, 0.22, 0.12))
	_rect(img, 28, 14, 16, 4, Color(0.7, 0.72, 0.74))
	_rect(img, 34, 10, 4, 12, Color(0.45, 0.3, 0.16))

func _seat(img: Image) -> void:
	_rect(img, 10, 24, 44, 10, Color(0.5, 0.32, 0.16))
	_rect(img, 14, 34, 6, 16, Color(0.32, 0.2, 0.1))
	_rect(img, 44, 34, 6, 16, Color(0.32, 0.2, 0.1))
	_rect(img, 10, 14, 8, 16, Color(0.42, 0.26, 0.14))

func _stairs(img: Image) -> void:
	var c := Color(0.55, 0.46, 0.34)
	_rect(img, 8, 46, 48, 8, c)
	_rect(img, 8, 36, 36, 8, c)
	_rect(img, 8, 26, 24, 8, c)
	_rect(img, 8, 16, 12, 8, c)

func _roof(img: Image) -> void:
	var c := Color(0.55, 0.22, 0.16)
	for i in 20:
		_rect(img, 8 + i, 40 - i, 48 - i * 2, 3, c)

func _road(img: Image) -> void:
	var stone := Color(0.55, 0.52, 0.46)
	var gap := Color(0.32, 0.3, 0.26)
	_rect(img, 6, 6, 52, 52, gap)
	for y in 3:
		for x in 3:
			_rect(img, 8 + x * 17, 8 + y * 17, 14, 14, stone)

func _desk(img: Image) -> void:
	_rect(img, 8, 28, 48, 8, Color(0.42, 0.3, 0.5))
	_rect(img, 12, 36, 6, 16, Color(0.28, 0.2, 0.36))
	_rect(img, 46, 36, 6, 16, Color(0.28, 0.2, 0.36))
	_rect(img, 18, 16, 22, 14, Color(0.85, 0.8, 0.7))
	_rect(img, 22, 20, 14, 2, Color(0.3, 0.22, 0.16))

func _sigil(img: Image, id: String) -> void:
	var tint := Color(0.45, 0.7, 0.4)
	if id.find("stone") >= 0:
		tint = Color(0.6, 0.6, 0.58)
	elif id.find("herb") >= 0:
		tint = Color(0.3, 0.65, 0.32)
	elif id.find("iron") >= 0 or id.find("ember") >= 0:
		tint = Color(0.75, 0.32, 0.18)
	elif id.find("gold") >= 0:
		tint = Color(0.9, 0.72, 0.28)
	elif id.find("crystal") >= 0 or id.find("moon") >= 0:
		tint = Color(0.45, 0.7, 0.9)
	_disc(img, 32, 32, 22, Color(0.35, 0.32, 0.4))
	_disc(img, 32, 32, 14, tint)
	_rect(img, 29, 22, 6, 20, Color(0.95, 0.92, 0.84))
	_rect(img, 24, 29, 16, 6, Color(0.95, 0.92, 0.84))

func _parcel(img: Image, tint: Color) -> void:
	_rect(img, 12, 16, 40, 36, tint)
	_rect(img, 12, 16, 40, 8, tint.lightened(0.2))
	_rect(img, 28, 16, 8, 36, Color(0.85, 0.7, 0.3))
	_rect(img, 12, 30, 40, 6, Color(0.85, 0.7, 0.3))

func _look(img: Image, look: Dictionary) -> void:
	var rgb: Array = look.get("color", [0.7, 0.5, 0.3])
	var c := Color(float(rgb[0]), float(rgb[1]), float(rgb[2]))
	var dark := c.darkened(0.35)
	match str(look.get("shape", "")):
		"basket":
			_disc(img, 24, 26, 7, Color(0.82, 0.2, 0.18))
			_disc(img, 38, 25, 7, Color(0.86, 0.26, 0.2))
			_disc(img, 31, 20, 6, Color(0.78, 0.18, 0.16))
			_rect(img, 12, 30, 40, 22, c)
			for i in 4:
				_rect(img, 12, 33 + i * 5, 40, 2, dark)
			_rect(img, 16, 12, 4, 20, dark)
			_rect(img, 44, 12, 4, 20, dark)
			_rect(img, 16, 10, 32, 4, dark)
		"jar":
			_rect(img, 22, 10, 20, 8, dark)
			_rect(img, 18, 18, 28, 36, c)
			_rect(img, 22, 26, 20, 14, Color(0.9, 0.86, 0.7))
			_rect(img, 21, 20, 4, 30, c.lightened(0.3))
		"pie":
			_disc(img, 32, 36, 22, c)
			_disc(img, 32, 36, 17, Color(0.5, 0.16, 0.3))
			for i in 4:
				_rect(img, 14, 26 + i * 6, 36, 2, c.lightened(0.15))
		"wreath":
			_disc(img, 32, 32, 22, c)
			_disc(img, 32, 32, 12, Color(0, 0, 0, 0))
			for at in [Vector2i(32, 11), Vector2i(52, 30), Vector2i(14, 38), Vector2i(40, 52), Vector2i(20, 16)]:
				_disc(img, at.x, at.y, 4, Color(0.95, 0.6, 0.72))
		"bowl":
			_disc(img, 32, 30, 20, Color(0.62, 0.42, 0.24))
			_rect(img, 10, 14, 44, 16, Color(0, 0, 0, 0))
			_rect(img, 10, 28, 44, 6, c.lightened(0.2))
			_disc(img, 24, 26, 4, Color(0.85, 0.75, 0.6))
			_disc(img, 38, 25, 4, Color(0.85, 0.75, 0.6))
			for i in 3:
				_rect(img, 22 + i * 8, 8 + (i % 2) * 3, 3, 10, Color(1, 1, 1, 0.5))
		"incense":
			_rect(img, 18, 50, 28, 6, Color(0.4, 0.3, 0.22))
			for i in 3:
				_rect(img, 22 + i * 9, 18, 3, 32, c)
				_disc(img, 23 + i * 9, 16, 3, Color(1, 0.8, 0.4))
				_rect(img, 22 + i * 9, 4, 2, 10, Color(0.85, 0.88, 0.95, 0.6))
		"bow":
			for i in 40:
				var y := 12 + i
				var x := 20 + int(round(14.0 * sin(float(i) / 40.0 * PI)))
				_rect(img, x, y, 5, 2, c)
			_rect(img, 22, 12, 1, 40, Color(0.9, 0.9, 0.8))
			_rect(img, 34, 28, 4, 8, dark)
		"flute":
			for i in 38:
				_rect(img, 12 + i, 48 - i, 7, 7, c)
			for i in 4:
				_disc(img, 22 + i * 7, 39 - i * 7, 2, dark)
			_rect(img, 40, 14, 10, 6, Color(0.38, 0.6, 0.3))
		"totem":
			_rect(img, 22, 14, 20, 42, c)
			_rect(img, 26, 22, 4, 4, dark)
			_rect(img, 34, 22, 4, 4, dark)
			_rect(img, 27, 32, 10, 3, dark)
			_rect(img, 22, 40, 20, 3, dark)
			_rect(img, 18, 8, 28, 8, Color(0.42, 0.26, 0.14))
		"torch":
			_rect(img, 28, 30, 8, 28, c)
			_rect(img, 26, 28, 12, 6, Color(0.76, 0.7, 0.42))
			_disc(img, 32, 19, 10, Color(0.95, 0.42, 0.1))
			_disc(img, 32, 21, 6, Color(1.0, 0.8, 0.3))
			_rect(img, 30, 4, 4, 8, Color(0.95, 0.42, 0.1))
		"horseshoe":
			_disc(img, 32, 28, 21, c)
			_disc(img, 32, 28, 12, Color(0, 0, 0, 0))
			_rect(img, 25, 28, 14, 26, Color(0, 0, 0, 0))
			_rect(img, 12, 30, 9, 24, c)
			_rect(img, 43, 30, 9, 24, c)
			for at in [Vector2i(16, 46), Vector2i(16, 32), Vector2i(20, 18), Vector2i(43, 18), Vector2i(47, 32), Vector2i(47, 46)]:
				_disc(img, at.x, at.y, 1, Color(0.2, 0.2, 0.22))
		"stone":
			_rect(img, 31, 4, 2, 18, Color(0.7, 0.62, 0.4))
			_disc(img, 32, 38, 16, c)
			_disc(img, 27, 33, 5, c.lightened(0.3))
		_:
			_parcel(img, c)
