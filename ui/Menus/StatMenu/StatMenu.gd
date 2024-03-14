extends Node2D
var is_open = false

var stat_row = load("res://ui/Menus/StatMenu/StatRow.tscn")
var seperator = load("res://ui/Menus/StatMenu/StatSeperator.tscn")
@onready var item_handler: ItemHandler = get_tree().get_first_node_in_group("Player").find_child("ItemHandler")
var new_position = position

func load_stats():
	for c in $CanvasLayer/Background/MarginContainer/VBoxContainer/Stats.get_children():
		c.queue_free()
	for stat in range(ItemHandler.StatType.size()):
		var base_stat: float = 0 #placeholder
		var bonus_stat: float = item_handler.get_total_item_stat(stat)
		
		var stat_row_obj: Node = stat_row.instantiate()
		stat_row_obj.find_child("Name").text = ItemHandler.get_stat_name(stat)
		stat_row_obj.find_child("Name").set("theme_override_colors/font_color",ItemHandler.get_stat_color(stat))
		stat_row_obj.find_child("Name").set("theme_override_constants/outline_size",6)
		stat_row_obj.find_child("Name").set("theme_override_colors/font_outline_color",Color.BLACK)
		
		stat_row_obj.find_child("Base").text = str(base_stat)
		stat_row_obj.find_child("Base").set("theme_override_colors/font_color",Color.GRAY)
		stat_row_obj.find_child("Base").set("theme_override_constants/outline_size",6)
		stat_row_obj.find_child("Base").set("theme_override_colors/font_outline_color",Color.BLACK)
		
		var text : String = ""
		if bonus_stat >= 0:
			text += "+"
		text += str(bonus_stat)
		stat_row_obj.find_child("Bonus").text = text
		var font_color = Color.WHITE
		if bonus_stat > 0:
			font_color = Color.WEB_GREEN
		elif bonus_stat < 0:
			font_color = Color.DARK_RED
		stat_row_obj.find_child("Bonus").set("theme_override_colors/font_color",font_color)
		stat_row_obj.find_child("Bonus").set("theme_override_constants/outline_size",6)
		stat_row_obj.find_child("Bonus").set("theme_override_colors/font_outline_color",Color.BLACK)
		
		stat_row_obj.find_child("Total").text = str(base_stat + bonus_stat)
		stat_row_obj.find_child("Total").set("theme_override_colors/font_color",Color.WHITE)
		stat_row_obj.find_child("Total").set("theme_override_constants/outline_size",6)
		stat_row_obj.find_child("Total").set("theme_override_colors/font_outline_color",Color.BLACK)
		$CanvasLayer/Background/MarginContainer/VBoxContainer/Stats.add_child(stat_row_obj)
		
		if stat < ItemHandler.StatType.size()-1:
			$CanvasLayer/Background/MarginContainer/VBoxContainer/Stats.add_child(seperator.instantiate())

func _input(event):
	if event.is_action_pressed("openStatMenu"):
		trigger_menu()

func trigger_menu():
	is_open = !is_open
	$CanvasLayer/InteractionSymbol.visible = !is_open
	$CanvasLayer/Background/CloseButton.visible = is_open
	get_tree().paused = is_open
	
	if is_open:
		load_stats()
		$CanvasLayer/AnimationPlayer.play("open")
	else:
		$CanvasLayer/AnimationPlayer.play_backwards("open")
		
	


func _on_interaction_symbol_button_pressed():
	trigger_menu()


func _on_close_button_button_pressed():
	trigger_menu()
