extends SceneTree
# A deterministic bot exercises real input and collision across the entire course.
var game: Node
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var failed := false
	for level in range(game.Levels.FIRST_FLIGHT):
		game.lives = 3
		game.start_level(level)
		Input.action_press("right")
		Input.action_press("run")
		Input.action_press("fire")
		var steps := 0
		var stuck := 0
		var furthest := 0.0
		while game.mode == "playing" and steps < 12000:
			await physics_frame
			steps += 1
			var p = game.player
			if p.position.x > furthest + 10:
				furthest = p.position.x
				stuck = 0
			else: stuck += 1
			if stuck > 900: break
			if p.is_on_floor():
				var origin: Vector2 = p.position + Vector2(80 if level >= 8 else 105, 0)
				var query := PhysicsRayQueryParameters2D.create(origin, origin + Vector2(0, 250), 1)
				var should_jump: bool = p.get_world_2d().direct_space_state.intersect_ray(query).is_empty()
				if game.course != null and game.course.key_node != null and not game.course.has_key:
					var key_x: float = game.course.key_node.position.x
					var distance: float = key_x - p.position.x
					if (distance > 465 and distance < 515) or (distance > 200 and distance < 235): should_jump = true
				for enemy in game.enemies:
					var dx: float = enemy.node.position.x - p.position.x
					if enemy.alive and dx > 0 and dx < 120: should_jump = true
				for hazard in game.hazards:
					var dx: float = hazard.position.x - p.position.x
					if dx > 0 and dx < 120: should_jump = true
				if should_jump:
					Input.action_press("jump")
				else: Input.action_release("jump")
			elif p.velocity.y > 0:
				Input.action_release("jump")
		Input.action_release("right")
		Input.action_release("run")
		Input.action_release("fire")
		Input.action_release("jump")
		print("TRAVERSE ", level, " completed=", game.mode == "won", " furthest=", furthest, " steps=", steps)
		if game.mode != "won": failed = true
	for child in game.get_children():
		if child is AudioStreamPlayer: child.stop()
	await create_timer(0.2).timeout
	game.queue_free()
	await process_frame
	DirAccess.remove_absolute("res://tests/test_progress.cfg")
	quit(1 if failed else 0)
