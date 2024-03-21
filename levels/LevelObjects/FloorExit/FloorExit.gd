extends StaticBody2D

var is_active = true
signal exit_floor


func _ready():
	exit_floor.connect(get_tree().get_root().get_node("Main/Dungeon").exit_floor)
func _on_area_2d_body_entered(body):
	if body.name == "Player" && is_active:
		$InteractionSymbol.visible = true
		body.interact.connect(exit)


func _on_area_2d_body_exited(body):
	if body.name == "Player" && is_active:
		$InteractionSymbol.visible = false
		body.interact.disconnect(exit)
		
func exit():
	exit_floor.emit()
	queue_free()
	pass
