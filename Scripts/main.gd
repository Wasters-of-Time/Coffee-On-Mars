extends Node3D

@onready var spam_minigame: Control = $Spam_minigame
@onready var timing_minigame: Control = $Timing_minigame # Match exact node name in main.tscn.
@onready var hud = $HUD

var completed_goals: int = 0
const TOTAL_GOALS: int = 2

var spam_done: bool = false
var timing_done: bool = false # Guard flag so replaying Station 2 won't double-count.

func _ready() -> void:
	spam_minigame.minigame_finished.connect(_on_spam_finished)
	timing_minigame.minigame_finished.connect(_on_timing_finished) # Listen for completion.

func _on_spam_finished() -> void:
	if spam_done:
		return
	spam_done = true
	_complete_goal()

func _on_timing_finished() -> void:
	if timing_done:
		return
	timing_done = true
	_complete_goal()

# Shared helper so every minigame updates the counter and HUD the same way.
func _complete_goal() -> void:
	completed_goals += 1
	hud.update_goals(completed_goals, TOTAL_GOALS)
