extends Node2D

# Each gate lists its world x, open lane center, and opening half-height.
const ROUTES = [
	[[1450, 420, 110], [2240, 300, 110], [3030, 190, 105], [3880, 345, 110], [4700, 450, 100]],
	[[1420, 342, 100], [2100, 185, 100], [2780, 360, 95], [3560, 470, 95], [4280, 255, 95], [4990, 385, 92]],
	[[1420, 198, 94], [2010, 405, 95], [2670, 235, 90], [3410, 438, 95], [4080, 305, 90], [4790, 150, 90]],
	[[1430, 364, 92], [2040, 172, 90], [2620, 333, 90], [3320, 475, 85], [3900, 255, 85], [4490, 395, 80], [5070, 215, 80]],
	[[1440, 190, 86], [2020, 410, 86], [2590, 236, 82], [3270, 446, 82], [3820, 272, 80], [4400, 160, 80], [4960, 395, 78], [5500, 228, 76]],
]
const LAUNCH_X := 650.0
const TOP := 96.0
const BOTTOM := 546.0

const Gusts = preload("res://scripts/chapters/gusts.gd")
var shear: Array[Vector3] = []
var repair: Sprite2D
var game: Node
var stage := 0
var gates: Array
var flyers: Array[Dictionary] = []
var plane := Node2D.new()
var mounted := false
var landed := false
var checkpoint_passed := false
var landing_x := 0.0
var course_time := 0.0
var vertical_speed := 0.0

func build(index: int, advanced := false) -> void:
	stage = index
	gates = Gusts.ROUTES[stage] if advanced else ROUTES[stage]
	landing_x = gates.back()[0] + 630
	game.goal_x = landing_x + 510
	game.level_width = game.goal_x + 450
	var theme: String = game.THEMES[game.level_index]
	game.platform(Rect2(0, 608, 19 * 64, 192), theme, true)
	var runway_start := floorf((landing_x - 180) / 64) * 64
	game.platform(Rect2(runway_start, 608, ceilf((game.level_width - runway_start) / 64) * 64, 192), theme, true)
	game.sprite("flag_green_a", Vector2(game.goal_x, 512), "Tiles", Vector2(160, 160))
	add_child(plane)
	plane.position = Vector2(LAUNCH_X, 568)
	plane.z_index = 2
	plane.draw.connect(draw_plane)
	plane.queue_redraw()
	for i in range(gates.size()):
		var gate: Array = gates[i]
		var x: float = gate[0]
		var center: float = gate[1]
		var half: float = gate[2]
		for y in range(int(TOP), int(BOTTOM) + 25, 60):
			if absf(y - center) < half: continue
			var origin := Vector2(x, y)
			var kind := "fly"
			if stage == 1 or (stage == 4 and i % 3 == 0):
				kind = "balloon"
			elif stage == 2 or i % 2 == 0:
				kind = "bee"
			var flyer: Node2D
			if kind == "balloon":
				flyer = Node2D.new()
				flyer.position = origin
				add_child(flyer)
				flyer.draw.connect(draw_balloon.bind(flyer))
				flyer.queue_redraw()
			else:
				flyer = game.sprite(kind + "_a", origin, "Enemies", Vector2(64, 64))
			flyers.append({"node": flyer, "origin": origin, "phase": i * 1.7 + y * 0.021, "kind": kind})
		for offset in [-110, 0, 110]:
			game.add_pickup(Vector2(x + offset, center), i in [0, 2, 4] and offset == 0)
	if advanced:
		for i in range(gates.size() - 1):
			var edge: float = gates[i][0] + 150
			var end: float = gates[i + 1][0] + (35 if stage >= 2 else -100)
			shear.append(Vector3(edge, end, (70 + stage * 16) * (-1 if i % 2 == 0 else 1)))
		repair = game.sprite("heart", Vector2(flight_checkpoint_x() + 34, gates[3][1]))
	queue_redraw()

func draw_plane() -> void:
	plane.draw_line(Vector2(49, -15), Vector2(49, 17), Color("faf0ce"), 3, true)
	plane.draw_colored_polygon(PackedVector2Array([Vector2(-48,-16), Vector2(-28,-9), Vector2(18,-12), Vector2(44,-3), Vector2(30,10), Vector2(-29,11), Vector2(-46,3)]), Color("de8546"))
	plane.draw_circle(Vector2(4,-14), 14, Color("153e46"))
	plane.draw_circle(Vector2(8,-17), 8, Color("aee2ed"))
	plane.draw_colored_polygon(PackedVector2Array([Vector2(-16,3), Vector2(18,3), Vector2(1,26), Vector2(-29,20)]), Color("f8d276"))
	plane.draw_line(Vector2(-31,12), Vector2(-22,22), Color("153e46"), 3, true)
	plane.draw_circle(Vector2(-22,22), 6, Color("153e46"))

func draw_balloon(balloon: Node2D) -> void:
	balloon.draw_circle(Vector2(0, -7), 23, Color("964d75"))
	balloon.draw_circle(Vector2(-5, -11), 17, Color("eca1b7"))
	balloon.draw_line(Vector2(-12, 9), Vector2(-6, 22), Color("473344"), 2)
	balloon.draw_line(Vector2(12, 9), Vector2(6, 22), Color("473344"), 2)
	balloon.draw_rect(Rect2(-8, 22, 16, 10), Color("b47943"))

