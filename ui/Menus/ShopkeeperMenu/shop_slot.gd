extends Control
class_name ShopSlot
var weapon: Weapon
var is_hovered: bool = false
var is_selected: bool = false
var is_active: bool = true
var is_owned: bool = true
@onready var save_system: SaveSystem = get_tree().root.get_child(0).find_child("SaveSystem")

signal selected(shop_slot: ShopSlot)
signal unselected(shop_slot: ShopSlot)
func _ready():
	unlock_saved_weapon()
	$ColorRect.color = Color(1,1,1,0.2)
	if weapon:
		$WeaponName.text = weapon.name
		$ItemTexture.texture = weapon.neutral_spriteframes.get_frame_texture("idle", 0)
		
		# micro-adjustments for position
		match weapon.name:
			"Sword":
				$ItemTexture.position.x = 42
				$ItemTexture.position.y = 31
			"Axe":
				$ItemTexture.position.x = 40
				$ItemTexture.position.y = 28
			"Bow":
				$ItemTexture.position.x = 26
				$ItemTexture.position.y = 22
			
		if is_owned:
			$HBoxContainer/Price.text = "SOLD"
		else:
			$HBoxContainer/Price.text = str(weapon.price)
	else: 
		is_active = false
	if !is_active:
		modulate = Color(0.5,0.5,0.5,0.5)
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		

func _on_texture_rect_mouse_entered():
	if is_active:
		is_hovered = true
		if !is_selected:
			$ColorRect.color = Color(1,1,1,0.5)


func _on_texture_rect_mouse_exited():
	if is_active:
		is_hovered = false
		if !is_selected:
			$ColorRect.color = Color(1,1,1,0.2)

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if is_hovered and event.is_released() :
			if !is_selected:
				select()
			else:
				unselect()
				unselected.emit(self)
			
func select():
	selected.emit(self)
	is_selected = true
	$ColorRect.color = Color(0.5,0.5,0.5,0.8)
	modulate = Color(0.85,0.85,0.85,1) 

func unselect():
	is_selected = false
	$ColorRect.color = Color(1,1,1,0.2)
	modulate = Color(1,1,1,1)

func buy():
	save_system.current_save.materials = get_tree().get_first_node_in_group("Player").find_child("material_handler").amount
	save_system.unlock_weapon(weapon.name)
	save_system.save_game()
	is_owned = true
	$HBoxContainer/Price.text = "SOLD"
	
func unlock_saved_weapon():
	if weapon:
		match weapon.name:
			"Sword":
				is_owned = save_system.current_save.unlocked_weapons[0]
			"Bow":
				is_owned = save_system.current_save.unlocked_weapons[1]
			"Spear":
				is_owned = save_system.current_save.unlocked_weapons[2]
			"Axe":
				is_owned = save_system.current_save.unlocked_weapons[3]
			"MagicStaff":
				is_owned = save_system.current_save.unlocked_weapons[4]
