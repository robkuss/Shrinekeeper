extends Node2D
signal is_killed
@export var weapon1 : Weapon
@export var weapon2 : Weapon
@onready var player:Player = get_tree().get_first_node_in_group("Player")
@onready var weapon_handler : WeaponHandler = player.find_child("WeaponHandler")

func _on_area_2d_body_entered(body):
	weapon_handler.add_weapon(weapon1)
	weapon_handler.add_weapon(weapon2)
	weapon_handler._set_weapon_as_active(weapon1)
	is_killed.emit()
	queue_free()
