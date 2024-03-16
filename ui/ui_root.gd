extends CanvasLayer

@onready var weapon_handler = get_tree().get_first_node_in_group("Player").find_child("WeaponHandler")
@onready var element_handler = get_tree().get_first_node_in_group("Player").find_child("ElementHandler")
@export var weapon_dialogue_scene: PackedScene
var _weapon_dialogue: WeaponDialogue
var currently_open: Control
var entities: Array[Control] = []

# Called when the node enters the scene tree for the first time.
func _ready():
	_weapon_dialogue = weapon_dialogue_scene.instantiate()
	_weapon_dialogue.hide()
	add_child(_weapon_dialogue)


func _input(event):
	if currently_open:
		if event.is_action_pressed("ui_cancel") || event.is_action_pressed(currently_open.input):
			get_tree().paused = false
			currently_open.close()
			currently_open = null
	elif event.is_action_pressed("openWeaponry"):
		if !get_tree().paused:
			get_tree().paused = true
			currently_open = _weapon_dialogue
			currently_open.open(weapon_handler, element_handler)
