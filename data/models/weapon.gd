class_name Weapon extends Resource

@export var name : String
@export var type : Weapons.WeaponType
@export var price : int = 10000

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

var _current_sprite: Texture2D
var _elements: ElementHandler

############################## FUNCTIONS ##############################

func get_element_img(element: Elements.ElementType) -> Texture2D:
	if(Elements.is_valid_element(element)):
		return get(Elements.get_element_string(element).to_lower() + "_img")
	return get_neutral_img()


func get_neutral_img() -> Texture2D:
	return neutral_img


func initialize(sprite: Texture2D, element_handler: ElementHandler):
	_current_sprite = sprite
	_elements = element_handler


func get_current_sprite() -> Texture2D:
	return _current_sprite


func set_current_sprite(sprite: Texture2D):
	_current_sprite = sprite


func get_elements() -> ElementHandler:
	return _elements


func add_element(element: Elements.ElementType) -> Texture2D:
	_elements.add_element(element)
	set_current_sprite(get_element_img(element))
	return get_current_sprite()
	
func remove_element(element: Elements.ElementType) -> Texture2D:
	_elements.remove_element(element)
	set_current_sprite(get_neutral_img())
	return get_current_sprite()
