extends Node2D
class_name Puddle
var element: Elements.ElementType
var enemy_list : Array[Enemy]
@export var life_time: float
# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.



func electro_effect():
	for enemy in enemy_list:
		print(enemy.name)


func _on_area_2d_body_entered(body):
	if body.is_in_group("Enemy"):
		enemy_list.append(body)
	
	
	

func _on_area_2d_body_exited(body):
	if body.is_in_group("Enemy"):
		enemy_list.erase(body)


func _on_timer_timeout():
	if enemy_list.size() > 0:
		match element:
			Elements.ElementType.ELECTRO:
				electro_effect()
			Elements.ElementType.ICE:
				print("IC")
			Elements.ElementType.FIRE:
				print("NA")
			Elements.ElementType.NATURE:
				print("EL")
			Elements.ElementType.WIND:
				print("WI")
			Elements.ElementType.POISON:
				print("PO")
			_:
				print("NO")
	$Timer.start()


func _on_death_timer_timeout():
	queue_free()
