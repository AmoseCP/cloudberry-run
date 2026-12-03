extends "res://scripts/expedition/chapter.gd"

const Catalog = preload("res://scripts/expedition/catalog.gd")
const NAMES = ["Stormspine summit", "Zero hour vault"]
const THEMES = ["snow", "stone"]
const HINT = "Beat each room's clock. A mistake costs a life."
const NO_CHECKPOINT_HINT = "Beat each room's clock. A mistake sends you back to the entrance."
const SEQUENCES = [
	[Catalog.Walls, Catalog.Ropes, Catalog.Glider, Catalog.Gravity],
	[Catalog.Circuit, Catalog.Echo, Catalog.Blocks, Catalog.Oxygen, Catalog.Relay],
]
const LAYOUTS = [
	[[10, 5], [11, 5], [11, 5], [10, 5]],
	[[10, 5], [10, 4], [11, 6], [11, 5], [11, 3]],
]
const GEM_ROOMS = [[0, 1, 3], [0, 2, 4]]
const ROOM_LIMITS = [[2.7, 2.35, 4.6, 6.4], [5.1, 5.25, 4.0, 4.5, 10.8]]

var driver: RefCounted

func enter() -> void:
	var module: GDScript = SEQUENCES[route.expert][route.section]
	driver = module.new()
	driver.route = route
	driver.enter()

func tick(dt: float) -> void:
	route.hint("Release the rope in the gold arc." if driver.get_script() == Catalog.Ropes else driver.HINT)
	driver.tick(dt)

func paint() -> void:
	if driver != null: driver.paint()

func controls() -> Array:
	return driver.controls() if driver != null else super.controls()

func pilot() -> Array:
	return driver.pilot() if driver != null else []
