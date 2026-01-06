extends MeshInstance3D

var wait_time: float = 5.0
var fade_time: float = 2.0

func _ready() -> void:
	# Wait before starting the fade
	if wait_time > 0:
		await get_tree().create_timer(wait_time).timeout
	
	# Fade out
	var tween = create_tween()
	tween.tween_property(self, "transparency", 1.0, fade_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_callback(queue_free)
