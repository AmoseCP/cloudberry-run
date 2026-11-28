extends SceneTree
var failed := 0
func check(ok: bool, message: String) -> void:
	print("PASS: " if ok else "FAIL: ", message)
	if not ok: failed += 1
func frames(count := 3) -> void:
	for i in range(count): await physics_frame
func press(button: JoyButton) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = true
	Input.parse_input_event(event)
	await frames()
	event = InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = false
	Input.parse_input_event(event)
	await frames()
	# GUI actions are dispatched on idle frames, after physics input sampling.
	await process_frame
	await process_frame
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await frames()
	check(ProjectSettings.get_setting("application/boot_splash/image") == "res://assets/branding/logo.png", "Custom boot logo configured")
	check(load("res://assets/branding/logo.png").get_size() == Vector2(512, 512), "Boot PNG decodes")
	check(ProjectSettings.get_setting("display/window/size/mode.windows") == DisplayServer.WINDOW_MODE_FULLSCREEN, "Windows starts fullscreen")
	check(ProjectSettings.get_setting("application/run/max_fps") == 60, "Handheld frame cap is 60")
	check(root.gui_get_focus_owner() is Button, "Title has gamepad focus")
	await press(JOY_BUTTON_A)
	check(game.mode == "playing", "Gamepad A starts game from title")
	await frames(40)
	var x: float = game.player.position.x
	var axis := InputEventJoypadMotion.new()
	axis.axis = JOY_AXIS_LEFT_X
	axis.axis_value = 0.1
	Input.parse_input_event(axis)
	await frames(10)
	check(absf(game.player.position.x - x) < 1, "Stick deadzone rejects drift")
	axis = InputEventJoypadMotion.new()
	axis.axis = JOY_AXIS_LEFT_X
	axis.axis_value = 1.0
	Input.parse_input_event(axis)
	await frames(20)
	check(game.player.position.x > x + 35, "Analog stick moves player")
	axis = InputEventJoypadMotion.new()
	axis.axis = JOY_AXIS_LEFT_X
	axis.axis_value = 0
	Input.parse_input_event(axis)
	await press(JOY_BUTTON_START)
	check(game.mode == "paused", "Start pauses")
	await press(JOY_BUTTON_B)
	check(game.mode == "playing", "B resumes from pause")
	game.controller_connection_changed(0, false)
	check(game.mode == "paused", "Controller disconnect pauses")
	game.show_settings()
	await frames()
	for b in game.overlay.find_children("*", "Button", true, false):
		check(b.get_global_rect().end.y <= game.get_viewport_rect().size.y, "Settings button visible: " + b.text)
	await press(JOY_BUTTON_B)
	check(game.mode == "paused", "B returns from settings to pause")
	await press(JOY_BUTTON_A)
	check(game.mode == "playing", "A resumes with focus restored")
	game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(game.mode == "paused", "Focus loss pauses")
	for child in game.get_children():
		if child is AudioStreamPlayer: child.stop()
	await create_timer(0.2).timeout
	game.queue_free()
	await process_frame
	print("HANDHELD RESULT: ", failed, " failures")
	quit(1 if failed else 0)
