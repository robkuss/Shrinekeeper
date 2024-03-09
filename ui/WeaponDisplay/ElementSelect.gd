extends Control
class_name ElementSelect

############################## DECLARATIONS ##############################
var _element: Elements.ElementType
var _amount: int
var _el_name: String
var is_selected: bool = false
var is_hovered: bool = false

# Signals
signal selected
signal unselected

func set_element(element: Elements.ElementType):
	_element = element
	match element:
		Elements.ElementType.ELECTRO:
			$Container/AnimatedSprite2D.play("electro")
		Elements.ElementType.ICE:
			$Container/AnimatedSprite2D.play("ice")
		Elements.ElementType.WIND:
			$Container/AnimatedSprite2D.play("wind")
		Elements.ElementType.FIRE:
			$Container/AnimatedSprite2D.play("fire")
		Elements.ElementType.POISON:
			$Container/AnimatedSprite2D.play("poison")
		Elements.ElementType.NATURE:
			$Container/AnimatedSprite2D.play("nature")
		_:
			$Container/AnimatedSprite2D.play("default")
			
func get_element() -> Elements.ElementType:
	return _element
	
func set_amount(amount: int):
	_amount = amount
	$Container/AmountLabel.text = str(amount)

func get_amount() -> int:
	return _amount
	
func set_el_name(el_name: String):
	_el_name = el_name
	$Container/NameLabel.text = el_name
		
func focus():
	$FocusBackground.show()
	is_selected = true
	

func unfocus():
	$FocusBackground.hide()
	is_selected = false
	



func _on_mouse_entered():
	$HoverBackground.show()
	is_hovered = true


func _on_mouse_exited():
	$HoverBackground.hide()
	is_hovered = false

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if  is_hovered and event.is_released() :
			if !is_selected:
				selected.emit()
				focus()
			else:
				unfocus()
				unselected.emit()
