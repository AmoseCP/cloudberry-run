extends Node2D

const Springs = preload("res://scripts/chapters/springs.gd")
const Wind = preload("res://scripts/chapters/wind.gd")
const Belts = preload("res://scripts/chapters/belts.gd")
const Lifts = preload("res://scripts/chapters/lifts.gd")
const Beams = preload("res://scripts/chapters/beams.gd")
const Moon = preload("res://scripts/chapters/moon.gd")
const Magnets = preload("res://scripts/chapters/magnets.gd")
const Switches = preload("res://scripts/chapters/switches.gd")
const Portals = preload("res://scripts/chapters/portals.gd")
const Shields = preload("res://scripts/chapters/shields.gd")
const Rocks = preload("res://scripts/chapters/rocks.gd")
const Finale = preload("res://scripts/chapters/finale.gd")
var sprint_started := -1.0
var game: Node
var variant := 0
var kind := 0
var gates: Array[Dictionary] = []
var gems: Array[Vector2] = []
var checkpoint_x := 0.0
var checkpoint_passed := false
var track_time := 0.0
var beam_states: Array[int] = []
var riding := false
var ride_gate: Dictionary
var ride_time := 0.0
var shadows: Array[Sprite2D] = []
var shield := 0.0
var plates: Array[Dictionary] = []

func build(index: int) -> void:
	kind = index / 5
	variant = index % 5
	var routes := [Springs.ROUTES, Wind.ROUTES, Belts.ROUTES, Lifts.ROUTES, Beams.ROUTES, Moon.ROUTES, Magnets.ROUTES, Switches.ROUTES, Portals.ROUTES, Shields.ROUTES]
	var route: Array
	match kind:
		13: route = Rocks.ROUTES[variant]
		14: route = Finale.ROUTES[variant]
		_: route = routes[kind][variant]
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
		var mechanism: int = int(gap[2]) if kind == 14 else kind
		var sprite: Sprite2D = game.sprite("spring" if mechanism == 0 else ("bridge" if mechanism == 3 else "sign_right"), Vector2(launch_x, 580))
		gates.append({"x": launch_x, "end": cursor * 64.0, "node": sprite, "mechanism": mechanism})
	add_ground(cursor, length, theme)
	if kind == 13:
		for gate in gates:
			gate.node.texture = game.tex("Tiles", "rock")
			gate.node.position.y = 270
			var shadow := Sprite2D.new()
			shadow.texture = game.tex("Tiles", "rock")
			shadow.position = Vector2(gate.x, 598)
			shadow.scale = Vector2(1.18, 0.23)
			shadow.modulate = Color(0.14, 0.2, 0.27, 0.52)
			add_child(shadow)
			shadows.append(shadow)
	if kind == 9:
		for gate in gates:
			gate.node.hide()
			game.sprite("gem_blue", Vector2(gate.x - 195 - variant * 11, 557))
	if kind == 7:
		for gate in gates:
			gate.node.hide()
			gate.progress = 0
			var count := 2 if variant < 2 else 3
			gate.plate_count = count
			for step in range(count):
				var pos := Vector2(gate.x - 340 + 104 * step, 565)
				var mark: Label = game.label(str(step + 1), 24, Color("443556"))
				mark.position = pos - Vector2(8, 38)
				add_child(mark)
				var plate: Sprite2D = game.sprite("gem_blue", pos)
				plates.append({"node": plate, "x": pos.x, "gate": gate, "step": step})
	var mid: Array = route[route.size() / 2]
	checkpoint_x = (int(mid[0]) + int(mid[1]) + 3) * 64
	game.sprite("flag_blue_a", Vector2(checkpoint_x, 547), "Tiles", Vector2(96, 96))
	game.sprite("flag_green_a", Vector2(game.goal_x, 512), "Tiles", Vector2(160, 160))
	queue_redraw()
	for gate_index in [0, 1, gates.size() - 1]:
		var gem := Vector2(float(gates[gate_index].end) + 215, 552)
		gems.append(gem)
		game.add_pickup(gem, true)
		for offset in [-90, 90]:
			game.add_pickup(gem + Vector2(offset, 0), false)

func add_ground(start: int, end: int, theme: String) -> void:
	game.platform(Rect2(start * 64, 608, (end - start) * 64, 192), theme, true)

