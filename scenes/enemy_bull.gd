class_name EnemyBull
extends CharacterBody3D

# --- CONFIGURATION ---
enum Intellect { DUMB, SMART, BOSS }
@export var intellect_type: Intellect = Intellect.DUMB
@export var base_speed: float = 25.5
@export var turn_speed: float = 5.0
@export var damage: float = 10.0
@export var avoidance_force: float = 15.0

# --- COMPONENTS ---
var player: Node3D = null
var animation_player: AnimationPlayer = null

# --- RAYCASTS (Created in code to ensure they exist) ---
var ray_front: RayCast3D
var ray_left: RayCast3D
var ray_right: RayCast3D

func _ready() -> void:
	# 1. SETUP MODEL
	_setup_visuals()
	
	# 2. SETUP SENSORS
	_setup_sensors()
	
	# 3. FIND PLAYER
	player = get_tree().get_first_node_in_group("Player")

func _setup_visuals() -> void:
	var model_path = "res://assets/models/bull/Classic Bull.glb"
	if Global.current_mode == Global.GameMode.SURVIVAL:
		model_path = "res://assets/models/bull/Robot Bull 1.glb"
		
	var model_scene = load(model_path)
	if model_scene:
		var model = model_scene.instantiate()
		model.name = "VisualModel"
		add_child(model)
		
		# Align with Player Bike visuals (Offset by 0.6)
		model.position = Vector3(0, 0.6, 0)
		
		_setup_animation(model)

func _setup_animation(model_root: Node) -> void:
	# Load animation library
	var anim_lib_path = "res://assets/models/bull/Bull Anim.glb"
	var anim_scene = load(anim_lib_path)
	if not anim_scene: return
	
	var anim_instance = anim_scene.instantiate()
	var src_player = anim_instance.get_node_or_null("AnimationPlayer")
	
	if src_player:
		# Create new player on our model
		animation_player = AnimationPlayer.new()
		animation_player.speed_scale = 1.2 # Speed up by 20%
		model_root.add_child(animation_player)
		
		var anim_name = "Galloping"
		if not src_player.has_animation(anim_name):
			anim_name = src_player.get_animation_list()[0] # Fallback
			
		var anim = src_player.get_animation(anim_name)
		anim.loop_mode = Animation.LOOP_LINEAR
		
		var lib = AnimationLibrary.new()
		lib.add_animation("run", anim)
		animation_player.add_animation_library("", lib)
		animation_player.play("run")
		
	anim_instance.queue_free()

func _setup_sensors() -> void:
	var feelers = Node3D.new()
	feelers.name = "Feelers"
	feelers.position.y = 0.5 # Lift off ground
	add_child(feelers)
	
	# Extended Range Sensors
	ray_front = _create_ray(feelers, Vector3(0, 0, -8))      # Long forward look
	ray_left = _create_ray(feelers, Vector3(-5, 0, -6))      # Angled Left (approx 40 deg)
	ray_right = _create_ray(feelers, Vector3(5, 0, -6))      # Angled Right (approx 40 deg)

func _create_ray(parent: Node, target: Vector3) -> RayCast3D:
	var ray = RayCast3D.new()
	ray.target_position = target
	ray.enabled = true
	parent.add_child(ray)
	return ray

func _physics_process(delta: float) -> void:
	if not player: return
	
	# 1. FLAT CHASE DIRECTION (XZ Plane Only)
	var target_pos = player.global_position
	var my_pos = global_position
	
	# Force Y to be equal so we don't look up/down
	target_pos.y = my_pos.y 
	
	var chase_dir = (target_pos - my_pos).normalized()
	
	# 2. AVOIDANCE (Obstacles)
	var avoidance = _get_avoidance_vector()
	
	# 3. SEPARATION (Flocking - Push away from other bulls)
	var separation = _get_separation_force()
	
	# Blend chase with avoidance and separation. 
	# If avoidance is high, it dominates.
	var final_dir = (chase_dir + avoidance + separation).normalized()
	
	# 4. ROTATION (Look where we go)
	if final_dir != Vector3.ZERO:
		# Smooth turn using lerp
		var target_look = my_pos + final_dir
		
		# Create a temp transform to get the desired rotation
		var current_trans = transform
		var target_trans = current_trans.looking_at(target_look, Vector3.UP)
		
		# Interpolate rotation
		transform.basis = transform.basis.slerp(target_trans.basis, turn_speed * delta)
		
		rotation.x = 0 # STRICTLY LOCK PITCH
		rotation.z = 0 # STRICTLY LOCK ROLL
	
	# 5. MOVEMENT
	velocity = -transform.basis.z * base_speed
	velocity.y = 0 # STRICTLY LOCK VERTICAL MOVEMENT
	
	move_and_slide()
	
	# 6. COLLISION CHECK
	for i in get_slide_collision_count():
		var col = get_slide_collision(i)
		var collider = col.get_collider()
		if collider and collider.is_in_group("Player"):
			if collider.has_method("die"):
				collider.die()

func _get_separation_force() -> Vector3:
	var separation_force = Vector3.ZERO
	var neighbor_count = 0
	var separation_radius = 4.0 # Keep bulls 4 meters apart
	
	var neighbors = get_tree().get_nodes_in_group("Enemies")
	for neighbor in neighbors:
		if neighbor == self: continue
		
		var dist = global_position.distance_to(neighbor.global_position)
		if dist < separation_radius and dist > 0:
			# Push away! The closer they are, the stronger the push.
			var push_dir = (global_position - neighbor.global_position).normalized()
			# Inverse square-ish falloff for natural feel (1.0 at 0 dist, 0.0 at radius)
			var strength = 1.0 - (dist / separation_radius)
			separation_force += push_dir * strength
			neighbor_count += 1
			
	if neighbor_count > 0:
		# Average the force and scale it up to be meaningful relative to chase_dir (length 1)
		separation_force = (separation_force / neighbor_count) * 2.5
		
	return separation_force

func _get_avoidance_vector() -> Vector3:
	var avoid = Vector3.ZERO
	var hit_something = false
	
	# 1. FRONT SENSOR (CRITICAL)
	if ray_front.is_colliding():
		var col = ray_front.get_collider()
		if col and not col.is_in_group("Player"):
			hit_something = true
			# We are blocked frontally. Decide which way to turn.
			if not ray_left.is_colliding():
				# Left is open, steer Left (-X relative to bull)
				# Note: basis.x is Right. So -basis.x is Left.
				avoid -= transform.basis.x * 3.0
			elif not ray_right.is_colliding():
				# Right is open, steer Right (+X)
				avoid += transform.basis.x * 3.0
			else:
				# Both sides blocked (dead end or wide wall).
				# Default to hard right to try and circle.
				avoid += transform.basis.x * 3.0
				
	# 2. SIDE SENSORS (CORRECTIVE)
	if ray_left.is_colliding():
		var col = ray_left.get_collider()
		if col and not col.is_in_group("Player"):
			hit_something = true
			avoid += transform.basis.x * 1.5 # Push Right
			
	if ray_right.is_colliding():
		var col = ray_right.get_collider()
		if col and not col.is_in_group("Player"):
			hit_something = true
			avoid -= transform.basis.x * 1.5 # Push Left
	
	if hit_something:
		return avoid * avoidance_force # Do not normalize here, let magnitude override chase
	
	return Vector3.ZERO

func die() -> void:
	AudioManager.play_sfx("bull_die")
	queue_free()
