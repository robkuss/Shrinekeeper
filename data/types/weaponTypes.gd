class_name Weapons

enum WeaponType { MELEE, RANGED }

const StatBoundaries = {
	"MIN_DAMAGE":  0,
	"MAX_DAMAGE":  1000,
	"MIN_COMBAT_SPEED": 0,
	"MAX_COMBAT_SPEED": 100
}

const MAX_COOLDOWN_SEC : int = 3


static func get_weapon_string(value: WeaponType):
	return WeaponType.keys()[value]
