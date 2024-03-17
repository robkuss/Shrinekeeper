extends InRunItem
class_name SlowRune
@export var slow_time : float
@export var cool_down: float
@export var slow_factor: float
var slowed_enemy: Enemy
var slow_timer: Timer

var cool_down_timer: Timer
var cur_anim : String
var is_ready: bool = false
var dungeon : Dungeon
func _on_equip(pl: Player):
	super._on_equip(pl)
	dungeon = player.get_tree().root.get_node("Main/Dungeon")
	dungeon.room_changed.connect(get_enemies)
	cool_down_timer = Timer.new()
	cool_down_timer.wait_time = cool_down
	cool_down_timer.one_shot = true
	cool_down_timer.timeout.connect(ready)
	player.add_child(cool_down_timer)
	cool_down_timer.start(1)
	

func _on_unequip():
	dungeon.room_changed.disconnect(get_enemies)
	super._on_unequip()

func get_enemies():
	var enemies = dungeon.get_tree().get_nodes_in_group("Enemy")
	for enemy in enemies:
		enemy.damage_taken.connect(slow_enemy)

func slow_enemy(damage: float, enemy: Enemy,source):
	if !(source is BaseWeapon):
		return
	if is_ready && !enemy.is_slowed:
		is_ready = false
		cool_down_timer.start(cool_down)
		slowed_enemy = enemy
		if slowed_enemy != null:
			slow_timer = Timer.new()
			slow_timer.wait_time = slow_time
			slow_timer.timeout.connect(unslow_enemy)
			slowed_enemy.add_child(slow_timer)
			slow_timer.start()
			slowed_enemy.slow(slow_factor)
			var sprite: AnimatedSprite2D = slowed_enemy.find_child("AnimatedSprite2D")
			if sprite !=  null:
				sprite.speed_scale = 1
			print("slow " + slowed_enemy.name)
	
func unslow_enemy():
	if slowed_enemy != null:
		slow_timer.queue_free()
		slowed_enemy.unslow()
		var sprite: AnimatedSprite2D = slowed_enemy.find_child("AnimatedSprite2D")
		if sprite !=  null:
			sprite.speed_scale = slow_factor
		print("unslow " + slowed_enemy.name)

func ready():
	print("slow ready")
	is_ready = true
