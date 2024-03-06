class_name WeaponSelect extends CenterContainer

############################## DECLARATIONS ##############################

var weapon: Weapon
var _element: Elements.ElementType

# Nodes
@onready var texture_button = %TextureButton
@onready var background = %Background

# Signals
signal selected

############################## FUNCTIONS ##############################

# Called when the node enters the scene tree for the first time.
func _ready():
	texture_button.texture_normal = weapon.get_current_sprite()
	# Connect signal
	texture_button.pressed.connect(func(): selected.emit())


# Focus weapon by adding background.
func focus():
	texture_button.texture_normal = weapon.get_current_sprite()
	background.show()


# Unfocus weapon by removing background.
func unfocus():
	background.hide()


# Add element to displayed weapon and adjust sprite accordingly.
func set_element(element: Elements.ElementType):
	_element = element
	texture_button.texture_normal = weapon.get_element_img(element)


# Return element.
func get_element() -> Elements.ElementType:
	return _element
