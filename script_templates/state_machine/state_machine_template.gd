extends StateMachine

func setup():
	current_state = State.new()# Needs a starting State
	state_to_state_table = {
#	$StateNameA : {
#		"function_nameA" : $StateNameX
#	},
#	$StateNameB : {
#		"function_nameB" : $StateNameY
#	}
#	Every State which is placed under a StateMachine needs to be listed in the above format.
#	The Brackets can be empty
}

# All functions need to return a boolean
# func function_nameA() -> bool:
#	pass
