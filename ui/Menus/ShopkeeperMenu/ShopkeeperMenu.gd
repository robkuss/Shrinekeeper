extends Node2D

@export var weapons : Array[Weapon]
var selected_slot: ShopSlot
@onready var player:Player = get_tree().get_first_node_in_group("Player")
@onready var weapon_handler : WeaponHandler = player.find_child("WeaponHandler")
@onready var material_handler : MaterialHandler = player.find_child("material_handler")

func _ready():
	material_handler.add_material(15000)
	get_tree().paused = true
	for i in range(8):
		var shop_slot: ShopSlot = load("res://ui/Menus/ShopkeeperMenu/shop_slot.tscn").instantiate()
		if weapons.size() > i:
			shop_slot.weapon = weapons[i]
			if i > 2:
				shop_slot.is_owned = false
		%Weapons.add_child(shop_slot)
	for connecting_slot in %Weapons.get_children():
		connecting_slot.selected.connect(weapon_selected)
		connecting_slot.unselected.connect(weapon_unselected)
	update_icons()


func weapon_selected(shop_slot : ShopSlot):
	selected_slot = shop_slot
	if shop_slot.is_owned:
		if !weapon_is_equipped(selected_slot.weapon):
			%Equip1.disabled = false
			%Equip2.disabled = false
		else:
			%Equip1.disabled = true
			%Equip2.disabled = true
		%BuyButton.disabled = true
		%BuyButton.text = "SOLD"
	else:
		%Equip1.disabled = true
		%Equip2.disabled = true
		%BuyButton.text = str(selected_slot.weapon.price)
		if material_handler.amount >= selected_slot.weapon.price:
			%BuyButton.disabled = false
	for slot in %Weapons.get_children():
		if slot != selected_slot && slot.is_active:
			slot.unselect()
			
func weapon_unselected(shop_slot: ShopSlot):
	if selected_slot == shop_slot:
		%Equip1.disabled = true
		%Equip2.disabled = true
		%BuyButton.disabled = true
		selected_slot = null
		%BuyButton.text = "SOLD"
		
func _on_equip_1_pressed():
	if selected_slot:
		weapon_handler.equip_weapon_1(selected_slot.weapon)
	update_icons()
	selected_slot.unselect()
	weapon_unselected(selected_slot)
		


func _on_equip_2_pressed():
	if selected_slot:
		weapon_handler.equip_weapon_2(selected_slot.weapon)
	update_icons()
	selected_slot.unselect()
	weapon_unselected(selected_slot)


func _on_buy_button_pressed():
	if material_handler.amount >= selected_slot.weapon.price:
		selected_slot.buy()
		material_handler.add_material(-selected_slot.weapon.price)
		weapon_selected(selected_slot)
		

func _on_interaction_symbol_button_pressed():
	get_tree().paused = false
	queue_free()
	
	pass # Replace with function body.

func update_icons():
	%Equip1.icon = weapon_handler.weapons[0].get_icon()
	%Equip2.icon = weapon_handler.weapons[1].get_icon()

func weapon_is_equipped(weapon: Weapon):
	if weapon == weapon_handler.weapons[0] || weapon == weapon_handler.weapons[1]:
		return true
	return false
