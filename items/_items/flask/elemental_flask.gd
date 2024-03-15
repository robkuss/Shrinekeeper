extends InRunItem
class_name ElementalFlask
@export var element: Element
@export var base_damage: float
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
	
func use_flask(damage:float):
	if can_be_used:
		print("flask used")
		timer.start(cool_down)
		can_be_used = false	
		var puddle_obj: Puddle = puddle.instantiate()
		puddle_obj.position = player.position
		puddle_obj.element = element
		puddle_obj.damage = base_damage * player.get_stat(ItemHandler.StatType.MAGIC)
		player.add_child(puddle_obj)

func time_out():
	can_be_used = true
