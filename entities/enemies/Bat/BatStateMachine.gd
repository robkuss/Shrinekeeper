extends  StateMachine
@onready var attack_time = 1 / enemy.attack_speed
var attack_timer : Timer
var attack_is_ready: bool = true
var backup_is_finished : bool = true
var just_got_hit: bool = false

func _ready():
	super._ready()
	enemy.damage_taken.connect(hit)
	attack_timer = Timer.new()
	attack_timer.one_shot = true
	attack_timer.wait_time = attack_time
	attack_timer.timeout.connect(timer_over)
	add_child(attack_timer)
func setup():
	#player = get_tree().get_first_node_in_group("Player")
	current_state = $Strafe
	state_to_state_table = {
	$KeepDistance : {
		"is_far_away" : $Strafe,
		"atk_ready_50" : $RangeAttack,
		"atk_ready" : $RunToPlayer
	},
	$Strafe : {
		"is_close" : $KeepDistance,
		"atk_ready_50" : $RangeAttack,
		"atk_ready" : $RunToPlayer
	},
	$RangeAttack : {
		"atk_not_ready" : $Strafe
	},
	$RunToPlayer : {
		"in_atk_range" : $MeleeAttack,
		"got_hit" : $KeepDistance
	},
	$MeleeAttack : {
		"atk_not_ready" : $KeepDistance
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
	
func atk_ready() -> bool:
	just_got_hit = false
	return attack_is_ready
	
func atk_not_ready() -> bool:
	return !attack_is_ready

func atk_ready_50() -> bool:
	return attack_is_ready && randf() > 0.5
	
func in_atk_range() -> bool:
	return get_range() <= enemy.attack_range
	
	
func got_hit() -> bool:
	return just_got_hit
	
	
func get_range():
	return (player.global_position - enemy.global_position).length()
	

func start_timer():
	attack_is_ready = false
	attack_timer.start()
		
func timer_over():
	attack_is_ready = true

func hit(dmg: float, enemy: Enemy, source):
	just_got_hit = true
	start_timer()
	