func _draw() -> void:
	if gates.is_empty(): return
	for gate in gates:
		for offset in [-68, 68]:
			var pos := Vector2(gate[0], gate[1] + offset)
			draw_arc(pos, 12, 0, TAU, 20, Color("f6e6a1"), 2, true)
	for gust in shear:
		draw_rect(Rect2(gust.x, TOP, gust.y - gust.x, BOTTOM - TOP), Color(0.26, 0.63, 0.82, 0.10))
		for x in range(int(gust.x + 44), int(gust.y), 103):
			for y in [216, 330, 447]:
				var dy := signf(gust.z) * 10
				draw_polyline(PackedVector2Array([Vector2(x - 8, y - dy), Vector2(x, y), Vector2(x + 8, y - dy)]), Color("6c9eab"), 3, true)
	var checkpoint_x := flight_checkpoint_x()
	draw_line(Vector2(checkpoint_x, TOP), Vector2(checkpoint_x, BOTTOM), Color(0.3, 0.58, 0.65, 0.28), 3, true)

func flight_checkpoint_x() -> float:
	# Restart between obstacle groups, clear of collision on both sides.
	return lerpf(gates[2][0], gates[3][0], 0.4)

func reset_after_respawn() -> void:
	landed = false
	mounted = checkpoint_passed
	vertical_speed = 0
	plane.position = game.player.position if mounted else Vector2(LAUNCH_X, 568)
	plane.rotation = 0
	game.player.sprite.visible = not mounted

func fly(dt: float) -> void:
	course_time += dt * game.options.travel_rate()
	for flyer in flyers:
		var origin: Vector2 = flyer.origin
		var phase: float = flyer.phase + course_time * (1.4 + stage * 0.19)
		flyer.node.position = origin + Vector2(cos(phase) * stage * 11, sin(phase) * (3 + stage * 6))
		var frame := "a" if int(course_time * 9) % 2 == 0 else "b"
		if flyer.kind != "balloon":
			flyer.node.texture = game.tex("Enemies", flyer.kind + "_" + frame)
	if landed:
		game.hint_label.text = game.loc("Run to the green flag.")
		return
	if not mounted:
		game.hint_label.text = game.loc("Walk right to board the plane.")
		if game.player.position.x < LAUNCH_X - 34: return
		mounted = true
		game.player.velocity = Vector2.ZERO
		game.player.position = plane.position
		game.player.sprite.hide()
		game.sound("jump")
	game.hint_label.text = game.loc("Dodge the flyers.")
	var p: CharacterBody2D = game.player
	var speed: float = (231.0 + stage * 20) * game.options.travel_rate()
	var target_y: float
	if p.position.x < LAUNCH_X + 350:
		target_y = 425
		vertical_speed = clampf((target_y - p.position.y) * 3, -290, 260)
	elif p.position.x >= landing_x - 340:
		vertical_speed = clampf((576 - p.position.y) * 6, -300, 530)
		game.hint_label.text = game.loc("Preparing to land.")
	else:
		vertical_speed = move_toward(vertical_speed, Input.get_axis("fly_up", "fly_down") * 325, dt * 1950)
	p.position.x += dt * speed
	var bottom := 580.0 if p.position.x >= landing_x - 350 or p.position.x < LAUNCH_X + 350 else BOTTOM
	var drift := 0.0
	for gust in shear:
		if p.position.x >= gust.x and p.position.x <= gust.y:
			drift = gust.z
			game.hint_label.text = game.loc("Wind shear! Steer against the arrows.")
	p.position.y = clampf(p.position.y + (vertical_speed + drift) * dt, TOP, bottom)
	if repair != null and repair.visible and p.position.distance_to(repair.position) < 45 and game.hearts < 3:
		game.hearts = 3
		repair.hide()
		game.sound("magic")
	plane.position = p.position
	plane.rotation = clampf(vertical_speed * 0.00055, -0.23, 0.23)
	if not checkpoint_passed and p.position.x >= flight_checkpoint_x():
		checkpoint_passed = true
		game.checkpoint = Vector2(flight_checkpoint_x(), 336)
		game.checkpoint_active = true
		game.sound("magic")
	if checkpoint_passed and p.position.x < flight_checkpoint_x() + 320:
		game.hint_label.text = game.loc("Air checkpoint reached.")
	for flyer in flyers:
		var delta: Vector2 = flyer.node.position - p.position
		if absf(delta.x) < 53 and absf(delta.y) < 33:
			if game.hurt(): return
			break
	plane.modulate.a = 0.52 if p.invincible > 0 and int(course_time * 15) % 2 == 0 else 1.0
	if p.position.x >= landing_x and mounted:
		mounted = false
		landed = true
		p.sprite.show()
		p.velocity = Vector2.ZERO
		p.position.y = 578
		plane.position.y = 571
		plane.rotation = 0
		plane.modulate.a = 1
		game.sound("select")
