class_name SaveSystem extends Node

@onready var upgrade_handler = get_tree().get_first_node_in_group("Player").find_child("PermUpgradeHandler")
var current_save : Save
signal save_loaded

func _ready():
	upgrade_handler.stat_upgraded.connect(_on_stat_upgrade)
	upgrade_handler.stats_upgraded.connect(_on_stats_upgrade)
	load_game()

func save_game():
	var save : Save
	if current_save == null:
		save = Save.new()
	else:
		save = current_save
	save.perm_upgrade_idx = upgrade_handler.get_upgrade_progression()
	
	ResourceSaver.save(save, "user://save_file.tres")
	
	print("Saved: ", save.perm_upgrade_idx)
	

func load_game():
	var save: Save = load("user://save_file.tres")
	print("Loaded: ", save)
	if save != null:
		current_save = save
		get_tree().call_group("load_event", "_on_save_loaded", current_save)

func _on_stat_upgrade(index: int, value : float):
	save_game()
	
func _on_stats_upgrade():
	save_game()
