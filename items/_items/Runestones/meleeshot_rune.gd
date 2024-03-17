extends InRunItem
class_name MeleeshotRune
@export var projectile: projectile_config
#hier multishot code
func _on_equip(pl: Player):
	super._on_equip(pl)
	var weapon_handler = player.find_child("WeaponHandler")
	for weapon_scene in weapon_handler.get_children():
		if(weapon_scene is MeleeWeapon):
			weapon_scene.on_attack.connect(_on_attack)

func _on_unequip():
	super._on_unequip()
	var weapon_handler = player.find_child("WeaponHandler")
	for weapon_scene in weapon_handler.get_children():
		if(weapon_scene is MeleeWeapon):
			weapon_scene.on_attack.disconnect(_on_attack)

func _on_attack():
	var emitter: ProjectileEmiter = player.find_child("ProjectileEmiter")
	emitter.spawn_singular(projectile, (player.get_viewport().get_mouse_position() - player.position).normalized())
	
