extends StateMachine
@export var idle_time: float = 1.5
var has_just_shot : bool = false
var idle_timer: Timer
var _idle_time_over: bool = true
var dash_over : bool = true

func _ready():
	super._ready()
	idle_timer = Timer.new()
	idle_timer.wait_time = idle_time
	idle_timer.timeout.connect(timer_over)
	add_child(idle_timer)
	pass
	
	
func setup():
	#player = get_tree().get_first_node_in_group("Player")
	current_state = $Range_Attack
	state_to_state_table = {
	$Keep_Distance : {
		"is_far_away" : $Range_Attack
	},
	$Range_Attack : {
		"is_close" : $Keep_Distance,
		"just_shot" : $Dash
	},
	$Idle : {
		"is_close" : $Keep_Distance,
		"idle_time_over" : $Range_Attack
	},
	$Dash : {
		"dash_is_over" : $Idle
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
	
func just_shot() -> bool:
	return has_just_shot
	
func idle_time_over() -> bool:
	return _idle_time_over
	
func get_range():
	return (player.global_position - enemy.global_position).length()
 
func timer_over():
	has_just_shot = false
	_idle_time_over = true

func dash_is_over() -> bool:
	return dash_over
	
func _on_projectile_emiter_shoot():
	idle_timer.start()
	_idle_time_over = false
	has_just_shot = true
	
