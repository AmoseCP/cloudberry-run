extends Node2D
# New-course interactions run only while the game is playing.
var game: Node
var data: Dictionary
var theme_name := "grass"
var time := 0.0
var checkpoint_index := -1
var flags: Array[Dictionary] = []
var lifts: Array[Dictionary] = []
var ice: Array[Rect2] = []
var vents: Array[Dictionary] = []
var bridges: Array[Dictionary] = []
var key_node: Sprite2D
var gate: StaticBody2D
var gate_sprites: Array[Sprite2D] = []
var has_key := false
var gate_open := false
var gate_lock: Sprite2D
var signs: Array[Dictionary] = []

func build(spec: Dictionary, theme_: String) -> void:
	data = spec
	theme_name = theme_
	for tiles in data.ice:
		ice.append(Rect2(tiles[0] * 64, 600, (tiles[1] - tiles[0]) * 64, 18))
	for x in range(data.length):
		if in_gap(x):
			if game.level_index >= 6:
				game.sprite("lava_top", Vector2(x * 64 + 32, 750))
			continue
		game.platform(Rect2(x * 64, 608, 64, 192), theme_name, true)
		if on_ice(Vector2(x * 64 + 32, 584)):
			var sheen := ColorRect.new()
			sheen.position = Vector2(x * 64, 608)
			sheen.size = Vector2(64, 10)
			sheen.color = Color("8cdce9")
			sheen.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(sheen)
		if x % 9 == 5:
			var decoration := "bush"
			if theme_name == "snow": decoration = "snow"
			if theme_name == "stone": decoration = "rock"
			if theme_name == "purple": decoration = "mushroom_red"
			game.sprite(decoration, Vector2(x * 64 + 32, 576))
	for shelf in data.shelves:
		game.platform(Rect2(shelf[0] * 64, shelf[1], shelf[2] * 64, 24), theme_name, false, true)
		for dx in range(shelf[2]):
			game.add_pickup(Vector2((shelf[0] + dx) * 64 + 32, shelf[1] - 40), false)
	for x in range(5, data.length - 5, 5):
		if not in_gap(x): game.add_pickup(Vector2(x * 64 + 32, 562), false)
	for gem in data.gems:
		game.add_pickup(Vector2(gem[0] * 64 + 32, gem[1]), true)
	for patrol in data.enemies:
		var s: Sprite2D = game.sprite("slime_normal_walk_a", Vector2(patrol[0] * 64, 580), "Enemies")
		game.enemies.append({"node": s, "left": patrol[1] * 64, "right": patrol[2] * 64, "direction": -1.0, "alive": true})
	for x in data.spikes:
		game.sprite("spikes", Vector2(x * 64 + 32, 582))
		game.hazards.append(Rect2(x * 64 + 8, 584, 48, 24))
	for x in data.checkpoints:
		var flag: Sprite2D = game.sprite("flag_blue_a", Vector2(x * 64, 546), "Tiles", Vector2(96, 96))
		flags.append({"node": flag, "pos": Vector2(x * 64, 520)})
	for lift in data.lifts: make_lift(lift)
	for bridge in data.bridges: make_bridge(bridge)
	for vent in data.vents: make_vent(vent)
	if data.has("key"):
		key_node = game.sprite("key_yellow", Vector2(data.key[0] * 64 + 32, data.key[1]), "Tiles", Vector2(48, 48))
		gate = StaticBody2D.new()
		gate.position = Vector2(data.gate * 64, 512)
		add_child(gate)
		add_shape(gate, Vector2(64, 192))
		gate_sprites.append(game.sprite("door_closed", gate.position + Vector2(0, 48), "Tiles", Vector2(64, 96)))
		gate_sprites.append(game.sprite("door_closed_top", gate.position - Vector2(0, 48), "Tiles", Vector2(64, 96)))
		gate_lock = game.sprite("lock_yellow", gate.position, "Tiles", Vector2(40, 40))
	for sign in data.signs:
		game.sprite("sign_right", Vector2(sign[0] * 64, 576))
		signs.append({"x": sign[0] * 64.0, "text": sign[1]})
	game.goal_x = (data.length - 4) * 64
	game.sprite("flag_green_a", Vector2(game.goal_x, 512), "Tiles", Vector2(160, 160))
	if game.level_index == game.LEVEL_NAMES.size() - 1:
		for i in range(3):
			game.platform(Rect2(game.goal_x + 120 + i * 64, 416 - (64 if i == 1 else 0), 64, 32), "stone")
			game.sprite("window", Vector2(game.goal_x + 152 + i * 64, 480))

