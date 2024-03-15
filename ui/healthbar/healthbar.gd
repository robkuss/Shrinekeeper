extends TextureProgressBar

@export var player : CharacterBody2D
var health_number = load("res://ui/PopupText/PopupText.tscn")
var sub_health: float
func _ready():
	if player == null:
		player = get_tree().get_first_node_in_group("Player")
	player.health_updated.connect(update)
	$SubBar.value = player.health
	sub_health = player.health
	update()
func _process(delta):
	sub_health = lerpf(sub_health, value,0.025) 
	$SubBar.value = round(sub_health)
	
func update():
	var old_health = value
	var player_max_health = player.stats_array[0]
	$SubBar.max_value = player_max_health
	max_value = player_max_health
	value = player.health
	var hp_diff = old_health - value
	
	var number: PopupText = health_number.instantiate()
	
	if hp_diff > 0:
		number.color = Color.DARK_RED
	elif hp_diff < 0:
		number.color = Color.DARK_GREEN
		hp_diff *= -1
	else:
		number.color = Color.WHITE
	number.text = str(hp_diff)
	var percentage: float = value / max_value
	number.position = Vector2(size.x * percentage + 12,32)
	number.is_dropping = true
	add_child(number)
