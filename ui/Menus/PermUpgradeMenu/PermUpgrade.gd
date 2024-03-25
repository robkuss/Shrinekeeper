extends Node2D

var is_open = false

var stat_row = load("res://ui/Menus/PermUpgradeMenu/ContentRow.tscn")
var stat_row_alt = load("res://ui/Menus/StatMenu/StatRow.tscn")
var seperator = load("res://ui/Menus/StatMenu/StatSeperator.tscn")
var total_cost_btn : Button
var reset_btn : Button
var upgrade_handler : PermUpgradeHandler
var current_upgrades : Array[int]
var current_upgrade_values : Array[float]
var new_upgrades : Array[int]
var new_upgrade_values : Array[float]
var cost_hboxes : Array[HBoxContainer] = []
@onready var item_handler: ItemHandler = get_tree().get_first_node_in_group("Player").find_child("ItemHandler")
@onready var material_handler: MaterialHandler = get_tree().get_first_node_in_group("Player").find_child("material_handler")
var index : int = 0
var total_cost : int = 0

var ui_audio_player: AudioStreamPlayer
var big_button_sound = load("res://sounds/ui/big_button.wav")
var small_button_sound = load("res://sounds/ui/small_button.wav")
var menu_open_sound = load("res://sounds/ui/menu_open.wav")

func _ready():
	get_tree().paused = true
	upgrade_handler = get_tree().get_first_node_in_group("Player").find_child("PermUpgradeHandler") as PermUpgradeHandler #For buggy auto-completion
	current_upgrades = upgrade_handler.get_upgrade_progression()
	current_upgrade_values = upgrade_handler.get_current_upgrades()
	new_upgrades = current_upgrades.duplicate()
	new_upgrade_values = current_upgrade_values.duplicate()
	total_cost_btn = $CanvasLayer/PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/Button
	total_cost_btn.pressed.connect(_on_total_cost_btn_pressed)
	reset_btn = $CanvasLayer/Reset
	reset_btn.pressed.connect(_on_reset_btn_pressed)
	material_handler.process_mode = Node.PROCESS_MODE_ALWAYS
	material_handler.show_amount()
	load_stats()
	var save_system : SaveSystem = get_tree().root.get_node("Main/SaveSystem") as SaveSystem
	var save : Save = save_system.current_save
	if save.dungeons_cleared.back():
		$CanvasLayer/Bossfight.disabled = false
		$CanvasLayer/Bossfight.visible = true
	pass

func load_stats():
	ui_audio_player = get_parent().get_parent().get_node("UIAudioPlayer")
	ui_audio_player.stream = menu_open_sound
	ui_audio_player.play()
	index = 0
	if current_upgrades.all(func(level): return level == 0):
		reset_btn.disabled = true
	for c in $CanvasLayer/PanelContainer/MarginContainer/VBoxContainer/Upgrades.get_children():
		c.queue_free()
	for stat in range(ItemHandler.StatType.size()):
		var base_stat: float = upgrade_handler.get_current_base_stat(stat)
		var bonus_stat: float = item_handler.get_total_item_stat(stat)
		
		var stat_row_obj: Node = stat_row.instantiate()
		stat_row_obj.find_child("Name").text = ItemHandler.get_stat_name(stat)
		stat_row_obj.find_child("Name").set("theme_override_colors/font_color",ItemHandler.get_stat_color(stat))
		stat_row_obj.find_child("Name").set("theme_override_constants/outline_size",6)
		stat_row_obj.find_child("Name").set("theme_override_colors/font_outline_color",Color.BLACK)
		
		stat_row_obj.find_child("Level").text = str(current_upgrades[index])
		stat_row_obj.find_child("Level").set("theme_override_colors/font_color",Color.WHITE)
		stat_row_obj.find_child("Level").set("theme_override_constants/outline_size",6)
		stat_row_obj.find_child("Level").set("theme_override_colors/font_outline_color",Color.BLACK)
		
		stat_row_obj.find_child("Stats").text = str(upgrade_handler.get_stat_value(stat, new_upgrades[index]))
		stat_row_obj.find_child("Stats").set("theme_override_colors/font_color",Color.WHITE)
		stat_row_obj.find_child("Stats").set("theme_override_constants/outline_size",6)
		stat_row_obj.find_child("Stats").set("theme_override_colors/font_outline_color",Color.BLACK)
		
		var test = stat_row_obj.get_node("HBoxContainer")
		var cost = calc_cost(index)
		var tooExpensive = cost > material_handler.amount
		test.find_child("Costs").text = str(cost)
		test.find_child("Costs").set("theme_override_colors/font_color",Color.WHITE if !tooExpensive else Color.RED)
		test.find_child("Costs").set("theme_override_constants/outline_size",6)
		test.find_child("Costs").set("theme_override_colors/font_outline_color",Color.BLACK)
		$CanvasLayer/PanelContainer/MarginContainer/VBoxContainer/Upgrades.add_child(stat_row_obj)
		cost_hboxes.append(test)
		
		var buttons = test.find_child("Buttons")
		var plus_button = (buttons.get_child(2) as Button)# Test with TextureButton(buttons.get_child(0) as TextureButton)
		var minus_button = (buttons.get_child(3) as Button)#(buttons.get_child(1) as TextureButton)
		plus_button.pressed.connect(_on_plus_btn_pressed.bind(plus_button, index))
		if new_upgrades[index] == upgrade_handler.get_max_upgrade_count(index):
			test.find_child("Costs").text = str("/")
			stat_row_obj.find_child("Level").text = str("Max")
			plus_button.disabled = true
		if tooExpensive:
			plus_button.disabled = true
		minus_button.pressed.connect(_on_minus_btn_pressed.bind(minus_button, index))
		minus_button.disabled = true
		
		if stat < ItemHandler.StatType.size()-1:
			$CanvasLayer/PanelContainer/MarginContainer/VBoxContainer/Upgrades.add_child(seperator.instantiate())
		total_cost_btn.text = "Close"
		index += 1	

