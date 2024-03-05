class_name BaseWeapon extends Node2D

############################## DECLARATIONS ##############################

# Specific weapon represented (e.g. Sword).
# Contains all required Weapon Stats as well as Sprites.
var weapon: Weapon

# Weapon States
var is_on_cooldown: bool = false

# Required Nodes
@onready var combat_speed_timer: Timer = %CombatSpeed
@onready var element_handler: ElementHandler = %ElementHandler

############################## FUNCTIONS ##############################

# Called when the node enters the scene tree for the first time.
func _ready():
	# Exception handling
	assert(weapon, "Missing required weapon node!")
	assert(combat_speed_timer && element_handler, "Missing required weapon utils!")
	# Initialize specific weapon instance
	weapon.initialize(weapon.get_neutral_img(), element_handler)
	_initialize_weapon()
	# Connect signal
	combat_speed_timer.timeout.connect(_on_combat_speed_timer_timeout)


# Create the actual weapon instance and adjust its position.
func _initialize_weapon():
	var distance_to_holder : float = 45
	# Instantiate weapon scene
	var instance = weapon.scene.instantiate()
	# Adjust position
	instance.set_rotation_degrees(45)
	instance.position.x = 10 + distance_to_holder
	# Add to tree
	add_child(instance)
	get_node(weapon.name + "/Sprite2D").set_texture(weapon.get_current_sprite())


# Infuse the weapon with new elemental energy.
func infuse_with_elemental_energy(element: Elements.ElementType):
	# Add new element to ElementHandler
	element_handler.add_element(element)
	# Update weapon sprite to new element
	weapon.set_current_sprite(weapon.get_element_img(element))
	get_node(weapon.name + "/Sprite2D").set_texture(weapon.get_current_sprite())


# Executed by WeaponHandler if active weapon.
func handle_attack(base_dmg: float):
	# Check if the weapon is on Combat Speed cooldown
	if !is_on_cooldown:
		# Perform an attack
		perform_attack(base_dmg)
		# Start cooldown timer
		is_on_cooldown = true
		combat_speed_timer.start(
			(Weapons.StatBoundaries.MAX_COMBAT_SPEED - weapon.combat_speed) /
			Weapons.StatBoundaries.MAX_COMBAT_SPEED * Weapons.MAX_COOLDOWN_SEC
		)


# Overwritten by child scripts.
func perform_attack(base_dmg: float):
	pass

############################## SIGNAL HANDLING ##############################

# Remove Combat Speed Cooldown.
func _on_combat_speed_timer_timeout():
	is_on_cooldown = false
