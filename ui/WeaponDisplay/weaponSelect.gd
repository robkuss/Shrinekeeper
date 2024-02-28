class_name WeaponSelect extends CenterContainer

############################## DECLARATIONS ##############################

var weapon: Weapon
@export var testing: bool = false

# Nodes
@onready var texture_button = %TextureButton
@onready var background = %Background

# Signals
signal selected

############################## FUNCTIONS ##############################

# Called when the node enters the scene tree for the first time.
func _ready():
	if !testing:
		texture_button.texture_normal = weapon.get_current_sprite()
	# Connect signal
	texture_button.pressed.connect(func(): selected.emit())


# Focus weapon by adding background.
func focus():
	background.show()


# Unfocus weapon by removing background.
func unfocus():
	background.hide()
