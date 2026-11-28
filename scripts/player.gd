extends CharacterBody2D

var game: Node
var coyote := 0.0
var buffered := 0.0
var invincible := 0.0
var anim := 0.0
var sprite: Sprite2D
var facing := 1.0

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(30, 48)
	shape.shape = rect
	add_child(shape)
	sprite = Sprite2D.new()
	sprite.scale = Vector2(0.6, 0.6)
	sprite.position.y = -12
	add_child(sprite)
	update_sprite("idle")

func update_sprite(pose: String) -> void:
	sprite.texture = game.tex("Characters", "character_pink_" + pose)
	sprite.flip_h = facing < 0

func _physics_process(dt: float) -> void:
	if game.mode != "playing":
		return
	anim += dt
	invincible = maxf(0, invincible - dt)
	coyote = 0.12 if is_on_floor() else maxf(0, coyote - dt)
	buffered = maxf(0, buffered - dt)
	if Input.is_action_just_pressed("jump"):
		buffered = 0.14
	var direction := Input.get_axis("left", "right")
	var speed := 370.0 if Input.is_action_pressed("run") else 270.0
	var acceleration := 2100.0 if is_on_floor() else 1300.0
	if is_on_floor() and game.course != null and game.course.on_ice(position):
		acceleration = 430.0 if absf(direction) > 0.1 else 120.0
	velocity.x = move_toward(velocity.x, direction * speed, acceleration * dt)
	if absf(direction) > 0.1:
		facing = signf(direction)
	velocity.y = minf(velocity.y + 1450.0 * dt, 880)
	if buffered > 0 and coyote > 0:
		velocity.y = -565
		coyote = 0
		buffered = 0
		game.sound("jump")
	if Input.is_action_just_released("jump") and velocity.y < -220:
		velocity.y = -220
	move_and_slide()
	var pose := "idle"
	if not is_on_floor():
		pose = "jump"
	elif absf(velocity.x) > 25:
		pose = "walk_a" if int(anim * 12) % 2 == 0 else "walk_b"
	update_sprite(pose)
	sprite.modulate.a = 0.4 if invincible > 0 and int(anim * 16) % 2 == 0 else 1.0
	if position.y > 850:
		game.hurt(true)
