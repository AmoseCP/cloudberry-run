extends Node2D

const CAR_START := 650.0
const LANES := [454.0, 516.0, 578.0]
const DISTANCES := [4920, 5360, 5850, 6250, 6810]
const INTERSECTIONS := [
	[1520, 3450],
	[1450, 3030, 4510],
	[1390, 2770, 4170, 5140],
	[1310, 2460, 3610, 5040, 5580],
	[1270, 2310, 3420, 4520, 5420, 6110],
]
const PAINT := ["e68e56", "64b9b8", "eacc68", "bd8cac", "7099ce"]

const Curves = preload("res://scripts/chapters/curves.gd")
var turns: Array = []
var game: Node
var stage := 0
var exit_x := 0.0
var intersections: Array
var traffic: Array[Dictionary] = []
var gem_lanes: Array[Vector2] = []
var driving := false
var arrived := false
var checkpoint_passed := false
var speed := 0.0
var time := 0.0
var traffic_time := 0.0
var crossed := 0
var car := Node2D.new()
var blocked_signal := false
var drawn_lights: Array[int] = []

func build(index: int, advanced := false) -> void:
	stage = index
	exit_x = Curves.DISTANCES[stage] if advanced else DISTANCES[stage]
	intersections = Curves.LIGHTS[stage] if advanced else INTERSECTIONS[stage]
	turns = Curves.TURNS[stage] if advanced else []
	game.goal_x = exit_x + 430
	game.level_width = game.goal_x + 450
	game.platform(Rect2(0, 608, 11 * 64, 192), "stone", true)
	game.platform(Rect2(exit_x - 64, 608, 960, 192), "stone", true)
	game.sprite("flag_green_a", Vector2(game.goal_x, 512), "Tiles", Vector2(128, 128))
	add_child(car)
	car.position = Vector2(CAR_START, LANES[2])
	car.z_index = 4
	car.draw.connect(draw_car.bind(car, Color("efa657")))
	car.queue_redraw()
	var gems := [1030, int(exit_x * 0.55), int(exit_x - 380)]
	for group in range(gems.size()):
		var lane: float = LANES[(group + stage) % LANES.size()]
		gem_lanes.append(Vector2(gems[group], lane))
		for offset in [-130, -65, 0, 65, 130]:
			game.add_pickup(Vector2(gems[group] + offset, lane), offset == 0)
	# Each car patrols one stretch between lights, leaving the intersection clear.
	for block in range(intersections.size() + 1):
		var left: float = CAR_START + 400 if block == 0 else intersections[block - 1] + 190
		var right: float = exit_x - 150 if block == intersections.size() else intersections[block] - 240
		if right - left < 220: continue
		for row in range(1 if stage < 2 else 2):
			var lane := (block + row + stage + 1) % LANES.size()
			var actor := Node2D.new()
			add_child(actor)
			actor.z_index = 2
			actor.draw.connect(draw_car.bind(actor, Color(PAINT[(lane + stage + row) % PAINT.size()])))
			var offset := 0.28 + row * 0.35
			actor.position = Vector2(lerpf(left, right, offset), LANES[lane])
			traffic.append({"node": actor, "left": left, "right": right, "offset": offset})
	queue_redraw()

func draw_car(actor: Node2D, paint: Color) -> void:
	actor.draw_rect(Rect2(-40, -11, 80, 23), paint)
	actor.draw_colored_polygon(PackedVector2Array([Vector2(-27,-10), Vector2(-16,-26), Vector2(16,-26), Vector2(30,-10)]), paint)
	actor.draw_colored_polygon(PackedVector2Array([Vector2(-17,-12), Vector2(-11,-22), Vector2(12,-22), Vector2(21,-12)]), Color("cceef0"))
	for x in [-25, 24]:
		actor.draw_circle(Vector2(x, 11), 9, Color("202c3e"))
		actor.draw_circle(Vector2(x, 11), 4, Color("a1adbb"))
	actor.draw_rect(Rect2(34, -8, 6, 7), Color("fff1bd"))
	actor.draw_rect(Rect2(-40, -8, 5, 7), Color("b34751"))

func _draw() -> void:
	if exit_x == 0: return
	draw_rect(Rect2(CAR_START - 120, 410, exit_x - CAR_START + 260, 198), Color("394b5f"))
	for y in [484, 547]:
		draw_dashed_line(Vector2(CAR_START - 100, y), Vector2(exit_x, y), Color("e4d9bd"), 3, 26)
	draw_line(Vector2(CAR_START - 100, 410), Vector2(exit_x, 410), Color("eac484"), 5)
	for i in range(intersections.size()):
		var x: float = intersections[i]
		draw_line(Vector2(x - 62, 423), Vector2(x - 62, 605), Color("f9f5e6"), 5)
		for stripe in range(8):
			draw_rect(Rect2(x - 38, 428 + stripe * 21, 80, 10), Color("98a6ad"))
		draw_line(Vector2(x + 28, 411), Vector2(x + 28, 329), Color("263746"), 7)
		draw_rect(Rect2(x + 15, 295, 26, 68), Color("213045"))
		var state := signal_at(i)
		for lamp in range(3):
			var colors := [Color("fa6268"), Color("f6c24c"), Color("64db95")]
			draw_circle(Vector2(x + 28, 308 + lamp * 20), 7, colors[lamp] if lamp == state else Color("58667a"))
	for turn in turns:
		draw_rect(Rect2(turn[0], 411, turn[1], 194), Color(0.91, 0.69, 0.37, 0.16))
		for x in range(int(turn[0]) + 25, int(turn[0] + turn[1]), 58):
			draw_line(Vector2(x, 418), Vector2(x + 24, 438), Color("edb975"), 4)
	var checkpoint := checkpoint_x()
	draw_line(Vector2(checkpoint, 414), Vector2(checkpoint, 606), Color(0.44, 0.8, 0.91, 0.58), 3)

