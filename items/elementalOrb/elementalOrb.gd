extends Node2D
class_name  ElementalOrb
@export var type: Elements.ElementType
var move_to_player = false
@onready var player : Player = get_tree().get_first_node_in_group("Player")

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
	await get_tree().create_timer(0.5).timeout
	move_to_player = true

func _process(delta):
	if move_to_player:
		position = position.lerp(player.position, delta * 5)
func _on_area_2d_body_entered(body):
	if body.name == "Player" && body.has_method("collect_element_orb"):
		body.collect_element_orb(type)
		queue_free()
