extends "res://scripts/expedition/chapter.gd"

const NAMES = ["First breath","Bubble chain","Deep cache","Air stations","Deep circuit"]
const THEMES = ["sand","sand","stone","purple","snow"]
const HINT = "Swim through bubbles to refill air before surfacing at the right."
const LAYOUTS = [
	[[7,1],[7,2],[8,2]], [[7,2],[8,2],[8,3]], [[8,2],[9,3],[8,3]],
	[[8,3],[9,3],[9,4]], [[9,3],[9,4],[10,4]]
]
var bubbles: Array[Vector2] = []
var air := 0.0
var capacity := 2.0
var station := 0

func enter() -> void:
	bubbles.clear()
	station = 0
	capacity = 2.5 - route.difficulty * 0.18
	if route.game.options.assists & route.game.Options.AIR: capacity *= 1.6
	air = capacity
	route.player.position.y = 456
	for i in range(2):
		var x: float = lerpf(route.entry + 25, route.exit - 42, (i+1)/3.0)
		bubbles.append(Vector2(x, 465 if i % 2 == 0 else 406 - route.difficulty * 12))

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	air -= dt
	var next: Vector2 = p.position + route.axis().limit_length() * 231 * dt
	p.position = next.clamp(Vector2(route.entry+18, 312), Vector2(route.exit, 578))
	if station < bubbles.size() and p.position.distance_to(bubbles[station]) < 30:
		station += 1
		air = capacity
		route.game.sound("coin")
	if p.position.x >= route.exit:
		route.clear_room()
	elif air <= 0:
		if route.game.hurt(): return
		p.position.x = route.entry + 18
		enter()

func paint() -> void:
	route.draw_rect(Rect2(route.entry, 293, route.exit-route.entry, 308), Color("6bacc7"))
	route.draw_rect(Rect2(route.entry+30, 274, 132 * clampf(air / capacity, 0, 1), 8), Color("eef6a9") if air > 0.6 else Color("f48778"))
	for i in range(station, bubbles.size()):
		route.draw_arc(bubbles[i], 23, 0, TAU, 24, Color("e1f7f5"), 4, true)
		route.draw_circle(bubbles[i] - Vector2(8,8), 5, Color("e1f7f5"))

func pilot() -> Array:
	if station >= bubbles.size(): return ["right"]
	var delta: Vector2 = bubbles[station] - route.player.position
	if absf(delta.y) > 16: return ["fly_up" if delta.y < 0 else "fly_down"]
	return ["right"]
