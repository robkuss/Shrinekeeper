extends CharacterBody2D
class_name Player

const BASE_SPEED = 175.0
const BASE_ATK = 30
#speeding up or slowing down from 0 to SPEED takes this many frames
const INERTIA = 6

const DASH_DURATION = 0.1
const DASH_BOOST = 3
const DASH_COOLDOWN = 2.5

@export var base_health = 100.0
@export var base_strength = 1.0
@export var base_dex = 1.0
@export var base_magic = 1.0
@export var base_dash_cd = 0.01
@export var base_attack_speed = 1.0
@export var base_speed = 1.0
@export var base_armor = 10.0
@export var base_flask = 1.0

@onready var  armor_element: ElementHandler = $ArmorElementHandler



@onready var stats_array : Array[float] = [
	base_health, base_strength, base_dex, base_magic, base_dash_cd, base_attack_speed, base_speed, base_armor, base_flask
	]
@export var health = base_health
var SPEED = BASE_SPEED

signal health_updated
signal flask_update
signal orb_collected
signal armor_enhanced

@onready var dash_timer = %DashTimer
@onready var element_handler: ElementHandler = %ElementHandler

#variables for healing flask


@onready var stat_index_dict = {
	ItemHandler.StatType.HEALTH : 0,
	ItemHandler.StatType.STRENGTH : 1,
	ItemHandler.StatType.DEXTERITY : 2,
	ItemHandler.StatType.MAGIC : 3,
	ItemHandler.StatType.DASHCD : 4,
	ItemHandler.StatType.ATTACKSPEED : 5,
	ItemHandler.StatType.SPEED : 6,
	ItemHandler.StatType.ARMOR : 7,
	ItemHandler.StatType.FLASK : 8
}

var total_flask_uses = 2
var current_flask_uses = 2

var dashing = false
var dash_blocked = false

@export_subgroup("Sprites")
@export var neutral_img : Texture2D
@export var electro_img : Texture2D
@export var ice_img : Texture2D
@export var fire_img : Texture2D
@export var nature_img : Texture2D
@export var wind_img : Texture2D
@export var poison_img : Texture2D

@onready var current_sprite : Texture2D = neutral_img

signal attack
signal charge
signal interact
signal taking_damage(dmg:float)

var walk_sound_dir = "res://sounds/minecraft/"
var number_grass_sounds = 6

var has_charged = false

var current_element_string : String

func _ready():
	$ItemHandler.item_equipped.connect(update_stats)
	$ItemHandler.item_unequipped.connect(_on_item_unequip)
	$PermUpgradeHandler.stat_upgraded.connect(_on_stat_upgrade)
	$PermUpgradeHandler.stats_upgraded.connect(_on_stats_upgrade)
	%AnimatedSprite2D.connect("frame_changed", _change_walk_sound)
	position.x = 320
	position.y = 180
	apply_perm_upgrades()

