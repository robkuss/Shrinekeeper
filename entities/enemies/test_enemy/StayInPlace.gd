extends State

func enter():
	pass
	
func exit():
	pass
	
func update():
	if $"../../AnimatedSprite2D".has_animation("idle"):
		$"../../AnimatedSprite2D".play("idle")
