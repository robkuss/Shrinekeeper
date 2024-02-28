extends State

@onready var emiter : ProjectileEmiter = $"../../ProjectileEmiter"
func enter():
	pass
	
func update():
	emiter.shoot_projectile("test_projectile")
	
func exit():
	pass
