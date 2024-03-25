extends CanvasLayer
@onready var mats_label: Label = $Background/VBoxContainer/MarginContainer/TextureRect/VBoxContainer/Mats/MaterialStat/StatValue
@onready var kills_label: Label = $Background/VBoxContainer/MarginContainer/TextureRect/VBoxContainer/Kills/KillStat/StatValue
@onready var dealt_label: Label =$Background/VBoxContainer/MarginContainer/TextureRect/VBoxContainer/DamageDealt/DamageDealtStat/StatValue
@onready var taken_label:Label = $Background/VBoxContainer/MarginContainer/TextureRect/VBoxContainer/DamageTaken/DamageTakenStat/StatValue
@onready var unlocked_label: Label = $Background/VBoxContainer/VBoxContainer2/UnlockedDungeonText

@onready var dungeon: Dungeon = get_tree().root.get_node("Main/Dungeon")
@onready var player: Player = get_tree().get_first_node_in_group("Player")

var mats: float
var kills: float
var dealt: float
var taken: float
var unlocks: DungeonSettings

var cur_mats: float = 0
var cur_kills: float = 0
var cur_dealt: float = 0
var cur_taken: float = 0

var mats_anim = false
var kills_anim = false
var dealt_anim = false
var taken_anim = false

var ui_audio_player: AudioStreamPlayer
var big_button_sound = load("res://sounds/ui/big_button.wav")

# Called when the node enters the scene tree for the first time.
func _ready():
	$AnimationPlayer.play("mats")
	mats = float(dungeon.materials_collected)
	kills = float(dungeon.total_kills)
	dealt = dungeon.damage_dealt
	taken = dungeon.damage_taken
	
	mats_label.text = str(cur_mats)
	kills_label.text = str(cur_kills)
	dealt_label.text = str(cur_dealt)
	taken_label.text = str(cur_taken)
	
	if (dungeon.dungeon_settings.dungeon_name != "Volcano Dungeon"):
		# unlock next dungeon
		unlocks = dungeon.dungeon_settings.unlocks
		unlocks.set_locked(false)
		unlocked_label.text = unlocks.dungeon_name
	else:
		unlocked_label.text = "All Dungeons!"
	
	dungeon.dungeon_settings.is_cleared = true
	save_dungeon_settings()
	

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if mats_anim && cur_mats < mats - mats * delta:
		cur_mats += mats * delta
		mats_label.text = str(snapped(cur_mats,0.01))
	elif mats_anim:
		mats_anim = false
		cur_mats = mats
		mats_label.text = str(cur_mats)

	if kills_anim && cur_kills < kills - kills * delta:
		cur_kills += kills * delta
		kills_label.text = str(snapped(cur_kills,0.01))
	elif kills_anim:
		kills_anim = false
		cur_kills = kills
		kills_label.text = str(cur_kills)
	
	if dealt_anim && cur_dealt < dealt - dealt * delta:
		cur_dealt += dealt * delta
		dealt_label.text = str(snapped(cur_dealt,0.01))
	elif dealt_anim:
		dealt_anim = false
		cur_dealt = dealt
		dealt_label.text = str(cur_dealt)
		
	if taken_anim && cur_taken < taken - taken * delta:
		cur_taken += taken * delta
		taken_label.text = str(snapped(cur_taken,0.01))
	elif taken_anim:
		taken_anim = false
		cur_taken = taken
		taken_label.text = str(cur_taken)
		
		
func _on_button_pressed():
	ui_audio_player = get_parent().get_node("UIAudioPlayer")
	ui_audio_player.stream = big_button_sound
	ui_audio_player.play()
	player.find_child("ElementHandler").clear()
	player.find_child("ArmorElementHandler").clear()
	var hub_world = load("res://levels/Dungeon/Hubworld/Hubworld.tscn").instantiate()
	dungeon.remove_child(player)
	hub_world.add_child(player)
	get_tree().root.get_node("Main").add_child(hub_world)
	get_tree().paused = false
	player.enable_camera()
	player.set_camera_limits(1504, 320)
	var item_handler : ItemHandler = player.find_child("ItemHandler")
	var items = item_handler.items
	for item in items:
		item_handler.unequip_item(item.item)
	item_handler.reset_bonus_stats()
	player.reset_temp_stats()
	var save_system : SaveSystem = get_tree().root.get_node("Main/SaveSystem") as SaveSystem
	var save : Save = save_system.current_save
	if dungeon.dungeon_settings.dungeon_name == "Volcano Dungeon" && !save.finished_finalboss :
		var text_box = load("res://ui/DialogueBox/DialogueBox.tscn").instantiate()
		text_box.file_name = "t_final_dungeon.txt"
		hub_world.add_child(text_box)
	elif dungeon.dungeon_settings.dungeon_name == "FinalBoss":
		var text_box = load("res://ui/DialogueBox/DialogueBox.tscn").instantiate()
		text_box.file_name = "t_gz.txt"
		hub_world.add_child(text_box)
	elif dungeon.dungeon_settings.dungeon_name == "Tutorial":
		var text_box = load("res://ui/DialogueBox/DialogueBox.tscn").instantiate()
		text_box.file_name = "t_first_hubworld.txt"
		hub_world.add_child(text_box)
	dungeon.queue_free()
func _on_animation_player_animation_finished(anim_name):
	match anim_name:
		"mats":
			mats_anim = true
			$AnimationPlayer.play("kills")
		"kills":
			kills_anim = true
			$AnimationPlayer.play("dealt")
		"dealt":
			dealt_anim = true
			$AnimationPlayer.play("taken")
		"taken":
			taken_anim = true
			pass
			
func save_dungeon_settings():
	var save_system : SaveSystem = get_tree().root.get_node("Main/SaveSystem") as SaveSystem
	var save : Save = save_system.current_save
	var dungeon_index = ["River Dungeon", "Forest Dungeon", "Swamp Dungeon", "Cliff Dungeon", "Volcano Dungeon"]
	var index = dungeon_index.find(dungeon.dungeon_settings.dungeon_name)
	if index != -1:
		save.dungeons_cleared[index] = true #dungeons_cleared has one member more currently
		if index != 4:
			save.dungeons_unlocked[index + 1] = true
	save.materials = player.find_child("material_handler").amount
	save_system.save_game()
