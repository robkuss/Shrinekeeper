class_name DungeonSettings extends Resource

@export var total_floor_count = 5
@export var start_room_count = 7
@export var room_increase = 2
@export var room_path : String

func get_current_floor_width(current_floor: int):
	return int(pow(get_current_room_count(current_floor), 1.0/2.0)*2)

func get_current_floor_height(current_floor: int):
	return int(pow(get_current_room_count(current_floor), 1.0/2.0)*2)

func get_current_room_count(current_floor: int):
	return start_room_count + current_floor * room_increase
