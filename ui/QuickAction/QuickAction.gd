class_name QuickAction
extends Node2D

@onready var sprites : AnimatedSprite2D = $CanvasLayer/Panel/AnimatedSprite2D
@onready var timer : Timer = $Timer
@onready var player : Player = get_tree().get_first_node_in_group("Player")
const spacer = 6
var current_element : int = 0
var counter : int = 0
var element_count : int = 6
var elements : Array[String] = ["electro", "ice", "fire", "nature", "wind", "poison"]
var elements_count : Array = [0, 0, 0, 0, 0, 0]
var element_handler : ElementHandler
var weapon_handler : WeaponHandler
func _ready():
	player.orb_collected.connect(_on_orb_collected)
	sprites.play("electro")
	element_handler = player.get_node("ElementHandler")
	weapon_handler = player.get_node("WeaponHandler")
	timer.timeout.connect(_on_timeout)
	update_elements_count()

func _input(event):
	if event is InputEventMouseButton:
		timer.start(1.5)
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_next_element(1)
			$CanvasLayer.visible = true
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_next_element(-1)
			$CanvasLayer.visible = true
		if event.button_index == MOUSE_BUTTON_RIGHT && event.is_released():
			$CanvasLayer.visible = true
			enhance_weapon()
			print("Enhance with Element: ", elements[current_element])
			
func set_next_element(next : int):
	counter = (counter + next)
	current_element = absi(counter / spacer)  % 6
	while elements_count[current_element] == 0:
		counter += (spacer * next)
		current_element = absi(current_element + next) % 6
	print("Counter: ", counter)
	print("Current Element: ", current_element)
	sprites.animation = elements[current_element]
	
func enhance_weapon():
	#element_handler.remove_element(current_element)
	
	print("Current Element: ", current_element)
	weapon_handler.add_element_to_weapon(weapon_handler.active_weapon, current_element)
	
func update_elements_count():
	var el_types = element_handler.element_stacks.keys()
	for e in el_types:
		elements_count[e.value] = element_handler.element_stacks[e]
	print("I have: ", elements_count)
	
func _on_timeout():
	$CanvasLayer.visible = false
	
func _on_orb_collected(type : int):
	print("Collected: ", elements[type], " ", elements_count[type])
	elements_count[type] += 1
