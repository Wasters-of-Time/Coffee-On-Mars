extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


#O start here

func _on_new_game_pressed() -> void:
	get_tree().change_scene_to_file("res://main.tscn")


func _on_continue_pressed() -> void:
	get_tree().change_scene_to_file("res://main.tscn")


func _on_options_pressed() -> void:
	get_tree().change_scene_to_file("res://Menus/options.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()
