extends CharacterBody2D

class_name Enemy

@export var health: float = 100.0
@export var movement_speed: float = 10.0
@export var attack_power: float = 10.0
@export var attack_speed: float = 1.0
@export var attack_range: float = 200.0
@export var element: StringName = "placeholder"
@export var dropchance: float = 0.05
signal is_killed

func _ready():
	$HitBox/CollisionShape2D.shape.radius = attack_range

func _on_area_entered(area):
	pass

func death():
	is_killed.emit()
	queue_free()


func _on_area_2d_body_entered(body):
	if body.name == "Player":
		death()
