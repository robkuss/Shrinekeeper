extends CharacterBody2D

class_name Enemy

@export_category("Stats")
@export var health: float = 200.0
@export var movement_speed: float = 10.0
@export var attack_power: float = 10.0
@export var attack_speed: float = 1.0
@export var attack_range: float = 200.0
@export_category("DropChance")
@export_range(0.0, 1.0) var element_dc: float = 1
@export_range(0.0, 1.0) var heart_dc: float
var in_weapon_range: bool = false
@onready var element_handler: ElementHandler = %ElementHandler
@onready var dungeon: Dungeon = get_tree().root.get_node("Main/Dungeon")

signal is_killed
signal damage_taken(dmg: float)
func _ready():
	$HitBox/CollisionShape2D.shape.radius = attack_range
	damage_taken.connect(dungeon.add_damage_dealt)
	is_killed.connect(dungeon.add_kill)


func death():
	is_killed.emit()
	drops()
	queue_free()


func drops():
	if !element_handler.get_elements_values().is_empty() && randf() <= element_dc:
		var element_orb: ElementalOrb = load("res://items/elementalOrb/elementalOrb.tscn").instantiate()
		element_orb.type = element_handler.get_elements_values().pick_random()
		element_orb.global_position = global_position
		dungeon.current_room.add_child(element_orb)
		print("I dropped my Element")
	if randf() <= heart_dc:
		var heart_scene : PackedScene = load("res://entities/drops/heart/heart.tscn")
		var heart_node : Node2D = heart_scene.instantiate()
		heart_node.global_position = global_position
		dungeon.current_room.add_child(heart_node)
		print("I dropped a heart")

func take_damage(damage : float, element : Element = null, temp_handler : ElementHandler = ElementHandler.new()):
	if element != null:
		temp_handler.add_element(element.value)
	var eff = temp_handler.calculate_effectiveness(element_handler)
	var new_damage = damage * eff
	damage_taken.emit(new_damage)
	spawn_dmg_number(new_damage, eff)
	health = max(0, health - new_damage)
	print("Damage: ", new_damage, " - Factor: ", eff, " - Damage total: ", damage)
	$AnimationPlayer.play("hit_effect")
	print("New health: ", health)
	if health == 0:
		death()

func _on_weapon_hit(properties: Dictionary):
	if in_weapon_range:
		take_damage(properties["damage"], null,properties["elements"])
		
#		var eff = properties["elements"].calculate_effectiveness(element_handler)
#		var damage = properties["damage"] * eff
#		print("Damage: ", properties["damage"], " - Factor: ", eff, " - Damage total: ", damage)
#		health = max(0, health - damage)
#		$AnimationPlayer.play("hit_effect")
#		print("New health: ", health)
#		if health == 0:
#			death()

func spawn_dmg_number(dmg: float, eff:float):
	var number_obj: PopupText = load("res://ui/PopupText/PopupText.tscn").instantiate()
	number_obj.global_position = global_position
	number_obj.text = str(dmg)
	if eff < 1:
		number_obj.color = Color.DIM_GRAY
	elif eff == 1:
		number_obj.color = Color.WHITE
	else:
		number_obj.color = Color.DARK_RED
	dungeon.current_room.add_child(number_obj)

func _on_area_2d_area_entered(area):
	if area.is_in_group("WeaponHitbox"):
		in_weapon_range = true


func _on_area_2d_area_exited(area):
	if area.is_in_group("WeaponHitbox"):
		in_weapon_range = false
