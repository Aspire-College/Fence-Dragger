extends Node

# Dictionary to hold sound streams
var sounds: Dictionary = {}

func _ready() -> void:
	# Load sounds
	sounds["battery_pickup"] = load("res://assets/audio/battery_pickup.wav")
	sounds["bull_die"] = load("res://assets/audio/bull_die.wav")
	sounds["loop_closed"] = load("res://assets/audio/loop_closed.wav")
	sounds["game_over"] = load("res://assets/audio/game_over.wav")

func play_sfx(sound_name: String, pitch_scale: float = 1.0) -> void:
	if not sounds.has(sound_name):
		# printerr("AudioManager: Sound not found: " + sound_name)
		return
		
	var player = AudioStreamPlayer.new()
	add_child(player)
	player.stream = sounds[sound_name]
	player.pitch_scale = pitch_scale
	player.play()
	player.finished.connect(player.queue_free)

func play_music(music_name: String) -> void:
	# Placeholder for music logic (looping, fading)
	pass