func update_route(dt: float) -> void:
	var p: CharacterBody2D = game.player
	track_time += dt
	if not checkpoint_passed and absf(p.position.x - checkpoint_x) < 44:
		checkpoint_passed = true
		game.checkpoint_active = true
		game.checkpoint = Vector2(checkpoint_x, 520)
		game.sound("magic")
	if kind == 1:
		update_wind(p, dt)
		return
	if kind == 2:
		update_belts(p, dt)
		return
	if kind == 3:
		update_lifts(p, dt)
		return
	if kind == 4:
		update_beams(p)
		return
	if kind == 5:
		game.hint_label.text = game.loc("Low gravity allows long jumps. Brake before landing.")
		return
	if kind == 6:
		update_magnets(p, dt)
		return
	if kind == 7:
		update_switches(p)
		return
	if kind == 8:
		update_portals(p)
		return
	if kind == 9:
		update_shield(p, dt)
		return
	if kind == 13:
		update_rocks(p)
		return
	if kind == 14:
		update_finale(p, dt)
		return
	for gate in gates:
		if p.is_on_floor() and absf(p.position.x - gate.x) < 26 and p.position.y > 550:
			p.velocity.y = -825
			p.coyote = 0
			game.sound("jump")
			break
	game.hint_label.text = game.loc("Run over the springs to cross wide gaps.")

func update_wind(p: CharacterBody2D, dt: float) -> void:
	game.hint_label.text = game.loc("Hold jump in the rising wind to glide across.")
	for gate in gates:
		if p.position.x < gate.x - 45 or p.position.x > gate.end + 25: continue
		if Input.is_action_pressed("jump"):
			p.velocity.y = move_toward(p.velocity.y, -105 if p.position.y > 480 else 65, dt * 4200)
		return

func _draw() -> void:
	if kind == 14:
		for gate in gates:
			if gate.mechanism == 1:
				draw_rect(Rect2(gate.x - 45, 335, gate.end - gate.x + 70, 273), Color(0.3, 0.8, 0.9, 0.24))
			elif gate.mechanism == 8:
				for x in [gate.x, gate.end + 40]:
					draw_arc(Vector2(x, 575), 30, PI, TAU, 24, Color("a384cf"), 8, true)
			elif gate.mechanism == 4:
				var index := gates.find(gate)
				var colors := [Color("77cbb5"), Color("f7bb55"), Color("ee5573")]
				var phase := beam_phase(index)
				draw_circle(Vector2(gate.x, 370), 10, colors[phase])
				if phase == 2:
					draw_rect(Rect2(gate.x - 8, 382, 16, 226), colors[phase])
		if variant == 1:
			var x: float = gates.back().end + 336
			for i in range(4):
				for j in range(3):
					var paint := Color("f7e8b8") if (i + j) % 2 == 0 else Color("748295")
					draw_rect(Rect2(x + j * 10, 561 + i * 11, 10, 11), paint)
		return
	if kind == 2:
		for i in range(gates.size()):
			var x: float = gates[i].x - 285
			draw_rect(Rect2(x, 588, 310, 20), Color("7c91a5"))
			for arrow in range(6):
				var direction := belt_direction(i)
				var start := Vector2(x + 25 + arrow * 45, 598)
				draw_polyline(PackedVector2Array([start + Vector2(-7 * direction, -5), start, start + Vector2(-7 * direction, 5)]), Color("f9de93"), 3)
		return
	if kind == 4:
		for i in range(gates.size()):
			var gate := gates[i]
			var color: Color = [Color("77cbb5"), Color("f7bb55"), Color("ee5573")][beam_phase(i)]
			draw_rect(Rect2(gate.x - 17, 362, 34, 18), Color("344256"))
			draw_circle(Vector2(gate.x, 370), 6, color)
			if beam_phase(i) == 2:
				draw_rect(Rect2(gate.x - 8, 380, 16, 228), color)
		return
	if kind == 6:
		for gate in gates:
			draw_rect(Rect2(gate.x - 53, 397, gate.end - gate.x + 154, 14), Color("7065a3"))
			for x in range(int(gate.x - 45), int(gate.end + 83), 43):
				draw_line(Vector2(x, 415), Vector2(x, 465), Color(0.48, 0.63, 0.92, 0.32), 5)
		return
	if kind == 7:
		for gate in gates:
			if gate.progress < gate.plate_count:
				draw_rect(Rect2(gate.x - 9, 358, 18, 250), Color("8e6caa"))
		return
	if kind == 8:
		for i in range(gates.size()):
			var gate := gates[i]
			var paint: Color = [Color("9d72d2"), Color("53aab3"), Color("d890a7")][i % 3]
			for x in [gate.x, gate.end + 40]:
				draw_arc(Vector2(x, 568), 32, PI, TAU, 24, paint, 8, true)
				draw_line(Vector2(x - 32, 568), Vector2(x - 32, 603), paint, 8, true)
				draw_line(Vector2(x + 32, 568), Vector2(x + 32, 603), paint, 8, true)
		return
	if kind == 9:
		for gate in gates:
			draw_rect(Rect2(gate.x - 12, 402, 24, 206), Color(0.32, 0.68, 0.90, 0.55))
			if variant >= 3:
				draw_rect(Rect2(gate.x + 75, 402, 24, 206), Color(0.32, 0.68, 0.90, 0.55))
		if shield > 0:
			draw_arc(game.player.position, 41, 0, TAU, 30, Color("8be7f8"), 3, true)
		return
	if kind != 1: return
	for gate in gates:
		var x: float = gate.x - 45
		draw_rect(Rect2(x, 320, gate.end + 25 - x, 288), Color(0.43, 0.83, 0.94, 0.20))
		while x + 28 < gate.end:
			for y in [394, 460, 530, 585]:
				draw_polyline(PackedVector2Array([Vector2(x + 18, y + 8), Vector2(x + 28, y), Vector2(x + 38, y + 8)]), Color("69aab7"), 3, true)
			x += 62

