class_name WeaponSelect extends CenterContainer

############################## DECLARATIONS ##############################

var weapon: Weapon
var _element: Elements.ElementType
var _amount: int

# Nodes
@onready var texture_button = %TextureButton
@onready var background = %Background
@onready var highlight = %Highlight

# Signals
signal selected

############################## FUNCTIONS ##############################

# Called when the node enters the scene tree for the first time.
func _ready():
	texture_button.texture_normal = weapon.get_current_spriteframes().get_frame_texture("idle", 0)
	
	# Connect signal
	texture_button.pressed.connect(func(): selected.emit())
	texture_button.mouse_entered.connect(_on_texture_button_mouse_entered)
	texture_button.mouse_exited.connect(_on_texture_button_mouse_exited)

# I know this sucks but it works
func _process(delta):
	adjust_button_position()

# Focus weapon by adding background.
func focus():
	texture_button.texture_normal = weapon.get_current_spriteframes().get_frame_texture("idle", 0)
	highlight.hide()
	background.show()


# Unfocus weapon by removing background.
func unfocus():
	background.hide()


# Add element to displayed weapon and adjust sprite accordingly.
func set_element(element: Elements.ElementType):
	_element = element
	if element != -1:
		texture_button.texture_normal = weapon.get_element_spriteframes(element).get_frame_texture("idle", 0)


# Return element.
func get_element() -> Elements.ElementType:
	return _element

#Set amount of display	
func set_amount(amount :int):
	_amount = amount
	$Control/AmountLabel.text = str(amount)


# Return amount.
func get_amount() -> int:
	return _amount

# Executed when hovering over.
# Highlight the button by making displaying focus background.
func _on_texture_button_mouse_entered():
	if !background.is_visible_in_tree():
		highlight.show()


# Executed when mouse stops hovering over.
# Remove highlight.
func _on_texture_button_mouse_exited():
	if highlight.is_visible_in_tree():
		highlight.hide()
		
func adjust_button_position():
	# micro-adjustments for position
	match weapon.name:
		"Sword":
			texture_button.position.x = 13
			texture_button.position.y = 13
		"Axe":
			texture_button.position.x = 10
			texture_button.position.y = 10
		"Bow":
			texture_button.position.x = -4
			texture_button.position.y = 3
	
