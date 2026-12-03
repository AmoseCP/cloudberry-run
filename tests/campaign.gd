extends SceneTree

const Campaign = preload("res://scripts/campaign.gd")
const Actions = ["right", "left", "fly_up", "fly_down", "jump", "run", "fire"]
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	print("PASS " if ok else "FAIL ", message)
	if not ok: failures += 1

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.save_path = "user://campaign-test-%d.cfg" % OS.get_process_id()
	var first := 0
	var valid := true
	for trail in range(Campaign.TRAILS.size()):
		var entry: Array = Campaign.TRAILS[trail]
		var last: int = entry[1]
		valid = valid and last >= first and game.loc(entry[0]) != entry[0]
		for section in range(first, last + 1):
			valid = valid and Campaign.trail_for_section(section) == trail
		for section in entry[2]:
			valid = valid and section >= first and section <= last
		first = last + 1
	check(valid and first == game.LEVEL_NAMES.size() and Campaign.TRAILS.size() == 55, "Campaign covers all legacy indices and has 55 localized trail names")

	var old := ConfigFile.new()
	old.set_value("game", "schema", 8)
	old.set_value("game", "unlocked", 1)
	old.set_value("game", "lives", 4)
	old.set_value("game", "banked_trails", {"0": [20, 2], "1": [35, 3]})
	old.set_value("game", "best_gems", {"0": 2, "1": 3})
	old.set_value("game", "best_defeats", {"0": 2, "1": 3})
	old.set_value("game", "total_coins", 55)
	old.set_value("game", "total_gems", 5)
	old.set_value("economy", "coins_spent", 50)
	old.save(game.save_path)
	game.load_progress()
	game.show_title()
	(root.gui_get_focus_owner() as Button).pressed.emit()
	check(game.trail_index == 0 and game.level_index == 0 and game.lives == 4 and game.available_coins() == 5, "Legacy Continue opens the corresponding merged trail and retains economy")
	var yellow: Texture2D = game.tex("Tiles", "flag_yellow_a")
	check(game.world.get_children().any(func(node): return node is Sprite2D and node.texture == yellow), "The first stage ends with a yellow flag")
	game.coins = 22
	game.gems_collected = 2
	game.enemies_defeated = 3
	game.hearts = 2
	game.blaster = true
	game.elapsed = 13.0
	game.player.position = Vector2(game.goal_x + 10, 565)
	await physics_frame
	await physics_frame
	await physics_frame
	check(game.mode == "playing" and game.level_index == 2 and game.trail_index == 0 and game.section_scores.size() == 1, "Crossing the yellow flag goes straight into the next stage")
	check(game.coins == 22 and game.gems_collected == 2 and game.enemies_defeated == 3 and game.lives == 4 and game.hearts == 2 and game.blaster and game.elapsed >= 13.0, "The next stage retains scores, health, powers and elapsed time")
	check(game.total_coins == 55 and game.unlocked == 1, "Intermediate sections do not bank rewards or unlock another trail")
	game.hurt(true)
	check(game.level_index == 2 and game.player.position == game.checkpoint and game.lives == 3 and game.coins == 22, "Respawn stays within the current stage")
	game.coins += 12
	game.gems_collected += 2
	game.enemies_defeated += 1
	game.player.position = Vector2(game.goal_x + 10, 565)
	await physics_frame
	await physics_frame
	check(game.mode == "won" and game.unlocked == 3 and game.available_coins() == 19 and game.total_gems == 7, "Green flag settles both stages once and unlocks the next trail")
	check(game.banked_trails["1"] == [35, 3] and game.best_defeats["1"] == 3, "Legacy credits and scores from retired stages remain in the save")
	game.load_progress()
	check(game.unlocked == 3 and Campaign.trail_for_section(game.unlocked) == 1, "Merged unlock survives a reload")

	for index in range(100, 195, 5):
		await play_expedition(game, Campaign.trail_for_section(index))
	await check_expert_trails(game)
	DirAccess.remove_absolute(game.save_path)
	for node in game.get_children():
		if node is AudioStreamPlayer: node.stop()
	await create_timer(0.2).timeout
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)

func play_expedition(game, trail: int, expire_room := -1) -> void:
	game.lives = 3
	game.start_trail(trail)
	var timeout_checked := false
	for _frame in range(7500):
		await physics_frame
		if game.mode == "won": break
		if game.mode != "playing": continue
		var route = game.expedition
		if route.active and route.section == expire_room and not timeout_checked:
			route.timer += 30
			await physics_frame
			await physics_frame
			var resume_room := 2 if route.expert == 0 else 0
			check(game.lives == 2 and route.section == resume_room and not route.active, "Trail %d timeout costs a life and returns to room %d" % [trail + 1, resume_room + 1])
			timeout_checked = true
		var desired: Array = route.controller.pilot() if route.active else ["right", "run"]
		if not route.active:
			for gem in route.gem_ledges:
				var distance: float = gem.x - game.player.position.x
				if distance < 75 and distance > -20: desired.append("jump")
		for action in Actions:
			if action in desired and not Input.is_action_pressed(action): Input.action_press(action)
			elif action not in desired and Input.is_action_pressed(action): Input.action_release(action)
	for action in Actions: Input.action_release(action)
	if expire_room >= 0: check(timeout_checked, "Trail %d reached the planned timeout" % (trail + 1))
	check(game.mode == "won" and game.section_scores.size() == Campaign.TRAILS[trail][2].size() and game.gems_collected == game.gem_goal() and game.lives > 0, "Campaign trail %d plays end to end with all gems" % (trail + 1))

func check_expert_trails(game) -> void:
	var old := ConfigFile.new()
	old.set_value("game", "schema", 8)
	old.set_value("game", "unlocked", 199)
	old.set_value("game", "completed", true)
	old.set_value("expedition", "times", {"199": 64.0})
	old.set_value("expedition", "challenge_awards", {"7": 7})
	old.save(game.save_path)
	game.load_progress()
	check(game.unlocked == 200 and not game.completed and game.challenge_unlocked(7) and game.expedition_times["199"] == 64.0 and game.challenge_awards["7"] == 7, "Old campaign completion unlocks trail 54 and preserves finale records and medals")
	game.show_levels()
	var labels := {}
	for button in game.overlay.find_children("*", "Button", true, false):
		for number in [54, 55]:
			if button.text.begins_with(str(number) + " "):
				labels[number] = [button.text.contains("高难度关"), button.disabled]
	check(labels.get(54) == [true, false] and labels.get(55) == [true, true], "The trail menu labels both expert trails and locks trail 55")
	await play_expedition(game, 53, 2)
	check(game.unlocked == 201 and not game.completed and game.expedition_times.has("200"), "Beating trail 54 unlocks trail 55 and records the time")
	await play_expedition(game, 54, 4)
	check(game.completed, "Beating trail 55 completes the campaign")
	game.load_progress()
	check(game.completed and game.expedition_times.has("201") and game.practice_unlocked.get("201") == 4, "The expert finale time and all five practice rooms survive a save reload")
