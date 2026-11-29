extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Echo recorder","Walk replay","Offset plates","Crate and echo","Hall of echoes"]
const THEMES = ["purple","stone","stone","sand","purple"]
const HINT = "Tap jump to record and replay. Stand with your echo on both plates."
const CONTROLS = ["left", "right", "fly_up", "fly_down", "jump"]
const LAYOUTS = [
	[[6,1],[6,2],[7,2]], [[7,2],[7,2],[8,3]], [[8,2],[8,3],[9,3]],
	[[8,3],[9,3],[9,4]], [[9,3],[9,4],[10,4]]
]
var source := Vector2.ZERO
var finish := Vector2.ZERO
var samples: Array[Vector2] = []
var recording := false
var playing := false
var opened := false
var ghost := Vector2.ZERO
var frame := 0

func enter() -> void:
	source = Vector2(route.entry + 124, 549 - route.difficulty*22)
	finish = Vector2(route.exit-118,548)
	samples.clear()
	recording = false
	playing = false
	opened = false
	frame = 0

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	var limit: float = route.exit if opened else route.exit-20
	var move: Vector2 = route.axis().limit_length()*242*dt
	p.position = (p.position+move).clamp(Vector2(route.entry+18,419),Vector2(limit,583))
	if route.edge("jump") and not opened:
		if recording:
			recording = false
			playing = not samples.is_empty()
			frame = 0
		else:
			samples.clear()
			recording = true
			playing = false
		route.game.sound("select")
	if recording:
		samples.append(p.position)
		if samples.size() >= 230:
			recording = false
			playing = true
			frame = 0
	if playing:
		ghost = samples[frame]
		frame = (frame+1) % samples.size()
		if ghost.distance_to(source) < 28 and p.position.distance_to(finish) < 28:
			opened = true
			route.game.sound("magic")
			playing = false
	if p.position.x >= route.exit: route.clear_room()

func paint() -> void:
	route.draw_rect(Rect2(source-Vector2(25,18),Vector2(50,36)),Color("b39ad5"))
	route.draw_rect(Rect2(finish-Vector2(25,18),Vector2(50,36)),Color("93c8b7"))
	if playing:
		route.draw_circle(ghost,15,Color(0.67,0.51,0.96,0.58))
		route.draw_line(ghost-Vector2(0,8),ghost+Vector2(0,14),Color("f0e2ff"),2)
	if recording: route.draw_circle(Vector2(route.entry+43,399),8,Color("ef8b86"))

func approach(target: Vector2) -> Array:
	var delta: Vector2 = target-route.player.position
	if absf(delta.y)>11: return ["fly_up" if delta.y<0 else "fly_down"]
	if absf(delta.x)>12: return ["right" if delta.x>0 else "left"]
	return []

func pilot() -> Array:
	if opened: return ["right"]
	if playing: return approach(finish)
	if recording and samples.size() < 38: return []
	var next := approach(source)
	if not next.is_empty(): return next
	return ["jump"] if not Input.is_action_pressed("jump") else []
