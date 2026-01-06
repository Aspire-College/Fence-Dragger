extends Node3D

@export var rotation_speed: float = 2.0

func _process(delta: float) -> void:
	rotation.y += deg_to_rad(rotation_speed) * delta
