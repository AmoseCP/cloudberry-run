extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Crate door", "Loading step", "Double plate", "Box yard", "Warehouse relay"]
const THEMES = ["stone","sand","stone","grass","purple"]
const HINT = "Push every crate onto its plate to open the gate."
const LAYOUTS = [
	[[6,1],[6,1],[7,1]], [[7,1],[7,2],[8,1]], [[7,2],[8,2],[7,2]],
	[[8,2],[9,3],[7,2]], [[8,2],[9,3],[9,3]]
]
var crates: Array[Vector2] = []
var plates: Array[Vector2] = []

func enter() -> void:
	crates.clear()
	plates.clear()
	for row in range(route.difficulty):
		var y := 583.0 - row * 82
		crates.append(Vector2(route.entry + 100 + row * 26, y))
		plates.append(Vector2(route.exit - 95 - row * 34, y))

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	var next: Vector2 = p.position + route.axis().limit_length() * 245 * dt
	next.y = clampf(next.y, 360, 583)
	var open := true
	for i in range(crates.size()):
		var delta: Vector2 = next - crates[i]
		if absf(delta.y) < 24 and absf(delta.x) < 38 and delta.x <= 0:
			if route.axis().x > 0: crates[i].x = minf(plates[i].x, next.x + 38)
			next.x = minf(next.x, crates[i].x - 34)
		open = open and crates[i].distance_to(plates[i]) <= 2
	p.position = next.clamp(Vector2(route.entry+18, 360), Vector2(route.exit - (0 if open else 22), 583))
	if open and p.position.x >= route.exit: route.clear_room()

func paint() -> void:
	for i in range(crates.size()):
		var base := plates[i]
		route.draw_rect(Rect2(base - Vector2(25,-19), Vector2(50,7)), Color("93cd9b") if crates[i].distance_to(base) < 2 else Color("e0aa67"))
		route.draw_rect(Rect2(crates[i] - Vector2(21,21), Vector2(42,42)), Color("a56948"))
		route.draw_line(crates[i] - Vector2(18,18), crates[i] + Vector2(18,18), Color("e8b577"), 5)
	for y in range(410, 582, 82):
		route.draw_line(Vector2(route.entry + 25,y + 25), Vector2(route.exit-20,y+25), Color("9f9cb5"), 3)

func pilot() -> Array:
	var p: CharacterBody2D = route.player
	for i in range(crates.size()):
		if crates[i].distance_to(plates[i]) < 2: continue
		if p.position.x > crates[i].x - 53 and absf(p.position.y - crates[i].y) > 7: return ["left"]
		if p.position.y < crates[i].y - 5: return ["fly_down"]
		if p.position.y > crates[i].y + 5: return ["fly_up"]
		return ["right"]
	return ["fly_up"] if p.position.y > 384 else ["right"]
