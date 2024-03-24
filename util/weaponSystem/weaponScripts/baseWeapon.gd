class_name BaseWeapon extends Node2D

############################## DECLARATIONS ##############################

# Specific weapon represented (e.g. Sword).
# Contains all required Weapon Stats as well as Sprites.
var weapon: Weapon

# Weapon States
var is_on_cooldown: bool = false
var enhanceable: bool = true

# Required Nodes
@onready var combat_speed_timer: Timer = %CombatSpeed
@onready var element_countdown : Timer = %ElementCountdown
@onready var element_handler: ElementHandler = %ElementHandler
var current_enhancement : Elements.ElementType
var frame = 0

var charge_sound = preload("res://sounds/weapons/bow_charge.wav")
var shot_sound = preload("res://sounds/weapons/bow_shot.wav")

#signals
signal on_attack
############################## FUNCTIONS ##############################

# Called when the node enters the scene tree for the first time.
func _ready():
	# Exception handling
	assert(weapon, "Missing required weapon node!")
	assert(combat_speed_timer && element_handler, "Missing required weapon utils!")
	# Initialize specific weapon instance
	weapon.initialize(weapon.get_neutral_spriteframes(), element_handler)
	_initialize_weapon()
	# Connect signal
	combat_speed_timer.timeout.connect(_on_combat_speed_timer_timeout)
	element_countdown.timeout.connect(_on_element_countdown_timer_timeout)
	
func _process(delta):
	var sprite = get_node(weapon.name + "/AnimatedSprite2D")
	if (sprite.animation == "hit" && !sprite.is_playing()):
		sprite.flip_v = false
		sprite.play("idle")
	elif (sprite.animation == "charge"):
		if (sprite.frame != frame):
			frame = sprite.frame

# Create the actual weapon instance and adjust its position.
func _initialize_weapon():
	# Instantiate weapon scene
	var instance = weapon.scene.instantiate()
	# Adjust position
	instance.set_rotation_degrees(45)
	instance.position.x = 55
	instance.position.y = 16
	
	if (weapon.name == "Bow") || (weapon.name == "MagicStaff"):
		instance.position.x = 55
		instance.position.y = 0
	# Add to tree
	add_child(instance)
	
	var sprite = get_node(weapon.name + "/AnimatedSprite2D")
	sprite.sprite_frames = weapon.get_current_spriteframes()
	set_framerates(sprite.sprite_frames)
	sprite.play("idle")

func set_framerates(sprite_frames: SpriteFrames):
	# set animation framerates
	sprite_frames.set_animation_speed("idle", 12)
	sprite_frames.set_animation_speed("hit", 18)
	if (sprite_frames.has_animation("hit_flipped")):
		sprite_frames.set_animation_speed("hit_flipped", 18)
	if (sprite_frames.has_animation("charge")):
		sprite_frames.set_animation_speed("charge", 8)

# Infuse the weapon with new elemental energy.
func infuse_with_elemental_energy(element: Elements.ElementType):
	# Add new element to weapon resource and update sprite
	var spriteframes = weapon.add_element(element)
	var sprite = get_node(weapon.name + "/AnimatedSprite2D")
	sprite.sprite_frames = spriteframes
	set_framerates(sprite.sprite_frames)
	sprite.play("idle")
	element_countdown.start(30)
	enhanceable = false
	current_enhancement = element
	
func remove_elemental_energy(element: Elements.ElementType):
	var sprite_frames = weapon.remove_element(element)
	get_node(weapon.name + "/AnimatedSprite2D").sprite_frames = sprite_frames
	enhanceable = true


# Executed by WeaponHandler if active weapon.
func handle_attack(scaling: Array[float], attack_speed : float):
	# Check if the weapon is on Combat Speed cooldown
	var base_dmg : float = calc_total_scale_dmg(scaling)
	if !is_on_cooldown:
		var sprite = get_node(weapon.name + "/AnimatedSprite2D")
		var audio_player = get_node(weapon.name + "/AudioStreamPlayer")
		
		# flip weapon sprite if necessary before attacking
		if (weapon.name == "Sword" || weapon.name == "Axe"):
			var weapon_node = get_parent()._get_active_weapon_node()
			if (abs(weapon_node.global_rotation) < PI / 2):
				sprite.flip_v = false
				sprite.play("hit")
			else:
				sprite.flip_v = true
				sprite.play("hit")
		elif (weapon.name == "Bow"):
			audio_player.stream = shot_sound
					
		audio_player.play()
		
		# Perform an attack
		if (weapon.name == "Bow"):
			var damage_scaler = (float) (frame + 1) / sprite.sprite_frames.get_frame_count("charge")
			var damage = (base_dmg + weapon.damage) * damage_scaler
			print("Bow Hit: ", damage)
			perform_shot(damage, damage_scaler, element_handler)
		if (weapon.name == "MagicStaff"):
			perform_shot(base_dmg, 1.0, element_handler)
		else:
			sprite.play("hit")
			perform_attack(base_dmg)
		
		# Start cooldown timer
		is_on_cooldown = true
		combat_speed_timer.start(
			(Weapons.StatBoundaries.MAX_COMBAT_SPEED - weapon.combat_speed * attack_speed) as float /
			Weapons.StatBoundaries.MAX_COMBAT_SPEED * Weapons.MAX_COOLDOWN_SEC
		)

func calc_total_scale_dmg(scalings : Array[float]) -> float:
	return weapon.str_scaling * scalings[0] + weapon.dex_scaling * scalings[1] + weapon.mag_scaling * scalings[2]

func handle_charge(scaling: Array[float], attack_speed: float):
	# Check if the weapon is on Combat Speed cooldown
	if !is_on_cooldown:
		get_node(weapon.name + "/AnimatedSprite2D").play("charge")
		var audio_player = get_node(weapon.name + "/AudioStreamPlayer")
		audio_player.stream = charge_sound
		audio_player.play()

# Overwritten by child scripts.
func perform_attack(base_dmg: float):
	on_attack.emit()
	pass

func perform_shot(base_dmg: float, charge: float, element_handler: ElementHandler):
	pass
	
############################## SIGNAL HANDLING ##############################

# Remove Combat Speed Cooldown.
func _on_combat_speed_timer_timeout():
	is_on_cooldown = false
	
func _on_element_countdown_timer_timeout():
	element_countdown.stop()
	remove_elemental_energy(current_enhancement)
	print("Remove enhancement")