func in_gap(tile: int) -> bool:
	for gap in data.gaps:
		if tile >= gap[0] and tile <= gap[1]: return true
	return false

func add_shape(body: PhysicsBody2D, size_: Vector2) -> CollisionShape2D:
	var shape := RectangleShape2D.new()
	shape.size = size_
	var collision := CollisionShape2D.new()
	collision.shape = shape
	body.add_child(collision)
	return collision

func make_lift(spec: Array) -> void:
	var body := AnimatableBody2D.new()
	body.position = Vector2(spec[0] * 64 + 64, spec[1])
	add_child(body)
	add_shape(body, Vector2(128, 20))
	for dx in [-32, 32]:
		var s := Sprite2D.new()
		s.texture = game.tex("Tiles", "bridge")
		s.position.x = dx
		body.add_child(s)
	lifts.append({"body": body, "origin": body.position, "rise": spec[1] - spec[2], "period": spec[3]})
	for y in range(int(spec[2]), int(spec[1]), 48):
		var chain: Sprite2D = game.sprite("chain", Vector2(body.position.x, y), "Tiles", Vector2(24, 48))
		chain.z_index = -1

func make_bridge(spec: Array) -> void:
	var body := StaticBody2D.new()
	body.position = Vector2((spec[0] + spec[1] / 2.0) * 64, 620)
	add_child(body)
	add_shape(body, Vector2(spec[1] * 64, 24))
	var sprites: Array[Sprite2D] = []
	for x in range(spec[1]):
		sprites.append(game.sprite("bridge_logs", Vector2((spec[0] + x) * 64 + 32, 620)))
	bridges.append({"body": body, "rect": Rect2(spec[0] * 64, 600, spec[1] * 64, 32), "sprites": sprites, "timer": -1.0, "state": "ready"})

func make_vent(spec: Array) -> void:
	var pos := Vector2(spec[0] * 64 + 32, 576)
	game.sprite("torch_off", pos)
	var flame: Sprite2D = game.sprite("torch_on_a", pos - Vector2(0, 48), "Tiles", Vector2(64, 144))
	var indicator: Label = game.label("SAFE", 19, Color("173e43"))
	indicator.position = pos + Vector2(-38, -142)
	add_child(indicator)
	vents.append({"pos": pos, "offset": spec[1], "flame": flame, "label": indicator, "state": "", "rect": Rect2(pos.x - 24, 464, 48, 144)})

func vent_state(vent: Dictionary) -> String:
	var phase := fposmod(time + vent.offset, 5.6)
	if phase < 2.6: return "SAFE"
	if phase < 3.6: return "! WARNING"
	return "FIRE"

func on_ice(player_position: Vector2) -> bool:
	var feet := player_position + Vector2(0, 24)
	for patch in ice:
		if patch.grow(3).has_point(feet): return true
	return false

func can_finish() -> bool:
	return gate == null or gate_open

func reset_mechanisms() -> void:
	# Respawn starts a predictable cycle and restores every timed bridge.
	time = 0
	for bridge in bridges:
		bridge.timer = -1.0
		bridge.state = "ready"
		bridge.body.collision_layer = 1
		for s in bridge.sprites:
			s.show()
			s.modulate = Color.WHITE

