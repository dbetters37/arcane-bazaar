extends SceneTree

# Run against an exported pack, from a directory that is not this project:
#   godot --headless --path /tmp/blank --main-pack build.pck -s res://tests/pack_probe.gd
# file_exists stays false in a real pack. The characters still have to attach.

func _init() -> void:
	call_deferred("_go")

func _go() -> void:
	var world_script: GDScript = load("res://scripts/presentation/world.gd")
	var world: Node = world_script.new()
	var cases: Array = [
		["res://assets/impact/characters/shaman.glb", 1.7, 0.4, 3.0],
		["res://assets/impact/characters/grace.glb", 1.65, 0.4, 3.0],
		["res://assets/spirits/kitsune.glb", 1.15, 0.15, 8.0],
	]
	var failed := false
	for row in cases:
		var path := str(row[0])
		var root := Node3D.new()
		var attached: bool = bool(world.call("_attach_glb", root, path, float(row[1]), "Idle"))
		var model := root.get_node_or_null("model")
		var scale_y := -1.0
		if model is Node3D:
			scale_y = (model as Node3D).scale.y
		var meshes := _mesh_count(model)
		var tex := _has_albedo(model)
		var on_disk := FileAccess.file_exists(path)
		var sane := scale_y >= float(row[2]) and scale_y <= float(row[3])
		print("PACK ", path.get_file(), " disk=", on_disk, " attached=", attached, " meshes=", meshes, " tex=", tex, " scale=", scale_y)
		if on_disk or not attached or meshes < 1 or not tex or not sane:
			failed = true
		root.free()
	world.free()
	if failed:
		print("PACK_FAIL")
		quit(1)
		return
	print("PACK_DONE")
	quit(0)

func _has_albedo(node: Node) -> bool:
	if node == null:
		return false
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s in mi.mesh.get_surface_count():
				var mat := mi.get_active_material(s)
				if mat is StandardMaterial3D and (mat as StandardMaterial3D).albedo_texture != null:
					return true
	for child in node.get_children():
		if _has_albedo(child):
			return true
	return false

func _mesh_count(node: Node) -> int:
	if node == null:
		return 0
	var n := 0
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		n += 1
	for child in node.get_children():
		n += _mesh_count(child)
	return n
