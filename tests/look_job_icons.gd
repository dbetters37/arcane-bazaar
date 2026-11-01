extends SceneTree

# Every job badge in a row, large, in job menu order. Writes /tmp/job_icons<UI_TAG>.png.

func _init() -> void:
	var icons = preload("res://scripts/presentation/job_icons.gd").new()
	var jobs := ["shopkeep", "restock", "forage", "cook", "farm", "harvest", "mine", "haul", "craft", "research", "none"]
	var sheet := Image.create(72 * jobs.size(), 72, false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.3, 0.27, 0.25))
	for i in jobs.size():
		var img: Image = icons.texture_for(jobs[i]).get_image()
		sheet.blend_rect(img, Rect2i(0, 0, 64, 64), Vector2i(i * 72 + 4, 4))
	var path := "/tmp/job_icons%s.png" % OS.get_environment("UI_TAG")
	sheet.save_png(path)
	print("saved ", path)
	quit(0)
