extends CharacterBody2D

class_name Enemy

@export var health: float = 200.0
@export var movement_speed: float = 10.0
@export var attack_power: float = 10.0
@export var attack_speed: float = 1.0
@export var attack_range: float = 200.0
@export var dropchance: float = 0.05
var in_weapon_range: bool = false
@onready var element_handler: ElementHandler = %ElementHandler

signal is_killed

func _ready():
	$HitBox/CollisionShape2D.shape.radius = attack_range


func death():
	is_killed.emit()
	queue_free()


func _on_weapon_hit(properties: Dictionary):
	if in_weapon_range:
		var eff = properties["elements"].calculate_effectiveness(element_handler)
		var damage = properties["damage"] * eff
		print("Damage: ", properties["damage"], " - Factor: ", eff, " - Damage total: ", damage)
		health = max(0, health - damage)
		print("New health: ", health)
		if health == 0:
			death()


func _on_area_2d_area_entered(area):
	if area.is_in_group("WeaponHitbox"):
		in_weapon_range = true


func _on_area_2d_area_exited(area):
	if area.is_in_group("WeaponHitbox"):
		in_weapon_range = false
