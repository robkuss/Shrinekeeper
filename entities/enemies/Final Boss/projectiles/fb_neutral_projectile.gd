class_name FB_Projectile extends Node2D

@export var damage : float
@export var speed : float
var direction : Vector2
var origin : Node2D
var element_handler : ElementHandler
var timer : Timer

func _ready():
	$AnimatedSprite2D.play("neutral")
	$HitBox.body_entered.connect(on_hitbox_entered)
	look_at(direction * 10000)
	timer = Timer.new()
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer)
	timer.start(5.0)
	print(timer)

func _process(delta):
#	if (direction.x < 0):
#		$AnimatedSprite2D.flip_h = true
#	else:
#		$AnimatedSprite2D.flip_h = false
	global_position = global_position + direction * speed * delta


func set_direction(dir : Vector2):
	direction = dir
	
func set_speed(_speed : float) :
	speed = _speed
	
func set_damage(_damage : float) :
	damage = _damage
	
func set_origin(_origin : Node2D):
	origin = _origin
	
func update_element():
	var element : String = element_handler.get_elements_string().front() as String
	#$AnimatedSprite2D.animation = element.to_lower()
	$AnimatedSprite2D.play(element.to_lower())

func on_hitbox_entered(body):
	if body.is_in_group("Player"):
		body.take_damage(damage, element_handler)
		queue_free()
		
func _on_timer_timeout():
	queue_free()
