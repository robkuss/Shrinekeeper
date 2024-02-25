class_name Weapon extends Resource

@export var name : String
@export var type : Weapons.WeaponType

@export_group("Stats")
@export_range(Weapons.StatBoundaries.MIN_DAMAGE,
	Weapons.StatBoundaries.MAX_DAMAGE) var damage : int
@export_range(Weapons.StatBoundaries.MIN_COMBAT_SPEED,
	Weapons.StatBoundaries.MAX_COMBAT_SPEED) var combat_speed : int

@export_group("Resources")
@export var scene : PackedScene

@export_subgroup("Sprites")
@export var neutral_img : Texture2D
@export var electro_img : Texture2D
@export var ice_img : Texture2D
@export var fire_img : Texture2D
@export var nature_img : Texture2D
@export var wind_img : Texture2D
@export var poison_img : Texture2D


func get_element_img(element: Elements.ElementType) -> Texture2D:
	return get(Elements.get_element_string(element).to_lower() + "_img")


func get_neutral_img() -> Texture2D:
	return neutral_img
