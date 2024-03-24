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
var start_room_count

var new_room : Room
var current_room : Room
var layout_array : Array
var dungeon_array : Array
var room_array: Array
var current_pos : Array[int]
var seeded_rng : RandomNumberGenerator

#stats
var total_kills: int = 0
var damage_taken: float = 0
var damage_dealt: float = 0
var materials_collected : int = 0
@onready var player:Player = get_tree().get_first_node_in_group("Player")

var _temp_exit_pos 

signal room_changed
signal floor_changed

#################### Godot Functions ####################

func _ready():
	load_floor_settings()
	if dungeon_settings.dungeon_name=="Tutorial" || dungeon_settings.dungeon_name=="FinalBoss":
		generate_fixed_layout(dungeon_settings.dungeon_name)
	else:
		current_pos = [int(current_floor_width/2),int(current_floor_height/2)] # start pos always in the middle of the array
		generate_layout()
	load_layout()
	current_room = room_array[current_pos[0]][current_pos[1]]
	add_child(current_room)
	current_room.enter_room(0)
	$Minimap.load_minimap(room_array, current_floor, dungeon_settings.total_floor_count)
	$Minimap.update_minimap(current_pos)
	player.find_child("ElevatorNode").current_room_tilemap = current_room.find_child("TileMap")
	player.taking_damage.connect(add_damage_taken)
	
	var item_giver: ItemGiver = player.find_child("ItemGiver")
	if current_floor == 0 && item_giver != null:
		item_giver.give_items()
	
	player.current_flask_uses = player.total_flask_uses
	player.flask_update.emit()
	
	play_background_sound()

func _on_animation_player_animation_finished(anim_name):
	# starts fade in animation when fade out animation ends
	# and loads and prepares the new room
	if anim_name == "fade_out":
		remove_child(current_room)
		current_room = new_room
		add_child(current_room)
		current_room.enter_room(_temp_exit_pos)
		$Minimap.update_minimap(current_pos)
		current_room.z_index = 0
		player.find_child("ElevatorNode").current_room_tilemap = current_room.find_child("TileMap") 
		$ColorRect/AnimationPlayer.play("fade_in")
	# unpauses game after fade in animation
	elif anim_name == "fade_in":
		get_tree().paused = false
		room_changed.emit()
	
#################### Functions ####################


func set_rng(seed: String):
	seeded_rng = RandomNumberGenerator.new()
	seeded_rng.seed = hash(seed)
	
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
	dir = DirAccess.open(dungeon_settings.room_path + "/StartRooms")
	files = dir.get_files()
	start_room_count = files.size()
	
	
	
	
# Called when room is changed.
# Connected to all Exits of the current Room
# changes current positon abd loads in the new room

func change_room(exit_pos):
	get_tree().paused = true
	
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
	new_room = room_array[current_pos[0]][current_pos[1]]
	new_room.z_index = -10
	$ColorRect/AnimationPlayer.play("fade_out")
	

# Called when floor is exited.
# Connected to floor exits of the current Room
func exit_floor():
	if current_floor < dungeon_settings.total_floor_count-1:
		current_floor = current_floor + 1
		layout_array.clear()
		dungeon_array.clear()
		for arr in room_array:
			for room in arr:
				if room != null:
					room.queue_free()
		_ready()
		floor_changed.emit()
	else:
		if dungeon_settings.dungeon_name == "FinalBoss":
			var save_system: SaveSystem = get_tree().get_first_node_in_group("SaveSystem")
			save_system.current_save.finished_finalboss = true
			
		elif dungeon_settings.dungeon_name == "Tutorial":
			var save_system: SaveSystem = get_tree().get_first_node_in_group("SaveSystem")
			save_system.current_save.finished_tutorial = true
		var exit_menu = load("res://ui/Menus/DungeonExitMenu/DungeonExitMenu.tscn").instantiate()
		add_child(exit_menu)
		get_tree().paused = true
	player.current_flask_uses = player.total_flask_uses
	player.flask_update.emit()

