extends RefCounted

var route: Node

func enter() -> void:
	pass

func tick(_dt: float) -> void:
	pass

func paint() -> void:
	pass

# Tests steer through the same input actions used by players.
func pilot() -> Array:
	return []
