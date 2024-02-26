extends Resource
class_name InRunItem
enum Rarity{
	COMMON, UNCOMMON, RARE, LEGENDARY
}
var player : Player
@export var item_name: String
@export var description: String
@export var stats: Array[Stat]
@export var rarity: Rarity
@export var sprite: Texture 

func _on_equip(pl: Player):
	player = pl
	print(item_name + " equipped")

func _on_unequip():
	print(item_name + " unequipped")

