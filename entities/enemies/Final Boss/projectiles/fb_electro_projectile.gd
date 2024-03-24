extends FB_Projectile

var charge_timer: Timer
var shoot_mode: bool
var order_timer: Timer
var order_time: float
var time_to_charge : float = 1.0
var size : float
var player : Player
var player_direction : Vector2

func _ready():
	$AnimatedSprite2D.play("electro")
	$HitBox.body_entered.connect(on_hitbox_entered)
	look_at(direction * 10000)
	timer = Timer.new()
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer)
	
	charge_timer = Timer.new()
	charge_timer.one_shot = true
	charge_timer.timeout.connect(_on_charge_time_out)
	add_child(charge_timer)
	charge_timer.start(time_to_charge)
	
	order_timer = Timer.new()
	order_timer.one_shot = true
	order_timer.timeout.connect(_on_order_time_out)
	add_child(order_timer)
	speed = 0
	
	
func _process(delta):
	if !shoot_mode:
		size = 1 - (charge_timer.time_left / time_to_charge)
		scale = Vector2(size, size)
	else:
		global_position = global_position + direction * speed * delta

func _on_charge_time_out():
	order_timer.start(order_time)
	
func _on_order_time_out():
	shoot_mode = true
	speed = 300
	player_direction = (player.global_position - global_position).normalized()
	direction = player_direction
