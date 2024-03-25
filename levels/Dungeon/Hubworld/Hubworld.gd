extends Node2D
class_name HubWorld

@onready var player = get_tree().get_first_node_in_group("Player")

# Called when the node enters the scene tree for the first time.
func _ready():
	player.find_child("ElevatorNode").current_room_tilemap = find_child("TileMap")
	var anim_player : AnimationPlayer = player.find_child("AnimationPlayer")
	if (anim_player as AnimationPlayer).has_animation("RESET"):
		anim_player.play("RESET")

func _process(delta):
	if (!$AudioStreamPlayer.is_playing()):
		$AudioStreamPlayer.play()
	if (!$RiverSoundPlayer.is_playing()):
		$RiverSoundPlayer.play()
