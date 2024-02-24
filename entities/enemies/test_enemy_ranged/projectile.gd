class_name Projectile extends Node2D

@export var element : Elements.ElementType
@export var damage : float
@export var speed : float
var direction : Vector2

func _process(delta):
	global_position = global_position + direction * speed * delta


func set_direction(dir : Vector2):
	direction = dir
