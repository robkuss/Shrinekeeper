extends State


func enter():
	get_parent().get_parent().underwater = false
	attack()
	
	
func exit():
	get_parent().get_parent().underwater = true
	pass
	
func update():
	pass

func attack():
	if $"../../AnimatedSprite2D".get_sprite_frames().has_animation("attack"):
			$"../../AnimatedSprite2D".play("attack")
	await get_tree().create_timer(0.25).timeout
	if !enemy.is_stunned && (enemy.position - player.position).length() <= enemy.attack_range && get_y_dist() < 32:
		player.take_damage(enemy.attack_power,enemy.find_child("ElementHandler"))
		
	


func _on_animated_sprite_2d_animation_finished():
	if $"../../AnimatedSprite2D".animation == "attack":
		get_parent().start_timer()

func get_y_dist() -> float:
	var y_dist = player.position.y - enemy.position.y
	if y_dist < 0:
		y_dist*= -1
	return y_dist
