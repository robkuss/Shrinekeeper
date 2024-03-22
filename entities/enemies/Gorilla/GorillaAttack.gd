extends State

@onready var collision_shape : CollisionShape2D =  get_node("../../HitBox/CollisionShape2D")
var direction: Vector2 = Vector2.ZERO
@onready var animated_sprite : AnimatedSprite2D = $"../../AnimatedSprite2D"
var attack_ready: bool = false

func enter():
	attack_ready = false
	animated_sprite.animation_finished.connect(_on_anim_finished)
	if animated_sprite.get_sprite_frames().has_animation("attack"):
		animated_sprite.play("attack")
	
func exit():
	animated_sprite.animation_finished.disconnect(_on_anim_finished)
	pass
	#print("exited: ", name)
	
func update():
	if attack_ready:
		attack()
		get_parent().set_idle_time_over(false)
		get_parent().backup_is_finished = false
		get_parent().start_timer()
	#print(timer.time_left)
	
	
	
func attack():
	
	if !enemy.is_stunned && (enemy.position - player.position).length() <= enemy.attack_range * 1.25:
		player.take_damage(enemy.attack_power,enemy.find_child("ElementHandler"))
	collision_shape.disabled = false

func _on_anim_finished():
	if animated_sprite.animation == "attack":
		attack_ready = true
