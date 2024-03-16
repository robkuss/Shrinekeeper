extends TextureRect
var is_new : bool = false
var item
var is_hovered: bool = false
var stat_offset = 6

signal button_pressed

func _ready():
	$ColorRect.color = Color(1,1,1,0.3)
	$Stats.grow_vertical = 0
	texture = item.item.sprite
	$NameLabel.text = item.item.item_name
	$AmountLabel.text = str(item.amount)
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
		$Stats.add_child(statbox)
		stat_offset += 9
	if is_new:
		$ColorRect.visible = true
		$AnimationPlayer.play("new_item")
		
func _process(delta):
	if is_hovered:
		$Stats.position = global_position  - Vector2(0, stat_offset)
	
func _on_mouse_entered():
	is_hovered = true
	$Stats.visible = true
	$NameLabel.visible = true
	
	if is_new:
		is_new = false
		#$ColorRect.visible = false
		$AnimationPlayer.stop()
		
	$ColorRect.color = Color(1,1,1,0.3)

func _on_mouse_exited():
	is_hovered = false
	$Stats.visible = false
	$NameLabel.visible = false
	$ColorRect.color = Color(1,1,1,0.1)
	
func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if is_hovered and event.is_released() :
			button_pressed.emit()
			
func update_amount():
	$AmountLabel.text = str(item.amount)


func _on_button_pressed():
	if !get_tree().paused:
		var inspector = load("res://ui/ItemDisplay/ItemInspection.tscn").instantiate()
		inspector.item = item
		get_tree().paused = true
		add_child(inspector)

	
func remove():
	$AnimationPlayer.play("remove")
	


func _on_animation_player_animation_finished(anim_name):
	if anim_name == "remove":
		queue_free()
