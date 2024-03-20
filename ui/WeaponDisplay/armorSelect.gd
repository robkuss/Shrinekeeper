class_name ArmorSelect extends CenterContainer

############################## DECLARATIONS ##############################


# Nodes
@onready var texture_button = %TextureButton
@onready var background = %Background
@onready var highlight = %Highlight
@onready var player: Player = get_tree().get_first_node_in_group("Player")

# Signals
signal selected

############################## FUNCTIONS ##############################

# Called when the node enters the scene tree for the first time.
func _ready():
	texture_button.texture_normal = player.get_current_sprite()
	# Connect signal
	texture_button.pressed.connect(func(): selected.emit())
	texture_button.mouse_entered.connect(_on_texture_button_mouse_entered)
	texture_button.mouse_exited.connect(_on_texture_button_mouse_exited)


# Focus weapon by adding background.
func focus():
	texture_button.texture_normal = player.get_current_sprite()
	highlight.hide()
	background.show()


# Unfocus weapon by removing background.
func unfocus():
	background.hide()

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
