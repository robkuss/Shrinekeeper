extends Node
class_name StateMachine

@onready var state_to_state_table :Dictionary = {}
@onready var player: Node2D = get_tree().get_first_node_in_group("Player")
@export var enemy: CharacterBody2D
var current_state: State


# Called when the node enters the scene tree for the first time.
func _ready():
	print(player == null)
	setup()
	current_state.enter()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	#print(test[$BasicMovement])
	if enemy.health <= 0:
		print("goto death state")
		enemy.queue_free()
	for condition in state_to_state_table[current_state]:
		if Callable(self, condition).call():
			current_state.exit()
			current_state = state_to_state_table[current_state][condition]
			current_state.enter()
	current_state.update()

func setup():
	pass
