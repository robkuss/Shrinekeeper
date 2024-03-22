extends State
@export var run_speed_mult: float = 5
func enter():
	$"../../AnimatedSprite2D".speed_scale = run_speed_mult
	enemy.movement_speed *= run_speed_mult
	pass#print("entered: ", name)
	
func exit():
	$"../../AnimatedSprite2D".speed_scale = 1
	enemy.movement_speed /= run_speed_mult
	pass#print("exited: ", name)
	
func update():
	$"../../AnimatedSprite2D".play("idle")
	var direction = enemy.global_position - player.global_position
	if (direction.x > 0):
		$"../../AnimatedSprite2D".flip_h = true
	else:
		$"../../AnimatedSprite2D".flip_h = false
	enemy.move(-direction.normalized()) 
