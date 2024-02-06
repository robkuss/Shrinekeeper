class_name WeaponHandler extends Node2D

############################## DECLARATIONS ##############################

# Properties
@export var weapons : Array[Weapon] = []
var weapon_instances = { }
var active_weapon : Weapon

# Required scenes
const weapon_scene = preload("res://entities/weapons/equippedWeapon.tscn")

# Required nodes
@onready var holder = get_parent()

############################## FUNCTIONS ##############################

func _ready():
	# Exception handling
	assert(holder, "WeaponHandler must have a holder as parent node!")
	# Initialize all pre-defined weapons
	if !weapons.is_empty():
		for w in weapons:
			_initialize_weapon(w)
		# Set active weapon
		_set_weapon_as_active(weapons.front())
	# Connect signal
	holder.attack.connect(_on_holder_attack)


# Create and add a new EquippedWeapon instance.
func _initialize_weapon(weapon: Weapon):
	var instance = weapon_scene.instantiate()
	# Assign the script of the weapon's type (e.g. melee/ranged)
	instance.set_script(_get_weapon_script(weapon))
	instance.weapon = weapon
	# Add to tree
	weapon_instances[weapon] = instance
	add_child(instance, true)


# Update movement of active weapon.
func _physics_process(delta):
	if (active_weapon):
		weapon_instances[active_weapon].look_at(get_global_mouse_position())


# Switch to another weapon.
func switch_weapon(weapon: Weapon):
	# Exception handling
	assert(weapons.has(weapon), "Cannot switch to non-present weapon!")
	# Hide current weapon
	weapon_instances[active_weapon].hide()
	# Set new active weapon
	_set_weapon_as_active(weapon)


# Add a new weapon to the handler.
func add_weapon(new_weapon: Weapon):
	# Exception handling
	assert(!weapons.has(new_weapon), "Weapon is already included!")
	# Add new weapon
	weapons.append(new_weapon)
	_initialize_weapon(new_weapon)


# Remove an existing weapon from the handler.
func remove_weapon(weapon: Weapon):
	# Exception handling
	assert(weapons.has(weapon), "Weapon is not included!")
	# Update active weapon
	if active_weapon == weapon:
		_set_weapon_as_active(weapons.front())
	# Remove weapon
	weapons.erase(weapon)
	remove_child(weapon_instances[weapon])
	weapon_instances[weapon].queue_free()
	weapon_instances.erase(weapon)


# Executed when the holder emits an attack.
# Perform an attck by the active weapon.
func _on_holder_attack():
	print("Received attack signal")
	weapon_instances[active_weapon].handle_attack()


# Return the weapon type script of the given weapon.
func _get_weapon_script(weapon: Weapon):
	return load("res://util/weaponSystem/weaponScripts/" + 
		Weapons.get_weapon_string(weapon.type).to_lower() + "Weapon.gd")


# Set the given weapon as active and show node.
func _set_weapon_as_active(weapon):
	active_weapon = weapon
	weapon_instances[active_weapon].show()
