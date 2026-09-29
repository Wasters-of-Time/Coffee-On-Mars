extends RigidBody3D
class_name ItemObject

@export var Base: ItemBase
var isHovered: bool = false
@export var IsHovered: bool:
	get: return isHovered

func _init(initBase : ItemBase) -> void:
	Base = initBase
	var MeshNode = MeshInstance3D.new()
	MeshNode.mesh = Base.ItemMesh
	add_child(MeshNode)
	var CollisionNode = CollisionShape3D.new()
	CollisionNode.shape = BoxShape3D.new()
	add_child(CollisionNode)