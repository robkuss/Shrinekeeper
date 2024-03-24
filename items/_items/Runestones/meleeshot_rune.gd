extends InRunItem
class_name MeleeshotRune
@export var projectile: projectile_config
@export var base_damage = 10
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
	emitter.test_projectiles[projectile.name] = projectile
	var direction = (player.get_viewport().get_mouse_position() - player.position).normalized()
	var projectiles
	projectiles = emitter.shoot_projectile(projectile.name, direction)
	if projectiles:
		for projectile in projectiles:
			projectile.set_damage(base_damage * player.get_stat(ItemHandler.StatType.MAGIC))	
	
