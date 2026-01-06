extends Control

signal cancel_pressed

# UI References
@onready var title_lbl = $CenterContainer/CardPanel/VBox/HeaderPanel/TitleLabel
@onready var image_rect = $CenterContainer/CardPanel/VBox/BodyMargin/BodyVBox/ImageFrame/PreviewImage
@onready var instruct_lbl = $CenterContainer/CardPanel/VBox/BodyMargin/BodyVBox/InfoBox/InfoVBox/InstructionsLabel
@onready var wave_lbl = $CenterContainer/CardPanel/VBox/BodyMargin/BodyVBox/InfoBox/InfoVBox/WaveInfoLabel
@onready var play_btn = $CenterContainer/CardPanel/VBox/BodyMargin/BodyVBox/Buttons/PlayButtonContainer/PlayButton
@onready var lock_overlay = $CenterContainer/CardPanel/VBox/BodyMargin/BodyVBox/Buttons/PlayButtonContainer/LockOverlay
@onready var lock_reason_lbl = $CenterContainer/CardPanel/VBox/BodyMargin/BodyVBox/LockReasonLabel

# Data Storage
var target_mode = Global.GameMode.SURVIVAL
var target_stage = 1
var target_boss_id = ""

func _ready():
	# Connect signals if not done in editor
	if not play_btn.pressed.is_connected(_on_play_pressed):
		play_btn.pressed.connect(_on_play_pressed)
	var cancel_btn = $CenterContainer/CardPanel/VBox/BodyMargin/BodyVBox/Buttons/CancelButton
	if not cancel_btn.pressed.is_connected(_on_cancel_pressed):
		cancel_btn.pressed.connect(_on_cancel_pressed)

func setup_survival(stage_num: int):
	target_mode = Global.GameMode.SURVIVAL
	target_stage = stage_num
	
	title_lbl.text = "SURVIVAL: STAGE " + str(stage_num)
	instruct_lbl.text = "[center]Goal: Survive all waves.\nTip: Use obstacles to corner bulls.[/center]"
	
	if stage_num > Global.save_data["highest_stage_unlocked"]:
		_lock_stage("Complete Survival Stage " + str(stage_num - 1) + " first")
	else:
		_unlock_stage()

	if stage_num == 1:
		wave_lbl.text = "Length: 1 Wave (Warm Up)"
	elif stage_num == 2:
		wave_lbl.text = "Length: 3 Waves"

func setup_boss(boss_id: String):
	target_mode = Global.GameMode.BOSS_BATTLE
	target_boss_id = boss_id
	
	wave_lbl.text = "Target: ELITE CLASS"
	
	if boss_id == "bulldozer":
		title_lbl.text = "BOSS: THE BULLDOZER"
		instruct_lbl.text = "[center]WARNING: Smashes Fences.\nStrat: Circle him fast before he touches the line![/center]"
		
		if not Global.save_data["boss_unlocked_bulldozer"]:
			_lock_stage("Complete the current stage of Survival mode first")
		else:
			_unlock_stage()
			
	elif boss_id == "volt":
		title_lbl.text = "BOSS: THE VOLT"
		instruct_lbl.text = "[center]WARNING: Teleports.\nStrat: Wait for the cooldown, then trap.[/center]"
		
		if not Global.save_data["boss_unlocked_volt"]:
			_lock_stage("Complete Survival Stage 2 first")
		else:
			_unlock_stage()

func setup_classic():
	target_mode = Global.GameMode.CLASSIC
	title_lbl.text = "CLASSIC MODE"
	instruct_lbl.text = "[center]Endless score attack.\nHow long can you survive?[/center]"
	wave_lbl.text = "Waves: Infinite"
	_unlock_stage()

# --- INTERNAL HELPERS ---
func _lock_stage(reason: String):
	lock_overlay.visible = true
	lock_reason_lbl.visible = true
	lock_reason_lbl.text = reason
	play_btn.disabled = true

func _unlock_stage():
	lock_overlay.visible = false
	lock_reason_lbl.visible = false
	play_btn.disabled = false

# --- SIGNALS ---
func _on_play_pressed():
	Global.current_mode = target_mode
	Global.current_stage = target_stage
	Global.current_boss_id = target_boss_id
	SceneLoader.load_scene("res://scenes/GameWorld.tscn")

func _on_cancel_pressed():
	cancel_pressed.emit()
