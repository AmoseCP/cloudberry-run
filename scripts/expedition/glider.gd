extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Glide school","Safe altitude","Low clouds","Ridge currents","Ridge voyage"]
const THEMES = ["grass","stone","grass","snow","purple"]
const HINT = "Glide through the rings. Tap jump to restart thrust."
const CONTROLS = ["fly_up", "fly_down", "jump"]
const LAYOUTS = [
	[[7,1],[7,2],[8,2]], [[7,2],[8,2],[8,3]], [[8,2],[9,3],[9,3]],
	[[8,3],[9,3],[10,4]], [[9,3],[10,4],[11,4]]
]
var cooldown := 0.0
var lift_speed := 0.0
var ring := Vector2.ZERO
var ring_clear := false

func enter() -> void:
	cooldown = 0
	lift_speed = 0
	ring_clear = false
	ring = Vector2(lerpf(route.entry,route.exit,0.64), 390 - route.difficulty * 18)
	route.player.position.y = 405
	route.player.sprite.hide()

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	cooldown = maxf(0, cooldown - dt)
	if route.edge("jump") and cooldown <= 0:
		lift_speed = -232
		cooldown = 0.58
		route.game.sound("jump")
	var through_lift: bool = route.difficulty > 1 and p.position.x >= ring.x + 36 and p.position.x < ring.x + 156
	lift_speed = clampf(lift_speed + (175 if not through_lift else -84) * dt, -240, 252)
	p.position.y = maxf(260,p.position.y + (lift_speed + route.axis().y * 72) * dt)
	var next: float = p.position.x + dt * (174 + route.difficulty * 12)
	if not ring_clear and next >= ring.x:
		if absf(p.position.y - ring.y) < ring_tolerance():
			ring_clear = true
			route.game.sound("coin")
		else: next = ring.x - 1
	p.position.x = next
	if p.position.x >= route.exit:
		route.clear_room()
	elif p.position.y > 580:
		p.position.x = route.entry + 18
		enter()
		route.game.hurt()

func ring_tolerance() -> float:
	return 24.0 if route.expert >= 0 else 62.0 - route.difficulty * 4

func paint() -> void:
	if route.difficulty > 1:
		route.draw_rect(Rect2(ring.x+36,291,120,259), Color(0.40,0.73,0.83,0.2))
	route.draw_arc(ring, 24 if route.expert >= 0 else 35, 0, TAU, 27, Color("9ac9a4") if ring_clear else Color("f9d482"), 6,true)
	var p: Vector2 = route.player.position
	route.draw_colored_polygon(PackedVector2Array([p+Vector2(-38,-8),p+Vector2(34,0),p+Vector2(-19,17),p+Vector2(-20,6)]), Color("db8b4a"))
	route.draw_line(p+Vector2(-14,7),p+Vector2(7,-14),Color("f7d899"),7,true)
	if cooldown == 0: route.draw_circle(p+Vector2(-33,0),4,Color("fceca9"))

func pilot() -> Array:
	var y: float = route.player.position.y
	if y > ring.y + 19 and lift_speed >= 0 and cooldown <= 0 and not Input.is_action_pressed("jump"): return ["jump"]
	return ["fly_down"] if y < ring.y-20 else ["fly_up"]
