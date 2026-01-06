class_name ClassicState
extends GameState

func _on_enter() -> void:
	print("Entering Classic Mode State")
	
	# 1. Visuals: Cozy Theme
	_setup_environment()
	
	# 2. Logic: Endless Spawner
	game_world.mobile_ui.wave_label.text = "CLASSIC MODE"
	game_world._start_classic_spawner()

func _setup_environment() -> void:
	# Floor
	var floor_classic = game_world.get_node_or_null("FloorClassic")
	var floor_survival = game_world.get_node_or_null("FloorSurvival")
	
	if floor_classic: floor_classic.visible = true
	if floor_survival: floor_survival.visible = false
	
	# Trees
	game_world._spawn_trees()
	
	# Reset Lighting/Sky to Default (Cozy) if needed
	# (Assuming default scene settings are Cozy, so minimal changes needed here)
	# But strict state machine should ensure it.
	var world_env = game_world.get_node_or_null("WorldEnvironment")
	if world_env and world_env.environment:
		var sky_mat = world_env.environment.sky.sky_material as ProceduralSkyMaterial
		if sky_mat:
			# Cozy Colors
			sky_mat.sky_top_color = Color(0.4, 0.6, 0.9, 1)
			sky_mat.sky_horizon_color = Color(0.9, 0.9, 0.9, 1)
			sky_mat.ground_bottom_color = Color(0.8, 0.8, 0.8, 1)
			sky_mat.ground_horizon_color = Color(0.9, 0.9, 0.9, 1)
			world_env.environment.sky.sky_material.sky_energy_multiplier = 1.0
			world_env.environment.ambient_light_energy = 1.0
	
	var sun = game_world.get_node_or_null("DirectionalLight3D")
	if sun:
		sun.light_color = Color(1, 0.95, 0.9, 1)
		sun.rotation_degrees = Vector3(-45, 45, 0)
