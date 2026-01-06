extends Node3D

@onready var fence_manager: FenceManager = $FenceManager
@onready var mobile_ui: CanvasLayer = $MobileUI
@onready var player: PlayerBike = $PlayerBike 
@onready var wave_manager: Node = $WaveManager

# --- RESOURCES ---
# (No external scene needed now)

# --- DATA ---
var score: int = 0
var current_state: GameState

func _ready() -> void:
	if fence_manager:
		fence_manager.loop_closed.connect(_on_loop_closed)
	
	if player and fence_manager:
		# Ensure connections that might be missing in the scene file
		if not player.fence_ended.is_connected(fence_manager.on_fence_ended):
			player.fence_ended.connect(fence_manager.on_fence_ended)
		
		# Connect collision-based loop closure
		if not player.fence_collision.is_connected(fence_manager.force_loop_closure):
			player.fence_collision.connect(fence_manager.force_loop_closure)
	
	if player and mobile_ui:
		player.flux_changed.connect(mobile_ui._on_player_flux_changed)
		player.died.connect(_on_player_died)
		
	# Initialize UI
	mobile_ui.update_score(score)
	
	# PRE-LOAD VISUALS (Fix: Set correct environment immediately)
	var floor_classic: Node3D = get_node_or_null("FloorClassic")
	var floor_survival: Node3D = get_node_or_null("FloorSurvival")
	var obstacles: Node3D = get_node_or_null("Obstacles")
	
	if Global.current_mode == Global.GameMode.SURVIVAL:
		if floor_classic: floor_classic.visible = false
		if floor_survival: floor_survival.visible = true
		if obstacles: obstacles.visible = false # Hide rocks for Survival
	else:
		if floor_classic: floor_classic.visible = true
		if floor_survival: floor_survival.visible = false
		if obstacles: obstacles.visible = true # Show rocks for Classic
	
	# Connect Wave Manager to UI
	if wave_manager:
		wave_manager.wave_started.connect(func(w, n): mobile_ui.update_wave(w, n))
	
	# START GAME STATE MACHINE
	await get_tree().create_timer(2.0).timeout # Common startup delay
	
	if Global.current_mode == Global.GameMode.SURVIVAL:
		_change_state(SurvivalState.new())
	else:
		_change_state(ClassicState.new())

func _change_state(new_state: GameState) -> void:
	if current_state:
		current_state.exit()
		current_state.queue_free()
	
	current_state = new_state
	add_child(current_state)
	current_state.enter(self)

func _process(delta: float) -> void:
	if current_state:
		current_state.update(delta)

# --- HELPER FUNCTIONS FOR STATES ---
# (Kept public so States can call them)

func _start_classic_spawner() -> void:
	# Show "CLASSIC MODE" on UI
	# Assuming we repurpose update_wave for this text
	mobile_ui.wave_label.text = "CLASSIC MODE" 

	var timer = Timer.new()
	timer.wait_time = 3.0 # Check every 3 seconds
	timer.autostart = true
	add_child(timer)
	
	timer.timeout.connect(_maintain_classic_population)

func _maintain_classic_population() -> void:
	# Desired population: 5 Bulls constantly
	var target_pop = 5
	var current_pop = get_tree().get_nodes_in_group("Enemies").size()
	
	if current_pop < target_pop:
		var missing = target_pop - current_pop
		
		# Slowly ramp up difficulty based on Score
		var intellect = EnemyBull.Intellect.DUMB
		if score > 2000: intellect = EnemyBull.Intellect.SMART # Smart bulls appear after 2000 points
		
		# Spawn the missing amount
		if wave_manager:
			wave_manager.spawn_wave_enemies(missing, intellect)

func _spawn_trees() -> void:
	# Create shared meshes/materials to optimize performance
	var trunk_mesh = CylinderMesh.new()
	trunk_mesh.top_radius = 0.4
	trunk_mesh.bottom_radius = 0.5
	trunk_mesh.height = 8.0 
	
	var trunk_mat = StandardMaterial3D.new()
	trunk_mat.albedo_color = Color(0.4, 0.3, 0.2) # Darker wood
	trunk_mesh.material = trunk_mat

	# Spawn trunks in a ring from radius 40 to 120
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	for i in range(80): # Slightly fewer trees
		var angle = rng.randf_range(0, TAU)
		var dist = rng.randf_range(40.0, 120.0)
		var pos = Vector3(sin(angle) * dist, 0, cos(angle) * dist)
		
		# Create Tree Root
		var tree = Node3D.new()
		add_child(tree)
		tree.global_position = pos
		
		# Create Trunk
		var trunk = MeshInstance3D.new()
		trunk.mesh = trunk_mesh
		trunk.position.y = 4.0 # Half of height (8.0)
		
		# Random tilt for natural look
		trunk.rotation.x = rng.randf_range(-0.1, 0.1)
		trunk.rotation.z = rng.randf_range(-0.1, 0.1)
		
		tree.add_child(trunk)
		
		# Random scaling for variety
		var scale_mod = rng.randf_range(0.8, 1.5)
		tree.scale = Vector3(scale_mod, scale_mod, scale_mod)
		tree.rotation.y = rng.randf_range(0, TAU)

@onready var game_over_screen = $MobileUI/GameOverScreen

func _on_player_died() -> void:
	print("Player Died! Game Over.")
	AudioManager.play_sfx("game_over")
	# Pass current wave and score to the screen
	var wave_num = 1
	if wave_manager:
		wave_num = wave_manager.current_wave_index + 1
	
	game_over_screen.display(wave_num, score)

func _on_loop_closed(polygon_points: PackedVector2Array) -> void:
	# 1. STOP PLAYER
	if player:
		player.force_stop_fencing()
	
	AudioManager.play_sfx("loop_closed")
		
	# 2. CHECK FOR KILLS
	var enemies = get_tree().get_nodes_in_group("Enemies")
	var enemies_caught = 0 # Track how many we got in one loop!
	
	for enemy in enemies:
		var enemy_pos_2d = Vector2(enemy.global_position.x, enemy.global_position.z)
		
		if Geometry2D.is_point_in_polygon(enemy_pos_2d, polygon_points):
			# KILL CONFIRMED
			if enemy.has_method("die"):
				enemy.die()
			else:
				enemy.queue_free()
			
			enemies_caught += 1

	# 3. CALCULATE SCORE (Combo System)
	if enemies_caught > 0:
		# Base points: 100 per enemy
		# Combo Multiplier: If you catch 3 at once, you get triple points!
		var points = (enemies_caught * 100) * enemies_caught
		_add_score(points)

func _add_score(amount: int) -> void:
	score += amount
	print("Score: ", score)
	mobile_ui.update_score(score)
