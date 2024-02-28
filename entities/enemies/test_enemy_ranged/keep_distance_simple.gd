extends State

func enter():
	#called when State is entered
	pass
	
func update():
	var dir = (player.position - enemy.position).normalized()
	enemy.velocity = -dir * enemy.movement_speed
	enemy.move_and_slide()
	
func exit():
	#called when State is exited
	pass

