extends Node2D
@onready var item_handler: ItemHandler = get_tree().get_first_node_in_group("Player").find_child("ItemHandler")
@onready var dungeon = get_tree().root.get_node("Main/Dungeon")
@onready var option_1 = $VBoxContainer/HBoxContainer/Option1
@onready var option_2 = $VBoxContainer/HBoxContainer/Option2
@onready var option_3 = $VBoxContainer/HBoxContainer/Option3
var items: Array[InRunItem]

signal option_chosen

var common_folder = "res://items/commonItems/"
var uncommon_foler = "res://items/uncommonItems/"
var rare_foler = "res://items/rareItems/"
var legendary_foler = "res://items/legendaryItems/"

var ui_audio_player: AudioStreamPlayer
var big_button_sound = load("res://sounds/ui/big_button.wav")
var small_button_sound = load("res://sounds/ui/small_button.wav")
var menu_open_sound = load("res://sounds/ui/menu_open.wav")
	
func _ready():
	ui_audio_player = get_parent().get_parent().get_parent().get_node("UIAudioPlayer")
	ui_audio_player.stream = menu_open_sound
	ui_audio_player.play()
	
	option_1.load_item(items[0])
	option_2.load_item(items[1])
	option_3.load_item(items[2])

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _on_skip_button_button_up():
	ui_audio_player.stream = big_button_sound
	ui_audio_player.play()
	get_tree().paused = false
	queue_free()


func _on_option_1_option_pressed():
	ui_audio_player.stream = small_button_sound
	ui_audio_player.play()
	print("option1")
	item_handler.equip_item(option_1.item)
	option_chosen.emit()
	get_tree().paused = false
	queue_free()


func _on_option_2_option_pressed():
	ui_audio_player.stream = small_button_sound
	ui_audio_player.play()
	print("option2")
	item_handler.equip_item(option_2.item)
	option_chosen.emit()
	get_tree().paused = false
	queue_free()


func _on_option_3_option_pressed():
	ui_audio_player.stream = small_button_sound
	ui_audio_player.play()
	print("option3")
	item_handler.equip_item(option_3.item)
	option_chosen.emit()
	get_tree().paused = false
	queue_free()
