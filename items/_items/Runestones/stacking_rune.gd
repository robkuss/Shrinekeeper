extends InRunItem
class_name StackingRune
@export var bonus_damage_per_stack: float = 0.05
var current_stack: int = 0
var stacked_enemy : Node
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
		enemy.damage_taken.connect(stack)
		
func stack(damage: float, enemy: Enemy,source):
	if !(source is BaseWeapon):
		return
	if stacked_enemy == enemy :
		enemy.take_damage(damage * ((current_stack * bonus_damage_per_stack) * player.get_stat(ItemHandler.StatType.MAGIC)), null, self)
		if current_stack < 10:
			current_stack += 1
		enemy.spawn_status_text(str(current_stack), Color.DEEP_PINK)
	else:
		current_stack = 1
		stacked_enemy = enemy
		enemy.spawn_status_text(str(current_stack), Color.DEEP_PINK)
	
