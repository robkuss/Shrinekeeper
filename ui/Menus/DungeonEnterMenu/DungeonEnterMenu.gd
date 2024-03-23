extends Node2D
var seed_length = 8
var allowed_chars = "[A-Za-z0-9]"
var seed_input_field: LineEdit
var dungeon = preload("res://levels/Dungeon/Dungeon.tscn")
@export var dungeon_settings :Array[DungeonSettings]
@onready var player: Node2D = get_tree().get_first_node_in_group("Player")
var cur_setting: DungeonSettings
var cur_index

var ui_audio_player: AudioStreamPlayer
var big_button_sound = load("res://sounds/ui/big_button.wav")
var small_button_sound = load("res://sounds/ui/small_button.wav")

# Called when the node enters the scene tree for the first time.
func _ready():
	# lock all dungeons except Test and River Dungeon
	#for settings in dungeon_settings:
	#	if (settings.dungeon_name != "Test Dungeon" && settings.dungeon_name != "River Dungeon"):
	#		settings.set_locked(true)
	#	else:
	#		settings.set_locked(false)
	ui_audio_player = get_parent().get_parent().get_node("UIAudioPlayer")
	load_save_data()
	cur_index = 0
	seed_input_field = $VBoxContainer/MarginContainer2/SeedInput
	seed_input_field.set_text(Dungeon.generate_random_seed())
	load_dungeon(cur_index)
	get_tree().paused = true


func _on_seed_input_text_changed(new_text):
	var cursor_pos = seed_input_field.caret_column
	var line = ""
	var regex = RegEx.new()
	regex.compile(allowed_chars)
	for char in regex.search_all(new_text):
		line += char.get_string()
	line = line.to_upper()
	seed_input_field.set_text(line)	
	seed_input_field.caret_column = cursor_pos
	if len(line) == seed_length:
		$VBoxContainer/Buttons/StartButton.disabled = false
	else: 
		$VBoxContainer/Buttons/StartButton.disabled = true
	

func _on_random_seed_button_button_up():
	ui_audio_player.stream = small_button_sound
	ui_audio_player.play()
	seed_input_field.set_text(Dungeon.generate_random_seed())
	$VBoxContainer/Buttons/StartButton.disabled = cur_setting.is_locked


func _on_cancel_button_pressed():
	ui_audio_player.stream = big_button_sound
	ui_audio_player.play()
	get_tree().paused = false
	queue_free()


func _on_start_button_pressed():
	ui_audio_player.stream = big_button_sound
	ui_audio_player.play()
	var dungeon_scene : Dungeon = dungeon.instantiate()
	dungeon_scene.dungeon_settings = cur_setting
	dungeon_scene.set_rng(seed_input_field.text)
	player.get_parent().remove_child(player)
	dungeon_scene.add_child(player)
	get_tree().get_root().get_node("Main").add_child(dungeon_scene)
	get_tree().paused = false
	var hubworld = get_tree().get_root().get_node("Main/Hubworld")
	if hubworld != null:
		hubworld.queue_free()
	player.toggle_camera()
	queue_free()

func load_dungeon(i: int):
	cur_setting = dungeon_settings[i]
	
	var dungeon_info_label = $VBoxContainer/MarginContainer4/DungeonInfoLabel
	if (cur_setting.is_cleared):
		dungeon_info_label.set("theme_override_colors/font_color", Color(0, 1, 0))
		dungeon_info_label.text = "Cleared!"
	elif (cur_setting.is_locked):
		dungeon_info_label.set("theme_override_colors/font_color", Color(1, 0, 0))
		dungeon_info_label.text = "Locked!"
	else:
		dungeon_info_label.text = " "
	
	var texture: Texture2D
	if (cur_setting.is_locked):
		texture = load("res://assets/Tiles/Previews/LockedPreview.png")
		$VBoxContainer/Buttons/StartButton.disabled = true
	else:
		texture = cur_setting.preview
		$VBoxContainer/Buttons/StartButton.disabled = false
	$VBoxContainer/CenterContainer/Preview.texture = texture
	
	$VBoxContainer/HBoxContainer/Header/TextureRect/Label.text = cur_setting.dungeon_name
	$VBoxContainer/HBoxContainer/MarginContainer/LeftButton.disabled = cur_index <= 0
	$VBoxContainer/HBoxContainer/MarginContainer4/Control/RightButton.disabled = cur_index > dungeon_settings.size() - 2
	
	seed_input_field.editable = cur_setting.is_cleared
	seed_input_field.secret = !cur_setting.is_cleared
	$VBoxContainer/MarginContainer/RandomSeedButton.disabled = !cur_setting.is_cleared
	if !cur_setting.is_cleared:
		seed_input_field.set_text(Dungeon.generate_random_seed())
		$VBoxContainer/MarginContainer/RandomSeedButton.text = "Clear To Unlock Seeds"
	else:
		$VBoxContainer/MarginContainer/RandomSeedButton.text = "Generate Random Seed"
		
		
func unlock_next_dungeon(i: int):
	cur_setting = dungeon_settings[i]
	if (cur_setting.dungeon_name == "Volcano Dungeon"):
		return
	dungeon_settings[i+1].set_locked(false)
	print(dungeon_settings[i+1].dungeon_name, " unlocked!")

func _on_save_loaded():
	pass
	
func load_save_data():
	var save_system : SaveSystem = get_tree().root.get_node("Main/SaveSystem") as SaveSystem
	var save : Save = save_system.current_save
	var index = 0
	for unlock in save.dungeons_unlocked:
		dungeon_settings[index].set_locked(!unlock)
		#print(dungeon_settings[index].dungeon_name, "Unlocked: ", unlock)
		index += 1
	for i in dungeon_settings.size():
		dungeon_settings[i].set_locked(!save.dungeons_unlocked[i])
		dungeon_settings[i].is_cleared = save.dungeons_cleared[i]
	

func _on_left_button_pressed():
	ui_audio_player.stream = small_button_sound
	ui_audio_player.play()
	cur_index -= 1
	load_dungeon(cur_index)


func _on_right_button_pressed():
	ui_audio_player.stream = small_button_sound
	ui_audio_player.play()
	cur_index += 1
	load_dungeon(cur_index)
	pass # Replace with function body.
