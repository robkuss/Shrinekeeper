class_name WeaponDialogue extends Control

############################## DECLARATIONS ##############################

# Required resources
@export var weapon_select: PackedScene

@onready var weapon_list: VBoxContainer = %WeaponList
# Focused Weapon
var _focused_weapon: WeaponSelect
@onready var weapon_name: Label = %WeaponName
@onready var weapon_icon: TextureRect = %WeaponIcon
@onready var damage_value = %DamageValue
@onready var combat_speed_value = %CombatSpeedValue
@onready var element_value = %ElementValue
# Buttons
@onready var enhance_button: Button = %EnhanceButton

############################## FUNCTIONS ##############################

# Called when the node enters the scene tree for the first time.
func _ready():
	# Connect signal
	enhance_button.pressed.connect(_on_enhance_button_pressed)


# Open WeaponDialogue.
func open(weapon_handler: WeaponHandler):
	for weapon in weapon_handler.weapons:
		var instance = weapon_select.instantiate()
		instance.weapon = weapon
		weapon_list.add_child(instance)
		instance.selected.connect(_on_weaponselect_selected.bind(instance))
		# TODO: Remove !_focused_wepaon check
		if !_focused_weapon && weapon == weapon_handler.active_weapon:
			_focused_weapon = instance
			instance.focus()
	_update_focused_weapon()
	show()


# Close WeaponDialogue and remove all displayed weapons.
func close():
	for child in weapon_list.get_children():
		child.queue_free()
	hide()


# Display information on focused weapon.
func _update_focused_weapon():
	_focused_weapon.focus()
	weapon_name.text = _focused_weapon.weapon.name
	weapon_icon.texture = _focused_weapon.weapon.get_current_sprite()
	# Display stats
	damage_value.text = str(_focused_weapon.weapon.damage)
	combat_speed_value.text = str(_focused_weapon.weapon.combat_speed)
	element_value.text = str(_focused_weapon.weapon.get_elements().get_elements_string().front())


# Exceuted when player presses on a weapon in the list.
# Display information on the selected weapon.
func _on_weaponselect_selected(instance: WeaponSelect):
	_focused_weapon.unfocus()
	_focused_weapon = instance
	_update_focused_weapon()


# Executed when player presses Enhance button.
# Enhance focused weapon.
func _on_enhance_button_pressed():
	print("Enhancing...")
	#_focused_weapon.weapon.get_elements().add_element(Elements.ElementType.FIRE)
