extends SceneTree
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func frames(count: int) -> void:
	for i in range(count): await physics_frame

func check(ok: bool, name_: String) -> void:
	print("PASS " if ok else "FAIL ", name_)
	if not ok: failures += 1

func stopping_distance(game: Node, x: float) -> float:
	game.player.position = Vector2(x, 548)
	game.player.velocity = Vector2.ZERO
	await frames(32)
	Input.action_press("right")
	await frames(50)
	Input.action_release("right")
	var start: float = game.player.position.x
	await frames(145)
	return game.player.position.x - start

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.start_level(5)
	var dry := await stopping_distance(game, 140)
	var ice := await stopping_distance(game, 660)
	check(ice > dry + 120, "Ice stopping distance exceeds dry ground")
	game.start_level(6)
	var bridge = game.course.bridges[0]
	game.player.position = Vector2(bridge.rect.get_center().x, 540)
	await frames(40)
	check(bridge.state == "warning", "Bridge warns after landing")
	game.show_pause()
	var timer: float = bridge.timer
	await frames(30)
	check(bridge.timer == timer, "Pause freezes bridge countdown")
	game.resume()
	await frames(90)
	check(bridge.state == "gone" and bridge.body.collision_layer == 0, "Bridge drops and removes support")
	game.player.position = Vector2(140, 540)
	game.player.velocity = Vector2.ZERO
	await frames(210)
	check(bridge.state == "ready" and bridge.body.collision_layer == 1, "Bridge rebuilds collision")
	var vent = game.course.vents[0]
	game.course.time = 2.7
	game.player.position = Vector2(vent.pos.x, 581)
	await frames(3)
	check(vent.state == "! WARNING" and game.hearts == 3, "Flame warning precedes damage")
	await frames(60)
	check(vent.state == "FIRE" and game.hearts == 2, "Active flame damages player once")
	game.start_level(7)
	game.player.position = Vector2(game.goal_x + 8, 570)
	await frames(3)
	check(game.mode == "playing", "Locked final gate prevents premature victory")
	game.player.position = game.course.key_node.position
	await frames(2)
	game.player.position = game.course.gate.position - Vector2(65, -68)
	await frames(2)
	check(game.course.gate_open, "Collected key opens gate")
	game.start_level(game.LEVEL_NAMES.size() - 1)
	if game.dive != null: game.dive.landed = true
	if game.flight != null: game.flight.landed = true
	if game.city != null: game.city.arrived = true
	if game.expedition != null: game.expedition.section = game.expedition.rooms.size()
	game.player.position = Vector2(game.goal_x + 8, 570)
	await frames(3)
	check(game.mode == "won" and game.completed, "Final trail shows campaign completion")
	game.completed = false
	game.unlocked = 0
	game.load_progress()
	check(game.completed and game.unlocked == game.LEVEL_NAMES.size() - 1, "Final completion reloads from disk")
	DirAccess.remove_absolute(game.save_path)
	for node in game.get_children():
		if node is AudioStreamPlayer: node.stop()
	await create_timer(0.2).timeout
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
