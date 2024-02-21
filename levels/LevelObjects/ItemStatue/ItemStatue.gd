extends Node2D
class_name ItemStatue
var upgrade_menu = preload("res://ui/Menus/UpgradeMenu/UpgradeMenu.tscn")
var is_used = false
@export var used_sprite: Texture


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass


func _on_area_2d_body_entered(body):
	if body.name == "Player" && !is_used:
		$InteractionSymbol.visible = true
		body.interact.connect(use)


func _on_area_2d_body_exited(body):
	if body.name == "Player":
		$InteractionSymbol.visible = false
		body.interact.disconnect(use)

func use():
	if !is_used:
		add_child(upgrade_menu.instantiate())
		get_tree().paused = true
		is_used = true
		$Sprite.texture = used_sprite
		$InteractionSymbol.visible = false

func look_used():
	is_used = true
	$Sprite.texture = used_sprite
	$InteractionSymbol.visible = false
