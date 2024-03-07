extends CharacterBody2D
class_name Player

const SPEED = 250.0
const BASE_ATK = 30
#speeding up or slowing down from 0 to SPEED takes this many frames
const INERTIA = 6

const DASH_DURATION = 0.1
const DASH_BOOST = 3
const DASH_COOLDOWN = 0.1

@export var max_health = 100.0
@onready var health = max_health

signal health_updated
signal flask_update

@onready var dash_timer = %DashTimer
@onready var element_handler = %ElementHandler

#variables for healing flask
var flask_level = 2
var flasks = {
	1 : {
		"heals" : 50,
		"max_amount" : 1,
		"uses" : 1
	},
	2 : {
		"heals" : 75,
		"max_amount" : 2,
		"uses" : 2
	}
	
}

var dashing = false
var dash_blocked = false

signal attack
signal interact
signal taking_damage

func _ready():
	position.x = 320
	position.y = 180

func _physics_process(delta):
	if Input.is_action_just_pressed("attack"):
		attack.emit(BASE_ATK)
	
	var direction_lr = Input.get_axis("ui_left", "ui_right")
	var direction_ud = Input.get_axis("ui_up", "ui_down")
	
	if Input.is_action_just_pressed("ui_accept") and not dash_blocked:
		dashing = true
		dash_blocked = true
		velocity.x = direction_lr * SPEED * DASH_BOOST / (1.414 if direction_ud else 1)
		velocity.y = direction_ud * SPEED * DASH_BOOST / (1.414 if direction_lr else 1)
		dash_timer.start(DASH_DURATION)
	
	if not dashing:
		if direction_ud:
			if direction_ud > 0:
				velocity.y = min(direction_ud * SPEED, (direction_ud * SPEED / INERTIA) + velocity.y);
			else:
				velocity.y = max(direction_ud * SPEED, (direction_ud * SPEED / INERTIA) + velocity.y);
		else:
			#cap at SPEED in case a dash just finished
			if (velocity.y > SPEED if velocity.y > 0 else velocity.y < -SPEED):
				velocity.y = SPEED if velocity.y > 0 else -SPEED
			velocity.y = move_toward(velocity.y, 0, SPEED / INERTIA)
		
		if direction_lr:
			if direction_lr > 0:
				velocity.x = min(direction_lr * SPEED, (direction_lr * SPEED / INERTIA) + velocity.x);
			else:
				velocity.x = max(direction_lr * SPEED, (direction_lr * SPEED / INERTIA) + velocity.x);
		else:
			#cap at SPEED in case a dash just finished
			if (velocity.x > SPEED if velocity.x > 0 else velocity.x < -SPEED):
				velocity.x = SPEED if velocity.x > 0 else -SPEED
			velocity.x = move_toward(velocity.x, 0, SPEED / INERTIA)
	
		if Input.is_action_just_pressed("ui_left"):
			%AnimatedSprite2D.flip_h = true
		
		if Input.is_action_just_pressed("ui_right"):
			%AnimatedSprite2D.flip_h = false
		
		%AnimatedSprite2D.play("idle" if velocity.x == 0 and velocity.y == 0 else "run")
	if Input.is_action_just_pressed("interact"):
		interact.emit()
		
	if Input.is_action_just_pressed("heal"):
		use_flask()
		
	move_and_slide()

func _on_dash_timer_timeout():
	if dashing:
		dashing = false
		dash_timer.start(DASH_COOLDOWN)
	else:
		dash_blocked = false
		

func use_flask():
	if flasks[flask_level]["uses"] > 0:
		receive_healing(flasks[flask_level]["heals"])
		flasks[flask_level]["uses"] -= 1
		flask_update.emit()
	else:
		print("flask is empty")

func receive_healing(heal : float):
	health = min(health + heal, max_health)
	health_updated.emit()
	print("healed: ", heal, " health\n ", "Health: ", health)
		
func take_damage(dmg : float):
	taking_damage.emit()
	health -= dmg
	%AnimationPlayer.play("hit_effect")
	health_updated.emit()
	print("Health Left: ", health)
	if health <= 0:
		#game_over()
		print("I guess I died")


func game_over():
	var game_over_screen = preload("res://ui/Menus/GameOverMenu/GameOverMenu.tscn")
	var go_node = game_over_screen.instantiate()
	get_tree().get_root().get_node("Main").add_child(go_node)
	#get_tree().paused = true


# Executed when player enters an ElementOrb Area.
# Add the orb's element to Element Handler.
func collect_element_orb(type: Elements.ElementType):
	element_handler.add_element(type)

