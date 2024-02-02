class_name Room extends Node2D

# just check the marks in the editor and the exits will spawn on its own
@export var goal: Node
@export_group("Exits")
@export var has_top_exit : bool
@export var has_bot_exit : bool
@export var has_left_exit : bool
@export var has_right_exit : bool

#paths to the rooms the exits lead
@export_group("Exit paths")
@export var top_exit_path : String = "res://levels/Dungeon/Rooms/Room1.tscn"
@export var bot_exit_path : String = "res://levels/Dungeon/Rooms/Room1.tscn"
@export var left_exit_path : String = "res://levels/Dungeon/Rooms/Room1.tscn"
@export var right_exit_path : String = "res://levels/Dungeon/Rooms/Room1.tscn"

var top_exit_pos
var bot_exit_pos
var left_exit_pos
var right_exit_pos


var top_exit
var left_exit
var bot_exit
var right_exit

var exit_path = "res://levels/Dungeon/Exit/Exit.tscn"

var is_cleared = false


func _ready():
	# set the positions of the exits
	var view_port_x = get_viewport_rect().size.x
	var view_port_y = get_viewport_rect().size.y
 
	top_exit_pos = Vector2(view_port_x / 2, view_port_y / 8)
	bot_exit_pos = Vector2(view_port_x / 2, view_port_y - view_port_y / 8)
	left_exit_pos = Vector2(view_port_x / 14, view_port_y / 2)
	right_exit_pos = Vector2(view_port_x - view_port_x / 14, view_port_y / 2)
	
	# spawn the exits if the bool is set
	if has_top_exit:
		top_exit = load(exit_path).instantiate()
		top_exit.position = top_exit_pos
		top_exit.next_room = top_exit_path
		top_exit.exit_pos = Exit.ExitPosition.TOP
		top_exit.set_process(false)
		add_child(top_exit)
	if has_left_exit:
		left_exit = load(exit_path).instantiate()
		left_exit.position = left_exit_pos
		left_exit.next_room = left_exit_path
		left_exit.exit_pos = Exit.ExitPosition.LEFT
		left_exit.set_process(false)
		add_child(left_exit)
	if has_bot_exit:
		bot_exit = load(exit_path).instantiate()
		bot_exit.position = bot_exit_pos
		bot_exit.next_room = bot_exit_path
		bot_exit.exit_pos = Exit.ExitPosition.BOT
		bot_exit.set_process(false)
		add_child(bot_exit)
	if has_right_exit:
		right_exit = load(exit_path).instantiate()
		right_exit.position = right_exit_pos
		right_exit.next_room = right_exit_path
		right_exit.exit_pos = Exit.ExitPosition.RIGHT
		right_exit.set_process(false)
		add_child(right_exit)
		pass

#called when room is entered
func enter_room(exit_position):
	if !is_cleared:
		if has_top_exit:
			top_exit.deactivate()
		if has_bot_exit:
			bot_exit.deactivate()
		if has_left_exit:
			left_exit.deactivate()
		if has_right_exit:
			right_exit.deactivate()
	else:
		goal.queue_free()
		room_cleared()
	if $Player != null:
		match exit_position:
			Exit.ExitPosition.BOT:
				$Player.position = top_exit_pos
			Exit.ExitPosition.TOP:
				$Player.position = bot_exit_pos
			Exit.ExitPosition.LEFT:
				$Player.position = right_exit_pos
			Exit.ExitPosition.RIGHT:
				$Player.position = left_exit_pos

func room_cleared():
	is_cleared = true
	if has_top_exit:
		top_exit.activate()
	if has_bot_exit:
		bot_exit.activate()
	if has_left_exit:
		left_exit.activate()
	if has_right_exit:
		right_exit.activate()
	
