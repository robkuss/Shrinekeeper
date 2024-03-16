extends StateMachine

func setup():
	current_state = $StayInPlace
	state_to_state_table = {
		$StayInPlace : {
			"is_in_attack_range" : $Attack
		},
		$Attack : {
			"is_far_away" : $StayInPlace,
		}
	}
	
func is_far_away() -> bool:
	var direction = player.global_position - enemy.global_position
	if direction.length() > enemy.follow_distance:
		return true
	return false
	
func is_in_attack_range() -> bool:
	var direction = player.global_position - enemy.global_position
	if direction.length() < enemy.attack_range:
		return true
	return false
	
func get_range():
	return (player.global_position - enemy.global_position).length()
