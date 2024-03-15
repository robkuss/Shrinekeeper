extends Node2D
class_name ItemHandler

signal item_equipped(item:InventoryItem)
signal item_unequipped(item:InventoryItem)
var items: Array[InventoryItem]

#stats which are given form items but not in InRunItem.stats are put in this array
var bonus_stats: Array[Stat]

enum StatType{
	HEALTH, STRENGTH, DEXTERITY, MAGIC, DASHCD, ATTACKSPEED, SPEED, ARMOR, FLASK
}

class InventoryItem:
	var item: InRunItem
	var amount: int
	func _init(_item: InRunItem):
		item = _item
		amount = 1
		
func _ready():
	reset_bonus_stats()
		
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
			return "DashCD"
		StatType.ATTACKSPEED:
			return "AtkSpeed"
		StatType.SPEED:
			return "Speed"
		StatType.ARMOR:
			return "Armor"
		StatType.FLASK:
			return "Flask"
	return ""
			
static func get_stat_color(type: StatType) -> Color:
	match type:
		StatType.HEALTH:
			return Color(0.655, 0.008, 0.008)
		StatType.STRENGTH:
			return Color(0.816, 0.694, 0.639)
		StatType.DEXTERITY:
			return Color(0.106, 0.714, 0.392)
		StatType.MAGIC:
			return Color(0.451, 0, 0.529)
		StatType.DASHCD:
			return Color(0.98, 0.792, 0.118)
		StatType.ATTACKSPEED:
			return Color(0.765, 0.204, 0)
		StatType.SPEED:
			return Color(0.333, 0.788, 0.922)
		StatType.ARMOR:
			return Color(0.545, 0.545, 0.545)
		StatType.FLASK:
			return Color(0.745, 0.745, 0.745)
	return Color.WHITE
	

func reset_bonus_stats():
	bonus_stats.clear()
	for stat in range(StatType.size()):
		var bonus_stat = Stat.new()
		bonus_stat.stat_type = stat
		bonus_stat.value = 0
		bonus_stats.append(bonus_stat)
	
func equip_item(item: InRunItem):

	var inv_item = InventoryItem.new(item)
	items.append(inv_item)
		
	item._on_equip(get_parent())
	item_equipped.emit(inv_item)
	
func unequip_item(item: InRunItem):
	var inv_item: InventoryItem = get_item_from_inventory(item)
	if inv_item == null:
		print("error")
	elif inv_item.amount > 1:
		inv_item.amount -= 1
		item._on_unequip()
	else:
		items.erase(inv_item)
		item_unequipped.emit(item)
		item._on_unequip()

func get_total_item_stat(st: StatType):
	var value = 0.0
	for inv_item in items:
		for stat in inv_item.item.stats:
			if stat.stat_type == st:
				value += stat.value * inv_item.amount
	for stat in bonus_stats:
		if stat.stat_type == st:
			value += stat.value
	return value;

func get_item_from_inventory(item: InRunItem):
	for inv_item in items:
		if inv_item.item == item:
			return inv_item
	return null
	
#adds a stat value to bonus stats
func add_bonus_stat(stat: Stat):
	for bonus_stat in bonus_stats:
		if bonus_stat.stat_type == stat.stat_type:
			bonus_stat.value += stat.value
#removes a stat value from bonus stats	

func remove_bonus_stat(stat: Stat):
	for bonus_stat in bonus_stats:
		if bonus_stat.stat_type == stat.stat_type:
			bonus_stat.value -= stat.value
