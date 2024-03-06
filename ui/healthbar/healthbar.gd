extends TextureProgressBar

@export var player : CharacterBody2D

func _ready():
	if player == null:
		player = get_tree().get_first_node_in_group("Player")
	player.health_updated.connect(update)
	update()
	
func update():
	var player_max_health = player.stats_array[0]
	value = player.health * 100.0 / player_max_health
