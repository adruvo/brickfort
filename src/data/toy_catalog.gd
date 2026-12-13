class_name ToyCatalog
extends RefCounted
## Toys are the towers. Three levels each (two upgrade tiers). Ranges are in cells,
## cooldowns in seconds.

enum Toy { SOLDIER, ROBOT, WATER, PLANE, MARBLE }

const COUNT: int = 5
const MAX_LEVEL: int = 2
const SELL_FACTOR: float = 0.6
const BOOST_DAMAGE: float = 1.35
const BEAM_WIDTH: float = 0.42
const PLANE_SPEED: float = 7.0
const PLANE_SPLASH: float = 0.7
const MARBLE_FLIGHT: float = 0.55
const SLOW_SECONDS: float = 1.6

const IDS: PackedStringArray = ["soldier", "robot", "water", "plane", "marble"]
const COST: PackedInt32Array = [50, 120, 60, 95, 100]
const _UPGRADE: Array[Array] = [[40, 85], [90, 170], [45, 90], [75, 140], [80, 150]]
const _DAMAGE: Array[Array] = [
	[8.0, 13.0, 21.0], [42.0, 70.0, 115.0], [2.0, 3.5, 6.0], [28.0, 46.0, 74.0], [23.0, 38.0, 60.0]
]
const _COOLDOWN: Array[Array] = [
	[0.6, 0.5, 0.4], [2.2, 2.0, 1.7], [0.3, 0.27, 0.23], [1.8, 1.6, 1.35], [1.9, 1.7, 1.45]
]
const _RANGE: Array[Array] = [
	[2.6, 2.9, 3.2], [3.0, 3.3, 3.6], [2.2, 2.4, 2.7], [5.5, 6.0, 6.6], [3.0, 3.3, 3.6]
]
## Marble splash radius, water slow strength (share of speed removed).
const _SPECIAL: Array[Array] = [
	[0.0, 0.0, 0.0], [0.0, 0.0, 0.0], [0.35, 0.45, 0.55], [0.0, 0.0, 0.0], [1.1, 1.25, 1.45]
]


static func is_valid(toy: int) -> bool:
	return toy >= 0 and toy < COUNT


static func cost(toy: int) -> int:
	return COST[toy] if is_valid(toy) else 0


## Price of the step from level to level + 1, 0 when there is none.
static func upgrade_cost(toy: int, level: int) -> int:
	if not is_valid(toy) or level < 0 or level >= MAX_LEVEL:
		return 0
	return _int(_UPGRADE, toy, level)


static func damage(toy: int, level: int) -> float:
	return _value(_DAMAGE, toy, level)


static func cooldown(toy: int, level: int) -> float:
	return _value(_COOLDOWN, toy, level)


static func reach(toy: int, level: int) -> float:
	return _value(_RANGE, toy, level)


static func special(toy: int, level: int) -> float:
	return _value(_SPECIAL, toy, level)


static func hits_flying(toy: int) -> bool:
	return toy != Toy.MARBLE


static func hits_ground(_toy: int) -> bool:
	return true


static func _value(table: Array[Array], toy: int, level: int) -> float:
	if not is_valid(toy):
		return 0.0
	var row: Array = table[toy]
	var value: float = row[clampi(level, 0, MAX_LEVEL)]
	return value


static func _int(table: Array[Array], toy: int, level: int) -> int:
	var row: Array = table[toy]
	var value: int = row[level]
	return value
