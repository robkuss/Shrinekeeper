extends InRunItem
class_name CritRune
@export var crit_chance: float = 0.2
@export var crit_mult: float = 1.5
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
		enemy.damage_taken.connect(crit_enemy)

func crit_enemy(damage: float, enemy: Enemy,source):
	if !(source is BaseWeapon):
		return
	var rng = randf()
	if rng < crit_chance && enemy != null:
		enemy.take_damage(damage *(crit_mult - 1), null, self) 
		enemy.spawn_status_text("CRIT", Color.DEEP_PINK)
