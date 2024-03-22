extends Goal
var sub_goals
var completed_goals = 0

# Called when the node enters the scene tree for the first time.
func _ready():
	sub_goals = get_child_count()
	for c in get_children():
		c.room_cleared.connect(sub_goal_cleared)
		c.y_sort_enabled = true
		

func sub_goal_cleared():
	completed_goals += 1
	if completed_goals == sub_goals:
		room_cleared.emit()

