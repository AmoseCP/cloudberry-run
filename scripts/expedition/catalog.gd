extends RefCounted

const Walls = preload("res://scripts/expedition/walls.gd")
const Ropes = preload("res://scripts/expedition/ropes.gd")
const Crates = preload("res://scripts/expedition/crates.gd")
const Gravity = preload("res://scripts/expedition/gravity.gd")
const CHAPTERS = [Walls, Ropes, Crates, Gravity]
const NAMES = Walls.NAMES + Ropes.NAMES + Crates.NAMES + Gravity.NAMES
const THEMES = Walls.THEMES + Ropes.THEMES + Crates.THEMES + Gravity.THEMES
