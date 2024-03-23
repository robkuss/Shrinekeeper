class_name Projectile extends Node2D

@export var element : Elements.ElementType
@export var damage : float
@export var speed : float
var direction : Vector2

func _ready():
	$AnimatedSprite2D.play("default")
	$HitBox.body_entered.connect(on_hitbox_entered)
	$AudioStreamPlayer.play()

func _process(delta):
	if (direction.x < 0):
		$AnimatedSprite2D.flip_h = true
	else:
		$AnimatedSprite2D.flip_h = false
	global_position = global_position + direction * speed * delta


func set_direction(dir : Vector2):
	direction = dir

func on_hitbox_entered(body):
	if body.is_in_group("Player"):
		var element_handler: ElementHandler = ElementHandler.new()
		element_handler.add_element(element)
		body.take_damage(damage, element_handler)
		queue_free()
