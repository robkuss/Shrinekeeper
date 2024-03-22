extends State

func enter():
	var current_element = get_parent().get_element()
	# If neutral, add random element
	if current_element == null:
		var random_element = Elements.get_all_possible_elements().pick_random()
		%ElementHandler.add_element(random_element)
	# else return to neutral
	else:
		%ElementHandler.remove_element(current_element)
	# indicate change
	get_parent().element_changed = true

func update():
	#called every frame
	pass
	
func exit():
	#called when State is exited
	pass
