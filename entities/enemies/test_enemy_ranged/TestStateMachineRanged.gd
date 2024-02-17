extends  StateMachine

#@export var enemy: CharacterBody2D
#var player: Node2D#CharacterBody2D


# Called when the node enters the scene tree for the first time.

func setup():
	#player = get_tree().get_first_node_in_group("Player")
	current_state = $BasicMovement
	state_to_state_table = {
	$BasicMovement : {
		"is_in_sight" : $FollowPlayer
	},
	$FollowPlayer : {
		"is_far_away" : $BasicMovement,
		"is_in_attack_range" : $Attack
	},
	$Attack : {
		"is_far_away" : $BasicMovement,
		"is_in_sight" : $FollowPlayer
	}
}

func is_in_sight() -> bool:
	var direction = player.global_position - enemy.global_position
	if direction.length() < enemy.follow_distance && direction.length() > enemy.attack_range:
		return true
	return false
	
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
