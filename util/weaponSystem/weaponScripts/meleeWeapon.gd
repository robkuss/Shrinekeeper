class_name MeleeWeapon extends BaseWeapon

############################## DECLARATIONS ##############################

# Signals
signal hit(dmg: float, elements: ElementHandler, weapon: MeleeWeapon)

# Required Nodes
var hitbox : Area2D

############################## FUNCTIONS ##############################

func _ready():
	super._ready()
	hitbox = get_node(weapon.name + "/Hitbox")
	# Exception handling
	assert(hitbox, "Missing required hitbox!")


# Perform an attack.
func perform_attack(base_dmg: float):
	super.perform_attack(base_dmg)
	hit.emit(weapon.damage + base_dmg, element_handler, self)
