extends Control
class_name AreYouSureMenu
signal accepted
@export var text: String

func _ready():
	$TextureRect/Control/MarginContainer/Text.text = text

func _on_no_pressed():
	queue_free()


func _on_yes_pressed():
	accepted.emit()
	queue_free()
