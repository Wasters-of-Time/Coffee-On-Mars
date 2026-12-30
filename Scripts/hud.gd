extends CanvasLayer

@onready var goal_label = $GoalLabel



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	update_goals(0, 3)

func update_goals(completed: int, total: int) -> void:
	goal_label.text = str(completed) + "/" + str(total)
	print("GOAL:", completed, "/", total)
