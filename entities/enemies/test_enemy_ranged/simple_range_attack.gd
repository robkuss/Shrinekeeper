extends State

@onready var emiter : ProjectileEmiter = $"../../ProjectileEmiter"
@onready var sprite : AnimatedSprite2D = $"../../AnimatedSprite2D"
func enter():
	pass
	
func update():
	if !enemy.is_stunned:
		
		var dir = (player.position - enemy.position).normalized()
		emiter.shoot_projectile(emiter.projectile, dir)
	
func exit():
	pass


func _on_projectile_emiter_shoot():
	sprite.play("attack")


func _on_animated_sprite_2d_animation_finished():
	if sprite.animation == "attack":
		sprite.play("move")
