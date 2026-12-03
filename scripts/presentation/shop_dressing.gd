extends RefCounted

## The shop's look: stone-and-timber walls that meet at the corners, wall torches,
## the hearth, old floors, and the rainy street out front with the row of houses
## across the road. Everything here is presentation; the simulation never reads it.

const TEX := "res://assets/impact/textures/%s.png"

# Street rows, south of the shop's front wall (z = -6).
const WALK_NEAR := Vector2(-6.2, -9.8)
const ROAD := Vector2(-9.8, -15.4)
const WALK_FAR := Vector2(-15.4, -18.7)
const FACADE_Z := -18.7
const STREET_X := 22.0
const SHOP_ROOM := Rect2(-8.0, -6.0, 16.0, 14.0)
const KITCHEN_ROOM := Rect2(8.0, 0.0, 8.0, 8.0)
const CRAFT_ROOM := Rect2(8.0, -6.0, 8.0, 6.0)
const TORCH_GAP := 4.2

const HOUSES := [
	{"x0": -22.0, "x1": -13.4, "h": 7.6, "skin": "brick_old", "name": "The Drowned Lantern", "awning": Color(0.22, 0.32, 0.24)},
	{"x0": -13.4, "x1": -5.0, "h": 9.4, "skin": "plaster_old", "name": "Apothecary", "awning": Color(0.42, 0.14, 0.12)},
	{"x0": -5.0, "x1": 3.8, "h": 6.8, "skin": "brick_old", "name": "Bakery", "awning": Color(0.62, 0.44, 0.16)},
	{"x0": 3.8, "x1": 12.6, "h": 8.6, "skin": "plaster_old", "name": "Tailor", "awning": Color(0.16, 0.22, 0.4)},
	{"x0": 12.6, "x1": 22.0, "h": 7.9, "skin": "brick_old", "name": "Candles & Wax", "awning": Color(0.36, 0.2, 0.34)},
]

var world
var mats := {}
var flames: Array = []
var torch_lights: Array = []
var hearths: Array = []
var windows: Array = []
var lit_mat: StandardMaterial3D
var dark_mat: StandardMaterial3D
var window_t := 0.0
var flash_t := 0.0
var flash_cd := 30.0
var flash_rng := RandomNumberGenerator.new()
var sky_rest := Color(0.13, 0.15, 0.19)
var rain: CPUParticles3D
var splash: CPUParticles3D

func _init(owner) -> void:
	world = owner
	flash_rng.seed = 41

# --- materials ----------------------------------------------------------------

func surface(name: String, meters: float, tint: Color = Color.WHITE, rough: float = 0.9) -> StandardMaterial3D:
	var key := "%s|%s|%s|%s" % [name, meters, tint.to_html(), rough]
	if mats.has(key):
		return mats[key]
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = world._tex(name)
	mat.albedo_color = tint
	mat.roughness = rough
	# World-space triplanar mapping, so neighbouring walls and floor tiles line up with no seams.
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3.ONE / meters
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var normal_path := TEX % (name + "_n")
	if ResourceLoader.exists(normal_path):
		mat.normal_enabled = true
		mat.normal_texture = load(normal_path)
		mat.normal_scale = 0.9
	mats[key] = mat
	return mat

func plain(col: Color, rough: float = 0.9) -> StandardMaterial3D:
	return world._plain_mat(col, rough)

