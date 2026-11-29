extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Waiting shore","Tidal step","Ebb tunnel","Tide forks","Double-tide caves"]
const THEMES = ["sand","sand","stone","grass","purple"]
const HINT = "Rise with the tide to reach high gates. Use low tide for tunnels."
const LAYOUTS = [
	[[6,1],[7,2],[7,2]], [[7,2],[8,2],[8,3]], [[8,2],[8,3],[9,3]],
	[[8,3],[9,3],[10,4]], [[9,3],[10,4],[11,4]]
]
var sluices: Array[float] = []
var passed := 0

func enter() -> void:
	passed = 0
	sluices.clear()
	for i in range(route.difficulty):
		sluices.append(lerpf(route.entry+125, route.exit-95, float(i)/maxi(1,route.difficulty-1)))

func waterline() -> float:
	return 482 - sin(route.timer * (1.33 + route.stage * 0.12)) * 118

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	var water := waterline()
	var swimming := p.position.y >= water - 14
	p.position.y = clampf(p.position.y + (route.axis().y * 222 if swimming else 280) * dt, water - 13, 583)
	var next: float = p.position.x + route.axis().x * (200 if swimming else 261) * dt
	if passed < sluices.size() and next >= sluices[passed] - 15:
		var top := passed % 2 == 0
		if (top and p.position.y < 446) or (not top and water > 510 and p.position.y > 524):
			passed += 1
			route.game.sound("select")
		else: next = sluices[passed] - 15
	p.position.x = maxf(route.entry + 18, next)
	if p.position.x >= route.exit: route.clear_room()

func paint() -> void:
	var water := waterline()
	route.draw_rect(Rect2(route.entry,water,route.exit-route.entry,608-water), Color("72b6cc"))
	route.draw_line(Vector2(route.entry,water), Vector2(route.exit,water), Color("def4e3"), 4)
	for i in range(passed, sluices.size()):
		var y := 452 if i % 2 == 0 else 301
		var height := 156 if i % 2 == 0 else 210
		route.draw_rect(Rect2(sluices[i]-10,y,20,height), Color("627685"))

func pilot() -> Array:
	if passed >= sluices.size(): return ["right"]
	return ["right","fly_up"] if passed % 2 == 0 else ["right","fly_down"]
