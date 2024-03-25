extends State

func enter():
	pass
	
func exit():
	pass
	
func update():
	if $"../../AnimatedSprite2D".has_aniamtion("move"):
		$"../../AnimatedSprite2D".play("move")
	var direction = enemy.global_position - player.global_position
	if (direction.x > 0):
		$"../../AnimatedSprite2D".flip_h = true
	else:
		$"../../AnimatedSprite2D".flip_h = false
	enemy.move(-direction.normalized()) 
