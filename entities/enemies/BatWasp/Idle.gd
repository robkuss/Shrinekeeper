extends State
var mult : float
func enter():
	if randf() > 0.5:
		mult = -1
	else:
		mult = -1
	pass
	
func exit():
	pass
	
func update():
	var dir = (player.position - enemy.position).normalized()
	dir = dir.rotated(deg_to_rad(90))
	dir = mult * dir
	
	enemy.velocity = -dir * enemy.movement_speed
	enemy.move_and_slide()
