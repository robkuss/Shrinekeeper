extends Node2D
class_name PopupText
var color: Color = Color.WHITE
var text : String
@export var is_dropping: bool = false

func _ready():
	$text.add_theme_color_override("font_color",color)
	$text.text = text
	if is_dropping:
		$AnimationPlayer.play("drop")
	else:
		$AnimationPlayer.play("spawn")



func _on_animation_player_animation_finished(anim_name):
	queue_free()
