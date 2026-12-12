class_name EnemyCatalog
extends RefCounted
## Enemy kinds of the bedroom. Speeds are cells per second.

enum Kind { ANT, SPIDER, BUNNY, BEETLE, WASP, QUEEN, DUSTLING }

const COUNT: int = 7
const IDS: PackedStringArray = ["ant", "spider", "bunny", "beetle", "wasp", "queen", "dustling"]
const HP: PackedFloat32Array = [18.0, 14.0, 85.0, 70.0, 32.0, 2400.0, 24.0]
const SPEED: PackedFloat32Array = [1.1, 2.0, 0.7, 0.8, 1.35, 0.42, 1.25]
const BOUNTY: PackedInt32Array = [2, 3, 6, 7, 6, 150, 1]
const ARMOR: PackedFloat32Array = [0.0, 0.0, 0.0, 5.0, 0.0, 3.0, 0.0]
## Toys stolen from the toy box when this enemy reaches it.
const LIVES: PackedInt32Array = [1, 1, 2, 2, 1, 10, 1]
const FLYING: Array[bool] = [false, false, false, false, true, false, false]
## Dust bunnies fall apart into this many dustlings.
const SPLIT_COUNT: int = 2
## The queen lays ants: seconds between broods and ants per brood.
const QUEEN_BROOD_SECONDS: float = 4.0
const QUEEN_BROOD_SIZE: int = 2
## A hit always does at least this share of its damage through armor.
const MIN_ARMOR_DAMAGE: float = 0.25


static func is_valid(kind: int) -> bool:
	return kind >= 0 and kind < COUNT


static func is_boss(kind: int) -> bool:
	return kind == Kind.QUEEN
