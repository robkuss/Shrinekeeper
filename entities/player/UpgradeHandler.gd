class_name PermUpgradeHandler extends Node

@export var health_upgrades : Array[float] = [100.0, 110.0 , 120.0 , 150.0, 160.0, 170.0, 200.0]
@export var str_upgrades : Array[float] = [1.0, 1.05, 1.1, 1.15, 1.2, 1.3, 1.4, 1.5]
@export var dex_upgrades : Array[float] = [1.0, 1.05, 1.1, 1.15, 1.2, 1.3, 1.4, 1.5]
@export var magic_upgrades : Array[float] = [1.0, 1.05, 1.1, 1.15, 1.2, 1.3, 1.4, 1.5]
@export var mov_spd_upgrades : Array[float] = [1.0, 1.05, 1.1, 1.15, 1.2, 1.3, 1.4, 1.5]
@export var dash_cd_upgrades : Array[float] = [0.025, 0.05, 0.075, 0.1, 0.15, 0.2, 0.25, 0.3]
@export var atk_spd_upgrades : Array[float] = [1.0, 1.05, 1.1, 1.15, 1.2, 1.3, 1.4, 1.5]
@export var armor_upgrades : Array[float] = [0.0, 10.0 , 20.0 , 50.0, 60.0, 70.0, 100.0]
@export var flask_upgrades : Array[float] = [15.0, 25.0, 35.0, 45.0 ,55.0  ,65.0 ,75.0]

@export var health_idx : int = 0
@export var str_idx : int = 0
@export var dex_idx : int = 0
@export var magic_idx : int = 0
@export var mov_spd_idx : int = 0
@export var atk_spd_idx : int = 0
@export var dash_cd_idx : int = 0
@export var armor_idx : int = 0
@export var flask_idx : int = 0

var upgrade_idxs : Array[int] = [health_idx, str_idx, dex_idx, magic_idx, dash_cd_idx,atk_spd_idx, mov_spd_idx, armor_idx, flask_idx]
var upgrades : Array[Array]

signal stat_upgraded
signal stats_upgraded

func _ready():
	if upgrades.size() == 0:
		upgrades = [health_upgrades, str_upgrades, dex_upgrades, magic_upgrades, dash_cd_upgrades, atk_spd_upgrades, mov_spd_upgrades, armor_upgrades, flask_upgrades]
	if upgrade_idxs.size() == 0:
		[health_idx, str_idx, dex_idx, magic_idx, dash_cd_idx,atk_spd_idx, mov_spd_idx, armor_idx, flask_idx]

func get_current_upgrades() -> Array[float]:
	var upgrade_stats : Array[float] = []
	var index = 0
	for stats in upgrades:
		upgrade_stats.append(stats[upgrade_idxs[index]])
		index += 1
	return upgrade_stats
	

func get_upgrade_progression() -> Array[int]:
	return upgrade_idxs

func get_stat_value(stat : ItemHandler.StatType, idx : int):
	return upgrades[$"..".stat_index_dict[stat]][idx]

func upgrade_stat(stat_idx: int):
	if upgrade_idxs[stat_idx] < upgrades[stat_idx].size() -1:
		upgrade_idxs[stat_idx] += 1
	stat_upgraded.emit(stat_idx, upgrades[stat_idx][upgrade_idxs[stat_idx]])
	
func set_upgrades(new_upgrades: Array[int]):
	upgrade_idxs = new_upgrades.duplicate()
	stats_upgraded.emit()
	pass
	
func get_max_upgrade_count(stat_idx) -> int:
	return upgrades[stat_idx].size() -1
	
func _on_save_loaded(save : Save):
	if save != null && save.perm_upgrade_idx.size() == 9:
		print("Loaded Data: ", save.perm_upgrade_idx)
		upgrade_idxs = save.perm_upgrade_idx
		if upgrades.size() == 0:
			upgrades = [
				health_upgrades, str_upgrades, dex_upgrades, magic_upgrades, dash_cd_upgrades, atk_spd_upgrades, mov_spd_upgrades, armor_upgrades
			]
		get_parent().apply_perm_upgrades()
			
	
func get_current_base_stat(stat : ItemHandler.StatType) -> float:
	#PlayerNode already has an dictionary which holds all indices to stattypes
	var index = $"..".stat_index_dict[stat]
	return upgrades[stat][upgrade_idxs[stat]]

func _input(event):
	if event is InputEventKey:
		if event.is_released() && event.key_label >= KEY_0 && event.key_label <= KEY_7:
			upgrade_stat(event.key_label - KEY_0)
