extends State

@onready var timer = $ShotTimer
@onready var emiter : ProjectileEmiter = $"../../ProjectileEmiter" as ProjectileEmiter
@onready var element_handler : ElementHandler = %ElementHandler as ElementHandler
@export var burst : int = 3
@export var max_attacks = 6
var shot_counter : int = 0
var num_attacks : int
var player_direction : Vector2
var element_shot_patterns : Array[Callable] = [electro_pattern, ice_pattern, fire_pattern, nature_pattern, wind_pattern, poison_pattern]
var projectiles

func enter():
	print("Entered: ElementShot")
	num_attacks = randi_range(3, max_attacks)
	
func update():
#	if timer.is_stopped():
#		player_direction = (player.position - enemy.position).normalized()
#		projectiles = emiter.shoot_projectile("wind", player_direction, enemy)
#		if projectiles != null:
#			shot_counter += 1
#			if shot_counter >= burst:
#				timer.start(0.5)
#				shot_counter = 0
#			setup_projectile(projectiles)
	var element = element_handler.get_elements_values().front()
	player_direction = (player.position - enemy.position).normalized()
	#projectiles = emiter.shoot_projectile("wind", player_direction, enemy)
	element_shot_patterns[element].call()
	
	if projectiles != null:
		num_attacks -= 1
		setup_projectile(projectiles)
	get_parent().attack_is_ready = num_attacks >= 0
	
func exit():
	get_parent().current_attack_count += 1
	get_parent().attack_timer.start(get_parent().time_till_attack)
	
func setup_projectile(projectiles):
	for projectile in projectiles: 
		projectile.element_handler = element_handler.duplicate()
		
		
func fire_pattern():
	projectiles = emiter.shoot_projectile("fire", player_direction, enemy)
		
func wind_pattern():
	projectiles = emiter.shoot_projectile("wind", player_direction, enemy)
	
func ice_pattern():
	projectiles = emiter.shoot_projectile("ice", player_direction, enemy)
	
func poison_pattern():
	projectiles = emiter.shoot_projectile("poison", player_direction, enemy)
	
func nature_pattern():
	projectiles = emiter.shoot_projectile("nature", player_direction, enemy)
	
func electro_pattern():
	projectiles = emiter.shoot_projectile("electro", player_direction, enemy)
	
func standard_pattern():
	var element = element_handler.get_elements_string().front()
	projectiles = emiter.shoot_projectile(element.to_lower(), player_direction, enemy)
		
func _on_timeout():
	num_attacks -= 1
	get_parent().attack_is_ready = num_attacks >= 0

