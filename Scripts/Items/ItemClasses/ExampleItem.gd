class_name ExampleItem extends ItemBase

func _init() -> void:
	ItemMesh = BoxMesh.new()
	ItemName = "Example Item"
	ItemPropertiesDictionary = {
		Enums.ItemProperties.Energy : 1 
	}
