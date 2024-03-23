extends StateMachine
var attack_is_ready :bool = true
var timer : Timer
@onready var cooldown = 1/enemy.attack_speed
func setup():
	timer = Timer.new()
	timer.autostart = false
	timer.one_shot = true
	timer.wait_time = cooldown
	timer.timeout.connect(timer_over)
	add_child(timer)
	current_state = $StayInPlace
	state_to_state_table = {
		$StayInPlace : {
			"is_attackable" : $Attack
		},
		$Attack : {
			"attack_is_not_ready" : $StayInPlace,
		}
	}
	
func is_far_away() -> bool:
	var direction = player.global_position - enemy.global_position
	if direction.length() > enemy.follow_distance:
		return true
	return false
	
func is_attackable() -> bool:
	return   attack_is_ready && get_range() <= enemy.attack_range
	
func attack_is_not_ready() -> bool:
	return !attack_is_ready
	
func get_range():
	return (player.global_position - enemy.global_position).length()

func timer_over():
	attack_is_ready = true

func start_timer():
	attack_is_ready = false
	timer.start()
