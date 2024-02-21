extends CharacterBody2D

class_name Enemy

@export var health: float = 100.0
@export var movement_speed: float = 10.0
@export var attack_power: float = 10.0
@export var attack_speed: float = 1.0
@export var attack_range: float = 200.0
@export var dropchance: float = 0.05
var in_weapon_range: bool = false

signal is_killed

func _ready():
	$HitBox/CollisionShape2D.shape.radius = attack_range


func _on_area_entered(area):
	pass


func death():
	is_killed.emit()
	queue_free()


func _on_weapon_hit():
	print("Received hit signal")
	if in_weapon_range:
		death()


func _on_area_2d_body_entered(body):
	if body.is_in_group("Player"):
		in_weapon_range = true


func _on_area_2d_body_exited(body):
	if body.is_in_group("Player"):
		in_weapon_range = false
