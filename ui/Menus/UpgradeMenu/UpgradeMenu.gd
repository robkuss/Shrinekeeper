extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func _on_skip_button_button_up():
	print("skip")
	get_tree().paused = false
	queue_free()


func _on_option_1_option_pressed():
	print("option1")
	get_tree().paused = false
	queue_free()


func _on_option_2_option_pressed():
	print("option2")
	get_tree().paused = false
	queue_free()


func _on_option_3_option_pressed():
	print("option3")
	get_tree().paused = false
	queue_free()
