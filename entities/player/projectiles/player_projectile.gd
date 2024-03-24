extends Node2D
class_name PlayerProjectile
var damage: float = 10
@export var speed : float
var direction : Vector2
@onready var player: Player = get_tree().get_first_node_in_group("Player")

func _ready():
	$AnimatedSprite2D.play("default")
	$HitBox.body_entered.connect(on_hitbox_entered)
	await get_tree().create_timer(5).timeout
	queue_free()

func _process(delta):
	if (direction.x < 0):
		$AnimatedSprite2D.flip_h = true
	else:
		$AnimatedSprite2D.flip_h = false
	global_position = global_position + direction * speed * delta

func set_direction(dir : Vector2):
	direction = dir

func set_damage(dmg :float):
	damage = dmg
func on_hitbox_entered(body):
	if body.is_in_group("Enemy"):
		body.take_damage(damage, null, self)
		queue_free()
