extends Node2D

@onready var player = get_tree().get_first_node_in_group("Player")

# Called when the node enters the scene tree for the first time.
func _ready():
	player.find_child("ElevatorNode").current_room_tilemap = find_child("TileMap")
	#player.reset_temp_stats()
	player.reset_elements()
	player.find_child("AnimationPlayer").play("RESET")

