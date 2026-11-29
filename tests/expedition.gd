extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var failed := 0
	var first: int = game.Levels.FIRST_EXPEDITION
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--from="): first = maxi(first, int(arg.trim_prefix("--from=")) - 1)
	var actions := ["right", "left", "fly_up", "fly_down", "jump", "run", "fire"]
	for level in range(first, game.LEVEL_NAMES.size()):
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
			var pressed: Array = expedition.controller.pilot() if expedition.active else ["right", "run"]
			for action in actions:
				if action in pressed:
					if not Input.is_action_pressed(action): Input.action_press(action)
				elif Input.is_action_pressed(action):
					Input.action_release(action)
		for action in actions:
			Input.action_release(action)
		var passed: bool = game.mode == "won" and game.gems_collected == 3 and restored
		print("EXPEDITION ", level + 1, " ", "PASS" if passed else "FAIL", " rooms=", expedition.section, " gems=", game.gems_collected, " lives=", game.lives)
		if not passed: failed += 1
	DirAccess.remove_absolute(game.save_path)
	for node in game.get_children():
		if node is AudioStreamPlayer: node.stop()
	await create_timer(0.2).timeout
	game.queue_free()
	await process_frame
	quit(1 if failed else 0)