# loads room at pos and sets the correct exits
func load_room(pos) -> Room:
	if layout_array[pos[0]][pos[1]] == Room.RoomTypes.EMPTY:
		return null
	var room : Room = load(dungeon_settings.room_path + get_folder_path(pos,0,0) + str(dungeon_array[pos[0]][pos[1]]) + ".tscn").instantiate()
	room.y_sort_enabled = true
	room.room_type = layout_array[pos[0]][pos[1]]		
	room.is_cleared = false
	room.is_visited = false
	if room.room_type == Room.RoomTypes.ITEM:
		var item_statue :ItemStatue = load("res://levels/LevelObjects/ItemStatue/ItemStatue.tscn").instantiate()
		item_statue.items.append(load(get_random_item()))
		item_statue.items.append(load(get_random_item()))
		item_statue.items.append(load(get_random_item()))
		room.item_statue = item_statue
	if check_room_above(pos):
		room.top_exit_type = layout_array[pos[0] - 1 ][pos[1]]
	else:
		room.top_exit_type = Room.RoomTypes.EMPTY
	# if there is a room below
	if check_room_below(pos):
		room.bot_exit_type = layout_array[pos[0] + 1 ][pos[1]]
	else:
		room.bot_exit_type = Room.RoomTypes.EMPTY
	# if there is a room left
	if check_room_left(pos):
		room.left_exit_type = layout_array[pos[0]][pos[1] - 1]
	else:
		room.left_exit_type = Room.RoomTypes.EMPTY
	# if there is a room right
	if check_room_right(pos):
		room.right_exit_type = layout_array[pos[0]][pos[1]+1]
	else:
		room.right_exit_type = Room.RoomTypes.EMPTY
	return room

# functions to check if a room is next to the current room
func check_room_above(pos):
	return pos[0] > 0 && dungeon_array[pos[0] - 1 ][pos[1]] != null

func check_room_below(pos):
	return pos[0] < dungeon_array.size() - 1  && dungeon_array[pos[0] + 1 ][pos[1]] != null

func check_room_left(pos):
	return pos[1] > 0 && dungeon_array[pos[0]][pos[1] - 1 ] != null

func check_room_right(pos):
	return pos[1] < dungeon_array[0].size() - 1  && dungeon_array[pos[0]][pos[1] + 1 ] != null

func get_folder_path(pos,x_offset : int, y_offset : int):
	match layout_array[pos[0] + x_offset ][pos[1] + y_offset]:
			Room.RoomTypes.BASIC:
				return "/BasicRooms/Room"
			Room.RoomTypes.BOSS:
				return "/BossRooms/BossRoom"
			Room.RoomTypes.ITEM:
				return "/ItemRooms/ItemRoom"
			Room.RoomTypes.START:
				return "/StartRooms/StartRoom"
	return ""
	
func room_cleared():
	current_room.room_cleared()

#generates a randomized layout for the dungeon with a starting room, item room, boss room and basic rooms
func generate_layout():
	layout_array = []
	for i in range(current_floor_width):
		layout_array.append([])
		for j in current_floor_height:
			layout_array[i].append(Room.RoomTypes.EMPTY)
	layout_array[current_pos[0]][current_pos[1]] = Room.RoomTypes.START
	for i in current_room_count - 1:
		add_room(Room.RoomTypes.BASIC)
	add_room(Room.RoomTypes.BOSS)
	add_room(Room.RoomTypes.ITEM)
	print_2D_array(layout_array)
	
	fill_random_rooms()
	print(dungeon_array)

#assigns a random room to each position in the dungeons from the available pool for each room type
func fill_random_rooms():
	dungeon_array = []
	for i in range(current_floor_width):
		dungeon_array.append([])
		for j in current_floor_height:
			if layout_array[i][j] == Room.RoomTypes.BASIC:
				dungeon_array[i].append(seeded_rng.randi_range(1,basic_room_count))
			elif layout_array[i][j] == Room.RoomTypes.BOSS:
				if current_floor < dungeon_settings.total_floor_count-1:
					dungeon_array[i].append(seeded_rng.randi_range(2,boss_room_count))
				else:
					dungeon_array[i].append(1)
			elif layout_array[i][j] == Room.RoomTypes.ITEM:
				dungeon_array[i].append(seeded_rng.randi_range(1,item_room_count))
				
			elif layout_array[i][j] == Room.RoomTypes.START:
				dungeon_array[i].append(seeded_rng.randi_range(1,start_room_count))
			else:
				dungeon_array[i].append(null)

#used to generate a dungeon layout with fixed positions and room types
func generate_fixed_layout(dungeon_name):
	layout_array = []
	var room_ids = []
	for i in range(current_floor_width):
		layout_array.append([])
		room_ids.append([])
		for j in current_floor_height:
			layout_array[i].append(Room.RoomTypes.EMPTY)
			room_ids[i].append(1)
	if (dungeon_name == "Tutorial"):
		current_pos = [2,0]
		layout_array[2][0] = Room.RoomTypes.START
		layout_array[1][0] = Room.RoomTypes.BASIC
		room_ids[1][0] = 2
		layout_array[1][1] = Room.RoomTypes.BASIC
		layout_array[0][1] = Room.RoomTypes.BOSS
	elif dungeon_name == "FinalBoss":
		print("loaded")
		current_pos = [0,0]
		layout_array[0][0] = Room.RoomTypes.BOSS
	fill_fixed_rooms(room_ids)

