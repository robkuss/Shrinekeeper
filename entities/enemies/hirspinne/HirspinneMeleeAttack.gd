extends State
var dash_speed_factor: float = 7
@onready var collision_shape : CollisionShape2D =  get_node("../../HitBox/CollisionShape2D")
var direction: Vector2 = Vector2.ZERO
@onready var animated_sprite : AnimatedSprite2D = $"../../AnimatedSprite2D"
var is_in_state: bool = false
var dashing : bool = false


func enter():
	
	direction = (-enemy.global_position + player.global_position).normalized()
	is_in_state = true
	await get_tree().create_timer(0.1).timeout
	animated_sprite.play("attack")
	await get_tree().create_timer(0.1).timeout
	dashing = true
	await get_tree().create_timer(0.15).timeout
	dashing = false
	await get_tree().create_timer(0.1).timeout
	attack()
	
	pass
	
func exit():
	get_parent().last_attack_ranged = false
	is_in_state = false
	pass
	#print("exited: ", name)
	
func update():
	if dashing:
		enemy.move(direction, enemy.movement_speed * dash_speed_factor)

	
	
	
func attack():
	print("attack")
	if !enemy.is_stunned && (enemy.position - player.position).length() <= enemy.attack_range / 2:
		player.take_damage(enemy.attack_power,enemy.find_child("ElementHandler"))
	
		


func _on_animated_sprite_2d_animation_finished():
	if is_in_state && animated_sprite.animation == "attack":
		get_parent().backup_is_finished = false
		get_parent().start_timer()
		
