extends Goal
var enemy_count
var enemies : Array[Node]

# Called when the node enters the scene tree for the first time.
func _ready():
	load_enemies()
	enemy_count = enemies.size()
	if enemy_count > 0:
		for enemy in enemies:
			enemy.is_killed.connect(enemy_died)
	else:
		await get_tree().create_timer(0.1).timeout
		room_cleared.connect(get_tree().get_root().get_node("Main/Dungeon").room_cleared)
		room_cleared.emit()
		


# Called every frame. 'delta' is the elapsed time since the previous frame.

func enemy_died():
	enemy_count = get_child_count()-1
	print(enemy_count)
	if enemy_count <= 0:
		room_cleared.emit()

func load_enemies():
	enemies = get_children()
