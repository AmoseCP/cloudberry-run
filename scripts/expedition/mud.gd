extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Soft bank","Charged leap","Dry islands","Mud shelves","Marsh crossing"]
const THEMES = ["grass","sand","grass","stone","purple"]
const HINT = "Hold jump to charge in mud, then release while moving right."
const CONTROLS = ["right", "jump"]
const LAYOUTS = [
	[[6,1],[6,2],[7,2]], [[6,2],[7,2],[7,3]], [[7,2],[7,3],[8,3]],
	[[7,3],[8,3],[8,4]], [[8,3],[8,4],[9,4]]
]
var charge := 0.0
var launched := false
var airborne := Vector2.ZERO

func enter() -> void:
	charge = 0
	launched = false
	airborne = Vector2.ZERO

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	var lip: float = route.entry + 82
	if not launched:
		p.position.x = minf(lip, p.position.x + maxf(0, route.axis().x) * 93 * dt)
		if p.position.x < lip - 1: return
		if Input.is_action_pressed("jump"):
			charge = minf(charge + dt, 1.1)
		elif charge > 0:
			launched = true
			airborne = Vector2(250 + charge * 171, -245 - charge * 390)
	else:
		p.position += airborne * dt
		airborne.y += dt * 550
		if p.position.x >= route.exit and p.position.y <= 583:
			route.clear_room()
		elif p.position.y > 585:
			p.position = Vector2(route.entry + 19, 583)
			enter()
			route.game.hurt()

func paint() -> void:
	route.draw_rect(Rect2(route.entry, 586, route.exit - route.entry, 22), Color("97653f"))
	route.draw_rect(Rect2(route.entry + 44, 590, 88, 10), Color("b98555"))
	route.draw_rect(Rect2(route.entry + 43, 535, 84 * charge / 1.1, 9), Color("f4d57c"))

func pilot() -> Array:
	if launched: return []
	if route.player.position.x < route.entry + 81: return ["right"]
	if charge < 0.78 + route.difficulty * 0.075: return ["right","jump"]
	return ["right"]
