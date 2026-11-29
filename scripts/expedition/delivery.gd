extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Fixed drop","High and low","Moving receiver","Ordered cargo","Evening flight"]
const THEMES = ["grass","sand","stone","purple","stone"]
const HINT = "Line up with each cargo ring and tap jump to drop the parcel."
const CONTROLS = ["fly_up", "fly_down", "jump"]
const LAYOUTS = [
	[[7,1],[7,2],[8,2]], [[7,2],[8,2],[9,3]], [[8,2],[9,3],[9,3]],
	[[9,3],[9,3],[10,4]], [[9,3],[10,4],[11,4]]
]
var receivers: Array[Vector2] = []
var delivered := 0
var parcel := Vector2.ZERO
var drop_time := 0.0

func enter() -> void:
	delivered = 0
	drop_time = 0
	receivers.clear()
	for i in range(route.difficulty):
		var x: float = lerpf(route.entry+114,route.exit-62,float(i)/maxi(1,route.difficulty-1))
		receivers.append(Vector2(x, 365 if i % 2 == 0 else 472))
	route.player.position.y = 430
	route.player.sprite.hide()

func receiver(i: int) -> Vector2:
	var base := receivers[i]
	if route.stage >= 2: base.y += sin(route.timer*2.2+i) * (15+route.stage*5)
	return base

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	var steer: Vector2 = route.axis()
	var limit: float = route.exit if delivered == receivers.size() else receivers[delivered].x + 30
	p.position.x = clampf(p.position.x + steer.x*217*dt,route.entry+18,limit)
	p.position.y = clampf(p.position.y + steer.y*215*dt,285,535)
	if route.edge("jump") and delivered < receivers.size():
		parcel = p.position
		drop_time = 0.26
		var target := receiver(delivered)
		if absf(parcel.x-target.x) <= 37 and absf(parcel.y-target.y) <= 32:
			delivered += 1
			route.game.sound("gem")
		else:
			route.game.sound("throw")
	drop_time = maxf(drop_time - dt,0)
	parcel.y += 170*dt
	if delivered == receivers.size() and p.position.x >= route.exit: route.clear_room()

func paint() -> void:
	for i in range(delivered, receivers.size()):
		var r := receiver(i)
		route.draw_arc(r,31,0,TAU,23,Color("f4bd78") if i == delivered else Color("b1c6bf"),5,true)
		route.draw_rect(Rect2(r+Vector2(-19,22),Vector2(38,10)),Color("927453"))
	var p: Vector2 = route.player.position
	route.draw_colored_polygon(PackedVector2Array([p+Vector2(-34,-10),p+Vector2(35,0),p+Vector2(-22,15)]),Color("65a8b7"))
	if drop_time > 0: route.draw_rect(Rect2(parcel-Vector2(8,8),Vector2(16,16)),Color("eab269"))

func pilot() -> Array:
	if delivered == receivers.size(): return ["right"]
	var delta: Vector2 = receiver(delivered)-route.player.position
	if absf(delta.y)>15: return ["fly_up" if delta.y<0 else "fly_down"]
	if absf(delta.x)>18: return ["right" if delta.x>0 else "left"]
	return ["jump"] if not Input.is_action_pressed("jump") else []
