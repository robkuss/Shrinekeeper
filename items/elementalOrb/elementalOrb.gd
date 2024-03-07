extends Node2D
class_name  ElementalOrb
@export var type: Elements.ElementType

func _ready():
	$AnimatedSprite2D.play("default")
	$AnimationPlayer.play("default")


func _on_area_2d_body_entered(body):
	if body.name == "Player" && body.has_method("collect_element_orb"):
		body.collect_element_orb(type)
		queue_free()
