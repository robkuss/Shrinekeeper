extends Node2D

@onready var player: CharacterBody2D = get_tree().get_first_node_in_group("Player")
@onready var dungeon: Dungeon = get_tree().root.get_node("Main/Dungeon")

@onready var material_label : Label = $CanvasLayer/MarginContainer/VBoxContainer/HBoxContainer/MarginContainer/VBoxContainer/Material/Value
@onready var kills_label : Label = $CanvasLayer/MarginContainer/VBoxContainer/HBoxContainer/MarginContainer/VBoxContainer/Kills/Value
@onready var dmg_dealt_label : Label = $CanvasLayer/MarginContainer/VBoxContainer/HBoxContainer/MarginContainer/VBoxContainer/DmgDealt/Value
@onready var dmg_recv_label : Label = $CanvasLayer/MarginContainer/VBoxContainer/HBoxContainer/MarginContainer/VBoxContainer/DmgTaken/Value

var mats: float
var kills: float
var dealt: float
var taken: float

var cur_mats: float = 0
var cur_kills: float = 0
var cur_dealt: float = 0
var cur_taken: float = 0

var fade_done : bool = false

func _ready():
	get_tree().paused = true
	if dungeon.dungeon_settings.dungeon_name == "Tutorial":
		$CanvasLayer/MarginContainer/VBoxContainer/HBoxContainer.visible = false
		$CanvasLayer/MarginContainer/VBoxContainer/Button.visible = false
		var dialogue = preload("res://ui/DialogueBox/DialogueBox.tscn").instantiate()
		dialogue.layer = 4
		dialogue.file_name = "t_death.txt"
		add_child(dialogue)
		dialogue.tree_exited.connect(_tutorial_dialogue_finished)
	else:
		$CanvasLayer/MarginContainer/VBoxContainer/Button.pressed.connect(_on_btn_pressed)
	cur_mats = dungeon.materials_collected
	cur_kills = dungeon.total_kills
	cur_dealt = dungeon.damage_dealt
	cur_taken = dungeon.damage_taken
	
	material_label.text = str(cur_mats)
	kills_label.text = str(cur_kills)
	dmg_dealt_label.text = str(cur_dealt)
	dmg_recv_label.text = str(cur_taken)
	$AnimationPlayer.play("fade_in")
	$AudioStreamPlayer.play()
	$AnimationPlayer.animation_finished.connect(test)

func _tutorial_dialogue_finished():
	get_tree().quit()

func _on_btn_pressed():
	player.find_child("ElementHandler").clear()
	player.find_child("ArmorElementHandler").clear()
	var save_system : SaveSystem = get_tree().root.get_node("Main/SaveSystem") as SaveSystem
	var save : Save = save_system.current_save
	save.materials = player.find_child("material_handler").amount
	save_system.save_game()
	var hub_world = load("res://levels/Dungeon/Hubworld/Hubworld.tscn").instantiate()
	dungeon.remove_child(player)
	hub_world.add_child(player)
	get_tree().root.get_node("Main").add_child(hub_world)
	get_tree().paused = false
	player.set_camera_limits(1504, 320)
	player.enable_camera()
	player.position = Vector2(500.0, 300.0)
	var item_handler : ItemHandler = player.find_child("ItemHandler")
	var items = item_handler.items
	for item in items:
		item_handler.unequip_item(item.item)
	item_handler.reset_bonus_stats()
	player.reset_temp_stats()
	dungeon.queue_free()
	$AnimationPlayer.play("fade_out")
		
func test(animation):
	if animation == "fade_in":
		fade_done = true
	if animation == "fade_out":
		queue_free()
