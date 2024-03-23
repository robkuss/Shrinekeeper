extends CanvasLayer

var _DIALOGUE_PATH = "res://data/resources/dialogue/"
var dialogue_file
var dialogue_array
var dialogue_length
var scrolling = false
var waiting = false
var index
var timer_duration = 0.01

# Called when the node enters the scene tree for the first time.
func _ready():
	display_dialogue("t_start.txt")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if waiting and Input.is_action_just_pressed("ui_accept"):
		$Label.text = ""
		if index < dialogue_length:
			waiting = false
			$Timer.start(timer_duration)
		else:
			$Label.visible = false
			$TextureRect.visible = false
			get_tree().paused = false

# Reads the file and starts the process of displaying the read dialogue
func display_dialogue(file_name):
	if scrolling:
		return false
	get_tree().paused = true
	$TextureRect.visible = true
	$Label.visible = true
	dialogue_file = FileAccess.open(_DIALOGUE_PATH + file_name, FileAccess.READ)
	dialogue_array = dialogue_file.get_as_text(true)
	dialogue_file.close()
	dialogue_length = len(dialogue_array)
	index = 0
	scrolling = true
	waiting = false
	$Timer.start(timer_duration)
	return true

# Adds a character to the text and either starts the timer again or waits for player input
func _on_timer_timeout():
	if scrolling and !waiting:
		if dialogue_array[index] != '\n':
			$Label.text = $Label.text + dialogue_array[index]
			$Timer.start(timer_duration)
		else:
			waiting = true
		index += 1
		if index == dialogue_length:
			scrolling = false
			waiting = true
