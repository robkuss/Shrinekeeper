extends  StateMachine

#@export var enemy: CharacterBody2D
#var player: Node2D#CharacterBody2D


# Called when the node enters the scene tree for the first time.

func setup():
	#player = get_tree().get_first_node_in_group("Player")
	current_state = $Range_Attack
	state_to_state_table = {
	$Keep_Distance : {
		"is_far_away" : $Range_Attack
	},
	$Range_Attack : {
		"is_close" : $Keep_Distance
	}
}

func is_close() -> bool:
	var direction = player.global_position - enemy.global_position
	if direction.length() < enemy.min_distance:
		return true
	return false
	
func is_far_away() -> bool:
	var direction = player.global_position - enemy.global_position
	if direction.length() > enemy.min_distance:
		return true
	return false
	
func get_range():
	return (player.global_position - enemy.global_position).length()
