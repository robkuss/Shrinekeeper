extends ProgressBar

@export var player : CharacterBody2D

func _ready():
	if player == null:
		player = get_tree().get_first_node_in_group("Player")
	player.flask_update.connect(update)
	update()
	
func update():
	value = player.current_flask_uses * 100 / player.total_flask_uses
	$Label.text = str(player.current_flask_uses)
