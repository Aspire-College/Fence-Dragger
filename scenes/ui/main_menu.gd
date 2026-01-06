extends Control

signal start_pressed
signal options_pressed
signal quit_pressed

func _on_start_pressed():
	start_pressed.emit()

func _on_options_pressed():
	options_pressed.emit()

func _on_quit_pressed():
	quit_pressed.emit()
