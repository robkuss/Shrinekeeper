extends Node2D
var is_first = true
@export var items : Array[InRunItem]
# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

func _process(delta):
	if is_first:
		is_first = false
		for item in items:
			get_parent().find_child("ItemHandler").equip_item(item)
