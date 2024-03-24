extends Node2D

var dungeon : Dungeon = preload("res://levels/Dungeon/Dungeon.tscn").instantiate()
var player : Player
@export var tutorial_setting : DungeonSettings

# Called when the node enters the scene tree for the first time.
func _ready():
	player = get_tree().get_first_node_in_group("Player")
	player.visible = false
	player.find_child("WeaponQuickMenu").find_child("CanvasLayer").visible = false
	player.find_child("StatMenu").find_child("CanvasLayer").visible = false
	$DialogueBox.tree_exited.connect(load_tutorial)

func load_tutorial():
	dungeon.dungeon_settings = tutorial_setting
	dungeon.set_rng("00000000")
	remove_child(player)
	dungeon.add_child(player)
	player.visible = true
	player.global_position = Vector2(320,300)
	get_tree().get_root().get_node("Main").add_child(dungeon)
	player.toggle_camera()
	queue_free()
