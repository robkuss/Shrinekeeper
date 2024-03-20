extends Node2D
class_name WeaponQuickMenu

@onready var weapon_handler: WeaponHandler = get_parent().find_child("WeaponHandler")
var weapon1 : TextureRect
var weapon2 : TextureRect
var swapped: bool = false
# Called when the node enters the scene tree for the first time.
func load_images():
	weapon1 = $CanvasLayer/Control/FirstWeaponBG/MarginContainer/FirstWeapon
	weapon2 = $CanvasLayer/Control/SecondWeaponBG/MarginContainer/SecondWeapon
	weapon1.texture = weapon_handler.weapons[0].get_current_sprite()
	weapon2.texture = weapon_handler.weapons[1].get_current_sprite()
	
	if weapon_handler.active_weapon == weapon_handler.weapons[1] && !swapped:
		swap_weapon()
	if weapon_handler.active_weapon == weapon_handler.weapons[0] && swapped:
		swap_weapon()

func swap_weapon():
	print(swapped)
	if !swapped:
		$AnimationPlayer.play("swap")
	else:
		$AnimationPlayer.play_backwards("swap")
	swapped = !swapped
