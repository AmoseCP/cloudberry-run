extends "res://scripts/expedition/chapter.gd"

const Catalog = preload("res://scripts/expedition/catalog.gd")
const HINT = "Complete three sections and reach the green flag."
const SEQUENCES = [
	[Catalog.Walls, Catalog.Ropes, Catalog.Crates],
	[Catalog.Gravity, Catalog.Mud, Catalog.Oxygen],
	[Catalog.Tide, Catalog.Glider, Catalog.Delivery],
	[Catalog.Gearbox, Catalog.Circuit, Catalog.Echo],
	[Catalog.Lantern, Catalog.Blocks, Catalog.Forks],
	[Catalog.Weather, Catalog.Amphibian, Catalog.Robot],
	[Catalog.Delivery, Catalog.Blocks, Catalog.Relay],
	[Catalog.Glider, Catalog.Ropes, Catalog.Gearbox],
]
var driver: RefCounted

func enter() -> void:
	var module: GDScript = SEQUENCES[route.challenge][route.section]
	driver = module.new()
	driver.route = route
	driver.enter()

func tick(dt: float) -> void:
	route.hint(driver.HINT)
	driver.tick(dt)

func paint() -> void:
	if driver != null: driver.paint()

func pilot() -> Array:
	return driver.pilot() if driver != null else []

func controls() -> Array:
	return driver.controls() if driver != null else super.controls()
