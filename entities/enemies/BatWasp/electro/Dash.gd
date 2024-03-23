extends State
@export var dash_mult: float = 5
var dir : Vector2
func enter():
	get_parent().dash_over = false
	dir = (player.position - enemy.position).normalized()
	dir = dir.rotated(deg_to_rad(90))
	if randf() > 0.5:
		dir *= -1
	await get_tree().create_timer(0.1).timeout
	get_parent().dash_over = true
	pass
	
func update():

	enemy.move(dir,enemy.movement_speed * dash_mult)
	
func exit():
	#called when State is exited
	pass

