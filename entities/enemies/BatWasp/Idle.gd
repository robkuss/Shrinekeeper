extends State
var mult : float
func enter():
	if randf() > 0.5:
		mult = -1
	else:
		mult = 1
	pass
	if $"../../AnimatedSprite2D".has_aniamtion("idle"):
		$"../../AnimatedSprite2D".play("idle")
func exit():
	pass
	
func update():
	var dir = (player.position - enemy.position).normalized()
	dir = dir.rotated(deg_to_rad(90))
	dir = mult * dir
	if (player.position - enemy.position).length() > enemy.min_distance:
		dir -= (player.position - enemy.position).normalized()/2
	enemy.move(-dir.normalized())
