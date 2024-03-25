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
var outOfFocus : bool = true
var noElements : bool = true

func _ready():
	player.orb_collected.connect(_on_orb_collected)
	player.armor_enhanced.connect(_on_dialog_enhancement)
	element_handler = player.get_node("ElementHandler")
	weapon_handler = player.get_node("WeaponHandler")
	weapon_handler.dialog_enhancement.connect(_on_dialog_enhancement)
	timer.timeout.connect(_on_timeout)
	update_elements_count()
	timer.start(1.5)

func _input(event):
	if event is InputEventMouseButton:
#		if outOfFocus:
#			outOfFocus = false
#			$AnimationPlayer.play("fade_in")
#		timer.start(1.5)
		if !noElements:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				set_next_element(1)
				if outOfFocus:
					outOfFocus = false
					$AnimationPlayer.play("fade_in")
					timer.start(1.5)
				#$CanvasLayer.visible = !noElements
			if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				set_next_element(-1)
				if outOfFocus:
					outOfFocus = false
					$AnimationPlayer.play("fade_in")
					timer.start(1.5)
				#$CanvasLayer.visible = !noElements
			if event.button_index == MOUSE_BUTTON_RIGHT && event.is_released():
				#$CanvasLayer.visible = !noElements
				if outOfFocus:
					outOfFocus = false
					$AnimationPlayer.play("fade_in")
					timer.start(1.5)
				enhance_weapon()
				
	if event is InputEventKey:
		if event.keycode > KEY_0 && event.keycode <= KEY_6:
			var index = event.keycode - KEY_0 - 1
			if event.is_released():
				if elements_count[index] != 0:
					current_element = index
					counter = current_element * spacer
					sprites.animation = elements[current_element]
					$CanvasLayer/Panel/Label.text = str(elements_count[current_element]) + "x"
				if outOfFocus:
					outOfFocus = false
					$AnimationPlayer.play("fade_in")
					timer.start(1.5)
			
func set_next_element(next : int):
	counter = (counter + next)
	current_element = (counter / spacer)  % 6
	if current_element < 0:
		current_element = 5
		counter = 5 * spacer
	while elements_count[current_element] == 0:
		counter = (counter + spacer * next) % (spacer * 6) + 4
		current_element = (current_element + next) % 6
		if current_element < 0:
			current_element = 5
			counter = 5 * spacer
	sprites.animation = elements[current_element]
	$CanvasLayer/Panel/Label.text = str(elements_count[current_element]) + "x"
	
func enhance_weapon():
	#element_handler.remove_element(current_element)
	
	if weapon_handler.add_element_to_weapon(weapon_handler.active_weapon, current_element):
		element_handler.remove_element(current_element)
		elements_count[current_element] -= 1
		var start_index = current_element
		if elements_count[current_element] == 0:
			if !element_handler.element_stacks.is_empty():
				current_element = element_handler.element_stacks.keys()[0].value
				sprites.animation = elements[current_element]
				$CanvasLayer/Panel/Label.text = str(elements_count[current_element]) + "x"
			else:
				handle_empty_slot()
				#noElements = true
				#$CanvasLayer.visible = false
		$CanvasLayer/Panel/Label.text = str(elements_count[current_element]) + "x"
	
func update_elements_count():
	var el_types = element_handler.element_stacks.keys()
	if el_types.size() != 0:
		noElements = false
		for e in el_types:
			elements_count[e.value] = element_handler.element_stacks[e]
		sprites.play(elements[current_element])
		$CanvasLayer/Panel/Label.text = str(elements_count[0]) + "x"
	else:
		handle_empty_slot()

func handle_empty_slot():
	noElements = true
	sprites.visible = false
	$CanvasLayer/Panel/Label.text = ""
	
func _on_timeout():
	$AnimationPlayer.play_backwards("fade_in")
	outOfFocus = true
	#$CanvasLayer.visible = false

#Originaly used to react to dialog enhancement now too armor enhancement
func _on_dialog_enhancement(element):
	elements_count[element] -= 1
	if elements_count.all(func(x): return x == 0):
		handle_empty_slot()
#		noElements = true
#		sprites.visible = false
#		$CanvasLayer/Panel/Label.text = ""
	else:
		$CanvasLayer/Panel/Label.text = str(elements_count[current_element]) + "x"

func _on_orb_collected(type : int):
	if noElements:
		sprites.visible = true
		current_element = type
		sprites.play(elements[current_element])
	elements_count[type] += 1
	$CanvasLayer/Panel/Label.text = str(elements_count[current_element]) + "x"
	noElements = false