func belt_direction(index: int) -> float:
	return -1.0 if (index + variant) % 2 == 1 else 1.0

func update_belts(p: CharacterBody2D, dt: float) -> void:
	game.hint_label.text = game.loc("Conveyors push both ways. Jump at the edge.")
	if not p.is_on_floor(): return
	for i in range(gates.size()):
		var gate := gates[i]
		if p.position.x > gate.x - 285 and p.position.x < gate.x + 20:
			p.position.x += dt * belt_direction(i) * (72 + variant * 12)
			return

func update_lifts(p: CharacterBody2D, dt: float) -> void:
	game.hint_label.text = game.loc("Wait at the edge and ride the mine lift.")
	if riding:
		ride_time += dt
		var t := minf(ride_time / (2.35 - variant * 0.13), 1)
		var pos := Vector2(lerpf(ride_gate.x, ride_gate.end + 28, t), 583 - sin(t * PI) * (116 + variant * 25))
		p.position = pos
		ride_gate.node.position = pos + Vector2(0, 19)
		if t == 1:
			p.velocity = Vector2.ZERO
			riding = false
		return
	for i in range(gates.size()):
		var gate := gates[i]
		var ready_for_lift := fposmod(track_time + i, 3.2) < 1.45
		gate.node.position = Vector2(gate.x, 602 if ready_for_lift else 536)
		if not p.is_on_floor() or absf(p.position.x - gate.x) > 37: continue
		if not ready_for_lift:
			p.position.x = minf(p.position.x, gate.x - 6)
			continue
		riding = true
		ride_gate = gate
		ride_time = 0
		game.sound("select")
		break

func reset_after_respawn() -> void:
	riding = false
	shield = 0
	sprint_started = -1

func beam_phase(index: int) -> int:
	var time := fposmod(track_time + index * (1.1 + variant * 0.12), 4.6)
	var extra := 0.7 if game.options.assists & game.Options.TIMING else 0.0
	if time < 1.85 - variant * 0.085 + extra: return 0
	return 1 if time < 2.4 - variant * 0.085 + extra else 2

func update_beams(p: CharacterBody2D) -> void:
	game.hint_label.text = game.loc("Wait for the beam to turn green before crossing.")
	var states: Array[int] = []
	for i in range(gates.size()):
		var phase := beam_phase(i)
		states.append(phase)
		if phase == 2 and absf(p.position.x - gates[i].x) < 25 and p.position.y > 370:
			game.hurt()
	if states != beam_states:
		beam_states = states
		queue_redraw()

func update_magnets(p: CharacterBody2D, dt: float) -> void:
	game.hint_label.text = game.loc("Hold up to attach to the magnetic rail. Release to drop.")
	if not Input.is_action_pressed("fly_up"): return
	for gate in gates:
		if p.position.x < gate.x - 53 or p.position.x > gate.end + 94: continue
		p.velocity.y = move_toward(p.velocity.y, clampf((462 - p.position.y) * 7, -325, 155), dt * 6300)
		return

