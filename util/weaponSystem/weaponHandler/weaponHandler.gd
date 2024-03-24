class_name WeaponHandler extends Node2D

############################## DECLARATIONS ##############################

# Properties
@export var weapons: Array[Weapon] = []
var active_weapon: Weapon
var bow_charging

# Required scenes
@export_category("Required Scenes")
@export var _weapon_scene: PackedScene

# Required nodes
@onready var holder: Player = get_parent()
@onready var quick_menu: WeaponQuickMenu = holder.find_child("WeaponQuickMenu")
# Signal
signal dialog_enhancement
############################## FUNCTIONS ##############################

func _ready():
	# Exception handling
	assert(holder, "WeaponHandler must have a holder as parent node!")
	# Connect signal
	if holder.has_signal("attack"):
		holder.attack.connect(_on_holder_attack)
	if holder.has_signal("attack_release"):
		holder.attack_release.connect(_on_holder_attack_release)
	# Initialize all pre-defined weapons
	if !weapons.is_empty():
		for w in weapons:
			_initialize_weapon(w)
		# Set active weapon
		_set_weapon_as_active(weapons.front())
		
		quick_menu.load_images()


# Create and add a new EquippedWeapon instance.
func _initialize_weapon(weapon: Weapon):
	var instance = _weapon_scene.instantiate()
	
	# Assign the script of the weapon's type (e.g. melee/ranged)
	instance.set_script(_get_weapon_script(weapon))
	instance.weapon = weapon
	# Set node name for future identification
	instance.set_name(weapon.name)
	# Add to tree
	add_child(instance, true)
	_get_weapon_node(weapon).get_child(1).find_child("Hitbox").process_mode = Node.PROCESS_MODE_DISABLED


# Update movement of active weapon.
func _physics_process(delta):
	if (active_weapon):
		var weapon_node = _get_active_weapon_node()
		weapon_node.look_at(get_global_mouse_position())


# Switch to another weapon.
func switch_to_weapon(weapon: Weapon):
	# Exception handling
	assert(weapons.has(weapon), "Cannot switch to non-present weapon!")
	
	var cur_weapon_node = _get_active_weapon_node()
	# If current weapons is charging bow, fire
	if cur_weapon_node.name == "Bow" and bow_charging:
		bow_charging = false
		#TBA reset bow sprite
	# Hide current weapon
	cur_weapon_node.hide()
	# Set new active weapon
	cur_weapon_node.get_child(1).find_child("Hitbox").process_mode = Node.PROCESS_MODE_DISABLED
	_set_weapon_as_active(weapon)
	quick_menu.swap_weapon()

func update_weapon_cooldown_bar(atk_spd):
	if weapons.is_empty():
		return
	var weapon_node = _get_active_weapon_node()
	var weapon = active_weapon
	if weapon_node == null:
		return
	if weapon_node.is_on_cooldown:
		$ProgressBar.visible = true
		$ProgressBar.value = $ProgressBar.max_value - (weapon_node.get_node("WeaponUtils/CombatSpeed").time_left * 100 /
		((Weapons.StatBoundaries.MAX_COMBAT_SPEED - weapon.combat_speed * atk_spd) as float /
		Weapons.StatBoundaries.MAX_COMBAT_SPEED * Weapons.MAX_COOLDOWN_SEC) as float)
#		print((Weapons.StatBoundaries.MAX_COMBAT_SPEED - weapon.combat_speed) as float /
#		Weapons.StatBoundaries.MAX_COMBAT_SPEED * Weapons.MAX_COOLDOWN_SEC)
	else:
		$ProgressBar.visible = false

func switch_weapon():
	if !$ProgressBar.visible and !weapons.is_empty():
		if active_weapon == weapons[0]:
			switch_to_weapon(weapons[1])
		else:
			switch_to_weapon(weapons[0])

# Add a new weapon to the handler.
func add_weapon(weapon: Weapon):
	# Exception handling
	assert(!weapons.has(weapon), "Weapon is already included!")
	# Add new weapon
	weapons.append(weapon)
	_initialize_weapon(weapon)


# Remove an existing weapon from the handler.
func remove_weapon(weapon: Weapon):
	# Exception handling
	assert(weapons.has(weapon), "Weapon is not included!")
	# Remove weapon
	weapons.erase(weapon)
	_get_weapon_node(weapon).queue_free()
	# Update active weapon
	if active_weapon == weapon:
		_set_weapon_as_active(weapons.front())


# Executed when the holder emits an attack.
# Perform an attack by the active weapon.
func _on_holder_attack(player_scaling: Array[float], player_attack_speed : float):
	if weapons.is_empty():
		return
	var weapon_node = _get_active_weapon_node()
	if active_weapon.name != "Bow":
		weapon_node.handle_attack(player_scaling, player_attack_speed)
	elif !weapon_node.is_on_cooldown:
		weapon_node.handle_charge(player_scaling, player_attack_speed)
		bow_charging = true

func _on_holder_attack_release(player_scaling: Array[float], player_attack_speed: float):
	if weapons.is_empty() or !bow_charging:
		return
	if active_weapon.name == "Bow":
		_get_active_weapon_node().handle_attack(player_scaling, player_attack_speed)
		bow_charging = false

# Add the provided element to the selected weapon.
func add_element_to_weapon(weapon: Weapon, element: Elements.ElementType):
	# Exception handling
	assert(weapons.has(weapon), "Provided weapon is not included!")
	assert(Elements.is_valid_element(element), "Provided invalid element!")
	# Add element to weapon
	if _get_weapon_node(weapon).enhanceable:
		_get_weapon_node(weapon).infuse_with_elemental_energy(element)
		return true
	return false

func enhanced_with_dialog(element):
	dialog_enhancement.emit(element)

# Return the weapon type script of the given weapon.
func _get_weapon_script(weapon: Weapon) -> Script:
	return load("res://util/weaponSystem/weaponScripts/" + 
		Weapons.get_weapon_string(weapon.type).to_lower() + "Weapon.gd")


# Set the given weapon as active and show node.
func _set_weapon_as_active(weapon: Weapon):
	active_weapon = weapon
	_get_active_weapon_node().show()
	
	_get_active_weapon_node().get_child(1).find_child("Hitbox").process_mode = Node.PROCESS_MODE_INHERIT
	#print(_get_active_weapon_node().find_child("Sword").name)
	


# Return the child node of the given weapon.
func _get_weapon_node(weapon: Weapon) -> Node2D:
	return get_node(weapon.name)


# Return the child node of the active weapon.
func _get_active_weapon_node() -> Node2D:
	return _get_weapon_node(active_weapon)

func equip_weapon_1(weapon: Weapon):
	remove_weapon(weapons[0])
	add_weapon(weapon)
	var temp: Weapon = weapons[0]
	weapons[0] = weapons[1]
	weapons[1] = temp
	switch_to_weapon(weapon)
	quick_menu.load_images()
	

func equip_weapon_2(weapon: Weapon):
	remove_weapon(weapons[1])
	add_weapon(weapon)
	quick_menu.load_images()


# Delete all weapons.
func clear():
	active_weapon = null
	weapons.clear()
	for child in get_children():
		if child is BaseWeapon:
			child.queue_free()
