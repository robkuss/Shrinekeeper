extends InRunItem
class_name VampiricBite
var dungeon : Dungeon
@export var heal_amount: float
func _on_equip(pl: Player):
	super._on_equip(pl)
	dungeon = player.get_tree().root.get_node("Main/Dungeon")
	dungeon.room_changed.connect(get_enemies)
func _on_unequip():
	dungeon.room_changed.disconnect(get_enemies)
	super._on_unequip()

func get_enemies():
	var enemies = dungeon.get_tree().get_nodes_in_group("Enemy")
	for enemy in enemies:
		enemy.is_killed.connect(heal)

func heal():
	player.receive_healing(heal_amount)
