extends Control
class_name EscMenu
var input : String = "ui_cancel"

var small_button_sound = load("res://sounds/ui/small_button.wav")
var big_button_sound = load("res://sounds/ui/big_button.wav")

func _ready():
	get_tree().paused = true
	
func _on_resume_pressed():
	$UIAudioPlayer.stream = big_button_sound
	$UIAudioPlayer.play()
	get_tree().get_first_node_in_group("ui").close_current()


func _on_save_pressed():
	$UIAudioPlayer.stream = big_button_sound
	$UIAudioPlayer.play()
	get_tree().get_first_node_in_group("SaveSystem").save_game()


func _on_return_pressed():
	$UIAudioPlayer.stream = big_button_sound
	$UIAudioPlayer.play()
	get_tree().get_first_node_in_group("SaveSystem").save_game()
	get_tree().reload_current_scene()


func _on_quit_pressed():
	$UIAudioPlayer.stream = big_button_sound
	$UIAudioPlayer.play()
	get_tree().quit()

func open():
	show()
	
func close():
	hide()
