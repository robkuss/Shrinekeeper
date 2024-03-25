extends InRunItem
class_name MultishotRune

var emiter : ProjectileEmiter

#hier multishot code
func _on_equip(pl: Player):
	emiter = pl.get_node("ProjectileEmiter") as ProjectileEmiter
	emiter.modify_every_entry(0, 0, 0, 0, 2)
	super._on_equip(pl)

func _on_unequip():
	emiter.modify_every_entry(0, 0, 0, 0, -2)
	super._on_unequip()

