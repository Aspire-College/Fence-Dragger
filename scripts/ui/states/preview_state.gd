extends MenuState

var ui_scene = preload("res://scenes/ui/StagePreviewPopup.tscn")
var ui_instance: Control
var setup_data: Dictionary = {}

func enter() -> void:
	ui_instance = ui_scene.instantiate()
	manager.add_child(ui_instance)
	
	ui_instance.cancel_pressed.connect(_on_cancel)
	
	# Configure
	if setup_data.get("type") == "classic":
		ui_instance.setup_classic()
	elif setup_data.get("type") == "survival":
		ui_instance.setup_survival(setup_data.get("stage", 1))
	elif setup_data.get("type") == "boss":
		ui_instance.setup_boss(setup_data.get("id", ""))

func exit() -> void:
	if ui_instance:
		ui_instance.queue_free()

func _on_cancel() -> void:
	manager.change_state(load("res://scripts/ui/states/mode_select_state.gd").new())
