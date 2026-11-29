extends "res://scripts/expedition/chapter.gd"

const NAMES = ["Cloud assembly","Undersea handoff","Hilltown finish","Mechanism relay","Cloudberry returns"]
const THEMES = ["grass","sand","stone","purple","purple"]
const HINT = "Complete all three challenges to record a full run."
const LAYOUTS = [
	[[8,2],[8,2],[9,3]], [[8,2],[9,3],[9,3]], [[9,2],[9,3],[10,4]],
	[[9,3],[9,3],[10,4]], [[10,3],[10,4],[11,4]]
]
const Glider = preload("res://scripts/expedition/glider.gd")
const Oxygen = preload("res://scripts/expedition/oxygen.gd")
const Gearbox = preload("res://scripts/expedition/gearbox.gd")
const Weather = preload("res://scripts/expedition/weather.gd")
const Relay = preload("res://scripts/expedition/relay.gd")
const Robot = preload("res://scripts/expedition/robot.gd")
const Ropes = preload("res://scripts/expedition/ropes.gd")
const Blocks = preload("res://scripts/expedition/blocks.gd")
const TIMED = true
const SEQUENCES = [
	[Ropes, Glider, Relay],
	[Oxygen, Relay, Blocks],
	[Gearbox, Weather, Gearbox],
	[Blocks, Robot, Ropes],
	[Glider, Oxygen, Gearbox],
]

var driver: RefCounted

func enter() -> void:
	var module: GDScript = SEQUENCES[route.stage][route.section]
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
