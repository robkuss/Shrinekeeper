extends State

func enter():
	#called when State is entered
	pass
	
func update():
	var dir = (player.position - enemy.position).normalized()
	enemy.move(-dir)
	
func exit():
	#called when State is exited
	pass

