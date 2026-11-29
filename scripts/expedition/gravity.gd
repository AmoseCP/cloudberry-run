extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Inversion booth", "Ceiling path", "Opposite floors", "Keystone ceiling", "Gravity gallery"]
const THEMES = ["stone","purple","stone","snow","purple"]
const HINT = "Press up to flip gravity and pass alternating barriers."
const CONTROLS = ["left", "right", "fly_up"]
const LAYOUTS = [
	[[6,1],[7,2],[7,2]], [[7,2],[8,2],[8,3]], [[8,2],[8,3],[9,3]],
	[[8,3],[10,3],[9,4]], [[10,3],[9,4],[11,4]]
]
var pull := 1.0
var drift := 0.0
var barriers: Array[Rect2] = []

func enter() -> void:
	pull = 1
	drift = 0
	barriers.clear()
	for i in range(route.difficulty):
		var x: float = lerpf(route.entry + 118, route.exit - 110, float(i) / maxi(1, route.difficulty - 1))
		barriers.append(Rect2(x, 441 if i % 2 == 0 else 300, 22, 168))

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	if route.edge("fly_up"):
		pull *= -1
		drift = 0
		route.game.sound("select")
	drift = clampf(drift + pull * 950 * dt, -350, 350)
	var next := Vector2(p.position.x + route.axis().x * 214 * dt, clampf(p.position.y + drift * dt, 329, 583))
	for barrier in barriers:
		if barrier.grow(17).has_point(next) and p.position.x <= barrier.position.x:
			next.x = minf(next.x, barrier.position.x - 17)
	p.position = next
	p.sprite.flip_v = pull < 0
	if p.position.x >= route.exit:
		p.sprite.flip_v = false
		route.clear_room()

func paint() -> void:
	route.draw_line(Vector2(route.entry, 300), Vector2(route.exit, 300), Color("747d9e"), 8)
	for barrier in barriers:
		route.draw_rect(barrier, Color("a47aaf"))
		route.draw_rect(Rect2(barrier.position + Vector2(6, 4), Vector2(10, 160)), Color("ebbad3"))

func pilot() -> Array:
	var p: CharacterBody2D = route.player
	for i in range(barriers.size()):
		var barrier := barriers[i]
		if p.position.x > barrier.end.x + 23: continue
		var required := -1 if i % 2 == 0 else 1
		if pull != required:
			return ["fly_up"] if not Input.is_action_pressed("fly_up") else []
		break
	return ["right"]
