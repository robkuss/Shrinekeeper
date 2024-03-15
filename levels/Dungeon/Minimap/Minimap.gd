extends Node2D
@export var reveal_map: bool = false
var room_pre = preload("res://levels/Dungeon/Minimap/MinimapRoom.tscn")
var room_size = 12
var minimap_array: Array
var map_room_size = 5
var new_pos = Vector2i(30,30)
var current_pos : Array
var is_expanded = false

var minimap_size = Vector2(60,60)
var maximap_size = Vector2(120,120)

func _process(delta):
	$CanvasLayer/Background/RoomContainer.position = $CanvasLayer/Background/RoomContainer.position.lerp(new_pos,delta*20)
func load_minimap(room_array, floor_number:int, total_floor_number: int):
	for node in $CanvasLayer/Background/RoomContainer.get_children():
		node.queue_free()
		
	minimap_array = []
	for i in room_array.size():
		minimap_array.append([])
		for j in room_array[i].size():
			var room: Room = room_array[i][j]
			if room != null:
				
				var room_obj: MinimapRoom = room_pre.instantiate()
				room_obj.position = Vector2(j * room_size,i * room_size)
				room_obj.room = room
				room_obj.visible = reveal_map
				minimap_array[i].append(room_obj)
				$CanvasLayer/Background/RoomContainer.add_child(room_obj)
			else:
				minimap_array[i].append(null)
	$CanvasLayer/FloorLabel.text = "Floor " + str(floor_number + 1) + " / " + str(total_floor_number)
func update_minimap(cur_pos):
	current_pos = cur_pos
	var center = minimap_size/2
	if is_expanded:
		center = maximap_size/2
	var current_cords = Vector2(room_size * current_pos[1],room_size * current_pos[0])
	new_pos = center - current_cords
	minimap_array[current_pos[0]][current_pos[1]].visible = true

func _input(event):
	if event.is_action_pressed("openMap"):
		trigger_map()
		
		

func trigger_map():
	if is_expanded:
		$CanvasLayer/AnimationPlayer.play_backwards("open_map")
		$CanvasLayer/InteractionSymbol.visible = true
		$CanvasLayer/Background/CloseButton.visible = false
	else:
		$CanvasLayer/AnimationPlayer.play("open_map")
		$CanvasLayer/InteractionSymbol.visible = false
		$CanvasLayer/Background/CloseButton.visible = true
	is_expanded = !is_expanded
	update_minimap(current_pos)	
		
func _on_interaction_symbol_button_pressed():
	trigger_map()




func _on_close_button_button_pressed():
	trigger_map()
