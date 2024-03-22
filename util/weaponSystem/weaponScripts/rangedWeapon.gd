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
		var arrow : Arrow = emiter.shoot_projectile("arrow", mouse_direction, self)
		print("Arrow? : ",arrow)
		if arrow != null:
			arrow.set_speed(arrow.speed * charge)
			arrow.set_damage(base_dmg)
			arrow.element_handler = element_handler
			arrow.update_element()
	if weapon.name == "MagicStaff":
		var magic : Magic_Projectile = emiter.shoot_projectile("magic", mouse_direction, self)
		print("Arrow? : ",magic)
		if magic != null:
			magic.set_damage(base_dmg + weapon.damage)
			magic.element_handler = element_handler
			magic.update_element()
	#emiter.shoot_projectile("arrow", mouse_direction, self)
	pass

func bow_attack():
	pass
