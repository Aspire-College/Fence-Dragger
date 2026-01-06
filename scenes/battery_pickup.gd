extends Area3D

@export var fuel_amount: float = 30.0 # How much fuel it gives
@export var float_speed: float = 2.0

func _process(delta: float) -> void:
	# VISUAL: Spin and Bob
	rotation.y += 3.0 * delta
	# Simple bobbing effect using Sine wave
	var bob_height = sin(Time.get_ticks_msec() * 0.005) * 0.1
	$MeshInstance3D.position.y = bob_height

func _on_body_entered(body: Node3D) -> void:
	# Check if the body is the Player (using the Group we set earlier)
	if body.is_in_group("Player"):
		if body.has_method("add_flux"):
			body.add_flux(fuel_amount)
			
			AudioManager.play_sfx("battery_pickup")
			queue_free() # Destroy the battery
