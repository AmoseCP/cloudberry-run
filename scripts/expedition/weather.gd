extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Sun and rain","Rain catchment","Dry climbing","Between squalls","Storm roof"]
const THEMES = ["grass","sand","stone","snow","purple"]
const HINT = "Tap jump at the weather post. Match the next panel before crossing."
const CONTROLS = ["left", "right", "jump"]
const LAYOUTS = [
	[[7,1],[7,2],[8,2]], [[8,2],[8,2],[9,3]], [[8,2],[9,3],[9,3]],
	[[9,3],[9,3],[10,3]], [[9,3],[10,4],[11,4]]
]
var gates: Array[float] = []
var rainy := false
var passed := 0
var speed := 0.0

func enter() -> void:
	gates.clear()
	for i in range(route.difficulty):
		gates.append(lerpf(route.entry+132,route.exit-84,float(i)/maxi(1,route.difficulty-1)))
	rainy = false
	passed = 0
	speed = 0

func needs_rain(index: int) -> bool:
	return (index + route.stage +1)%2 == 1

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	if passed<gates.size() and absf(p.position.x-(gates[passed]-58))<52 and route.edge("jump"):
		rainy = not rainy
		route.game.sound("select")
	speed = move_toward(speed,route.axis().x*248,dt*(330 if rainy else 1080))
	var next := p.position.x+speed*dt
	if passed<gates.size() and next>=gates[passed]-17:
		if rainy == needs_rain(passed):
			passed += 1
			route.game.sound("coin")
		else:
			next = gates[passed]-17
			speed = 0
	p.position.x = maxf(route.entry+18,next)
	p.position.y = 569 if rainy else 583
	if p.position.x >= route.exit: route.clear_room()

func paint() -> void:
	if rainy:
		for x in range(int(route.entry),int(route.exit),31):
			var y: float = 305+fposmod(x*0.62+route.timer*215,276)
			route.draw_line(Vector2(x,y),Vector2(x-16,y+28),Color(0.34,0.63,0.82,0.6),3)
		route.draw_rect(Rect2(route.entry,585,route.exit-route.entry,20),Color("7aaec5"))
	for i in range(passed,gates.size()):
		var x := gates[i]
		route.draw_circle(Vector2(x,513),13,Color("80c7df") if needs_rain(i) else Color("efd184"))
		route.draw_line(Vector2(x,527),Vector2(x,601),Color("7b7888"),5)
		route.draw_rect(Rect2(x-64,551,12,29),Color("aad2a2"))

func pilot() -> Array:
	var x: float = route.player.position.x
	if passed < gates.size() and absf(x-(gates[passed]-58))<42 and rainy!=needs_rain(passed) and not Input.is_action_pressed("jump"):
		return ["right","jump"]
	return ["right"]
