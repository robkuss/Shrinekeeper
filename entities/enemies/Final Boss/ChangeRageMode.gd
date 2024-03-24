extends State

func enter():
	get_parent().rage_mode = true
	enemy.movement_speed *= 1.5
	var emitter : ProjectileEmiter = enemy.find_child("ProjectileEmiter")
	(emitter as ProjectileEmiter).modify_configs("ice",1,1.5,0,1,2)
	(emitter as ProjectileEmiter).modify_configs("fire",1,1.5,0,1,2)
	(emitter as ProjectileEmiter).modify_configs("poison",1,1.5,0,1,2)
	(emitter as ProjectileEmiter).modify_configs("wind",1,1.5,0,1,2)
	(emitter as ProjectileEmiter).modify_configs("nature",1,1.5,0,1,2)
	(emitter as ProjectileEmiter).modify_configs("electro",1,1.5,0,1,2)
	(emitter as ProjectileEmiter).modify_configs("neutral",1,1.5,0,1,1)
	
	pass
	
func update():
	#called every frame
	pass
	
func exit():
	#called when State is exited
	pass

