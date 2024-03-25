extends State
@onready var emiter: ProjectileEmiter = $"../../ProjectileEmiter"

func enter():
	pass
	
func update():
	if !enemy.is_stunned:
		var dir = (player.position - enemy.position).normalized()
		var projectiles
		projectiles = emiter.shoot_projectile("basic_shot", dir, enemy)
		if projectiles:
			for projectile in projectiles:
				projectile.set_damage(enemy.attack_power/2)
		get_parent().start_timer()
	
func exit():
	get_parent().last_attack_ranged = true
	pass

	
