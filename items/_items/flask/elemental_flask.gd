extends InRunItem
class_name ElementalFlask
@export var element: Elements.ElementType
@export var cool_down: float = 5
var timer : Timer
var can_be_used = true
@export var puddle_life_time: float =  4
var puddle = preload("res://items/_items/flask/puddle.tscn")
func _on_equip(pl: Player):
	super._on_equip(pl)	
	timer = Timer.new()
	player.taking_damage.connect(use_flask)
	timer.wait_time = cool_down
	timer.name = "el_flask_cd"
	timer.timeout.connect(time_out)
	player.add_child(timer)

func _on_unequip():
	super._on_unequip()
	player.taking_damage.disconnect(use_flask)
	
func use_flask():
	if can_be_used:
		print("flask used")
		timer.start(cool_down)
		can_be_used = false	
		match element:
			Elements.ElementType.ELECTRO:
				var puddle_obj = puddle.instantiate()
				puddle_obj.position = player.position
				puddle_obj.element = element
				player.add_child(puddle_obj)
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
		
	

func time_out():
	can_be_used = true
