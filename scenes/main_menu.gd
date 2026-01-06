extends Control

func _on_survival_button_pressed() -> void:
	Global.current_mode = Global.GameMode.SURVIVAL
	get_tree().change_scene_to_file("res://scenes/GameWorld.tscn")

func _on_classic_button_pressed() -> void:
	Global.current_mode = Global.GameMode.CLASSIC
	get_tree().change_scene_to_file("res://scenes/GameWorld.tscn")

func _on_quit_button_pressed() -> void:
	get_tree().quit()