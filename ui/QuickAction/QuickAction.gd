class_name QuickAction
extends Node2D

@onready var sprites : AnimatedSprite2D = $CanvasLayer/Panel/AnimatedSprite2D
const spacer = 6
var current_element : int = 0
var counter : int = 0
var element_count : int = 6
var elements : Array[String] = ["electro", "fire", "ice", "nature", "poison", "wind"]

func _ready():
	sprites.play("electro")

func _input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_next_element(1)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_next_element(-1)
		if event.button_index == MOUSE_BUTTON_RIGHT && event.is_released():
			print("Enhance with Element: ", elements[current_element])
			
func set_next_element(next : int):
	counter = counter + next
	current_element = (counter / spacer)  % 6
	print(current_element)
	sprites.animation = elements[current_element]
