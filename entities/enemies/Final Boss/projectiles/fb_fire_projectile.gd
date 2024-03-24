extends FB_Projectile


var player : Player
var player_direction : Vector2
var homing_strenght : float = 50.0
var scale_factor : float

func _ready():
	$AnimatedSprite2D.play("fire")
	$HitBox.body_entered.connect(on_hitbox_entered)
	look_at(direction * 10000)
	timer = Timer.new()
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer)
	timer.start(3.0)
	scale = Vector2(timer.time_left * 1.5, timer.time_left * 1.5)
	
func _process(delta):
	player_direction = (player.global_position - global_position).normalized()
	look_at(direction * 10000)
	scale_factor = max(timer.time_left, 0.9)
	scale = Vector2(scale_factor, scale_factor)
	speed = min(speed * (1/(timer.time_left / 5.0)), 100.0)
	steering(delta)
	global_position = global_position + direction * speed * delta
	
func steering(delta):
	var angle = direction.angle_to(player_direction)
	direction = direction.rotated(angle / homing_strenght)
