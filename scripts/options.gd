extends RefCounted

const KEYS := {
	"left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT],
	"fly_up": [KEY_W, KEY_UP], "fly_down": [KEY_S, KEY_DOWN],
	"jump": [KEY_SPACE], "run": [KEY_SHIFT, KEY_X], "fire": [KEY_J, KEY_C],
	"pause": [KEY_ESCAPE, KEY_P], "restart": [KEY_R], "fullscreen": [KEY_F11],
}
const BUTTONS := {
	"left": JOY_BUTTON_DPAD_LEFT, "right": JOY_BUTTON_DPAD_RIGHT,
	"fly_up": JOY_BUTTON_DPAD_UP, "fly_down": JOY_BUTTON_DPAD_DOWN,
	"jump": JOY_BUTTON_A, "run": JOY_BUTTON_X, "fire": JOY_BUTTON_RIGHT_SHOULDER,
	"pause": JOY_BUTTON_START,
}
const NAMES := {
	"left": "Left", "right": "Right", "fly_up": "Up", "fly_down": "Down",
	"jump": "Jump", "run": "Run", "fire": "Action / fire", "pause": "Pause",
	"restart": "Restart", "fullscreen": "Fullscreen",
}
const BUTTON_NAMES := {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
	JOY_BUTTON_BACK: "View", JOY_BUTTON_START: "Start",
	JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_DPAD_UP: "D-pad ↑", JOY_BUTTON_DPAD_DOWN: "D-pad ↓",
	JOY_BUTTON_DPAD_LEFT: "D-pad ←", JOY_BUTTON_DPAD_RIGHT: "D-pad →",
}
const AIR := 1
const TIMING := 2
const TRAVEL := 4

var game: Node
var key_overrides := {}
var button_overrides := {}
var master := 1.0
var muted := false
var assists := 0
var capture := ""
var capture_pad := false
var capture_return: Callable
var capture_status: Label
var using_gamepad := false
var last_hint := ""
var hint_binding_text := {}

func setup_input() -> void:
	last_hint = ""
	hint_binding_text.clear()
	for action in KEYS:
		if not InputMap.has_action(action): InputMap.add_action(action, 0.22)
		Input.action_release(action)
		InputMap.action_erase_events(action)
		for code in ([key_overrides[action]] if key_overrides.has(action) else KEYS[action]):
			var key := InputEventKey.new()
			key.physical_keycode = code
			InputMap.action_add_event(action, key)
		if BUTTONS.has(action) or button_overrides.has(action):
			add_button(action, button_overrides.get(action, BUTTONS.get(action)))
	add_button("ui_accept", JOY_BUTTON_A)
	add_button("ui_cancel", JOY_BUTTON_B)
	for pair in [["left", -1.0, JOY_AXIS_LEFT_X], ["right", 1.0, JOY_AXIS_LEFT_X], ["fly_up", -1.0, JOY_AXIS_LEFT_Y], ["fly_down", 1.0, JOY_AXIS_LEFT_Y]]:
		var motion := InputEventJoypadMotion.new()
		motion.axis = pair[2]
		motion.axis_value = pair[1]
		InputMap.action_add_event(pair[0], motion)

func add_button(action: String, code: int) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = code
	if not InputMap.action_has_event(action, event):
		InputMap.action_add_event(action, event)

func valid_code(code: Variant, pad: bool) -> bool:
	if not code is int: return false
	if pad: return code != JOY_BUTTON_B and BUTTON_NAMES.has(code)
	return code > 0 and code != KEY_ESCAPE and not OS.get_keycode_string(code).is_empty()

func binding_owner(action: String, code: int, pad: bool) -> String:
	for other in KEYS:
		if other == action: continue
		if pad:
			if code == button_overrides.get(other, BUTTONS.get(other, -1)): return other
		elif code in ([key_overrides[other]] if key_overrides.has(other) else KEYS[other]):
			return other
	return ""

