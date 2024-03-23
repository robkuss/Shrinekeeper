class_name Weapons

enum WeaponType { MELEE, RANGED }

const StatBoundaries = {
	"MIN_DAMAGE":  0,
	"MAX_DAMAGE":  1000,
	"MIN_COMBAT_SPEED": 0,
	"MAX_COMBAT_SPEED": 250
}

const MAX_COOLDOWN_SEC : int = 1.5


static func get_weapon_string(value: WeaponType):
	return WeaponType.keys()[value]
