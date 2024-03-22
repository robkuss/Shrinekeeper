extends State

@onready var collision_shape : CollisionShape2D =  get_node("../../HitBox/CollisionShape2D")
var direction: Vector2 = Vector2.ZERO
@onready var animated_sprite : AnimatedSprite2D = $"../../AnimatedSprite2D"


func enter():
	pass
	
func exit():
	pass
	#print("exited: ", name)
	
func update():
	attack()
	#print(timer.time_left)
	
	
	
func attack():
	
	if !enemy.is_stunned && (enemy.position - player.position).length() <= enemy.attack_range * 1.25:
		player.take_damage(enemy.attack_power,enemy.find_child("ElementHandler"))
		get_parent().backup_is_finished = false
		get_parent().start_timer()
		
