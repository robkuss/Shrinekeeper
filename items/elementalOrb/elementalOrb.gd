extends Node2D
class_name  ElementalOrb
var type: Elements.ElementType
signal element_collected(element: Elements.ElementType)

func _ready():
	$AnimatedSprite2D.play("default")
	$AnimationPlayer.play("default")
	# connect signal to element handler dings


func _on_area_2d_body_entered(body):
	if body.name == "Player":
		print(Elements.get_element_string(type))
		element_collected.emit()
		queue_free()
