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

static var common_color = Color.WHITE
static var uncommon_color = Color.SKY_BLUE
static var rare_color = Color.DARK_RED
static var legendary_color = Color.PURPLE

func _on_equip(pl: Player):
	player = pl
	print(item_name + " equipped")

func _on_unequip():
	print(item_name + " unequipped")

static func get_rarity_color(rare: Rarity) -> Color:
	match rare:
		Rarity.COMMON:
			return common_color
		Rarity.UNCOMMON:
			return uncommon_color
		Rarity.RARE:
			return rare_color
		Rarity.LEGENDARY:
			return legendary_color
	return Color.WHITE
