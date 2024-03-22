extends State

@onready var emiter : ProjectileEmiter = $"../../ProjectileEmiter"
func enter():
	pass
	
func update():
	if !enemy.is_stunned:
		var dir = (player.position - enemy.position).normalized()
		emiter.shoot_projectile(emiter.projectile, dir)
		get_parent().start_timer()
	
func exit():
	pass
