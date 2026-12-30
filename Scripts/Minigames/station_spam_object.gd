extends CSGBox3D

#referances the player and the Minigame
@export var player: CharacterBody3D
@export var minigame: Control

func interact():
	if player == null or minigame == null:
		return
	player.player_can_move = false #stops player from moving and starts minigame
	minigame.start_minigame()

func _ready() -> void:
	if minigame != null: #if minigame not found, dont crash the game
		minigame.minigame_finished.connect(_on_minigame_finished)

func _on_minigame_finished() -> void:
	if player != null: #if player not found, dont crash the game
		player.player_can_move = true #once the minigame is finished, the player can move again
