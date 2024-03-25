extends CanvasLayer

@export var file_name : String
var _DIALOGUE_PATH : String = "res://data/resources/dialogue/"
var dialogue_file : FileAccess
var dialogue_array : String
var dialogue_length : int
var active : bool = false
var waiting : bool = false
var index : int
var timer_duration : float = 0.01

# Called when the node enters the scene tree for the first time.
func _ready():
	await get_tree().create_timer(0.01).timeout
	display_dialogue(file_name)
	var dungeon : Dungeon = get_tree().root.get_node_or_null("Main/Dungeon")
	if dungeon != null:
		dungeon.room_changed.connect(fade_trigger)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if waiting and Input.is_action_just_pressed("ui_accept"):
		$AudioStreamPlayer.stream = load("res://sounds/ui/small_button.wav")
		$AudioStreamPlayer.play()
		$Label.text = ""
		if index < dialogue_length:
			waiting = false
			$Timer.start(timer_duration)
		else:
			get_tree().paused = false
			queue_free()

func fade_trigger():
	if active:
		get_tree().paused = true

# Reads the file and starts the process of displaying the read dialogue
# Returns true if the dialogue successfully starts, false otherwise
func display_dialogue(file_name):
	if active or !FileAccess.file_exists(_DIALOGUE_PATH + file_name):
		return false
	active = true
	get_tree().paused = true
	$TextureRect.visible = true
	$Label.visible = true
	dialogue_file = FileAccess.open(_DIALOGUE_PATH + file_name, FileAccess.READ)
	dialogue_array = dialogue_file.get_as_text(true)
	dialogue_file.close()
	dialogue_length = len(dialogue_array)
	index = 0
	waiting = false
	$Timer.start(timer_duration)
	return true

# Adds a character to the text and either starts the timer again or waits for player input
func _on_timer_timeout():
	if !waiting:
		if dialogue_array[index] != '\n':
			$Label.text = $Label.text + dialogue_array[index]
			$Timer.start(timer_duration)
		else:
			waiting = true
		index += 1
		if index == dialogue_length:
			waiting = true
