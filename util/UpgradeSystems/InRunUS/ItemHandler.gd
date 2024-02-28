extends Node2D
class_name ItemHandler

signal item_equipped(item:InRunItem)
signal item_unequipped(item:InRunItem)
var items: Array[InRunItem]
enum StatType{
	HEALTH, STRENGTH, DEXTERITY, MAGIC, DASHCD, ATTACKSPEED, SPEED, ARMOR
}
static func get_stat_name(type: StatType) -> String:
	match type:
		StatType.HEALTH:
			return "HP"
		StatType.STRENGTH:
			return "Strength"
		StatType.DEXTERITY:
			return "Dexterity"
		StatType.MAGIC:
			return "Magic"
		StatType.DASHCD:
			return "DashCoolDown"
		StatType.ATTACKSPEED:
			return "AttackSpeed"
		StatType.SPEED:
			return "Speed"
		StatType.ARMOR:
			return "ARMOR"
	return ""
			



	
func equip_item(item: InRunItem):
	items.append(item)
	item_equipped.emit(item)
	item._on_equip(get_parent())

func unequip_item(item: InRunItem):
	items.erase(item)
	item_unequipped.emit(item)
	item._on_unequip()

func get_total_item_stat(st: StatType):
	var value = 0.0
	for item in items:
		for stat in item.stats:
			if stat.stat_type == st:
				value += stat.value
	return value;
