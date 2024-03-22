extends StateMachine
var attack_is_ready: bool = true
var element_changed: bool = false
var rage_mode: bool = false
@export var change_attack_count: int = 3
@export var spawn_timer : float = 5
@export var low_health_value: float = 0.33
var max_health: float
var current_attack_count: int = 0
var timer: Timer
var can_spawn = false

	
	
func setup():
	max_health = enemy.health
	timer = Timer.new()
	timer.autostart = true
	timer.one_shot = true
	timer.wait_time = spawn_timer
	timer.timeout.connect(timer_out)
	
	add_child(timer)
	
	current_state = $Roaming
	state_to_state_table = {
		$Roaming: {
			"burst_attack_is_ready" : $BurstShot,
			"element_attack_ready" : $ElementShot,
			"attack_count_reached" : $ChangeElement,
			"spawn_is_ready" : $SpawnEnemy,
			"enemy_is_low" : $ChangeRageMode	
		},
		$BurstShot : {
			"attack_is_not_ready" : $Roaming
		},
		$ElementShot : {
			"attack_is_not_ready" : $Roaming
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
	return timer.is_stopped()
	
func spawn_is_ready() -> bool:
	return can_spawn
	
func is_in_rage_mode() -> bool:
	return rage_mode
	
func get_element()-> Elements.ElementType:
	return %ElementHandler.get_elements_values().front()
	
func enemy_is_low() -> bool:
	return enemy.health <= max_health * low_health_value 
func timer_out():
	can_spawn = true
