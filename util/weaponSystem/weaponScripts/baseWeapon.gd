class_name BaseWeapon extends Node2D

############################## DECLARATIONS ##############################

# Specific weapon represented (e.g. Sword)
var weapon : Weapon

# Weapon Stats
var damage : int
var combat_speed : float

# Weapon States
var is_on_cooldown : bool = false

# Required Nodes
@onready var combat_speed_timer : Timer = %CombatSpeed
@onready var element_handler : ElementHandler = %ElementHandler
var weapon_instance : Node2D

############################## FUNCTIONS ##############################

# Called when the node enters the scene tree for the first time.
func _ready():
	# Exception handling
	assert(weapon, "Missing required weapon node!")
	assert(combat_speed_timer && element_handler, "Missing required nodes!")
	# Initialize specific weapon instance
	_initialize_weapon()
	# Connect signal
	combat_speed_timer.timeout.connect(_on_combat_speed_timer_timeout)


func _initialize_weapon():
	var distance_to_holder : float = 45
	# Instantiate weapon scene
	weapon_instance = weapon.scene.instantiate()
	# Adjust position
	weapon_instance.set_rotation_degrees(45)
	weapon_instance.position.x = 10 + distance_to_holder
	# Add to tree
	add_child(weapon_instance)
	# Set weapon stats
	damage = weapon.damage
	combat_speed = weapon.combat_speed


# Infuse the weapon with new elemental energy.
func infuse_with_elemental_energy(element : Elements.ElementType):
	# Add new element to ElementHandler
	element_handler.add_element(element)
	# Update weapon sprite to new element
	_update_weapon_sprite(Elements.get_element_string(element))


# Update weapon sprite.
func _update_weapon_sprite(element_string : String):
	# Get element image from weapon resource
	var img = weapon.get(element_string.to_lower() + "_img")
	# Set new sprite
	#get_node(weapon.name.to_lower()).get_node("Sprite2D").set_texture(img)
	weapon_instance.get_node("Sprite2D").set_texture(img)


# Executed by WeaponHandler if active weapon.
func handle_attack(base_dmg):
	# Check if the weapon is on Combat Speed cooldown
	if !is_on_cooldown:
		# Perform an attack
		perform_attack(base_dmg)
		# Start cooldown timer
		is_on_cooldown = true
		combat_speed_timer.start(
			(Weapons.StatBoundaries.MAX_COMBAT_SPEED - combat_speed) /
			Weapons.StatBoundaries.MAX_COMBAT_SPEED * Weapons.MAX_COOLDOWN_SEC
		)


# Overwritten by child scripts.
func perform_attack(base_dmg):
	pass

############################## SIGNAL HANDLING ##############################

# Remove Combat Speed Cooldown.
func _on_combat_speed_timer_timeout():
	is_on_cooldown = false
