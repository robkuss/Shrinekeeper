class_name WeaponDialogue extends Control

############################## DECLARATIONS ##############################

# Required resources
@export var input: StringName
@export var _weapon_select: PackedScene
var _element_select = load("res://ui/WeaponDisplay/ElementSelect.tscn")
var armor_select = load("res://ui/WeaponDisplay/armorSelect.tscn")
var _element_handler: ElementHandler
var _weapon_handler: WeaponHandler
@onready var player: Player = get_tree().get_first_node_in_group("Player")

@onready var weapon_list: VBoxContainer = %WeaponList
@onready var data_area_1: VBoxContainer = %DataArea1
@onready var data_area_2: VBoxContainer = %DataArea2

# Focused Weapon Area
var _focused_weapon: WeaponSelect
@onready var focused_weapon_content = %FocusedWeaponContent
@onready var weapon_name: Label = %WeaponName
@onready var weapon_icon: TextureRect = %WeaponIcon
# Weapon Stats
@onready var damage_value: Label = %DamageValue
@onready var combat_speed_value: Label = %CombatSpeedValue
@onready var strength_value: Label =  %StrengthValue
@onready var dex_value: Label =  %DexterityValue
@onready var magic_value: Label =  %MagicValue
@onready var element_value: Label = %ElementValue
# Element Selection
@onready var select_elements_label = %SelectElementsLabel
@onready var element_selection: HBoxContainer = %ElementSelection
# Armor Selection
@onready var armor_select_elements_label = %ArmorSelectElementsLabel
@onready var focused_armor_content = %FocusedArmorContent
@onready var armor_icon: TextureRect = %ArmorIcon
@onready var armor_element_selection = %ArmorElementSelection
# Buttons
@onready var enhance_button: Button = %EnhanceButton
@onready var cancel_button: Button = %CancelButton
@onready var accept_button: Button = %AcceptButton
@onready var armor_cancel_button: Button = %ArmorCancelButton
@onready var armor_accept_button: Button = %ArmorAcceptButton

@onready var _armor_select : ArmorSelect
#Variables
var selected_element: ElementSelect

var big_button_sound = load("res://sounds/ui/big_button.wav")
var small_button_sound = load("res://sounds/ui/small_button.wav")
var menu_open_sound = load("res://sounds/ui/menu_open.wav")

############################## FUNCTIONS ##############################

# Called when the node enters the scene tree for the first time.
func _ready():
	# Connect signal
	enhance_button.pressed.connect(_on_enhance_button_pressed)
	cancel_button.pressed.connect(_on_cancel_button_pressed)
	accept_button.pressed.connect(_on_accept_button_pressed)
	armor_accept_button.pressed.connect(_on_armor_accept_button_pressed)

# I know this sucks but it works
func _process(delta):
	adjust_icon_position()

# Open WeaponDialogue.
func open(weapon_handler: WeaponHandler, element_handler: ElementHandler):
	$UIAudioPlayer.stream = menu_open_sound
	$UIAudioPlayer.play()
	_element_handler = element_handler
	_weapon_handler = weapon_handler
	_load_armor()
	_load_weapon_list()
	_update_focused_weapon()
	show()


# Close WeaponDialogue and remove all displayed weapons.
func close():
	for child in weapon_list.get_children():
		child.queue_free()
	_delete_element_choices(element_selection)
	_delete_element_choices(armor_element_selection)
	hide()

func _load_armor():
	var instance = armor_select.instantiate()
	weapon_list.add_child(instance)
	instance.selected.connect(_on_armor_selected)
	_armor_select = instance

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
	if !weapon.get_elements().elements.is_empty():
		instance.set_element(weapon.get_elements().elements[0])
	else: 
		instance.set_element(-1)
	return instance


# Display information on focused weapon.
func _update_focused_weapon():
	# Area switch
	data_area_1.show()
	data_area_2.hide()
	# Update focused weapon
	_focused_weapon.focus()
	weapon_name.text = _focused_weapon.weapon.name
	weapon_icon.texture = _focused_weapon.weapon.get_current_spriteframes().get_frame_texture("idle", 0)
				
	# Display stats
	damage_value.text = str(_focused_weapon.weapon.damage)
	combat_speed_value.text = str(_focused_weapon.weapon.combat_speed)
	strength_value.text = str(_focused_weapon.weapon.str_scaling)
	dex_value.text = str(_focused_weapon.weapon.dex_scaling)
	magic_value.text = str(_focused_weapon.weapon.mag_scaling)
	element_value.text = str(_focused_weapon.weapon.get_elements().get_elements_string().front())


# Exceuted when player presses on a weapon in the list.
# Display information on the selected weapon.
func _on_weaponselect_selected(instance: WeaponSelect):
	$UIAudioPlayer.stream = small_button_sound
	$UIAudioPlayer.play()
	_focused_weapon.unfocus()
	_armor_select.unfocus()
	focused_armor_content.hide()
	focused_weapon_content.show()
	_focused_weapon = instance
	_update_focused_weapon()
	
