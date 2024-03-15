extends Control
class_name MaterialHandler
var amount: int
var menu_is_open = false
func add_material(add_amount: int):
	amount += add_amount
	show_amount()
	$Display/Timer.start()
	
func sub_material(sub_amount: int):
	amount -= sub_amount
	
func show_amount():
	$Display/Amount.text = str(amount)
	$Display/AnimationPlayer.play("show")
	pass
	
func unshow_amount():
	$Display/AnimationPlayer.play_backwards("show")
		
func _on_timer_timeout():
	if !menu_is_open:
		unshow_amount()

func _input(event):
	if event.is_action_pressed("openInventory"):
		if menu_is_open:
			unshow_amount()
		else:
			show_amount()
		menu_is_open = !menu_is_open
