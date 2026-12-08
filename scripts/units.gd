class_name Units
## The kinds of squad. All numbers are placeholders.
## range and speed are in field pixels (the field is 640 wide), every is in beats.

const KINDS := {
	"shield": {"name": "SHIELDS", "size": 6, "hp": 60.0, "dmg": 5.0, "range": 10.0, "every": 2,
		"speed": 14.0, "cost": 3, "shot": "", "block": 0.5},
	"spear": {"name": "SPEARS", "size": 6, "hp": 28.0, "dmg": 9.0, "range": 70.0, "every": 2,
		"speed": 16.0, "cost": 3, "shot": "spear"},
	"bow": {"name": "BOWS", "size": 8, "hp": 16.0, "dmg": 4.0, "range": 150.0, "every": 2,
		"speed": 16.0, "cost": 3, "shot": "arrow"},
	"horse": {"name": "HORSES", "size": 3, "hp": 45.0, "dmg": 10.0, "range": 12.0, "every": 2,
		"speed": 36.0, "cost": 4, "shot": "", "charge": 3.0},
}
## By level (1, 2, 3): how many times the standard number of soldiers, and how
## much harder each one hits.
const LEVEL_SIZE := [0, 1, 2, 3]
const LEVEL_DMG := [0.0, 1.0, 1.5, 2.25]
## Front to back, for the enemy's marching order.
const ORDER := ["shield", "horse", "spear", "bow"]


static func get_kind(kind: String) -> Dictionary:
	return KINDS[kind]
