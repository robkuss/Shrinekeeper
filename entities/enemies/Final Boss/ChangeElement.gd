extends State

var audio_player: AudioStreamPlayer2D

func enter():
	audio_player = get_parent().get_parent().get_node("AudioStreamPlayer2D")
	var current_element = get_parent().get_element()
	get_parent().current_attack_count = 0
	print("Entered: ChangeElement")
	# If neutral, add random element
	if current_element == null:
		var random_element = Elements.get_all_possible_elements().pick_random()
		%ElementHandler.add_element(random_element)
		audio_player.stream = load("res://sounds/effects/" + Elements.get_element_string(random_element).to_lower() + "_cast.wav")
		%AnimatedSprite2D.play("transition_" + Elements.get_element_string(random_element).to_lower() + ("_enraged" if get_parent().rage_mode  else ""))
	# else return to neutral
	else:
		%ElementHandler.remove_element(current_element)
		audio_player.stream = load("res://sounds/effects/" + Elements.get_element_string(current_element).to_lower() + "_cast.wav")
		%AnimatedSprite2D.play_backwards("transition_" + Elements.get_element_string(current_element).to_lower() + ("_enraged" if get_parent().rage_mode  else ""))
	# indicate change once transition finished
	%AnimatedSprite2D.animation_finished.connect(func(): get_parent().element_changed = true)

func update():
	#called every frame
	pass

func exit():
	#called when State is exited
	pass