func update_switches(p: CharacterBody2D) -> void:
	game.hint_label.text = game.loc("Press up at the numbered switches in order.")
	if Input.is_action_just_pressed("fly_up"):
		for plate in plates:
			if absf(p.position.x - plate.x) > 39 or p.position.y < 513: continue
			if plate.step == plate.gate.progress:
				plate.gate.progress += 1
				plate.node.modulate = Color("c5e88e")
				game.sound("magic")
				queue_redraw()
			break
	for gate in gates:
		if gate.progress < gate.plate_count and absf(p.position.x - gate.x) < 28:
			p.position.x = minf(p.position.x, gate.x - 23)
			p.velocity.x = 0

func update_portals(p: CharacterBody2D) -> void:
	game.hint_label.text = game.loc("Stand in a colored arch and press up to teleport.")
	if not p.is_on_floor() or not Input.is_action_just_pressed("fly_up"): return
	for gate in gates:
		if absf(p.position.x - gate.x) >= 37: continue
		burst_portal(p.position)
		p.position = Vector2(gate.end + 40, 582)
		p.velocity.y = 0
		burst_portal(p.position)
		game.sound("magic")
		return

func burst_portal(at: Vector2) -> void:
	game.burst(at, Color("bdbdf0"))

func update_shield(p: CharacterBody2D, dt: float) -> void:
	shield = maxf(0, shield - dt)
	for gate in gates:
		var charger: float = gate.x - 195 - variant * 11
		if absf(p.position.x - charger) < 42 and Input.is_action_just_pressed("fly_up"):
			shield = 2.0 - variant * 0.18
			game.sound("magic")
		var in_field := absf(p.position.x - gate.x) < 25 or (variant >= 3 and absf(p.position.x - gate.x - 87) < 25)
		if in_field and shield <= 0 and p.position.y > 388:
			game.hurt()
			break
	game.hint_label.text = game.loc("Press up at a blue crystal, then race across the electric curtain.")
	if shield > 0:
		game.hint_label.text += "  %0.1fs" % shield
	queue_redraw()

func rock_phase(index: int) -> float:
	return fposmod(track_time + index * (1.2 + variant * 0.14), 5.4 - variant * 0.19)

func update_rocks(p: CharacterBody2D) -> void:
	game.hint_label.text = game.loc("Watch the shadow. Wait for the falling rock to clear.")
	for i in range(gates.size()):
		var gate := gates[i]
		var phase := rock_phase(i)
		var y := 290.0
		if phase >= 1.6:
			y = 290 + pow(minf(1, (phase - 1.6) * 0.97), 2) * 297
		gate.node.position.y = y
		gate.node.visible = phase >= 1.6 and phase < 2.9
		shadows[i].visible = phase >= 0.85 and phase < 2.92
		if gate.node.visible and absf(p.position.x - gate.x) < 39 and absf(p.position.y - y) < 41:
			game.hurt()
			if game.mode != "playing": return

func update_finale(p: CharacterBody2D, dt: float) -> void:
	var message := "Use the trail mechanisms to reach home."
	if variant == 1 and p.position.x >= gates.back().end + 336:
		if sprint_started < 0: sprint_started = track_time
		game.hint_label.text = game.loc("Final sprint: hold run to the flag.") + "  %.1fs" % (track_time - sprint_started)
		return
	for i in range(gates.size()):
		var gate := gates[i]
		if p.position.x < gate.x - 200 or p.position.x > gate.end + 60: continue
		match int(gate.mechanism):
			0:
				message = "Run over the springs to cross wide gaps."
				if p.is_on_floor() and absf(p.position.x - gate.x) < 26:
					p.velocity.y = -825
					p.coyote = 0
					game.sound("jump")
			1:
				message = "Hold jump in the rising wind to glide across."
				if p.position.x >= gate.x - 45 and Input.is_action_pressed("jump"):
					p.velocity.y = move_toward(p.velocity.y, -105 if p.position.y > 480 else 65, dt * 4200)
			4:
				message = "Wait for the beam to turn green before crossing."
				if beam_phase(i) == 2 and absf(p.position.x - gate.x) < 25:
					game.hurt()
			8:
				message = "Stand in a colored arch and press up to teleport."
				if p.is_on_floor() and absf(p.position.x - gate.x) < 37 and Input.is_action_just_pressed("fly_up"):
					p.position = Vector2(gate.end + 40, 582)
					p.velocity.y = 0
					burst_portal(p.position)
					game.sound("magic")
		break
	game.hint_label.text = game.loc(message)
	queue_redraw()

func sprint_result() -> float:
	return track_time - sprint_started if sprint_started >= 0 else -1.0
