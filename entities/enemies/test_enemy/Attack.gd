extends State

var collision_shape : CollisionShape2D
var direction: Vector2 = Vector2.ZERO
@onready var timer: Timer = Timer.new()

func _ready():
	add_child(timer)
	timer.timeout.connect(attack)
	timer.one_shot = true

func enter():
	timer.start(0.25)
	$"../../AnimatedSprite2D".animation_finished.connect(on_anim_finished)

	
func exit():
	timer.stop()

	
func update():

	direction = enemy.global_position - player.global_position
	if (direction.x > 0):
		$"../../AnimatedSprite2D".flip_h = true
	else:
		$"../../AnimatedSprite2D".flip_h = false
	enemy.move(-direction.normalized())
	
func attack():
	timer.start(enemy.attack_speed)
	if !enemy.is_stunned && (enemy.position - player.position).length() <= enemy.attack_range:
		if $"../../AnimatedSprite2D".get_sprite_frames().has_animation("attack"):
			$"../../AnimatedSprite2D".play("attack")
		player.take_damage(enemy.attack_power,enemy.find_child("ElementHandler"))

func on_anim_finished():
	if $"../../AnimatedSprite2D".animation == "attack":
		$"../../AnimatedSprite2D".play("move")
