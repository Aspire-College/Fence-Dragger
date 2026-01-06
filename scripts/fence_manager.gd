class_name FenceManager
extends Node3D

# --- CONFIGURATION ---
@export var wall_height: float = 1.5
@export var min_distance: float = 0.2
@export var capture_cooldown_time: float = 0.5 
@export var min_loop_points: int = 15 # Prevents tiny arcs from triggering

# --- SIGNALS ---
signal loop_closed(polygon_points: PackedVector2Array)

# --- DATA ---
var points_3d: PackedVector3Array = []
var points_2d: PackedVector2Array = []
var active_mesh: ImmediateMesh
var live_collision_container: StaticBody3D # Container for live collision shapes

# --- COOLDOWN STATE ---
var can_capture: bool = true
var capture_timer: float = 0.0

@onready var mesh_instance: MeshInstance3D = $FenceMesh

func _ready() -> void:
	active_mesh = ImmediateMesh.new()
	mesh_instance.mesh = active_mesh
	
	# Initialize Live Collision Container
	live_collision_container = StaticBody3D.new()
	live_collision_container.add_to_group("ActiveFence") # Tag for collision detection
	add_child(live_collision_container)

func _process(delta: float) -> void:
	if not can_capture:
		capture_timer -= delta
		if capture_timer <= 0:
			can_capture = true

# --- NEW FUNCTION FOR PHYSICS-BASED CLOSURE ---
func force_loop_closure(hit_pos_3d: Vector3) -> void:
	if not can_capture: return
	if points_2d.size() < min_loop_points: return

	var hit_pos_2d = Vector2(hit_pos_3d.x, hit_pos_3d.z)
	
	# Find closest segment that is NOT recent (older than min_loop_points)
	var best_idx = -1
	var min_dist_sq = INF
	var best_intersect_point = Vector2.ZERO
	
	# Exclude last 'min_loop_points' points to avoid self-triggering on recent tail
	var search_limit = points_2d.size() - min_loop_points
	
	# Iterate through old segments to find where we hit
	for i in range(search_limit):
		var p1 = points_2d[i]
		var p2 = points_2d[i+1]
		var close_p = Geometry2D.get_closest_point_to_segment(hit_pos_2d, p1, p2)
		var d = close_p.distance_squared_to(hit_pos_2d)
		
		if d < min_dist_sq:
			min_dist_sq = d
			best_idx = i
			best_intersect_point = close_p
			
	# Tolerance check (e.g., within 2.5 units)
	if best_idx != -1 and min_dist_sq < 6.25:
		print("PHYSICS LOOP CAPTURED!")
		
		# Construct Loop Polygon
		# The loop consists of the hit point, followed by all points from the end of the hit segment 
		# to the current end of the line, and finally closing back to the hit point.
		
		var loop_points_2d = points_2d.slice(best_idx + 1)
		loop_points_2d.insert(0, best_intersect_point)
		loop_points_2d.append(best_intersect_point)
		
		# Emit signal
		loop_closed.emit(loop_points_2d)
		
		# Spawn static loop
		_spawn_static_loop(loop_points_2d, true)
		
		# Clear active line
		_clear_active_line()
		
		can_capture = false
		capture_timer = capture_cooldown_time

func on_fence_started() -> void:
	_clear_active_line()

func on_fence_ended() -> void:
	# Drop the current line as a static object so it fades/collides
	# This handles the case where the button is released without a loop
	if points_2d.size() > 1:
		_spawn_static_loop(points_2d, false)
	_clear_active_line()

func add_fence_point(new_pos: Vector3) -> void:
	if not points_3d.is_empty():
		if points_3d[-1].distance_to(new_pos) < min_distance:
			return 

	points_3d.append(new_pos)
	points_2d.append(Vector2(new_pos.x, new_pos.z)) 
	
	# Update Visuals
	_rebuild_mesh(active_mesh, points_3d)
	
	# Update Collision (Live)
	if points_3d.size() >= 2:
		_add_live_collision_segment(points_3d[-2], points_3d[-1])
	
	if can_capture:
		_check_intersection(points_2d[-1])

