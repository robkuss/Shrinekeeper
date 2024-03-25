class_name RangedWeapon extends BaseWeapon

############################## DECLARATIONS ##############################
@onready var player : Player = get_tree().get_first_node_in_group("Player")
@onready var emiter : ProjectileEmiter = player.get_node("ProjectileEmiter")
############################## FUNCTIONS ##############################

func _ready():
	super._ready()


func _initialize_weapon():
	super._initialize_weapon()

# Perform an attack.

func perform_shot(base_dmg: float, charge: float, element_handler: ElementHandler):
		#super.perform_attack(base_atk)
	var mouse_direction = player.get_local_mouse_position().normalized()
	if weapon.name == "Bow":
		var arrows : Array[Node2D] = emiter.shoot_projectile("arrow", mouse_direction, self)
		var prjtl_count : float = emiter.get_projectile_count("arrow")
		var dmg_factor : float = (1 / prjtl_count) * 1.2 if prjtl_count > 1 else 1
		print("Arrows? : ",arrows)
		if arrows != null:
			for arrow in arrows:
				arrow.set_speed(arrow.speed * charge)
				arrow.set_damage(base_dmg * dmg_factor)
				arrow.element_handler = element_handler
				arrow.update_element()
	if weapon.name == "MagicStaff":
		var magics : Array[Node2D] = emiter.shoot_projectile("magic", mouse_direction, self)
		var prjtl_count : float = emiter.get_projectile_count("arrow")
		var dmg_factor : float = (1 / prjtl_count) * 1.2 if prjtl_count > 1 else 1
		print("Arrow? : ",magics)
		if magics != null:
			for magic in magics:
				magic.set_damage((base_dmg + weapon.damage) * dmg_factor)
				magic.element_handler = element_handler
				magic.update_element()
	#emiter.shoot_projectile("arrow", mouse_direction, self)
	pass

func bow_attack():
	pass
