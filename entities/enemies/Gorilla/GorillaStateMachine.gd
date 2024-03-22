extends StateMachine
@onready var idle_time: float = 1/enemy.attack_speed
var idle_timer: Timer
var _idle_time_over: bool = true
var backup_is_finished : bool = true

func _ready():
	super._ready()
	idle_timer = Timer.new()
	idle_timer.one_shot = true
	idle_timer.wait_time = idle_time
	idle_timer.timeout.connect(timer_over)
	add_child(idle_timer)
	pass

func setup():
	#player = get_tree().get_first_node_in_group("Player")
	current_state = $Strafe
	state_to_state_table = {
	$Strafe : {
		"can_run_to_player" : $RunToPlayer,
		"is_in_run_range" : $BackUp
	},
	$RunToPlayer : {
		"is_out_run_range" : $Strafe,
		"is_in_attack_range" : $GorillaAttack
	},
	$GorillaAttack : {
		"attack_is_not_ready" : $BackUp
	},
	$BackUp: {
		"is_out_run_range" : $Strafe,
		"can_run_to_player": $RunToPlayer
	}
}

func can_run_to_player():
	return is_in_run_range() && attack_is_ready()
	
func is_out_run_range() -> bool:
	if get_range() > enemy.min_distance:
		return true
	return false
	
func is_in_attack_range() -> bool:
	if get_range() < enemy.attack_range:
		return true
	return false
	
func get_range():
	return (player.global_position - enemy.global_position).length()

func is_in_run_range() -> bool:
	if get_range() < enemy.min_distance:
		return true
	return false
	
func attack_is_ready() -> bool:
	return _idle_time_over
	
func attack_is_not_ready() -> bool:
	return !_idle_time_over

func timer_over():
	_idle_time_over = true
	
func start_timer():
	if idle_timer.is_stopped():
		idle_timer.start()
	
func set_idle_time_over(b: bool):
	_idle_time_over = b
