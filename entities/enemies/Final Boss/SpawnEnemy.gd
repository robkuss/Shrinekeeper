extends State
@export var enemy_paths: Array[String]
@export var enemy_paths_enraged: Array[String]

func enter():
	if get_parent().rage_mode:
		var enemy = load(enemy_paths_enraged.pick_random()).instantiate()
		enemy.global_position = Vector2(randf_range(0,34*32) ,randf_range(0, 21*32))
		get_parent().enemy.dungeon.current_room.add_child(enemy)
	else:
		var enemy = load(enemy_paths.pick_random()).instantiate()
		enemy.position = Vector2(randf_range(0,34*32) ,randf_range(0, 21*32))
		get_parent().enemy.dungeon.current_room.add_child(enemy)
	get_parent().just_spawned = true
func update():
	#called every frame
	pass
	
func exit():
	get_parent().can_spawn = false
	get_parent().timer.start()
	pass

