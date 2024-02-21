extends Control
@export var basic_color = Color(1,1,1,1)
@export var hover_color = Color(0.8,0.8,0.8,1)
var mouse_is_over = false
signal option_pressed

func _on_mouse_entered():
	mouse_is_over = true
	$Background.modulate = hover_color


func _on_mouse_exited():
	mouse_is_over = false
	$Background.modulate = basic_color


func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.is_released() and mouse_is_over:
			option_pressed.emit()
