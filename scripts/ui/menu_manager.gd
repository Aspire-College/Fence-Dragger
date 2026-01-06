class_name MenuManager
extends Control

var current_state: MenuState

func _ready() -> void:
	# Initial State
	change_state(load("res://scripts/ui/states/main_menu_state.gd").new())

func change_state(new_state: MenuState) -> void:
	if current_state:
		current_state.exit()
		current_state.queue_free()
	
	current_state = new_state
	current_state.name = "CurrentState"
	current_state.manager = self
	add_child(current_state)
	current_state.enter()
