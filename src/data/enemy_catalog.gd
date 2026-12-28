class_name EnemyCatalog
extends RefCounted
## Enemy kinds of every room. Speeds are cells per second. The order is part of the rules:
## new kinds go to the end.

enum Kind {
	ANT,
	SPIDER,
	BUNNY,
	BEETLE,
	WASP,
	QUEEN,
	DUSTLING,
	ROACH,
	FRUIT_FLY,
	SNAIL,
	ROACH_KING,
	SILVERFISH,
	WOODLOUSE,
	CENTIPEDE,
	CENTI_PART,
	FIREFLY,
	LONGLEGS,
	STAG,
	EARWIG,
	CATERPILLAR,
	BUTTERFLY,
	DUNG_BEETLE,
	DRUMMER,
	THIEF,
	MOTH,
	MOLE,
	LOCKSMITH,
	WEAVER,
	TWIN,
	LAMP_MOTH,
	WOODWORM,
	SLUG,
	CLICK_BEETLE,
	BOMBARDIER,
	SHIELDBUG,
	STRIDER,
	MANTIS,
	SEXTON,
	BEDBUG,
	BLOWFLY,
	ISOPOD,
	LONGHORN,
	MOLE_CRICKET,
	DIVER,
}

const COUNT: int = 44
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
	"roach_king",
	"silverfish",
	"woodlouse",
	"centipede",
	"centi_part",
	"firefly",
	"longlegs",
	"stag",
	"earwig",
	"caterpillar",
	"butterfly",
	"dung_beetle",
	"drummer",
	"thief",
	"moth",
	"mole",
	"locksmith",
	"weaver",
	"twin",
	"lamp_moth",
	"woodworm",
	"slug",
	"click_beetle",
	"bombardier",
	"shieldbug",
	"strider",
	"mantis",
	"sexton",
	"bedbug",
	"blowfly",
	"isopod",
	"longhorn",
	"mole_cricket",
	"diver",
]
const HP: PackedFloat32Array = [
	18.0,
	14.0,
	85.0,
	70.0,
	30.0,
	1700.0,
	24.0,
	44.0,
	9.0,
	95.0,
	1750.0,
	24.0,
	72.0,
	1250.0,
	130.0,
	34.0,
	48.0,
	1900.0,
	46.0,
	105.0,
	30.0,
	1800.0,
	60.0,
	55.0,
	30.0,
	230.0,
	400.0,
	420.0,
	210.0,
	300.0,
	200.0,
	90.0,
	62.0,
	75.0,
	110.0,
	40.0,
	420.0,
	360.0,
	1650.0,
	800.0,
	1350.0,
	1750.0,
	1450.0,
	1500.0
]
const SPEED: PackedFloat32Array = [
	1.1,
	2.0,
	0.7,
	0.8,
	1.35,
	0.42,
	1.25,
	0.95,
	1.5,
	0.6,
	0.45,
	1.45,
	0.75,
	0.5,
	0.5,
	1.0,
	0.6,
	0.42,
	1.05,
	0.6,
	0.9,
	0.45,
	1.1,
	1.15,
	1.5,
	0.8,
	1.0,
	0.4,
	0.7,
	1.4,
	0.85,
	0.65,
	1.0,
	0.85,
	0.7,
	0.8,
	0.8,
	0.6,
	0.45,
	0.5,
	0.42,
	0.42,
	0.45,
	0.45
]
const BOUNTY: PackedInt32Array = [
	2,
	3,
	6,
	7,
	6,
	150,
	1,
	5,
	1,
	8,
	150,
	3,
	7,
	120,
	5,
	7,
	6,
	150,
	5,
	6,
	3,
	150,
	10,
	8,
	6,
	20,
	60,
	60,
	30,
	60,
	14,
	7,
	6,
	8,
	8,
	5,
	60,
	60,
	150,
	150,
	150,
	150,
	150,
	150
]
const ARMOR: PackedFloat32Array = [
	0.0,
	0.0,
	0.0,
	5.0,
	0.0,
	3.0,
	0.0,
	0.0,
	0.0,
	0.0,
	4.0,
	0.0,
	2.0,
	3.0,
	2.0,
	0.0,
	0.0,
	5.0,
	1.0,
	0.0,
	0.0,
	4.0,
	0.0,
	0.0,
	0.0,
	2.0,
	3.0,
	0.0,
	1.0,
	0.0,
	0.0,
	0.0,
	1.0,
	2.0,
	4.0,
	0.0,
	0.0,
	2.0,
	2.0,
	0.0,
	3.0,
	4.0,
	3.0,
	3.0
]
## Toys stolen from the toy box when this enemy reaches it.
const LIVES: PackedInt32Array = [
	1,
	1,
	2,
	2,
	1,
	8,
	1,
	1,
	1,
	2,
	8,
	1,
	2,
	8,
	1,
	1,
	1,
	8,
	1,
	2,
	1,
	8,
	1,
	1,
	1,
	2,
	4,
	4,
	2,
	4,
	2,
	2,
	1,
	2,
	2,
	1,
	4,
	4,
	8,
	8,
	8,
	8,
	8,
	8
]
const FLYING: Array[bool] = [
	false,
	false,
	false,
	false,
	true,
	false,
	false,
	false,
	true,
	false,
	false,
	false,
	false,
	false,
	false,
	true,
	false,
	false,
	false,
	false,
	true,
	false,
	false,
	false,
	true,
	false,
	false,
	false,
	false,
	true,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	true,
	false,
	false,
	false,
	false
]
## The daddy long-legs and the weaver step over every brick and walk straight to the toy box. They
## are on the ground for the toys.
const STRAIGHT: Array[int] = [Kind.LONGLEGS, Kind.WEAVER]
## Nothing sticks to these: no slow, no hold, no push.
const SLIPPERY: Array[int] = [Kind.SILVERFISH]
## The earwig knows where the wagon goes next: it walks there and lies in wait for the box.
const AHEAD: Array[int] = [Kind.EARWIG]
## Wide bugs do not squeeze past each other: they walk in two lanes and queue up.
const WIDE: Array[bool] = [
	false,
	false,
	true,
	true,
	false,
	false,
	false,
	false,
	false,
	true,
	false,
	false,
	true,
	false,
	false,
	false,
	false,
	false,
	false,
	true,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	true,
	false,
	false,
	true,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false,
	false
]
## Cells a wide bug keeps behind the one in front of it.
const WIDE_GAP: float = 0.5
## Hits the shell swallows before the snail can be hurt, however strong they are.
const SHELL: PackedInt32Array = [
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	8,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0,
	0
]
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
## A woodlouse that drops below this share of its health curls up for a moment: it takes
## only a part of the damage and rolls on faster.
const CURL_BELOW: float = 0.6
const CURL_SECONDS: float = 2.4
const CURL_DAMAGE: float = 0.2
const CURL_SPEED: float = 1.7
## The centipede pulls a tail of this many parts. While a part is left, the head feels only
## a share of the damage. Without the head the parts run.
const TAIL_PARTS: int = 6
const TAIL_GAP: float = 0.62
const HEAD_SHARE: float = 0.3
const LOST_TAIL_SPEED: float = 1.8
## A firefly heals the bugs around it: how often, how far, and the share of their health.
## Bosses feel a tenth of it.
const GLOW_SECONDS: float = 1.0
const GLOW_RADIUS: float = 1.7
const GLOW_SHARE: float = 0.06
const GLOW_BOSS: float = 0.1
## The stag beetle lowers its horns and charges. Who holds it ends the charge.
const CHARGE_PAUSE: float = 7.0
const CHARGE_SECONDS: float = 2.2
const CHARGE_SPEED: float = 3.0
## The dung beetle kicks the wagon to its next stop every time it falls below one of these
## shares of its health. The wagon starts to roll this many seconds after the kick and sends
## back who stands where it arrives.
const KICK_BELOW: PackedFloat32Array = [0.7, 0.4]
const KICK_LOOK_SECONDS: float = 0.3
const WAGON_SECONDS: float = 1.6
const WAGON_RADIUS: float = 1.6
const WAGON_PUSH: float = 3.0
## The woodworm stops at the brick that costs it the most steps, at least so many, and gnaws it out
## of the wall (TdWorm).
const GNAW_SECONDS: float = 7.0
const GNAW_WORTH: int = 8
const _BOSSES: Array[int] = [
	Kind.QUEEN,
	Kind.ROACH_KING,
	Kind.CENTIPEDE,
	Kind.STAG,
	Kind.DUNG_BEETLE,
	Kind.BEDBUG,
	Kind.BLOWFLY,
	Kind.ISOPOD,
	Kind.LONGHORN,
	Kind.MOLE_CRICKET,
	Kind.DIVER,
]
const _GUESTS: Array[int] = [
	Kind.LOCKSMITH, Kind.WEAVER, Kind.TWIN, Kind.LAMP_MOTH, Kind.MANTIS, Kind.SEXTON
]
## The other bugs a card is about.
const _ACTORS: Array[int] = [Kind.DRUMMER, Kind.THIEF, Kind.MOTH, Kind.MOLE]
# How much armor, a hit on the shell and pace count in threat().
const ARMOR_WEIGHT: float = 0.08
const SHELL_WEIGHT: float = 9.0
const PACE_WEIGHT: float = 0.6
## What a habit adds: who flies misses the maze, who falls apart comes twice, fireflies heal.
const _HARDER: Dictionary[int, float] = {
	Kind.BUNNY: 1.5,
	Kind.WASP: 1.5,
	Kind.ROACH: 1.2,
	Kind.FRUIT_FLY: 1.6,
	Kind.SILVERFISH: 1.15,
	Kind.WOODLOUSE: 1.2,
	Kind.FIREFLY: 2.0,
	Kind.LONGLEGS: 1.8,
	Kind.CATERPILLAR: 1.4,
	Kind.SLUG: 1.5,
	Kind.CLICK_BEETLE: 1.5,
	Kind.BOMBARDIER: 1.4,
	Kind.SHIELDBUG: 1.7,
	Kind.STRIDER: 1.7,
}


static func is_valid(kind: int) -> bool:
	return kind >= 0 and kind < COUNT


static func is_boss(kind: int) -> bool:
	return _BOSSES.has(kind)


## The small boss in the middle of an evening (CardCatalog).
static func is_guest(kind: int) -> bool:
	return _GUESTS.has(kind)


## Bugs that come one by one, whatever multiplies the others.
static func is_single(kind: int) -> bool:
	return is_boss(kind) or is_guest(kind) or _ACTORS.has(kind) or kind == Kind.WOODWORM


## How much one bug of a kind counts in the budget of a wave: its health and what makes it harder
## to stop than its health says.
static func threat(kind: int) -> float:
	var weight: float = HP[kind] * (1.0 + ARMOR[kind] * ARMOR_WEIGHT)
	weight += float(SHELL[kind]) * SHELL_WEIGHT
	weight *= pow(SPEED[kind], PACE_WEIGHT)
	var more: float = _HARDER.get(kind, 1.0)
	return weight * more
