class_name Projectile extends Node2D

@export var element : Elements.ElementType
@export var damage : float
@export var speed : float
var direction : Vector2

func _ready():
	$HitBox.body_entered.connect(on_hitbox_entered)

func _process(delta):
	global_position = global_position + direction * speed * delta


func set_direction(dir : Vector2):
	direction = dir

func on_hitbox_entered(body):
	if body.is_in_group("Player"):
		body.take_damage(damage)
		queue_free()