func set_ui(stat):
	pass

func _on_plus_btn_pressed(btn, index):
	ui_audio_player.stream = small_button_sound
	ui_audio_player.play()
	var content_row = btn.get_parent().get_parent().get_parent()
	var minus_button : Button = btn.get_parent().get_child(3)
	var reachedMax : bool = false
	var new_cost : int
	minus_button.disabled = false
	new_upgrades[index] += 1
	new_cost = calc_cost(index, 0)
	if new_upgrades[index] == upgrade_handler.get_max_upgrade_count(index):
		btn.disabled = true
		reachedMax = true
	update_row(content_row, index, reachedMax)
	update_total_cost(new_cost)
	lock_too_expensive_upgrades()
	#update_total_cost(true, calc_cost(index, 0))
	
func _on_minus_btn_pressed(btn, index):
	ui_audio_player.stream = small_button_sound
	ui_audio_player.play()
	var content_row = btn.get_parent().get_parent().get_parent()
	var plus_button : Button = btn.get_parent().get_child(2)
	var new_cost : int
	plus_button.disabled = false
	new_upgrades[index] -= 1
	new_cost = -calc_cost(index)
	if new_upgrades[index] == current_upgrades[index]:
		btn.disabled = true
	update_row(content_row, index)
#	update_total_cost(false, calc_cost(index))
	update_total_cost(new_cost)
	unlock_upgrades()

func update_row(row: HBoxContainer, index : int, reachedMax : bool = false):
	var notBaseValue : bool = new_upgrades[index] > current_upgrades[index]
	var new_cost : int = calc_cost(index)
	for label in row.get_children():
		var font_color = Color.GREEN if notBaseValue else Color.WHITE
		if label is Label:
			if label.name == "Level":
				label.text = str(new_upgrades[index]) if !reachedMax else str("Max")
				label.set("theme_override_colors/font_color",font_color)
			if label.name == "Stats":
				label.text = str(upgrade_handler.get_stat_value(index, new_upgrades[index]))
				label.set("theme_override_colors/font_color",font_color)
		elif label is HBoxContainer:
			label = label.get_child(0)
			label.text = str(new_cost) if !reachedMax else str("/")
			

func calc_cost(index : int, offset = 1) -> int:
	return pow((new_upgrades[index] + offset) * 100, 1.0 + (new_upgrades[index] + offset) / 25.0) as int

func update_total_cost(cost):
#	var current_cost : int = total_cost_btn.text.to_int()	#old method might replace with below
#	total_cost = current_cost + cost * (1 if isIncreased else -1)
#	total_cost = total_cost + cost * (1 if isIncreased else -1)
	total_cost += cost
	if total_cost > 0:
		total_cost_btn.text = "Total: " + str(total_cost)
	else:
		total_cost_btn.text = "Close"
#	total_cost_btn.disabled = total_cost > material_handler.amount

func _on_total_cost_btn_pressed():
	ui_audio_player.stream = big_button_sound
	ui_audio_player.play()
	material_handler.sub_material(total_cost_btn.text.to_int())
	apply_upgrades()
	get_tree().paused = false
	material_handler.process_mode = Node.PROCESS_MODE_INHERIT
	material_handler.unshow_amount()
	queue_free()
	
func _on_reset_btn_pressed():
	ui_audio_player.stream = big_button_sound
	ui_audio_player.play()
	reset()
	
func apply_upgrades():
	upgrade_handler.set_upgrades(new_upgrades)
	
func lock_too_expensive_upgrades():
	var index = 0
	for hbox in cost_hboxes:
		var label = hbox.find_child("Costs")
		var plus_btn = hbox.find_child("Buttons").get_child(2)
		if calc_cost(index) + total_cost > material_handler.amount:
			label.set("theme_override_colors/font_color",Color.RED)
			plus_btn.disabled = true
		index += 1
	
func unlock_upgrades():
	var index = 0
	for hbox in cost_hboxes:
		var label = hbox.find_child("Costs")
		var plus_btn = hbox.find_child("Buttons").get_child(2)
		if calc_cost(index) + total_cost < material_handler.amount:
			label.set("theme_override_colors/font_color",Color.WHITE)
			plus_btn.disabled = false
		index += 1

func _input(event):
	if event.is_action_pressed("heal"):
		material_handler.add_material(100)

func reset():
	new_upgrades.fill(0)
	apply_upgrades()
	var test = preload("res://ui/Menus/PermUpgradeMenu/PermUpgradeMenu.tscn")
	var node = test.instantiate()
	get_parent().add_child(node)
	queue_free()


	


func _on_bossfight_pressed():
	var player : Player = get_tree().get_first_node_in_group("Player")
	var dungeon = load("res://levels/Dungeon/Dungeon.tscn")
	var dungeon_scene : Dungeon = dungeon.instantiate()
	dungeon_scene.dungeon_settings = load("res://data/resources/dungeonSettings/final_boss.tres")
	dungeon_scene.set_rng("00000000")
	player.get_parent().remove_child(player)
	dungeon_scene.add_child(player)
	player.set_camera_limits(35 * 32, 22 * 32)
	get_tree().get_root().get_node("Main").add_child(dungeon_scene)
	get_tree().paused = false
	var hubworld = get_tree().get_root().get_node("Main/Hubworld")
	if hubworld != null:
		hubworld.queue_free()