func _add_live_collision_segment(p1: Vector3, p2: Vector3) -> void:
	# Create a collision shape for this segment
	var segment_dist = p1.distance_to(p2)
	var mid_point = (p1 + p2) / 2.0
	var look_target = p2
	
	var col_shape = CollisionShape3D.new()
	var box = BoxShape3D.new()
	
	# Size: Width (thin), Height (wall), Length (distance)
	# Note: In LookAt, -Z is forward. We align the length along Z.
	box.size = Vector3(0.2, wall_height, segment_dist) 
	col_shape.shape = box
	
	live_collision_container.add_child(col_shape)
	
	# Position: Center of segment, raised by half height
	col_shape.global_position = mid_point + Vector3(0, wall_height / 2.0, 0)
	
	# Rotation: Look at p2 from p1
	if not p1.is_equal_approx(p2):
		col_shape.look_at(p2 + Vector3(0, wall_height / 2.0, 0), Vector3.UP)

func _check_intersection(current_point: Vector2) -> void:
	if points_2d.size() < min_loop_points: return
	
	var last_idx = points_2d.size() - 1
	var p_new_start = points_2d[last_idx - 1]
	var p_new_end = current_point
	
	# Stop checking before we hit ourselves (prevent immediate self-collision)
	var stop_index = points_2d.size() - min_loop_points
	
	# Check backwards
	for i in range(stop_index, -1, -1):
		var p_old_start = points_2d[i]
		var p_old_end = points_2d[i+1]
		
		var intersection = Geometry2D.segment_intersects_segment(p_new_start, p_new_end, p_old_start, p_old_end)
		
		if intersection != null:
			print("PERFECT LOOP CAPTURED!")
			
			# Slice points
			var loop_points_2d = points_2d.slice(i + 1, points_2d.size() - 1)
			loop_points_2d.insert(0, intersection)
			loop_points_2d.append(intersection)
			
			# Emit signal
			loop_closed.emit(loop_points_2d)
			
			# Spawn static loop
			_spawn_static_loop(loop_points_2d, true)
			
			# Clear active line
			_clear_active_line()
			
			can_capture = false
			capture_timer = capture_cooldown_time
			return

func _spawn_static_loop(loop_2d: PackedVector2Array, is_closed_loop: bool = false) -> void:
	if loop_2d.size() < 2: return
	
	var static_loop = MeshInstance3D.new()
	static_loop.material_override = mesh_instance.material_override
	# Attach the dissolve script so it fades out
	static_loop.set_script(load("res://scripts/fence_dissolve.gd"))
	
	# Configure Dissolve Timing
	static_loop.wait_time = 5.0
	static_loop.fade_time = 2.0
		
	add_child(static_loop)
	
	# Convert 2D path to 3D points
	var loop_3d: PackedVector3Array = []
	for p2 in loop_2d:
		loop_3d.append(Vector3(p2.x, 0, p2.y))
		
	# Use SurfaceTool to build ArrayMesh
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	
	var total_dist = 0.0
	var calculated_dists = [0.0]
	for i in range(1, loop_3d.size()):
		total_dist += loop_3d[i].distance_to(loop_3d[i-1])
		calculated_dists.append(total_dist)
		
	# Build Wall with double-sided faces for collision and visibility
	for i in range(loop_3d.size() - 1):
		var p1 = loop_3d[i]
		var p2 = loop_3d[i+1]
		var d1 = calculated_dists[i]
		var d2 = calculated_dists[i+1]
		
		# Vertex positions
		var v1 = p1
		var v2 = p2
		var v3 = p2 + Vector3(0, wall_height, 0)
		var v4 = p1 + Vector3(0, wall_height, 0)
		
		# Triangle 1 (Front: 1-2-3)
		st.set_uv(Vector2(d1, 0)); st.add_vertex(v1)
		st.set_uv(Vector2(d2, 0)); st.add_vertex(v2)
		st.set_uv(Vector2(d2, 1)); st.add_vertex(v3)
		
		# Triangle 2 (Front: 1-3-4)
		st.set_uv(Vector2(d1, 0)); st.add_vertex(v1)
		st.set_uv(Vector2(d2, 1)); st.add_vertex(v3)
		st.set_uv(Vector2(d1, 1)); st.add_vertex(v4)
		
		# Triangle 3 (Back: 1-3-2) - Opposite winding
		st.set_uv(Vector2(d1, 0)); st.add_vertex(v1)
		st.set_uv(Vector2(d2, 1)); st.add_vertex(v3)
		st.set_uv(Vector2(d2, 0)); st.add_vertex(v2)
		
		# Triangle 4 (Back: 1-4-3) - Opposite winding
		st.set_uv(Vector2(d1, 0)); st.add_vertex(v1)
		st.set_uv(Vector2(d1, 1)); st.add_vertex(v4)
		st.set_uv(Vector2(d2, 1)); st.add_vertex(v3)

	var mesh = st.commit()
	static_loop.mesh = mesh
	
	# Create Static Collision ONLY if it's NOT a closed loop (i.e. it's a wall)
	if not is_closed_loop:
		static_loop.create_trimesh_collision()

