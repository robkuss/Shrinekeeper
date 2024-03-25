class_name ProjectileEmiter extends Node2D
signal shoot
#enum FireModes {SINGLE, BURST, CIRCLE}
#
#@export var test_projectile : PackedScene#Projectile
#@export var fire_mode : FireModes
#@export var fire_rate : float
#@export var projectile_count : int
#@export var angle : float
@onready var timer : Timer = $Timer
#var cooldown : bool = false
#@onready var test_projectiles : Dictionary = {
#	test_projectile : {
#		"fire_mode" : fire_mode,
#		"fire_rate" : fire_rate,
#		"projectile_count" : projectile_count,
#		"spawn_distance" : 50.0,
#		"angle" : angle,
#		"fire_rate_burst" : fire_rate * 3
#	}
#}
@export var test_projectile : projectile_config
@export var projectile_configs : Array[projectile_config] = []
#@onready var 
var test_projectiles : Dictionary
var projectile = "test_projectile"

func _ready():
	timer.timeout.connect(timer.stop)
	create_dictionary()
	#insert_key_in_dictionary(test_projectile)

func insert_key_in_dictionary(projectile_conf : projectile_config):# will change dictionary to array
	var temp_dict : Dictionary
	temp_dict = {
		projectile_conf.name : projectile_conf
	}
	test_projectiles.merge(temp_dict)
	projectile = test_projectiles.values()[0].name # not great but works

func create_dictionary():
	for conf in projectile_configs:
		insert_key_in_dictionary(conf)

func shoot_projectile(projectile_name : String, direction : Vector2, origin : Node2D = null) :
	if test_projectiles.has(projectile_name):
		var projectile_conf : projectile_config = test_projectiles[projectile_name]
		if timer.is_stopped():
			shoot.emit()
			print(projectile_conf.name)
			timer.start(1 / projectile_conf.fire_rate)
			if projectile_conf.fire_mode == projectile_config.FireModes.SINGLE:
				return spawn_singular(projectile_conf, direction, origin)
			if projectile_conf.fire_mode == projectile_config.FireModes.BURST:
				return spawn_burst(projectile_conf, direction)
			if projectile_conf.fire_mode == projectile_config.FireModes.CIRCLE:
				return spawn_circle(projectile_conf)
		

func spawn_singular(projectile_conf : projectile_config, direction : Vector2, origin : Node2D = null):
	var projectiles : Array[Node2D]
	var projectile_node : Node2D
	var new_direction : Vector2
	var degree = projectile_conf.angle
	var count = projectile_conf.projectile_count
	var speed = projectile_conf.speed
	var damage = projectile_conf.damage
	#var tx = direction.x * cos(deg_to_rad(degree)) + direction.y * -sin(deg_to_rad(degree))
	#var ty = direction.x * sin(deg_to_rad(degree)) + direction.y * cos(deg_to_rad(degree))
	#direction = Vector2(tx, ty)
	#direction = Vector2(direction.x * cos(deg_to_rad(degree))
	# + direction.y * -sin(deg_to_rad(degree)), direction.x * sin(deg_to_rad(degree)) + direction.y * cos(deg_to_rad(degree))).normalized()
	for i in range(count):
		new_direction = get_new_direction(direction, count, degree, i)#direction.rotated(deg_to_rad(degree))
		projectile_node = projectile_conf.projectile_scene.instantiate()
		if projectile_conf.new_script != null:
			projectile_node.set_script(projectile_conf.new_script)
			projectile_node.set_process(true)
		projectile_node.global_position = global_position + new_direction * projectile_conf.spawn_distance
		if projectile_node.has_method("set_direction"):
			projectile_node.set_direction(new_direction)
		if projectile_node.has_method("set_speed") && speed != 0:
			projectile_node.set_speed(speed)
		if projectile_node.has_method("set_damage") && damage != 0:
			projectile_node.set_damage(damage)
		if projectile_node.has_method("set_origin"):
			projectile_node.set_origin(origin)
		#get_node("../../../").add_child(projectile_node)#TODO: better solutions
		var sub_root = get_tree().root.get_node("Main/Dungeon").current_room if get_tree().root.get_node("Main/Dungeon") else get_parent().get_parent()
		sub_root.add_child(projectile_node)
		projectiles.append(projectile_node)
	return projectiles
		#get_tree().root.add_child(projectile_node) #Test for Emiter itself
	
