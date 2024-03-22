extends Node2D
class_name Puddle
var element: Element
var _element_handler: ElementHandler = ElementHandler.new()
var damage: float
var enemy_list : Array[Enemy]
@export var life_time: float
@export var proc_delay: float
# Called when the node enters the scene tree for the first time.

func _ready():
	$Timer.wait_time = proc_delay
	$Timer.start()
	$DeathTimer.wait_time = life_time
	$DeathTimer.start()
	match element.value:
		Elements.ElementType.ELECTRO:
			$Sprite2D.texture = load("res://assets/InRunItems/Flasks/puddles1.png")
		Elements.ElementType.FIRE:
			$Sprite2D.texture = load("res://assets/InRunItems/Flasks/puddles2.png")
		Elements.ElementType.ICE:
			$Sprite2D.texture = load("res://assets/InRunItems/Flasks/puddles3.png")
		Elements.ElementType.NATURE:
			$Sprite2D.texture = load("res://assets/InRunItems/Flasks/puddles4.png")
		Elements.ElementType.POISON:
			$Sprite2D.texture = load("res://assets/InRunItems/Flasks/puddles5.png")
		Elements.ElementType.WIND:
			$Sprite2D.texture = load("res://assets/InRunItems/Flasks/puddles6.png")
	_element_handler.add_element(element.value)


func effect():
	for enemy in enemy_list:
		enemy.take_damage(damage / (life_time / proc_delay) , _element_handler, self)


func _on_area_2d_body_entered(body):
	if body.is_in_group("Enemy"):
		enemy_list.append(body)
	
	
	

func _on_area_2d_body_exited(body):
	if body.is_in_group("Enemy"):
		enemy_list.erase(body)


func _on_timer_timeout():
	if enemy_list.size() > 0:
		effect()
	$Timer.start()


func _on_death_timer_timeout():
	queue_free()
