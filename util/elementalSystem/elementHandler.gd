class_name ElementHandler extends Node

############################## DECLARATIONS ##############################

# Properties
@export_range(-1, 10) var limit : int = 1 # -1 indicating no limit, 0 indicating no adding of elements allowed
@export var elements : Array[Element] = []
var element_stacks = { }

############################## FUNCTIONS ##############################

func _ready():
	elements.make_read_only()
	_initialize_element_stacks()


func _initialize_element_stacks():
	if !elements.is_empty():
		for e in elements:
			if element_stacks.has(e):
				element_stacks[e] += 1
			else:
				element_stacks[e] = 1


# Returns an array containing all elements as strings, not including stacks.
func get_elements_string() -> Array:
	if element_stacks.is_empty():
		return ["NEUTRAL"]
	return element_stacks.keys().map(func(x): return Elements.get_element_string(x.value))


# Returns an array containing all elements as their int values, not including stacks.
func get_elements_values() -> Array:
	return element_stacks.keys().map(func(x): return x.value)


# Adds a new element to the element_stack dictionary.
func add_element(element: Elements.ElementType):
	# Exception handling
	assert(Elements.is_valid_element(element), "Provided invalid element!")
	# Only execute when handler is allowed to add elements (limit != 0)
	if limit != 0:
		# Load resource
		var resource = _get_resource(element)
		# Add to stack if element is already included
		if element_stacks.has(resource):
			element_stacks[resource] += 1
		# New element and limit reached: Remove first element to add new one
		elif limit > 0 && element_stacks.keys().size() >= limit:
			element_stacks.erase(element_stacks.keys().front())
			element_stacks[resource] = 1
		# Add new element
		else:
			element_stacks[resource] = 1


# Removes an existing element from dictionary.
func remove_element(element: Elements.ElementType):
	# Exception handling
	assert(Elements.is_valid_element(element), "Provided invalid element!")
	# Load resource
	var resource = _get_resource(element)
	# Exception handling
	assert(element_stacks.has(resource), "Element is not included!")
	# Delete element resource. Decrease stack if present
	if element_stacks[resource] == 1:
		element_stacks.erase(resource)
	else:
		element_stacks[resource] -= 1


# Returns Element resource for given element.
func _get_resource(element: Elements.ElementType) -> Element:
	return load("res://data/resources/elements/" +
		Elements.get_element_string(element).to_lower() + ".tres")


# Returns a value indicating the effectiveness against the given opponent.
func calculate_effectiveness(opponent: ElementHandler) -> float:
	# Calculate element's strength
	var strength = element_stacks.keys().map(
			func(e): return _calc(e, opponent.get_elements_values(), 1.0)
			).reduce(_mul, 1.0)
	# Calculate opponent's element's strength
	var weakness = opponent.element_stacks.keys().map(
			func(e): return _calc(e, get_elements_values(), 1.0)
			).reduce(_mul, 1.0)
	# Return overall effectiveness of elements
	return strength * (1.0 / weakness)


# Returns (only!) the strength of a single element compared to an Array of elemental values. 
func _calc(element: Element, opponents_elements: Array, value: float) -> float:
	for s in element.strength:
		if opponents_elements.has(s):
			value *= 2
	return value


# Basic multiply function.
func _mul(value1: float, value2: float) -> float:
	return value1 * value2


# Clears current elements
func clear():
	element_stacks.clear()
