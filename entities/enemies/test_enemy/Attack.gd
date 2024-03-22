extends State

var collision_shape : CollisionShape2D
var direction: Vector2 = Vector2.ZERO
var timer: Timer

func enter():
	collision_shape = get_node(str(enemy.get_path()) + "/HitBox/CollisionShape2D")
	attack()
	timer = Timer.new()
	add_child(timer)
	timer.timeout.connect(attack)
	timer.start(1.0)
	$"../../AnimatedSprite2D".animation_finished.connect(on_anim_finished)
	#print("entered: ", name)
	
func exit():
	get_node(timer.get_path()).queue_free()
	collision_shape.disabled = true
	#print("exited: ", name)
	
func update():
	#print(timer.time_left)
	if timer.is_stopped():
		timer.start(enemy.attack_speed)
	collision_shape.disabled = true
	direction = enemy.global_position - player.global_position
	if (direction.x > 0):
		$"../../AnimatedSprite2D".flip_h = true
	else:
		$"../../AnimatedSprite2D".flip_h = false
	enemy.move(-direction.normalized())
	
func attack():
	
	if !enemy.is_stunned && (enemy.position - player.position).length() <= enemy.attack_range:
		if $"../../AnimatedSprite2D".get_sprite_frames().has_animation("attack"):
			$"../../AnimatedSprite2D".play("attack")
		player.take_damage(enemy.attack_power,enemy.find_child("ElementHandler"))
	collision_shape.disabled = false

func on_anim_finished():
	if $"../../AnimatedSprite2D".animation == "attack":
		$"../../AnimatedSprite2D".play("move")
