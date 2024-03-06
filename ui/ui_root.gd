extends CanvasLayer

@onready var weapon_handler = $"../Player/WeaponHandler"
@onready var element_handler = $"../Player/ElementHandler"
@export var weapon_dialogue_scene: PackedScene
var _weapon_dialogue: WeaponDialogue
var _opened_weaponry: bool = false


# Called when the node enters the scene tree for the first time.
func _ready():
	_weapon_dialogue = weapon_dialogue_scene.instantiate()
	_weapon_dialogue.hide()
	add_child(_weapon_dialogue)


func _input(event):
	if event.is_action_pressed("openWeaponry"):
		if !_opened_weaponry:
			get_tree().paused = true
			_weapon_dialogue.open(weapon_handler, element_handler)
			_opened_weaponry = true
		else:
			get_tree().paused = false
			_weapon_dialogue.close()
			_opened_weaponry = false
