class_name Weapon extends Resource

@export var name : String
@export var type : Weapons.WeaponType

@export_group("Stats")
@export_range(Weapons.StatBoundaries.MIN_DAMAGE,
	Weapons.StatBoundaries.MAX_DAMAGE) var damage : int
@export_range(Weapons.StatBoundaries.MIN_COMBAT_SPEED,
	Weapons.StatBoundaries.MAX_COMBAT_SPEED) var combat_speed : int

@export_group("Resources")
@export var scene : PackedScene
@export var icon : Texture2D
