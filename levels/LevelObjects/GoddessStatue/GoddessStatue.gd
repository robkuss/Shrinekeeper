class_name GoddessStatue
extends Node2D


var perm_upgrade_menu = preload("res://ui/Menus/PermUpgradeMenu/PermUpgradeMenu.tscn")

func _on_area_2d_body_entered(body):
	if body.is_in_group("Player"):
		$InteractionSymbol.visible = true
		body.interact.connect(open_perm_upgrade_menu)


func _on_area_2d_body_exited(body):
	if body.is_in_group("Player"):
		$InteractionSymbol.visible = false
		body.interact.disconnect(open_perm_upgrade_menu)
		
func open_perm_upgrade_menu():
	var menu = perm_upgrade_menu.instantiate()
	add_child(menu)
	print("I will open the menu")
