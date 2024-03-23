class_name projectile_config extends Resource

enum FireModes {SINGLE, BURST, CIRCLE}

@export var projectile_scene : PackedScene
@export var fire_mode : FireModes
@export var fire_rate : float
@export var projectile_count : int
@export var angle : float
@export var spawn_distance : float
@export var name : String
@export var damage : float
@export var speed : float
@export var new_script : GDScript
