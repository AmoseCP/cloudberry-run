extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Bridge patch","Block stairs","Recover and rebuild","River workshop","Broken crossing"]
const THEMES = ["sand","grass","stone","snow","purple"]
const HINT = "Jump places a block at the next anchor. Down recovers the last block."
const CONTROLS = ["left", "right", "fly_down", "jump"]
const LAYOUTS = [
	[[6,1],[7,2],[7,2]], [[7,2],[7,2],[8,3]], [[8,2],[8,3],[8,3]],
	[[8,3],[8,4],[9,3]], [[9,3],[9,4],[10,4]]
]
var anchors: Array[Vector2] = []
var filled: Array[bool] = []
var carried := 2
var passed := 0

func enter() -> void:
	carried = 2
	passed = 0
	anchors.clear()
	filled.clear()
	for i in range(route.difficulty):
		anchors.append(Vector2(route.entry+114+i*76,576-(i%2)*34))
		filled.append(false)

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	if passed < anchors.size() and absf(p.position.x-anchors[passed].x) <= 73 and carried>0 and not filled[passed] and route.edge("jump"):
		filled[passed] = true
		carried -= 1
		route.game.sound("select")
	if passed > 0 and absf(p.position.x-anchors[passed-1].x) <= 92 and filled[passed-1] and route.edge("fly_down"):
		filled[passed-1] = false
		carried += 1
		route.game.sound("coin")
	var next: float = p.position.x + route.axis().x*237*dt
	if passed < anchors.size() and next >= anchors[passed].x-31:
		if not filled[passed]: next = anchors[passed].x-31
		elif next >= anchors[passed].x+28: passed += 1
	var elevation := 583.0
	if passed>0 and filled[passed-1] and absf(p.position.x-anchors[passed-1].x)<33:
		elevation = anchors[passed-1].y-25
	elif passed<anchors.size() and filled[passed] and absf(p.position.x-anchors[passed].x)<36:
		elevation = anchors[passed].y-25
	p.position = Vector2(maxf(next,route.entry+18),move_toward(p.position.y,elevation,dt*295))
	if p.position.x >= route.exit: route.clear_room()

func paint() -> void:
	for i in range(anchors.size()):
		var a := anchors[i]
		route.draw_rect(Rect2(a-Vector2(31,0),Vector2(62,29)),Color("a475aa") if filled[i] else Color(0.32,0.47,0.59,0.38))
		route.draw_rect(Rect2(a-Vector2(28,0),Vector2(57,4)),Color("e0b8d6") if filled[i] else Color("90b2ba"))
	for i in range(carried):
		route.draw_rect(Rect2(route.entry+30+i*21,400,16,16),Color("d5b0d9"))

func pilot() -> Array:
	if passed >= anchors.size(): return ["right"]
	if carried == 0 and passed > 0 and filled[passed-1]:
		return ["fly_down"] if not Input.is_action_pressed("fly_down") else []
	if not filled[passed] and carried > 0 and absf(route.player.position.x-anchors[passed].x) < 59:
		return ["right","jump"] if not Input.is_action_pressed("jump") else ["right"]
	return ["right"]
