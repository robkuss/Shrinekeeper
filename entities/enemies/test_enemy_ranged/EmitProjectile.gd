class_name ProjectileEmiter extends Node2D

enum FireModes {SINGLE, BURST, CIRCLE}

@export var test_projectile : PackedScene#Projectile
@export var fire_mode : FireModes
@export var fire_rate : float
@export var projectile_count : int
@export var angle : float
@onready var timer : Timer = $Timer
var cooldown : bool = false
@onready var test_projectiles : Dictionary = {
	test_projectile : {
		"fire_mode" : fire_mode,
		"fire_rate" : fire_rate,
		"projectile_count" : projectile_count,
		"spawn_distance" : 50.0,
		"angle" : angle,
		"fire_rate_burst" : fire_rate * 3
	}
}

func _ready():
	timer.timeout.connect(timer.stop)

func shoot_projectile(projectile : PackedScene) :
	if test_projectiles.has(projectile):
		if timer.is_stopped():
			timer.start(1 / test_projectiles[projectile]["fire_rate"])
			if test_projectiles[projectile]["fire_mode"] == FireModes.SINGLE:
				spawn_singular(projectile)
			if test_projectiles[projectile]["fire_mode"] == FireModes.BURST:
				spawn_burst(projectile)
			if test_projectiles[projectile]["fire_mode"] == FireModes.CIRCLE:
				spawn_circle(projectile)
		

func spawn_singular(projectile : PackedScene):
	var projectile_node : Node2D
	var direction = get_local_mouse_position().normalized()
	var new_direction : Vector2
	var degree = test_projectiles[projectile]["angle"]
	var count = test_projectiles[projectile]["projectile_count"]
	#var tx = direction.x * cos(deg_to_rad(degree)) + direction.y * -sin(deg_to_rad(degree))
	#var ty = direction.x * sin(deg_to_rad(degree)) + direction.y * cos(deg_to_rad(degree))
	#direction = Vector2(tx, ty)
	#direction = Vector2(direction.x * cos(deg_to_rad(degree)) + direction.y * -sin(deg_to_rad(degree)), direction.x * sin(deg_to_rad(degree)) + direction.y * cos(deg_to_rad(degree))).normalized()
	for i in range(count):
		new_direction = get_new_direction(direction, count, degree, i)#direction.rotated(deg_to_rad(degree))
		projectile_node = projectile.instantiate()
		projectile_node.position = position + new_direction * test_projectiles[projectile]["spawn_distance"]
		if !projectile_node.has_method("direction"):
			projectile_node.set_direction(new_direction)
		get_tree().root.add_child(projectile_node)
	
func spawn_burst(projectile : PackedScene):## unfinished might scrap it
#	var projectile_node : Node2D
#	var direction = get_local_mouse_position().normalized()
#	var new_direction : Vector2
#	var count = test_projectiles[projectile]["projectile_count"]
#
#	for i in range(count):
#		projectile_node = projectile.instantiate()
#		projectile_node.position = position + direction * test_projectiles[projectile]["spawn_distance"]
#		if !projectile_node.has_method("direction"):
#			projectile_node.set_direction(direction)
#		get_tree().root.add_child(projectile_node)
	pass
	
func spawn_circle(projectile : PackedScene):
	var projectile_node : Node2D
	var direction = Vector2.RIGHT
	var new_direction : Vector2
	var count = test_projectiles[projectile]["projectile_count"]
	var degree = 360.0 / count
	
	for i in range(count):
		new_direction = get_new_direction(direction, count, degree, i)#direction.rotated(deg_to_rad(degree))
		projectile_node = projectile.instantiate()
		projectile_node.position = position + new_direction * test_projectiles[projectile]["spawn_distance"]
		if !projectile_node.has_method("direction"):
			projectile_node.set_direction(new_direction)
		get_tree().root.add_child(projectile_node)
	
func get_new_direction(old_direction : Vector2, count : int, angle : float,index : int) -> Vector2:
	var new_direction : Vector2
#	old_direction = old_direction.rotated(deg_to_rad((count / 2 + 1) * -angle))
#	old_direction = old_direction.rotated(deg_to_rad((count + 1) * -angle / 2))
	if count % 2 == 0:
		old_direction = old_direction.rotated(deg_to_rad((count + 1) * -angle / 2))
	else:
		old_direction = old_direction.rotated(deg_to_rad((count / 2 + 1) * -angle))
	new_direction = old_direction.rotated(deg_to_rad(angle * (count - index)))
	return new_direction

func _process(delta):
	if Input.is_action_just_pressed("ui_accept"):
		shoot_projectile(test_projectile)

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			test_projectiles[test_projectile]["angle"] += 10
			print("angle: ", test_projectiles[test_projectile]["angle"])
			
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			test_projectiles[test_projectile]["projectile_count"] += 1