func load_from(cfg: ConfigFile) -> void:
	for pad in [false, true]:
		var target := button_overrides if pad else key_overrides
		target.clear()
		var stored: Variant = cfg.get_value("controls", "buttons" if pad else "keys", {})
		if not stored is Dictionary: continue
		for action in KEYS:
			var code: Variant = stored.get(action)
			if valid_code(code, pad): target[action] = code
		# Reject conflicting entries even in a hand-edited save.
		var previous_size := -1
		while previous_size != target.size():
			previous_size = target.size()
			for action in target.keys():
				if binding_owner(action, target[action], pad) != "": target.erase(action)
	master = game.saved_number(cfg.get_value("audio", "master", 1.0), 1.0, 1.0)
	var stored_mute: Variant = cfg.get_value("audio", "muted", false)
	muted = stored_mute if stored_mute is bool else false
	assists = game.saved_int(cfg.get_value("assists", "flags", 0), 0, 7)
	setup_input()
	apply_audio()

func save_to(cfg: ConfigFile) -> void:
	cfg.set_value("controls", "keys", key_overrides)
	cfg.set_value("controls", "buttons", button_overrides)
	cfg.set_value("audio", "master", master)
	cfg.set_value("audio", "muted", muted)
	cfg.set_value("assists", "flags", assists)

func apply_audio() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master, 0.0001)))
	AudioServer.set_bus_mute(0, muted or is_zero_approx(master))
	if is_instance_valid(game.music):
		game.music.volume_db = linear_to_db(maxf(game.music_volume * 0.55, 0.0001))

func travel_rate() -> float:
	return 0.75 if assists & TRAVEL else 1.0

func binding_text(action: String, pad: bool) -> String:
	var names := PackedStringArray()
	for event in InputMap.action_get_events(action):
		if event is InputEventJoypadButton and pad:
			names.append(game.loc(BUTTON_NAMES.get(event.button_index, "—")))
		elif event is InputEventKey and not pad:
			names.append(OS.get_keycode_string(event.physical_keycode))
	return " / ".join(names) if not names.is_empty() else "—"

func track_input_device(event: InputEvent) -> void:
	if event is InputEventJoypadMotion:
		if event.axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y] and absf(event.axis_value) >= 0.35:
			using_gamepad = true
	elif event is InputEventJoypadButton and event.pressed:
		using_gamepad = true
	elif (event is InputEventKey or event is InputEventMouseButton) and event.pressed:
		using_gamepad = false

func update_play_hint() -> void:
	var pad := using_gamepad
	var actions := ["left", "right", "jump", "run"]
	if game.flight != null and game.flight.mounted:
		actions = ["fly_up", "fly_down"]
	elif (game.dive != null and game.dive.swimming) or (game.city != null and game.city.driving):
		actions = ["left", "right", "fly_up", "fly_down"]
	elif game.expedition != null and game.expedition.active:
		actions = game.expedition.controller.controls().duplicate()
	elif game.journey != null and game.journey.kind in [6, 7, 8, 9, 14]:
		actions.append("fly_up")
	if game.can_fire(): actions.append("fire")
	actions.append("pause")
	var signature: String = game.language + str(actions) + str(pad)
	if last_hint == signature: return
	last_hint = signature
	if not hint_binding_text.has(signature):
		var parts := PackedStringArray()
		if pad: parts.append(game.loc("Move with left stick"))
		for action in actions:
			parts.append("%s %s" % [game.loc(NAMES[action]), binding_text(action, pad)])
		hint_binding_text[signature] = "    ".join(parts)
	game.controls_label.text = hint_binding_text[signature]

func back_to_settings(return_to_game: Callable) -> void:
	game.mode = "settings"
	game.menu_back = return_to_game
	game.show_settings()

func open_panel(title: String, subtitle: String, return_to_game: Callable) -> VBoxContainer:
	game.mode = "options"
	game.menu_back = back_to_settings.bind(return_to_game)
	return game.panel(title, subtitle)

