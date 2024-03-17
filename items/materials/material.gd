extends Node2D
var amount : int = 5
@export var sprites : Array[Texture]
var popup_color = Color.WHITE
@onready var popup_text  = preload("res://ui/PopupText/PopupText.tscn")
@onready var player = get_tree().get_first_node_in_group("Player")
@onready var dungeon: Dungeon = get_tree().root.get_node("Main/Dungeon")
var move_to_player = false
var cur_val = 0.0
# Called when the node enters the scene tree for the first time.
func _ready():
	var rng = randi_range(0, sprites.size()-1)
	$Sprite2D.texture = sprites[rng]
	$AnimationPlayer.play("spawnAnim")
	pass # Replace with function body.

	

func _physics_process(delta):
	if move_to_player:
		position = position.lerp(player.position, delta * 5)
	cur_val += delta
	scale.x = sin( cur_val * 2  * PI )

func _on_area_2d_body_entered(body):
	if body.name == "Player":
		player.find_child("material_handler").add_material(amount)
		dungeon.add_materials_collected(amount)

		var popup_text_obj = popup_text.instantiate()
		popup_text_obj.text = str(amount)
		popup_text_obj.color = popup_color
		player.add_child(popup_text_obj)
		queue_free()



func _on_timer_timeout():
	move_to_player = true
