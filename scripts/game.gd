extends Node2D

const Player = preload("res://scripts/player.gd")
const Backdrop = preload("res://scripts/backdrop.gd")
const LEVEL_NAMES = ["Meadow postcard", "Amber dunes", "Violet summit"]
const THEMES = ["grass", "sand", "purple"]
var mode := "menu"
var level_index := 0
var unlocked := 0
var completed := false
var coins := 0
var hearts := 3
var elapsed := 0.0
var camera_x := 0.0
var world: Node2D
var player: CharacterBody2D
var camera: Camera2D
var hud: Control
var overlay: Control
var hud_label: Label
var hint_label: Label
var music: AudioStreamPlayer
var music_volume := 0.55
var effects_volume := 0.8
var checkpoint := Vector2(140, 520)
var checkpoint_active := false
var enemies: Array[Dictionary] = []
var pickups: Array[Dictionary] = []
var hazards: Array[Rect2] = []
var movers: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var texture_cache := {}
var clock := 0.0
var goal_x := 4540.0
var checkpoint_sprite: Sprite2D
var save_path := "user://progress.cfg"
var menu_back: Callable

func _ready() -> void:
	setup_input()
	Input.joy_connection_changed.connect(controller_connection_changed)
	if "--test" in OS.get_cmdline_user_args():
		save_path = "res://tests/test_progress.cfg"
	else:
		load_progress()
	var bg_layer := CanvasLayer.new()
	bg_layer.layer = -10
	add_child(bg_layer)
	var bg := Backdrop.new()
	bg.game = self
	bg_layer.add_child(bg)
	world = Node2D.new()
	add_child(world)
	var ui := CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(hud)
	overlay = Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(overlay)
	music = AudioStreamPlayer.new()
	music.stream = load("res://assets/audio/music.mp3")
	music.stream.loop = true
	music.volume_db = linear_to_db(music_volume * 0.55)
	add_child(music)
	music.play()
	show_title()

