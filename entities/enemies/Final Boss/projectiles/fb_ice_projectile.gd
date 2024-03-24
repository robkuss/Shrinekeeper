extends FB_Projectile

var mode_timer : Timer
var falling : bool = false
var left_rigth : Vector2 = Vector2.ZERO
var lr_speed = 20.0

func _ready():
	$AnimatedSprite2D.play("ice")
	$HitBox.body_entered.connect(on_hitbox_entered)
	look_at(direction * 10000)
	timer = Timer.new()
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer)
	timer.start(50.0)
	
func _process(delta):
	if falling:
		left_rigth = left_rigth + Vector2(randf_range(-0.5, 0.5),0)
	else:
		speed -= 35 * delta
		if speed <= 0:
			falling = true
			speed = 40
			direction = Vector2.DOWN
	global_position = global_position + (direction * speed + left_rigth * lr_speed) * delta
