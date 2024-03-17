extends InRunItem
class_name StunRune
@export var stun_time : float
@export var cool_down: float
var stunned_enemy: Enemy
var stun_timer: Timer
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
	cool_down_timer.start()
	

func _on_unequip():
	dungeon.room_changed.disconnect(get_enemies)
	super._on_unequip()

func get_enemies():
	var enemies = dungeon.get_tree().get_nodes_in_group("Enemy")
	for enemy in enemies:
		enemy.damage_taken.connect(stun_enemy)

func stun_enemy(damage: float, enemy: Enemy, source):
	if !(source is BaseWeapon):
		return
	if is_ready && !enemy.is_stunned:
		is_ready = false
		cool_down_timer.start(cool_down)
		stunned_enemy = enemy
		if stunned_enemy != null:
			stun_timer = Timer.new()
			stun_timer.wait_time = stun_time
			stun_timer.timeout.connect(unstun_enemy)
			stunned_enemy.add_child(stun_timer)
			stun_timer.start()
			stunned_enemy.stun()
			var sprite: AnimatedSprite2D = stunned_enemy.find_child("AnimatedSprite2D")
			if sprite !=  null:
				cur_anim = sprite.animation
				sprite.stop()
			print("stun " + stunned_enemy.name)
	
func unstun_enemy():
	if stunned_enemy != null:
		stun_timer.queue_free()
		stunned_enemy.unstun()
		var sprite: AnimatedSprite2D = stunned_enemy.find_child("AnimatedSprite2D")
		if sprite !=  null:
			sprite.play(cur_anim)
		print("unstun " + stunned_enemy.name)

func ready():
	print("stun ready")
	is_ready = true
