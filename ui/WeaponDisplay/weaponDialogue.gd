class_name WeaponDialogue extends Control

############################## DECLARATIONS ##############################

# Required resources
@export var input: StringName
@export var _weapon_select: PackedScene
var _element_handler: ElementHandler
var _weapon_handler: WeaponHandler

@onready var weapon_list: VBoxContainer = %WeaponList
@onready var data_area_1: VBoxContainer = %DataArea1
@onready var data_area_2: VBoxContainer = %DataArea2

# Focused Weapon Area
var _focused_weapon: WeaponSelect
@onready var weapon_name: Label = %WeaponName
@onready var weapon_icon: TextureRect = %WeaponIcon
# Weapon Stats
@onready var damage_value: Label = %DamageValue
@onready var combat_speed_value: Label = %CombatSpeedValue
@onready var element_value: Label = %ElementValue
# Element Selection
@onready var select_elements_label = %SelectElementsLabel
@onready var element_selection: HBoxContainer = %ElementSelection

# Buttons
@onready var enhance_button: Button = %EnhanceButton
@onready var cancel_button: Button = %CancelButton

############################## FUNCTIONS ##############################

# Called when the node enters the scene tree for the first time.
func _ready():
	# Connect signal
	enhance_button.pressed.connect(_on_enhance_button_pressed)
	cancel_button.pressed.connect(_on_cancel_button_pressed)


# Open WeaponDialogue.
func open(weapon_handler: WeaponHandler, element_handler: ElementHandler):
	_element_handler = element_handler
	_weapon_handler = weapon_handler
	_load_weapon_list()
	_update_focused_weapon()
	show()


# Close WeaponDialogue and remove all displayed weapons.
func close():
	for child in weapon_list.get_children():
		child.queue_free()
	_delete_element_choices()
	hide()


func _load_weapon_list():
	# Load new entries
	for weapon in _weapon_handler.weapons:
		var instance = _instantiate_weapon_select(weapon)
		weapon_list.add_child(instance)
		instance.selected.connect(_on_weaponselect_selected.bind(instance))
		# TODO: Remove !_focused_weapon check
		if !_focused_weapon && weapon == _weapon_handler.active_weapon:
			_focused_weapon = instance
			instance.focus()


func _instantiate_weapon_select(weapon: Weapon) -> WeaponSelect:
	var instance = _weapon_select.instantiate()
	instance.weapon = weapon
	return instance


# Display information on focused weapon.
func _update_focused_weapon():
	# Area switch
	data_area_1.show()
	data_area_2.hide()
	# Update focused weapon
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


# Exceuted when player selects a weapon in the element choices.
func _on_elementweapon_selected(instance: WeaponSelect):
	# Add element to focused weapon
	_weapon_handler.add_element_to_weapon(_focused_weapon.weapon, instance.get_element())
	# Remove element from player's handler
	_element_handler.remove_element(instance.get_element())
	# Update appearance of focused weapon
	_update_focused_weapon()


# Executed when player presses Enhance button.
# Display element menu for focused weapon.
func _on_enhance_button_pressed():
	# Area switch
	data_area_1.hide()
	data_area_2.show()
	_delete_element_choices()
	# Element Selection Area
	var available_elements = _element_handler.get_elements_values()
	if !available_elements.is_empty():
		for element in available_elements:
			var instance = _instantiate_weapon_select(_focused_weapon.weapon)
			element_selection.add_child(instance)
			instance.set_element(element)
			instance.selected.connect(_on_elementweapon_selected.bind(instance))
	else:
		select_elements_label.text = "No available elements."


# Executed when player presses Cancel button.
# Cancel element choice and return to stat display.
func _on_cancel_button_pressed():
	# Area switch
	data_area_1.show()
	data_area_2.hide()
	_delete_element_choices()


# Delete all displayed element choices and reset label.
func _delete_element_choices():
	select_elements_label.text = "Select Element"
	for child in element_selection.get_children():
		child.queue_free()