func spawn_burst(projectile : projectile_config, direction : Vector2):## unfinished might scrap it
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
	
func spawn_circle(projectile_conf : projectile_config, origin : Node2D = null):
	var projectiles : Array[Node2D]
	var projectile_node : Node2D
	var direction = Vector2.RIGHT
	var new_direction : Vector2
	var count = projectile_conf.projectile_count
	var degree = 360.0 / count
	var speed = projectile_conf.speed
	var damage = projectile_conf.damage

	direction = direction.rotated(randf() * PI)
	for i in range(count):
		new_direction = get_new_direction(direction, count, degree, i)#direction.rotated(deg_to_rad(degree))
		projectile_node = projectile_conf.projectile_scene.instantiate()
		if projectile_conf.new_script != null:
			projectile_node.set_script(projectile_conf.new_script)
			projectile_node.set_process(true)
		projectile_node.global_position = global_position + new_direction * projectile_conf.spawn_distance
		if projectile_node.has_method("set_direction"):
			projectile_node.set_direction(new_direction)
		if projectile_node.has_method("set_speed") && speed != 0:
			projectile_node.set_speed(speed)
		if projectile_node.has_method("set_damage") && damage != 0:
			projectile_node.set_damage(damage)
		if projectile_node.has_method("set_origin"):
			projectile_node.set_origin(origin)
		#get_node("../../../").add_child(projectile_node)#TODO: better solutions
		var sub_root = get_tree().root.get_node("Main/Dungeon").current_room if get_tree().root.get_node("Main/Dungeon") else get_parent().get_parent()
		sub_root.add_child(projectile_node)
		projectiles.append(projectile_node)
	return projectiles
		
		#get_tree().root.add_child(projectile_node) #Test for Emiter itself
	
func get_new_direction(old_direction : Vector2, count : int, angle : float,index : int) -> Vector2:
	var new_direction : Vector2
#	old_direction = old_direction.rotated(deg_to_rad((count / 2 + 1) * -angle)) # odd numbers
#	old_direction = old_direction.rotated(deg_to_rad((count + 1) * -angle / 2)) # even numbers
	if count % 2 == 0:
		old_direction = old_direction.rotated(deg_to_rad((count + 1) * -angle / 2))
	else:
		old_direction = old_direction.rotated(deg_to_rad((count / 2 + 1) * -angle))
	new_direction = old_direction.rotated(deg_to_rad(angle * (count - index)))
	return new_direction


func set_new_configs(projectile_name, speed, damage, angle, spawn_distance, count):
	pass
	
func modify_configs(projectile_name, speed, damage, angle, spawn_distance, count):
	if test_projectiles.has(projectile_name):
		var projectile_conf : projectile_config = test_projectiles[projectile_name]
		projectile_conf.projectile_count += count
		projectile_conf.angle += angle
		projectile_conf.damage *= damage
		projectile_conf.speed *= speed
	pass
	
func modify_every_entry(speed, damage, angle, spawn_distance, count):
	for prjtl in test_projectiles.values():
		prjtl.projectile_count += count
	pass
	
func get_projectile_count(projectile_name):
	return test_projectiles[projectile_name].projectile_count
	
#func _process(delta):#debug code
#	if Input.is_action_just_pressed("ui_accept"):
#		shoot_projectile(projectile, get_local_mouse_position().normalized())
#
#func _input(event):
#	if event is InputEventMouseButton:
#		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
#			test_projectiles[projectile].angle += 10
#			print("angle: ", test_projectiles[projectile].angle)
#
#	if event is InputEventMouseButton:
#		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
#			test_projectiles[projectile].projectile_count += 1
#			print("count: ", test_projectiles[projectile].projectile_count)
