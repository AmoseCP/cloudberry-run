extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func corridor_inputs(game) -> Array:
	var pressed := ["right", "run"]
	for gem in game.expedition.gem_ledges:
		var dx: float = gem.x - game.player.position.x
		if dx < 75 and dx > -20: pressed.append("jump")
	return pressed

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var failed := 0
	var first: int = game.Levels.FIRST_EXPEDITION
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--from="): first = maxi(first, int(arg.trim_prefix("--from=")) - 1)
	var actions := ["right", "left", "fly_up", "fly_down", "jump", "run", "fire"]
	for level in range(first, game.Levels.FIRST_EXPERT):
		game.lives = 3
		game.start_level(level)
		var expedition = game.expedition
		var restored := false
		for frame in range(4000):
			await physics_frame
			if game.mode != "playing": break
			if game.checkpoint_active and not restored:
				game.hurt(true)
				restored = game.player.position == game.checkpoint and game.lives == 2
			var pressed: Array = expedition.controller.pilot() if expedition.active else corridor_inputs(game)
			for action in actions:
				if action in pressed:
					if not Input.is_action_pressed(action): Input.action_press(action)
				elif Input.is_action_pressed(action):
					Input.action_release(action)
		for action in actions:
			Input.action_release(action)
		var passed: bool = game.mode == "won" and game.gems_collected == 3 and restored
		if expedition.time_trial: passed = passed and float(game.expedition_times.get(str(level), 0)) > 0
		print("EXPEDITION ", level + 1, " ", "PASS" if passed else "FAIL", " rooms=", expedition.section, " gems=", game.gems_collected, " lives=", game.lives)
		if not passed: failed += 1
	var old := ConfigFile.new()
	old.set_value("game", "schema", 7)
	old.set_value("game", "completed", true)
	old.set_value("game", "unlocked", 99)
	old.set_value("game", "lives", 5)
	old.set_value("game", "total_coins", 150)
	old.set_value("game", "total_gems", 28)
	old.set_value("economy", "coins_spent", 50)
	old.set_value("economy", "gems_spent", 5)
	old.save(game.save_path)
	game.load_progress()
	var migrated: bool = game.unlocked == 100 and not game.completed and game.lives == 5 and game.available_coins() == 100 and game.available_gems() == 23
	print("Legacy save with wallet: ", "PASS" if migrated else "FAIL")
	if not migrated: failed += 1

	game.start_level(199)
	game.expedition.start_practice(1)
	game.hurt(true)
	for frame in range(1700):
		await physics_frame
		if game.mode != "playing": break
		var pressed: Array = game.expedition.controller.pilot() if game.expedition.active else ["right","run"]
		for action in actions:
			if action in pressed:
				if not Input.is_action_pressed(action): Input.action_press(action)
			elif Input.is_action_pressed(action): Input.action_release(action)
	for action in actions: Input.action_release(action)
	var practice_ok: bool = game.mode == "practice_complete" and game.lives == 5 and game.total_coins == 150 and game.total_gems == 28 and game.expedition_times.is_empty()
	print("Practice no time, rewards or life cost: ", "PASS" if practice_ok else "FAIL")
	if not practice_ok: failed += 1

	DirAccess.remove_absolute(game.save_path)
	for node in game.get_children():
		if node is AudioStreamPlayer: node.stop()
	await create_timer(0.2).timeout
	game.queue_free()
	await process_frame
	quit(1 if failed else 0)
