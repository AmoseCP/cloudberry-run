extends SceneTree
# Enter each staircase from ground level and jump both steps at walking speed.
func _initialize() -> void:
	call_deferred("run")

func frames(n: int) -> void:
	for i in range(n): await physics_frame

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var failures := 0
	for level in range(3):
		game.start_level(level)
		var p = game.player
		for tile in [6, 23, 43, 61]:
			var start_x: float = tile * 64 + 36
			p.position = Vector2(start_x, 550)
			p.velocity = Vector2.ZERO
			await frames(30)
			Input.action_press("jump")
			await frames(55)
			Input.action_release("jump")
			var lower: bool = p.is_on_floor() and absf(p.position.y + 24 - 528) < 1
			Input.action_press("right")
			for i in range(90):
				await physics_frame
				if p.position.x >= (tile + 5) * 64 - 45: break
			Input.action_press("jump")
			await frames(46)
			Input.action_release("jump")
			Input.action_release("right")
			await frames(8)
			var upper: bool = p.is_on_floor() and absf(p.position.y + 24 - 448) < 1
			if not lower or not upper: failures += 1
			print("Trail ", level + 1, " stairs ", tile, " lower=", lower, " upper=", upper)
	print("HIGH PATH failures: ", failures)
	quit(1 if failures else 0)
