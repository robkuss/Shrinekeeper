class_name BaseWeapon extends Node2D

############################## DECLARATIONS ##############################

# Specific weapon represented (e.g. Sword).
# Contains all required Weapon Stats as well as Sprites.
var weapon: Weapon

# Weapon States
var is_on_cooldown: bool = false
var enhanceable: bool = true

# Required Nodes
@onready var combat_speed_timer: Timer = %CombatSpeed
@onready var element_countdown : Timer = %ElementCountdown
@onready var element_handler: ElementHandler = %ElementHandler
var current_enhancement : Elements.ElementType


#signals
signal on_attack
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
	element_countdown.timeout.connect(_on_element_countdown_timer_timeout)


# Create the actual weapon instance and adjust its position.
func _initialize_weapon():
	# Instantiate weapon scene
	var instance = weapon.scene.instantiate()
	# Adjust position
	instance.set_rotation_degrees(45)
	instance.position.x = 55
	# Add to tree
	add_child(instance)
	get_node(weapon.name + "/Sprite2D").set_texture(weapon.get_current_sprite())


# Infuse the weapon with new elemental energy.
func infuse_with_elemental_energy(element: Elements.ElementType):
	# Add new element to weapon resource and update sprite
	var sprite = weapon.add_element(element)
	get_node(weapon.name + "/Sprite2D").set_texture(sprite)
	element_countdown.start(3)
	enhanceable = false
	current_enhancement = element
	
func remove_elemental_energy(element: Elements.ElementType):
	var sprite = weapon.remove_element(element)
	get_node(weapon.name + "/Sprite2D").set_texture(sprite)
	enhanceable = true


# Executed by WeaponHandler if active weapon.
func handle_attack(base_dmg: float, attack_speed : float):
	# Check if the weapon is on Combat Speed cooldown
	if !is_on_cooldown:
		# Perform an attack
		perform_attack(base_dmg)
		# Start cooldown timer
		is_on_cooldown = true
		combat_speed_timer.start(
			(Weapons.StatBoundaries.MAX_COMBAT_SPEED - weapon.combat_speed * attack_speed) as float /
			Weapons.StatBoundaries.MAX_COMBAT_SPEED * Weapons.MAX_COOLDOWN_SEC
		)


# Overwritten by child scripts.
func perform_attack(base_dmg: float):
	on_attack.emit()
	pass

############################## SIGNAL HANDLING ##############################

# Remove Combat Speed Cooldown.
func _on_combat_speed_timer_timeout():
	is_on_cooldown = false
	
func _on_element_countdown_timer_timeout():
	element_countdown.stop()
	remove_elemental_energy(current_enhancement)
	print("Remove enhancement")
