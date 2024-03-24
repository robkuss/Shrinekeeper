extends State

@onready var timer = $BurstCoolDown
@onready var emiter : ProjectileEmiter = $"../../ProjectileEmiter" as ProjectileEmiter
@onready var element_handler : ElementHandler = %ElementHandler
@export var burst : int = 3
@export var max_attacks = 6
var shot_counter : int = 0
var num_attacks : int
var player_direction : Vector2
var projectiles
var neutral_projectile_script : GDScript = load("res://entities/enemies/Final Boss/projectiles/fb_neutral_projectile.gd")
var audio_player: AudioStreamPlayer2D

func _ready():
	timer.timeout.connect(_on_timeout)

func enter():
	audio_player = get_parent().get_parent().get_node("AudioStreamPlayer2D")
	audio_player.stream = load("res://sounds/effects/neutral_cast.wav")
	num_attacks = randi_range(3, max_attacks)
	print("About to fire")
	
func update():
	if timer.is_stopped():
		player_direction = (player.position - enemy.position).normalized()
		projectiles = emiter.shoot_projectile("neutral", player_direction, enemy)
		
		if projectiles != null:
			shot_counter += 1
			if shot_counter >= burst:
				timer.start(0.5)
				shot_counter = 0
			setup_projectile(projectiles)
	
func exit():
	#called when State is exited
	get_parent().current_attack_count += 1
	get_parent().attack_timer.start(get_parent().time_till_attack)
	
func setup_projectile(projectiles):
	for projectile in projectiles: 
		audio_player.play()
		projectile.element_handler = element_handler.duplicate()
		
func _on_timeout():
	num_attacks -= 1
	get_parent().attack_is_ready = num_attacks >= 0