func glow(col: Color, energy: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = energy
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return mat

func wall_mat() -> StandardMaterial3D:
	return surface("cobble_wall", 2.4, Color(0.92, 0.9, 0.86))

func timber_mat() -> StandardMaterial3D:
	return surface("timber_old", 1.4, Color(0.92, 0.86, 0.8))

func floor_mat(at: Vector3) -> StandardMaterial3D:
	if in_kitchen(at):
		return surface("flagstone_old", 3.0, Color(0.95, 0.93, 0.9), 0.85)
	if in_craft(at):
		return surface("timber_old", 2.2, Color(0.86, 0.7, 0.48), 0.72)
	return surface("hardwood_old", 2.6, Color(1.0, 0.96, 0.92), 0.7)

func in_kitchen(at: Vector3) -> bool:
	return at.x > KITCHEN_ROOM.position.x + 0.05 and at.x < KITCHEN_ROOM.end.x and at.z > KITCHEN_ROOM.position.y and at.z < KITCHEN_ROOM.end.y

func in_craft(at: Vector3) -> bool:
	return at.x > CRAFT_ROOM.position.x + 0.05 and at.x < CRAFT_ROOM.end.x and at.z > CRAFT_ROOM.position.y and at.z < CRAFT_ROOM.end.y

func outdoors(at: Vector3) -> bool:
	return at.z < SHOP_ROOM.position.y - 0.1

func _box(parent: Node3D, size: Vector3, at: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return world._add_shape(parent, mesh, at, mat)

func _plane(parent: Node3D, size: Vector2, at: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := PlaneMesh.new()
	mesh.size = size
	return world._add_shape(parent, mesh, at, mat)

func _solid(parent: Node3D, size: Vector3, at: Vector3) -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	shape.shape = bs
	shape.position = at
	body.add_child(shape)
	parent.add_child(body)

# --- the shop room --------------------------------------------------------------

func ground_mat() -> StandardMaterial3D:
	var mat := surface("cobble_road", 2.6, Color(0.82, 0.84, 0.88), 0.32).duplicate() as StandardMaterial3D
	mat.metallic_specular = 0.75
	return mat

func build(shop: Node3D) -> void:
	var root := Node3D.new()
	root.name = "dressing"
	shop.add_child(root)
	var floor_y: float = world.session.DOCK_FLOOR - 0.004
	# Under the floor tiles, so the strip along each wall is boards too, not street.
	_plane(root, SHOP_ROOM.size, Vector3(SHOP_ROOM.get_center().x, floor_y, SHOP_ROOM.get_center().y), surface("hardwood_old", 2.6, Color(1.0, 0.96, 0.92), 0.7))
	_plane(root, KITCHEN_ROOM.size, Vector3(KITCHEN_ROOM.get_center().x, floor_y + 0.001, KITCHEN_ROOM.get_center().y), surface("flagstone_old", 3.0, Color(0.95, 0.93, 0.9), 0.85))
	_plane(root, CRAFT_ROOM.size, Vector3(CRAFT_ROOM.get_center().x, floor_y + 0.001, CRAFT_ROOM.get_center().y), surface("timber_old", 2.2, Color(0.86, 0.7, 0.48), 0.72))
	_street(root)
	_houses(root)
	_rain(root)
	_cobwebs(root)
	_pot_rack(root)

func _street(root: Node3D) -> void:
	var walk := surface("sidewalk_moss", 3.2, Color(0.9, 0.92, 0.9), 0.55)
	var curb := surface("cobble_wall", 1.2, Color(0.62, 0.62, 0.64), 0.6)
	for row in [WALK_NEAR, WALK_FAR]:
		var depth: float = absf(row.x - row.y)
		var mid: float = (row.x + row.y) * 0.5
		_box(root, Vector3(STREET_X * 2.0, 0.07, depth), Vector3(0, 0.0, mid), walk)
	for edge_z in [WALK_NEAR.y, WALK_FAR.x]:
		var inward := -1.0 if edge_z == WALK_NEAR.y else 1.0
		_box(root, Vector3(STREET_X * 2.0, 0.12, 0.22), Vector3(0, 0.02, edge_z + inward * -0.11), curb)
		# Rain runs off into a dark gutter at the foot of each curb.
		var gutter := plain(Color(0.06, 0.07, 0.08), 0.08)
		gutter.metallic_specular = 0.9
		_box(root, Vector3(STREET_X * 2.0, 0.01, 0.3), Vector3(0, 0.006, edge_z + inward * 0.17), gutter)
		var grate := plain(Color(0.12, 0.12, 0.13), 0.5)
		grate.metallic = 0.6
		for gx in [-17.0, -7.0, 5.0, 15.0]:
			var g := _box(root, Vector3(0.7, 0.015, 0.36), Vector3(gx, 0.01, edge_z + inward * 0.2), grate)
			for bar in 5:
				_box(g, Vector3(0.04, 0.02, 0.32), Vector3(-0.28 + float(bar) * 0.14, 0.005, 0), plain(Color(0.03, 0.03, 0.03)))
	# Puddles hold the lamp light.
	# No reflection probes in the compatibility renderer, so an opaque dark disc reads as a hole.
	var puddle := plain(Color(0.26, 0.33, 0.43, 0.32), 0.04)
	puddle.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	puddle.metallic_specular = 1.0
	puddle.render_priority = 1
	var spots := [Vector3(-12, 0, -11.2), Vector3(-3.5, 0, -12.6), Vector3(6.4, 0, -10.8), Vector3(14.5, 0, -13.4), Vector3(-17.5, 0, -14.2), Vector3(1.2, 0, -14.6), Vector3(9.8, 0, -16.8), Vector3(-8.4, 0, -8.6), Vector3(17.4, 0, -8.1), Vector3(-19.5, 0, -17.2)]
	for i in spots.size():
		var at: Vector3 = spots[i]
		var on_walk := at.z > WALK_NEAR.y or at.z < WALK_FAR.x
		var disc := CylinderMesh.new()
		disc.top_radius = 0.5 + float(i % 3) * 0.25
		disc.bottom_radius = disc.top_radius
		disc.height = 0.004
		var p: MeshInstance3D = world._add_shape(root, disc, Vector3(at.x, 0.075 if on_walk else 0.012, at.z), puddle)
		p.scale = Vector3(1.0 + float(i % 2) * 0.6, 1.0, 0.7)
		p.rotation.y = float(i) * 0.9
	for x in [-16.0, -6.0, 4.0, 14.0]:
		_street_lamp(root, Vector3(x, 0.035, WALK_FAR.x - 0.45))
	# A bench, barrels and crates against the houses across the road.
	var props := [["barrel", Vector3(-15.2, 0.035, -18.2)], ["barrel", Vector3(-14.5, 0.035, -18.3)], ["crate", Vector3(-7.4, 0.035, -18.2)], ["crate", Vector3(-6.8, 0.035, -18.1)], ["barrel", Vector3(6.2, 0.035, -18.2)], ["crate", Vector3(16.8, 0.035, -18.2)], ["barrel", Vector3(17.6, 0.035, -18.3)]]
	for row in props:
		var holder := Node3D.new()
		holder.position = row[1]
		holder.rotation.y = float(absi(str(row[1]).hash()) % 628) / 100.0
		root.add_child(holder)
		world._attach_glb(holder, "res://assets/impact/props/%s.glb" % str(row[0]), 0.9 if str(row[0]) == "barrel" else 0.6, "")
		world._fill_missing_textures(holder, world._tex("wood"))
	var bench := Node3D.new()
	bench.position = Vector3(-1.0, 0.035, -18.15)
	root.add_child(bench)
	if not world._attach_glb(bench, world._meshy_path("furniture"), 0.6, "", true, Vector3(1.4, 0.6, 0.5)):
		_box(bench, Vector3(1.4, 0.08, 0.45), Vector3(0, 0.45, 0), timber_mat())

func _street_lamp(root: Node3D, at: Vector3) -> void:
	var iron := plain(Color(0.08, 0.08, 0.09), 0.5)
	iron.metallic = 0.7
	var post := CylinderMesh.new()
	post.top_radius = 0.05
	post.bottom_radius = 0.08
	post.height = 3.2
	world._add_shape(root, post, at + Vector3(0, 1.6, 0), iron)
	_box(root, Vector3(0.36, 0.08, 0.36), at + Vector3(0, 3.24, 0), iron)
	_box(root, Vector3(0.26, 0.4, 0.26), at + Vector3(0, 3.0, 0), glow(Color(1.0, 0.78, 0.45), 1.6))
	var light := OmniLight3D.new()
	light.position = at + Vector3(0, 2.9, 0)
	light.light_color = Color(1.0, 0.76, 0.46)
	light.light_energy = 1.4
	light.omni_range = 8.0
	root.add_child(light)

func lamp_glow(root: Node3D) -> void:
	var light := OmniLight3D.new()
	light.name = "lamp_light"
	light.position = Vector3(0, 1.75, 0)
	light.light_color = Color(1.0, 0.76, 0.46)
	light.light_energy = 1.3
	light.omni_range = 7.0
	root.add_child(light)

func _houses(root: Node3D) -> void:
	lit_mat = glow(Color(1.0, 0.74, 0.4), 1.25)
	dark_mat = plain(Color(0.08, 0.1, 0.13), 0.1)
	dark_mat.metallic_specular = 1.0
	var slate := plain(Color(0.16, 0.18, 0.22), 0.6)
	var n := 0
	for spec in HOUSES:
		var x0 := float(spec["x0"])
		var x1 := float(spec["x1"])
		var w := x1 - x0
		var h := float(spec["h"])
		var cx := (x0 + x1) * 0.5
		var depth := 3.2
		var house := Node3D.new()
		house.name = "house_%d" % n
		house.position = Vector3(cx, 0, FACADE_Z - depth * 0.5)
		# Turned so the local -z side, where the doors and windows go, faces the street.
		house.rotation.y = PI
		root.add_child(house)
		var skin := str(spec["skin"])
		var meters := 1.6 if skin == "brick_old" else 3.0
		_box(house, Vector3(w - 0.06, h, depth), Vector3(0, h * 0.5, 0), surface(skin, meters, Color(0.9, 0.88, 0.86)))
		_solid(house, Vector3(w, h, depth), Vector3(0, h * 0.5, 0))
		var front := depth * 0.5
		# Stone footing and the timber frame of the ground floor.
		_box(house, Vector3(w, 0.5, 0.12), Vector3(0, 0.3, -front - 0.04), surface("cobble_wall", 1.6, Color(0.7, 0.7, 0.7)))
		for post_x in [-w * 0.5 + 0.15, w * 0.5 - 0.15]:
			_box(house, Vector3(0.3, h, 0.16), Vector3(post_x, h * 0.5, -front - 0.05), timber_mat())
		_box(house, Vector3(w, 0.28, 0.2), Vector3(0, 3.3, -front - 0.07), timber_mat())
		if skin == "plaster_old":
			var beams := int(w / 1.9)
			for b in range(1, beams):
				var bx := -w * 0.5 + w * float(b) / float(beams)
				_box(house, Vector3(0.18, h - 3.4, 0.12), Vector3(bx, 3.4 + (h - 3.4) * 0.5, -front - 0.04), timber_mat())
		# Shop window, door and awning on the street.
		var win_w := w * 0.42
		var shop_win := _box(house, Vector3(win_w, 1.6, 0.06), Vector3(-w * 0.16, 1.45, -front - 0.02), lit_mat)
		windows.append({"mesh": shop_win, "seed": n * 97 + 3, "shop": true})
		for mull in 3:
			_box(house, Vector3(0.06, 1.6, 0.08), Vector3(-w * 0.16 - win_w * 0.5 + win_w * float(mull + 1) / 4.0, 1.45, -front - 0.05), timber_mat())
		_box(house, Vector3(win_w + 0.2, 0.12, 0.2), Vector3(-w * 0.16, 0.6, -front - 0.1), timber_mat())
		_box(house, Vector3(1.1, 2.2, 0.08), Vector3(w * 0.28, 1.1, -front - 0.03), surface("timber_old", 1.0, Color(0.55, 0.42, 0.34)))
		_box(house, Vector3(1.1, 0.35, 0.05), Vector3(w * 0.28, 2.45, -front - 0.03), lit_mat)
		var awning := _box(house, Vector3(win_w + 0.5, 0.05, 1.2), Vector3(-w * 0.16, 2.7, -front - 0.6), plain(spec["awning"], 0.8))
		awning.rotation.x = -0.38
		# Upper floors: rows of shuttered windows.
		var floors := int((h - 3.6) / 2.6) + 1
		var cols := maxi(2, int(w / 2.0))
		for f in floors:
			var wy := 4.6 + float(f) * 2.6
			if wy + 0.8 > h - 0.4:
				break
			for c in cols:
				var wx := -w * 0.5 + w * (float(c) + 0.5) / float(cols)
				var glass := _box(house, Vector3(0.8, 1.2, 0.05), Vector3(wx, wy, -front - 0.02), dark_mat)
				windows.append({"mesh": glass, "seed": n * 131 + f * 17 + c * 7, "shop": false})
				_box(house, Vector3(0.95, 0.1, 0.24), Vector3(wx, wy - 0.66, -front - 0.1), timber_mat())
				_box(house, Vector3(0.06, 1.2, 0.07), Vector3(wx, wy, -front - 0.05), timber_mat())
				var shutter := plain((spec["awning"] as Color).darkened(0.2), 0.85)
				for side in [-1.0, 1.0]:
					_box(house, Vector3(0.38, 1.24, 0.05), Vector3(wx + side * 0.62, wy, -front - 0.05), shutter)
		# Eave, roof and a chimney.
		_box(house, Vector3(w + 0.1, 0.3, 0.5), Vector3(0, h - 0.15, -front - 0.15), timber_mat())
		var roof := PrismMesh.new()
		roof.size = Vector3(depth + 0.9, 2.0, w + 0.05)
		var r: MeshInstance3D = world._add_shape(house, roof, Vector3(0, h + 1.0, 0), slate)
		r.rotation.y = PI * 0.5
		if n % 2 == 0:
			_box(house, Vector3(0.6, 1.8, 0.6), Vector3(w * 0.3, h + 1.4, 0.4), surface("brick_old", 1.6, Color(0.7, 0.66, 0.64)))
		var board := _box(house, Vector3(1.5, 0.45, 0.05), Vector3(w * 0.28, 3.0, -front - 0.55), surface("timber_old", 1.0, Color(0.7, 0.55, 0.4)))
		_box(house, Vector3(0.05, 0.05, 0.6), Vector3(w * 0.28, 3.28, -front - 0.3), plain(Color(0.08, 0.08, 0.08)))
		var label := Label3D.new()
		label.text = str(spec["name"])
		label.font_size = 40
		label.pixel_size = 0.0045
		label.modulate = Color(0.96, 0.88, 0.66)
		label.outline_size = 8
		label.outline_modulate = Color(0.1, 0.06, 0.04)
		label.position = Vector3(0, 0, -0.035)
		label.rotation.y = PI
		board.add_child(label)
		var back_label := label.duplicate() as Label3D
		back_label.position = Vector3(0, 0, 0.035)
		back_label.rotation.y = 0.0
		board.add_child(back_label)
		n += 1
	update_windows(true)

func update_windows(force: bool = false) -> void:
	var hour := fmod(float(world.session.game_seconds) / 3600.0, 24.0)
	var share := 0.3
	if hour >= 18.0 or hour < 6.0:
		share = 0.75
	elif hour < 8.0:
		share = 0.45
	for row in windows:
		var mesh: MeshInstance3D = row["mesh"]
		if not is_instance_valid(mesh):
			continue
		var roll := float((int(row["seed"]) * 7919 + 13) % 100) / 100.0
		var on := bool(row["shop"]) or roll < share
		var want: Material = lit_mat if on else dark_mat
		if force or mesh.material_override != want:
			mesh.material_override = want

func _rain(root: Node3D) -> void:
	rain = CPUParticles3D.new()
	rain.name = "rain"
	# Each drop is worked out on the processor every frame; phones get fewer.
	rain.amount = 500 if OS.has_feature("mobile") else 1500
	rain.lifetime = 0.75
	rain.preprocess = 1.0
	rain.position = Vector3(0, 9.5, (SHOP_ROOM.position.y - 0.4 + -STREET_X) * 0.5)
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(STREET_X, 0.5, (STREET_X + SHOP_ROOM.position.y - 0.4) * 0.5)
	rain.direction = Vector3(0.12, -1, 0.05)
	rain.spread = 2.0
	rain.initial_velocity_min = 13.0
	rain.initial_velocity_max = 15.0
	rain.gravity = Vector3(0, -4, 0)
	var drop := QuadMesh.new()
	drop.size = Vector2(0.018, 0.5)
	var drop_mat := StandardMaterial3D.new()
	drop_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drop_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	drop_mat.albedo_color = Color(0.74, 0.8, 0.9, 0.34)
	drop_mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	drop_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	drop.material = drop_mat
	rain.mesh = drop
	root.add_child(rain)
	splash = CPUParticles3D.new()
	splash.name = "splash"
	splash.amount = 260
	splash.lifetime = 0.28
	splash.position = Vector3(0, 0.08, rain.position.z)
	splash.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	splash.emission_box_extents = Vector3(STREET_X, 0.01, rain.emission_box_extents.z)
	splash.direction = Vector3(0, 1, 0)
	splash.spread = 35.0
	splash.initial_velocity_min = 0.6
	splash.initial_velocity_max = 1.4
	splash.gravity = Vector3(0, -9, 0)
	splash.scale_amount_min = 0.5
	splash.scale_amount_max = 1.0
	var dot := QuadMesh.new()
	dot.size = Vector2(0.05, 0.05)
	var dot_mat := drop_mat.duplicate() as StandardMaterial3D
	dot_mat.albedo_color = Color(0.82, 0.88, 0.96, 0.45)
	dot_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	dot.material = dot_mat
	splash.mesh = dot
	root.add_child(splash)

func _cobwebs(root: Node3D) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = load(TEX % "cobweb")
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 1.0
	mat.albedo_color = Color(1, 1, 1, 0.75)
	# Each inner top corner gets a web on both walls, spreading out from the corner.
	var corners := [[Vector2(-7.8, -5.8), 1.0, 1.0], [Vector2(7.8, -5.8), -1.0, 1.0], [Vector2(-7.8, 7.8), 1.0, -1.0], [Vector2(15.8, 0.2), -1.0, 1.0], [Vector2(15.8, 7.8), -1.0, -1.0]]
	var top := 2.6
	for row in corners:
		var c: Vector2 = row[0]
		var sx := float(row[1])
		var sz := float(row[2])
		var quad := QuadMesh.new()
		quad.size = Vector2(0.9, 0.9)
		var faces := [
			[Vector3(sx, 0, 0), Vector3(0, 0, -sz), Vector3(c.x + sx * 0.012, top - 0.45, c.y + sz * 0.45)],
			[Vector3(0, 0, sz), Vector3(-sx, 0, 0), Vector3(c.x + sx * 0.45, top - 0.45, c.y + sz * 0.012)],
		]
		for face in faces:
			var web := MeshInstance3D.new()
			web.mesh = quad
			web.material_override = mat
			# Local -x points at the corner, where the texture's threads start.
			web.transform = Transform3D(Basis(-(face[1] as Vector3), Vector3.UP, face[0]), face[2])
			root.add_child(web)

func _pot_rack(root: Node3D) -> void:
	# Copper pots and drying herbs over the kitchen's south wall.
	var z := 0.36
	var bar := _box(root, Vector3(3.0, 0.08, 0.08), Vector3(12.0, 2.15, z), timber_mat())
	bar.name = "pot_rack"
	for x in [10.6, 13.4]:
		_box(root, Vector3(0.06, 0.22, 0.24), Vector3(x, 2.15, z - 0.1), plain(Color(0.08, 0.08, 0.08)))
	var copper := plain(Color(0.72, 0.4, 0.22), 0.35)
	copper.metallic = 0.8
	var i := 0
	for x in [11.0, 11.7, 12.5]:
		var pot := CylinderMesh.new()
		pot.top_radius = 0.16 - float(i) * 0.02
		pot.bottom_radius = pot.top_radius * 0.85
		pot.height = 0.18
		var p: MeshInstance3D = world._add_shape(root, pot, Vector3(x, 1.78, z + 0.08), copper)
		p.rotation.x = PI * 0.5
		_box(root, Vector3(0.02, 0.22, 0.02), Vector3(x, 2.0, z), plain(Color(0.1, 0.1, 0.1)))
		i += 1
	for x in [13.0, 13.3]:
		var spr := Sprite3D.new()
		spr.texture = world._plant_sprite("herbs")
		if spr.texture != null:
			spr.pixel_size = 0.4 / float(spr.texture.get_height())
		spr.flip_v = true
		spr.position = Vector3(x, 1.88, z + 0.06)
		spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
		spr.double_sided = true
		root.add_child(spr)

# --- per-piece art --------------------------------------------------------------

func build_wall(root: Node3D, piece: Dictionary) -> void:
	var w := float(piece["w"])
	var h := float(piece["h"])
	var d := float(piece["d"])
	_box(root, Vector3(w, h, d), Vector3(0, h * 0.5, 0), wall_mat())
	# Damp moss creeps up the foot of the wall; heavy timbers frame each bay.
	_box(root, Vector3(w + 0.004, 0.34, d + 0.02), Vector3(0, 0.17, 0), surface("cobble_wall", 2.4, Color(0.5, 0.6, 0.42)))
	_box(root, Vector3(w, 0.16, d + 0.06), Vector3(0, 0.42, 0), timber_mat())
	_box(root, Vector3(w + 0.02, 0.22, d + 0.1), Vector3(0, h - 0.11, 0), timber_mat())
	for side in [-1.0, 1.0]:
		_box(root, Vector3(0.24, h, d + 0.08), Vector3(side * (w * 0.5 - 0.12), h * 0.5, 0), timber_mat())

func dress_pieces(shop: Node3D) -> void:
	var root := Node3D.new()
	root.name = "piece_dressing"
	shop.add_child(root)
	torch_lights.clear()
	var session = world.session
	var walls: Array = []
	for piece in session.pieces:
		if str(piece.get("area", "")) == "shop" and str(piece["kind"]) in ["wall", "door", "window", "impossible_door"]:
			walls.append(piece)
	_join_walls(root, walls)
	_torches(root, walls, session)
	var door: Dictionary = session.get_piece(str(session.front_door_id))
	if not door.is_empty():
		var mat := surface("timber_old", 0.5, Color(0.62, 0.48, 0.32), 1.0)
		_box(root, Vector3(1.3, 0.014, 0.75), (door["pos"] as Vector3) + Vector3(0, session.DOCK_FLOOR + 0.007, 0.75), mat)

func _rect_of(piece: Dictionary) -> Rect2:
	var pos: Vector3 = piece["pos"]
	var hw := float(piece["w"]) * 0.5
	var hd := float(piece["d"]) * 0.5
	if int(piece.get("rot", 0)) % 2 == 1:
		var swap := hw
		hw = hd
		hd = swap
	return Rect2(pos.x - hw, pos.z - hd, hw * 2.0, hd * 2.0)

func _contains(r: Rect2, p: Vector2, pad: float) -> bool:
	return p.x >= r.position.x - pad and p.x <= r.end.x + pad and p.y >= r.position.y - pad and p.y <= r.end.y + pad

# Walls are fixed two-metre bays, so corners and doorways leave gaps. Each open
# end of a wall reaches along its line to the next wall and fills the gap with stone.
func _join_walls(root: Node3D, walls: Array) -> void:
	var made := {}
	for a in walls:
		if str(a["kind"]) != "wall":
			continue
		var along_x := int(a.get("rot", 0)) % 2 == 0
		var axis := Vector2(1, 0) if along_x else Vector2(0, 1)
		var c := Vector2((a["pos"] as Vector3).x, (a["pos"] as Vector3).z)
		var half := float(a["w"]) * 0.5
		var thick := float(a["d"])
		var h := float(a["h"])
		for dir in [-1.0, 1.0]:
			var end: Vector2 = c + axis * half * dir
			var joined := false
			for b in walls:
				if b == a:
					continue
				if _contains(_rect_of(b), end, 0.06):
					joined = true
					break
			if joined:
				continue
			var best := 1.6
			var reach := 0.0
			for b in walls:
				if b == a:
					continue
				var r := _rect_of(b)
				for step in range(1, 33):
					var s := float(step) * 0.05
					if s >= best:
						break
					if _contains(r, end + axis * dir * s, 0.0):
						var b_along_x := int(b.get("rot", 0)) % 2 == 0
						var through := 0.0
						if b_along_x != along_x:
							through = r.size.x if along_x else r.size.y
						best = s
						reach = s + through
						break
			if reach <= 0.0:
				continue
			var from: Vector2 = end
			var to: Vector2 = end + axis * dir * reach
			var key := "%d,%d,%d,%d" % [roundi(minf(from.x, to.x) * 20), roundi(minf(from.y, to.y) * 20), roundi(maxf(from.x, to.x) * 20), roundi(maxf(from.y, to.y) * 20)]
			if made.has(key):
				continue
			made[key] = true
			var mid: Vector2 = (from + to) * 0.5
			var size := Vector3(reach if along_x else thick, h, thick if along_x else reach)
			var join := Node3D.new()
			join.name = "join_%d" % made.size()
			join.position = Vector3(mid.x, 0, mid.y)
			root.add_child(join)
			_box(join, size, Vector3(0, h * 0.5, 0), wall_mat())
			_box(join, Vector3(size.x + 0.08, 0.22, size.z + 0.08), Vector3(0, h - 0.11, 0), timber_mat())
			_box(join, Vector3(size.x + 0.02, 0.34, size.z + 0.02), Vector3(0, 0.17, 0), surface("cobble_wall", 2.4, Color(0.5, 0.6, 0.42)))
			var post_at: Vector2 = to - axis * dir * minf(0.13, reach * 0.5)
			_box(join, Vector3(0.28 if along_x else thick + 0.1, h, thick + 0.1 if along_x else 0.28), Vector3(post_at.x - mid.x, h * 0.5, post_at.y - mid.y), timber_mat())
			_solid(join, size, Vector3(0, h * 0.5, 0))

func _indoor(session, p: Vector2) -> bool:
	if p.y < SHOP_ROOM.position.y:
		return false
	for piece in session.pieces:
		if str(piece.get("area", "")) != "shop" or str(piece.get("kind", "")) != "floor":
			continue
		if _contains(_rect_of(piece), p, 0.0):
			return true
	return false

func _torches(root: Node3D, walls: Array, session) -> void:
	var placed: Array = []
	var avoid: Array = []
	for piece in session.pieces:
		if str(piece.get("area", "")) == "shop" and str(piece.get("kind", "")) in ["fireplace", "door", "impossible_door", "shelf", "short_shelf", "storage", "stove"]:
			avoid.append(Vector2((piece["pos"] as Vector3).x, (piece["pos"] as Vector3).z))
	avoid.append(Vector2(12.0, 0.2))
	avoid.append(Vector2(session.switch_pos.x, session.switch_pos.z))
	var sorted := walls.duplicate()
	sorted.sort_custom(func(a, b):
		var pa: Vector3 = a["pos"]
		var pb: Vector3 = b["pos"]
		return pa.z * 100.0 + pa.x < pb.z * 100.0 + pb.x
	)
	for piece in sorted:
		if str(piece["kind"]) != "wall":
			continue
		var pos: Vector3 = piece["pos"]
		var along_x := int(piece.get("rot", 0)) % 2 == 0
		var normal := Vector2(0, 1) if along_x else Vector2(1, 0)
		var c := Vector2(pos.x, pos.z)
		var off := float(piece["d"]) * 0.5
		var face := Vector2.ZERO
		for dir in [1.0, -1.0]:
			if _indoor(session, c + normal * dir * (off + 1.2)):
				face = normal * dir
				break
		if face == Vector2.ZERO:
			continue
		var spot := c + face * off
		var crowded := false
		for other in placed:
			if (other as Vector2).distance_to(spot) < TORCH_GAP:
				crowded = true
		for other in avoid:
			if (other as Vector2).distance_to(spot + face * 0.5) < 1.6:
				crowded = true
		if crowded:
			continue
		placed.append(spot)
		_torch(root, Vector3(spot.x, 0, spot.y), Vector3(face.x, 0, face.y))

func _torch(root: Node3D, at: Vector3, face: Vector3) -> void:
	var holder := Node3D.new()
	holder.name = "torch_%d" % torch_lights.size()
	holder.position = at + Vector3(0, 1.85, 0)
	root.add_child(holder)
	holder.rotation.y = atan2(-face.x, -face.z)
	var iron := plain(Color(0.1, 0.09, 0.08), 0.5)
	iron.metallic = 0.6
	_box(holder, Vector3(0.16, 0.24, 0.04), Vector3(0, 0, -0.02), iron)
	_box(holder, Vector3(0.04, 0.04, 0.22), Vector3(0, -0.04, -0.12), iron)
	var stick := CylinderMesh.new()
	stick.top_radius = 0.035
	stick.bottom_radius = 0.025
	stick.height = 0.42
	var s: MeshInstance3D = world._add_shape(holder, stick, Vector3(0, 0.08, -0.22), timber_mat())
	s.rotation.x = -0.35
	var cup := CylinderMesh.new()
	cup.top_radius = 0.07
	cup.bottom_radius = 0.045
	cup.height = 0.09
	world._add_shape(holder, cup, Vector3(0, 0.28, -0.29), iron)
	var outer := SphereMesh.new()
	outer.radius = 0.075
	outer.height = 0.26
	var f1: MeshInstance3D = world._add_shape(holder, outer, Vector3(0, 0.42, -0.29), glow(Color(1.0, 0.45, 0.12), 2.4))
	var inner := SphereMesh.new()
	inner.radius = 0.045
	inner.height = 0.14
	world._add_shape(f1, inner, Vector3(0, -0.03, 0), glow(Color(1.0, 0.86, 0.45), 3.0))
	var light := OmniLight3D.new()
	light.position = Vector3(0, 0.45, -0.4)
	light.light_color = Color(1.0, 0.62, 0.3)
	light.light_energy = 1.1
	light.omni_range = 5.0
	light.omni_attenuation = 1.3
	holder.add_child(light)
	flames.append(f1)
	torch_lights.append(light)

func build_fireplace(root: Node3D, piece: Dictionary) -> void:
	var w := float(piece["w"])
	var h := float(piece["h"])
	var d := float(piece["d"])
	var stone := surface("cobble_wall", 1.6, Color(0.82, 0.78, 0.74))
	var soot := plain(Color(0.05, 0.04, 0.04), 1.0)
	var floor_y: float = world.session.DOCK_FLOOR
	# Front is local -z, the room side.
	_box(root, Vector3(w + 0.5, 0.14, d + 0.7), Vector3(0, floor_y + 0.07, -0.3), surface("flagstone_old", 1.4, Color(0.8, 0.78, 0.76)))
	var opening := w - 1.1
	for side in [-1.0, 1.0]:
		_box(root, Vector3(0.55, 1.3, d), Vector3(side * (w * 0.5 - 0.275), 0.14 + 0.65, 0), stone)
	_box(root, Vector3(w, 0.4, d), Vector3(0, 1.64, 0), stone)
	_box(root, Vector3(opening, 1.3, 0.12), Vector3(0, 0.79, d * 0.5 - 0.1), soot)
	_box(root, Vector3(opening, 0.02, d - 0.15), Vector3(0, 0.15, 0.05), soot)
	_box(root, Vector3(w + 0.36, 0.16, d * 0.5 + 0.2), Vector3(0, 1.92, -d * 0.25 - 0.06), timber_mat())
	_box(root, Vector3(w * 0.78, h + 0.9 - 2.0, d * 0.78), Vector3(0, 2.0 + (h + 0.9 - 2.0) * 0.5, d * 0.11), stone)
	_box(root, Vector3(w * 0.82, 0.18, d * 0.82), Vector3(0, h + 0.9, d * 0.11), timber_mat())
	for i in 3:
		var wood := CylinderMesh.new()
		wood.top_radius = 0.07
		wood.bottom_radius = 0.08
		wood.height = opening * 0.8
		var l: MeshInstance3D = world._add_shape(root, wood, Vector3(0, 0.24 + float(i / 2) * 0.12, 0.08 - float(i % 2) * 0.17 + float(i / 2) * 0.08), surface("timber_old", 0.6, Color(0.5, 0.36, 0.26)))
		l.rotation.z = PI * 0.5
		l.rotation.y = -0.15 + float(i) * 0.15
	var fire := Node3D.new()
	fire.name = "fire"
	fire.position = Vector3(0, 0.3, 0.02)
	root.add_child(fire)
	for j in 5:
		var tongue := CylinderMesh.new()
		tongue.top_radius = 0.0
		tongue.bottom_radius = 0.12 - float(j % 2) * 0.03
		tongue.height = 0.45 + float(j % 3) * 0.12
		var fx := -opening * 0.32 + opening * 0.64 * float(j) / 4.0
		var col := Color(1.0, 0.42, 0.1) if j % 2 == 0 else Color(1.0, 0.72, 0.25)
		var t: MeshInstance3D = world._add_shape(fire, tongue, Vector3(fx, tongue.height * 0.5, -0.02 * float(j % 2)), glow(col, 2.6))
		flames.append(t)
	var embers := CPUParticles3D.new()
	embers.amount = 26
	embers.lifetime = 1.6
	embers.position = Vector3(0, 0.35, 0.05)
	embers.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	embers.emission_box_extents = Vector3(opening * 0.35, 0.05, 0.12)
	embers.direction = Vector3(0, 1, 0)
	embers.spread = 18.0
	embers.initial_velocity_min = 0.4
	embers.initial_velocity_max = 0.9
	embers.gravity = Vector3(0, 0.2, 0)
	var spark := SphereMesh.new()
	spark.radius = 0.012
	spark.height = 0.024
	spark.material = glow(Color(1.0, 0.6, 0.2), 3.0)
	embers.mesh = spark
	root.add_child(embers)
	var light := OmniLight3D.new()
	light.position = Vector3(0, 0.7, -0.7)
	light.light_color = Color(1.0, 0.56, 0.24)
	light.light_energy = 2.2
	light.omni_range = 8.0
	root.add_child(light)
	hearths.append(light)
	# Candles and a jar on the mantel, and the old rug in front.
	for cx in [-w * 0.42, w * 0.42]:
		var candle := CylinderMesh.new()
		candle.top_radius = 0.03
		candle.bottom_radius = 0.03
		candle.height = 0.2
		world._add_shape(root, candle, Vector3(cx, 2.1, -d * 0.3), plain(Color(0.92, 0.88, 0.76), 0.7))
		var flick := SphereMesh.new()
		flick.radius = 0.018
		flick.height = 0.05
		flames.append(world._add_shape(root, flick, Vector3(cx, 2.23, -d * 0.3), glow(Color(1.0, 0.8, 0.4), 3.0)))
	var jar := CylinderMesh.new()
	jar.top_radius = 0.07
	jar.bottom_radius = 0.09
	jar.height = 0.22
	world._add_shape(root, jar, Vector3(w * 0.2, 2.11, -d * 0.3), plain(Color(0.3, 0.42, 0.36), 0.3))
	var rug_mat := StandardMaterial3D.new()
	rug_mat.albedo_texture = load(TEX % "rug_old")
	rug_mat.roughness = 1.0
	_plane(root, Vector2(2.8, 1.75), Vector3(0, floor_y + 0.008, -d * 0.5 - 0.7 - 0.95), rug_mat)

func reset_flames() -> void:
	flames.clear()
	hearths.clear()

func tick(delta: float, in_shop: bool) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for i in flames.size():
		var f: MeshInstance3D = flames[i]
		if not is_instance_valid(f):
			continue
		var k := 1.0 + 0.16 * sin(t * 11.0 + float(i) * 1.7) + 0.09 * sin(t * 23.0 + float(i) * 0.6)
		f.scale = Vector3(1.0 / sqrt(k), k, 1.0 / sqrt(k))
	for i in torch_lights.size():
		var l: OmniLight3D = torch_lights[i]
		if is_instance_valid(l):
			l.light_energy = 1.05 + 0.18 * sin(t * 9.0 + float(i) * 2.1) + 0.08 * sin(t * 21.0 + float(i))
	for i in hearths.size():
		var h: OmniLight3D = hearths[i]
		if is_instance_valid(h):
			h.light_energy = 2.1 + 0.35 * sin(t * 7.0) + 0.2 * sin(t * 17.0 + 1.3)
	window_t -= delta
	if window_t <= 0.0:
		window_t = 2.0
		update_windows()
	if not in_shop:
		flash_t = 0.0
		return
	# Now and then lightning flickers over the street, twice in quick succession.
	flash_cd -= delta
	if flash_cd <= 0.0:
		flash_cd = flash_rng.randf_range(28.0, 75.0)
		flash_t = 0.45
	var bright := 0.0
	if flash_t > 0.0:
		flash_t -= delta
		if flash_t > 0.33 or (flash_t > 0.08 and flash_t < 0.18):
			bright = 1.0
	world.env.background_color = sky_rest.lerp(Color(0.62, 0.66, 0.78), bright)
	world.sun.light_energy = 0.55 + bright * 1.8
