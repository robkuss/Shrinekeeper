extends Node

############################## DECLARATIONS ##############################

@export var signal_name: String
@export var emitter_group: String
@export var receiver_group: String

############################## FUNCTIONS ##############################

# Called when the node enters the scene tree for the first time.
func _ready():
	# Exception Handling
	assert(signal_name && emitter_group && receiver_group, "Missing required properties!")
	# Connect to signal of all emitters
	var emitters = get_tree().get_nodes_in_group(emitter_group)
	for e in emitters:
		if e.has_signal(signal_name):
			e.get(signal_name).connect(_on_signal_received)


# Called when receiving emitter's signal.
# Execute the corresponding function of receivers.
func _on_signal_received():
	var receivers = get_tree().get_nodes_in_group(receiver_group)
	var method_name = "_on_"+ emitter_group.to_lower() + "_" + signal_name
	for r in receivers:
		if r.has_method(method_name):
			r.call(method_name)
