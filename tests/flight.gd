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

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	for level in range(game.Levels.FIRST_FLIGHT, game.Levels.FIRST_DIVE) + range(game.Levels.FIRST_GUSTS, game.Levels.FIRST_GUSTS + 5):
		game.lives = 3
		game.start_level(level)
		var flight = game.flight
		Input.action_press("right")
		var boarded := false
		for i in range(3000):
			await physics_frame
			if game.mode != "playing": break
			if not flight.mounted: continue
			boarded = true
			var target: float = flight.gates.back()[1]
			for gate in flight.gates:
				if game.player.position.x < gate[0] + 135:
					target = gate[1]
					break
			Input.action_release("fly_up")
			Input.action_release("fly_down")
			var difference: float = target - game.player.position.y
			if difference < -10: Input.action_press("fly_up")
			if difference > 10: Input.action_press("fly_down")
		Input.action_release("right")
		Input.action_release("fly_up")
		Input.action_release("fly_down")
		print("FLIGHT ", level + 1, " boarded=", boarded, " landed=", flight.landed, " gems=", game.gems_collected, " hearts=", game.hearts)
		check(boarded and flight.landed and flight.checkpoint_passed and game.mode == "won", "End-to-end flight failed")
		check(game.gems_collected == 3 and game.lives > 0, "Clean route or optional gems failed")

	game.lives = 3
	game.start_level(game.Levels.FIRST_FLIGHT)
	var flight = game.flight
	game.player.position.x = flight.LAUNCH_X
	await frames(8)
	check(flight.mounted, "Plane boards nearby")
	game.show_pause()
	var paused_pos: Vector2 = game.player.position
	await frames(30)
	check(game.player.position == paused_pos, "Pause freezes flight")
	game.resume()
	game.player.position = Vector2(flight.flight_checkpoint_x(), 336)
	await frames(2)
	check(flight.checkpoint_passed, "Air checkpoint activated")
	var obstacle: Vector2 = flight.flyers[0].node.position
	game.player.position = obstacle
	await frames(2)
	check(game.hearts == 2, "Flying obstacle damages the aircraft")
	game.hurt(true)
	check(game.lives == 2 and flight.mounted and game.player.position.is_equal_approx(game.checkpoint), "Checkpoint respawns the pilot aboard")

	var old := ConfigFile.new()
	old.set_value("game", "schema", 3)
	old.set_value("game", "unlocked", 12)
	old.set_value("game", "completed", true)
	old.set_value("game", "total_gems", 20)
	old.save(game.save_path)
	game.load_progress()
	check(game.unlocked == 13 and game.total_gems == 20 and not game.completed, "Existing completed campaign unlocks flight")
	DirAccess.remove_absolute(game.save_path)
	for node in game.get_children():
		if node is AudioStreamPlayer: node.stop()
	await create_timer(0.2).timeout
	game.queue_free()
	await process_frame
	print("FLIGHT failures: ", failed)
	quit(1 if failed else 0)
