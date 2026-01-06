class_name PlayerBike
extends CharacterBody3D

# --- SIGNALS ---
signal fence_started 
signal fence_point_added(point_position: Vector3) 
signal fence_ended
signal flux_changed(current_value: float, max_value: float)
signal fence_collision(collision_point: Vector3) # <--- NEW SIGNAL
signal died 

# --- SETTINGS ---
@export_category("Bike Physics")
@export var max_speed: float = 25.0
@export var acceleration: float = 20.0
@export var friction: float = 15.0
@export var turn_speed: float = 4.0
@export var jump_force: float = 12.0
@export var gravity: float = 30.0

@export_category("Flux System") # <--- NEW SETTINGS
@export var max_flux: float = 100.0
@export var flux_drain_rate: float = 25.0  # Empty in 4 seconds
@export var flux_recharge_rate: float = 15.0 # Recharge in ~6 seconds

# --- STATE ---
var current_speed: float = 0.0
var current_flux: float = 100.0
var is_fencing: bool = false # Tracks if we are holding the button
var vertical_velocity: float = 0.0

# --- NODES ---
@onready var visuals: Node3D = $Visuals
@onready var wheel_f: Node3D = $Visuals/WheelFront
@onready var wheel_b: Node3D = $Visuals/WheelBack

func _ready() -> void:
	# Initialize UI immediately
	current_flux = max_flux
	flux_changed.emit(current_flux, max_flux)

func _physics_process(delta: float) -> void:
	_handle_car_movement(delta)
	_animate_wheels(delta)
	_handle_flux(delta)       # <--- NEW LOGIC
	_handle_fence_input()
	move_and_slide()
	
	# CHECK COLLISIONS
	# 1. Detect Active Fence (For Loop Closure)
	if is_fencing:
		for i in get_slide_collision_count():
			var col = get_slide_collision(i)
			var collider = col.get_collider()
			if collider.is_in_group("ActiveFence"):
				fence_collision.emit(col.get_position())
				break # One hit is enough

	# 2. Auto-Jump on Obstacles (Rocks, Walls, Fences)
	if is_on_wall():
		jump()

func _handle_flux(delta: float) -> void:
	if is_fencing:
		# Drain fuel
		current_flux -= flux_drain_rate * delta
		if current_flux <= 0:
			current_flux = 0
			_force_stop_fence() # Ran out of gas!
			
	# Update UI every frame
	flux_changed.emit(current_flux, max_flux)

# --- NEW FUNCTION FOR BATTERIES ---
func add_flux(amount: float) -> void:
	current_flux += amount
	if current_flux > max_flux:
		current_flux = max_flux
	
	# Visual feedback
	print("Battery Collected! Flux: ", current_flux)
	flux_changed.emit(current_flux, max_flux)

func _handle_fence_input() -> void:
	# 1. START: Only if we have fuel
	if Input.is_action_just_pressed("fire_lasso"):
		if current_flux > 5.0: # Minimum fuel required to start
			is_fencing = true
			fence_started.emit()
	
	# 2. DURING: Emit points
	if Input.is_action_pressed("fire_lasso") and is_fencing:
		var back_tire_pos = global_position + (global_transform.basis.z * 1.5)
		fence_point_added.emit(back_tire_pos)
		
	# 3. END: Manual Release
	if Input.is_action_just_released("fire_lasso"):
		is_fencing = false
		fence_ended.emit()

func _force_stop_fence() -> void:
	is_fencing = false
	fence_ended.emit()

func _handle_car_movement(delta: float) -> void:
	# AUTO-GAS LOGIC (From Phase 5)
	var input_vector = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var target_speed = max_speed 
	
	if input_vector.y > 0: # Braking
		target_speed = 0.0
	
	var accel_rate = acceleration
	if input_vector.y > 0:
		accel_rate = friction * 2.0 
		
	current_speed = move_toward(current_speed, target_speed, accel_rate * delta)

	if abs(current_speed) > 0.5:
		var reverse_mult = 1.0 if current_speed > 0 else -1.0
		rotate_y(-input_vector.x * turn_speed * reverse_mult * delta)
		
		var lean_amount = input_vector.x * 0.3
		visuals.rotation.z = lerp(visuals.rotation.z, lean_amount, 5 * delta)
	else:
		visuals.rotation.z = lerp(visuals.rotation.z, 0.0, 5 * delta)

	# Apply Horizontal Velocity
	var forward_vel = -transform.basis.z * current_speed
	velocity.x = forward_vel.x
	velocity.z = forward_vel.z
	
	# Gravity Logic
	if not is_on_floor():
		vertical_velocity -= gravity * delta
	else:
		if vertical_velocity < 0:
			vertical_velocity = -1.0 # Maintain ground contact
			
	velocity.y = vertical_velocity

func _animate_wheels(delta: float) -> void:
	var rotation_amount = current_speed * delta * 2.0 
	wheel_f.rotate_x(rotation_amount)
	wheel_b.rotate_x(rotation_amount)
	
	var steering_input = Input.get_axis("move_right", "move_left")
	wheel_f.rotation.y = lerp(wheel_f.rotation.y, steering_input * 0.5, 10 * delta)

# Public function called by the GameWorld when a loop is closed
func force_stop_fencing() -> void:
	if is_fencing:
		is_fencing = false
		fence_ended.emit()
		jump() # <--- Auto Jump on loop closure!

func jump() -> void:
	if is_on_floor():
		vertical_velocity = jump_force

func die() -> void:
	died.emit()
	set_physics_process(false)
	# Optional: Play explosion effect or animation here
