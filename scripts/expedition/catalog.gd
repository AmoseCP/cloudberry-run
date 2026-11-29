extends RefCounted

const Walls = preload("res://scripts/expedition/walls.gd")
const Ropes = preload("res://scripts/expedition/ropes.gd")
const Crates = preload("res://scripts/expedition/crates.gd")
const Gravity = preload("res://scripts/expedition/gravity.gd")
const Mud = preload("res://scripts/expedition/mud.gd")
const CHAPTERS = [Walls, Ropes, Crates, Gravity, Mud]
const NAMES = Walls.NAMES + Ropes.NAMES + Crates.NAMES + Gravity.NAMES + Mud.NAMES
const THEMES = Walls.THEMES + Ropes.THEMES + Crates.THEMES + Gravity.THEMES + Mud.THEMES
