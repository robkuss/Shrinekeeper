extends CharacterBody2D

class_name Enemy

@export_category("Stats")
@export var health: float = 200.0
@export var movement_speed: float = 10.0
@export var attack_power: float = 10.0
@export var attack_speed: float = 1.0
@export var attack_range: float = 200.0;
@export_category("DropChance")
@export_range(0.0, 1.0) var element_dc: float = 0.5
@export_range(0.0, 1.0) var heart_dc: float
@onready var element_handler: ElementHandler = %ElementHandler
@onready var dungeon: Dungeon = get_tree().root.get_node("Main/Dungeon")

#Status effect vars
var is_stunned: bool = false
# for slow
var is_slowed: bool = false
var speed_factor : float = 1
#signals
signal is_killed
signal damage_taken(dmg: float, enemy: Enemy, source)

func _ready():
	$HitBox/CollisionShape2D.shape.radius = attack_range
	damage_taken.connect(dungeon.add_damage_dealt)
	is_killed.connect(dungeon.add_kill)
	attack_power *= dungeon.dungeon_settings.enemy_strength_mult
	health *= dungeon.dungeon_settings.enemy_strength_mult
	$AnimatedSprite2D.material = $AnimatedSprite2D.material.duplicate()
	($AnimatedSprite2D.material as ShaderMaterial).set_shader_parameter("redness", 0.6)
	($AnimatedSprite2D.material as ShaderMaterial).set_shader_parameter("blue_green", 0.2)
	($AnimatedSprite2D.material as ShaderMaterial).set_shader_parameter("hit_oppacity", 0.0)
	print(health)
# also mit der funktion sollen gegner gemoved werden. fuer stuns undso
func move(dir: Vector2, speed: float = movement_speed):
	speed *= speed_factor
	
	if !is_stunned:
		velocity = dir * speed		
	else:
		velocity = Vector2.ZERO
	move_and_slide()
	
func death():
	is_killed.emit()
	drops()
	queue_free()


func drops():
	if !element_handler.get_elements_values().is_empty() && randf() <= element_dc:
		var element_orb: ElementalOrb = load("res://items/elementalOrb/elementalOrb.tscn").instantiate()
		
		element_orb.type = choose_element()#element_handler.get_elements_values().pick_random()
		element_orb.global_position = global_position
		dungeon.current_room.add_child(element_orb)
		print("I dropped my Element")
	if randf() <= heart_dc:
		var heart_scene : PackedScene = load("res://entities/drops/heart/heart.tscn")
		var heart_node : Node2D = heart_scene.instantiate()
		heart_node.global_position = global_position
		dungeon.current_room.add_child(heart_node)
		print("I dropped a heart")

func choose_element():
	var own_element = element_handler.get_elements_values().front()
	var type = randf()
	if type >= 0.5:
		return own_element
	else:
		return ((type * 10) as int) if type != own_element else Elements.ElementType.POISON

func take_damage(damage : float, elements : ElementHandler = ElementHandler.new(), source = null):
	if elements == null:
		elements = ElementHandler.new()
	var eff = elements.calculate_effectiveness(element_handler)
	var new_damage = damage * eff
	damage_taken.emit(new_damage,self,source)
	spawn_dmg_number(new_damage, eff)
	health = max(0, health - new_damage)
	print("Damage: ", new_damage, " - Factor: ", eff, " - Damage total: ", damage)
	$AnimationPlayer.play("hit_effect")
	print("New health: ", health)
	if health == 0:
		death()


func _on_weapon_hit(damage: float, elements: ElementHandler, weapon: BaseWeapon):
	take_damage(damage, elements, weapon)


func spawn_dmg_number(dmg: float, eff:float):
	var color: Color
	if eff < 1:
		color = Color.DIM_GRAY
	elif eff == 1:
		color = Color.WHITE
	else:
		color = Color.DARK_RED
	spawn_status_text(str(dmg), color)

#jetzt auch fuer text

func spawn_status_text(text:String, color:Color):
	var number_obj: PopupText = load("res://ui/PopupText/PopupText.tscn").instantiate()
	number_obj.global_position = global_position + Vector2(randi_range(-16,16),randi_range(-16,16))
	number_obj.text = text
	number_obj.color = color
	dungeon.current_room.add_child(number_obj)
	
func _on_area_2d_area_entered(area):
	if area.is_in_group("WeaponHitbox"):
		var weapon = area.get_parent().get_parent()
		if weapon.has_signal("hit"):
			weapon.hit.connect(_on_weapon_hit)


func _on_area_2d_area_exited(area):
	if area.is_in_group("WeaponHitbox"):
		var weapon = area.get_parent().get_parent()
		if weapon.has_signal("hit"):
			weapon.hit.disconnect(_on_weapon_hit)

#braucht keine erklaerung i guess
func stun():
	is_stunned = true
	await get_tree().create_timer(0.1).timeout
	spawn_status_text("STUNNNED",Color(0.2,0.2,0.2))
	
func unstun():
	is_stunned = false
	
func slow(slow_factor: float):
	is_slowed = true
	speed_factor = slow_factor
	await get_tree().create_timer(0.1).timeout
	spawn_status_text("SLOWED",Color(0.2,0.2,0.2))
	
func unslow():
	is_slowed = false
	speed_factor = 1
