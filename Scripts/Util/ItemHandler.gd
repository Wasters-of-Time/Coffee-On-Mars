extends Node

var main : Node

func _ready() -> void:
	main = get_tree().root.get_node("Main")

func spawnItemObject(itemBase: ItemBase, location: Vector3):
	var newItem = ItemObject.new(itemBase)
	newItem.position = location
	main.add_child(newItem)