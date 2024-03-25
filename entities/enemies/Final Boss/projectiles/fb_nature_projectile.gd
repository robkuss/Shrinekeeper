extends FB_Projectile

var emiter : ProjectileEmiter

var sub_nature = load("res://data/resources/projectile_configurations/final_boss_projectiles/fb_sub_nature.tres")
var explode_timer : Timer
var isSubNature : bool = false


func _ready():
	$AnimatedSprite2D.play("nature")
	$HitBox.body_entered.connect(on_hitbox_entered)
	if !isSubNature:
		explode_timer = Timer.new()
		explode_timer.timeout.connect(_on_explode)
		add_child(explode_timer)
		explode_timer.start(2.0)

	else:
		timer = Timer.new()
		timer.timeout.connect(_on_timer_timeout)
		add_child(timer)
		timer.start(5.0)

func _process(delta):
	global_position = global_position + direction * speed * delta
	
func _on_explode():
	if !isSubNature:
		add_child(emiter)
		emiter.test_projectiles["sub_nature"] = sub_nature
		var sub_projs = emiter.shoot_projectile("sub_nature", Vector2.RIGHT, origin)
		if sub_projs != null:
			for sub_proj in sub_projs:
				sub_proj.isSubNature = true
				sub_proj.set_signals()
				if element_handler != null:
					sub_proj.element_handler = element_handler
	queue_free()
	
func set_signals():
	timer = Timer.new()
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer)
	timer.start(5.0)
