extends Node2D


func _on_button_pressed():
	print("test")
	get_tree().change_scene_to_file("res://levels/main.tscn")
