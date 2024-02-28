extends TextureRect

var mouse_is_over = false
signal button_pressed


func _on_mouse_entered():
	mouse_is_over = true
	pass # Replace with function body.


func _on_mouse_exited():
	mouse_is_over = false
	pass # Replace with function body.

func _input(event):
	
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.is_released() and mouse_is_over :
			button_pressed.emit()