func _on_armor_selected():
	$UIAudioPlayer.stream = small_button_sound
	$UIAudioPlayer.play()
	_focused_weapon.unfocus()
	_armor_select.focus()
	armor_icon.texture = player.get_current_sprite()
	focused_armor_content.show()
	focused_weapon_content.hide()
	_on_elementarmor_unselected()
	_delete_element_choices(armor_element_selection)
	
	var available_elements = _element_handler.element_stacks
	if !available_elements.is_empty():
		for element in available_elements:
			var instance: ElementSelect = _element_select.instantiate()
			instance.set_element(element.value)
			instance.set_amount(_element_handler.element_stacks[element])
			instance.set_el_name(Elements.get_element_string(element.value))
			instance.selected.connect(_on_elementarmor_selected.bind(instance))
			instance.unselected.connect(_on_elementarmor_unselected)
			armor_element_selection.add_child(instance)
	else:
		armor_select_elements_label.text = "No available elements."
	
	
	pass

# Exceuted when player selects an element to enhance with
func _on_elementweapon_selected(instance: ElementSelect):
	$UIAudioPlayer.stream = small_button_sound
	$UIAudioPlayer.play()
	selected_element = instance
	if _focused_weapon.get_element() != instance.get_element() && _weapon_handler._get_weapon_node(_focused_weapon.weapon).element_countdown.is_stopped():
		accept_button.disabled = false
		accept_button.text = "Use 1 " + instance._el_name
	else:
		accept_button.text = "NOT POSSIBLE"
		accept_button.disabled = true
	for element in element_selection.get_children():
		if element != instance:
			element.unfocus()
			
func _on_elementarmor_selected(instance: ElementSelect):
	$UIAudioPlayer.stream = small_button_sound
	$UIAudioPlayer.play()
	selected_element = instance
	
	var current_armor_element = player.armor_element.get_elements_values().front()
	
	if current_armor_element != instance.get_element():
		armor_accept_button.disabled = false
		armor_accept_button.text = "Use 1 " + instance._el_name
	else:
		armor_accept_button.text = "NOT POSSIBLE"
		armor_accept_button.disabled = true
	for element in armor_element_selection.get_children():
		if element != instance:
			element.unfocus()
			
#executed when element is unselected (clicked when selected)
func _on_elementweapon_unselected():
	selected_element = null
	accept_button.disabled = true
	accept_button.text = "Enhance"
	
func _on_elementarmor_unselected():
	selected_element = null
	armor_accept_button.disabled = true
	armor_accept_button.text = "Enhance"

# Executed when player presses Enhance button.
# Display element menu for focused weapon.
func _on_enhance_button_pressed():
	$UIAudioPlayer.stream = big_button_sound
	$UIAudioPlayer.play()
	# Area switch
	data_area_1.hide()
	data_area_2.show()
	_delete_element_choices(element_selection)
	_on_elementweapon_unselected()
	# Element Selection Area
	var available_elements = _element_handler.element_stacks
	if !available_elements.is_empty():
		for element in available_elements:
			var instance: ElementSelect = _element_select.instantiate()
			instance.set_element(element.value)
			instance.set_amount(_element_handler.element_stacks[element])
			instance.set_el_name(Elements.get_element_string(element.value))
			instance.selected.connect(_on_elementweapon_selected.bind(instance))
			instance.unselected.connect(_on_elementweapon_unselected)
			element_selection.add_child(instance)
	else:
		select_elements_label.text = "No available elements."


# Executed when player presses Cancel button.
# Cancel element choice and return to stat display.
func _on_cancel_button_pressed():
	$UIAudioPlayer.stream = big_button_sound
	$UIAudioPlayer.play()
	# Area switch
	data_area_1.show()
	data_area_2.hide()
	_delete_element_choices(element_selection)

#Executed when player presses Accept button
#Enhances Weapon with selected Element
func _on_accept_button_pressed():
	play_element_effect_sound()
	# Add element to focused weapon
	_weapon_handler.add_element_to_weapon(_focused_weapon.weapon, selected_element.get_element())
	_weapon_handler.enhanced_with_dialog(selected_element.get_element())
	# Remove element from player's handler
	_element_handler.remove_element(selected_element.get_element())
	# Update appearance of focused weapon
	_focused_weapon.set_element(selected_element.get_element())
	_on_elementweapon_unselected()
	_update_focused_weapon()
	$AnimationPlayer.play("Enhance")

func _on_armor_accept_button_pressed():
	$UIAudioPlayer.stream = big_button_sound
	$UIAudioPlayer.play()
	player.add_element(selected_element.get_element())
	_element_handler.remove_element(selected_element.get_element())
	_on_elementarmor_unselected()
	_on_armor_selected()
	
	
# Delete all displayed element choices and reset label.
func _delete_element_choices(selection : Node):
	for child in selection.get_children():
		child.queue_free()

func adjust_icon_position():
	# micro-adjustments for position
	if not is_instance_valid(_focused_weapon):
		return
	match _focused_weapon.weapon.name:
		"Sword":
			weapon_icon.position.x = 16
			weapon_icon.position.y = 16
		"Axe":
			weapon_icon.position.x = 16
			weapon_icon.position.y = 16
		"Bow":
			weapon_icon.position.x = -4
			weapon_icon.position.y = -4

func play_element_effect_sound():
	var sound_resource = "res://sounds/effects/" + (selected_element._el_name).to_lower() + "_cast.wav"
	var sound = load(sound_resource)
	$UIAudioPlayer.stream = sound
	$UIAudioPlayer.play()