func setup_input() -> void:
	var actions := {"left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "jump": [KEY_SPACE, KEY_W, KEY_UP], "run": [KEY_SHIFT, KEY_X], "pause": [KEY_ESCAPE, KEY_P], "restart": [KEY_R], "fullscreen": [KEY_F11]}
	for action in actions:
		InputMap.add_action(action, 0.22)
		for code in actions[action]:
			var e := InputEventKey.new()
			e.physical_keycode = code
			InputMap.action_add_event(action, e)
	for pair in [["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B], ["left", JOY_BUTTON_DPAD_LEFT], ["right", JOY_BUTTON_DPAD_RIGHT], ["jump", JOY_BUTTON_A], ["run", JOY_BUTTON_X], ["pause", JOY_BUTTON_START]]:
		var e := InputEventJoypadButton.new()
		e.button_index = pair[1]
		InputMap.action_add_event(pair[0], e)
	for pair in [["left", -1.0], ["right", 1.0]]:
		var e := InputEventJoypadMotion.new()
		e.axis = JOY_AXIS_LEFT_X
		e.axis_value = pair[1]
		InputMap.action_add_event(pair[0], e)

func tex(group: String, file: String) -> Texture2D:
	var path := "res://assets/art/%s/Default/%s.png" % [group, file]
	if not texture_cache.has(path):
		texture_cache[path] = load(path)
	return texture_cache[path]

func sprite(file: String, pos: Vector2, group := "Tiles", size := Vector2(64, 64)) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex(group, file)
	s.position = pos
	s.scale = size / s.texture.get_size()
	world.add_child(s)
	return s

func sound(name_: String) -> void:
	var s := AudioStreamPlayer.new()
	s.stream = load("res://assets/audio/sfx_%s.ogg" % name_)
	s.volume_db = linear_to_db(maxf(effects_volume, 0.0001)) - 7
	add_child(s)
	s.finished.connect(s.queue_free)
	s.play()

func load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(save_path) == OK:
		unlocked = clampi(int(cfg.get_value("game", "unlocked", 0)), 0, 2)
		completed = bool(cfg.get_value("game", "completed", false))
		music_volume = clampf(float(cfg.get_value("audio", "music", 0.55)), 0, 1)
		effects_volume = clampf(float(cfg.get_value("audio", "effects", 0.8)), 0, 1)

func save_progress() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("game", "unlocked", unlocked)
	cfg.set_value("game", "completed", completed)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "effects", effects_volume)
	cfg.save(save_path)

func box(color: Color, radius := 20) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = color
	b.set_corner_radius_all(radius)
	b.content_margin_left = 24
	b.content_margin_right = 24
	b.content_margin_top = 12
	b.content_margin_bottom = 12
	return b

func label(text_: String, size: int, color := Color("173e43")) -> Label:
	var l := Label.new()
	l.text = text_
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l

func button(text_: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = text_
	b.custom_minimum_size = Vector2(300, 46)
	b.add_theme_font_size_override("font_size", 22)
	b.add_theme_color_override("font_color", Color("173e43"))
	b.add_theme_color_override("font_hover_color", Color("173e43"))
	b.add_theme_color_override("font_focus_color", Color("173e43"))
	b.add_theme_stylebox_override("normal", box(Color("e5eee3"), 12))
	b.add_theme_stylebox_override("hover", box(Color("f8d77f"), 12))
	b.add_theme_stylebox_override("pressed", box(Color("efb865"), 12))
	var focus := box(Color(0, 0, 0, 0), 12)
	focus.set_border_width_all(3)
	focus.border_color = Color("ce7844")
	b.add_theme_stylebox_override("focus", focus)
	b.pressed.connect(func(): sound("select"); callback.call())
	return b

func clear_ui() -> void:
	for child in overlay.get_children():
		child.free()
	overlay.show()

func panel(title_: String, subtitle: String) -> VBoxContainer:
	clear_ui()
	var veil := ColorRect.new()
	veil.color = Color(0.05, 0.16, 0.19, 0.45)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(veil)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var p := PanelContainer.new()
	p.custom_minimum_size.x = 520
	p.add_theme_stylebox_override("panel", box(Color("fffaf0"), 24))
	center.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	var heading := label(title_, 36)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(heading)
	var sub := label(subtitle, 18, Color("57716b"))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	return v

func show_title() -> void:
	menu_back = Callable()
	mode = "menu"
	build_level(0)
	mode = "menu"
	hud.hide()
	clear_ui()
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 40)
	overlay.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)
	column.add_child(label("A LITTLE ADVENTURE, A BIG BLUE SKY", 18, Color("426e64")))
	column.add_child(label("Cloudberry\nRun", 60))
	column.add_child(label("Three trails. A pocketful of sunshine.", 24))
	var gap := Control.new()
	gap.custom_minimum_size.y = 10
	column.add_child(gap)
	var start := button("Continue adventure  →" if unlocked > 0 else "Let's go!  →", func(): start_level(unlocked))
	start.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(start)
	for spec in [["Choose a trail", show_levels], ["Sound & controls", show_settings], ["Credits", show_credits], ["Quit", func(): get_tree().quit()]]:
		var b := button(spec[0], spec[1])
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		column.add_child(b)
	start.grab_focus()
	var hero := TextureRect.new()
	hero.texture = load("res://assets/branding/logo.png")
	hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero.position = Vector2(850, 300)
	hero.size = Vector2(260, 260)
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(hero)

func show_levels() -> void:
	menu_back = show_title
	var v := panel("Pick your trail", "Reach the flag to unlock the next postcard.")
	for i in range(3):
		var index := i
		var b := button("%02d   %s%s" % [i + 1, LEVEL_NAMES[i], "  • locked" if i > unlocked else ""], func(): start_level(index))
		b.disabled = i > unlocked
		v.add_child(b)
		if i == 0:
			b.grab_focus()
	v.add_child(button("Back", show_title))

func show_settings() -> void:
	var previous := mode
	menu_back = show_pause if previous == "paused" else show_title
	mode = "settings"
	var v := panel("Make yourself at home", "Keyboard + gamepad, from the first screen to the last.")
	v.add_child(label("Move   A / D · arrows · left stick / D-pad\nJump   Space / W · A     (hold for a higher jump)\nRun   Shift / X · X         Pause   Esc / Start\nRestart   R / pause menu      Back   B\nFullscreen   F11 / button below", 19))
	for item in ["Music", "Effects"]:
		var is_music: bool = item == "Music"
		v.add_child(label(item + " volume  ·  ← / →", 19))
		var slider := HSlider.new()
		slider.min_value = 0
		slider.max_value = 1
		slider.step = 0.05
		slider.value = music_volume if is_music else effects_volume
		slider.custom_minimum_size = Vector2(400, 28)
		v.add_child(slider)
		slider.value_changed.connect(func(value):
			if is_music:
				music_volume = value
				music.volume_db = linear_to_db(maxf(value * 0.55, 0.0001))
			else:
				effects_volume = value
			save_progress())
	v.add_child(button("Toggle fullscreen", toggle_fullscreen))
	var back := button("Back  /  B", menu_back)
	v.add_child(back)
	back.grab_focus()

func show_credits() -> void:
	menu_back = show_title
	var v := panel("Made for the joy of jumping", "Cloudberry Run  /  0.1.1")
	v.add_child(label("Art & sound effects  ·  Kenney\nNew Platformer Pack 1.0  ·  CC0\n\nMusic  ·  Mopz\nPlatformer music / lsc_ingame  ·  CC0\n\nBuilt with Godot Engine  ·  MIT\nFull sources and licenses: assets/CREDITS.txt", 20))
	var b := button("Back to the meadow", show_title)
	v.add_child(b)
	b.grab_focus()

func start_level(index: int) -> void:
	level_index = index
	coins = 0
	hearts = 3
	elapsed = 0
	checkpoint_active = false
	checkpoint = Vector2(140, 520)
	build_level(index)
	mode = "playing"
	overlay.hide()
	hud.show()

func build_level(index: int) -> void:
	for child in world.get_children():
		child.free()
	enemies.clear()
	pickups.clear()
	hazards.clear()
	movers.clear()
	particles.clear()
	camera_x = 0
	var gaps: Array = [[18, 19], [39, 40], [58, 59]]
	if index == 1:
		gaps = [[17, 19], [35, 37], [53, 55]]
	elif index == 2:
		gaps = [[17, 20], [34, 38], [53, 57]]
	for x in range(75):
		var hole := false
		for gap in gaps:
			if x >= gap[0] and x <= gap[1]: hole = true
		if hole: continue
		platform(Rect2(x * 64, 608, 64, 192), THEMES[index], true)
		if x % 7 == 3:
			sprite("bush" if index != 1 else "cactus", Vector2(x * 64 + 32, 576))
	for data in [[6, 480, 3], [12, 380, 3], [23, 480, 3], [29, 380, 3], [43, 470, 4], [49, 360, 3], [61, 480, 3], [67, 390, 3]]:
		platform(Rect2(data[0] * 64, data[1], data[2] * 64, 32), THEMES[index])
		for j in range(data[2]):
			add_pickup(Vector2(data[0] * 64 + j * 64 + 32, data[1] - 50), false)
	for x in [4, 5, 9, 10, 22, 27, 32, 42, 47, 60, 68, 69]:
		add_pickup(Vector2(x * 64 + 32, 560), false)
	for p in [Vector2(880, 280), Vector2(1940, 280), Vector2(3230, 260)]:
		add_pickup(p, true)
	for data in [[700, 580, 650, 1050], [1650, 580, 1430, 1950], [2920, 580, 2820, 3220], [4350, 580, 4288, 4470]]:
		var s := sprite("slime_normal_walk_a", Vector2(data[0], data[1]), "Enemies")
		enemies.append({"node": s, "left": data[2], "right": data[3], "direction": -1.0, "alive": true})
	if index > 0:
		for x in [10, 31, 46, 69]:
			sprite("spikes", Vector2(x * 64 + 32, 582))
			hazards.append(Rect2(x * 64 + 8, 584, 48, 24))
	if index == 2:
		for x in [18, 35, 54]:
			var p := AnimatableBody2D.new()
			p.position = Vector2(x * 64, 520)
			world.add_child(p)
			var col := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = Vector2(128, 24)
			col.shape = shape
			p.add_child(col)
			for dx in [-32, 32]:
				var tile := Sprite2D.new()
				tile.texture = tex("Tiles", "bridge")
				tile.position.x = dx
				p.add_child(tile)
			movers.append({"node": p, "origin": p.position})
	checkpoint_sprite = sprite("flag_blue_a", Vector2(2688, 546), "Tiles", Vector2(96, 96))
	sprite("sign_right", Vector2(240, 576))
	sprite("flag_green_a", Vector2(goal_x, 512), "Tiles", Vector2(160, 160))
	player = Player.new()
	player.game = self
	player.position = checkpoint
	world.add_child(player)
	camera = Camera2D.new()
	camera.position = Vector2(640, 360)
	world.add_child(camera)
	build_hud()

func platform(rect: Rect2, theme_: String, ground := false) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position + rect.size / 2
	world.add_child(body)
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	col.shape = shape
	body.add_child(col)
	for x in range(int(rect.size.x / 64)):
		var filename := "terrain_%s_block_top" % theme_ if ground else "terrain_%s_horizontal_middle" % theme_
		sprite(filename, rect.position + Vector2(x * 64 + 32, 32))
		if ground:
			for y in range(1, 3):
				sprite("terrain_%s_block_center" % theme_, rect.position + Vector2(x * 64 + 32, y * 64 + 32))

func add_pickup(pos: Vector2, gem: bool) -> void:
	var s := sprite("gem_red" if gem else "coin_gold", pos, "Tiles", Vector2(44, 44))
	pickups.append({"node": s, "origin": pos, "taken": false, "gem": gem})

func build_hud() -> void:
	for child in hud.get_children(): child.free()
	var p := PanelContainer.new()
	p.position = Vector2(28, 24)
	p.add_theme_stylebox_override("panel", box(Color("fffaf0"), 16))
	hud.add_child(p)
	hud_label = label("", 23)
	p.add_child(hud_label)
	var top := label("%02d / %s" % [level_index + 1, LEVEL_NAMES[level_index].to_upper()], 20)
	top.position = Vector2(740, 38)
	hud.add_child(top)
	hint_label = label("Move  A/D / stick     Jump  Space / A     Run  Shift / X     Pause  Esc / Start", 18)
	hint_label.position = Vector2(28, 678)
	hud.add_child(hint_label)

func show_pause() -> void:
	menu_back = resume
	mode = "paused"
	var v := panel("Take a breather", LEVEL_NAMES[level_index])
	var b := button("Back to the trail", resume)
	v.add_child(b)
	b.grab_focus()
	v.add_child(button("Restart from checkpoint", func(): respawn(); resume()))
	v.add_child(button("Sound & controls", show_settings))
	v.add_child(button("Trail selection", func(): mode = "menu"; show_levels()))
	v.add_child(button("Main menu", show_title))

func resume() -> void:
	mode = "playing"
	overlay.hide()

func respawn() -> void:
	player.position = checkpoint
	player.velocity = Vector2.ZERO
	player.buffered = 0
	player.coyote = 0
	player.invincible = 1.8
	hearts = 3

func hurt(fall := false) -> void:
	if player.invincible > 0 and not fall: return
	hearts -= 1
	sound("hurt")
	burst(player.position, Color("f18b93"))
	if hearts <= 0 or fall:
		respawn()
	else:
		player.invincible = 1.6
		player.velocity = Vector2(-player.facing * 220, -280)

func finish_level() -> void:
	menu_back = show_title
	mode = "won"
	unlocked = maxi(unlocked, mini(level_index + 1, 2))
	if level_index == 2: completed = true
	save_progress()
	sound("magic")
	var v := panel("A pocketful of sunshine!" if level_index < 2 else "Every trail, a little brighter.", "TRAIL %02d COMPLETE  ·  %d coins  ·  %02d:%02d" % [level_index + 1, coins, int(elapsed) / 60, int(elapsed) % 60])
	var b := button("Next trail  →" if level_index < 2 else "Back home  →", func():
		if level_index < 2: start_level(level_index + 1)
		else: show_title())
	v.add_child(b)
	b.grab_focus()
	v.add_child(button("Play this trail again", func(): start_level(level_index)))
	v.add_child(button("Choose a trail", func(): mode = "menu"; show_levels()))

func toggle_fullscreen() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)

