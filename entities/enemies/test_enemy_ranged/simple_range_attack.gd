extends State

@onready var emiter : ProjectileEmiter = $"../../ProjectileEmiter"
func enter():
	pass
	
func update():
	var dir = (player.position - enemy.position).normalized()
	emiter.shoot_projectile(emiter.projectile, dir)
	
func exit():
	pass
