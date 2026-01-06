extends Control

var target_path: String
var progress: Array = []
var _did_start_loading: bool = false
var _fake_loading_complete: bool = false
var _real_loading_complete: bool = false
var _loaded_resource: Resource = null

@onready var rail = $CenterContainer/VBoxContainer/LoadingArea/Rail
@onready var loading_icon = $CenterContainer/VBoxContainer/LoadingArea/Rail/LoadingIcon
@onready var fact_label = $CenterContainer/VBoxContainer/FactPanel/MarginContainer/FactLabel

var fantasy_facts = [
	"Spectral bulls guard ancient mazes, their horns made of solidified moonlight.",
	"The thunder-hoof Taurus breed can shatter castle walls with a single stampede.",
	"Minotaur elders often serve as keepers of forbidden libraries in deep underground cities.",
	"Crystalline-hided bulls of the shattered plains reflect magical spells back at casters.",
	"The breath of an ancient Ignis Bull is not fire, but pure molten gold."
]

func _ready() -> void:
	target_path = SceneLoader.get_target_scene_path()
	
	# 1. Set Random Fact
	if not fantasy_facts.is_empty():
		fact_label.text = "[center]" + fantasy_facts.pick_random() + "[/center]"
	
	# Wait a frame to ensure the UI layout (sizes) are calculated
	await get_tree().process_frame
	
	# 2. Setup Icon Scaling (Maintain Aspect Ratio)
	var tex = loading_icon.texture
	if tex:
		var ratio = tex.get_width() / float(tex.get_height())
		var icon_height = rail.size.y
		var icon_width = icon_height * ratio
		loading_icon.size.x = icon_width
		loading_icon.size.y = icon_height
		
		# The cowboy/bike is on the RIGHT of the image.
		# START: Right edge of image (Cowboy) is at the LEFT of the rail (x=0)
		var start_x = -icon_width
		
		# END: Right edge of image (Cowboy) is at the RIGHT of the rail (x=rail.width)
		var end_x = rail.size.x - icon_width
		
		# Set initial position
		loading_icon.position.x = start_x
		
		var total_dist = end_x - start_x
		
		# 3. Start Staggered "Stop & Go" Animation (Total ~5s)
		var tween = create_tween()
		
		# Move to 30% quickly (1s)
		tween.tween_property(loading_icon, "position:x", start_x + (total_dist * 0.3), 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		# "Stuck" for a moment (0.5s)
		tween.tween_interval(0.5)
		# Burst to 75% (1s)
		tween.tween_property(loading_icon, "position:x", start_x + (total_dist * 0.75), 1.0).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
		# "Stuck" again (1.5s)
		tween.tween_interval(1.5)
		# Fast finish (1.0s)
		tween.tween_property(loading_icon, "position:x", end_x, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		
		tween.tween_callback(_on_fake_loading_finished)

	if target_path == "":
		push_error("LoadingScreen: No target scene path set in SceneLoader!")
		return
	
	# Start Real Loading (Use sub-threads for better performance)
	ResourceLoader.load_threaded_request(target_path, "", true)
	_did_start_loading = true

func _process(_delta: float) -> void:
	if not _did_start_loading or _real_loading_complete:
		return
		
	var status = ResourceLoader.load_threaded_get_status(target_path, progress)
	
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		_real_loading_complete = true
		_loaded_resource = ResourceLoader.load_threaded_get(target_path)
		_check_transition()
		
	elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
		push_error("LoadingScreen: Failed to load resource: " + target_path)
		_did_start_loading = false

func _on_fake_loading_finished() -> void:
	_fake_loading_complete = true
	_check_transition()

func _check_transition() -> void:
	if _fake_loading_complete and _real_loading_complete:
		get_tree().change_scene_to_packed(_loaded_resource)