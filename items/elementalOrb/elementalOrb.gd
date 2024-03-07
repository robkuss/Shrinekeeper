extends Node2D
class_name  ElementalOrb
@export var type: Elements.ElementType

func _ready():
	match type:
		Elements.ElementType.ELECTRO:
			$AnimatedSprite2D.play("electro")
		Elements.ElementType.FIRE:
			$AnimatedSprite2D.play("fire")
		Elements.ElementType.ICE:
			$AnimatedSprite2D.play("ice")
		Elements.ElementType.NATURE:
			$AnimatedSprite2D.play("nature")
		Elements.ElementType.POISON:
			$AnimatedSprite2D.play("poison")
		Elements.ElementType.WIND:
			$AnimatedSprite2D.play("wind")
		_:
			$AnimatedSprite2D.play("default")
	$AnimationPlayer.play("default")


func _on_area_2d_body_entered(body):
	if body.name == "Player" && body.has_method("collect_element_orb"):
		body.collect_element_orb(type)
		queue_free()
