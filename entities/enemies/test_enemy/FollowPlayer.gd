extends State

func enter():
	pass#print("entered: ", name)
	
func exit():
	pass#print("exited: ", name)
	
func update():
	$"../../AnimatedSprite2D".play("move")
	var direction = enemy.global_position - player.global_position
	enemy.velocity = -direction.normalized() * enemy.movement_speed
	enemy.move_and_slide()
	
