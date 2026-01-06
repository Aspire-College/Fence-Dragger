extends Node3D

@export var battery_scene: PackedScene
@export var max_batteries: int = 3
@export var spawn_radius: float = 100.0 # Keep this inside your fence arena size
@export var spawn_interval: float = 5.0 # Seconds between checks

var timer: float = 0.0

func _process(delta: float) -> void:
	timer -= delta
	if timer <= 0:
		timer = spawn_interval
		_check_and_spawn()

func _check_and_spawn() -> void:
	# Count how many batteries currently exist
	var current_batteries = get_tree().get_nodes_in_group("Pickups").size()
	
	if current_batteries < max_batteries:
		spawn_battery()

func spawn_battery() -> void:
	if not battery_scene: return
	
	var battery = battery_scene.instantiate()
	add_child(battery)
	
	# Random Position logic
	var random_x = randf_range(-spawn_radius, spawn_radius)
	var random_z = randf_range(-spawn_radius, spawn_radius)
	
	battery.global_position = Vector3(random_x, 0.5, random_z)
