extends Node

signal wave_started(wave_number: int, wave_name: String)
signal wave_cleared
signal all_waves_complete

# --- CONFIGURATION ---
@export var enemy_scene: PackedScene  # Drag EnemyBull.tscn here
@export var spawn_points_container: Node3D # Drag the 'SpawnPoints' node here

# --- WAVE DATA ---
var waves: Array[WaveData] = []

func _ready() -> void:
	_init_waves()

func _init_waves() -> void:
	# --- PHASE 1: THE WARM UP ---
	waves.append(_create_wave(3, 0, "WARM UP"))
	waves.append(_create_wave(5, 0, "HERD MENTALITY"))
	waves.append(_create_wave(7, 0, "STAMPEDE"))
	
	# --- PHASE 2: THE AMBUSH (Smart Bulls) ---
	waves.append(_create_wave(3, 1, "THEY ARE LEARNING"))
	waves.append(_create_wave(5, 1, "INTERCEPTION"))
	waves.append(_create_wave(6, 1, "CALCULATED ATTACK"))
	
	# --- PHASE 3: CHAOS (Mixed) ---
	waves.append(_create_wave(8, 0, "SWARM"))
	waves.append(_create_wave(4, 1, "ELITE SQUAD"))
	
	# --- PHASE 4: THE BOSSES ---
	waves.append(_create_wave(2, 2, "THE TWINS"))
	waves.append(_create_wave(1, 3, "THE MINOTAUR"))

func _create_wave(count: int, intellect: int, w_name: String) -> WaveData:
	var w = WaveData.new()
	w.count = count
	w.intellect = intellect
	w.wave_name = w_name
	return w

# --- STATE ---
var current_wave_index: int = -1
var enemies_remaining: int = 0
var is_wave_active: bool = false

func start_game() -> void:
	current_wave_index = -1
	start_next_wave()

func start_next_wave() -> void:
	current_wave_index += 1
	
	if current_wave_index >= waves.size():
		print("VICTORY! ALL WAVES CLEARED!")
		all_waves_complete.emit()
		return
	
	var wave_data = waves[current_wave_index]
	enemies_remaining = wave_data.count
	var intellect = wave_data.intellect
	var wave_name = wave_data.wave_name
	
	print("STARTING WAVE: ", current_wave_index + 1)
	wave_started.emit(current_wave_index + 1, wave_name)
	is_wave_active = true
	
	spawn_wave_enemies(enemies_remaining, intellect)

# Made public (removed underscore) for external calls
func spawn_wave_enemies(count: int, intellect: int) -> void:
	# Get list of markers
	var markers = spawn_points_container.get_children()
	
	for i in range(count):
		# 1. Instantiate
		var enemy = enemy_scene.instantiate()
		
		# 2. Setup Intellect
		# (Make sure your Enemy Script has 'intellect_type' exported!)
		if "intellect_type" in enemy:
			enemy.intellect_type = intellect
			
		# 3. Position (Pick a random marker with separation check)
		var spawn_pos = Vector3.ZERO
		var attempts = 10
		var valid_pos = false
		
		while attempts > 0:
			var random_marker = markers.pick_random()
			# Add randomness
			var offset = Vector3(randf_range(-5, 5), 0, randf_range(-5, 5))
			spawn_pos = random_marker.global_position + offset
			
			# Check distance to other enemies to prevent stacking
			valid_pos = true
			var existing = get_tree().get_nodes_in_group("Enemies")
			for other in existing:
				if other.global_position.distance_to(spawn_pos) < 3.0: # 3 meters buffer
					valid_pos = false
					break
			
			if valid_pos: break
			attempts -= 1
			
		enemy.global_position = spawn_pos
		
		# 4. Connect Death Signal (CRITICAL)
		# We need to know when this specific enemy dies
		enemy.tree_exiting.connect(_on_enemy_killed)
		
		# 5. Add to Scene
		# Adding to GameWorld root so they aren't stuck inside the Manager node
		get_parent().add_child.call_deferred(enemy)
		
		# stagger spawns slightly?
		await get_tree().create_timer(0.2).timeout

func _on_enemy_killed() -> void:
	# Note: tree_exiting triggers when they are deleted
	if not is_wave_active: return
	
	enemies_remaining -= 1
	print("Enemy Down! Remaining: ", enemies_remaining)
	
	if enemies_remaining <= 0:
		print("WAVE CLEARED!")
		is_wave_active = false
		wave_cleared.emit()
		
		# Start next wave after a short break
		await get_tree().create_timer(3.0).timeout
		start_next_wave()