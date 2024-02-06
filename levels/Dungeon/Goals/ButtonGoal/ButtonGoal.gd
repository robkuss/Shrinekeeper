extends Goal
var button_count
var pressed_buttons = 0

# Called when the node enters the scene tree for the first time.
func _ready():
	button_count = get_child_count()
	for c in get_children():
		c.activated.connect(button_activated)
		c.deactivated.connect(button_deactivated)
		if c.is_activated:
			button_activated()
		


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func button_activated():
	pressed_buttons += 1
	if pressed_buttons == button_count:
		room_cleared.emit()

func button_deactivated():
	pressed_buttons -= 1
