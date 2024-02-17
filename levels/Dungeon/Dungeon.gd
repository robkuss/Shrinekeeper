extends Node2D
class_name Dungeon

#################### Declarations ####################
@export var dungeon_settings : DungeonSettings
var current_floor = 0
var current_floor_height
var current_floor_width
var current_room_count
var basic_room_count
var boss_room_count
var item_room_count

var new_room : Room
var current_room : Room
var layout_array : Array
var dungeon_array : Array
var cleared_array : Array
var current_pos : Array[int]
var layout_rng : RandomNumberGenerator

var _temp_exit_pos 


#################### Godot Functions ####################

func _ready():
	load_floor_settings()
	current_pos = [int(current_floor_width/2),int(current_floor_height/2)] # start pos always in the middle of the array
	generate_layout()
	current_room = load(dungeon_settings.room_path + "/BasicRooms/Room" + str(dungeon_array[current_pos[0]][current_pos[1]]) + ".tscn").instantiate()
	load_current_room()
	cleared_array = []
	for i in range(current_floor_width):
		cleared_array.append([])
		for j in current_floor_height:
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


func set_rng(seed: String):
	layout_rng = RandomNumberGenerator.new()
	layout_rng.seed = hash(seed)
	
static func generate_random_seed(possible_chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890", length = 8 ) -> String:
	var seed : String
	for i in range(length):
		seed += possible_chars[randi() % len(possible_chars)]
	return seed
	
func load_floor_settings():
	current_floor_height = dungeon_settings.get_current_floor_height(current_floor)
	current_floor_width = dungeon_settings.get_current_floor_width(current_floor)
	current_room_count = dungeon_settings.get_current_room_count(current_floor)
	print("current_floor " + str(current_floor))
	print("current_room_count " + str(current_room_count))
	print("current_floor_width " + str(current_floor_width))
	print("current_floor_height " + str(current_floor_height))
	var dir = DirAccess.open(dungeon_settings.room_path + "/BasicRooms")
	var files = dir.get_files()
	basic_room_count = files.size()
	dir = DirAccess.open(dungeon_settings.room_path + "/BossRooms")
	files = dir.get_files()
	boss_room_count = files.size()
	dir = DirAccess.open(dungeon_settings.room_path + "/ItemRooms")
	files = dir.get_files()
	item_room_count = files.size()
	
	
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

# Called when floor is exited.
# Connected to floor exits of the current Room
func exit_floor():
	if current_floor < dungeon_settings.total_floor_count:
		current_floor = current_floor + 1
		for n in get_children():
			if n.name != "ColorRect":
				remove_child(n)
				n.queue_free()
		layout_array.clear()
		cleared_array.clear()
		dungeon_array.clear()
		_ready()
	else:
		print("gz")
	

# loads current room and sets the correct exits
func load_current_room():
	# if there is a room above
	if check_room_above():
		current_room.top_exit_type = layout_array[current_pos[0] - 1 ][current_pos[1]]
		var room_folder_path = get_folder_path(-1,0)
		current_room.top_exit_path = dungeon_settings.room_path + room_folder_path + str(dungeon_array[current_pos[0] - 1 ][current_pos[1]]) + ".tscn"
	else:
		current_room.top_exit_type = Room.RoomTypes.EMPTY
	# if there is a room below
	if check_room_below():
		current_room.bot_exit_type = layout_array[current_pos[0] + 1 ][current_pos[1]]
		var room_folder_path = get_folder_path(+1,0)
		current_room.bot_exit_path = dungeon_settings.room_path + room_folder_path + str(dungeon_array[current_pos[0] + 1 ][current_pos[1]]) + ".tscn"
	else:
		current_room.bot_exit_type = Room.RoomTypes.EMPTY
	# if there is a room left
	if check_room_left():
		current_room.left_exit_type = layout_array[current_pos[0]][current_pos[1] - 1]
		var room_folder_path = get_folder_path(0,-1)
		current_room.left_exit_path = dungeon_settings.room_path + room_folder_path + str(dungeon_array[current_pos[0] ][current_pos[1] - 1]) + ".tscn"
	else:
		current_room.left_exit_type = Room.RoomTypes.EMPTY
	# if there is a room right
	if check_room_right():
		current_room.right_exit_type = layout_array[current_pos[0]][current_pos[1]+1]
		var room_folder_path = get_folder_path(0,+1)
		current_room.right_exit_path = dungeon_settings.room_path + room_folder_path + str(dungeon_array[current_pos[0]][current_pos[1] + 1]) + ".tscn"
	else:
		current_room.right_exit_type = Room.RoomTypes.EMPTY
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

func get_folder_path(x_offset : int, y_offset : int):
	match layout_array[current_pos[0] + x_offset ][current_pos[1] + y_offset]:
			Room.RoomTypes.BASIC:
				return "/BasicRooms/Room"
			Room.RoomTypes.BOSS:
				return "/BossRooms/BossRoom"
			Room.RoomTypes.ITEM:
				return "/ItemRooms/ItemRoom"
				
func room_cleared():
	current_room.room_cleared()
	cleared_array[current_pos[0]][current_pos[1]] = true
	
func generate_layout():
	layout_array = []
	for i in range(current_floor_width):
		layout_array.append([])
		for j in current_floor_height:
			layout_array[i].append(Room.RoomTypes.EMPTY)
	layout_array[current_pos[0]][current_pos[1]] = Room.RoomTypes.BASIC
	for i in current_room_count:
		add_room(Room.RoomTypes.BASIC)
	add_room(Room.RoomTypes.BOSS)
	add_room(Room.RoomTypes.ITEM)
	print_2D_array(layout_array)
	
	fill_random_rooms()
	print(dungeon_array)
	

func add_room(room_type : Room.RoomTypes):
	var possible_rooms = get_possible_rooms()
	var random_room = possible_rooms[layout_rng.randi_range(0,possible_rooms.size()-1)]
	layout_array[random_room[0]][random_room[1]] = room_type
		
func get_possible_rooms():
	var possible_rooms = []
	for i in range(current_floor_width):
		for j in range(current_floor_height):
			if (layout_array[i][j] == Room.RoomTypes.EMPTY) && count_neighbours(i,j) == 1:
				possible_rooms.append([i,j])
	return possible_rooms
	
func count_neighbours(i,j):
	var neighbours = 0
	if i < current_floor_width - 1 && layout_array[i + 1][j] == Room.RoomTypes.BASIC:
		neighbours += 1
	if i > 0 && layout_array[i - 1][j] == Room.RoomTypes.BASIC:
		neighbours += 1
	if j < current_floor_height - 1 && layout_array[i][j + 1] == Room.RoomTypes.BASIC:
		neighbours += 1
	if j > 0 && layout_array[i][j - 1] == Room.RoomTypes.BASIC:
		neighbours += 1
	return neighbours
	
func fill_random_rooms():
	dungeon_array = []
	for i in range(current_floor_width):
		dungeon_array.append([])
		for j in current_floor_height:
			if layout_array[i][j] == Room.RoomTypes.BASIC:
				dungeon_array[i].append(layout_rng.randi_range(1,basic_room_count))
			elif layout_array[i][j] == Room.RoomTypes.BOSS:
				dungeon_array[i].append(layout_rng.randi_range(1,boss_room_count))
			elif layout_array[i][j] == Room.RoomTypes.ITEM:
				dungeon_array[i].append(layout_rng.randi_range(1,item_room_count))
			else:
				dungeon_array[i].append(null)
	
func print_2D_array(array: Array):
	for i in range(array.size()):
		var stri = ""
		for j in range(array[i].size()):
			if array[i][j] == Room.RoomTypes.BASIC:
				stri += "X"
			elif array[i][j] == Room.RoomTypes.BOSS:
				stri += "B"
			elif array[i][j] == Room.RoomTypes.ITEM:
				stri += "I"
			else:
				stri += "O"
		print(stri)
