extends Goal
var goals : Array[Node]
var goal_count
var current_goal = 0

# Called when the node enters the scene tree for the first time.
func _ready():
	goals = get_children()
	goal_count = goals.size()
	for goal in goals:
		goal.room_cleared.connect(sub_goal_cleared)
		goal.y_sort_enabled = true
		remove_child(goal)
	add_child(goals[current_goal])
	
func sub_goal_cleared():
	if current_goal == goal_count - 1:
		room_cleared.emit()
	else:
		remove_child(goals[current_goal])
		current_goal += 1
		add_child(goals[current_goal])

