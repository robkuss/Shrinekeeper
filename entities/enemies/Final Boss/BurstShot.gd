extends State

@onready var timer = $BurstCoolDown
@onready var emiter : ProjectileEmiter = $"../../ProjectileEmiter" as ProjectileEmiter
@onready var element_handler : ElementHandler = %ElementHandler
var shots_fired : bool
var player_direction : Vector2
var projectiles
var neutral_projectile_script : GDScript = load("res://entities/enemies/Final Boss/projectiles/fb_neutral_projectile.gd")
func enter():
	print("About to fire")
	pass
	
func update():
	player_direction = (player.position - enemy.position).normalized()
	projectiles = emiter.shoot_projectile("neutral", player_direction, enemy)
	if projectiles != null:
		setup_projectile(projectiles)
	
func exit():
	#called when State is exited
	pass
	
func setup_projectile(projectiles):
	for projectile in projectiles: 
		projectile.element_handler = element_handler.duplicate()

