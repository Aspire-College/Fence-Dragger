extends MenuState

var ui_scene = preload("res://scenes/ui/MainMenu.tscn")
var ui_instance: Control

func enter() -> void:
	ui_instance = ui_scene.instantiate()
	manager.add_child(ui_instance)
	
	ui_instance.start_pressed.connect(_on_start)
	ui_instance.quit_pressed.connect(_on_quit)

func exit() -> void:
	if ui_instance:
		ui_instance.queue_free()

func _on_start() -> void:
	manager.change_state(load("res://scripts/ui/states/mode_select_state.gd").new())

func _on_quit() -> void:
	manager.get_tree().quit()
