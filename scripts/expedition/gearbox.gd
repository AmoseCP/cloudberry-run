extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Gear practice","Low gear hill","Wet asphalt","Hill lights","Rainy hilltown"]
const THEMES = ["stone","grass","snow","stone","purple"]
const HINT = "Up shifts gears. Use low gear uphill and brake on wet roads."
const CONTROLS = ["left", "right", "fly_up"]
const LAYOUTS = [
	[[7,1],[7,1],[8,2]], [[8,1],[8,2],[9,2]], [[8,2],[9,2],[9,3]],
	[[9,2],[9,3],[10,3]], [[9,3],[10,3],[11,4]]
]
var low := true
var speed := 0.0
var hill := Vector2.ZERO
var wet := Vector2.ZERO
var signal_x := 0.0

func enter() -> void:
	low = true
	speed = 0
	hill = Vector2(lerpf(route.entry,route.exit,0.30),lerpf(route.entry,route.exit,0.57))
	wet = Vector2(hill.y,lerpf(route.entry,route.exit,0.88))
	signal_x = route.exit - 42
	route.player.sprite.hide()
	route.player.position.y = 570

func grade(x: float) -> float:
	return 56 * clampf((x-hill.x)/(hill.y-hill.x),0,1)

func green() -> bool:
	return fposmod(route.timer+route.stage*0.5,3.9) >= 1.65

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	if route.edge("fly_up"):
		low = not low
		route.game.sound("select")
	var x := p.position.x
	var uphill := x >= hill.x and x < hill.y
	var slick: bool = route.difficulty >= 2 and x >= wet.x and x < wet.y
	var throttle: float = route.axis().x
	var cap := 163.0 if low else 315.0
	if uphill and not low: cap = 0
	var grip := 195.0 if slick else 545.0
	speed = move_toward(speed, maxf(throttle,0)*cap, dt*(grip if throttle < 0 else grip*0.58))
	if slick and speed > 228 and throttle >= 0:
		p.position.y += dt * 91
		if p.position.y > 570 - grade(x) + 38:
			if route.game.hurt(): return
			speed *= 0.35
	else:
		p.position.y = move_toward(p.position.y,570-grade(x),dt*155)
	var next := x + speed*dt
	if route.difficulty >= 3 and x < signal_x and next >= signal_x and not green():
		next = signal_x - 1
		speed = 0
	p.position.x = next
	if p.position.x >= route.exit: route.clear_room()

func paint() -> void:
	for x in range(int(route.entry),int(route.exit)-4,8):
		var y := 582-grade(x)
		var color := Color("7494a8") if route.difficulty >= 2 and x >= wet.x and x < wet.y else Color("66758a")
		route.draw_rect(Rect2(x,y,9,18),color)
	if route.difficulty >= 3:
		route.draw_circle(Vector2(signal_x,461),10,Color("9bda99") if green() else Color("f08e8b"))
	var p: Vector2 = route.player.position
	route.draw_rect(Rect2(p-Vector2(30,18),Vector2(60,29)),Color("efba76") if low else Color("8ccfd2"))
	route.draw_rect(Rect2(p-Vector2(17,26),Vector2(33,14)),Color("d8f3ef"))
	for dx in [-19,20]:
		route.draw_circle(p+Vector2(dx,13),9,Color("30394b"))

func pilot() -> Array:
	var x: float = route.player.position.x
	var need_low: bool = (x > hill.x-95 and x < wet.y+10)
	if need_low != low and not Input.is_action_pressed("fly_up"): return ["right","fly_up"]
	if need_low and speed > 165: return ["left"]
	return ["right"]
