extends RefCounted

const Walls = preload("res://scripts/expedition/walls.gd")
const Ropes = preload("res://scripts/expedition/ropes.gd")
const Crates = preload("res://scripts/expedition/crates.gd")
const Gravity = preload("res://scripts/expedition/gravity.gd")
const Mud = preload("res://scripts/expedition/mud.gd")
const Oxygen = preload("res://scripts/expedition/oxygen.gd")
const Tide = preload("res://scripts/expedition/tide.gd")
const Glider = preload("res://scripts/expedition/glider.gd")
const Delivery = preload("res://scripts/expedition/delivery.gd")
const Gearbox = preload("res://scripts/expedition/gearbox.gd")
const Circuit = preload("res://scripts/expedition/circuit.gd")
const Echo = preload("res://scripts/expedition/echo.gd")
const Lantern = preload("res://scripts/expedition/lantern.gd")
const Blocks = preload("res://scripts/expedition/blocks.gd")
const Forks = preload("res://scripts/expedition/forks.gd")
const Weather = preload("res://scripts/expedition/weather.gd")
const Amphibian = preload("res://scripts/expedition/amphibian.gd")
const Robot = preload("res://scripts/expedition/robot.gd")
const Relay = preload("res://scripts/expedition/relay.gd")
const Homeward = preload("res://scripts/expedition/homeward.gd")
const CHAPTERS = [Walls, Ropes, Crates, Gravity, Mud, Oxygen, Tide, Glider, Delivery, Gearbox, Circuit, Echo, Lantern, Blocks, Forks, Weather, Amphibian, Robot, Relay, Homeward]
const NAMES = Walls.NAMES + Ropes.NAMES + Crates.NAMES + Gravity.NAMES + Mud.NAMES + Oxygen.NAMES + Tide.NAMES + Glider.NAMES + Delivery.NAMES + Gearbox.NAMES + Circuit.NAMES + Echo.NAMES + Lantern.NAMES + Blocks.NAMES + Forks.NAMES + Weather.NAMES + Amphibian.NAMES + Robot.NAMES + Relay.NAMES + Homeward.NAMES
const THEMES = Walls.THEMES + Ropes.THEMES + Crates.THEMES + Gravity.THEMES + Mud.THEMES + Oxygen.THEMES + Tide.THEMES + Glider.THEMES + Delivery.THEMES + Gearbox.THEMES + Circuit.THEMES + Echo.THEMES + Lantern.THEMES + Blocks.THEMES + Forks.THEMES + Weather.THEMES + Amphibian.THEMES + Robot.THEMES + Relay.THEMES + Homeward.THEMES