func _physics_process(dt: float) -> void:
	if game.mode != "playing": return
	time += dt
	if game.level_index == 3: queue_redraw()
	var player_rect: Rect2 = game.player.hitbox()
	for lift in lifts:
		lift.body.position = lift.origin - Vector2(0, lift.rise * (1 - cos(time * TAU / lift.period)) * 0.5)
	for i in range(flags.size()):
		if i <= checkpoint_index: continue
		if absf(game.player.position.x - flags[i].pos.x) < 44 and game.player.position.y > 450:
			checkpoint_index = i
			game.checkpoint = flags[i].pos
			game.checkpoint_active = true
			flags[i].node.texture = game.tex("Tiles", "flag_green_a")
			game.sound("magic")
			game.burst(flags[i].pos, Color("b8db8b"))
	if key_node != null and not has_key:
		if game.player.position.distance_to(key_node.position) < 44:
			has_key = true
			key_node.hide()
			game.sound("gem")
			game.burst(key_node.position, Color("f5cf6e"))
	if has_key and not gate_open and gate != null and absf(game.player.position.x - gate.position.x) < 100:
		gate_open = true
		gate_lock.hide()
		gate.collision_layer = 0
		gate_sprites[0].texture = game.tex("Tiles", "door_open")
		gate_sprites[1].texture = game.tex("Tiles", "door_open_top")
		game.sound("magic")
	for vent in vents:
		var state := vent_state(vent)
		if state != vent.state:
			if absf(game.player.position.x - vent.pos.x) < 550:
				if state == "! WARNING": game.sound("select")
				if state == "FIRE": game.sound("throw")
			vent.state = state
		vent.label.text = game.loc(state)
		vent.flame.visible = state != "SAFE"
		vent.flame.modulate = Color(1, 0.75, 0.2, 0.35) if state == "! WARNING" else Color.WHITE
		if state == "FIRE" and vent.rect.intersects(player_rect): game.hurt()
	for bridge in bridges:
		if bridge.state == "ready" and bridge.rect.intersects(player_rect) and game.player.is_on_floor():
			bridge.state = "warning"
			bridge.timer = 1.45
			game.sound("bump")
		if bridge.timer >= 0:
			bridge.timer -= dt
			if bridge.state == "warning":
				for s in bridge.sprites: s.modulate = Color("ffbb6b") if int(time * 10) % 2 else Color.WHITE
			if bridge.timer <= 0:
				if bridge.state == "warning":
					bridge.state = "gone"
					bridge.timer = 3.2
					bridge.body.collision_layer = 0
					for s in bridge.sprites: s.modulate = Color(1, 1, 1, 0.12)
				else:
					bridge.state = "ready"
					bridge.timer = -1.0
					bridge.body.collision_layer = 1
					for s in bridge.sprites: s.modulate = Color.WHITE
	var hint: String = game.loc("Reach the green flag  >   Gems %d/3   Checkpoints %d/2") % [game.gems_collected, checkpoint_index + 1]
	if gate != null and not gate_open: hint += game.loc("   |   Key: ") + game.loc("FOUND" if has_key else "upper trail")
	if on_ice(game.player.position): hint = game.loc("ICE  /  Steer against your movement to brake.")
	for sign in signs:
		if absf(game.player.position.x - sign.x) < 175:
			hint = game.loc(sign.text).replace("\n", "  /  ")
	game.hint_label.text = hint

# Painted landmarks sit behind the playable terrain.
func _draw() -> void:
	if game == null: return
	if game.level_index == 3:
		for tile in [12, 58, 100]:
			var hub := Vector2(tile * 64, 344)
			draw_colored_polygon(PackedVector2Array([hub + Vector2(-14, 0), hub + Vector2(14, 0), hub + Vector2(38, 264), hub + Vector2(-38, 264)]), Color("d2ae82"))
			for blade in range(4):
				var angle := time * 0.7 + blade * PI / 2
				var points := PackedVector2Array()
				for v in [Vector2(7, -3), Vector2(89, -17), Vector2(94, 3), Vector2(8, 7)]:
					points.append(hub + v.rotated(angle))
				draw_colored_polygon(points, Color("fcf0cc"))
			draw_circle(hub, 10, Color("765848"))
	elif game.level_index == 4:
		for tile in [7, 20, 43, 48, 82, 88, 125, 130]:
			var trunk := Vector2(tile * 64, 355)
			draw_rect(Rect2(trunk, Vector2(28, 253)), Color("a08266"))
			for offset in [Vector2(-50, 0), Vector2(10, -40), Vector2(64, 0)]:
				draw_circle(trunk + offset, 70, Color("79ae8a"))
	elif game.level_index == game.LEVEL_NAMES.size() - 1:
		var base := Vector2(game.goal_x + 82, 608)
		draw_rect(Rect2(base + Vector2(0,-178), Vector2(192,178)), Color("b3b3c6"))
		for i in range(6):
			draw_rect(Rect2(base + Vector2(32*i,-195), Vector2(19,25)), Color("b3b3c6"))
