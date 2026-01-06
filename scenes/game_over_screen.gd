extends Control

signal restart_clicked

@onready var score_label: Label = $FinalScoreLabel

func _ready() -> void:
   # Hide initially just in case
   visible = false

func display(waves: int, score: int) -> void:
   score_label.text = "Waves Survived: %d\nTotal Score: %d" % [waves, score]
   visible = true
   
   # Pause the game so things stop moving
   get_tree().paused = true

func _on_restart_button_pressed() -> void:
   get_tree().paused = false # Unpause!
   restart_clicked.emit()
   get_tree().reload_current_scene() # Reloads GameWorld
