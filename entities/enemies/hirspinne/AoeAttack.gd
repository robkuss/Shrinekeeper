extends State
@onready var emiter: ProjectileEmiter = $"../../ProjectileEmiter"
@onready var animated_sprite : AnimatedSprite2D = $"../../AnimatedSprite2D"
var is_in_state: bool = false
func enter():
	is_in_state = true
	animated_sprite.play("attack")
	await get_tree().create_timer(0.2).timeout
	attack()
	
func update():
	#called every frame
	pass
	
func exit():
	is_in_state = false
	pass

func attack():
	if is_in_state:
		var dir = (player.position - enemy.position).normalized()
		var projectiles
		projectiles = emiter.shoot_projectile("on_hit_shot", dir, enemy)
		if projectiles:
			for projectile in projectiles:
				projectile.set_damage(enemy.attack_power/2)
	
		

func _on_animated_sprite_2d_animation_finished():
	get_parent().just_got_hit = false
