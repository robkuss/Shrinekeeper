extends Node2D
@onready var item_handler: ItemHandler = get_tree().get_first_node_in_group("Player").find_child("ItemHandler")
@onready var dungeon = get_tree().root.get_node("Main/Dungeon")
@onready var option_1 = $VBoxContainer/HBoxContainer/Option1
@onready var option_2 = $VBoxContainer/HBoxContainer/Option2
@onready var option_3 = $VBoxContainer/HBoxContainer/Option3



var common_folder = "res://items/commonItems/"
var uncommon_foler = "res://items/uncommonItems/"
var rare_foler = "res://items/rareItems/"
var legendary_foler = "res://items/legendaryItems/"
	
func _ready():
	option_1.load_item(get_random_item())
	option_2.load_item(get_random_item())
	option_3.load_item(get_random_item())

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _on_skip_button_button_up():
	print("skip")
	get_tree().paused = false
	queue_free()


func _on_option_1_option_pressed():
	print("option1")
	item_handler.equip_item(option_1.item)
	get_tree().paused = false
	queue_free()


func _on_option_2_option_pressed():
	print("option2")
	item_handler.equip_item(option_2.item)
	get_tree().paused = false
	queue_free()


func _on_option_3_option_pressed():
	print("option3")
	item_handler.equip_item(option_3.item)
	get_tree().paused = false
	queue_free()

func get_random_item()-> String:
	var item_rng = randi_range(0, dungeon.dungeon_settings.get_current_rarity_count(dungeon.current_floor))
	var common_count = dungeon.dungeon_settings.get_current_common_count(dungeon.current_floor)
	var uncommon_count = dungeon.dungeon_settings.get_current_uncommon_count(dungeon.current_floor)
	var rare_count = dungeon.dungeon_settings.get_current_rare_count(dungeon.current_floor)
	var legendary_count = dungeon.dungeon_settings.get_current_legendary_count(dungeon.current_floor)
	if item_rng < common_count:
		return  get_random_item_from_folder(common_folder)
	elif item_rng < common_count + uncommon_count:
		return  get_random_item_from_folder(uncommon_foler)
	elif item_rng < common_count + uncommon_count + rare_count:
		return  get_random_item_from_folder(rare_foler)
	elif item_rng < common_count + uncommon_count + rare_count + legendary_count:
		return  get_random_item_from_folder(legendary_foler)
	return ""

func get_random_item_from_folder(path: String):
	var dir = DirAccess.open(path)
	var files = dir.get_files()
	var item_count = files.size()
	var rng = randi_range(0,item_count - 1)
	print(path+files[rng])
	return path + files[rng]
	

