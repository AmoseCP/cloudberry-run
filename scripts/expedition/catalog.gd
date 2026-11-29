extends RefCounted

const Walls = preload("res://scripts/expedition/walls.gd")
const Ropes = preload("res://scripts/expedition/ropes.gd")
const CHAPTERS = [Walls, Ropes]
const NAMES = Walls.NAMES + Ropes.NAMES
const THEMES = Walls.THEMES + Ropes.THEMES
