extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Two trail map","Choose a route","Open the shortcut","Hidden third stop","Old town survey"]
const THEMES = ["grass","stone","sand","grass","purple"]
const HINT = "Visit the map markers in any order. Jump at an arch for a shortcut."
const CONTROLS = ["left", "right", "fly_up", "fly_down", "jump"]
const LAYOUTS = [
	[[7,1],[7,2],[7,2]], [[7,2],[8,2],[8,2]], [[8,2],[8,3],[9,3]],
	[[8,3],[9,3],[9,4]], [[9,3],[10,4],[11,4]]
]
var markers: Array[Vector2] = []
var visited: Array[bool] = []
var arch := Vector2.ZERO

func enter() -> void:
	markers.clear()
	visited.clear()
	arch = Vector2(route.entry+112,484)
	markers.append(Vector2(route.exit-105,572))
	markers.append(Vector2(route.entry+198,385))
	if route.difficulty >= 3: markers.append(Vector2(route.exit-104,385))
	for marker in markers: visited.append(false)

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	var open := not visited.has(false)
	var limit: float = route.exit if open else route.exit-25
	var move: Vector2 = route.axis().limit_length()*248*dt
	p.position = (p.position+move).clamp(Vector2(route.entry+18,340),Vector2(limit,583))
	if route.edge("jump") and visited.has(true) and p.position.distance_to(arch)<41:
		for i in range(markers.size()):
			if not visited[i]:
				p.position = markers[i]-Vector2(20,0)
				route.game.sound("magic")
				break
	for i in range(markers.size()):
		if not visited[i] and markers[i].distance_to(p.position)<25:
			visited[i] = true
			route.game.sound("coin")
	if p.position.x >= route.exit: route.clear_room()

func paint() -> void:
	route.draw_arc(arch,27,PI,TAU,22,Color("b992c4") if visited.has(true) else Color("9a9dad"),6,true)
	for i in range(markers.size()):
		route.draw_line(arch,markers[i],Color(0.84,0.76,0.64,0.5),3,true)
		route.draw_circle(markers[i],19,Color("9bd2a7") if visited[i] else Color("ecb575"))
		route.draw_circle(markers[i],8,Color("fbebc6"))

func pilot() -> Array:
	for i in range(markers.size()-1,-1,-1):
		if visited[i]: continue
		var delta: Vector2 = markers[i]-route.player.position
		if absf(delta.y)>10: return ["fly_up" if delta.y<0 else "fly_down"]
		if absf(delta.x)>12: return ["right" if delta.x>0 else "left"]
		return []
	return ["right"]
