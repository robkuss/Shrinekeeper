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
	var save_system : SaveSystem = get_tree().root.get_node("Main/SaveSystem") as SaveSystem
	var save : Save = save_system.current_save
	if save.dungeons_cleared.back() && !save.finished_finalboss:
		var player : Player = get_tree().get_first_node_in_group("Player")
		var dungeon = load("res://levels/Dungeon/Dungeon.tscn")
		var dungeon_scene : Dungeon = dungeon.instantiate()
		dungeon_scene.dungeon_settings = load("res://data/resources/dungeonSettings/final_boss.tres")
		dungeon_scene.set_rng("00000000")
		player.get_parent().remove_child(player)
		dungeon_scene.add_child(player)
		player.set_camera_limits(35 * 32, 22 * 32)
		get_tree().get_root().get_node("Main").add_child(dungeon_scene)
		get_tree().paused = false
		var hubworld = get_tree().get_root().get_node("Main/Hubworld")
		if hubworld != null:
			hubworld.queue_free()
	else:
		var menu = perm_upgrade_menu.instantiate()
		add_child(menu)
		print("I will open the menu")