# 0 red, 1 amber, 2 green. Amber begins early enough to brake at top speed.
func signal_at(index: int) -> int:
	var cycle := fposmod(time + index * 2.13 + stage * 0.41, 8.2)
	if cycle < 3.2: return 0
	if cycle >= 6.95: return 1
	return 2

func stop_line(index: int) -> float:
	return intersections[index] - 106.0

func checkpoint_x() -> float:
	var mid := (intersections.size() - 1) / 2
	return intersections[mid] + 145.0

func reset_after_respawn() -> void:
	driving = checkpoint_passed
	arrived = false
	speed = 0
	blocked_signal = false
	crossed = 0
	for x in intersections:
		if game.player.position.x > x: crossed += 1
	car.position = game.player.position if driving else Vector2(CAR_START, LANES[2])
	game.player.sprite.visible = not driving

func drive(dt: float) -> void:
	time += dt
	traffic_time += dt * game.options.travel_rate()
	var lights: Array[int] = []
	for i in range(intersections.size()):
		lights.append(signal_at(i))
	if lights != drawn_lights:
		drawn_lights = lights
		queue_redraw()
	for actor in traffic:
		var leg := fposmod(traffic_time * (0.15 + stage * 0.027) + actor.offset, 2.0)
		actor.node.position.x = lerpf(actor.left, actor.right, 1 - absf(leg - 1))
		actor.node.scale.x = 1 if leg < 1 else -1
	var p: CharacterBody2D = game.player
	if arrived:
		game.hint_label.text = game.loc("Run to the green flag.")
		return
	if not driving:
		game.hint_label.text = game.loc("Walk right to get in the car.")
		if p.position.x < CAR_START - 36: return
		driving = true
		p.position = car.position
		p.velocity = Vector2.ZERO
		p.sprite.hide()
		game.sound("select")
	var throttle := Input.get_axis("left", "right")
	var steering := Input.get_axis("fly_up", "fly_down")
	speed = move_toward(speed, maxf(throttle, 0) * (325 + stage * 26), (920 if throttle < 0 else 530) * dt)
	var next_x := p.position.x + speed * dt
	var hint := "Right accelerates, left brakes. Up and down change lanes."
	if crossed < intersections.size() and stop_line(crossed) - p.position.x < 610:
		var light := signal_at(crossed)
		hint = ["Red light: stop before the line.", "Amber light: brake.", "Green light: go."][light]
		if light != 2 and next_x >= stop_line(crossed):
			next_x = stop_line(crossed)
			if speed > 80 and not blocked_signal:
				game.sound("hurt")
			blocked_signal = true
			speed = 0
		else:
			blocked_signal = false
			if next_x >= stop_line(crossed): crossed += 1
	var lateral := steering * 248
	for turn in turns:
		if p.position.x >= turn[0] - 175 and p.position.x < turn[0] + turn[1]:
			hint = "Sharp bend. Brake before entering."
		if p.position.x >= turn[0] and p.position.x < turn[0] + turn[1] and speed > float(turn[2]):
			lateral += turn[3] * minf(185, (speed - float(turn[2])) * 2.0)
			var next_y := p.position.y + lateral * dt
			if next_y < LANES[0] - 2 or next_y > LANES[2] + 2:
				speed *= 0.51
				if game.hurt(): return
	p.position = Vector2(next_x, clampf(p.position.y + lateral * dt, LANES[0], LANES[2]))
	car.position = p.position
	game.hint_label.text = game.loc(hint)
	if not checkpoint_passed and p.position.x >= checkpoint_x():
		checkpoint_passed = true
		game.checkpoint = Vector2(checkpoint_x(), LANES[1])
		game.checkpoint_active = true
		game.sound("magic")
	for actor in traffic:
		var delta: Vector2 = actor.node.position - p.position
		if absf(delta.x) < 67 and absf(delta.y) < 25:
			if p.invincible <= 0 and game.red_time <= 0: speed *= 0.45
			if game.hurt(): return
			break
	if p.position.x >= exit_x:
		arrived = true
		driving = false
		p.sprite.show()
		p.position.y = 579
		p.velocity = Vector2.ZERO
		car.position.y = 579
		game.sound("select")
