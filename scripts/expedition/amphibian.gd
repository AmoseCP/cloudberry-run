extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Fit the floats","Out of the basin","Choose the kit","Shore depot","Amphibious rescue"]
const THEMES = ["sand","grass","stone","snow","purple"]
const HINT = "Tap jump at a service bay to swap wheels and floats."
const CONTROLS = ["left", "right", "jump"]
const LAYOUTS = [
	[[7,1],[7,2],[8,2]], [[8,2],[8,2],[9,3]], [[8,2],[9,3],[9,3]],
	[[9,3],[10,3],[10,4]], [[10,3],[10,4],[11,4]]
]
var floats := false
var crossed := 0
var transitions: Array[float] = []
var speed := 0.0

func enter() -> void:
	floats = false
	crossed = 0
	speed = 0
	transitions.clear()
	for i in range(route.difficulty):
		transitions.append(lerpf(route.entry+151,route.exit-81,float(i)/maxi(1,route.difficulty-1)))
	route.player.sprite.hide()

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	if crossed<transitions.size() and absf(p.position.x-(transitions[crossed]-52))<43 and route.edge("jump"):
		floats = not floats
		route.game.sound("select")
	var riding_water := crossed%2==1
	var valid := riding_water == floats
	var cap := 205 if floats else 275
	speed = move_toward(speed,route.axis().x*(cap if valid else 115),dt*720)
	var next := p.position.x+speed*dt
	if crossed<transitions.size() and next>=transitions[crossed]-3:
		if floats == (crossed%2==0):
			crossed += 1
			route.game.sound("magic")
		else:
			next = transitions[crossed]-3
			speed = 0
	p.position.x = maxf(route.entry+18,next)
	p.position.y = 572+sin(route.timer*5)*5 if crossed%2==1 else 580
	if p.position.x>=route.exit: route.clear_room()

func paint() -> void:
	for i in range(transitions.size()):
		var point := transitions[i]
		if i%2==0:
			var end: float = transitions[i+1] if i+1<transitions.size() else route.exit
			route.draw_rect(Rect2(point,567,end-point,41),Color("73b7cc"))
		route.draw_rect(Rect2(point-70,540,35,9),Color("ecc279"))
		route.draw_circle(Vector2(point-53,524),8,Color("90cbb8") if i%2==0 else Color("d5a586"))
	var p: Vector2 = route.player.position
	route.draw_rect(Rect2(p-Vector2(30,15),Vector2(60,26)),Color("e4ac68"))
	if floats:
		route.draw_rect(Rect2(p-Vector2(36,-9),Vector2(72,11)),Color("93d3de"))
	else:
		for x in [-20,21]: route.draw_circle(p+Vector2(x,10),9,Color("375268"))

func pilot() -> Array:
	var x: float = route.player.position.x
	if crossed<transitions.size() and absf(x-(transitions[crossed]-52))<39 and floats!=(crossed%2==0) and not Input.is_action_pressed("jump"):
		return ["right","jump"]
	return ["right"]
