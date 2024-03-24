extends InRunItem
class_name FirstStrikeRune
@export var bonus_damage_mult: float = 0.5

var struck_enemies : Array[Node]
var dungeon: Dungeon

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
		enemy.damage_taken.connect(first_strike)
		
func first_strike(damage: float, enemy: Enemy,source):
	print(source)
	if !(source is BaseWeapon):
		return
	if !struck_enemies.has(enemy):
		struck_enemies.append(enemy)
		enemy.take_damage((damage * bonus_damage_mult) * player.get_stat(ItemHandler.StatType.MAGIC), null, self)
		enemy.spawn_status_text("FIRST", Color.DEEP_PINK)
		
	
