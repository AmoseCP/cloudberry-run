extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Light the bridge","Lantern fork","Lamp landing","Dark cache","Lighthouse"]
const THEMES = ["stone","purple","stone","sand","purple"]
const HINT = "Tap jump to pick up the lamp, then set it on the pedestal."
const CONTROLS = ["left", "right", "fly_up", "fly_down", "jump"]
const LAYOUTS = [
	[[6,1],[7,2],[7,2]], [[7,2],[7,2],[8,3]], [[8,2],[8,3],[8,3]],
	[[8,3],[8,4],[9,3]], [[9,3],[9,4],[10,4]]
]
var lamp := Vector2.ZERO
var pedestal := Vector2.ZERO
var holding := false
var lit := false

func enter() -> void:
	lamp = Vector2(route.entry+65,558)
	pedestal = Vector2(lerpf(route.entry,route.exit,0.53),568-route.difficulty*22)
	holding = false
	lit = false

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	var limit: float = route.exit if lit else pedestal.x+37
	var move: Vector2 = route.axis().limit_length()*(174 if holding else 254)*dt
	p.position = (p.position+move).clamp(Vector2(route.entry+18,418),Vector2(limit,583))
	if route.edge("jump"):
		if holding:
			holding = false
			lamp = p.position
			lit = lamp.distance_to(pedestal) < 28
			if lit:
				lamp = pedestal
				route.game.sound("magic")
		elif not lit and lamp.distance_to(p.position) < 38:
			holding = true
			route.game.sound("select")
	if holding: lamp = p.position
	if p.position.x >= route.exit: route.clear_room()

func paint() -> void:
	route.draw_rect(Rect2(pedestal.x+23,348,route.exit-pedestal.x-23,252),Color(0.15,0.16,0.28,0.40))
	route.draw_rect(Rect2(pedestal-Vector2(16,-9),Vector2(32,25)),Color("827a9c"))
	route.draw_circle(lamp,75 if holding else 100,Color(0.99,0.84,0.49,0.20))
	route.draw_circle(lamp,10,Color("f4cf77"))
	if lit:
		for x in range(int(pedestal.x+40),int(route.exit),52):
			route.draw_rect(Rect2(x,570,38,10),Color("f3db96"))

func pilot() -> Array:
	if lit: return ["right"]
	var target := pedestal if holding else lamp
	var delta: Vector2 = target-route.player.position
	if absf(delta.y)>12: return ["fly_up" if delta.y<0 else "fly_down"]
	if absf(delta.x)>13: return ["right" if delta.x>0 else "left"]
	return ["jump"] if not Input.is_action_pressed("jump") else []
