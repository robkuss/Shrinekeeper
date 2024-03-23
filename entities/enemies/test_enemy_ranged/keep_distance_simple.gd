extends State
@onready var sprite : AnimatedSprite2D = $"../../AnimatedSprite2D"
func enter():
	sprite.play("move")
	pass
	
func update():
	var dir = (player.position - enemy.position).normalized()
	enemy.move(-dir)
	
func exit():
	#called when State is exited
	pass

