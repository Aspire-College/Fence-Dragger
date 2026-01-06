extends Node

enum GameMode { SURVIVAL, CLASSIC, BOSS_BATTLE }

var current_mode: GameMode = GameMode.SURVIVAL
var current_stage: int = 1
var current_boss_id: String = ""

var save_data: Dictionary = {
	"highest_stage_unlocked": 1,
	"boss_unlocked_bulldozer": false,
	"boss_unlocked_volt": false
}
