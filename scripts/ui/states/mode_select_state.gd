extends MenuState

var ui_scene = preload("res://scenes/ui/ModeSelect.tscn")
var ui_instance: Control

func enter() -> void:
	ui_instance = ui_scene.instantiate()
	manager.add_child(ui_instance)
	
	ui_instance.classic_selected.connect(_on_classic)
	ui_instance.survival_selected.connect(_on_survival)
	ui_instance.boss_selected.connect(_on_boss)
	ui_instance.back_pressed.connect(_on_back)

func exit() -> void:
	if ui_instance:
		ui_instance.queue_free()

func _on_classic() -> void:
	var state = load("res://scripts/ui/states/preview_state.gd").new()
	state.setup_data = {"type": "classic"}
	manager.change_state(state)

func _on_survival() -> void:
	var state = load("res://scripts/ui/states/preview_state.gd").new()
	state.setup_data = {"type": "survival", "stage": 1}
	manager.change_state(state)

func _on_boss() -> void:
	var state = load("res://scripts/ui/states/preview_state.gd").new()
	state.setup_data = {"type": "boss", "id": "bulldozer"}
	manager.change_state(state)

func _on_back() -> void:
	manager.change_state(load("res://scripts/ui/states/main_menu_state.gd").new())
