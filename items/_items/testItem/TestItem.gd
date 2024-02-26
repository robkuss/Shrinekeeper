extends InRunItem
class_name TestItem

func _on_equip(pl: Player):
	super._on_equip(pl)
	player.attack.connect(attack_func)
	
	

func _on_unequip():
	super._on_unequip()
	player.attack.disconnect(attack_func)

func attack_func(BASE_ATK):
	print(player.find_child("ItemHandler").get_total_item_stat(ItemHandler.StatType.HEALTH))
	
