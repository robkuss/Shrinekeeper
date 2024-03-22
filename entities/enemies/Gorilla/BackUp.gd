extends State
@export var back_up_speed_mult = 2

func enter():
	if !get_parent().backup_is_finished:
		enemy.movement_speed *= back_up_speed_mult
		$"../../AnimatedSprite2D".speed_scale = back_up_speed_mult
	pass#print("entered: ", name)
	
func exit():
	
	if !get_parent().backup_is_finished:
		$"../../AnimatedSprite2D".speed_scale = 1
		enemy.movement_speed /= back_up_speed_mult
		get_parent().backup_is_finished = true
	pass#print("exited: ", name)
	
func update():
	$"../../AnimatedSprite2D".play("idle")
	var direction = enemy.global_position - player.global_position
	if (direction.x > 0):
		$"../../AnimatedSprite2D".flip_h = true
	else:
		$"../../AnimatedSprite2D".flip_h = false
	enemy.move(direction.normalized()) 
