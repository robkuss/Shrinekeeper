extends Control

var room_pre = preload("res://levels/Dungeon/Minimap/MinimapRoom.tscn")
var room_size = 12
var minimap_array: Array
var map_room_size = 5
var new_pos = Vector2i(0,0)
var minimap_size = Vector2i(60,60)
@onready var minimap_pos = Vector2i(get_viewport_rect().size.x - minimap_size.x -4, 4)
var maximap_size = Vector2i(180,180)
var current_pos : Array
var is_expanded = false
@onready var maximap_pos = Vector2i(get_viewport_rect().size.x/2 - maximap_size.x/2,get_viewport_rect().size.y/2 - maximap_size.y/2)

func _process(delta):
	$RoomContainer.position = $RoomContainer.position.lerp(new_pos,delta*20)
func load_minimap(room_array):
	for node in $RoomContainer.get_children():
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
				room_obj.visible = false
				minimap_array[i].append(room_obj)
				$RoomContainer.add_child(room_obj)
			else:
				minimap_array[i].append(null)

func update_minimap(cur_pos):
	current_pos = cur_pos
	var center = size/2	
	var current_cords = Vector2(room_size * current_pos[1],room_size * current_pos[0])
	new_pos = center - current_cords
	minimap_array[current_pos[0]][current_pos[1]].visible = true

func _input(event):
	if event.is_action_pressed("openMap"):
		if is_expanded:
			size = minimap_size
			position = minimap_pos
			$Background.size = minimap_size
			$Background/PlayerCircle.position = $Background.size/2 - $Background/PlayerCircle.size/2
			update_minimap(current_pos)
		else:
			size = maximap_size
			position = maximap_pos
			$Background.size = maximap_size
			$Background/PlayerCircle.position = $Background.size/2 - $Background/PlayerCircle.size/2
			update_minimap(current_pos)
		
		is_expanded = !is_expanded
		
		
