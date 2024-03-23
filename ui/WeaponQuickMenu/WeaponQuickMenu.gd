extends Node2D
class_name WeaponQuickMenu

@onready var weapon_handler: WeaponHandler = get_parent().find_child("WeaponHandler")
var weapon1 : TextureRect
var weapon2 : TextureRect
var swapped: bool = false


func load_images():
	weapon1 = $CanvasLayer/Control/FirstWeaponBG/MarginContainer/FirstWeapon
	weapon2 = $CanvasLayer/Control/SecondWeaponBG/MarginContainer/SecondWeapon
	weapon1.texture = weapon_handler.weapons[0].get_icon()
	weapon2.texture = weapon_handler.weapons[1].get_icon()
	weapon_handler.weapons[0].element_changed.connect(load_images)
	weapon_handler.weapons[1].element_changed.connect(load_images)
	
	
	if weapon_handler.active_weapon == weapon_handler.weapons[1] && !swapped:
		swap_weapon()
	if weapon_handler.active_weapon == weapon_handler.weapons[0] && swapped:
		swap_weapon()

func swap_weapon():
	var ui_audio_player = get_parent().get_parent().get_node("UIAudioPlayer")
	ui_audio_player.stream = load("res://sounds/ui/small_button.wav")
	ui_audio_player.play()
	
	if !swapped:
		$AnimationPlayer.play("swap")
	else:
		$AnimationPlayer.play_backwards("swap")
	swapped = !swapped
