extends SceneTree
var failures := 0
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.save_path = "user://language-test-%d.cfg" % OS.get_process_id()
	var old := ConfigFile.new()
	old.set_value("game", "unlocked", 5)
	old.save(game.save_path)
	game.load_progress()
	check(game.language == "zh_CN" and game.unlocked == 5, "Default for legacy saves")
	game.start_level(5)
	game.show_pause()
	game.show_settings()
	var control = game.overlay.find_child("Language", true, false)
	control.pressed.emit()
	check(game.language == "en" and game.mode == "settings", "Switch to English")
	check(game.overlay.find_child("Language", true, false).has_focus(), "Controller focus restored")
	game.language = "zh_CN"
	game.load_progress()
	check(game.language == "en" and game.unlocked == 5, "Language preference and unlocks persist")
	game.menu_back.call()
	check(game.mode == "paused", "Back returns to pause")
	game.show_settings()
	game.overlay.find_child("Language", true, false).pressed.emit()
	check(game.language == "zh_CN" and game.loc("Frost pass") == "冰霜山口", "Switch back to Chinese")
	for i in range(3, game.Levels.FIRST_FLIGHT):
		for sign_data in game.Levels.course(i).signs:
			check(game.loc(sign_data[1]) != sign_data[1], "Missing sign translation")
	DirAccess.remove_absolute(game.save_path)
	print("LANGUAGE failures: ", failures)
	quit(1 if failures else 0)
