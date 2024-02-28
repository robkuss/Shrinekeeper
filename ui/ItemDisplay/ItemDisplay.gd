extends Control
var menu_is_open = false
var closed_position = Vector2(619,316)
var open_position = Vector2(203, 316)
var new_position
var item_texture = preload("res://ui/ItemDisplay/item_texture.tscn")
@onready var item_handler: ItemHandler = get_tree().get_first_node_in_group("Player").find_child("ItemHandler")
# Called when the node enters the scene tree for the first time.
func _ready():
	item_handler.item_equipped.connect(add_item)
	item_handler.item_unequipped.connect(reload_items)
	new_position = position
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	position = position.lerp(new_position,delta*5)


func _on_arrow_button_pressed():
	trigger_menu()

func trigger_menu():
	reload_items()
	if menu_is_open:
		new_position = closed_position
	else:
		new_position = open_position
	menu_is_open = !menu_is_open
	$Background/HBoxContainer/Arrow.flip_h = !$Background/HBoxContainer/Arrow.flip_h

func _input(event):
	if event.is_action_pressed("openInventory"):
		trigger_menu()

func add_item(item: InRunItem):
	var item_texture_obj = item_texture.instantiate()
	item_texture_obj.texture = item.sprite
	item_texture_obj.find_child("Label").text = item.item_name
	$Background/HBoxContainer/ScrollContainer/Items.add_child(item_texture_obj)

func reload_items():
	for n in $Background/HBoxContainer/ScrollContainer/Items.get_children():
		$Background/HBoxContainer/ScrollContainer/Items.remove_child(n)
		n.queue_free()
	for item in item_handler.items:
		print(item.item_name)
		add_item(item)


func _on_button_button_down():
	trigger_menu()
