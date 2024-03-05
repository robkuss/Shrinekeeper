extends Node2D

@onready var player: CharacterBody2D = get_tree().get_first_node_in_group("Player")

var titlescreen_scene = preload("res://ui/Menus/DungeonEnterMenu/DungeonEnterMenu.tscn")

func _ready():
	pass


func _on_titlescreen_pressed():
	get_tree().reload_current_scene()
	pass # Replace with function body.
