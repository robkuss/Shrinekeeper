extends Node2D

@onready var player: CharacterBody2D = get_tree().get_first_node_in_group("Player")
@onready var dungeon: Dungeon = get_tree().root.get_node("Main/Dungeon")

func _ready():
	get_tree().paused = true
	$CanvasLayer/MarginContainer/VBoxContainer/Button.pressed.connect(_on_btn_pressed)
	$AnimationPlayer.play("fade_in")
	
func _on_btn_pressed():
	var hub_world = load("res://levels/Dungeon/Hubworld/Hubworld.tscn").instantiate()
	dungeon.remove_child(player)
	hub_world.add_child(player)
	get_tree().root.get_node("Main").add_child(hub_world)
	get_tree().paused = false
	player.toggle_camera()
	var item_handler : ItemHandler = player.find_child("ItemHandler")
	var items = item_handler.items
	for item in items:
		item_handler.unequip_item(item.item)
	item_handler.reset_bonus_stats()
	dungeon.queue_free()
	$AnimationPlayer.play("fade_out")

func _process(delta):
	if $AnimationPlayer.assigned_animation == "fade_out" && !$AnimationPlayer.is_playing():
		queue_free()
