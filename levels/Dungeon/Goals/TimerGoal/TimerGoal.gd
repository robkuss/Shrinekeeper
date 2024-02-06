extends Goal

@export var time : float

# Called when the node enters the scene tree for the first time.
func _ready():
	$Timer.start(time)
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	var seconds = int($Timer.time_left)
	var ms = int(($Timer.time_left - seconds)*100)
	var time_string = "%02d:%02d" % [seconds, ms]
	$CenterContainer/Label.text = time_string


func _on_timer_timeout():
	room_cleared.emit()
