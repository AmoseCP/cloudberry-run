extends SceneTree

var failures := 0
func _initialize() -> void:
	call_deferred("run")

func frames(n: int) -> void:
	for i in range(n): await physics_frame

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func steer(target: float, actual: float) -> void:
	Input.action_release("fly_up")
	Input.action_release("fly_down")
	if target < actual - 5: Input.action_press("fly_up")
	if target > actual + 5: Input.action_press("fly_down")

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	for level in range(game.Levels.FIRST_CITY, game.Levels.FIRST_JOURNEY) + range(game.Levels.FIRST_CURVES, game.Levels.FIRST_CURVES + 5):
		game.lives = 3
		game.start_level(level)
		var city = game.city
		var boarded := false
		Input.action_press("right")
		for frame in range(4200):
			await physics_frame
			if game.mode != "playing": break
			if not city.driving: continue
			boarded = true
			var x: float = game.player.position.x
			var lane: float = city.LANES[1]
			var collecting := false
			for gem in city.gem_lanes:
				if x >= gem.x - 260 and x <= gem.x + 28:
					lane = gem.y
					collecting = true
					break
			if not collecting:
				for traffic in city.traffic:
					var delta: Vector2 = traffic.node.position - Vector2(x, lane)
					if delta.x > -65 and delta.x < 210 and absf(delta.y) < 25:
						lane = city.LANES[2] if lane == city.LANES[1] else city.LANES[0]
			var brake := false
			for turn in city.turns:
				if x >= turn[0] - 95 and x <= turn[0] + turn[1] and city.speed > turn[2] - 18:
					brake = true
			if brake:
				Input.action_release("right")
				Input.action_press("left")
			else:
				Input.action_release("left")
				Input.action_press("right")
			steer(lane, game.player.position.y)
		Input.action_release("right")
		Input.action_release("left")
		Input.action_release("fly_up")
		Input.action_release("fly_down")
		print("CITY ", level + 1, " boarded=", boarded, " arrived=", city.arrived, " gems=", game.gems_collected, " lives=", game.lives)
		check(boarded and city.arrived and city.checkpoint_passed and game.mode == "won", "City trail did not finish")
		check(city.crossed == city.intersections.size(), "Did not clear all intersections")
		check(game.gems_collected == 3, "City route missed a gem")

	game.lives = 3
	game.start_level(game.Levels.FIRST_CITY)
	var city = game.city
	game.player.position.x = city.CAR_START
	await frames(3)
	check(city.driving, "Player boards the car")
	Input.action_press("right")
	await frames(20)
	Input.action_release("right")
	var moving_speed: float = city.speed
	Input.action_press("left")
	await frames(8)
	Input.action_release("left")
	check(city.speed < moving_speed * 0.6, "Brake slows car")
	city.time = 0
	game.player.position.x = city.stop_line(0) - 10
	Input.action_press("right")
	await frames(30)
	check(city.crossed == 0 and game.player.position.x <= city.stop_line(0) and city.speed == 0, "Red light stops car before line")
	city.time = 7
	await frames(10)
	check(city.crossed == 0, "Amber also stops traffic")
	city.time = 3.3
	await frames(20)
	Input.action_release("right")
	check(city.crossed == 1 and game.player.position.x > city.stop_line(0), "Green opens intersection")
	game.player.position.x = city.checkpoint_x()
	await frames(3)
	check(city.checkpoint_passed, "Road checkpoint active")
	game.show_pause()
	var stopped_clock: float = city.time
	await frames(30)
	check(city.time == stopped_clock, "Pause freezes traffic and lights")
	game.resume()
	game.hurt(true)
	check(game.lives == 2 and city.driving and game.player.position == game.checkpoint, "Road checkpoint respawns driver")

	var old := ConfigFile.new()
	old.set_value("game", "schema", 5)
	old.set_value("game", "unlocked", 22)
	old.set_value("game", "completed", true)
	old.save(game.save_path)
	game.load_progress()
	check(game.unlocked == game.Levels.FIRST_CITY and not game.completed, "Existing completed campaign unlocks the city")
	DirAccess.remove_absolute(game.save_path)
	for node in game.get_children():
		if node is AudioStreamPlayer: node.stop()
	await create_timer(0.2).timeout
	game.queue_free()
	await process_frame
	print("CITY failures: ", failures)
	quit(1 if failures else 0)
