extends Node2D
signal activated
signal deactivated
@export var activated_sprite : Texture
@export var deactivated_sprite : Texture

@export var is_activated: bool = false

# Called when the node enters the scene tree for the first time.
func _ready():
	if is_activated:
		$Sprite2D.texture = activated_sprite
	else:
		$Sprite2D.texture = deactivated_sprite



func _on_area_2d_body_entered(body):
	if !is_activated:
		$AudioStreamPlayer.play()
		activate()

func activate():
	is_activated = true
	activated.emit()
	$Sprite2D.texture = activated_sprite
func deactivate():
	is_activated = false
	deactivated.emit()
	$Sprite2D.texture = deactivated_sprite
