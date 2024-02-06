extends Node
class_name State

@onready var player: Node2D = get_tree().get_first_node_in_group("Player")
@onready var enemy: CharacterBody2D = get_parent().enemy

func enter():
	pass
	
func exit():
	pass
	
func update():
	pass
