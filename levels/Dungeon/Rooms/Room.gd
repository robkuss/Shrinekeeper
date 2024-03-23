class_name Room extends Node2D

# just check the marks in the editor and the exits will spawn on its own
var goal: Goal
@export var room_type : Room.RoomTypes = RoomTypes.BASIC
@export_group("Exits")
@export var top_exit_type : Room.RoomTypes
@export var bot_exit_type :  Room.RoomTypes
@export var left_exit_type :  Room.RoomTypes
@export var right_exit_type :  Room.RoomTypes



var top_exit_pos
var bot_exit_pos
var left_exit_pos
var right_exit_pos


var top_exit
var left_exit
var bot_exit
var right_exit

var exit_path = "res://levels/LevelObjects/Exit/Exit.tscn"
var floor_exit_path = "res://levels/LevelObjects/FloorExit/FloorExit.tscn"
var materials = preload("res://items/materials/material.tscn")

var is_cleared = false
var is_visited = false
var item_statue: ItemStatue
@onready var dungeon_settings: DungeonSettings = get_tree().root.get_node("Main/Dungeon").dungeon_settings

@onready var player = get_tree().get_first_node_in_group("Player")

enum RoomTypes {BASIC, BOSS, ITEM, START, EMPTY}

func _ready():
	# load goal
	for c in get_children():
		if c is Goal:
			goal = c
			break
	goal.room_cleared.connect(get_tree().get_root().get_node("Main/Dungeon").room_cleared)
	goal.y_sort_enabled = true
	# set the positions of the exits
	var view_port_x = get_viewport_rect().size.x
	var view_port_y = get_viewport_rect().size.y

	top_exit_pos = Vector2(view_port_x / 2, view_port_y / 38)
	bot_exit_pos = Vector2(view_port_x / 2, view_port_y - view_port_y / 38)
	left_exit_pos = Vector2(view_port_x / 48, view_port_y / 2)
	right_exit_pos = Vector2(view_port_x - view_port_x / 48, view_port_y / 2)
	
	# spawn the exits if the bool is set
	if top_exit_type != Room.RoomTypes.EMPTY:
		top_exit = load(exit_path).instantiate()
		top_exit.position = top_exit_pos
		top_exit.exit_pos = Exit.ExitPosition.TOP
		top_exit.exit_type = top_exit_type
		top_exit.set_process(false)
		add_child(top_exit)
	if left_exit_type != Room.RoomTypes.EMPTY:
		left_exit = load(exit_path).instantiate()
		left_exit.position = left_exit_pos
		left_exit.exit_pos = Exit.ExitPosition.LEFT
		left_exit.exit_type = left_exit_type
		left_exit.set_process(false)
		add_child(left_exit)
	if bot_exit_type != Room.RoomTypes.EMPTY:
		bot_exit = load(exit_path).instantiate()
		bot_exit.position = bot_exit_pos
		bot_exit.exit_pos = Exit.ExitPosition.BOT
		bot_exit.exit_type = bot_exit_type
		bot_exit.set_process(false)
		add_child(bot_exit)
	if right_exit_type != Room.RoomTypes.EMPTY:
		right_exit = load(exit_path).instantiate()
		right_exit.position = right_exit_pos
		right_exit.exit_pos = Exit.ExitPosition.RIGHT
		right_exit.exit_type = right_exit_type
		right_exit.set_process(false)
		add_child(right_exit)
		pass
		
func _process(delta):
	var audio_player = get_parent().get_node("AudioStreamPlayer")
	if (!audio_player.is_playing()):
		audio_player.play()

#called when room is entered
func enter_room(exit_position):
	if player != null:
		match exit_position:
			Exit.ExitPosition.BOT:
				player.position = top_exit_pos + Vector2(0,32)
			Exit.ExitPosition.TOP:
				player.position = bot_exit_pos + Vector2(0,-32)
			Exit.ExitPosition.LEFT:
				player.position = right_exit_pos + Vector2(-32,0)
			Exit.ExitPosition.RIGHT:
				player.position = left_exit_pos + Vector2(+32,0)
	is_visited = true

func room_cleared():
	if top_exit_type != Room.RoomTypes.EMPTY:
			top_exit.activate()
	if bot_exit_type != Room.RoomTypes.EMPTY:
			bot_exit.activate()
	if left_exit_type != Room.RoomTypes.EMPTY:
			left_exit.activate()
	if right_exit_type != Room.RoomTypes.EMPTY:
			right_exit.activate()
	if room_type == RoomTypes.BOSS:
		boss_cleared()
	elif room_type == RoomTypes.ITEM:
		item_room_cleared()
	elif room_type == RoomTypes.BASIC:
		basic_room_cleared()
	is_cleared = true
	
func boss_cleared():
	var floor_exit = load(floor_exit_path).instantiate()
	spawn_materials(dungeon_settings.boss_room_amount)
	var screen_size = get_viewport_rect().size
	floor_exit.position = Vector2(screen_size.x / 2, screen_size.y / 2)
	add_child(floor_exit)
	
func item_room_cleared():
	var screen_size = get_viewport_rect().size
	item_statue.position = Vector2(screen_size.x / 2, screen_size.y / 2)
	add_child(item_statue)
	pass

func basic_room_cleared():
	spawn_materials(dungeon_settings.basic_room_amount)
	pass

func spawn_materials(amount: int):
	var materials_obj = materials.instantiate()
	materials_obj.amount = amount
	var screen_size = get_viewport_rect().size
	materials_obj.position = Vector2(screen_size.x / 2, screen_size.y / 2)
	add_child(materials_obj)
