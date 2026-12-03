extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Harbor rope", "Long pendulum", "Twin rigging", "High berth", "Swing bridge"]
const THEMES = ["sand","grass","stone","purple","grass"]
const HINT = "Hold up to grab a rope. Swing right and jump to release."
const CONTROLS = ["left", "right", "fly_up", "jump"]
const RELEASE_MIN := 1.0
const RELEASE_MAX := 1.24
const LAYOUTS = [
	[[5,1],[6,2],[6,2]], [[6,2],[7,2],[6,3]], [[7,2],[7,3],[8,3]],
	[[6,3],[8,3],[7,4]], [[8,3],[7,4],[9,4]]
]
var angle := -1.0
var angular_speed := 0.0
var attached := false
var released := false
var launch := Vector2.ZERO

func pivot() -> Vector2:
	return Vector2((route.entry + route.exit) * 0.5, 315)

func rope_length() -> float:
	return (route.exit - route.entry) * 0.43

func enter() -> void:
	angle = -1.16
	angular_speed = 0
	attached = false
	released = false
	launch = Vector2.ZERO

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	if not attached and not released:
		if route.axis().y < 0: attached = true
		return
	if attached:
		angular_speed = clampf(angular_speed + (route.axis().x * 4.8 - sin(angle) * 1.9) * dt, -3.0, 3.0)
		angle = clampf(angle + angular_speed * dt, -1.28, 1.28)
		p.position = pivot() + Vector2(sin(angle), cos(angle)) * rope_length()
		if route.edge("jump"):
			if route.expert >= 0 and (angle < RELEASE_MIN or angle > RELEASE_MAX):
				route.game.hurt(true)
				return
			attached = false
			released = true
			launch = Vector2(cos(angle), -sin(angle)) * angular_speed * rope_length()
		return
	p.position += launch * dt
	launch.y += 650 * dt
	if p.position.x >= route.exit:
		route.clear_room()
	elif p.position.y > 618 or p.position.x < route.entry:
		if route.game.hurt(): return
		enter()

func paint() -> void:
	var anchor := pivot()
	if route.expert >= 0:
		route.draw_arc(anchor, rope_length(), PI / 2 - RELEASE_MAX, PI / 2 - RELEASE_MIN, 16, Color("ffe39a"), 9, true)
	route.draw_circle(anchor, 10, Color("786044"))
	var end := anchor + Vector2(sin(angle), cos(angle)) * rope_length() if not released else anchor + Vector2(40, 110)
	route.draw_line(anchor, end, Color("af754c"), 6, true)
	route.draw_circle(end, 9, Color("f1c47a"))
	route.draw_rect(Rect2(route.entry + 65, 588, route.exit - route.entry - 118, 16), Color("467d8c"))

func pilot() -> Array:
	if released: return []
	if not attached: return ["fly_up"]
	return ["right", "jump"] if angle > 0.82 + route.difficulty * 0.06 else ["right"]
