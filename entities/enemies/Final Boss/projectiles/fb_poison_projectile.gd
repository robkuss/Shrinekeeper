extends FB_Projectile

var max_bounces : int = 5

func _ready():
	$AnimatedSprite2D.play("poison")
	$HitBox.body_entered.connect(on_hitbox_entered)
	look_at(direction * 10000)
	timer = Timer.new()
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer)
	timer.start(5.0)


func _process(delta):
	global_position = global_position + direction * speed * delta
	print(get_global_mouse_position())
	check_in_bounds()
	if max_bounces <= 0:
		queue_free()
	
func on_hitbox_entered(body):
	if body.is_in_group("Player"):
		body.take_damage(damage, element_handler)
		queue_free()
		
	if body is TileMap:
		if position.x <= 16 || position.x >= 1100:#need to adjust for boss rooms
			direction.x = -direction.x
		if position.y <= 16 || position.y >= 690:
			direction.y = -direction.y
		speed *= 1.3
		max_bounces -= 1
		
func check_in_bounds():
	if position.x <= 16 || position.x >= 1100:#need to adjust for boss rooms
		direction.x = -direction.x
		speed *= 1.3
		max_bounces -= 1
	if position.y <= 16 || position.y >= 690:
		direction.y = -direction.y
		speed *= 1.3
		max_bounces -= 1
