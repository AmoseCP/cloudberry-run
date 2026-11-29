extends SceneTree

var failures := 0
func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	print("PASS " if ok else "FAIL ", message)
	if not ok: failures += 1

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var old := ConfigFile.new()
	old.set_value("game", "schema", 7)
	old.set_value("game", "total_coins", 125)
	old.set_value("game", "total_gems", 11)
	old.save(game.save_path)
	game.load_progress()
	check(game.available_coins() == 125 and game.available_gems() == 11, "Existing collections carry over to the wallet")

	game.start_level(0)
	game.show_pause()
	game.show_life_exchange(false)
	var focused := root.gui_get_focus_owner() as Button
	check(focused != null and not focused.disabled, "Affordable purchase has controller focus")
	focused.pressed.emit()
	check(game.lives == 4 and game.available_coins() == 75 and game.available_gems() == 11, "Coin exchange adds one life and deducts only coins")
	check(game.total_coins == 125 and game.total_gems == 11, "Lifetime collection stays intact")
	game.load_progress()
	check(game.lives == 4 and game.available_coins() == 75, "Extra lives and balance survive reload")

	game.lives = game.MAX_LIVES
	check(not game.exchange_life(true) and game.available_gems() == 11, "Life cap blocks purchase without charging")
	game.lives = 1
	game.resume()
	game.checkpoint = Vector2(2688, 520)
	game.hurt(true)
	check(game.mode == "game_over", "Last lost life opens recovery")
	game.show_life_exchange(true)
	game.language = "en"
	game.show_life_exchange(true)
	for b in game.overlay.find_children("*", "Button", true, false):
		if b.text.begins_with("Spend 5 gems"):
			b.pressed.emit()
			break
	check(game.mode == "playing" and game.lives == 1 and game.available_gems() == 6 and game.player.position == game.checkpoint, "Gem exchange resumes right at the checkpoint")
	game.coins_spent = 110
	check(not game.exchange_life(false) and game.lives == 1 and game.available_coins() == 15, "Insufficient funds are not charged")
	game.coins = 70
	game.gems_collected = 3
	game.finish_level()
	check(game.available_coins() == 85 and game.available_gems() == 9, "Completing a trail credits new earnings after spending")
	game.start_level(0)
	game.coins = 65
	game.gems_collected = 3
	game.finish_level()
	check(game.available_coins() == 85 and game.available_gems() == 9, "Replaying below record cannot refill the wallet")
	DirAccess.remove_absolute(game.save_path)
	for node in game.get_children():
		if node is AudioStreamPlayer: node.stop()
	await create_timer(0.2).timeout
	game.queue_free()
	await process_frame
	print("LIFE EXCHANGE failures: ", failures)
	quit(1 if failures else 0)
