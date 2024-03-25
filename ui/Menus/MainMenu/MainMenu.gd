extends CanvasLayer
@onready var ui = get_parent().find_child("UI")

var small_button_sound = load("res://sounds/ui/small_button.wav")
var big_button_sound = load("res://sounds/ui/big_button.wav")


# Called when the node enters the scene tree for the first time.
func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CONFINED
	get_tree().paused = true
	if !load("user://save_file.tres"):
		$Background/MenuBackground/Buttons/Continue.disabled = true
		$AnimationPlayer.stop()
	


func _on_continue_pressed():
	$UIAudioPlayer.stream = big_button_sound
	$UIAudioPlayer.play()
	load_game()
	get_tree().paused = false
	queue_free()


func _on_new_game_pressed():
	$UIAudioPlayer.stream = big_button_sound
	$UIAudioPlayer.play()
	var sure: AreYouSureMenu = load("res://ui/AreYouSureWindow/are_you_sure.tscn").instantiate()
	sure.accepted.connect(new_game)
	sure.text = "If You proceed all of your progress will be deleted!"
	add_child(sure)



func _on_credits_pressed():
	$UIAudioPlayer.stream = big_button_sound
	$UIAudioPlayer.play()
	get_tree().change_scene_to_file("res://ui/Menus/CreditScene/creditScreen.tscn")


func _on_quit_pressed():
	$UIAudioPlayer.stream = big_button_sound
	$UIAudioPlayer.play()
	get_tree().quit()

func load_game():
	var hub_world: HubWorld = load("res://levels/Dungeon/Hubworld/Hubworld.tscn").instantiate()
	var player : Player = load("res://entities/player/player.tscn").instantiate()
	var save_system: SaveSystem = load("res://util/save_system.tscn").instantiate()
	player.add_to_group("Player")
	save_system.add_to_group("SaveSystem")
	hub_world.add_child(player)
	get_parent().add_child(hub_world)
	get_parent().add_child(save_system)
	save_system.load_game()
	ui.load()

func new_game():
	SaveSystem.delete_save()
	var intro = load("res://levels/Dungeon/Rooms/Tutorial/intro.tscn").instantiate()
	var player : Player = load("res://entities/player/player.tscn").instantiate()
	var save_system: SaveSystem = load("res://util/save_system.tscn").instantiate()
	player.add_to_group("Player")
	player.find_child("WeaponHandler").clear()
	save_system.add_to_group("SaveSystem")
	intro.add_child(player)
	get_parent().add_child(intro)
	get_parent().add_child(save_system)
	save_system.load_game()
	ui.load()
	queue_free()
