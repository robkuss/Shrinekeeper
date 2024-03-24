extends Enemy
@export var follow_distance: float = 48
var underwater: bool = true

# Only take damage if not underwater
func take_damage(damage : float, elements : ElementHandler = ElementHandler.new(), source = null):
	if !underwater:
		super.take_damage(damage, elements, source)
