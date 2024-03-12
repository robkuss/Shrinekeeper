extends Node

############################## DECLARATIONS ##############################

@export var signal_name: String
@export var emitter_group: String
@export var receiver_group: String
@export var expect_parameters: bool = false

############################## FUNCTIONS ##############################

# Called when the node enters the scene tree for the first time.
func _ready():
	# Exception Handling
	assert(signal_name && emitter_group && receiver_group, "Missing required properties!")
	# Connect to signal of all emitters if present
	await get_tree().create_timer(0.1).timeout
	var emitters = get_tree().get_nodes_in_group(emitter_group)
	for e in emitters:
		if e.has_signal(signal_name):
			e.get(signal_name).connect(_on_signal_received)


# Called when receiving emitter's signal.
# Execute the corresponding function of receivers.
func _on_signal_received(parameters: Dictionary = {}):
	# Exception Handling
	if expect_parameters:
		assert(!parameters.is_empty(), "Expected parameters from signal!")
	# Define list of receivers and required method name
	var receivers = get_tree().get_nodes_in_group(receiver_group)
	var method_name = "_on_"+ emitter_group.to_lower() + "_" + signal_name
	# Call corresponding method for each receiver if present
	for r in receivers:
		if r.has_method(method_name):
			if parameters.is_empty():
				r.call(method_name)
			else:
				r.call(method_name, parameters)
