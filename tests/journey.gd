extends SceneTree

var failed := 0

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var first: int = game.Levels.FIRST_JOURNEY
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--from="): first = maxi(first, int(arg.trim_prefix("--from=")) - 1)
	for level in range(first, game.Levels.FIRST_EXPEDITION):
		game.lives = 3
		game.start_level(level)
		if game.journey == null: continue
		Input.action_press("right")
		Input.action_press("run")
		for frame in range(4000):
			await physics_frame
			if game.mode != "playing": break
			if game.journey.kind == 14:
				var go := true
				Input.action_release("jump")
				Input.action_release("fly_up")
				for i in range(game.journey.gates.size()):
					var gate = game.journey.gates[i]
					var x: float = game.player.position.x
					if gate.mechanism == 1 and x > gate.x - 34 and x < gate.end:
						Input.action_press("jump")
					if gate.mechanism == 8 and absf(x - gate.x) < 28:
						Input.action_press("fly_up")
					if gate.mechanism == 4 and gate.x - x > 28 and gate.x - x < 140 and game.journey.beam_phase(i) != 0:
						go = false
				if go: Input.action_press("right")
				else: Input.action_release("right")
			if game.journey.kind == 13:
				var safe := true
				for i in range(game.journey.gates.size()):
					var delta: float = game.journey.gates[i].x - game.player.position.x
					var phase: float = game.journey.rock_phase(i)
					if delta > 46 and delta < 136 and phase >= 0.85 and phase < 2.92: safe = false
				if safe: Input.action_press("right")
				else: Input.action_release("right")
			if game.journey.kind == 9:
				Input.action_release("fly_up")
				for gate in game.journey.gates:
					if absf(game.player.position.x - (gate.x - 195 - game.journey.variant * 11)) < 27:
						Input.action_press("fly_up")
			if game.journey.kind == 8:
				Input.action_release("fly_up")
				for gate in game.journey.gates:
					if absf(game.player.position.x - gate.x) < 28: Input.action_press("fly_up")
			if game.journey.kind == 7:
				Input.action_release("fly_up")
				for plate in game.journey.plates:
					if plate.step == plate.gate.progress and absf(game.player.position.x - plate.x) < 30:
						Input.action_press("fly_up")
			if game.journey.kind == 6:
				var near_rail := false
				for gate in game.journey.gates:
					if game.player.position.x > gate.x - 52 and game.player.position.x < gate.end + 70: near_rail = true
				if near_rail: Input.action_press("fly_up")
				else: Input.action_release("fly_up")
			if game.journey.kind == 4:
				var safe := true
				for i in range(game.journey.gates.size()):
					var delta: float = game.journey.gates[i].x - game.player.position.x
					if delta > 28 and delta < 140 and game.journey.beam_phase(i) != 0: safe = false
				if safe: Input.action_press("right")
				else: Input.action_release("right")
			if game.journey.kind in [1, 2, 5]:
				var near_wind := false
				for gate in game.journey.gates:
					var approach := 34 if game.journey.kind == 1 else 23
					if game.player.position.x > gate.x - approach and game.player.position.x < gate.end: near_wind = true
				if near_wind: Input.action_press("jump")
				else: Input.action_release("jump")
		Input.action_release("right")
		Input.action_release("run")
		Input.action_release("jump")
		Input.action_release("fly_up")
		var ok: bool = game.mode == "won" and game.journey.checkpoint_passed and game.gems_collected == 3 and game.lives == 3 and game.hearts == 3
		print("JOURNEY ", level + 1, " ", "PASS" if ok else "FAIL", " x=", game.player.position.x, " gems=", game.gems_collected, " lives=", game.lives)
		if not ok or (level + 1 == 100 and game.journey.sprint_result() <= 0): failed += 1
	DirAccess.remove_absolute(game.save_path)
	for node in game.get_children():
		if node is AudioStreamPlayer: node.stop()
	await create_timer(0.2).timeout
	game.queue_free()
	await process_frame
	quit(1 if failed else 0)
