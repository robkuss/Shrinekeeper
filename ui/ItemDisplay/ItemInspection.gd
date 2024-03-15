extends Node2D
var item
var common_color = Color.WHITE
var uncommon_color = Color.SKY_BLUE
var rare_color = Color.DARK_RED
var legendary_color = Color.PURPLE

# Called when the node enters the scene tree for the first time.
func _ready():
	$CanvasLayer/TextureRect/MarginContainer/VBoxContainer/Header.text = item.item.item_name
	$CanvasLayer/TextureRect/MarginContainer/VBoxContainer/Header.set("theme_override_colors/font_color",InRunItem.get_rarity_color(item.item.rarity))
	for stat in item.item.stats:
		var statbox = load("res://ui/Menus/UpgradeMenu/stat_box.tscn").instantiate()
		statbox.find_child("StatName").text = ItemHandler.get_stat_name(stat.stat_type)
		statbox.find_child("StatName").set("theme_override_colors/font_color",ItemHandler.get_stat_color(stat.stat_type))
		statbox.find_child("StatName").set("theme_override_constants/outline_size",4)
		statbox.find_child("StatName").set("theme_override_colors/font_out_line_color",Color.WHITE)
		var text: String = ""
		if stat.value >= 0:
			text += "+"
		text += str(stat.value)
		statbox.find_child("StatValue").text = text
		statbox.find_child("StatValue").set("theme_override_colors/font_color",Color.BLACK)
		statbox.find_child("StatValue").set("theme_override_colors/font_color",Color.BLACK)
		statbox.find_child("StatValue").set("theme_override_constants/outline_size",4)
		$CanvasLayer/TextureRect/MarginContainer/VBoxContainer/VBoxContainer/HBoxContainer/ColorRect2/MarginContainer/Stats.add_child(statbox)
	$CanvasLayer/TextureRect/MarginContainer/VBoxContainer/VBoxContainer/Descrption.text = item.item.description
	$CanvasLayer/TextureRect/MarginContainer/VBoxContainer/VBoxContainer/HBoxContainer/ItemTexture.texture = item.item.sprite


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_delete_button_pressed():
	var item_handler: ItemHandler = get_tree().get_first_node_in_group("Player").find_child("ItemHandler")
	item_handler.unequip_item(item.item)
	get_tree().paused = false
	queue_free()
	pass # Replace with function body.


func _on_interaction_symbol_button_pressed():
	get_tree().paused = false
	queue_free()
	pass # Replace with function body.
