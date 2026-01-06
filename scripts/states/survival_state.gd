class_name SurvivalState
extends GameState

func _on_enter() -> void:
	print("Entering Survival Mode State")
	
	# 1. Visuals: Lab Theme
	_setup_environment()
	
	# 2. Logic: Wave Manager
	if game_world.wave_manager:
		game_world.wave_manager.start_game()

func _setup_environment() -> void:
	# Floor
	var floor_classic = game_world.get_node_or_null("FloorClassic")
	var floor_survival = game_world.get_node_or_null("FloorSurvival")
	
	if floor_classic: floor_classic.visible = false
	if floor_survival: floor_survival.visible = true
	
	# Hide Rocks
	var rocks = game_world.get_node_or_null("Obstacles")
	if rocks: rocks.visible = false
	
	# Lighting: Lab Style
	var world_env = game_world.get_node_or_null("WorldEnvironment")
	if world_env and world_env.environment:
		var env = world_env.environment
		var sky_mat = env.sky.sky_material as ProceduralSkyMaterial
		if sky_mat:
			# Clean Lab Sky
			sky_mat.sky_top_color = Color(0.1, 0.15, 0.2) 
			sky_mat.sky_horizon_color = Color(0.4, 0.6, 0.8)
			sky_mat.ground_bottom_color = Color(0.0, 0.0, 0.0)
			sky_mat.ground_horizon_color = Color(0.4, 0.6, 0.8)
			
			env.sky.sky_material.sky_energy_multiplier = 1.0
			env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
			env.ambient_light_energy = 0.5
			
			env.ssr_enabled = true
			env.glow_enabled = true
			env.glow_intensity = 0.8
	
	var sun = game_world.get_node_or_null("DirectionalLight3D")
	if sun:
		sun.rotation_degrees = Vector3(-70, 45, 0)
		sun.light_color = Color(0.8, 0.9, 1.0)
		sun.light_energy = 1.0
		sun.shadow_enabled = true
