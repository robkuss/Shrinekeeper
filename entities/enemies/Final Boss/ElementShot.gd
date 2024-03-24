extends State

@onready var timer = $ShotTimer
@onready var emiter : ProjectileEmiter = $"../../ProjectileEmiter" as ProjectileEmiter
@onready var element_handler : ElementHandler = %ElementHandler as ElementHandler
@export var burst : int = 3
@export var max_attacks = 6
@export var min_attacks = 3
@export var electro_attacks = 1
var shot_counter : int = 0
var num_attacks : int
var player_direction : Vector2
var element_shot_patterns : Array[Callable] = [electro_pattern, ice_pattern, fire_pattern, nature_pattern, wind_pattern, poison_pattern]
var element_setup : Array[Callable] = [setup_electro, setup_ice, setup_fire, setup_nature, setup_wind, setup_poison]
var projectiles
var can_attack : bool
var projectile_count : int = 0
var element
var audio_player: AudioStreamPlayer2D

func enter():
	audio_player = get_parent().get_parent().get_node("AudioStreamPlayer2D")
	can_attack = true
	print("Entered: ElementShot")
	element = element_handler.get_elements_values().front()
	print("Have Element:", element)
	if element == 0:
		num_attacks = electro_attacks
	else:
		num_attacks = randi_range(min_attacks, max_attacks)
	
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
	projectile_count = 0
	
	player_direction = (player.position - enemy.position).normalized()
	#projectiles = emiter.shoot_projectile("wind", player_direction, enemy)
	#element_shot_patterns[element].call()
	element_shot_patterns[element].call()
	
	if projectiles != null:
		num_attacks -= 1
		setup_projectile(projectiles, element)
	get_parent().attack_is_ready = num_attacks > 0
	
func exit():
	get_parent().current_attack_count += 1
	get_parent().attack_timer.start(get_parent().time_till_attack)
	
func setup_projectile(projectiles, element):
	audio_player.stream = load("res://sounds/effects/" + Elements.get_element_string(element).to_lower() + "_cast.wav")
	for projectile in projectiles: 
		audio_player.play()
		print(element_handler.get_elements_string().front())
		projectile.element_handler = element_handler
		print(projectile.element_handler.get_elements_string().front())
		#element_setup[element].call(projectile)
		element_setup[element].call(projectile)
		
func fire_pattern():
	projectiles = emiter.shoot_projectile("fire", Vector2.DOWN, enemy)

func setup_fire(projectile):
	projectile.player = player

func wind_pattern():
	projectiles = emiter.shoot_projectile("wind", player_direction, enemy)
	
func setup_wind(projectile):
	pass
	
func ice_pattern():
	projectiles = emiter.shoot_projectile("ice", Vector2.UP, enemy)
	
func setup_ice(projectile):
	pass
	
func poison_pattern():
	projectiles = emiter.shoot_projectile("poison", player_direction, enemy)
	
func setup_poison(projectile):
	pass
	
func nature_pattern():
	projectiles = emiter.shoot_projectile("nature", player_direction, enemy)
	
func setup_nature(projectile):
	projectile.emiter = emiter.duplicate()
	pass
	
func electro_pattern():
	projectiles = emiter.shoot_projectile("electro", Vector2.UP, enemy)
	
func setup_electro(projectile):
	projectile.player = player
	projectile.order_time = 0.75 * projectile_count
	projectile_count += 1
	
func standard_pattern():
	var element = element_handler.get_elements_string().front()
	projectiles = emiter.shoot_projectile(element.to_lower(), player_direction, enemy)
		
func _on_timeout():
	num_attacks -= 1
	get_parent().attack_is_ready = num_attacks > 0

