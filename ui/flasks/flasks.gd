extends TextureProgressBar

@export var player : CharacterBody2D

func _ready():
	if player == null:
		player = get_tree().get_first_node_in_group("Player")
	player.flask_update.connect(update)
	update()
	
func update():
	value = player.flasks[player.flask_level]["uses"] * 100 / player.flasks[player.flask_level]["max_amount"]
