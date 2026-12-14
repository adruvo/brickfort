class_name ToyCatalog
extends RefCounted
## Toys are the towers. The first upgrade picks one of two branches for good, the second
## one makes the branch stronger. Every table row has five columns, one per variant:
## [bought, A one, A two, B one, B two]. Ranges are in cells, cooldowns in seconds.

enum Toy { SOLDIER, ROBOT, WATER, PLANE, MARBLE, TOP, DRUM, JACK }
enum Branch { NONE, A, B }

const COUNT: int = 8
const VARIANTS: int = 5
const MAX_LEVEL: int = 2
const SELL_FACTOR: float = 0.6
const BOOST_DAMAGE: float = 1.35
const BEAM_WIDTH: float = 0.42
const BULLET_WIDTH: float = 0.3
const PLANE_SPEED: float = 7.0
const MARBLE_FLIGHT: float = 0.55
const SLOW_SECONDS: float = 1.6
## Water A: every sixth jet freezes the bug solid.
const FREEZE_EVERY: int = 6
const FREEZE_SECONDS: float = 1.0
## Marble A: how far the next hop looks for a bug, and what is left of the damage.
const BOUNCE_NEAR: float = 0.7
const BOUNCE_FAR: float = 2.6
const BOUNCE_KEEP: float = 0.8
## Marble B: the jam puddle.
const JAM_SECONDS: float = 3.0
const JAM_KEEP_SPEED: float = 0.5
const JAM_DAMAGE_SHARE: float = 0.22
## Top B: every pop adds this much speed until the wave ends.
const FRENZY_STEP: float = 0.04
const FRENZY_MAX: float = 1.5
## Drum A: how long the beat holds the bugs.
const BEAT_STUN_SECONDS: float = 0.5

## The surprise box swallows a bug whole, however much health is left. It only opens for
## kinds with at least this much health in the table and for champions. A boss is too big:
## the box bites off its damage value instead.
const GULP_HP: float = 30.0
## A swallowed bug pays this many times its coins.
const MEAL_COINS: int = 4
## Jack A: how far around the box the lid throws everybody back.
const FLING_RADIUS: float = 1.9
## Jack B: share of the full health of the swallowed bug that the confetti deals around it.
const CONFETTI_SHARE: PackedFloat32Array = [0.0, 0.0, 0.0, 0.5, 0.8]

const IDS: PackedStringArray = [
	"soldier", "robot", "water", "plane", "marble", "top", "drum", "jack"
]
const COST: PackedInt32Array = [50, 120, 60, 95, 100, 80, 90, 110]
const _UPGRADE: Array[Array] = [
	[45, 95], [95, 180], [50, 95], [80, 150], [85, 155], [70, 130], [80, 140], [95, 170]
]
const _DAMAGE: Array[Array] = [
	[8.0, 16.0, 30.0, 10.0, 17.0],
	[42.0, 56.0, 98.0, 54.0, 88.0],
	[2.0, 4.0, 8.0, 3.0, 6.0],
	[28.0, 16.0, 20.0, 52.0, 84.0],
	[23.0, 30.0, 47.0, 27.0, 44.0],
	[9.0, 12.0, 20.0, 12.0, 19.0],
	[0.0, 14.0, 30.0, 0.0, 0.0],
	[240.0, 330.0, 520.0, 300.0, 440.0],
]
const _COOLDOWN: Array[Array] = [
	[0.6, 0.85, 0.75, 0.55, 0.45],
	[2.2, 2.2, 1.9, 2.1, 1.8],
	[0.3, 0.3, 0.25, 0.8, 0.65],
	[1.8, 1.7, 1.45, 2.3, 2.0],
	[1.9, 1.8, 1.55, 1.9, 1.6],
	[0.5, 0.5, 0.45, 0.5, 0.42],
	[0.0, 3.2, 2.5, 0.0, 0.0],
	[4.5, 3.8, 2.6, 4.0, 3.0],
]
const _RANGE: Array[Array] = [
	[2.6, 4.2, 5.0, 2.8, 3.1],
	[3.0, 3.2, 3.5, 3.4, 3.8],
	[2.2, 2.5, 2.8, 2.4, 2.9],
	[5.5, 5.8, 6.4, 6.0, 6.8],
	[3.0, 3.2, 3.5, 3.2, 3.6],
	[1.6, 2.2, 2.7, 1.6, 1.8],
	[1.6, 2.2, 2.6, 2.2, 2.8],
	[1.7, 1.8, 2.0, 1.9, 2.2],
]
## What the number means depends on the toy: soldier targets per shot (B), robot seconds of
## shock (B), water share of speed removed, plane and marble splash radius, drum share of
## extra fire rate, jack cells of push (A) or confetti radius (B).
const _SPECIAL: Array[Array] = [
	[1.0, 1.0, 1.0, 3.0, 4.0],
	[0.0, 0.0, 0.0, 0.8, 1.2],
	[0.35, 0.5, 0.6, 0.45, 0.6],
	[0.7, 0.6, 0.7, 1.3, 1.7],
	[1.1, 1.15, 1.3, 1.2, 1.45],
	[0.0, 0.0, 0.0, 0.0, 0.0],
	[0.25, 0.3, 0.4, 0.3, 0.4],
	[0.0, 3.0, 5.0, 1.5, 1.9],
]
## Second number: planes per launch (plane A), hops of the marble (marble A), coins per pop
## nearby (drum B).
const _EXTRA: Array[Array] = [
	[0, 0, 0, 0, 0],
	[0, 0, 0, 0, 0],
	[0, 0, 0, 0, 0],
	[1, 3, 4, 1, 1],
	[0, 2, 4, 0, 0],
	[0, 0, 0, 0, 0],
	[0, 0, 0, 1, 2],
	[0, 0, 0, 0, 0],
]


