extends SceneTree

const ACTIONS := ["right", "left", "fly_up", "fly_down", "jump", "run", "fire"]
var game
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, description: String) -> void:
	print("PASS " if ok else "FAIL ", description)
	if not ok: failures += 1

func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)

func set_actions(pressed: Array) -> void:
	for action in ACTIONS:
		if action in pressed:
			if not Input.is_action_pressed(action): Input.action_press(action)
		elif Input.is_action_pressed(action):
			Input.action_release(action)

func play_route(collect_ledges: bool) -> void:
	var route = game.expedition
	for frame in range(4500):
		await physics_frame
		if game.mode != "playing": break
		var pressed: Array
		if route.active:
			pressed = route.controller.pilot()
		else:
			pressed = ["right", "run"]
			if collect_ledges:
				for gem in route.gem_ledges:
					var distance: float = gem.x - game.player.position.x
					if distance < 75 and distance > -20: pressed.append("jump")
		set_actions(pressed)
	set_actions([])

func run() -> void:
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.save_path = "user://audit-%d.cfg" % OS.get_process_id()

	game.start_level(88)
	await physics_frame
	var city = game.city
	game.player.position = Vector2(city.CAR_START, 579)
	await physics_frame
	await physics_frame
	city.crossed = 1
	city.checkpoint_passed = true
	game.checkpoint = Vector2(1785, 516)
	game.player.position = Vector2(2000, city.LANES[0])
	game.hearts = 1
	city.speed = 325
	Input.action_press("right")
	city.drive(1.0 / 60.0)
	Input.action_release("right")
	check(game.lives == 2 and game.player.position == game.checkpoint and city.car.position == game.checkpoint, "Trail 89 bend preserves the respawn position")

	game.start_level(155)
	game.player.position.x = game.expedition.rooms[0].position.x + 30
	await physics_frame
	key(KEY_UP, true)
	await physics_frame
	await physics_frame
	check(Input.is_action_pressed("fly_up") and not Input.is_action_pressed("jump") and not game.expedition.controller.recording, "Trail 156 Up never starts the echo recording")
	key(KEY_UP, false)

	game.start_level(0)
	game.hearts = 1
	game.player.invincible = 0.0
	game.player.position.x += 140
	key(KEY_R, true)
	key(KEY_R, false)
	await physics_frame
	check(game.hearts == 1 and game.player.invincible == 0 and absf(game.player.position.x - game.checkpoint.x) < 1, "Keyboard restart does not restore health or grant invincibility")
	game.player.invincible = 0.75
	game.show_pause()
	for button in root.find_children("*", "Button", true, false):
		if button.text == game.loc("Restart from checkpoint"): button.pressed.emit()
	check(game.mode == "playing" and game.hearts == 1 and is_equal_approx(game.player.invincible, 0.75), "Pause restart preserves health and invincibility")

	game.start_level(149)
	game.player.position.x = game.expedition.rooms[0].position.x + 40
	await physics_frame
	await physics_frame
	game.blaster = true
	set_actions(["fire"])
	await physics_frame
	await physics_frame
	set_actions([])
	check(game.expedition.active and not game.can_fire() and game.shots.is_empty(), "Trail 150 vehicle blocks ground projectiles")

	game.lives = 0
	game.total_coins = 100
	game.start_level(199, false, 0)
	game.hurt(true)
	game.show_pause()
	game.show_life_exchange(false)
	check(game.mode == "paused" and not game.exchange_life(false) and game.lives == 0 and game.available_coins() == 100, "Practice neither resets lives nor spends the wallet")

	var cfg := ConfigFile.new()
	cfg.set_value("game", "schema", 8)
	cfg.set_value("game", "unlocked", 104)
	cfg.set_value("game", "banked_trails", "bad")
	cfg.set_value("game", "best_gems", {"10": 3, "11": []})
	cfg.set_value("game", "lives", {})
	cfg.set_value("game", "total_coins", 125)
	cfg.set_value("economy", "coins_spent", 50)
	cfg.set_value("expedition", "times", {"195": 6.7, "196": -1, "197": "bad"})
	cfg.set_value("ui", "language", "en")
	cfg.save(game.save_path)
	game.load_progress()
	check(game.unlocked == 104 and game.language == "en" and game.banked_trails.is_empty() and game.best_gems.get("10") == 3 and game.lives == 3 and game.available_coins() == 75 and game.expedition_times.size() == 1, "Malformed save fields do not prevent loading valid progress")

	game.show_title()
	game.options.show_controls(false, game.show_title)
	game.options.begin_capture("jump", false, game.show_title)
	key(KEY_UP, true)
	key(KEY_UP, false)
	await process_frame
	check(game.options.capture == "jump" and game.options.key_overrides.is_empty(), "Rebinding rejects a conflicting primary input")
	key(KEY_K, true)
	key(KEY_K, false)
	await process_frame
	game.options.show_controls(true, game.show_title)
	game.options.begin_capture("fire", true, game.show_title)
	var pad := InputEventJoypadButton.new()
	pad.button_index = JOY_BUTTON_Y
	pad.pressed = true
	Input.parse_input_event(pad)
	await process_frame
	game.options.show_audio(game.show_title)
	var sliders: Array[Node] = game.overlay.find_children("*", "HSlider", true, false)
	sliders[0].value = 0.4
	sliders[1].value = 0.5
	sliders[2].value = 0.7
	var mute := root.gui_get_focus_owner() as CheckButton
	mute.button_pressed = true
	game.load_progress()
	game.start_level(0)
	key(KEY_K, true)
	key(KEY_K, false)
	await physics_frame
	await physics_frame
	check(game.options.binding_text("jump", false) == "K" and game.options.binding_text("fire", true) == "Y" and game.controls_label.text.contains("Jump K"), "Keyboard and gamepad remaps persist and update the HUD")
	check(AudioServer.is_bus_mute(0) and is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(0)), 0.4) and is_equal_approx(game.music_volume, 0.5) and is_equal_approx(game.effects_volume, 0.7), "Master volume and mute survive a save reload")


	game.language = "zh_CN"
	game.build_hud()
	await physics_frame
	await physics_frame
	var chinese_hint: bool = game.controls_label.text.contains("跳跃 K")
	game.language = "en"
	game.build_hud()
	await physics_frame
	await physics_frame
	check(chinese_hint and game.controls_label.text.contains("Jump K"), "Control hints update when switching languages")

	game.options.assists = game.Options.AIR
	game.start_level(125)
	game.player.position.x = game.expedition.rooms[0].position.x + 30
	await physics_frame
	await physics_frame
	check(game.expedition.controller.capacity > 3 and game.run_assists == game.Options.AIR, "Oxygen assist increases the air supply")
	game.player.invincible = 0.0
	game.hearts = 1
	game.expedition.controller.air = 0.0
	game.expedition.controller.tick(1.0 / 60.0)
	check(not game.expedition.active and game.player.position == game.checkpoint, "Running out of oxygen preserves the expedition checkpoint")
	game.start_level(195)
	game.options.assists = 0
	game.expedition.section = game.expedition.rooms.size()
	game.elapsed = 11
	game.finish_level()
	check(game.expedition_times.get("195") == 6.7 and game.assisted_times.get("195:1") == 11, "Disabling an assist mid-run still keeps the result in assisted records")

	game.start_level(102)
	await play_route(false)
	check(game.mode == "won" and game.gems_collected == 2, "The gem detour can be skipped without blocking the main path")

	game.options.assists = game.Options.TRAVEL
	game.start_level(23)
	game.city.drive(0.1)
	check(is_equal_approx(game.city.traffic_time, 0.075), "Traffic assist slows moving traffic")
	game.options.assists = game.Options.TIMING
	game.start_level(48)
	var green_phases := 0
	game.journey.track_time = 2.0
	for flag in [0, game.Options.TIMING]:
		game.options.assists = flag
		if game.journey.beam_phase(0) == 0: green_phases += 1
	check(green_phases == 1, "Timing assist extends a beam's green window")
	game.options.assists = 0

	check(not game.challenge_unlocked(7), "Final chapter challenge stays locked until trail 200 is complete")
	game.unlocked = 199
	game.completed = true
	var coins: int = game.total_coins
	var gems: int = game.total_gems
	var lives: int = game.lives
	for page in range(game.CHALLENGE_COUNT):
		game.start_challenge(page)
		var route = game.expedition
		await play_route(true)
		check(game.mode == "challenge_complete" and game.challenge_awards.get(str(page), 0) == 7, "Chapter challenge %d route and all medals (section %d, %d gems)" % [page + 1, route.section, game.gems_collected])
	check(game.total_coins == coins and game.total_gems == gems and game.lives == lives, "Chapter challenges leave the main wallet and lives intact")
	game.load_progress()
	check(game.challenge_awards.size() == 8, "Challenge medals persist")

	DirAccess.remove_absolute(game.save_path)
	for node in game.get_children():
		if node is AudioStreamPlayer: node.stop()
	await create_timer(0.2).timeout
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
