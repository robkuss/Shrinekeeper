extends InRunItem
class_name ChainLighningRune
@export var base_damge: float = 25
@export var lightning_chance: float = 0.2
@export var lightning_projectile: projectile_config
var enemies : Array[Node]
var dungeon: Dungeon

func _on_equip(pl: Player):
	super._on_equip(pl)
	dungeon = player.get_tree().root.get_node("Main/Dungeon")
	dungeon.room_changed.connect(get_enemies)
	
func _on_unequip():
	dungeon.room_changed.disconnect(get_enemies)
	super._on_unequip()

func get_enemies():
	enemies = dungeon.get_tree().get_nodes_in_group("Enemy")
	for enemy in enemies:
		print(enemy.name)
		enemy.damage_taken.connect(lightning_effect)
		
func lightning_effect(damage: float, enemy: Enemy,source):
	print("test1")
	if !(source is BaseWeapon):
		return
	print("test2")
	if enemy != null && randf() < lightning_chance:
		var emitter: ProjectileEmiter = load("res://entities/enemies/test_enemy_ranged/ProjectileEmiter.tscn").instantiate()
		enemy.add_child(emitter)
		emitter.global_position = enemy.global_position
		emitter.test_projectiles[lightning_projectile.name] = lightning_projectile
		var next_enemy = get_closest_enemy(enemy)
		if next_enemy:
			var direction = (next_enemy.position - enemy.position).normalized()
			var projectiles
			projectiles = emitter.shoot_projectile(lightning_projectile.name, direction)
			if projectiles:
				for projectile in projectiles:
					projectile.set_damage(base_damge * player.get_stat(ItemHandler.StatType.MAGIC))
		emitter.queue_free()
	

func get_closest_enemy(enemy: Enemy) -> Enemy:
	var closest_dist: float = 100000000
	var closes_enemy: Enemy = null
	for other_enemy in enemies:
		if other_enemy != null && enemy != null && other_enemy != enemy:
			var dist: float  = (enemy.position - other_enemy.position).length()
			if dist < closest_dist:
				closest_dist = dist
				closes_enemy = other_enemy	
	return closes_enemy
