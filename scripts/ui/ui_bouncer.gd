class_name UIBouncer
extends Node

## Helper to add "Juicy" squish effects to buttons on press.
## Attach this node as a child of a Button, or manually call setup(button).

@export var target_button: Button
@export var squish_scale: Vector2 = Vector2(0.9, 0.9)
@export var tween_duration: float = 0.1

func _ready() -> void:
	if not target_button:
		var parent = get_parent()
		if parent is Button:
			target_button = parent
	
	if target_button:
		_connect_signals()

func _connect_signals() -> void:
	target_button.button_down.connect(_on_button_down)
	target_button.button_up.connect(_on_button_up)
	target_button.pivot_offset = target_button.size / 2
	target_button.resized.connect(func(): target_button.pivot_offset = target_button.size / 2)

func _on_button_down() -> void:
	var tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(target_button, "scale", squish_scale, tween_duration)

func _on_button_up() -> void:
	var tween = create_tween().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(target_button, "scale", Vector2.ONE, tween_duration * 2)
