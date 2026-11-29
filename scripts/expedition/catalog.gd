extends RefCounted

const Walls = preload("res://scripts/expedition/walls.gd")
const Ropes = preload("res://scripts/expedition/ropes.gd")
const Crates = preload("res://scripts/expedition/crates.gd")
const CHAPTERS = [Walls, Ropes, Crates]
const NAMES = Walls.NAMES + Ropes.NAMES + Crates.NAMES
const THEMES = Walls.THEMES + Ropes.THEMES + Crates.THEMES
