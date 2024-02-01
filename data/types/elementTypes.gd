class_name Elements

############################## DECLARATIONS ##############################

enum ElementType { NEUTRAL, ELECTRO, ICE, FIRE, NATURE, WIND, POISON }

############################## FUNCTIONS ##############################

# Checks if provided value is a valid value of enum.
static func is_valid_element(value) -> bool:
	return ElementType.values().has(value)


# Returns the name string of a provided enum value.
static func get_element_string(value : ElementType) -> String:
	# Exception handling
	assert(is_valid_element(value), "Provided invalid element!")
	# Return element string
	return Elements.ElementType.keys()[value]


# Returns an array containing all possible enum values.
static func get_all_possible_elements() -> Array:
	return ElementType.values()
