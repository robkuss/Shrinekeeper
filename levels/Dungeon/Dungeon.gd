extends Node2D

#################### Declarations ####################

@export var dungeon_height = 7
@export var dungeon_width = 7
@export var room_amount = 9
@export var different_room_count = 1
@export var rooms_path = "res://levels/Dungeon/Rooms/"

var new_room : Room
var current_room : Room
var layout_array : Array
var dungeon_array : Array
var cleared_array : Array
var current_pos : Array[int]

var _temp_exit_pos 

#################### Godot Functions ####################

func _ready():
	
	current_pos = [int(dungeon_width/2),int(dungeon_height/2)] # start pos always in the middle of the array
	generate_layout()
	current_room = load(rooms_path + "/Room" + str(dungeon_array[current_pos[0]][current_pos[1]]) + ".tscn").instantiate()
	load_current_room()
	cleared_array = []
	for i in range(dungeon_width):
		cleared_array.append([])
		for j in dungeon_height:
			cleared_array[i].append(false)
	
	current_room.enter_room(0)
	

func _on_animation_player_animation_finished(anim_name):
	# starts fade in animation when fade out animation ends
	# and loads and prepares the new room
	if anim_name == "fade_out":
		current_room.queue_free()
		current_room = new_room
		load_current_room()
		current_room.enter_room(_temp_exit_pos)
		current_room.z_index = 0
		$ColorRect/AnimationPlayer.play("fade_in")
	# unpauses game after fade in animation
	elif anim_name == "fade_in":
		get_tree().paused = false
	
#################### Functions ####################

# Called when room is changed.
# Connected to all Exits of the current Room
# changes current positon abd loads in the new room

func change_room(new_room_path,exit_pos):
	
	get_tree().paused = true
	new_room = load(new_room_path).instantiate()
	new_room.z_index = -10
	_temp_exit_pos = exit_pos
	match exit_pos:
		Exit.ExitPosition.TOP:
			current_pos[0] -= 1
		Exit.ExitPosition.BOT:
			current_pos[0] += 1
		Exit.ExitPosition.LEFT:
			current_pos[1] -= 1
		Exit.ExitPosition.RIGHT:
			current_pos[1] += 1
	new_room.is_cleared = cleared_array[current_pos[0]][current_pos[1]]
	$ColorRect/AnimationPlayer.play("fade_out")
	

# loads current room and sets the correct exits
func load_current_room():
	# if there is a room above
	if check_room_above():
		current_room.has_top_exit = true
		current_room.top_exit_path = rooms_path + "/Room" + str(dungeon_array[current_pos[0] - 1 ][current_pos[1]]) + ".tscn"
	else:
		current_room.has_top_exit = false
	# if there is a room below
	if check_room_below():
		current_room.has_bot_exit = true
		current_room.bot_exit_path = rooms_path + "/Room" + str(dungeon_array[current_pos[0] + 1 ][current_pos[1]]) + ".tscn"
	else:
		current_room.has_bot_exit = false
	# if there is a room left
	if check_room_left():
		current_room.has_left_exit = true
		current_room.left_exit_path = rooms_path + "/Room" + str(dungeon_array[current_pos[0]][current_pos[1] - 1]) + ".tscn"
	else:
		current_room.has_left_exit = false
	# if there is a room right
	if check_room_right():
		current_room.has_right_exit = true
		current_room.right_exit_path = rooms_path + "/Room" + str(dungeon_array[current_pos[0]][current_pos[1] + 1]) + ".tscn"
	else:
		current_room.has_right_exit = false
	add_child(current_room)

# functions to check if a room is next to the current room
func check_room_above():
	return current_pos[0] > 0 && dungeon_array[current_pos[0] - 1 ][current_pos[1]] != null

func check_room_below():
	return current_pos[0] < dungeon_array.size() - 1  && dungeon_array[current_pos[0] + 1 ][current_pos[1]] != null

func check_room_left():
	return current_pos[1] > 0 && dungeon_array[current_pos[0]][current_pos[1] - 1 ] != null

func check_room_right():
	return current_pos[1] < dungeon_array[0].size() - 1  && dungeon_array[current_pos[0]][current_pos[1] + 1 ] != null

func room_cleared():
	current_room.room_cleared()
	cleared_array[current_pos[0]][current_pos[1]] = true
	
func generate_layout():
	layout_array = []
	for i in range(dungeon_width):
		layout_array.append([])
		for j in dungeon_height:
			layout_array[i].append(false)
	layout_array[current_pos[0]][current_pos[1]] = true
	for i in room_amount:
		var possible_rooms = get_possible_rooms()
		var random_room = possible_rooms[randi_range(0,possible_rooms.size()-1)]
		layout_array[random_room[0]][random_room[1]] = true
	print_2D_array(layout_array)
	
	fill_random_rooms()
	
	
func get_possible_rooms():
	var possible_rooms = []
	for i in range(dungeon_width):
		for j in range(dungeon_height):
			if !layout_array[i][j] && has_neighbour(i,j):
				possible_rooms.append([i,j])
	return possible_rooms
	
func has_neighbour(i,j):
	if i < dungeon_width - 1 && layout_array[i + 1][j]:
		return true
	if i > 0 && layout_array[i - 1][j]:
		return true
	if j < dungeon_height - 1 && layout_array[i][j + 1]:
		return true
	if j > 0 && layout_array[i][j - 1]:
		return true
	return false
	
func fill_random_rooms():
	dungeon_array = []
	for i in range(dungeon_width):
		dungeon_array.append([])
		for j in dungeon_height:
			if layout_array[i][j]:
				dungeon_array[i].append(randi_range(1,different_room_count))
			else:
				dungeon_array[i].append(null)
	
func print_2D_array(array: Array):
	print(array.size())
	print(array[0].size())
	for i in range(array.size()):
		var stri = ""
		for j in range(array[i].size()):
			if array[i][j]:
				stri += "X"
			else:
				stri += "O"
		print(stri)
