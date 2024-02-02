class_name Exit extends Node2D

@export var next_room : String
@export var exit_pos : ExitPosition
var is_active = false
enum ExitPosition {TOP,BOT,LEFT,RIGHT}

signal change_room(next_room_path,exit_pos)
# Called when the node enters the scene tree for the first time.
func _ready():
	change_room.connect(get_tree().get_root().get_node("Main/Dungeon").change_room)
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
	

func _on_area_2d_body_entered(body):
	if body.name == "Player" && is_active:
		$InteractionSymbol.visible = true
		body.interact.connect(exit)


func _on_area_2d_body_exited(body):
	if body.name == "Player" && is_active:
		$InteractionSymbol.visible = false
		body.interact.disconnect(exit)

func exit():
	change_room.emit(next_room, exit_pos)
	
func activate():
	is_active = true
	$ExitSprite/AnimationPlayer.play("activate")

func deactivate():
	is_active = false
	$ExitSprite/AnimationPlayer.play("deactivate")
	