func controller_connection_changed(_device: int, connected: bool) -> void:
	if not connected and mode == "playing":
		show_pause()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and mode == "playing":
		show_pause()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and mode != "playing" and menu_back.is_valid():
		menu_back.call()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("fullscreen"):
		toggle_fullscreen()
	if event.is_action_pressed("pause"):
		if mode == "playing": show_pause()
		elif mode == "paused": resume()
	if event.is_action_pressed("restart") and mode == "playing": respawn()

func _physics_process(dt: float) -> void:
	if mode != "playing": return
	clock += dt
	elapsed += dt
	camera.position.x = lerpf(camera.position.x, clampf(player.position.x + 160, 640, 4160), 1 - exp(-6 * dt))
	camera_x = camera.position.x - 640
	hud_label.text = "%s   |   %03d coins   |   %02d:%02d" % ["♥".repeat(hearts) + "♡".repeat(3 - hearts), coins, int(elapsed) / 60, int(elapsed) % 60]
	if elapsed > 12:
		hint_label.text = "Find the green flag  →      Esc / Start: pause" + ("     • Checkpoint saved" if checkpoint_active else "")
	for item in pickups:
		if item.taken: continue
		item.node.position.y = item.origin.y + sin(clock * 3 + item.origin.x) * 5
		if player.position.distance_to(item.node.position) < 40:
			item.taken = true
			item.node.hide()
			coins += 5 if item.gem else 1
			sound("gem" if item.gem else "coin")
			burst(item.origin, Color("f5cf6e"))
	for enemy in enemies:
		if not enemy.alive: continue
		var s: Sprite2D = enemy.node
		s.position.x += enemy.direction * (80 + level_index * 18) * dt
		if s.position.x < enemy.left: enemy.direction = 1.0
		if s.position.x > enemy.right: enemy.direction = -1.0
		s.flip_h = enemy.direction > 0
		s.texture = tex("Enemies", "slime_normal_walk_a" if int(clock * 7) % 2 == 0 else "slime_normal_walk_b")
		if absf(player.position.x - s.position.x) < 38 and absf(player.position.y - s.position.y) < 42:
			if player.velocity.y > 60 and player.position.y < s.position.y - 16:
				enemy.alive = false
				s.hide()
				player.velocity.y = -380
				coins += 2
				sound("bump")
				burst(s.position, Color("a7cf8a"))
			else: hurt()
	for hazard in hazards:
		if hazard.intersects(Rect2(player.position - Vector2(14, 23), Vector2(28, 46))): hurt()
	for mover in movers:
		mover.node.position = mover.origin + Vector2(sin(clock * 1.5) * 65, 0)
	if not checkpoint_active and absf(player.position.x - 2688) < 48 and player.position.y > 450:
		checkpoint_active = true
		checkpoint = Vector2(2688, 520)
		checkpoint_sprite.texture = tex("Tiles", "flag_green_a")
		sound("magic")
	if player.position.x > goal_x and player.position.y > 420:
		finish_level()
	for particle in particles:
		particle.life -= dt
		particle.pos += particle.vel * dt
		particle.vel.y += 500 * dt
	particles = particles.filter(func(p): return p.life > 0)
	queue_redraw()

func burst(pos: Vector2, color: Color) -> void:
	for i in range(12):
		particles.append({"pos": pos, "vel": Vector2(randf_range(-140, 140), randf_range(-250, -80)), "life": 0.6, "color": color})

func _draw() -> void:
	for p in particles:
		draw_circle(p.pos, 4 * p.life / 0.6, p.color)
