extends SceneTree

var failed := 0
func _initialize() -> void:
	call_deferred("run")

func frames(n: int) -> void:
	for i in range(n): await physics_frame

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failed += 1

func set_depth(target: float, actual: float) -> void:
	Input.action_release("fly_up")
	Input.action_release("fly_down")
	if target - actual < -9: Input.action_press("fly_up")
	if target - actual > 9: Input.action_press("fly_down")

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	for level in range(game.Levels.FIRST_DIVE, game.Levels.FIRST_CITY) + range(game.Levels.FIRST_TIDES, game.Levels.FIRST_TIDES + 5):
		game.lives = 3
		game.start_level(level)
		var dive = game.dive
		var entered := false
		Input.action_press("right")
		for frame in range(4200):
			await physics_frame
			if game.mode != "playing": break
			if not dive.swimming: continue
			entered = true
			var x: float = game.player.position.x
			var target := 262.0
			for pearl in dive.route:
				if x >= pearl[0] - 440 and x <= pearl[0] + 65:
					target = pearl[1]
					break
			if x > dive.exit_x - 200: target = 360
			var adjust_depth := false
			for pearl in dive.route:
				if not dive.jets.is_empty() and x >= pearl[0] - 115 and x <= pearl[0] and absf(pearl[1] - game.player.position.y) > 32:
					adjust_depth = true
					break
			if adjust_depth: Input.action_release("right")
			else: Input.action_press("right")
			set_depth(target, game.player.position.y)
		Input.action_release("right")
		Input.action_release("fly_up")
		Input.action_release("fly_down")
		print("DIVE ", level + 1, " entered=", entered, " landed=", dive.landed, " pearls=", game.gems_collected, " lives=", game.lives)
		check(entered and dive.landed and dive.checkpoint_passed and game.mode == "won", "Water trail did not finish")
		check(game.gems_collected == 3, "Pearl route missed a collectible")

	game.lives = 3
	game.start_level(game.Levels.FIRST_DIVE)
	var dive = game.dive
	var fish: Dictionary = dive.creatures[0]
	var shrimp: Dictionary = dive.creatures[1]
	var crab: Dictionary = dive.creatures.back()
	var fish_start: Vector2 = fish.node.position
	var shrimp_start: Vector2 = shrimp.node.position
	var crab_start: Vector2 = crab.node.position
	await frames(50)
	check(fish.node.position.distance_to(fish_start) > 15, "Fish actually swim")
	check(shrimp.node.position.distance_to(shrimp_start) > 15, "Shrimp actually swim")
	check(crab.node.position.y == crab_start.y and absf(crab.node.position.x - crab_start.x) > 10, "Crabs crawl along the seabed")
	game.player.position = fish.node.position
	await frames(3)
	check(dive.swimming and game.hearts == 2, "Swimmer takes damage on contact")
	game.player.position = Vector2(dive.checkpoint_x(), 375)
	await frames(3)
	game.show_pause()
	var paused: Vector2 = fish.node.position
	await frames(25)
	check(fish.node.position == paused, "Pause freezes marine animals")
	game.resume()
	game.hurt(true)
	check(game.lives == 2 and dive.swimming and game.player.position == game.checkpoint, "Underwater checkpoint restores the swimmer")

	var old := ConfigFile.new()
	old.set_value("game", "schema", 4)
	old.set_value("game", "unlocked", 17)
	old.set_value("game", "completed", true)
	old.save(game.save_path)
	game.load_progress()
	check(game.unlocked == game.Levels.FIRST_DIVE and not game.completed, "Existing completed campaign unlocks the first dive")
	DirAccess.remove_absolute(game.save_path)
	for node in game.get_children():
		if node is AudioStreamPlayer: node.stop()
	await create_timer(0.2).timeout
	game.queue_free()
	await process_frame
	print("DIVE failures: ", failed)
	quit(1 if failed else 0)
