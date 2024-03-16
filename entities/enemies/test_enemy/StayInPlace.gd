extends State

func enter():
	pass#print("entered: ", name)
	
func exit():
	pass#print("exited: ", name)
	
func update():
	$"../../AnimatedSprite2D".play("idle")
