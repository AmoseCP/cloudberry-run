extends Node2D

const Springs = preload("res://scripts/chapters/springs.gd")
var game: Node
var variant := 0
var kind := 0
var gates: Array[Dictionary] = []
var gems: Array[Vector2] = []
var checkpoint_x := 0.0
var checkpoint_passed := false
var speed_boost := 0.0
var gravity_scale := 1.0

func build(index: int) -> void:
	kind = index / 5
	variant = index % 5
	var route: Array = Springs.ROUTES[variant]
	var last: Array = route.back()
	var length: int = int(last[0]) + int(last[1]) + 22
	game.level_width = length * 64
	game.goal_x = (length - 5) * 64
	var theme: String = game.THEMES[game.level_index]
	var cursor := 0
	for gap in route:
		var tile: int = gap[0]
		var width: int = gap[1]
		add_ground(cursor, tile, theme)
		cursor = tile + width
		var launch_x: float = tile * 64 - 37
		var sprite: Sprite2D = game.sprite("spring", Vector2(launch_x, 580))
		gates.append({"x": launch_x, "end": cursor * 64.0, "node": sprite})
	add_ground(cursor, length, theme)
	var mid: Array = route[route.size() / 2]
	checkpoint_x = (int(mid[0]) + int(mid[1]) + 3) * 64
	game.sprite("flag_blue_a", Vector2(checkpoint_x, 547), "Tiles", Vector2(96, 96))
	game.sprite("flag_green_a", Vector2(game.goal_x, 512), "Tiles", Vector2(160, 160))
	for gate_index in [0, 1, gates.size() - 1]:
		var gem := Vector2(float(gates[gate_index].end) + 215, 552)
		gems.append(gem)
		game.add_pickup(gem, true)
		for offset in [-90, 90]:
			game.add_pickup(gem + Vector2(offset, 0), false)

func add_ground(start: int, end: int, theme: String) -> void:
	game.platform(Rect2(start * 64, 608, (end - start) * 64, 192), theme, true)

func update_route(_dt: float) -> void:
	var p: CharacterBody2D = game.player
	if not checkpoint_passed and absf(p.position.x - checkpoint_x) < 44:
		checkpoint_passed = true
		game.checkpoint_active = true
		game.checkpoint = Vector2(checkpoint_x, 520)
		game.sound("magic")
	for gate in gates:
		if p.is_on_floor() and absf(p.position.x - gate.x) < 26 and p.position.y > 550:
			p.velocity.y = -825
			p.coyote = 0
			game.sound("jump")
			break
	game.hint_label.text = game.loc("Run over the springs to cross wide gaps.")
