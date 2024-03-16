extends Control
var menu_is_open = false
var closed_position = Vector2(619,316)
var open_position = Vector2(203, 316)
var new_position
var flying_items : Array[TextureRect]
var item_texture = preload("res://ui/ItemDisplay/item_texture.tscn")
@onready var item_handler: ItemHandler = get_tree().get_first_node_in_group("Player").find_child("ItemHandler")
# Called when the node enters the scene tree for the first time.
func _ready():
	item_handler.item_equipped.connect(add_item)
	item_handler.item_unequipped.connect(remove_item)
	new_position = position
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	position = position.lerp(new_position,delta*5)
	for flying_item in flying_items:
		flying_item.global_position = flying_item.global_position.lerp(global_position,delta*3)
		if flying_item.global_position.distance_to(global_position) < 32:
			$AnimationPlayer.play("blink")
			flying_items.erase(flying_item)
			flying_item.queue_free()

func _on_arrow_button_pressed():
	trigger_menu()

func trigger_menu():
	if menu_is_open:
		new_position = closed_position
		if !new_item_exists():
			$InteractionSymbol.stop_anim()
	else:
		new_position = open_position
	menu_is_open = !menu_is_open
	$Background/HBoxContainer/Arrow.flip_h = !$Background/HBoxContainer/Arrow.flip_h

func _input(event):
	if event.is_action_pressed("openInventory"):
		trigger_menu()

func add_item(inv_item, is_new : bool = true):
	var cur_item = get_item(inv_item)
	if  cur_item == null:
		var item_texture_obj = item_texture.instantiate()
		item_texture_obj.item = inv_item
		if is_new && !menu_is_open:
			$InteractionSymbol.start_anim()
			item_texture_obj.is_new = true
		$Background/HBoxContainer/ScrollContainer/Items.add_child(item_texture_obj)
	else:
		cur_item.item.amount += 1
		cur_item.update_amount()
	
	var flying_item = TextureRect.new()
	flying_item.z_index = 15
	flying_items.append(flying_item)
	flying_item.global_position = get_viewport_rect().size / 2.
	flying_item.texture = inv_item.item.sprite
	get_tree().root.get_node("Main").add_child(flying_item)
	
func remove_item(item: InRunItem):
	for n in $Background/HBoxContainer/ScrollContainer/Items.get_children():
		if n.item.item == item:
			n.remove()

func reload_items():
	for n in $Background/HBoxContainer/ScrollContainer/Items.get_children():
		$Background/HBoxContainer/ScrollContainer/Items.remove_child(n)
		n.queue_free()
	for item in item_handler.items:
		add_item(item, false)

func get_item(inv_item):
	for texture in $Background/HBoxContainer/ScrollContainer/Items.get_children():
		if texture.item.item.item_name == inv_item.item.item_name:
			return texture
	return null
	
func _on_button_button_down():
	trigger_menu()

func new_item_exists() -> bool: 
	for texture in $Background/HBoxContainer/ScrollContainer/Items.get_children():
		if texture.is_new == true:
			return true
	return false


func _on_interaction_symbol_button_pressed():
	trigger_menu()
