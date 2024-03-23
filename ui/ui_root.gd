extends CanvasLayer

var weapon_handler: WeaponHandler
var element_handler : ElementHandler
@export var weapon_dialogue_scene: PackedScene
var _weapon_dialogue: WeaponDialogue
var currently_open: Control
var entities: Array[Control] = []
var _esc_menu: EscMenu


func load():
	weapon_handler = get_tree().get_first_node_in_group("Player").find_child("WeaponHandler")
	element_handler = get_tree().get_first_node_in_group("Player").find_child("ElementHandler")
	_esc_menu = load("res://ui/Menus/EscMenu/EscMenu.tscn").instantiate()
	add_child(_esc_menu)
	
	_weapon_dialogue = weapon_dialogue_scene.instantiate()
	_weapon_dialogue.hide()
	add_child(_weapon_dialogue)
	_weapon_dialogue.find_child("InteractionSymbol").button_pressed.connect(close_current)
	
	
func _input(event):
	if currently_open:
		if event.is_action_pressed("ui_cancel") || event.is_action_pressed(currently_open.input):
			close_current()
	elif event.is_action_pressed("openWeaponry") and !weapon_handler.weapons.is_empty():
		if !get_tree().paused:
			get_tree().paused = true
			currently_open = _weapon_dialogue
			currently_open.open(weapon_handler, element_handler)
	elif event.is_action_pressed("ui_cancel"):
		if !get_tree().paused:
			get_tree().paused = true
			currently_open = _esc_menu
			currently_open.open()


func close_current():
	_weapon_dialogue.find_child("InteractionSymbol").is_hovering = false
	get_tree().paused = false
	currently_open.close()
	currently_open = null
