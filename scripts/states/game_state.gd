@abstract class_name GameState
extends Node

var game_world: Node3D

func enter(world: Node3D) -> void:
	game_world = world
	_on_enter()

func exit() -> void:
	_on_exit()
	game_world = null

func update(delta: float) -> void:
	pass

# Virtual methods
func _on_enter() -> void: pass
func _on_exit() -> void: pass
