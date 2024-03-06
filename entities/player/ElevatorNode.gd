extends Node
class_name ElevatorNode
var current_room_tilemap : TileMap:
	set(value):
		current_room_tilemap = value
		layers = current_room_tilemap.get_layers_count()
var player : Player
var layers: int
var normal_layer = 3
var bridge_layer = 8
# Called when the node enters the scene tree for the first time.
func _ready():
	player = find_parent("Player")
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	var is_on_bridge = check_for_bridge()
	set_player_layer(normal_layer, !is_on_bridge)
	set_player_layer(bridge_layer, is_on_bridge)
	pass
	
func check_for_bridge():
	if current_room_tilemap != null:
		var tile_coords = current_room_tilemap.local_to_map(player.find_child("CollisionShape2D").global_position)
		for layer in layers:
			var tile_data = current_room_tilemap.get_cell_tile_data(layer, tile_coords)
			if tile_data && tile_data.get_custom_data("on_bridge"):
				return true
	return false

func set_player_layer(layer: int, value: bool):
	player.set_collision_layer_value(layer,value)
	player.set_collision_mask_value(layer,value)