func show_controls(pad: bool, return_to_game: Callable, selected := "") -> void:
	capture = ""
	capture_return = Callable()
	var panel := open_panel("Controls", "Left stick and menu buttons stay available.", return_to_game)
	var device: Button = game.button("Gamepad" if pad else "Keyboard", show_controls.bind(not pad, return_to_game))
	panel.add_child(device)
	var grid := GridContainer.new()
	grid.columns = 2
	panel.add_child(grid)
	capture_status = game.label("", 18)
	device.grab_focus()
	for action in KEYS:
		var row: Button = game.button("%s  ·  %s" % [game.loc(NAMES[action]), binding_text(action, pad)], begin_capture.bind(action, pad, return_to_game))
		grid.add_child(row)
		if action == selected: row.grab_focus()
	panel.add_child(capture_status)
	panel.add_child(game.button("Reset controls", func():
		key_overrides.clear()
		button_overrides.clear()
		setup_input()
		game.save_progress()
		show_controls(pad, return_to_game)))
	panel.add_child(game.button("Back  /  B", func():
		capture = ""
		capture_return = Callable()
		back_to_settings(return_to_game)))

func begin_capture(action: String, pad: bool, return_to_game: Callable) -> void:
	capture = action
	capture_pad = pad
	capture_return = return_to_game
	var prompt := "Press a gamepad button. B or Esc cancels." if pad else "Press a key. Esc or B cancels."
	capture_status.text = game.loc(prompt)

func capture_event(event: InputEvent) -> bool:
	if capture.is_empty(): return false
	if not (event is InputEventKey or event is InputEventJoypadButton): return false
	if not event.is_pressed() or event.is_echo(): return true
	var pad := event is InputEventJoypadButton
	var code: int = event.button_index if pad else event.physical_keycode
	var cancelled: bool = code == (JOY_BUTTON_B if pad else KEY_ESCAPE)
	if not cancelled:
		if pad != capture_pad or not valid_code(code, pad): return true
		var owner := binding_owner(capture, code, pad)
		if not owner.is_empty():
			capture_status.text = game.loc("Already assigned to %s.") % game.loc(NAMES[owner])
			return true
		var target := button_overrides if pad else key_overrides
		target[capture] = code
		setup_input()
		game.save_progress()
	var previous := capture
	capture = ""
	show_controls(capture_pad, capture_return, previous)
	return true

func option_toggle(text: String, enabled: bool) -> CheckButton:
	var toggle := CheckButton.new()
	toggle.text = game.loc(text)
	toggle.add_theme_font_override("font", game.UI_FONT)
	toggle.add_theme_font_size_override("font_size", 20)
	for state in ["font_color", "font_focus_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		toggle.add_theme_color_override(state, Color("173e43"))
	toggle.custom_minimum_size.y = 42
	toggle.button_pressed = enabled
	return toggle

func show_audio(return_to_game: Callable) -> void:
	var panel := open_panel("Sound", "", return_to_game)
	for channel in ["Master volume", "Music volume", "Effects volume"]:
		panel.add_child(game.label(channel, 19))
		var slider := HSlider.new()
		slider.max_value = 1
		slider.step = 0.05
		slider.value = {"Master volume": master, "Music volume": game.music_volume, "Effects volume": game.effects_volume}[channel]
		slider.custom_minimum_size = Vector2(400, 28)
		panel.add_child(slider)
		slider.value_changed.connect(func(value: float):
			match channel:
				"Master volume": master = value
				"Music volume": game.music_volume = value
				"Effects volume": game.effects_volume = value
			apply_audio()
			game.save_progress())
	var mute := option_toggle("Mute all sound", muted)
	mute.toggled.connect(func(value: bool):
		muted = value
		apply_audio()
		game.save_progress())
	panel.add_child(mute)
	panel.add_child(game.button("Back  /  B", game.menu_back))
	mute.grab_focus()

func show_assists(return_to_game: Callable) -> void:
	var panel := open_panel("Assists", "Assisted finish times are recorded separately.", return_to_game)
	for item in [[AIR, "Extra oxygen"], [TIMING, "Longer mechanism windows"], [TRAVEL, "Slower flight and traffic"]]:
		var flag: int = item[0]
		var toggle := option_toggle(item[1], bool(assists & flag))
		toggle.toggled.connect(func(value: bool):
			assists = (assists | flag) if value else (assists & ~flag)
			game.run_assists |= assists
			game.save_progress())
		panel.add_child(toggle)
		if flag == AIR: toggle.grab_focus()
	panel.add_child(game.button("Back  /  B", game.menu_back))
