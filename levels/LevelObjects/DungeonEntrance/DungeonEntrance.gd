extends Node2D

var is_active = true
var dungeon_enter_menu = load("res://ui/Menus/DungeonEnterMenu/DungeonEnterMenu.tscn")

@onready var player = get_tree().get_first_node_in_group("Player")

	
func _on_area_2d_body_entered(body):
	if body.name == "Player" && is_active:
		$InteractionSymbol.visible = true
		body.interact.connect(enter)


func _on_area_2d_body_exited(body):
	if body.name == "Player" && is_active:
		$InteractionSymbol.visible = false
		body.interact.disconnect(enter)
		
func enter():
	player.toggle_camera()
	get_parent().add_child(dungeon_enter_menu.instantiate())

