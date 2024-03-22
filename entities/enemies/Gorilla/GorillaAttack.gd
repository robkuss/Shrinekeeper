extends State

@onready var collision_shape : CollisionShape2D =  get_node("../../HitBox/CollisionShape2D")
var direction: Vector2 = Vector2.ZERO
@onready var animated_sprite : AnimatedSprite2D = $"../../AnimatedSprite2D"


func enter():
	animated_sprite.animation_finished.connect(_on_anim_finished)
	if animated_sprite.get_sprite_frames().has_animation("attack"):
		animated_sprite.play("attack")
	if (direction.x > 0):
		animated_sprite.flip_h = true
	else:
		animated_sprite.flip_h = false
	
func exit():
	animated_sprite.animation_finished.disconnect(_on_anim_finished)
	pass
	#print("exited: ", name)
	
func update():
	pass
	#print(timer.time_left)
	
	
	
func attack():
	
	if !enemy.is_stunned && (enemy.position - player.position).length() <= enemy.attack_range * 1.25:
		player.take_damage(enemy.attack_power,enemy.find_child("ElementHandler"))
	collision_shape.disabled = false

func _on_anim_finished():
	if animated_sprite.animation == "attack":
		attack()
		get_parent().set_idle_time_over(false)
