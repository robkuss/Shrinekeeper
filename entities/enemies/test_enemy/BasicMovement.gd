extends State

var direction: Vector2 = Vector2.ZERO
var timer: Timer

func enter():
	choose_direction()
	timer = Timer.new()
	add_child(timer)
	timer.timeout.connect(choose_direction)
	timer.start(1.0)
	#print("entered: ", name)
	
func exit():
	get_node(timer.get_path()).queue_free()
	#print("exited: ", name)
	
func update():
	$"../../AnimatedSprite2D".play("move")
	if timer.is_stopped():
		timer.start(randf_range(0.5, 2.5))
	enemy.velocity = direction * enemy.movement_speed
	enemy.move_and_slide()
	
func choose_direction():
	direction.x = randf_range(-1.0, 1.0)
	direction.y = randf_range(-1.0, 1.0)
	direction = direction.normalized()
	if (direction.x > 0):
		$"../../AnimatedSprite2D".flip_h = true
	else:
		$"../../AnimatedSprite2D".flip_h = false
