class_name Weapon extends Resource

@export var name : String
@export var type : Weapons.WeaponType
@export var price : int = 10000
@export var str_scaling : int
@export var dex_scaling : int
@export var mag_scaling : int

@export_group("Stats")
@export_range(Weapons.StatBoundaries.MIN_DAMAGE,
	Weapons.StatBoundaries.MAX_DAMAGE) var damage : int
@export_range(Weapons.StatBoundaries.MIN_COMBAT_SPEED,
	Weapons.StatBoundaries.MAX_COMBAT_SPEED) var combat_speed : int

@export_group("Resources")
@export var scene : PackedScene

@export_subgroup("Sprites")
@export var neutral_spriteframes : SpriteFrames
@export var electro_spriteframes : SpriteFrames
@export var ice_spriteframes : SpriteFrames
@export var fire_spriteframes : SpriteFrames
@export var nature_spriteframes : SpriteFrames
@export var wind_spriteframes : SpriteFrames
@export var poison_spriteframes : SpriteFrames

@export_subgroup("Icons")
@export var neutral_icon : Texture2D
@export var electro_icon : Texture2D
@export var ice_icon : Texture2D
@export var fire_icon : Texture2D
@export var nature_icon : Texture2D
@export var wind_icon : Texture2D
@export var poison_icon : Texture2D

var _current_spriteframes: SpriteFrames
var _elements: ElementHandler

signal element_changed
############################## FUNCTIONS ##############################

func get_element_spriteframes(element: Elements.ElementType) -> SpriteFrames:
	if (Elements.is_valid_element(element)):
		return get(Elements.get_element_string(element).to_lower() + "_spriteframes")
	return get_neutral_spriteframes()
	

func get_neutral_spriteframes() -> SpriteFrames:
	return neutral_spriteframes
	

func initialize(spriteframes: SpriteFrames, element_handler: ElementHandler):
	_current_spriteframes = spriteframes
	_elements = element_handler


func get_current_spriteframes() -> SpriteFrames:
	return _current_spriteframes
	

func set_current_spriteframes(spriteframes: SpriteFrames):
	_current_spriteframes = spriteframes
	
func get_icon() -> Texture2D:
	if _elements.element_stacks.keys().front() != null:
		return get(Elements.get_element_string(_elements.element_stacks.keys().front().value).to_lower() + "_icon")
	else:
		return neutral_icon

func get_elements() -> ElementHandler:
	return _elements


func add_element(element: Elements.ElementType) -> SpriteFrames:
	_elements.add_element(element)
	set_current_spriteframes(get_element_spriteframes(element))
	return get_current_spriteframes()	

func remove_element(element: Elements.ElementType) -> SpriteFrames:
	_elements.remove_element(element)
	set_current_spriteframes(get_neutral_spriteframes())
	element_changed.emit()
	return get_current_spriteframes()
