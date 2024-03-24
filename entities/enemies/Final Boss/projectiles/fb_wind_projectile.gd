extends FB_Projectile

@export var circle_modifier = 1.5
var modified_direction : Vector2

func _ready():
	$AnimatedSprite2D.play("wind")
	$HitBox.body_entered.connect(on_hitbox_entered)
	#look_at(direction * 10000)
	timer = Timer.new()
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer)
	timer.start(5.0)
	modified_direction = direction
	
func _process(delta):
	modified_direction = circle_motion(delta)
	var new_direction = (direction + modified_direction / circle_modifier).normalized()
	global_position = global_position + new_direction * speed * delta
	
func circle_motion(delta):
	return modified_direction.rotated(deg_to_rad(delta * 500))
