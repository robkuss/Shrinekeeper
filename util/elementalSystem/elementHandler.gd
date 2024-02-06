class_name ElementHandler extends Node

############################## DECLARATIONS ##############################

#const neutral : Element = preload("res://data/elements/neutral.tres")

# Properties
@export_range(0, 10) var limit : int = 1
@export var elements : Array[Element] = []

############################## FUNCTIONS ##############################

func _ready():
	pass


# Returns an array containing all elements as strings.
func get_elements_string() -> Array:
	return elements.map(func(x): return Elements.get_element_string(x.value))


# Returns an array containing all elements as their int values.
func get_elements_values() -> Array:
	return elements.map(func(x): return x.value)


# Adds a new element to the object.
func add_element(element: Elements.ElementType):
	# Exception handling
	assert(Elements.is_valid_element(element), "Provided invalid element!")
	#assert(elements.size() < limit, "Max number of elements reached!")
	# Load resource
	var resource = _get_resource(element)
	# Exception handling
	assert(!elements.has(resource), "Element already included!")
	# Add element resource
	elements.append(resource)


# Removes an existing element.
func remove_element(element: Elements.ElementType):
	# Exception handling
	assert(Elements.is_valid_element(element), "Provided invalid element!")
	# Load resource
	var resource = _get_resource(element)
	# Exception handling
	assert(elements.has(resource), "Element is not included!")
	# Delete element resource
	elements.erase(resource)


# Returns Element resource for given element.
func _get_resource(element: Elements.ElementType):
	return load("res://data/resources/elements/" +
		Elements.get_element_string(element).to_lower() + ".tres")


# Returns a value indicating the effectiveness against the given opponent.
func calculate_effectiveness(opponent: ElementHandler) -> float:
	# Calculate element's strength
	var strength = elements.map(
			func(e): return _calc(e, opponent.get_elements_values(), 1.0)
			).reduce(_mul, 1.0)
	# Calculate opponent's element's strength
	var weakness = opponent.elements.map(
			func(e): return _calc(e, get_elements_values(), 1.0)
			).reduce(_mul, 1.0)
	# Return overall effectiveness of elements
	return strength * (1 / weakness)


# Returns (only!) the strength of a single element compared to an Array of elemental values. 
func _calc(element: Element, opponents_elements: Array, value: float) -> float:
	for s in element.strength:
		if opponents_elements.has(s):
			value *= 2
	return value


# Basic multiply function.
func _mul(value1: float, value2: float) -> float:
	return value1 * value2
