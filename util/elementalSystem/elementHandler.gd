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
	assert(elements.size() < limit, "Max number of elements reached!")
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
