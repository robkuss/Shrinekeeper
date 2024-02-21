class_name MeleeWeapon extends BaseWeapon

############################## DECLARATIONS ##############################

# Signals
signal hit

# Required Nodes
var hitbox : Area2D

############################## FUNCTIONS ##############################

func _ready():
	super._ready()
	hitbox = get_node(weapon.name).get_node("Hitbox")
	# Exception handling
	assert(hitbox, "Missing required hitbox!")


# Perform an attack.
func perform_attack(base_dmg):
	print("Attack performed!")
	print("Total damage: ", damage + base_dmg)
	hit.emit()
