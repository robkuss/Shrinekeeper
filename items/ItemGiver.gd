extends Node2D
class_name ItemGiver
@export var items : Array[InRunItem]
# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

func give_items():
	for item in items:
		get_parent().find_child("ItemHandler").equip_item(item)
