extends State

var element
var markers: Array[Marker2D]
var marker_index = 0;
var index_direction = 1;


func enter():
	element = get_parent().get_element()
	load_marker()
	if element == null:
		var anim_name: String = "single_mode_enraged" if get_parent().rage_mode  else "single_mode"
		%AnimatedSprite2D.play(anim_name)
	else:
		var anim_name: String = "multi_mode_" + Elements.get_element_string(element).to_lower() if get_parent().rage_mode else "multi_mode_" + Elements.get_element_string(element).to_lower() + "_enraged"
		%AnimatedSprite2D.play(anim_name)
	
func update():
	enemy.move(get_vector_to_marker().normalized())
	if get_vector_to_marker().length() < 5:
		get_next_index()
	
func exit():
	print("exit")
	pass

func load_marker():
	var node_name: String
	if element != null:
		node_name = Elements.get_element_string(element).to_lower() + "_marker"
	else:
		node_name = "neutral_marker"
	var node = find_child(node_name)
	marker_index = 0
	index_direction = 1
	markers.append_array(node.get_children())
	print(markers.front().global_position)
	
func get_next_index():
	marker_index += index_direction
	print(marker_index)
	print(markers.size())
	if index_direction == 1 && marker_index == markers.size() - 1 :
		index_direction = -1
	if index_direction == -1 && marker_index == 0 :
		index_direction = 1
		
func get_vector_to_marker():
	var direction = (markers[marker_index].position - enemy.position)
	return direction
