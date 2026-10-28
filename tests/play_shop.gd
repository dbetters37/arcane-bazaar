extends SceneTree

## Plays the shop the way a person would: order the meadow fixtures, unpack them,
## open the front-door light, and run days until the cash profit is known.

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	var session_script = load("res://scripts/sim/session.gd")
	var shop = session_script.new()
	if shop.new_game("kitsune") != "ok":
		print("PLAY fail new game")
		quit(1)
		return
	var start_gold: int = int(shop.ledger.gold)
	var orders: Array = [
		["sigil_wood", "meadow", Vector3(18, 0, 16)],
		["sawmill", "meadow", Vector3(10, 0, 6)],
		["bench", "meadow", Vector3(10, 0, 12)],
	]
	for order in orders:
		var bought: Dictionary = shop.order_box(str(order[0]), 1)
		if not bool(bought.get("ok", false)):
			print("PLAY order failed ", order[0], " ", bought.get("error", ""))
			quit(1)
			return
		if shop.grab_box(str(bought["id"])) != "ok":
			print("PLAY grab failed ", order[0])
			quit(1)
			return
		var placed: Dictionary = shop.place_from_box(str(bought["id"]), str(order[1]), order[2], 0, 0)
		if not bool(placed.get("ok", false)):
			print("PLAY place failed ", order[0], " ", placed.get("error", ""))
			quit(1)
			return
	for i in range(90):
		shop.tick(1.0)
	var day10 := 0
	var best := -999999
	var reached := 0
	for day in range(1, 16):
		if shop.start_day() != "ok":
			print("PLAY could not start day ", day)
			quit(1)
			return
		var guard := 0
		while shop.day_running and guard < 5000:
			shop.tick(1.0)
			guard += 1
			if int(shop.grants_pending) > 0 and not shop.owned.has("oni"):
				shop.choose_spirit("oni")
		var profit: int = int(shop.ledger.gold) - start_gold
		if profit > best:
			best = profit
		reached = day
		var sold := 0
		for key in shop.stats["sold"].keys():
			sold += int(shop.stats["sold"][key])
		print("DAY %d gold %d profit %d sold %d charms %d clock %.2f ticks %d" % [
			day,
			shop.ledger.gold,
			profit,
			sold,
			int(shop.stats["crafted"].get("wooden_charm", 0)),
			shop.hour(),
			guard,
		])
		if day == 10:
			day10 = profit
		if day >= 10 and profit >= 500:
			break
	print("PLAY_RESULT day10=%d best=%d days=%d gold=%d earned=%d spent=%d" % [
		day10, best, reached, shop.ledger.gold, shop.gold_earned, shop.gold_spent,
	])
	quit(0)
