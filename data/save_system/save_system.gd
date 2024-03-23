class_name SaveSystem extends Node

@onready var upgrade_handler = get_tree().get_first_node_in_group("Player").find_child("PermUpgradeHandler")
@onready var material_handler = get_tree().get_first_node_in_group("Player").find_child("material_handler")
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
	save.materials = material_handler.amount
	ResourceSaver.save(save, "user://save_file.tres")
	
	print("Saved Upgrades: ", save.perm_upgrade_idx)
	print("Saved dUnlocked: ", save.dungeons_unlocked)
	print("Saved dCleared: ", save.dungeons_cleared)
	print("Saved Weapons: ", save.unlocked_weapons)
	

func get_all_cleared_dungeons():
	var dungeons_cleared : Array = ["test", "river","forest", "swamp", "cliff", "volcano"]
	for i in dungeons_cleared.size():
		var setting : DungeonSettings = load("res://data/resources/dungeonSettings/"+ dungeons_cleared[i] +"_dungeon.tres")
		dungeons_cleared[i] = setting.is_cleared
	current_save.dungeons_cleared = dungeons_cleared
	
func get_unlocked_dungeons():
	var dungeons_unlocked : Array = [true, true, false, false, false, false]
	for i in current_save.dungeons_cleared.size() -1:
		dungeons_unlocked[i + 1] = current_save.dungeons_cleared[i]
	current_save.dungeons_unlocked = dungeons_unlocked
	
func set_unlocked_weapons():
	#sword 0, bow 1, spear 2, axe 3, magic staff 4
	var unlocked_weapons = [true, true, false, false, false]
	current_save.unlocked_weapons = unlocked_weapons

func load_game():
	var save: Save = load("user://save_file.tres")
	print("Loaded: ", save)
	if save != null && "version" in save:
		if save.version == 2:
			current_save = save
			get_tree().call_group("load_event", "_on_save_loaded", current_save)
			get_unlocked_dungeons()
			print("Dungeon Unlocked?:", current_save.dungeons_unlocked)
			print("Weapon Unlocked?:", current_save.unlocked_weapons)
		else:
			DirAccess.remove_absolute("user://save_file.tres")
			load_game()
	else:
		save = Save.new()
		save.version = 2
		current_save = save
		get_all_cleared_dungeons()
		get_unlocked_dungeons()
		set_unlocked_weapons()
		
static func delete_save():
	DirAccess.remove_absolute("user://save_file.tres")
	
func _on_stat_upgrade(index: int, value : float):
	save_game()
	
func _on_stats_upgrade():
	save_game()

func unlock_weapon(weapon_name: String):
	print(weapon_name)
	match weapon_name:
		"Sword":
			current_save.unlocked_weapons[0] = true
		"Bow":
			current_save.unlocked_weapons[1] = true
		"Spear":
			current_save.unlocked_weapons[2] = true
		"Axe":
			current_save.unlocked_weapons[3] = true
		"MagicStaff":
			current_save.unlocked_weapons[4] = true
	
