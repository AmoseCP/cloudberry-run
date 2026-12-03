extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Marked wall", "Twin walls", "Short ledges", "Moving shaft", "Bell tower"]
const THEMES = ["grass", "stone", "grass", "stone", "purple"]
const HINT = "Jump on yellow walls, then push toward the other wall."
const CONTROLS = ["left", "right", "jump"]
const LAYOUTS = [
	[[5,1],[5,2],[6,2]], [[5,2],[6,2],[6,3]], [[6,2],[5,3],[7,3]],
	[[6,2],[7,4],[6,3]], [[6,3],[7,4],[6,4]]
]

var height := 0.0
var velocity_y := 0.0
var side := -1
var target_x := 0.0
var grounded := true

func enter() -> void:
	height = 0
	velocity_y = 0
	side = -1
	grounded = true
	route.player.position = Vector2(route.entry + 70, 583)

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	var target_height: float = 85 + route.difficulty * 48
	if grounded and route.edge("jump") and route.axis().x * side < 0:
		side *= -1
		target_x = route.exit - 63 if side > 0 else route.entry + 70
		velocity_y = 360
		grounded = false
		route.game.sound("jump")
	if not grounded:
		p.position.x = move_toward(p.position.x, target_x, dt * 710)
		velocity_y = maxf(-160, velocity_y - dt * 360)
		height = maxf(0, height + velocity_y * dt)
		if absf(p.position.x - target_x) < 1: grounded = true
	p.position.y = 583 - height
	p.update_sprite("jump" if not grounded else "idle")
	if height >= target_height and grounded:
		route.hint("Tower ledge reached. Move right to exit.")
		if route.axis().x > 0: route.clear_room()

func paint() -> void:
	var y: float = 583 - (85 + route.difficulty * 48)
	var top := mini(290, int(y) - 18)
	for x in [route.entry + 35, route.exit - 44]:
		route.draw_rect(Rect2(x, top, 26, 608 - top), Color("6e7185"))
		for mark_y in range(top + 20, 603, 34):
			route.draw_rect(Rect2(x + 5, mark_y, 16, 8), Color("f5cb78"))
	route.draw_line(Vector2(route.entry + 39,y), Vector2(route.exit - 39,y), Color("fff2c5"), 4)

func pilot() -> Array:
	if not grounded: return []
	if height >= 85 + route.difficulty * 48: return ["right"]
	return ["jump", "right" if side < 0 else "left"] if not Input.is_action_pressed("jump") else []
