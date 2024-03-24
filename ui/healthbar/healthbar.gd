extends TextureProgressBar

@export var player : CharacterBody2D
var health_number = load("res://ui/PopupText/PopupText.tscn")
var sub_health: float
var current_anim
var anim_timer : SceneTreeTimer
func _ready():
	if player == null:
		player = get_tree().get_first_node_in_group("Player")
	player.health_updated.connect(update)
	$SubBar.value = player.health
	sub_health = player.health
	update()
	$AnimationPlayer.play("fade_out")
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
	if value < max_value * 0.33 && old_health >= max_value * 0.33:
		$AnimationPlayer.play("fade_in")
		await get_tree().create_timer(0.15).timeout
		$AnimationPlayer.play("panic")
	elif value >= max_value * 0.33 && old_health < max_value * 0.33:
		$AnimationPlayer.play("stop_panic")
		anim_timer = get_tree().create_timer(1)
		await anim_timer.timeout
		anim_timer = null
		if current_anim == "fade_in":
			$AnimationPlayer.play("fade_out")
	elif value >= max_value * 0.33  && current_anim == "fade_out":
		$AnimationPlayer.play("fade_in")
		anim_timer = get_tree().create_timer(1)
		await anim_timer.timeout
		anim_timer = null
		if current_anim == "fade_in":
			$AnimationPlayer.play("fade_out")
	elif value >= max_value * 0.33  && anim_timer:
		anim_timer.time_left = 1
	


func _on_animation_player_animation_started(anim_name):
	current_anim = anim_name
