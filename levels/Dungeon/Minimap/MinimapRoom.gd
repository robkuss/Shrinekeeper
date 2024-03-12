extends Node2D
class_name MinimapRoom

var room:Room
@export var basic_color = Color.GRAY
@export var boss_color = Color.DARK_RED
@export var item_color = Color.GOLD
@export var start_color = Color.SEA_GREEN
# Called when the node enters the scene tree for the first time.
func _ready():
	if room.top_exit_type == Room.RoomTypes.EMPTY:
		$Room/TopExit.visible = false
	if room.bot_exit_type == Room.RoomTypes.EMPTY:
		$Room/BotExit.visible = false
	if room.left_exit_type == Room.RoomTypes.EMPTY:
		$Room/LeftExit.visible = false
	if room.right_exit_type == Room.RoomTypes.EMPTY:
		$Room/RightExit.visible = false
	
	match (room.room_type):
		Room.RoomTypes.BASIC:
			set_room_color(basic_color)
		Room.RoomTypes.BOSS:
			set_room_color(boss_color)
		Room.RoomTypes.ITEM:
			set_room_color(item_color)
		Room.RoomTypes.START:
			set_room_color(start_color)
	
func set_room_color(new_color:Color):
	$Room.color = new_color
	$Room/TopExit.color = new_color
	$Room/BotExit.color = new_color
	$Room/LeftExit.color = new_color
	$Room/RightExit.color = new_color


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
