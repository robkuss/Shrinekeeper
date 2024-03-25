class_name Projectile extends Node2D

@export var element : Elements.ElementType
@export var damage : float
@export var speed : float
var direction : Vector2
var origin : Node2D

func _ready():
	$AnimatedSprite2D.play("default")
	$HitBox.body_entered.connect(on_hitbox_entered)
	if (origin is Hirspinne):
		$AudioStreamPlayer.volume_db = -10
	else:
		$AudioStreamPlayer.volume_db = 0
	$AudioStreamPlayer.play()

func _process(delta):
	if (direction.x < 0):
		$AnimatedSprite2D.flip_h = true
	else:
		$AnimatedSprite2D.flip_h = false
	global_position = global_position + direction * speed * delta


func set_direction(dir : Vector2):
	direction = dir
	
func set_speed(_speed : float) :
	speed = _speed
	
func set_damage(_damage : float) :
	damage = _damage
	
func set_origin(_origin : Node2D):
	origin = _origin

func on_hitbox_entered(body):
	if body.is_in_group("Player"):
		var element_handler: ElementHandler = ElementHandler.new()
		element_handler.add_element(element)
		body.take_damage(damage, element_handler)
		queue_free()
