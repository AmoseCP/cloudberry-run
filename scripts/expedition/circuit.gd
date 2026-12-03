extends "res://scripts/expedition/chapter.gd"

const NAMES = ["First relay","Twin circuit","Wiring shortcut","Before blackout","Street lights"]
const THEMES = ["stone","stone","sand","purple","grass"]
const HINT = "Tap up at each relay in order before the power runs out."
const LAYOUTS = [
	[[6,1],[7,2],[7,2]], [[7,2],[8,2],[8,3]], [[8,2],[8,3],[9,3]],
	[[8,3],[9,3],[10,4]], [[9,3],[10,4],[10,4]]
]
var relays: Array[Vector2] = []
var linked := 0
var power := 0.0

func enter() -> void:
	linked = 0
	power = 0
	relays.clear()
	for i in range(route.difficulty):
		var x: float = lerpf(route.entry+90,route.exit-92,float(i)/maxi(1,route.difficulty-1))
		relays.append(Vector2(x, 550 if i % 2 == 0 else 462))

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	power = maxf(power-dt,0)
	if power == 0 and linked != 0:
		linked = 0
		route.game.sound("bump")
	var limit: float = route.exit if linked >= relays.size() else route.exit-20
	var move: Vector2 = route.axis().limit_length()*244*dt
	p.position = (p.position+move).clamp(Vector2(route.entry+18,425),Vector2(limit,583))
	var contact_radius := 20.0 if route.expert >= 0 else 33.0
	if linked < relays.size() and route.edge("fly_up") and p.position.distance_to(relays[linked]) < contact_radius:
		if linked == 0:
			power = 5.7 - route.difficulty*0.36
			if route.game.options.assists & route.game.Options.TIMING: power *= 1.5
		linked += 1
		route.game.sound("coin")
	if linked == relays.size() and p.position.x >= route.exit: route.clear_room()

func paint() -> void:
	for i in range(relays.size()):
		var pos := relays[i]
		if i > 0:
			route.draw_line(relays[i-1],pos,Color("f5d178") if i<linked else Color("757c8c"),4)
		route.draw_circle(pos,17,Color("eecc68") if i<linked else Color("8996aa"))
	if relays.size() > 0:
		route.draw_rect(Rect2(route.entry+30,385,power*23,8),Color("f2c56b"))

func pilot() -> Array:
	if linked == relays.size(): return ["right"]
	var delta: Vector2 = relays[linked] - route.player.position
	if absf(delta.y)>11: return ["fly_up" if delta.y<0 else "fly_down"]
	if absf(delta.x)>15: return ["right" if delta.x>0 else "left"]
	return ["fly_up"] if not Input.is_action_pressed("fly_up") else []
