extends Node2D

const Catalog = preload("res://scripts/expedition/catalog.gd")
const Challenge = preload("res://scripts/expedition/challenge.gd")
const GROUND := 608.0
var game: Node
var controller
var layout: Array
var challenge := -1
var safe_section := 0
var gem_ledges: Array[Vector2] = []
var stage := 0
var section := 0
var rooms: Array[Rect2] = []
var active := false
var practicing := false
var time_trial := false
var timer := 0.0
var elapsed := 0.0
var difficulty := 0
var entry := 0.0
var exit := 0.0
var previous_inputs := {}
var new_inputs := {}
var safe_x := 140.0
var checkpoint_flag: Sprite2D
var player: CharacterBody2D:
	get: return game.player

func build(index: int) -> void:
	stage = index % 5
	var script: GDScript = Catalog.CHAPTERS[index / 5]
	time_trial = script.get_script_constant_map().get("TIMED", false)
	controller = script.new()
	controller.route = self
	layout = script.LAYOUTS[stage]
	build_rooms(index % 5 == 2)

func build_challenge(page: int) -> void:
	challenge = page
	controller = Challenge.new()
	controller.route = self
	var difficulty := 1 + page / 2
	layout = [[9, difficulty], [10, difficulty], [11, difficulty]]
	build_rooms(true)

func build_rooms(optional_ledges: bool) -> void:
	var cursor := 640.0
	for variant in layout:
		var width: float = variant[0] * 64.0
		rooms.append(Rect2(cursor, 216, width, GROUND - 216))
		cursor += width + 384
	var end := cursor + 384.0
	game.level_width = end + 128
	game.goal_x = end - 300
	var theme: String = game.THEMES[game.level_index]
	game.platform(Rect2(0, GROUND, ceilf(game.level_width / 64) * 64, 192), theme, true)
	for i in range(rooms.size()):
		var bay := rooms[i]
		var gem := Vector2(bay.end.x + 125, 552)
		if optional_ledges and (i == 1 or challenge >= 0):
			gem.y = 476
			game.platform(Rect2(gem.x - 38, 528, 128, 24), theme, false, true)
			gem_ledges.append(gem)
		game.add_pickup(gem, true)
		for dx in [62, 192]:
			game.add_pickup(Vector2(bay.end.x + dx, 552), false)
	checkpoint_flag = game.sprite("flag_blue_a", Vector2(rooms[1].position.x - 165, 546), "Tiles", Vector2(96, 96))
	game.sprite("flag_green_a", Vector2(game.goal_x, 512), "Tiles", Vector2(160, 160))
	queue_redraw()

func step(dt: float) -> void:
	for action in ["jump", "fly_up", "fly_down", "fire", "run"]:
		var held := Input.is_action_pressed(action)
		new_inputs[action] = held and not previous_inputs.get(action, false)
		previous_inputs[action] = held
	if section >= rooms.size():
		game.hint_label.text = game.loc("Run to the green flag.")
		return
	var room := rooms[section]
	if not active:
		if section > 0 and player.position.x >= room.position.x - 170 and safe_x < room.position.x - 170:
			safe_x = room.position.x - 170
			safe_section = section
			game.checkpoint = Vector2(safe_x, 520)
			game.checkpoint_active = true
			checkpoint_flag.position.x = safe_x
			checkpoint_flag.texture = game.tex("Tiles", "flag_green_a")
			game.sound("magic")
		game.hint_label.text = game.loc(controller.HINT)
		if player.position.x < room.position.x + 8: return
		active = true
		entry = room.position.x
		exit = room.end.x
		difficulty = layout[section][1]
		timer = 0
		player.position = Vector2(entry + 18, 583)
		player.velocity = Vector2.ZERO
		controller.enter()
	timer += dt
	elapsed += dt
	controller.tick(dt)
	queue_redraw()

func clear_room() -> void:
	player.position = Vector2(exit + 35, 574)
	player.velocity = Vector2.ZERO
	player.sprite.rotation = 0
	player.sprite.flip_v = false
	player.sprite.show()
	active = false
	section += 1
	if practicing:
		game.show_practice_complete()
	elif time_trial:
		var key := str(game.level_index)
		game.practice_unlocked[key] = maxi(int(game.practice_unlocked.get(key, 0)), mini(section, rooms.size() - 1))
		game.save_progress()
	game.sound("magic")
	queue_redraw()

func reset_after_respawn() -> void:
	active = false
	timer = 0
	section = safe_section
	player.sprite.rotation = 0
	player.sprite.flip_v = false
	player.sprite.show()
	queue_redraw()

func start_practice(index: int) -> void:
	practicing = true
	safe_section = index
	safe_x = rooms[index].position.x - 130
	game.checkpoint = Vector2(safe_x, 520)
	game.checkpoint_active = true
	game.respawn()

func complete() -> bool:
	return section == rooms.size()

func axis() -> Vector2:
	return Vector2(Input.get_axis("left", "right"), Input.get_axis("fly_up", "fly_down"))

func edge(action: String) -> bool:
	return new_inputs.get(action, false)

func hint(message: String) -> void:
	game.hint_label.text = game.loc(message)

func _draw() -> void:
	for room in rooms:
		draw_rect(Rect2(room.position.x, 599, room.size.x, 8), Color("e9b87d"))
	if active:
		controller.paint()