func _physics_process(delta):
	if Input.is_action_just_pressed("attack"):
		if ($WeaponHandler.active_weapon.name == "Bow"):
			has_charged = true
			charge.emit(stats_array.slice(1,4), stats_array[5])
		else:
			attack.emit(stats_array.slice(1,4), stats_array[5])
		
	if Input.is_action_just_released("attack"):
		if ($WeaponHandler.active_weapon.name == "Bow" && has_charged):
			attack.emit(stats_array.slice(1,4), stats_array[5])
	
	var direction_lr = Input.get_axis("ui_left", "ui_right")
	var direction_ud = Input.get_axis("ui_up", "ui_down")
	var SPEED = BASE_SPEED * stats_array[6]
	
	if Input.is_action_just_pressed("ui_accept") and not dash_blocked:
		dashing = true
		dash_blocked = true
		velocity.x = direction_lr * SPEED * DASH_BOOST / (1.414 if direction_ud else 1)
		velocity.y = direction_ud * SPEED * DASH_BOOST / (1.414 if direction_lr else 1)
		dash_timer.start(DASH_DURATION)
	
	if not dashing:
		if direction_ud:
			if direction_ud > 0:
				velocity.y = min(direction_ud * SPEED, (direction_ud * SPEED / INERTIA) + velocity.y);
			else:
				velocity.y = max(direction_ud * SPEED, (direction_ud * SPEED / INERTIA) + velocity.y);
		else:
			#cap at SPEED in case a dash just finished
			if (velocity.y > SPEED if velocity.y > 0 else velocity.y < -SPEED):
				velocity.y = SPEED if velocity.y > 0 else -SPEED
			velocity.y = move_toward(velocity.y, 0, SPEED / INERTIA)
		
		if direction_lr:
			if direction_lr > 0:
				velocity.x = min(direction_lr * SPEED, (direction_lr * SPEED / INERTIA) + velocity.x);
			else:
				velocity.x = max(direction_lr * SPEED, (direction_lr * SPEED / INERTIA) + velocity.x);
		else:
			#cap at SPEED in case a dash just finished
			if (velocity.x > SPEED if velocity.x > 0 else velocity.x < -SPEED):
				velocity.x = SPEED if velocity.x > 0 else -SPEED
			velocity.x = move_toward(velocity.x, 0, SPEED / INERTIA)
			
		if !armor_element.get_elements_values().is_empty():
			current_element_string = Elements.get_element_string(armor_element.get_elements_values().front()).to_lower()
		else:
			current_element_string = "neutral"
		%AnimatedSprite2D.play(current_element_string + "_idle" if velocity.x == 0 and velocity.y == 0 else current_element_string + "_run")
		
		if get_global_mouse_position().x > position.x:
			%AnimatedSprite2D.flip_h = false
			if velocity.x < 0:
				$AnimatedSprite2D.play_backwards(current_element_string +"_run")
		else:
			%AnimatedSprite2D.flip_h = true
			if velocity.x > 0:
				$AnimatedSprite2D.play_backwards(current_element_string + "_run")
				
	if Input.is_action_just_pressed("interact"):
		interact.emit()
		
	if Input.is_action_just_pressed("heal"):
		use_flask()
	
	if Input.is_action_just_pressed("switchWeapon"):
		if !$ProgressBar.visible:
			switch_weapon()	
	##Attack CoolDown Progressbar:
	update_weapon_cooldown_bar()
		
	move_and_slide()

func _on_dash_timer_timeout():
	if dashing:
		dashing = false
		dash_timer.start(DASH_COOLDOWN *(1- stats_array[4]))
	else:
		dash_blocked = false
		

func use_flask():
	if current_flask_uses > 0:
		receive_healing(stats_array[8])
		current_flask_uses -= 1
		flask_update.emit()
	else:
		print("flask is empty")

func receive_healing(heal : float):
	var max_health = stats_array[0]
	health = min(health + heal, max_health)
	health_updated.emit()
	print("healed: ", heal, " health\n ", "Health: ", health)
		
func take_damage(dmg : float, temp_handler: ElementHandler):
	var eff = temp_handler.calculate_effectiveness(armor_element)
	var total_dmg: float = (eff * dmg) * (100/(100 + stats_array[7])) # armor calc like LoL
	
	taking_damage.emit(total_dmg)
	health -= total_dmg
	$AudioStreamPlayer.play()
	%AnimationPlayer.play("hit_effect")
	
	health_updated.emit()
	print("Health Left: ", health)
	if health <= 0:
		game_over()
		print("I guess I died")
		
func update_stats(inv_item : ItemHandler.InventoryItem):
	var item = inv_item.item
	var item_stats : Array[Stat] = item.stats
	print("Collected: ", item.item_name,"With Stat: ",item.stats)
	for stat in item_stats:
		var index = stat_index_dict[stat.stat_type]
		print("Old Value: ", stats_array[index])
		stats_array[index] += stat.value
		print("New Value: ", stats_array[index])
		print("Enhanced ",ItemHandler.get_stat_name(stat.stat_type), " by ", stat.value, " Points")
		

func _on_item_unequip(item : InRunItem):
	print("Unequiped Item: ", item.item_name)
	var item_stats : Array[Stat] = item.stats
	for stat in item_stats:
		var index = stat_index_dict[stat.stat_type]
		print("Old Value: ", stats_array[index])
		stats_array[index] -= stat.value
		print("New Value: ", stats_array[index])
		print("Changed ",ItemHandler.get_stat_name(stat.stat_type), " by ", stat.value, " Points")

