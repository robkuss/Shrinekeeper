extends State
@onready var emiter: ProjectileEmiter = $"../../ProjectileEmiter"
@onready var animated_sprite : AnimatedSprite2D = $"../../AnimatedSprite2D"
var is_in_state: bool = false
func enter():
	is_in_state = true
	animated_sprite.play("attack")
	
	
func update():
	#called every frame
	pass
	
func exit():
	is_in_state = false
	pass

func attack():
	if is_in_state:
		var dir = (player.position - enemy.position).normalized()
		emiter.shoot_projectile("on_hit_shot", dir)
	get_parent().just_got_hit = false
		

func _on_animated_sprite_2d_animation_finished():
	attack()
