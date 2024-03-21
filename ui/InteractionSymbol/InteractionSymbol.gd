extends Sprite2D
@export var is_clickable: bool = false
@export var play_on_start: bool = true
var is_hovering: bool = false
signal button_pressed

# Called when the node enters the scene tree for the first time.
func _ready():
	if play_on_start:
		start_anim()
	if is_clickable:
		$Container.mouse_default_cursor_shape = 2

func start_anim():
	$AnimationPlayer.play("idle")
	
func stop_anim():
	$AnimationPlayer.stop()


func _on_container_mouse_entered():
	is_hovering = true
	if is_clickable: 
		start_anim()


func _on_container_mouse_exited():
	is_hovering  = false
	if is_clickable: 
		stop_anim()

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if is_clickable and  is_hovering and event.is_released() :
			button_pressed.emit()


func _on_visibility_changed():
	if visible == false:
		is_hovering = false
		stop_anim()
	else:
		if play_on_start:
			start_anim()
