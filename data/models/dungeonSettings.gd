class_name DungeonSettings extends Resource
@export var dungeon_name: String
@export var preview: Texture2D
@export var is_locked: bool
@export var is_cleared = false
@export var unlocks: DungeonSettings
@export var enemy_strength_mult: float = 1

@export_category("Floor Settings")
@export var total_floor_count = 5
@export var start_room_count = 7
@export var room_increase: float = 2
@export var room_path : String

@export_category("Item Chance Settings")
@export var common_start_chance = 80
@export var uncommon_start_chance = 20
@export var rare_start_chance = 0
@export var legendary_start_chance = 0

@export var common_chance_grow = 0
@export var uncommon_chance_grow = 15
@export var rare_chance_grow = 10
@export var legendary_chance_grow = 5

@export_category("Material Drop Settings")
@export var basic_room_amount = 100
@export var boss_room_amount = 150


func get_current_floor_width(current_floor: int):
	return int(pow(get_current_room_count(current_floor), 1.0/2.0)*2) + 1

func get_current_floor_height(current_floor: int):
	return int(pow(get_current_room_count(current_floor), 1.0/2.0)*2) + 1

func get_current_room_count(current_floor: int):
	return start_room_count + current_floor * room_increase

func get_current_common_count(current_floor: int):
	return common_start_chance + (current_floor * common_chance_grow)
	
func get_current_uncommon_count(current_floor: int):
	return uncommon_start_chance + (current_floor * uncommon_chance_grow)

func get_current_rare_count(current_floor: int):
	return rare_start_chance + (current_floor * rare_chance_grow)

func get_current_legendary_count(current_floor: int):
	return legendary_start_chance + (current_floor * legendary_chance_grow)

func get_current_rarity_count(current_floor: int):
	return get_current_common_count(current_floor) + get_current_uncommon_count(current_floor) + get_current_rare_count(current_floor) + get_current_legendary_count(current_floor)

func set_locked(locked: bool):
	is_locked = locked
