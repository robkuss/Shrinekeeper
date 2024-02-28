extends Node
@export var heals : float

func _on_area_2d_body_entered(body):
	if body.is_in_group("Player"):
		body.receive_healing(heals)
		queue_free()
