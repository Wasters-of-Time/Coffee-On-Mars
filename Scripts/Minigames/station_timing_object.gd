extends CSGBox3D

# References to the player and the timing minigame, assigned in the Inspector.
@export var player: CharacterBody3D
@export var minigame: Control

func interact() -> void:
	# Guard against missing exports so interacting never crashes the scene.
	if player == null or minigame == null:
		return
	player.player_can_move = false # Freeze movement while the minigame is open.
	minigame.start_minigame()

func _ready() -> void:
	if minigame != null:
		minigame.minigame_finished.connect(_on_minigame_finished)

func _on_minigame_finished() -> void:
	if player != null:
		player.player_can_move = true # Restore movement once the round finishes.
