extends InRunItem
class_name StatStackingItem
var dungeon : Dungeon
var cur_bonus: Stat
@export var stat_per_kill: Stat
var item_handler :ItemHandler

func _on_equip(pl: Player):
	super._on_equip(pl)
	dungeon = player.get_tree().root.get_node("Main/Dungeon")
	dungeon.room_changed.connect(get_enemies)
	dungeon.floor_changed.connect(reset_damage)
	item_handler = player.find_child("ItemHandler")
	cur_bonus = Stat.new()
	cur_bonus.stat_type = stat_per_kill.stat_type
	cur_bonus.value = 0
	
func _on_unequip():
	dungeon.room_changed.disconnect(get_enemies)
	reset_damage()
	super._on_unequip()

func get_enemies():
	var enemies = dungeon.get_tree().get_nodes_in_group("Enemy")
	for enemy in enemies:
		enemy.is_killed.connect(stat_up)

func stat_up():
	item_handler.add_bonus_stat(stat_per_kill)
	cur_bonus.value += stat_per_kill.value
	print("gained " + str(stat_per_kill.value) + " " + str(stat_per_kill.stat_type) + " | total: " + str(cur_bonus.value))
	spawn_number()
	
func reset_damage():
	item_handler.remove_bonus_stat(cur_bonus)

func spawn_number():
	var number: PopupText = load("res://ui/PopupText/PopupText.tscn").instantiate()
	number.text = "+" + str(stat_per_kill.value)
	number.color = ItemHandler.get_stat_color(stat_per_kill.stat_type)
	player.add_child(number)
	
