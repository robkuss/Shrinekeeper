class_name Hirspinne extends Enemy
@export var min_distance = 250

func _ready():
	super._ready()
	$CanvasLayer/ProgressBar.max_value = health
	
func _process(delta):
	$CanvasLayer/ProgressBar.value = health
	
