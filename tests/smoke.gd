extends SceneTree
var failures := 0
func check(condition: bool, message: String) -> void:
	if condition: print("PASS: ", message)
	else:
		push_error("FAIL: " + message)
		failures += 1
func frames(count: int) -> void:
	for i in range(count): await physics_frame
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	check(game.mode == "menu", "Title screen loads")
	await process_frame
	await process_frame
	for b in game.overlay.find_children("*", "Button", true, false):
		check(b.get_global_rect().end.y <= game.get_viewport_rect().size.y, "Title button stays within viewport: " + b.text)
	check(game.music.playing, "Music playback starts")
	check(InputMap.action_get_events("jump").size() == 4, "Keyboard and controller jump mapped")
	for level in range(3):
		game.lives = 3
		game.start_level(level)
		await frames(35)
		check(game.player.is_on_floor(), "Level %d spawn lands on solid ground" % level)
		var x: float = game.player.position.x
		Input.action_press("right")
		await frames(20)
		Input.action_release("right")
		check(game.player.position.x > x + 35, "Level %d horizontal movement" % level)
		await frames(10)
		Input.action_press("jump")
		await frames(5)
		check(game.player.velocity.y < -300, "Level %d jump impulse" % level)
		Input.action_release("jump")
		await frames(2)
		check(game.player.velocity.y > -230, "Release cuts jump height")
		game.player.position = game.pickups[0].origin
		game.player.velocity = Vector2.ZERO
		await frames(2)
		check(game.coins > 0, "Coin pickup increases score")
		game.player.position = Vector2(2688, 540)
		await frames(2)
		check(game.checkpoint_active, "Checkpoint activates")
		game.hurt(true)
		check(game.player.position.distance_to(game.checkpoint) < 1, "Falling respawns at checkpoint")
		await frames(35)
		check(game.player.is_on_floor(), "Checkpoint respawn lands on ground")
		game.player.invincible = 0
		game.hurt()
		check(game.hearts == 2, "Damage removes a heart")
		game.hurt()
		check(game.hearts == 2, "Invincibility prevents repeated damage")
		game.show_pause()
		var pos: Vector2 = game.player.position
		await frames(10)
		check(game.player.position == pos, "Pause freezes simulation")
		game.resume()
		game.player.position = Vector2(game.goal_x + 10, 560)
		await frames(2)
		check(game.mode == "won", "Goal opens completion screen")
	check(not game.completed and game.unlocked == 3, "Third trail unlocks expansion")
	game.load_progress()
	check(game.unlocked == 3 and not game.completed, "Progress persists")
	var legacy := ConfigFile.new()
	legacy.set_value("game", "unlocked", 2)
	legacy.set_value("game", "completed", true)
	legacy.save(game.save_path)
	game.load_progress()
	check(game.unlocked == 3 and not game.completed, "Legacy completion unlocks Windmill heights")
	for level in range(3, game.Levels.FIRST_FLIGHT):
		game.lives = 3
		game.start_level(level)
		check(game.pickups.filter(func(item): return item.gem).size() == 3, "Three gems in trail %d" % (level + 1))
		for flag in game.course.flags:
			game.player.position = flag.pos
			await frames(2)
			game.hurt(true)
			await frames(45)
			check(game.checkpoint == flag.pos and game.player.is_on_floor() and game.hearts == 3, "Safe checkpoint in trail %d" % (level + 1))
	game.show_title()
	game.show_settings()
	game.show_credits()
	game.show_levels()
	check(game.overlay.get_child_count() > 0, "All menu screens construct")
	DirAccess.remove_absolute("res://tests/test_progress.cfg")
	print("RESULT: ", failures, " failures")
	for child in game.get_children():
		if child is AudioStreamPlayer: child.stop()
	await create_timer(0.2).timeout
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
