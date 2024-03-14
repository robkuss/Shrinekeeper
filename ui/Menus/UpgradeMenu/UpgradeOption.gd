extends Control
@export var basic_color = Color(1,1,1,1)
@export var hover_color = Color(0.8,0.8,0.8,1)
@export var common_color = Color.WHITE
@export var uncommon_color = Color.SKY_BLUE
@export var rare_color = Color.DARK_RED
@export var legendary_color = Color.PURPLE
var item: InRunItem
var mouse_is_over = false
signal option_pressed
@onready var stat_box = preload("res://ui/Menus/UpgradeMenu/stat_box.tscn")

func load_item( path: String):
	item = load(path).duplicate()
	$ItemIcon.texture = item.sprite
	$HoverBox/BackGround/HeaderBG/Title.text = item.item_name
	$HoverBox/BackGround/Description.text = item.description
	for stat in item.stats:
		var stat_box_obj = stat_box.instantiate()
		stat_box_obj.find_child("StatName").text = ItemHandler.get_stat_name(stat.stat_type)
		stat_box_obj.find_child("StatName").set("theme_override_colors/font_color",ItemHandler.get_stat_color(stat.stat_type))
		var text: String = ""
		if stat.value >= 0:
			text += "+"
		text += str(stat.value)
		stat_box_obj.find_child("StatValue").text = text
		$HoverBox/Panel/MarginContainer/Stats.add_child(stat_box_obj)
	match item.rarity:
		InRunItem.Rarity.COMMON:
			$Paper.modulate = common_color
		InRunItem.Rarity.UNCOMMON:
			$Paper.modulate = uncommon_color
		InRunItem.Rarity.RARE:
			$Paper.modulate = rare_color
		InRunItem.Rarity.LEGENDARY:
			$Paper.modulate = legendary_color
func _on_mouse_entered():
	mouse_is_over = true
	$Background.modulate = hover_color
	$HoverBox.visible = true


func _on_mouse_exited():
	mouse_is_over = false
	$Background.modulate = basic_color
	$HoverBox.visible = false


func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.is_released() and mouse_is_over:
			option_pressed.emit()
