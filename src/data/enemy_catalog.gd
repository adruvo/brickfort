class_name EnemyCatalog
extends RefCounted
## Enemy kinds of every room. Speeds are cells per second. The order is part of the rules:
## new kinds go to the end.

enum Kind { ANT, SPIDER, BUNNY, BEETLE, WASP, QUEEN, DUSTLING, ROACH, FRUIT_FLY, SNAIL, ROACH_KING }

const COUNT: int = 11
const IDS: PackedStringArray = [
	"ant",
	"spider",
	"bunny",
	"beetle",
	"wasp",
	"queen",
	"dustling",
	"roach",
	"fruit_fly",
	"snail",
	"roach_king"
]
const HP: PackedFloat32Array = [18.0, 14.0, 85.0, 70.0, 30.0, 1700.0, 24.0, 44.0, 9.0, 95.0, 1750.0]
const SPEED: PackedFloat32Array = [1.1, 2.0, 0.7, 0.8, 1.35, 0.42, 1.25, 0.95, 1.5, 0.6, 0.45]
const BOUNTY: PackedInt32Array = [2, 3, 6, 7, 6, 150, 1, 5, 1, 8, 150]
const ARMOR: PackedFloat32Array = [0.0, 0.0, 0.0, 5.0, 0.0, 3.0, 0.0, 0.0, 0.0, 0.0, 4.0]
## Toys stolen from the toy box when this enemy reaches it.
const LIVES: PackedInt32Array = [1, 1, 2, 2, 1, 8, 1, 1, 1, 2, 8]
const FLYING: Array[bool] = [
	false, false, false, false, true, false, false, false, true, false, false
]
## Wide bugs do not squeeze past each other: they walk in two lanes and queue up.
const WIDE: Array[bool] = [false, false, true, true, false, false, false, false, false, true, false]
## Cells a wide bug keeps behind the one in front of it.
const WIDE_GAP: float = 0.5
## Hits the shell swallows before the snail can be hurt, however strong they are.
const SHELL: PackedInt32Array = [0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 0]
## Dust bunnies fall apart into this many dustlings.
const SPLIT_COUNT: int = 2
## The queen lays ants: seconds between broods and ants per brood.
const QUEEN_BROOD_SECONDS: float = 6.0
const QUEEN_BROOD_SIZE: int = 2
## A hit always does at least this share of its damage through armor.
const MIN_ARMOR_DAMAGE: float = 0.25
## A roach that is hit runs for a moment, then needs a rest before it can run again.
const ROACH_DASH_SECONDS: float = 1.3
const ROACH_REST_SECONDS: float = 3.5
const ROACH_DASH_SPEED: float = 2.3
## The roach king stamps: toys this close fall over and stop shooting for a while.
const STOMP_SECONDS: float = 6.0
const STOMP_RADIUS: float = 2.3
const STOMP_STUN_SECONDS: float = 3.0


static func is_valid(kind: int) -> bool:
	return kind >= 0 and kind < COUNT


static func is_boss(kind: int) -> bool:
	return kind == Kind.QUEEN or kind == Kind.ROACH_KING
