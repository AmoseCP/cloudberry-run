extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Carry the parcel","Car to plane","Water to shore","Three-stage relay","Night freight"]
const THEMES = ["grass","stone","sand","purple","stone"]
const HINT = "Jump to load or hand over the parcel. Steer around the barriers."
const CONTROLS = ["left", "right", "fly_up", "fly_down", "jump"]
const LAYOUTS = [
	[[7,1],[7,1],[8,2]], [[8,2],[8,3],[8,3]], [[8,3],[8,1],[9,2]],
	[[9,2],[9,3],[10,4]], [[9,4],[10,2],[11,3]]
]
var dock := Vector2.ZERO
var parcel := Vector2.ZERO
var loaded := false
var delivered := false
var obstacles: Array[Rect2] = []
var drift := Vector2.ZERO

func enter() -> void:
	dock = Vector2(route.exit-80,438 if route.difficulty>=3 else 558)
	parcel = Vector2(route.entry+62,558)
	loaded = false
	delivered = false
	drift = Vector2.ZERO
	obstacles.clear()
	var x: float = (route.entry+route.exit)*0.5
	obstacles.append(Rect2(x-12,476,24,118) if route.difficulty>=2 else Rect2(x-12,338,24,143))
	if route.difficulty>=3: obstacles.append(Rect2(x+92,324,24,111))
	route.player.sprite.visible = route.difficulty == 1

func tick(dt: float) -> void:
	var p: CharacterBody2D = route.player
	var touch: Vector2 = route.axis().limit_length()
	drift = drift.move_toward(touch*(208+route.difficulty*9),dt*(760-route.difficulty*110))
	var limit: float = route.exit if delivered else route.exit-21
	var next := (p.position+drift*dt).clamp(Vector2(route.entry+18,336),Vector2(limit,583))
	for solid in obstacles:
		if solid.grow(13).has_point(next):
			if not solid.grow(13).has_point(Vector2(next.x,p.position.y)): next.y = p.position.y
			if solid.grow(13).has_point(next): next.x = p.position.x
	p.position = next
	if route.edge("jump"):
		if not loaded and not delivered and p.position.distance_to(parcel)<37:
			loaded = true
			route.game.sound("select")
		elif loaded and p.position.distance_to(dock)<35:
			loaded = false
			delivered = true
			parcel = dock
			route.game.sound("magic")
	if loaded: parcel = p.position + Vector2(-15,-24)
	if p.position.x>=route.exit: route.clear_room()

func paint() -> void:
	if route.difficulty == 4:
		route.draw_rect(Rect2(route.entry,325,route.exit-route.entry,275),Color(0.26,0.54,0.73,0.28))
	elif route.difficulty == 2:
		route.draw_rect(Rect2(route.entry,445,route.exit-route.entry,158),Color(0.42,0.49,0.55,0.35))
	for solid in obstacles: route.draw_rect(solid,Color("8d839a"))
	route.draw_rect(Rect2(dock-Vector2(28,17),Vector2(56,34)),Color("95c4a2") if delivered else Color("aab6ce"))
	route.draw_rect(Rect2(parcel-Vector2(10,10),Vector2(20,20)),Color("e9b275"))
	var p: Vector2 = route.player.position
	if route.difficulty == 2:
		route.draw_rect(Rect2(p-Vector2(28,14),Vector2(56,24)),Color("d7a085"))
		for x in [-16,17]: route.draw_circle(p+Vector2(x,12),7,Color("4a4658"))
	elif route.difficulty == 3:
		route.draw_colored_polygon(PackedVector2Array([p+Vector2(-34,-9),p+Vector2(32,0),p+Vector2(-17,15)]),Color("90cabe"))
	elif route.difficulty == 4:
		route.draw_circle(p,22,Color("e7c08a"))
		route.draw_circle(p+Vector2(6,-3),13,Color("b9e2e4"))

func pilot() -> Array:
	if delivered: return ["right"]
	var p: CharacterBody2D = route.player
	var dest := dock if loaded else parcel
	if not loaded: return aim(dest)
	var solid := obstacles[0]
	if p.position.x < solid.end.x+23:
		var safe := 422.0 if route.difficulty>=2 else 550.0
		if absf(p.position.y-safe)>12:
			return ["fly_up" if safe<p.position.y else "fly_down"]
		return ["right"]
	if obstacles.size()>1 and p.position.x<obstacles[1].end.x+24:
		if p.position.y<471: return ["fly_down"]
		return ["right"]
	return aim(dest)

func aim(dest: Vector2) -> Array:
	var d: Vector2 = dest-route.player.position
	if absf(d.x)>19: return ["right" if d.x>0 else "left"]
	if absf(d.y)>15: return ["fly_up" if d.y<0 else "fly_down"]
	return ["jump"] if not Input.is_action_pressed("jump") else []
