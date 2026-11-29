extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Follow and wait","Service crawlspace","Two pressure plates","Parallel roofs","Rooftop partners"]
const THEMES = ["stone","stone","sand","snow","purple"]
const HINT = "Jump toggles robot follow. Press up at the vent, then stand on your plate."
const CONTROLS = ["left", "right", "fly_up", "fly_down", "jump"]
const LAYOUTS = [
	[[7,1],[7,2],[8,2]], [[7,2],[8,2],[8,3]], [[8,2],[9,3],[9,3]],
	[[9,3],[9,3],[10,4]], [[9,3],[10,4],[11,4]]
]
var bot := Vector2.ZERO
var vent := Vector2.ZERO
var player_plate := Vector2.ZERO
var robot_plate := Vector2.ZERO
var follows := true
var sent := false
var opened := false

func enter() -> void:
	bot = Vector2(route.entry+36,583)
	vent = Vector2(lerpf(route.entry,route.exit,0.36),574)
	player_plate = Vector2(route.exit-132,539-route.difficulty*23)
	robot_plate = Vector2(route.exit-88,582)
	follows = true
	sent = false
	opened = false

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	var move: Vector2 = route.axis().limit_length()*225*dt
	var limit: float = route.exit if opened else route.exit-42
	p.position = (p.position+move).clamp(Vector2(route.entry+18,408),Vector2(limit,583))
	if route.edge("jump") and not sent:
		follows = not follows
		route.game.sound("select")
	if not sent:
		if follows: bot.x = move_toward(bot.x, maxf(route.entry+19,p.position.x-36),dt*238)
		if route.edge("fly_up") and p.position.distance_to(vent)<36 and absf(bot.x-vent.x)<86:
			sent = true
			route.game.sound("coin")
	else:
		bot = bot.move_toward(robot_plate,dt*(205+route.difficulty*17))
	if not opened and sent and bot.distance_to(robot_plate)<3 and p.position.distance_to(player_plate)<28:
		opened = true
		route.game.sound("magic")
	if p.position.x>=route.exit: route.clear_room()

func paint() -> void:
	route.draw_rect(Rect2(vent-Vector2(19,13),Vector2(robot_plate.x-vent.x+39,34)),Color(0.30,0.41,0.50,0.24))
	route.draw_rect(Rect2(vent-Vector2(18,14),Vector2(36,27)),Color("607985"))
	route.draw_circle(player_plate,21,Color("ecc080") if not opened else Color("94c69d"))
	route.draw_circle(robot_plate,19,Color("80bac2"))
	route.draw_rect(Rect2(bot-Vector2(15,18),Vector2(30,28)),Color("e1b276"))
	for dx in [-6,6]: route.draw_circle(bot+Vector2(dx,-9),3,Color("274558"))

func pilot() -> Array:
	if opened: return ["right"]
	var dest := player_plate if sent else vent
	var d: Vector2 = dest-route.player.position
	if absf(d.y)>11: return ["fly_up" if d.y<0 else "fly_down"]
	if absf(d.x)>15: return ["right" if d.x>0 else "left"]
	if not sent and not Input.is_action_pressed("fly_up"): return ["fly_up"]
	return []
