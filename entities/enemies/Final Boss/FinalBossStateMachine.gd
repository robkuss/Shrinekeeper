extends StateMachine
var attack_is_ready: bool = false
var element_changed: bool = false
var rage_mode: bool = false
var just_spawned = false
@export var change_attack_count: int = 2
@export var spawn_timer : float = 15
@export var low_health_value: float = 0.33
@export var time_till_attack: int = 2
var max_health: float
var current_attack_count: int = 0
var timer: Timer
var attack_timer : Timer
var can_spawn = false

	
	
func setup():
	max_health = enemy.health
	timer = Timer.new()
	timer.autostart = true
	timer.one_shot = true
	timer.wait_time = spawn_timer
	timer.timeout.connect(timer_out)
	
	attack_timer = Timer.new()
	attack_timer.autostart = false
	attack_timer.one_shot = true
	attack_timer.wait_time = spawn_timer
	attack_timer.timeout.connect(attack_timer_out)
	
	add_child(timer)
	add_child(attack_timer)
	attack_timer.start(2)
	
	current_state = $Roaming
	state_to_state_table = {
		$Roaming: {
			"burst_attack_ready" : $BurstShot,
			"element_attack_ready" : $ElementShot,
			"attack_count_reached" : $ChangeElement,
			"spawn_is_ready" : $SpawnEnemy,
			"enemy_is_low" : $ChangeRageMode	
		},
		$BurstShot : {
			"attack_is_not_ready" : $Roaming,
			"enemy_is_low" : $ChangeRageMode
		},
		$ElementShot : {
			"attack_is_not_ready" : $Roaming,
			"enemy_is_low" : $ChangeRageMode
		},
		$ChangeElement : {
			"element_got_changed" : $Roaming
		},
		$SpawnEnemy : {
			"enemy_got_spawned" : $Roaming
		},
		$ChangeRageMode : {
			"is_in_rage_mode" : $Roaming
			
		}
		
	}
		

func burst_attack_ready() -> bool:
	return attack_is_ready && get_element() == null

func element_attack_ready() -> bool:
	return attack_is_ready && get_element() != null
	
func attack_is_not_ready() -> bool:
	return !attack_is_ready
	
func attack_count_reached() -> bool:
	return current_attack_count >= change_attack_count 
	
func element_got_changed() -> bool:
	return element_changed
	
func enemy_got_spawned() -> bool:
	return just_spawned
	
func spawn_is_ready() -> bool:
	return can_spawn
	
func is_in_rage_mode() -> bool:
	return rage_mode
	
func get_element():
	return %ElementHandler.get_elements_values().front()
	
func enemy_is_low() -> bool:
	return enemy.health <= max_health * low_health_value && !rage_mode
func timer_out():
	can_spawn = true
func attack_timer_out():
	attack_is_ready = true
