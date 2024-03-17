class_name Exit extends Node2D

@export var exit_pos : ExitPosition
@export var open_door : Texture
@export var closed_door : Texture
@export var open_door_gold : Texture
@export var closed_door_gold : Texture
@export var open_door_waveroom: Texture
@export var closed_door_waveroom : Texture

var is_active = false
var exit_type: Room.RoomTypes
enum ExitPosition {TOP,BOT,LEFT,RIGHT}

signal change_room(next_room_path,exit_pos)
# Called when the node enters the scene tree for the first time.
func _ready():
	match(exit_pos):
		ExitPosition.TOP:
			$ExitSprite.position.y = -10
			$InteractionSymbol.position.y = 0
		ExitPosition.BOT:
			$ExitSprite.rotation = PI
			$ExitSprite.position.y = 10
			$InteractionSymbol.position.y = -0
		ExitPosition.RIGHT:
			$ExitSprite.rotation = PI/2
			$ExitSprite.position.x = 10
			$InteractionSymbol.position.x = 0
		ExitPosition.LEFT:
			$ExitSprite.rotation = -PI/2
			$ExitSprite.position.x = -10
			$InteractionSymbol.position.x = -0
	change_room.connect(get_tree().get_root().get_node("Main/Dungeon").change_room)
	match exit_type:
		Room.RoomTypes.BASIC:
			$ExitSprite.texture = closed_door
		Room.RoomTypes.BOSS:
			$ExitSprite.texture = closed_door_waveroom
		Room.RoomTypes.ITEM:
			$ExitSprite.texture = closed_door_gold

func _on_area_2d_body_entered(body):
	if body.name == "Player" && is_active:
		$InteractionSymbol.visible = true
		body.interact.connect(exit)
		#exit()


func _on_area_2d_body_exited(body):
	if body.name == "Player" && is_active:
		$InteractionSymbol.visible = false
		body.interact.disconnect(exit)
		pass

func exit():
	change_room.emit(exit_pos)
	
func activate():
	is_active = true
	if exit_type == Room.RoomTypes.BASIC:
		$ExitSprite.texture = open_door
	elif exit_type == Room.RoomTypes.BOSS:
		$ExitSprite.texture = open_door_waveroom
	elif exit_type == Room.RoomTypes.ITEM:
		$ExitSprite.texture = open_door_gold
	elif exit_type == Room.RoomTypes.START:
		$ExitSprite.texture = open_door
	#$ExitSprite/AnimationPlayer.play("activate")

func deactivate():
	is_active = false
	if exit_type == Room.RoomTypes.BASIC:
		$ExitSprite.texture = closed_door
	elif exit_type == Room.RoomTypes.BOSS:
		$ExitSprite.texture = closed_door_waveroom
	elif exit_type == Room.RoomTypes.ITEM:
		$ExitSprite.texture = closed_door_gold
	elif exit_type == Room.RoomTypes.START:
		$ExitSprite.texture = closed_door
	#$ExitSprite/AnimationPlayer.play("deactivate")
	
