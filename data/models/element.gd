class_name Element extends Resource

@export var value : Elements.ElementType
@export_group("Effectiveness")
@export var strength : Array[Elements.ElementType]


func get_element() -> String:
	return Elements.get_element_string(value)
