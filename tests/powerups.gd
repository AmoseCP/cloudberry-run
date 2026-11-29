extends SceneTree

var failures := 0
func _initialize() -> void:
	call_deferred("run")

func frames(count: int) -> void:
	for i in range(count):
		await physics_frame

func check(ok: bool, message: String) -> void:
	print("PASS " if ok else "FAIL ", message)
	if not ok:
		failures += 1

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.start_level(0)
	var x: float = game.power_items[0].node.position.x
	game.player.position = Vector2(x, 579)
	await frames(4)
	check(game.powered_up and game.player.hitbox().size.y == 64, "Mushroom enlarges the collision box")
	game.hurt()
	await frames(2)
	check(not game.powered_up and game.hearts == 3 and game.player.hitbox().size.y == 48, "Growth absorbs one hit")
	game.player.position = game.power_items[0].node.position
	await frames(3)
	check(game.red_time > 9.8, "Red star starts ten second timer")
	var enemy: Dictionary = game.enemies[0]
	game.player.position = enemy.node.position
	await frames(3)
	check(not enemy.alive and game.hearts == 3 and game.enemies_defeated == 1, "Red player destroys enemies and records one defeat")
	game.defeat(enemy)
	check(game.enemies_defeated == 1 and game.hud_label.text.contains("击杀 1"), "An enemy only counts once and the HUD displays the defeat")
	game.show_pause()
	var timer: float = game.red_time
	await frames(30)
	check(game.red_time == timer, "Red power timer pauses")
	game.resume()
	game.player.position = Vector2(140, 580)
	await frames(610)
	check(game.red_time == 0, "Red power expires")
	game.player.position = game.power_items[0].node.position
	await frames(4)
	enemy = game.enemies[1]
	game.player.position = enemy.node.position - Vector2(150, 0)
	Input.action_press("fire")
	await frames(30)
	Input.action_release("fire")
	check(game.blaster and not enemy.alive and game.enemies_defeated == 2, "Projectiles add to the same defeat count")
	game.coins = 12
	game.gems_collected = 2
	game.finish_level()
	var result_found := false
	for caption in game.overlay.find_children("*", "Label", true, false):
		if caption.text.contains("击杀怪物 2 · 本关纪录 2"): result_found = true
	check(result_found and game.best_defeats.get("0") == 2, "Results show the run defeats and best")
	game.start_level(1, true)
	check(game.enemies_defeated == 0, "A new trail resets the current defeat count")
	check(game.total_coins == 12 and game.total_gems == 2 and game.blaster, "Next trail retains totals and blaster")
	game.hurt(true)
	check(game.lives == 2 and not game.blaster, "Fall spends one life and clears powers")
	game.hurt(true)
	game.hurt(true)
	check(game.mode == "game_over" and game.lives == 0, "Exhausting lives opens retry menu")
	game.start_level(0)
	enemy = game.enemies[0]
	game.player.position = enemy.node.position - Vector2(0, 31)
	game.player.velocity.y = 160
	await frames(3)
	check(not enemy.alive and game.enemies_defeated == 1, "Stomping a monster counts as a defeat")
	game.hurt(true)
	check(game.enemies_defeated == 1, "Checkpoint respawn keeps defeats earned in this attempt")
	# Cap the fixture score to verify replaying cannot replace a higher record.
	game.lives = 3
	game.coins = 10
	game.gems_collected = 2
	game.finish_level()
	check(game.total_coins == 12 and game.total_gems == 2, "Replay does not double count totals")
	game.total_coins = 0
	game.load_progress()
	check(game.total_coins == 12 and game.lives == 3, "Totals and lives survive reload")
	check(game.best_defeats.get("0") == 2, "The higher defeat record survives replay and reload")
	game.start_level(18)
	var creature: Dictionary = game.dive.creatures[0]
	game.dive.hit_by_shot(creature.node.position)
	check(not creature.alive and game.enemies_defeated == 1, "Underwater defeats contribute to the trail score")
	var old := ConfigFile.new()
	old.set_value("game", "schema", 2)
	old.set_value("game", "unlocked", 7)
	old.set_value("game", "completed", true)
	old.set_value("game", "best_gems", {"0": 3, "1": 2})
	old.save(game.save_path)
	game.load_progress()
	check(game.best_defeats.is_empty(), "Legacy saves load without defeat records")
	check(game.unlocked == 8 and not game.completed and game.total_gems == 5, "Old completion unlocks new trails and carries historical gems")
	DirAccess.remove_absolute(game.save_path)
	for node in game.get_children():
		if node is AudioStreamPlayer: node.stop()
	await create_timer(0.12).timeout
	game.queue_free()
	await process_frame
	print("POWERUPS failures: ", failures)
	quit(1 if failures else 0)
