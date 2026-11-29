extends SceneTree

var game: Node
var failed := 0

func _initialize() -> void:
	call_deferred("run")

func frames(count: int) -> void:
	for i in range(count): await physics_frame

func walk_to(x: float) -> void:
	Input.action_press("right")
	for i in range(180):
		await physics_frame
		if game.player.position.x >= x: break
	Input.action_release("right")

func run() -> void:
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	for level in range(game.Levels.FIRST_FLIGHT):
		game.start_level(level)
		var gems: Array = game.pickups.filter(func(item): return item.gem)
		for gem in gems:
			var shelves: Array
			if level < 3:
				var end := floori(gem.origin.x / 64.0)
				var tile := 6 if end < 20 else (23 if end < 40 else 43)
				shelves = [[tile, 528, 5], [tile + 6, 448, 3]]
			else:
				var all_shelves: Array = game.course.data.shelves
				var goal := floori(gem.origin.x / 64.0)
				for shelf in all_shelves:
					if not shelves.is_empty() and shelf[1] >= shelves.back()[1]: shelves.clear()
					shelves.append(shelf)
					if goal >= shelf[0] and goal < shelf[0] + shelf[2]: break
			var first: Array = shelves[0]
			var p = game.player
			if first[1] == 448:
				var lift = game.course.lifts.filter(func(item): return absf(item.origin.x - first[0] * 64) < 150)[0]
				var center: float = lift.origin.x
				p.position = Vector2(center - 140, 550)
				p.velocity = Vector2.ZERO
				await frames(40)
				for frame in range(360):
					if lift.body.position.y >= 548: break
					await physics_frame
				Input.action_press("jump")
				await walk_to(center)
				Input.action_release("jump")
				await frames(35)
				var riding := false
				for frame in range(360):
					await physics_frame
					if p.is_on_floor() and absf(p.position.y + 34 - lift.body.position.y) < 4 and lift.body.position.y < 435:
						riding = true
						break
				if not riding:
					print("FAIL: lift boarding on trail ", level + 1)
					failed += 1
				Input.action_press("jump")
				await walk_to(first[0] * 64 + 60)
			else:
				p.position = Vector2(first[0] * 64 + 40, 554)
				p.velocity = Vector2.ZERO
				await frames(35)
				Input.action_press("jump")
			await frames(55)
			Input.action_release("jump")
			for i in range(1, shelves.size()):
				var prev: Array = shelves[i - 1]
				await walk_to((prev[0] + prev[2]) * 64 - 40)
				Input.action_press("jump")
				await walk_to(shelves[i][0] * 64 + 68)
				await frames(45)
				Input.action_release("jump")
			await walk_to(gem.origin.x)
			await frames(5)
			print("GEM trail ", level + 1, " at ", gem.origin.x, " collected=", gem.taken)
			if not gem.taken: failed += 1
	for child in game.get_children():
		if child is AudioStreamPlayer: child.stop()
	await frames(15)
	game.queue_free()
	await process_frame
	print("BONUS ROUTE failures: ", failed)
	quit(1 if failed else 0)
