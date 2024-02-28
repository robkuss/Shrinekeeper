extends Label
class_name PopupText
var color: Color = Color.WHITE

# Called when the node enters the scene tree for the first time.
func _ready():
	add_theme_color_override("font_color",color)
	$AnimationPlayer.play("spawn")
	pass # Replace with function body.



func _on_animation_player_animation_finished(anim_name):
	queue_free()