func _clear_active_line() -> void:
	points_3d.clear()
	points_2d.clear()
	active_mesh.clear_surfaces()
	
	# Clear live collision shapes
	if live_collision_container:
		for child in live_collision_container.get_children():
			child.queue_free()

func _rebuild_mesh(mesh_target: ImmediateMesh, pts: PackedVector3Array) -> void:
	mesh_target.clear_surfaces()
	if pts.size() < 2: return
	
	var total_dist = 0.0
	var calculated_dists = [0.0]
	
	# Pre-calculate distances for all segments
	for i in range(1, pts.size()):
		total_dist += pts[i].distance_to(pts[i-1])
		calculated_dists.append(total_dist)
	
	# --- PASS 1: VERTICAL WALL ---
	mesh_target.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in range(pts.size()):
		var p = pts[i]
		var d = calculated_dists[i]
		
		mesh_target.surface_set_uv(Vector2(d, 0))
		mesh_target.surface_add_vertex(p)
		
		mesh_target.surface_set_uv(Vector2(d, 1))
		mesh_target.surface_add_vertex(p + Vector3(0, wall_height, 0))
	mesh_target.surface_end()
	
	# --- PASS 2: TOP & BOTTOM RAILS (The 3D "Wire" Shape) ---
	var rail_width = 0.2
	
	# Top Rail
	mesh_target.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in range(pts.size()):
		var p = pts[i] + Vector3(0, wall_height, 0)
		var d = calculated_dists[i]
		var normal = _get_normal(pts, i) * rail_width
		
		mesh_target.surface_set_uv(Vector2(d, 0))
		mesh_target.surface_add_vertex(p - normal)
		
		mesh_target.surface_set_uv(Vector2(d, 1))
		mesh_target.surface_add_vertex(p + normal)
	mesh_target.surface_end()

	# Bottom Rail
	mesh_target.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in range(pts.size()):
		var p = pts[i] + Vector3(0, 0.05, 0) # Lift slightly to avoid z-fighting
		var d = calculated_dists[i]
		var normal = _get_normal(pts, i) * rail_width
		
		mesh_target.surface_set_uv(Vector2(d, 0))
		mesh_target.surface_add_vertex(p - normal)
		
		mesh_target.surface_set_uv(Vector2(d, 1))
		mesh_target.surface_add_vertex(p + normal)
	mesh_target.surface_end()

func _get_normal(pts: PackedVector3Array, i: int) -> Vector3:
	var dir = Vector3.ZERO
	if i < pts.size() - 1:
		dir += (pts[i+1] - pts[i]).normalized()
	if i > 0:
		dir += (pts[i] - pts[i-1]).normalized()
	
	dir = dir.normalized()
	return Vector3(-dir.z, 0, dir.x)
