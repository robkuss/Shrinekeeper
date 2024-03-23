extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func interact():
	get_tree().root.add_child(load("res://ui/Menus/ShopkeeperMenu/ShopkeeperMenu.tscn").instantiate())

func _on_area_2d_body_entered(body):
	if body.name == "Player":
		$InteractionSymbol.visible = true
		body.interact.connect(interact)
	


func _on_area_2d_body_exited(body):
	if body.name == "Player":
		$InteractionSymbol.visible = false
		body.interact.disconnect(interact)
