extends Node2D

const SURFACE := 212.0
const SEABED := 608.0
const ENTRY_X := 448.0
const EXIT_DEPTH := 414.0
# Horizontal position and depth of the three optional pearl routes.
const ROUTES = [
	[[1170, 345], [2460, 455], [3730, 320]],
	[[1080, 478], [2310, 333], [4140, 455]],
	[[1100, 321], [2770, 500], [4570, 336]],
	[[1300, 465], [3020, 312], [4780, 460]],
	[[1420, 322], [3400, 491], [5560, 333]],
]
const LENGTHS := [4660, 5090, 5520, 5960, 6570]
const WATER_COLORS := ["80c8d1", "6bbecf", "78b6c9", "75b9db", "8aafcd"]

const Tides = preload("res://scripts/chapters/tides.gd")
var jets: Array = []
var game: Node
var stage := 0
var exit_x := 0.0
var route: Array
var creatures: Array[Dictionary] = []
var swimming := false
var landed := false
var checkpoint_passed := false
var swim_velocity := Vector2.ZERO
var time := 0.0
var checkpoint_mark: Sprite2D
var current_sections: Array[Rect2] = []

func build(index: int, advanced := false) -> void:
	stage = index
	route = Tides.ROUTES[index] if advanced else ROUTES[index]
	exit_x = Tides.LENGTHS[index] if advanced else LENGTHS[index]
	jets = Tides.JETS[index] if advanced else []
	game.goal_x = exit_x + 420
	game.level_width = game.goal_x + 420
	game.platform(Rect2(0, SEABED, ENTRY_X, 192), "sand", true)
	game.platform(Rect2(ENTRY_X, SEABED, ceilf((exit_x - ENTRY_X) / 64) * 64, 192), "sand", true)
	game.platform(Rect2(exit_x, 512, 896, 192), "grass", true)
	game.sprite("flag_green_a", Vector2(game.goal_x, 438), "Tiles", Vector2(128, 128))
	for x in range(690, int(exit_x) - 160, 340):
		var plant: Sprite2D = game.sprite("bush", Vector2(x, 584))
		plant.modulate = Color("79c6a9")
		plant.z_index = -1
	for pearl in route:
		for offset in [-135, -68, 0, 70, 140]:
			game.add_pickup(Vector2(pearl[0] + offset, pearl[1]), offset == 0)
	checkpoint_mark = game.sprite("flag_blue_a", Vector2(checkpoint_x(), 525), "Tiles", Vector2(90, 90))
	for i in range(4 + stage * 2):
		var x := lerpf(935, exit_x - 420, i / float(3 + stage * 2))
		var y := 285.0 + (i * 71 + stage * 35) % 225
		add_creature("fish" if i % 2 == 0 else "shrimp", Vector2(x, y), i)
	for i in range(4 + stage):
		var x := lerpf(1190, exit_x - 330, i / float(3 + stage))
		add_creature("crab", Vector2(x, SEABED - 19), i)
	if stage >= 3:
		current_sections = [Rect2(1750, SURFACE, 500, SEABED - SURFACE), Rect2(exit_x - 1350, SURFACE, 520, SEABED - SURFACE)]
	queue_redraw()

func add_creature(kind: String, origin: Vector2, index: int) -> void:
	var actor: Node2D
	if kind == "fish":
		actor = game.sprite("fish_blue_swim_a", origin, "Enemies", Vector2(64, 64))
	else:
		actor = Node2D.new()
		actor.position = origin
		add_child(actor)
		actor.draw.connect(draw_creature.bind(actor, kind))
	creatures.append({"node": actor, "kind": kind, "origin": origin, "phase": index * 1.73, "alive": true})
	actor.queue_redraw()

