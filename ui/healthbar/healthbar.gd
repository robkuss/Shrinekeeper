extends TextureProgressBar

@export var player : CharacterBody2D

func _ready():
	if player == null:
		player = get_tree().get_first_node_in_group("Player")
	player.health_updated.connect(update)
	update()
	
func update():
	value = player.health * 100.0 / player.max_health
