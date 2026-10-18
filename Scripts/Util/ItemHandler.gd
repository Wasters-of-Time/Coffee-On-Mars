extends Node

var main : Node
var itemDictionary : Dictionary[String, Resource]

func _ready() -> void:
	main = get_tree().root.get_node("Main")
	var prefix : String = "res://Data/Items/" 
	var itemDir : PackedStringArray = ResourceLoader.list_directory(prefix)
	for i : String in itemDir:
		var iBase : ItemBase = ResourceLoader.load(prefix + i)
		itemDictionary.set(iBase.ItemID, iBase)

func spawnItemObject(itemID: String, location: Vector3):
	var newItem = ItemObject.new(itemID)
	newItem.position = location
	main.add_child(newItem)
