extends Node

var _target_scene_path: String = ""

## call this to start the loading process
func load_scene(path: String) -> void:
	_target_scene_path = path
	# Switch to the loading screen scene.
	# The loading screen itself will handle the threaded loading in its _ready/_process.
	get_tree().change_scene_to_file("res://scenes/ui/LoadingScreen.tscn")

## Called by the LoadingScreen to know what to load
func get_target_scene_path() -> String:
	return _target_scene_path
