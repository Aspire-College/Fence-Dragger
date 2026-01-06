extends CanvasLayer

@onready var flux_bar: TextureProgressBar = $HUD/FluxBar
@onready var score_label: Label = $HUD/ScoreLabel
@onready var wave_label: Label = $HUD/WaveLabel
@onready var game_over_panel: Panel = $GameOverPanel
@onready var final_score_label: Label = $GameOverPanel/CenterContainer/VBoxContainer/FinalScoreLabel

func _on_player_flux_changed(current: float, max_val: float) -> void:
	flux_bar.max_value = max_val
	flux_bar.value = current

func update_score(new_score: int) -> void:
	score_label.text = "SCORE: " + str(new_score)
	final_score_label.text = "Final Score: " + str(new_score)

func update_wave(wave_num: int, wave_name: String = "") -> void:
	if wave_name != "":
		wave_label.text = "WAVE %d\n%s" % [wave_num, wave_name]
	else:
		wave_label.text = "WAVE %d" % wave_num

func show_game_over() -> void:
	game_over_panel.visible = true
	# Ensure mouse is visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_restart_button_pressed() -> void:
	get_tree().reload_current_scene()

func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
