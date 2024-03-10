extends RangedEnemy
@onready var player: Player = get_tree().get_first_node_in_group("Player")

func _physics_process(delta):
	if player.position.x > position.x:
		$AnimatedSprite2D.flip_h = true
	else:
		$AnimatedSprite2D.flip_h = false



func _on_projectile_emiter_shoot():
	$AnimatedSprite2D.play("attack")
	pass # Replace with function body.


func _on_animated_sprite_2d_animation_finished():
	if $AnimatedSprite2D.animation == "attack":
		$AnimatedSprite2D.play("idle")