#assigns a fixed room to each position in the dungeon
func fill_fixed_rooms(room_ids):
	dungeon_array = []
	for i in range(current_floor_width):
		dungeon_array.append([])
		for j in current_floor_height:
			if layout_array[i][j] == Room.RoomTypes.BASIC:
				dungeon_array[i].append(room_ids[i][j])
			elif layout_array[i][j] == Room.RoomTypes.BOSS:
				dungeon_array[i].append(room_ids[i][j])
			elif layout_array[i][j] == Room.RoomTypes.ITEM:
				dungeon_array[i].append(room_ids[i][j])
			elif layout_array[i][j] == Room.RoomTypes.START:
				dungeon_array[i].append(room_ids[i][j])
			else:
				dungeon_array[i].append(null)

func add_room(room_type : Room.RoomTypes):
	var possible_rooms = get_possible_rooms()
	var random_room = possible_rooms[seeded_rng.randi_range(0,possible_rooms.size()-1)]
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
	var neighbour
	if i < current_floor_width - 1:
		neighbour = layout_array[i + 1][j]
		if neighbour == Room.RoomTypes.BASIC || neighbour == Room.RoomTypes.START:
			neighbours += 1
		elif neighbour == Room.RoomTypes.BOSS:
			neighbour += 2
			
	if i > 0:	
		neighbour = layout_array[i - 1][j]
		if neighbour == Room.RoomTypes.BASIC || neighbour == Room.RoomTypes.START:
			neighbours += 1
		elif neighbour == Room.RoomTypes.BOSS:
			neighbour += 2
			
	if j < current_floor_height - 1:
		neighbour = layout_array[i][j + 1]
		if neighbour == Room.RoomTypes.BASIC || neighbour == Room.RoomTypes.START:
			neighbours += 1
		elif neighbour == Room.RoomTypes.BOSS:
			neighbour += 2
			
	if j > 0:	
		neighbour = layout_array[i][j - 1]
		if neighbour == Room.RoomTypes.BASIC || neighbour == Room.RoomTypes.START:
			neighbours += 1
		elif neighbour == Room.RoomTypes.BOSS:
			neighbour += 2
	return neighbours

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
			elif array[i][j] == Room.RoomTypes.START:
				stri += "S"
			else:
				stri += "O"
		print(stri)

func load_layout():
	room_array = []
	for i in layout_array.size():
		room_array.append([])
		for j in layout_array[0].size():
			var pos = [i,j]
			room_array[i].append(load_room(pos))

func add_damage_dealt(dmg:float, enemy: Enemy, source):
	damage_dealt += dmg

func add_kill():
	total_kills += 1
	
func add_damage_taken(dmg:float):
	damage_taken += dmg

func add_materials_collected(amount:int):
	materials_collected += amount

func get_random_item()-> String:
	var item_rng = seeded_rng.randi_range(0, dungeon_settings.get_current_rarity_count(current_floor))
	var common_count = dungeon_settings.get_current_common_count(current_floor)
	var uncommon_count = dungeon_settings.get_current_uncommon_count(current_floor)
	var rare_count = dungeon_settings.get_current_rare_count(current_floor)
	var legendary_count = dungeon_settings.get_current_legendary_count(current_floor)
	if item_rng < common_count:
		return  get_random_item_from_folder("res://items/commonItems/")
	elif item_rng < common_count + uncommon_count:
		return  get_random_item_from_folder("res://items/uncommonItems/")
	elif item_rng < common_count + uncommon_count + rare_count:
		return  get_random_item_from_folder("res://items/rareItems/")
	elif item_rng <+ common_count + uncommon_count + rare_count + legendary_count:
		return  get_random_item_from_folder("res://items/legendaryItems/")
	return get_random_item_from_folder("res://items/commonItems/")

func get_random_item_from_folder(path: String):
	var dir = DirAccess.open(path)
	var files = dir.get_files()
	var item_count = files.size()
	var rng = seeded_rng.randi_range(0,item_count - 1)
	print(path+files[rng])
	return path + files[rng]

func play_background_sound():
	var sound: AudioStream
	match (dungeon_settings.dungeon_name):
		"Test Dungeon", "River Dungeon":
			sound = preload("res://sounds/ambience/river_ambience.wav")
		"Forest Dungeon":
			sound = preload("res://sounds/ambience/forest_ambience.wav")
		"Swamp Dungeon":
			sound = preload("res://sounds/ambience/swamp_ambience.wav")
		"Cliff Dungeon":
			sound = preload("res://sounds/ambience/cliff_ambience.wav")
		"Volcano Dungeon":
			sound = preload("res://sounds/ambience/volcano_ambience.wav")
	$AudioStreamPlayer.stream = sound
	$AudioStreamPlayer.volume_db = -10.0
	$AudioStreamPlayer.play()