func draw_creature(actor: Node2D, kind: String) -> void:
	if kind == "shrimp":
		for i in range(5):
			var segment := Vector2(15 - i * 7, i * i * 0.75 - 7)
			actor.draw_circle(segment, 11 - i * 1.1, Color("ef9972") if i % 2 == 0 else Color("dd7466"))
		actor.draw_circle(Vector2(19, -9), 3, Color("173e43"))
		for end in [Vector2(35, -24), Vector2(41, -10)]:
			actor.draw_line(Vector2(19, -14), end, Color("a35450"), 2, true)
		actor.draw_colored_polygon(PackedVector2Array([Vector2(-15, 6), Vector2(-33, 8), Vector2(-23, 23)]), Color("dd7466"))
	else:
		var stride := sin(time * 10) * 4
		for side in [-1, 1]:
			for i in range(3):
				var x: float = side * (8 + i * 4)
				actor.draw_polyline(PackedVector2Array([Vector2(x, 5), Vector2(x + side * 8, 10), Vector2(x + side * 11 + stride, 19)]), Color("a94146"), 4, true)
			actor.draw_line(Vector2(side * 13, -3), Vector2(side * 25, -11), Color("db6959"), 5, true)
			actor.draw_arc(Vector2(side * 26, -14), 7, PI * 0.15, PI * 1.72, 10, Color("f69673"), 5, true)
			actor.draw_circle(Vector2(side * 7, -11), 3, Color("173e43"))
		actor.draw_set_transform(Vector2.ZERO, 0, Vector2(1.35, 0.76))
		actor.draw_circle(Vector2.ZERO, 14, Color("d75950"))

func _draw() -> void:
	draw_rect(Rect2(ENTRY_X, SURFACE, exit_x - ENTRY_X, SEABED - SURFACE), Color(WATER_COLORS[stage]))
	for i in range(1, 5):
		draw_rect(Rect2(ENTRY_X, SURFACE + i * 70, exit_x - ENTRY_X, SEABED - SURFACE - i * 70), Color(0.08, 0.32, 0.46, 0.075))
	draw_line(Vector2(ENTRY_X, SURFACE), Vector2(exit_x, SURFACE), Color("e4fbf1"), 5, true)
	for x in range(520, int(exit_x) - 80, 172):
		for i in range(2):
			var pos := Vector2(x + i * 13, 250 + (x * 23 + i * 26) % 260)
			draw_arc(pos, 4 + i * 2, 0, TAU, 12, Color(0.83, 0.98, 1, 0.45), 2, true)
	for x in range(625, int(exit_x) - 180, 270):
		for stem in range(3):
			var base := Vector2(x + stem * 13, SEABED - 1)
			var height := 28.0 + 9 * stem + (x % 47) * 0.55
			draw_polyline(PackedVector2Array([base, base + Vector2(-11, -height * 0.4), base + Vector2(4, -height * 0.72), base + Vector2(stem * 6, -height)]), Color("4d9f96"), 5, true)
	for jet in jets:
		var color := Color(0.68, 0.94, 0.99, 0.22)
		draw_rect(Rect2(jet[0], SURFACE, jet[1], SEABED - SURFACE), color)
		for x in range(int(jet[0]) + 51, int(jet[0] + jet[1]), 116):
			for y in [283, 380, 484, 562]:
				var dy: float = signf(jet[2]) * 10
				draw_polyline(PackedVector2Array([Vector2(x - 8, y - dy), Vector2(x, y), Vector2(x + 8, y - dy)]), Color("d8fcff"), 3)
	for current in current_sections:
		for x in range(int(current.position.x) + 40, int(current.end.x), 90):
			for y in [285, 395, 505]:
				draw_polyline(PackedVector2Array([Vector2(x + 13, y - 7), Vector2(x, y), Vector2(x + 13, y + 7)]), Color(0.83, 0.98, 1, 0.6), 2, true)

func checkpoint_x() -> float:
	return floorf(exit_x * 0.48 / 64) * 64

func reset_after_respawn() -> void:
	swimming = checkpoint_passed
	landed = false
	swim_velocity = Vector2.ZERO
	game.player.sprite.rotation = 0