func reset_temp_stats():
	apply_perm_upgrades()
	
func reset_elements():
	print("remove all elements")

func apply_perm_upgrades():
	var upgrade_stats : Array[float] = $PermUpgradeHandler.get_current_upgrades()
	for i in upgrade_stats.size():
		stats_array[i] = upgrade_stats[i]
	health = stats_array[0]
	print("I have ", health, " Health")
	print("upgrade_stats: ", upgrade_stats)

#Sorry Selina, dass hier wieder rumgepfuscht wird, aber ich brauch ne methode um den 
# total value von einem Stat zu bekommen, sonnst werde ich noch kirre. Holt nur den aktuellen wert
# eines types aus dem stat array, relativ harmlos :)
func get_stat(stat: ItemHandler.StatType) -> float:
	return stats_array[stat_index_dict.find_key(stat)]
	
func game_over():
	var game_over_screen = preload("res://ui/Menus/GameOverMenu/GameOverMenu.tscn")
	var go_node = game_over_screen.instantiate()
	get_tree().get_root().get_node("Main").add_child(go_node)
	#get_tree().paused = true
	
func update_weapon_cooldown_bar():
	#print(weapon.combat_speed, weapon_node.get_node("WeaponUtils/CombatSpeed").time_left)
	var weapon_node = $WeaponHandler._get_active_weapon_node()
	var weapon = $WeaponHandler.active_weapon
	if weapon_node == null:
		return
	if weapon_node.is_on_cooldown:
		has_charged = false
		$ProgressBar.visible = true
		$ProgressBar.value = $ProgressBar.max_value - (weapon_node.get_node("WeaponUtils/CombatSpeed").time_left * 100 /
		((Weapons.StatBoundaries.MAX_COMBAT_SPEED - weapon.combat_speed * stats_array[5]) as float /
		Weapons.StatBoundaries.MAX_COMBAT_SPEED * Weapons.MAX_COOLDOWN_SEC) as float)
#		print((Weapons.StatBoundaries.MAX_COMBAT_SPEED - weapon.combat_speed) as float /
#		Weapons.StatBoundaries.MAX_COMBAT_SPEED * Weapons.MAX_COOLDOWN_SEC)
	else:
		$ProgressBar.visible = false

func _on_stat_upgrade(index: int, value : float):
	stats_array[index] = value #would override temp upgrades but perm upgrades can only be done outside dungeons
	print(stats_array[index])
	
func _on_stats_upgrade():
	apply_perm_upgrades()
	
# Executed when player enters an ElementOrb Area.
# Add the orb's element to Element Handler.
func collect_element_orb(type: Elements.ElementType):
	element_handler.add_element(type)
	orb_collected.emit(type)

func toggle_camera():
	var camera = find_child("Camera2D")
	camera.enabled = !camera.enabled

func switch_weapon():
	if $WeaponHandler.active_weapon == $WeaponHandler.weapons[0]:
		$WeaponHandler.switch_to_weapon($WeaponHandler.weapons[1])
	else:
		$WeaponHandler.switch_to_weapon($WeaponHandler.weapons[0])

func get_current_sprite():
	return current_sprite
	
func add_element(element : Elements.ElementType):
	armor_element.add_element(element)
	current_sprite = get(Elements.get_element_string(element).to_lower() + "_img")
	armor_enhanced.emit(element)

func remove_element():
	var current_element = armor_element.element_stacks.keys().front().value
	armor_element.remove_element(current_element)
	current_sprite = neutral_img

func _change_walk_sound():
	if (%AnimatedSprite2D.animation == current_element_string + "_run"):
		if (%AnimatedSprite2D.frame == 1 || %AnimatedSprite2D.frame == 4):	# if foot on ground
			var random_index = (randi() % number_grass_sounds) + 1
			$WalkSoundPlayer.stream = load(walk_sound_dir + "Grass_hit" + str(random_index) + ".ogg")
			$WalkSoundPlayer.play()