static func is_valid(toy: int) -> bool:
	return toy >= 0 and toy < COUNT


## Column of the tables for a level (0 to 2) and a branch (Branch.A or Branch.B).
static func variant(level: int, branch: int) -> int:
	if level <= 0:
		return 0
	var first: int = 3 if branch == Branch.B else 1
	return first + mini(level, MAX_LEVEL) - 1


## Upgrade level and branch of a table column.
static func level_of(column: int) -> int:
	return 0 if column == 0 else 1 + (column - 1) % MAX_LEVEL


static func branch_of(column: int) -> int:
	if column == 0:
		return Branch.NONE
	return Branch.B if column > MAX_LEVEL else Branch.A


static func cost(toy: int) -> int:
	return COST[toy] if is_valid(toy) else 0


## Price of the step from level to level + 1, 0 when there is none.
static func upgrade_cost(toy: int, level: int) -> int:
	if not is_valid(toy) or level < 0 or level >= MAX_LEVEL:
		return 0
	var value: int = _UPGRADE[toy][level]
	return value


static func damage(toy: int, column: int) -> float:
	return _value(_DAMAGE, toy, column)


static func cooldown(toy: int, column: int) -> float:
	return _value(_COOLDOWN, toy, column)


static func reach(toy: int, column: int) -> float:
	return _value(_RANGE, toy, column)


static func special(toy: int, column: int) -> float:
	return _value(_SPECIAL, toy, column)


static func extra(toy: int, column: int) -> int:
	if not is_valid(toy):
		return 0
	var value: int = _EXTRA[toy][clampi(column, 0, VARIANTS - 1)]
	return value


## Marbles, the top and the jack-in-the-box stay near the floor.
static func hits_flying(toy: int) -> bool:
	return toy != Toy.MARBLE and toy != Toy.TOP and toy != Toy.JACK


## Toys that help other toys instead of shooting by themselves.
static func is_support(toy: int) -> bool:
	return toy == Toy.DRUM


static func name_key(toy: int) -> String:
	return "TOY_%s" % IDS[toy].to_upper() if is_valid(toy) else ""


static func branch_name_key(toy: int, branch: int) -> String:
	return "BRANCH_%s_%s" % [IDS[toy].to_upper(), "B" if branch == Branch.B else "A"]


static func branch_text_key(toy: int, branch: int) -> String:
	return branch_name_key(toy, branch) + "_TEXT"


static func _value(table: Array[Array], toy: int, column: int) -> float:
	if not is_valid(toy):
		return 0.0
	var row: Array = table[toy]
	var value: float = row[clampi(column, 0, VARIANTS - 1)]
	return value
