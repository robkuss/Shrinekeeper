extends Node2D
class_name PlayerProjectile
@export var base_damage : float
@export var speed : float
var direction : Vector2
@onready var player: Player = get_tree().get_first_node_in_group("Player")

func _ready():
	$AnimatedSprite2D.play("default")
	$HitBox.body_entered.connect(on_hitbox_entered)

func _process(delta):
	if (direction.x < 0):
		$AnimatedSprite2D.flip_h = true
	else:
		$AnimatedSprite2D.flip_h = false
	global_position = global_position + direction * speed * delta

func set_direction(dir : Vector2):
	direction = dir

func on_hitbox_entered(body):
	if body.is_in_group("Enemy"):
		var damage = base_damage * player.get_stat(ItemHandler.StatType.MAGIC)
		body.take_damage(damage, null, self)
		queue_free()
