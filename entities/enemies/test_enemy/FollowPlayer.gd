extends State

func enter():
	pass#print("entered: ", name)
	
func exit():
	pass#print("exited: ", name)
	
func update():
	$"../../AnimatedSprite2D".play("move")
	var direction = enemy.global_position - player.global_position
	if (direction.x > 0):
		$"../../AnimatedSprite2D".flip_h = true
	else:
		$"../../AnimatedSprite2D".flip_h = false
	enemy.velocity = -direction.normalized() * enemy.movement_speed
	enemy.move_and_slide()
	