func swim(dt: float) -> void:
	time += dt
	update_creatures()
	var p: CharacterBody2D = game.player
	if landed:
		game.hint_label.text = game.loc("Run to the green flag.")
		return
	if not swimming:
		game.hint_label.text = game.loc("Walk right into the water.")
		if p.position.x < ENTRY_X + 20: return
		swimming = true
		p.velocity = Vector2.ZERO
		game.sound("jump")
	var steer := Vector2(Input.get_axis("left", "right"), Input.get_axis("fly_up", "fly_down")).limit_length()
	var current := 0.0
	for area in current_sections:
		if area.has_point(p.position):
			current = -42.0 - stage * 7
	swim_velocity = swim_velocity.move_toward(steer * Vector2(265, 235), dt * 1090)
	var vertical_flow := 0.0
	for jet in jets:
		if p.position.x >= jet[0] and p.position.x <= jet[0] + jet[1]:
			vertical_flow = jet[2]
	p.position += (swim_velocity + Vector2(current, vertical_flow)) * dt
	p.position = p.position.clamp(Vector2(ENTRY_X + 18, SURFACE + 24), Vector2(exit_x - 20, SEABED - 24))
	if steer.x != 0:
		p.facing = signf(steer.x)
	p.update_sprite("jump")
	p.sprite.rotation = clampf(swim_velocity.y * p.facing * 0.0015, -0.32, 0.32)
	if vertical_flow != 0:
		game.hint_label.text = game.loc("Swim against the rising or sinking current.")
	elif current < 0:
		game.hint_label.text = game.loc("The current pushes left. Keep swimming right.")
	else:
		game.hint_label.text = game.loc("Swim in four directions. Avoid fish, shrimp and crabs.")
	if not checkpoint_passed and p.position.x >= checkpoint_x():
		checkpoint_passed = true
		game.checkpoint = Vector2(checkpoint_x(), 389)
		game.checkpoint_active = true
		checkpoint_mark.texture = game.tex("Tiles", "flag_green_a")
		game.sound("magic")
	if p.position.x >= exit_x - 120:
		game.hint_label.text = game.loc("Swim up and right to reach the shore.")
		if p.position.x >= exit_x - 21 and p.position.y <= EXIT_DEPTH and steer.x > 0:
			swimming = false
			landed = true
			p.position = Vector2(exit_x + 24, 450)
			p.sprite.rotation = 0
			game.sound("select")
			return
	for creature in creatures:
		var offset: Vector2 = creature.node.position - p.position
		if creature.alive and absf(offset.x) < 39 and absf(offset.y) < 30:
			if game.red_time > 0: game.defeat(creature)
			else: game.hurt()
			break

func update_creatures() -> void:
	for creature in creatures:
		if not creature.alive: continue
		var actor: Node2D = creature.node
		var origin: Vector2 = creature.origin
		var phase: float = time * (0.95 + stage * 0.2) + creature.phase
		match creature.kind:
			"fish":
				actor.position = origin + Vector2(sin(phase) * (95 + stage * 14), cos(phase * 0.71) * 24)
				actor.flip_h = cos(phase) > 0
				actor.texture = game.tex("Enemies", "fish_blue_swim_" + ("a" if int(time * 10) % 2 == 0 else "b"))
			"shrimp":
				actor.position = origin + Vector2(sin(phase * 1.38) * (60 + stage * 13), sin(phase * 2.3) * (42 + stage * 6))
				actor.scale.x = 1 if cos(phase * 1.38) >= 0 else -1
			"crab":
				actor.position.x = origin.x + sin(phase * 1.2) * (63 + stage * 12)
				actor.queue_redraw()

func hit_by_shot(target: Vector2) -> bool:
	for creature in creatures:
		if creature.alive and target.distance_to(creature.node.position) < 30:
			game.defeat(creature)
			return true
	return false
