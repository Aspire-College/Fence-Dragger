extends Control

signal classic_selected
signal survival_selected
signal boss_selected
signal back_pressed

func _on_classic_btn_pressed():
	classic_selected.emit()

func _on_survival_btn_pressed():
	survival_selected.emit()

func _on_boss_btn_pressed():
	boss_selected.emit()

func _on_back_pressed():
	back_pressed.emit()
